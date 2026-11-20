"""Independent exact diagnostic solvers; never included in allocator AWU/ATU.

    Fraction prices optimize the supplied numeric penalties exactly, including
    their binary-float representation. Work limits are diagnostic operation
    bounds, not a calibrated estimate of arithmetic execution time.
"""

from collections import Counter
from dataclasses import dataclass, field
from fractions import Fraction
import heapq
from numbers import Real

from interval_model import validate_representation


@dataclass(frozen=True)
class OracleLimits:
    max_work: int = 1_000_000
    max_network_nodes: int = 20_000
    max_network_edges: int = 100_000  # includes residual reverse edges
    max_frontier: int = 20_000

    def __post_init__(self):
        for value in vars(self).values():
            if type(value) is not int or value < 0:
                raise ValueError("Oracle resource limits must be nonnegative integers")


class LimitReached(Exception):
    pass


class Meter:
    def __init__(self, limits):
        self.limits, self.counts, self.total = limits, Counter(), 0

    def tick(self, name, count=1):
        if self.total + count > self.limits.max_work:
            raise LimitReached("work_limit")
        self.total += count
        self.counts[name] += count


@dataclass
class OracleResult:
    method: str
    status: str
    proven: bool
    reason: str
    assignments: dict[str, str | None]
    spills: set[str]
    incumbent_exact: Fraction | None
    optimum_exact: Fraction | None = None
    lower_bound: float = 0.0
    work: dict[str, int] = field(default_factory=dict)
    network_nodes: int = 0
    network_edges: int = 0

    @property
    def incumbent_cost(self):
        return float(self.incumbent_exact) if self.incumbent_exact is not None else None

    @property
    def optimum_cost(self):
        return float(self.optimum_exact) if self.optimum_exact is not None else None


def _inputs(graph, penalties, k):
    if type(k) is not int or k < 1 or set(graph) != set(penalties):
        raise ValueError("Positive integer K and matching penalty/graph vertices required")
    prices = {}
    for reg, value in penalties.items():
        if not isinstance(reg, str):
            raise ValueError("Virtual register identifiers must be strings")
        if isinstance(value, bool) or not isinstance(value, Real):
            raise ValueError("Invalid penalty")
        try:
            price = Fraction(value)
        except (ValueError, TypeError, OverflowError) as exc:
            raise ValueError("Finite nonnegative penalties required") from exc
        if price < 0:
            raise ValueError("Finite nonnegative penalties required")
        prices[reg] = price
    return prices


def _finish(result, meter, status, reason=""):
    result.status, result.proven, result.reason = status, status == "optimal", reason
    result.work = dict(meter.counts)
    if result.proven:
        result.optimum_exact = result.incumbent_exact
        result.lower_bound = result.incumbent_cost
    return result


def _witness(intervals, kept, k, meter):
    assignments = dict.fromkeys(intervals, None)
    busy, free = [], list(range(min(k, len(intervals))))
    heapq.heapify(free)
    for reg in sorted(kept, key=lambda r: (intervals[r][0], intervals[r][1], r)):
        meter.tick("witness_vertices")
        start, end = intervals[reg]
        while busy and busy[0][0] <= start:
            meter.tick("witness_releases")
            _, color = heapq.heappop(busy)
            heapq.heappush(free, color)
        if not free:
            raise AssertionError("Flow selection exceeded register capacity")
        color = heapq.heappop(free)
        assignments[reg] = f"R{color}"
        heapq.heappush(busy, (end, color))
    return assignments


