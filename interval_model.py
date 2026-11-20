"""Read/write event geometry for the existing single-definition frontend."""

from liveness import LivenessResult


def refined_intervals(liveness: LivenessResult) -> dict[str, tuple[int, int]]:
    """Half-open intervals: write at 2*i+1, last read at 2*j.

    The exclusive end is 2*j+1. Dead definitions occupy [write, write+1).
    These are diagnostic metadata, not replacements for allocator priorities.
    """
    return {reg: (2 * value.start + 1,
                  2 * max(value.uses) + 1 if value.uses else 2 * value.start + 2)
            for reg, value in liveness.intervals.items()}


def peak_register_pressure(liveness: LivenessResult) -> int:
    reads = max(map(len, liveness.live_in), default=0)
    writes = max((len(out | defs) for out, defs in zip(liveness.live_out, liveness.defs)), default=0)
    return max(reads, writes)


def validate_representation(graph, intervals, tick=lambda name, count=1: None):
    """Verify exact graph equality, not just absence of missing edges."""
    if set(graph) != set(intervals):
        raise ValueError("Graph and interval vertices differ")
    for reg, (start, end) in intervals.items():
        tick("validation_vertices")
        if type(start) is not int or type(end) is not int or start < 0 or end <= start:
            raise ValueError("Intervals must be nonempty half-open integer ranges")
        for neighbor in graph[reg]:
            tick("validation_edges")
            if neighbor == reg or neighbor not in graph or reg not in graph[neighbor]:
                raise ValueError("Invalid undirected interference graph")
    active = []
    for reg in sorted(graph, key=lambda r: (intervals[r][0], intervals[r][1], r)):
        start, end = intervals[reg]
        survivors = []
        for previous in active:
            tick("overlap_checks")
            if intervals[previous][1] > start:
                survivors.append(previous)
                if previous not in graph[reg]:
                    raise ValueError("Interval overlap missing from interference graph")
        active = survivors
        active.append(reg)
    for reg, neighbors in graph.items():
        for neighbor in neighbors:
            tick("edge_geometry_checks")
            if max(intervals[reg][0], intervals[neighbor][0]) >= min(intervals[reg][1], intervals[neighbor][1]):
                raise ValueError("Graph edge has no interval overlap")


def structural_features(graph, intervals):
    validate_representation(graph, intervals)
    components, seen = [], set()
    for reg in graph:
        if reg in seen:
            continue
        stack, component = [reg], set()
        while stack:
            value = stack.pop()
            if value not in component:
                component.add(value)
                stack.extend(graph[value] - component)
        seen.update(component)
        components.append(component)
    cliques = {frozenset(r for r, (a, b) in intervals.items() if a <= point < b)
               for point in {a for a, _ in intervals.values()}}
    maximal = [c for c in cliques if c and not any(c < other for other in cliques)]
    partial = nested = False
    values = list(intervals.values())
    for a, b in values:
        for c, d in values:
            partial |= a < c < b < d
            nested |= a < c and d < b
    return {
        "components": len(components),
        "cluster_graph": all(all(graph[v] == component - {v} for v in component) for component in components),
        "partial_overlap": partial, "nested": nested, "maximal_cliques": len(maximal),
        "shared_clique_peaks": any(a != b and a & b for a in maximal for b in maximal),
        "max_clique_size": max(map(len, maximal), default=0),
    }
