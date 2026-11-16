from pathlib import Path
from parser import parse_assembly
from liveness import analyze_liveness
from interference import build_interference_graph
from allocator import greedy_allocate


def format_set(values: set[str]) -> str:
    return "{" + ", ".join(sorted(values)) + "}"


def main():
    assembly_file = Path(__file__).parent / "program.asm"
    program = parse_assembly(assembly_file)
    result = analyze_liveness(program)

    print("=== Program ===")
    for i, instruction in enumerate(program):
        print(f"{i}: {instruction}")

    print("\n=== Live Intervals ===")
    print(f"{'Register':<12}{'Start':<10}{'End':<10}{'Uses':<10}")
    for interval in result.intervals.values():
        print(
            f"{interval.register:<12}"
            f"{interval.start:<10}"
            f"{interval.end:<10}"
            f"{interval.use_count:<10}"
        )

    print("\n=== Instruction Liveness ===")
    for i, instruction in enumerate(program):
        print(f"\n{i}: {instruction}")
        print(f"  USE:      {format_set(result.use[i])}")
        print(f"  DEF:      {format_set(result.defs[i])}")
        print(f"  LIVE_IN:  {format_set(result.live_in[i])}")
        print(f"  LIVE_OUT: {format_set(result.live_out[i])}")


    graph = build_interference_graph(result)

    print("\n=== Interference Graph ===")
    for register, neighbors in graph.items():
        print(f"{register}: {sorted(neighbors)}")


    allocation = greedy_allocate(graph, num_registers=2)

    print("\n=== Greedy Register Allocation ===")

    for reg, physical in sorted(allocation.assignments.items()):
        assigned = physical if physical is not None else "SPILL"
        print(f"{reg} -> {assigned}")

    print(f"\nSpilled registers: {sorted(allocation.spills)}")


if __name__ == "__main__":
    main()