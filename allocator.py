from dataclasses import dataclass


@dataclass
class AllocationResult:
    assignments: dict[str, str | None]
    spills: set[str]


def greedy_allocate(
    graph: dict[str, set[str]],
    num_registers: int
) -> AllocationResult:
    if num_registers < 1:
        raise ValueError("num_registers must be positive")

    physical_registers = [
        f"R{i}" for i in range(num_registers)
    ]

    assignments = {}
    spills = set()

    # Prioritize registers with more interference.
    order = sorted(
        graph,
        key=lambda reg: (-len(graph[reg]), reg)
    )

    for reg in order:
        # Physical registers used by allocated neighbors.
        unavailable = {
            assignments[neighbor]
            for neighbor in graph[reg]
            if neighbor in assignments
            and assignments[neighbor] is not None
        }

        # Choose the first available physical register.
        chosen = next(
            (r for r in physical_registers
             if r not in unavailable),
            None
        )

        assignments[reg] = chosen

        if chosen is None:
            spills.add(reg)

    return AllocationResult(assignments, spills)