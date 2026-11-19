"""Deterministic single-agent beam lookahead over complete allocation moves."""

from dataclasses import dataclass, field, replace
import heapq
from math import fsum

from allocator import AllocationDecision, AllocationMetrics, AllocationResult, AllocationState, validate_allocation
from cost_model import (AllocatorCostTable, ExecutionCostTable, ExecutionProfile,
                        WorkCounters, estimate_spill_penalties)
from instruction import Instruction
from liveness import LiveInterval


@dataclass(frozen=True)
class SearchConfig:
    trigger: str = "conflict_triggered"
    risk: str = "sum"
    depth: int = 2
    width: int = 3
    quiescence_depth: int = 2
    global_work_budget: int = 100_000
    decision_work_budget: int = 10_000
    symmetry_reduction: bool = True

    def __post_init__(self):
        if self.trigger not in ("all_decisions", "conflict_triggered"):
            raise ValueError("Unknown search trigger")
        if self.risk not in ("sum", "max"):
            raise ValueError("Unknown risk aggregation")
        for name in ("depth", "width", "quiescence_depth", "global_work_budget", "decision_work_budget"):
            value = getattr(self, name)
            minimum = 1 if name in ("depth", "width") else 0
            if isinstance(value, bool) or not isinstance(value, int) or value < minimum:
                raise ValueError(f"{name} must be an integer >= {minimum}")


@dataclass
class SearchMetrics:
    search_invocations: int = 0
    speculative_nodes: int = 0
    speculative_evictions: int = 0
    speculative_retries: int = 0
    quiescence_expansions: int = 0
    discarded_nodes: int = 0
    symmetry_reductions: int = 0
    budget_exhaustions: int = 0
    fallback_decisions: int = 0


@dataclass
class SearchAllocationResult(AllocationResult):
    search: SearchMetrics = field(default_factory=SearchMetrics)


class BudgetExhausted(Exception):
    pass


class SearchWork(WorkCounters):
    """One monotonic ledger; only admitted speculative AWU consumes the budget.

    Mandatory setup, trigger/budget-entry checks, and legal fallback/commit work
    remain counted but are not abortable. Counter bookkeeping is not modeled.
    """
    def __init__(self):
        super().__init__()
        self.prices = AllocatorCostTable().coefficients
        self.search_spent = 0.0
        self.decision_spent = 0.0
        self.active = False
        self.global_limit = self.decision_limit = 0

    def add(self, operation, count=1):
        if isinstance(count, bool) or not isinstance(count, int) or count < 0:
            raise ValueError("Work quantities must be nonnegative integers")
        charge = self.prices[operation] * count
        if self.active:
            if (self.search_spent + charge > self.global_limit
                    or self.decision_spent + charge > self.decision_limit):
                raise BudgetExhausted
            self.search_spent += charge
            self.decision_spent += charge
        super().add(operation, count)

    def begin(self, config):
        self.add("budget_checks")
        self.decision_spent = 0
        self.global_limit = config.global_work_budget
        self.decision_limit = config.decision_work_budget
        if self.search_spent >= self.global_limit or self.decision_limit == 0:
            raise BudgetExhausted
        self.active = True


@dataclass(frozen=True)
class Move:
    physical: str | None
    victims: tuple[str, ...] = ()


@dataclass
class SearchState:
    assignments: dict[str, str | None]
    queue: list[tuple[int, int, str]]
    eviction_counts: dict[str, int]
    attempted: set[str] = field(default_factory=set)
    unresolved: set[str] = field(default_factory=set)
    metrics: AllocationMetrics = field(default_factory=AllocationMetrics)