def solve_interval(graph, intervals, penalties, k, limits=None):
    """Capacity-K time-expanded min-cost flow, with exact rational costs.

    Graph/geometry equality is validated before interval structure is assumed.
    An incomplete solve retains only its last fully constructed legal witness.
    """
    limits = OracleLimits() if limits is None else limits
    meter = Meter(limits)
    prices = _inputs(graph, penalties, k)
    result = OracleResult("interval_flow", "incomplete", False, "", dict.fromkeys(graph, None),
                          set(graph), sum(prices.values(), Fraction()))
    try:
        validate_representation(graph, intervals, meter.tick)
        if not graph:
            return _finish(result, meter, "optimal")
        points = set()
        for start, end in intervals.values():
            meter.tick("timeline_endpoints", 2)
            points.update((start, end))
        points = sorted(points)
        result.network_nodes = len(points)
        result.network_edges = 2 * (len(points) - 1 + len(intervals))
        if len(points) > limits.max_network_nodes:
            raise LimitReached("network_node_limit")
        if result.network_edges > limits.max_network_edges:
            raise LimitReached("network_edge_limit")
        indices = {point: i for i, point in enumerate(points)}
        network = [[] for _ in points]
        def edge(a, b, capacity, cost):
            meter.tick("network_edges", 2)
            forward = [b, len(network[b]), capacity, cost]
            backward = [a, len(network[a]), 0, -cost]
            network[a].append(forward)
            network[b].append(backward)
            return forward
        capacity = min(k, len(graph))
        for i in range(len(points) - 1):
            edge(i, i + 1, capacity, Fraction())
        shortcuts = {reg: edge(indices[start], indices[end], 1, -prices[reg])
                     for reg, (start, end) in sorted(intervals.items())}
        sent = 0
        while sent < capacity:
            meter.tick("augmentations")
            distance, previous = [None] * len(points), [None] * len(points)
            distance[0] = Fraction()
            # Bellman-Ford handles negative interval costs and residual edges.
            for _ in range(len(points) - 1):
                changed = False
                for a, edges in enumerate(network):
                    if distance[a] is None:
                        continue
                    for index, (b, reverse, residual, cost) in enumerate(edges):
                        meter.tick("residual_edge_inspections")
                        if residual and (distance[b] is None or distance[a] + cost < distance[b]):
                            distance[b], previous[b] = distance[a] + cost, (a, index)
                            changed = True
                if not changed:
                    break
            path, b, amount = [], len(points) - 1, capacity - sent
            while b:
                meter.tick("path_edges")
                a, index = previous[b]
                path.append((a, index))
                amount = min(amount, network[a][index][2])
                b = a
            for a, index in path:
                meter.tick("flow_updates")
                forward = network[a][index]
                forward[2] -= amount
                network[forward[0]][forward[1]][2] += amount
            sent += amount
            kept = {reg for reg, shortcut in shortcuts.items() if shortcut[2] == 0}
            assignments = _witness(intervals, kept, k, meter)
            spills = set(graph) - kept
            incumbent = sum((prices[r] for r in spills), Fraction())
            result.assignments, result.spills, result.incumbent_exact = assignments, spills, incumbent
        return _finish(result, meter, "optimal")
    except LimitReached as exc:
        return _finish(result, meter, "incomplete", str(exc))
    except ValueError as exc:
        result.assignments, result.spills, result.incumbent_exact = {}, set(), None
        return _finish(result, meter, "unsupported", str(exc))


def solve_exhaustive(graph, penalties, k, limits=None):
    """Independent generic graph reference: enumerate colors/spills, not intervals.

    Only accumulated nonnegative spill cost is used for exact pruning.
    Permutations of unused colors are equivalent. There is no N cutoff.
    """
    limits = OracleLimits() if limits is None else limits
    meter = Meter(limits)
    prices = _inputs(graph, penalties, k)
    result = OracleResult("exhaustive_reference", "incomplete", False, "", dict.fromkeys(graph, None),
                          set(graph), sum(prices.values(), Fraction()))
    try:
        for reg, neighbors in graph.items():
            for other in neighbors:
                meter.tick("reference_graph_checks")
                if other == reg or other not in graph or reg not in graph[other]:
                    raise ValueError("Invalid graph")
        order = sorted(graph, key=lambda r: (-len(graph[r]), -prices[r], r))
        stack = [(0, {}, 0, Fraction())]
        if len(stack) > limits.max_frontier:
            raise LimitReached("frontier_limit")
        while stack:
            meter.tick("reference_states")
            position, assignments, used, cost = stack.pop()
            if cost >= result.incumbent_exact:
                continue
            if position == len(order):
                result.assignments = assignments
                result.spills = {r for r, color in assignments.items() if color is None}
                result.incumbent_exact = cost
                continue
            reg = order[position]
            forbidden = set()
            for other in sorted(graph[reg]):
                meter.tick("reference_neighbor_checks")
                if assignments.get(other) is not None:
                    forbidden.add(assignments[other])
            choices = [None] + [f"R{i}" for i in reversed(range(min(used + 1, k))) if f"R{i}" not in forbidden]
            for color in choices:
                meter.tick("reference_copied_entries", len(assignments) + 1)
                child = dict(assignments, **{reg: color})
                stack.append((position + 1, child, used + (color == f"R{used}"),
                              cost + (prices[reg] if color is None else 0)))
                if len(stack) > limits.max_frontier:
                    raise LimitReached("frontier_limit")
        return _finish(result, meter, "optimal")
    except LimitReached as exc:
        return _finish(result, meter, "incomplete", str(exc))
    except ValueError as exc:
        result.assignments, result.spills, result.incumbent_exact = {}, set(), None
        return _finish(result, meter, "unsupported", str(exc))
