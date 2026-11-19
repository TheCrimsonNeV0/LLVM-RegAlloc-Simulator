"""Shared analytical accounting. ECU and AWU are independent abstract units."""

from dataclasses import dataclass, field
from math import isfinite
from numbers import Real
from types import MappingProxyType
from typing import TYPE_CHECKING, Mapping, Sequence

from instruction import Instruction

if TYPE_CHECKING:
    from allocator import AllocationResult


def _nonnegative_finite(value: float, label: str) -> None:
    if isinstance(value, bool) or not isinstance(value, Real):
        raise ValueError(f"{label} must be a nonnegative finite number")
    try:
        finite = isfinite(value)
    except OverflowError as exc:
        raise ValueError(f"{label} exceeds finite numeric range") from exc
    if not finite or value < 0:
        raise ValueError(f"{label} must be a nonnegative finite number")


@dataclass(frozen=True)
class ExecutionProfile:
    """Expected instruction executions per invocation; no control-flow model."""

    frequencies: tuple[float, ...]

    def __post_init__(self) -> None:
        object.__setattr__(self, "frequencies", tuple(self.frequencies))
        for frequency in self.frequencies:
            _nonnegative_finite(frequency, "Instruction frequency")

    @classmethod
    def uniform(cls, instruction_count: int, frequency: float = 1.0) -> "ExecutionProfile":
        if isinstance(instruction_count, bool) or not isinstance(instruction_count, int):
            raise ValueError("Instruction count must be a nonnegative integer")
        if instruction_count < 0:
            raise ValueError("Instruction count must be a nonnegative integer")
        _nonnegative_finite(frequency, "Instruction frequency")
        return cls((frequency,) * instruction_count)

    def validate_length(self, instruction_count: int) -> None:
        if len(self.frequencies) != instruction_count:
            raise ValueError("Execution profile must have one frequency per instruction")


@dataclass(frozen=True)
class ExecutionCostTable:
    spill_store: float = 1.0
    spill_reload: float = 1.0
    register_move: float = 1.0
    # None means original-program cost is unspecified. Otherwise all encountered
    # opcodes, including MOV, must have explicit costs in this separate table.
    opcode_costs: Mapping[str, float] | None = None

    def __post_init__(self) -> None:
        for name in ("spill_store", "spill_reload", "register_move"):
            _nonnegative_finite(getattr(self, name), name)
        if self.opcode_costs is not None:
            values = dict(self.opcode_costs)
            for opcode, cost in values.items():
                _nonnegative_finite(cost, f"Opcode cost {opcode}")
            object.__setattr__(self, "opcode_costs", MappingProxyType(values))


@dataclass
class ExecutionCostReport:
    allocation_static_counts: dict[str, int]
    allocation_dynamic_counts: dict[str, float]
    overhead_ecu_by_operation: dict[str, float]
    original_static_counts: dict[str, int]
    original_dynamic_counts: dict[str, float]
    original_ecu_by_opcode: dict[str, float] | None
    frequencies: tuple[float, ...] = ()

    @property
    def allocation_overhead_ecu(self) -> float:
        return sum(self.overhead_ecu_by_operation.values())

    @property
    def original_program_ecu(self) -> float | None:
        if self.original_ecu_by_opcode is None:
            return None
        return sum(self.original_ecu_by_opcode.values())


def estimate_execution_cost(
    program: Sequence[Instruction],
    allocation: "AllocationResult",
    profile: ExecutionProfile | None = None,
    costs: ExecutionCostTable | None = None,
) -> ExecutionCostReport:
    """Score final unsplit spills without rewriting instructions or counting moves
    for assignments/evictions. Locations come from the original program, not trace.
    """
    if profile is None:
        profile = ExecutionProfile.uniform(len(program))
    profile.validate_length(len(program))
    if costs is None:
        costs = ExecutionCostTable()
    definitions = {i.dest for i in program if i.dest is not None}
    if not allocation.spills <= definitions:
        raise ValueError("Every spilled register must have a definition in the program")
    static = dict.fromkeys(("spill_store", "spill_reload", "register_move"), 0)
    dynamic = dict.fromkeys(static, 0.0)
    original_static: dict[str, int] = {}
    original_dynamic: dict[str, float] = {}
    for instruction, frequency in zip(program, profile.frequencies):
        opcode = instruction.opcode
        original_static[opcode] = original_static.get(opcode, 0) + 1
        original_dynamic[opcode] = original_dynamic.get(opcode, 0.0) + frequency
        if instruction.dest in allocation.spills:
            static["spill_store"] += 1
            dynamic["spill_store"] += frequency
        reload_count = len(set(instruction.sources) & allocation.spills)
        static["spill_reload"] += reload_count
        dynamic["spill_reload"] += reload_count * frequency

    original_ecu = None
    if costs.opcode_costs is not None:
        missing = set(original_static) - set(costs.opcode_costs)
        if missing:
            raise ValueError(f"Missing original opcode costs: {sorted(missing)}")
        original_ecu = {op: count * costs.opcode_costs[op]
                        for op, count in original_dynamic.items()}
    return ExecutionCostReport(
        static, dynamic,
        {op: count * getattr(costs, op) for op, count in dynamic.items()},
        original_static, original_dynamic, original_ecu, profile.frequencies,
    )