class SearchEnvironment:
    """Read-only problem data plus shared work/statistics, never branch counters."""
    def __init__(self, graph, intervals, physical, weights, penalties, config, cap, work=None):
        self.graph, self.intervals, self.physical = graph, intervals, physical
        self.weights, self.penalties, self.config, self.cap = weights, penalties, config, cap
        self.work = SearchWork() if work is None else work
        self.stats = SearchMetrics()
        self.neighbors = {}
        for reg, neighbors in graph.items():
            n = len(neighbors)
            self.work.add("neighbor_order_units", n * (n - 1).bit_length() if n else 0)
            self.neighbors[reg] = tuple(sorted(neighbors))

    def priority(self, reg):
        self.work.add("priority_calculations")
        interval = self.intervals[reg]
        length = interval.end - interval.start + 1
        return (0, -length, reg) if length > 2 * len(self.physical) else (1, interval.start, reg)

    def placement(self, state):
        return AllocationState(self.graph, self.physical, state.assignments, self.work)

    def clone(self, state):
        self.work.add("state_clone_calls")
        size = (len(state.assignments) + len(state.queue) + len(state.eviction_counts)
                + len(state.attempted) + len(state.unresolved) + len(vars(state.metrics)))
        self.work.add("state_clone_entries", size)
        return SearchState(state.assignments.copy(), state.queue.copy(), state.eviction_counts.copy(),
                           state.attempted.copy(), state.unresolved.copy(), replace(state.metrics))

    def eligible(self, state, reg, victims):
        self.work.add("candidate_evaluations")
        def weight(v):
            self.work.add("victim_weight_reads")
            return self.weights[v]
        cost = sum(weight(v) for v in victims)
        if self.weights[reg] <= cost:
            return False, cost
        for victim in victims:
            self.work.add("eviction_limit_checks")
            if state.eviction_counts[victim] >= self.cap:
                return False, cost
        return True, cost

    def free_register(self, state, reg):
        placement = self.placement(state)
        for physical in self.physical:
            self.work.add("free_register_probes")
            if not placement.conflicts(reg, physical):
                return physical
        return None

    def actions(self, state, reg, symmetry=True):
        placement = self.placement(state)
        occupied = set()
        if symmetry and self.config.symmetry_reduction:
            for physical in state.assignments.values():
                self.work.add("symmetry_entries")
                if physical is not None:
                    occupied.add(physical)
        used_empty = False
        moves = []
        for physical in self.physical:
            self.work.add("action_candidates")
            victims = placement.conflicts(reg, physical)
            if victims:
                if not self.eligible(state, reg, victims)[0]:
                    continue
            elif symmetry and self.config.symmetry_reduction:
                self.work.add("symmetry_checks")
                if physical not in occupied:
                    if used_empty:
                        self.stats.symmetry_reductions += 1
                        continue
                    used_empty = True
            moves.append(Move(physical, victims))
        self.work.add("action_candidates")
        moves.append(Move(None))
        return moves

    def displacement(self, state, reg, move):
        """Static overlay only. No allocation recursion and no state mutation."""
        risks = []
        removed = set(move.victims)
        self.work.add("evaluation_features", len(move.victims))
        for victim in move.victims:
            recoverable = False
            for physical in self.physical:
                self.work.add("conflict_queries")
                blocked = False
                for neighbor in self.neighbors[victim]:
                    self.work.add("neighbor_inspections")
                    assigned = (move.physical if neighbor == reg else
                                None if neighbor in removed else state.assignments.get(neighbor))
                    if assigned == physical:
                        blocked = True
                        break
                if not blocked:
                    recoverable = True
                    break
            if not recoverable:
                risks.append(self.penalties[victim])
        return fsum(risks)

    def evaluate(self, state):
        committed = []
        for reg, physical in state.assignments.items():
            self.work.add("evaluation_features")
            if physical is None:
                committed.append(self.penalties[reg])
        risks = []
        # Queue order is irrelevant to the aggregate; sorting makes feature
        # inspection deterministic. Every pending value occurs exactly once.
        n = len(state.queue)
        self.work.add("evaluation_order_units", n * (n - 1).bit_length() if n else 0)
        for _, _, reg in sorted(state.queue):
            self.work.add("evaluation_features")
            if self.free_register(state, reg) is not None:
                risks.append(0.0)
                continue
            risk = self.penalties[reg]
            for move in self.actions(state, reg, symmetry=False):
                if move.physical is not None:
                    risk = min(risk, self.displacement(state, reg, move))
            risks.append(risk)
        return fsum(committed) + (fsum(risks) if self.config.risk == "sum" else max(risks, default=0))

    def ordered_moves(self, state):
        reg = state.queue[0][2]
        ranked = []
        for index, move in enumerate(self.actions(state, reg)):
            self.work.add("move_order_features")
            # Spill has no protection benefit; assignment protects C(reg).
            cost = self.penalties[reg] if move.physical is None else self.displacement(state, reg, move) - self.penalties[reg]
            ranked.append((cost, index, move))
        n = len(ranked)
        self.work.add("move_order_units", n * (n - 1).bit_length() if n else 0)
        return [entry[2] for entry in sorted(ranked)]

    def transaction(self, parent, move, speculative=False):
        """Return a complete child, or fail without changing parent.

        Budget interruption may discard a private partial child; such a child
        is never evaluated, returned, or committed. Work is never rolled back.
        """
        reg = parent.queue[0][2]
        if move.physical is None:
            if move.victims:
                raise ValueError("Spill cannot evict victims")
        else:
            for candidate in self.physical:
                self.work.add("physical_register_comparisons")
                if candidate == move.physical:
                    break
            else:
                raise ValueError("Unknown physical register")
            victims = self.placement(parent).conflicts(reg, move.physical)
            if victims != move.victims or (victims and not self.eligible(parent, reg, victims)[0]):
                raise ValueError("Stale or illegal eviction transaction")
        child = self.clone(parent)
        placement = self.placement(child)
        self.work.heap("pop", len(child.queue))
        heapq.heappop(child.queue)
        child.metrics.allocation_attempts += 1
        self.work.add("retry_checks")
        if reg in child.attempted:
            child.metrics.retries += 1
            self.work.add("retries")
            if speculative:
                self.stats.speculative_retries += 1
        self.work.add("attempt_marks")
        child.attempted.add(reg)
        self.work.add("obligation_updates")
        child.unresolved.discard(reg)
        if move.physical is None:
            placement.spill(reg)
        else:
            if move.victims:
                self.work.add("eviction_decisions")
            for victim in move.victims:
                placement.evict(victim)
                self.work.add("eviction_count_updates")
                child.eviction_counts[victim] += 1
                child.metrics.evictions += 1
                if speculative:
                    self.stats.speculative_evictions += 1
                item = self.priority(victim)
                self.work.heap("push", len(child.queue) + 1)
                heapq.heappush(child.queue, item)
                self.work.add("obligation_updates")
                child.unresolved.add(victim)
            placement.assign(reg, move.physical)
        if speculative:
            self.stats.speculative_nodes += 1
        return child

    def greedy_move(self, state):
        reg = state.queue[0][2]
        free = self.free_register(state, reg)
        if free is not None:
            return Move(free)
        candidates = []
        for index, physical in enumerate(self.physical):
            victims = self.placement(state).conflicts(reg, physical)
            eligible, weight = self.eligible(state, reg, victims)
            if eligible:
                self.work.add("candidate_records")
                candidates.append((weight, index, Move(physical, victims)))
        if not candidates:
            return Move(None)
        self.work.add("candidate_selection_comparisons", len(candidates) - 1)
        return min(candidates, key=lambda item: item[:2])[2]

    def select(self, state):
        """Return the selected root child, never a speculative descendant."""
        self.stats.search_invocations += 1
        try:
            self.work.begin(self.config)
            # Entries: score, deterministic serial, leaf, first completed child,
            # root move. Branch metadata is never part of score comparisons.
            beam = [(0, 0, state, None, None)]
            serial = 0

            def retain(entries):
                n = len(entries)
                self.work.add("beam_sort_units", n * (n - 1).bit_length() if n else 0)
                self.work.add("pruning_tests", n)
                ordered = sorted(entries, key=lambda entry: entry[:2])
                self.stats.discarded_nodes += max(0, n - self.config.width)
                return ordered[:self.config.width]

            def expand(entry, quiescence=False):
                nonlocal serial
                _, _, leaf, root, root_move = entry
                self.work.add("budget_checks")
                self.work.add("search_expansions")
                if quiescence:
                    self.work.add("quiescence_expansions")
                    self.stats.quiescence_expansions += 1
                children = []
                for move in self.ordered_moves(leaf):
                    child = self.transaction(leaf, move, speculative=True)
                    score = self.evaluate(child)
                    serial += 1
                    children.append((score, serial, child, child if root is None else root,
                                     move if root is None else root_move))
                return children

            for _ in range(self.config.depth):
                children = []
                for entry in beam:
                    children.extend(expand(entry) if entry[2].queue else [entry])
                beam = retain(children)
            for _ in range(self.config.quiescence_depth):
                children, active = [], False
                for entry in beam:
                    self.work.add("quiescence_checks")
                    leaf = entry[2]
                    if leaf.queue and leaf.queue[0][2] in leaf.unresolved:
                        active = True
                        children.extend(expand(entry, quiescence=True))
                    else:
                        children.append(entry)
                if not active:
                    break
                beam = retain(children)
            self.work.add("candidate_selection_comparisons", len(beam) - 1)
            best = min(beam, key=lambda entry: entry[:2])
            return best[3], best[4]
        except BudgetExhausted:
            self.stats.budget_exhaustions += 1
        finally:
            self.work.active = False
        self.stats.fallback_decisions += 1
        move = self.greedy_move(state)
        return self.transaction(state, move), move


