"""LLVM-inspired unsplit Greedy allocation; see README.md for simplifications."""

from dataclasses import dataclass, field
import heapq
from time import perf_counter

from cost_model import WorkCounters
from liveness import LiveInterval


@dataclass(frozen=True)
class AllocationDecision:
    action: str
    register: str
    physical_register: str | None = None
    evicted: tuple[str, ...] = ()


@dataclass
class AllocationMetrics:
    allocation_attempts: int = 0
    evictions: int = 0
    retries: int = 0
    eviction_limit_blocks: int = 0
    estimated_stores: int = 0
    estimated_reloads: int = 0
    weighted_spill_cost: float = 0.0
    allocation_seconds: float | None = None


@dataclass
class AllocationResult:
    assignments: dict[str, str | None]
    spills: set[str]
    spill_weights: dict[str, float] = field(default_factory=dict)
    metrics: AllocationMetrics = field(default_factory=AllocationMetrics)
    trace: list[AllocationDecision] = field(default_factory=list)
    work: WorkCounters = field(default_factory=WorkCounters)


@dataclass
class AllocationState:
    """Shared legality and placement operations.

    Absent registers are pending; None denotes a final spill. Noninterfering
    virtual registers may occupy the same physical register.
    """

    graph: dict[str, set[str]]
    physical_registers: tuple[str, ...]
    assignments: dict[str, str | None] = field(default_factory=dict)
    work: WorkCounters = field(default_factory=WorkCounters)

    def conflicts(self, register: str, physical: str) -> tuple[str, ...]:
        self.work.add("conflict_queries")
        conflicts = []
        for neighbor in self.graph[register]:
            self.work.add("neighbor_inspections")
            if self.assignments.get(neighbor) == physical:
                self.work.add("conflicts_collected")
                conflicts.append(neighbor)
        self.work.sort_conflicts(len(conflicts))
        return tuple(sorted(conflicts))

    def assign(self, register: str, physical: str) -> None:
        self.work.add("assignment_status_checks")
        if register in self.assignments:
            raise ValueError(f"Register {register} already processed")
        for candidate in self.physical_registers:
            self.work.add("physical_register_comparisons")
            if physical == candidate:
                break
        else:
            raise ValueError(f"Unknown physical register {physical}")
        if self.conflicts(register, physical):
            raise ValueError(f"Illegal assignment of {register} to {physical}")
        self.work.add("assignment_writes")
        self.assignments[register] = physical

    def evict(self, register: str) -> None:
        self.work.add("eviction_status_checks")
        if self.assignments.get(register) is None:
            raise ValueError(f"Register {register} is not allocated")
        self.work.add("assignment_deletions")
        del self.assignments[register]

    def spill(self, register: str) -> None:
        self.work.add("assignment_status_checks")
        if register in self.assignments:
            raise ValueError(f"Register {register} already processed")
        self.work.add("assignment_writes")
        self.assignments[register] = None


def validate_allocation(
    graph: dict[str, set[str]],
    num_registers: int,
    result: AllocationResult,
) -> None:
    """Reject incomplete results, unknown registers, and conflicting colors."""
    if set(result.assignments) != set(graph):
        raise ValueError("Every virtual register must have a final assignment")
    if result.spills != {
        reg for reg, physical in result.assignments.items() if physical is None
    }:
        raise ValueError("Spills do not match assignments")
    physical_registers = {f"R{i}" for i in range(num_registers)}
    for reg, physical in result.assignments.items():
        if physical is None:
            continue
        if physical not in physical_registers:
            raise ValueError(f"Unknown physical register {physical}")
        if any(result.assignments[n] == physical for n in graph[reg]):
            raise ValueError(f"Interference violation for {reg}")


