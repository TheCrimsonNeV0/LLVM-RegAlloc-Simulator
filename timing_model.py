"""Illustrative operation-based timing, separate from abstract ECU and AWU."""

from dataclasses import dataclass
from fractions import Fraction
import hashlib
import json
from math import fsum
from pathlib import Path
from typing import Mapping, Sequence

from cost_model import (
    AllocatorCostTable, DEFAULT_ALLOCATOR_COEFFICIENTS, ExecutionCostReport,
    ExecutionCostTable, ExecutionProfile, WorkCounters, _nonnegative_finite,
)
from instruction import Instruction


def _integer(value: int, label: str, minimum: int = 0) -> None:
    if isinstance(value, bool) or not isinstance(value, int) or value < minimum:
        raise ValueError(f"{label} must be an integer >= {minimum}")


def _product(left: float, right: float) -> float:
    _nonnegative_finite(left, "Timing multiplier")
    # Execution counts R can be arbitrary nonnegative integers. Validate them
    # at the caller; avoid float conversion overflow for a zero-cost operation.
    if left == 0 or right == 0:
        return 0.0
    try:
        result = left * right
        _nonnegative_finite(result, "Timing result")
        if result == 0:
            raise ValueError("Timing result underflows numeric range")
    except OverflowError as exc:
        raise ValueError("Timing result exceeds finite numeric range") from exc
    return result


def _sum(values) -> float:
    try:
        result = fsum(values)
        _nonnegative_finite(result, "Timing total")
    except OverflowError as exc:
        raise ValueError("Timing total exceeds finite numeric range") from exc
    return result


@dataclass(frozen=True)
class TimingProfile:
    name: str
    description: str
    num_registers: int
    unit: str
    execution_costs: ExecutionCostTable
    allocator_costs: AllocatorCostTable
    target_clock_ghz: float | None = None
    allocator_clock_ghz: float | None = None

    def __post_init__(self) -> None:
        if not isinstance(self.name, str) or not self.name.strip():
            raise ValueError("Timing profile needs a name")
        if not isinstance(self.description, str) or not self.description.strip():
            raise ValueError("Timing profile needs a description of its assumptions")
        _integer(self.num_registers, "Physical register count", 1)
        if self.unit not in ("cycles", "analytical_time"):
            raise ValueError("Timing unit must be cycles or analytical_time")
        for clock in (self.target_clock_ghz, self.allocator_clock_ghz):
            if clock is not None:
                _nonnegative_finite(clock, "Clock GHz")
                if clock == 0:
                    raise ValueError("Clock GHz must be positive")
                if self.unit != "cycles":
                    raise ValueError("Clock conversion is only defined for cycle profiles")


def _unique_object(pairs):
    result = {}
    for name, value in pairs:
        if name in result:
            raise ValueError(f"Duplicate JSON key: {name}")
        result[name] = value
    return result


def _reject_constant(value):
    raise ValueError(f"Non-finite JSON number: {value}")