def estimate_spill_penalties(
    program: Sequence[Instruction], profile: ExecutionProfile,
    costs: ExecutionCostTable, work: "WorkCounters",
) -> dict[str, float]:
    """One execution-side whole-range penalty per value; prepared once for search."""
    profile.validate_length(len(program))
    penalties = {}
    for instruction, frequency in zip(program, profile.frequencies):
        work.add("spill_penalty_features", 1 + len(instruction.sources))
        if instruction.dest is not None:
            if instruction.dest in penalties:
                raise ValueError("Spill penalties require single-definition inputs")
            penalties[instruction.dest] = frequency * costs.spill_store
        for source in set(instruction.sources):
            if source not in penalties:
                raise ValueError("Spill penalties require definitions before uses")
            penalties[source] += frequency * costs.spill_reload
    for penalty in penalties.values():
        _nonnegative_finite(penalty, "Spill penalty")
    return penalties


# Unit coefficients for charged primitives. Composite event counters have zero
# coefficients: their component operations already carry the charge.
DEFAULT_ALLOCATOR_COEFFICIENTS = MappingProxyType({
    "interval_spans": 1.0,
    "use_entries": 1.0,
    "spill_weight_calculations": 1.0,
    "priority_calculations": 1.0,
    "physical_register_creations": 1.0,
    "bookkeeping_initializations": 1.0,
    "heap_build_calls": 0.0,
    "heap_build_items": 1.0,
    "heap_pushes": 0.0,
    "heap_push_units": 1.0,
    "heap_pops": 0.0,
    "heap_pop_units": 1.0,
    "retry_checks": 1.0,
    "retries": 0.0,
    "attempt_marks": 1.0,
    "free_register_probes": 0.0,
    "conflict_queries": 1.0,
    "neighbor_inspections": 1.0,
    "conflicts_collected": 1.0,
    "conflict_sort_units": 1.0,
    "candidate_evaluations": 1.0,
    "victim_weight_reads": 1.0,
    "eviction_limit_checks": 1.0,
    "candidate_records": 1.0,
    "candidate_selection_comparisons": 1.0,
    "eviction_decisions": 0.0,
    "eviction_status_checks": 1.0,
    "assignment_deletions": 1.0,
    "eviction_count_updates": 1.0,
    "assignment_status_checks": 1.0,
    "physical_register_comparisons": 1.0,
    "assignment_writes": 1.0,
    "spill_penalty_features": 1.0,
    "trigger_checks": 1.0,
    "budget_checks": 1.0,
    "state_clone_calls": 1.0,
    "state_clone_entries": 2.0,
    "search_expansions": 1.0,
    "evaluation_features": 1.0,
    "pruning_tests": 1.0,
    "action_candidates": 1.0,
    "move_order_features": 1.0,
    "move_order_units": 1.0,
    "beam_sort_units": 1.0,
    "symmetry_entries": 1.0,
    "symmetry_checks": 1.0,
    "obligation_updates": 1.0,
    "quiescence_checks": 1.0,
    "quiescence_expansions": 0.0,
    "commit_operations": 1.0,
    "neighbor_order_units": 1.0,
    "evaluation_order_units": 1.0,
})
DIAGNOSTIC_OPERATIONS = frozenset(
    name for name, coefficient in DEFAULT_ALLOCATOR_COEFFICIENTS.items()
    if coefficient == 0
)


@dataclass
class WorkCounters:
    """Counts and complexity quantities; recording overhead is never charged."""

    counts: dict[str, int] = field(default_factory=dict)

    def add(self, operation: str, count: int = 1) -> None:
        if isinstance(count, bool) or not isinstance(count, int) or count < 0:
            raise ValueError("Work quantities must be nonnegative integers")
        self.counts[operation] = self.counts.get(operation, 0) + count

    def heap(self, operation: str, size: int) -> None:
        """Size is before a pop or after a push; 1 + ceil(log2(size))."""
        if operation not in ("push", "pop") or not isinstance(size, int) or size < 1:
            raise ValueError("Heap accounting requires push/pop and a positive size")
        self.add("heap_pushes" if operation == "push" else "heap_pops")
        self.add(f"heap_{operation}_units", 1 + (size - 1).bit_length())

    def sort_conflicts(self, size: int) -> None:
        # m*ceil(log2(m)), zero for m <= 1. Proxy, not Python comparisons.
        self.add("conflict_sort_units", size * (size - 1).bit_length() if size else 0)


@dataclass(frozen=True)
class AllocatorCostTable:
    # Supplied entries override defaults. New future-search primitives must
    # have explicit coefficients; unknown observed operations are rejected.
    coefficients: Mapping[str, float] = field(default_factory=dict)

    def __post_init__(self) -> None:
        values = dict(DEFAULT_ALLOCATOR_COEFFICIENTS)
        values.update(self.coefficients)
        for name, value in values.items():
            _nonnegative_finite(value, f"Allocator coefficient {name}")
            if name in DIAGNOSTIC_OPERATIONS and value != 0:
                raise ValueError(f"Composite diagnostic {name} must have zero cost")
        object.__setattr__(self, "coefficients", MappingProxyType(values))

    def breakdown(self, work: WorkCounters) -> dict[str, float]:
        unknown = set(work.counts) - set(self.coefficients)
        if unknown:
            raise ValueError(f"Missing allocator coefficients: {sorted(unknown)}")
        result = {}
        for name, count in work.counts.items():
            if isinstance(count, bool) or not isinstance(count, int) or count < 0:
                raise ValueError(f"Invalid work quantity for {name}")
            result[name] = count * self.coefficients[name]
        return result

    def estimate(self, work: WorkCounters) -> float:
        return sum(self.breakdown(work).values())