def greedy_allocate(
    graph: dict[str, set[str]],
    num_registers: int,
    intervals: dict[str, LiveInterval],
    *,
    max_evictions_per_register: int = 2,
    record_trace: bool = True,
    measure_runtime: bool = False,
) -> AllocationResult:
    """Priority scheduling, density weights, eviction, and bounded retry.

    Local ranges use definition order. Ranges spanning more than 2*K
    instructions are promoted and ordered longest first. Eviction requires
    the incoming weight to exceed the sum of all conflicting victim weights.
    """
    if num_registers < 1:
        raise ValueError("num_registers must be positive")
    if max_evictions_per_register < 0:
        raise ValueError("max_evictions_per_register must be nonnegative")
    if set(graph) != set(intervals):
        raise ValueError("Graph and live intervals must contain the same registers")
    for reg, neighbors in graph.items():
        if reg in neighbors or any(
            n not in graph or reg not in graph[n] for n in neighbors
        ):
            raise ValueError("Interference graph must be symmetric without self edges")
        interval = intervals[reg]
        if interval.register != reg or interval.start < 0 or interval.end < interval.start:
            raise ValueError(f"Invalid live interval for {reg}")

    work = WorkCounters()
    work.add("interval_spans", len(intervals))
    lengths = {reg: interval.end - interval.start + 1
               for reg, interval in intervals.items()}
    # Repeated operands in one instruction need only one modeled reload.
    reloads = {}
    for reg, interval in intervals.items():
        work.add("use_entries", len(interval.uses))
        reloads[reg] = len(set(interval.uses))
    work.add("spill_weight_calculations", len(graph))
    weights = {reg: (1 + reloads[reg]) / lengths[reg] for reg in graph}

    def priority(reg: str) -> tuple[int, int, str]:
        work.add("priority_calculations")
        if lengths[reg] > 2 * num_registers:
            return (0, -lengths[reg], reg)
        return (1, intervals[reg].start, reg)

    work.add("physical_register_creations", num_registers)
    state = AllocationState(graph, tuple(f"R{i}" for i in range(num_registers)), work=work)
    queue = [priority(reg) for reg in graph]
    work.add("heap_build_calls")
    work.add("heap_build_items", len(queue))
    heapq.heapify(queue)
    work.add("bookkeeping_initializations", len(graph))
    eviction_counts = dict.fromkeys(graph, 0)
    attempted = set()
    metrics = AllocationMetrics()
    trace = []
    started = perf_counter() if measure_runtime else None

    def record(action: str, reg: str, physical: str | None = None,
               victims: tuple[str, ...] = ()) -> None:
        if record_trace:
            trace.append(AllocationDecision(action, reg, physical, victims))

    def free_register(register: str) -> str | None:
        for physical in state.physical_registers:
            work.add("free_register_probes")
            if not state.conflicts(register, physical):
                return physical
        return None

    def at_eviction_limit(victim: str) -> bool:
        work.add("eviction_limit_checks")
        return eviction_counts[victim] >= max_evictions_per_register

    def read_weight(victim: str) -> float:
        work.add("victim_weight_reads")
        return weights[victim]

    while queue:
        work.heap("pop", len(queue))
        _, _, reg = heapq.heappop(queue)
        metrics.allocation_attempts += 1
        work.add("retry_checks")
        if reg in attempted:
            metrics.retries += 1
            work.add("retries")
            record("retry", reg)
        work.add("attempt_marks")
        attempted.add(reg)

        free = free_register(reg)
        if free is not None:
            state.assign(reg, free)
            record("assign", reg, free)
            continue

        candidates = []
        for index, physical in enumerate(state.physical_registers):
            work.add("candidate_evaluations")
            victims = state.conflicts(reg, physical)
            victim_weight = sum(read_weight(victim) for victim in victims)
            if weights[reg] <= victim_weight:
                continue
            if any(at_eviction_limit(v) for v in victims):
                metrics.eviction_limit_blocks += 1
                continue
            work.add("candidate_records")
            candidates.append((victim_weight, index, physical, victims))

        if candidates:
            work.add("candidate_selection_comparisons", len(candidates) - 1)
            _, _, physical, victims = min(candidates)
            work.add("eviction_decisions")
            for victim in victims:
                state.evict(victim)
                work.add("eviction_count_updates")
                eviction_counts[victim] += 1
                metrics.evictions += 1
                item = priority(victim)
                work.heap("push", len(queue) + 1)
                heapq.heappush(queue, item)
            state.assign(reg, physical)
            record("evict_assign", reg, physical, victims)
        else:
            state.spill(reg)
            record("spill", reg)

    if started is not None:
        metrics.allocation_seconds = perf_counter() - started
    spills = {reg for reg, physical in state.assignments.items() if physical is None}
    metrics.estimated_stores = len(spills)
    metrics.estimated_reloads = sum(reloads[reg] for reg in spills)
    # Unit store/reload costs and unit execution frequencies for this model.
    metrics.weighted_spill_cost = float(
        metrics.estimated_stores + metrics.estimated_reloads
    )
    result = AllocationResult(state.assignments, spills, weights, metrics, trace, work)
    validate_allocation(graph, num_registers, result)
    return result