def load_timing_profiles(path: str | Path) -> dict[str, TimingProfile]:
    """Require explicit timing coefficients; never inherit unit-AWU prices."""
    with open(path, encoding="utf-8") as source:
        document = json.load(source, object_pairs_hook=_unique_object,
                             parse_constant=_reject_constant)
    if not isinstance(document, dict) or set(document) != {"version", "profiles"}:
        raise ValueError("Configuration must contain version and profiles")
    if type(document["version"]) is not int or document["version"] != 1:
        raise ValueError("Unsupported timing configuration version")
    profiles = document["profiles"]
    if not isinstance(profiles, dict) or not profiles:
        raise ValueError("Configuration needs at least one named profile")
    result = {}
    required = {"description", "num_registers", "unit", "execution_costs", "allocator_costs"}
    optional = {"target_clock_ghz", "allocator_clock_ghz"}
    for name, config in profiles.items():
        if not isinstance(config, dict) or not required <= set(config) or set(config) - required - optional:
            raise ValueError(f"Invalid fields for timing profile {name}")
        execution = config["execution_costs"]
        if not isinstance(execution, dict) or not {"spill_store", "spill_reload", "register_move"} <= set(execution):
            raise ValueError(f"Profile {name} needs explicit store/reload/move costs")
        if set(execution) - {"spill_store", "spill_reload", "register_move", "opcode_costs"}:
            raise ValueError(f"Unknown execution cost fields in {name}")
        if execution.get("opcode_costs") is not None and not isinstance(execution["opcode_costs"], dict):
            raise ValueError("Opcode costs must be an object or null")
        allocator = config["allocator_costs"]
        if not isinstance(allocator, dict) or not set(DEFAULT_ALLOCATOR_COEFFICIENTS) <= set(allocator):
            raise ValueError(f"Profile {name} must explicitly price every existing work counter")
        result[name] = TimingProfile(
            name, config["description"], config["num_registers"], config["unit"],
            ExecutionCostTable(**execution), AllocatorCostTable(allocator),
            config.get("target_clock_ghz"), config.get("allocator_clock_ghz"),
        )
    return result


def workload_fingerprint(program: Sequence[Instruction]) -> str:
    content = [(i.opcode, i.dest, i.sources) for i in program]
    return hashlib.sha256(json.dumps(content, separators=(",", ":")).encode()).hexdigest()


@dataclass(frozen=True)
class TimingEstimate:
    profile: TimingProfile
    workload_id: str
    frequencies: tuple[float, ...]
    allocation_by_operation: Mapping[str, float]
    overhead_by_operation: Mapping[str, float]
    original_by_opcode: Mapping[str, float] | None

    @property
    def allocation_cost(self) -> float:
        return _sum(self.allocation_by_operation.values())

    @property
    def execution_overhead(self) -> float:
        return _sum(self.overhead_by_operation.values())

    def _microseconds(self, cost: float, clock: float | None) -> float | None:
        if self.profile.unit != "cycles" or clock is None:
            return None
        # cycles / GHz gives nanoseconds. Divide in stages to avoid overflowing
        # a large denominator. A too-small clock still fails explicitly.
        value = cost / clock / 1000
        _nonnegative_finite(value, "Microsecond estimate")
        if cost > 0 and value == 0:
            raise ValueError("Microsecond estimate underflows numeric range")
        return value

    @property
    def allocation_us(self) -> float | None:
        return self._microseconds(self.allocation_cost, self.profile.allocator_clock_ghz)

    @property
    def execution_overhead_us(self) -> float | None:
        return self._microseconds(self.execution_overhead, self.profile.target_clock_ghz)

    @property
    def comparable_costs(self) -> tuple[float, float, str]:
        if self.profile.unit == "analytical_time":
            return self.allocation_cost, self.execution_overhead, "ATU"
        allocation, execution = self.allocation_us, self.execution_overhead_us
        if allocation is None or execution is None:
            raise ValueError("Combining allocator and target cycles requires both clocks")
        return allocation, execution, "microseconds"

    def total_for_runs(self, runs: int) -> float:
        """One allocation plus R invocations' overhead, excluding common costs."""
        _integer(runs, "Execution count")
        allocation, execution, _ = self.comparable_costs
        return _sum((allocation, _product(execution, runs)))