def search_allocate(
    graph: dict[str, set[str]], num_registers: int, intervals: dict[str, LiveInterval],
    *, program: list[Instruction], execution_profile: ExecutionProfile | None = None,
    execution_costs: ExecutionCostTable | None = None, config: SearchConfig | None = None,
    max_evictions_per_register: int = 2, record_trace: bool = True,
) -> SearchAllocationResult:
    config = SearchConfig() if config is None else config
    if isinstance(num_registers, bool) or not isinstance(num_registers, int) or num_registers < 1:
        raise ValueError("num_registers must be a positive integer")
    if isinstance(max_evictions_per_register, bool) or not isinstance(max_evictions_per_register, int) or max_evictions_per_register < 0:
        raise ValueError("Eviction cap must be a nonnegative integer")
    if set(graph) != set(intervals):
        raise ValueError("Graph and intervals must match")
    for reg, neighbors in graph.items():
        if reg in neighbors or any(n not in graph or reg not in graph[n] for n in neighbors):
            raise ValueError("Graph must be symmetric without self edges")
        interval = intervals[reg]
        if interval.register != reg or interval.start < 0 or interval.end < interval.start:
            raise ValueError("Invalid interval")
    work = SearchWork()
    frequencies = ExecutionProfile.uniform(len(program)) if execution_profile is None else execution_profile
    costs = ExecutionCostTable() if execution_costs is None else execution_costs
    penalties = estimate_spill_penalties(program, frequencies, costs, work)
    if set(penalties) != set(graph):
        raise ValueError("Program definitions and graph must match")
    work.add("interval_spans", len(intervals))
    reloads, weights = {}, {}
    for reg, interval in intervals.items():
        work.add("use_entries", len(interval.uses))
        reloads[reg] = len(set(interval.uses))
        work.add("spill_weight_calculations")
        weights[reg] = (1 + reloads[reg]) / (interval.end - interval.start + 1)
    physical = tuple(f"R{i}" for i in range(num_registers))
    work.add("physical_register_creations", num_registers)
    env = SearchEnvironment(graph, intervals, physical, weights, penalties, config, max_evictions_per_register, work)
    queue = [env.priority(reg) for reg in graph]
    work.add("heap_build_calls")
    work.add("heap_build_items", len(queue))
    heapq.heapify(queue)
    work.add("bookkeeping_initializations", len(graph))
    state = SearchState({}, queue, dict.fromkeys(graph, 0))
    trace = []
    while state.queue:
        reg = state.queue[0][2]
        retry = reg in state.attempted
        work.add("trigger_checks")
        free = env.free_register(state, reg) if config.trigger == "conflict_triggered" else None
        if free is not None:
            move = Move(free)
            child = env.transaction(state, move)
        else:
            child, move = env.select(state)
        work.add("commit_operations")
        if record_trace:
            if retry:
                trace.append(AllocationDecision("retry", reg))
            action = "spill" if move.physical is None else "evict_assign" if move.victims else "assign"
            trace.append(AllocationDecision(action, reg, move.physical, move.victims))
        state = child
    spills = {reg for reg, physical in state.assignments.items() if physical is None}
    state.metrics.estimated_stores = len(spills)
    state.metrics.estimated_reloads = sum(reloads[reg] for reg in spills)
    state.metrics.weighted_spill_cost = float(len(spills) + state.metrics.estimated_reloads)
    result = SearchAllocationResult(state.assignments, spills, weights, state.metrics, trace, work, env.stats)
    validate_allocation(graph, num_registers, result)
    return result
