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

    return graph