def estimate_timing(
    work: WorkCounters,
    execution: ExecutionCostReport,
    profile: TimingProfile,
    *,
    workload_id: str,
    execution_profile: ExecutionProfile,
    num_registers: int,
) -> TimingEstimate:
    """Rescore recorded work and dynamic operation counts, not ECU/AWU totals.

    Callers provide the allocation's actual register count and scoring context.
    The frequency profile must be the one used to construct execution.
    """
    if num_registers != profile.num_registers:
        raise ValueError("Register count changed: rerun allocation before scoring")
    _integer(num_registers, "Physical register count", 1)
    if not isinstance(workload_id, str) or not workload_id:
        raise ValueError("A workload identifier is required")
    if execution.frequencies != execution_profile.frequencies:
        raise ValueError("Frequency context differs from the execution report")
    try:
        allocation = profile.allocator_costs.breakdown(work)
    except OverflowError as exc:
        raise ValueError("Allocation timing exceeds finite numeric range") from exc
    for cost in allocation.values():
        _nonnegative_finite(cost, "Allocation timing contribution")
    overhead = {}
    for operation, count in execution.allocation_dynamic_counts.items():
        if operation not in ("spill_store", "spill_reload", "register_move"):
            raise ValueError(f"Unsupported execution timing operation {operation}")
        _nonnegative_finite(count, "Dynamic operation count")
        overhead[operation] = _product(getattr(profile.execution_costs, operation), count)
    original = None
    if profile.execution_costs.opcode_costs is not None:
        original = {}
        for opcode, count in execution.original_dynamic_counts.items():
            _nonnegative_finite(count, "Dynamic instruction count")
            if opcode not in profile.execution_costs.opcode_costs:
                raise ValueError(f"Missing original instruction timing cost: {opcode}")
            original[opcode] = _product(profile.execution_costs.opcode_costs[opcode], count)
    estimate = TimingEstimate(profile, workload_id, execution_profile.frequencies,
                              allocation, overhead, original)
    # Validate aggregate range immediately, even when no time conversion is used.
    estimate.allocation_cost
    estimate.execution_overhead
    if original is not None:
        _sum(original.values())
    estimate.allocation_us
    estimate.execution_overhead_us
    return estimate


@dataclass(frozen=True)
class PerformanceComparison:
    runs: int
    unit: str
    allocation_difference: float  # alternative - baseline
    execution_difference: float  # alternative - baseline, per invocation
    baseline_total: float
    alternative_total: float
    status: str
    investment_algorithm: str | None = None
    break_even_runs: int | None = None  # first integer R where investment is no worse
    strictly_better_from: int | None = None


def compare_allocations(
    baseline: TimingEstimate, alternative: TimingEstimate, runs: int,
) -> PerformanceComparison:
    """Compare any policies under identical scenario assumptions.

    Common preprocessing and original-program execution costs are excluded from
    both sides. Costs are allocation plus allocation-induced overhead only.
    """
    _integer(runs, "Execution count")
    if (baseline.profile != alternative.profile or baseline.workload_id != alternative.workload_id
            or baseline.frequencies != alternative.frequencies
            or baseline.original_by_opcode != alternative.original_by_opcode):
        raise ValueError("Comparison requires the same profile, workload, frequencies, and common costs")
    ba, be, unit = baseline.comparable_costs
    aa, ae, _ = alternative.comparable_costs
    da, de = aa - ba, ae - be
    # Differences can overflow even when each nonnegative operand is finite.
    _nonnegative_finite(abs(da), "Allocation difference")
    _nonnegative_finite(abs(de), "Execution difference")
    investment = None
    break_even = strictly_better = None
    if da == 0 and de == 0:
        status = "equal_for_all_runs"
    elif da == 0:
        status = "equal_allocation_cost"
        investment = "alternative" if de < 0 else "baseline"
        break_even, strictly_better = 0, 1
    elif (da > 0 and de < 0) or (da < 0 and de > 0):
        status = "tradeoff"
        investment = "alternative" if da > 0 else "baseline"
        # Exact ratio of the represented float differences avoids overflow and
        # rounding errors at integer break-even boundaries.
        ratio = Fraction(abs(da)) / Fraction(abs(de))
        break_even = -(-ratio.numerator // ratio.denominator)
        strictly_better = ratio.numerator // ratio.denominator + 1
    else:
        status = "alternative_dominates" if da <= 0 and de <= 0 else "baseline_dominates"
    return PerformanceComparison(
        runs, unit, da, de, baseline.total_for_runs(runs), alternative.total_for_runs(runs),
        status, investment, break_even, strictly_better,
    )
