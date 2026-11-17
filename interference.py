from itertools import combinations
from liveness import LivenessResult


def build_interference_graph(
    result: LivenessResult
) -> dict[str, set[str]]:

    # Create one node for every virtual register.
    graph = {
        register: set()
        for register in result.intervals
    }

    def add_edge(a: str, b: str):
        if a != b:
            graph[a].add(b)
            graph[b].add(a)

    # Registers simultaneously live at an instruction
    # boundary cannot share a physical register.
    for live_set in result.live_in + result.live_out:
        for a, b in combinations(sorted(live_set), 2):
            add_edge(a, b)

    # Even an unused destination writes a register and must not clobber a
    # different value live after the instruction. Sources are read first.
    for defs, live_out in zip(result.defs, result.live_out):
        for dest in defs:
            for live in live_out:
                add_edge(dest, live)

    return graph
