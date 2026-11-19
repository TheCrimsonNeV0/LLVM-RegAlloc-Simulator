import argparse
from dataclasses import replace
from pathlib import Path
from parser import parse_assembly
from liveness import analyze_liveness
from interference import build_interference_graph
from allocator import greedy_allocate
from cost_model import AllocatorCostTable, ExecutionProfile, estimate_execution_cost
from timing_model import compare_allocations, estimate_timing, load_timing_profiles, workload_fingerprint
from search_allocator import SearchConfig, search_allocate


def format_set(values: set[str]) -> str:
    return "{" + ", ".join(sorted(values)) + "}"


def compare_variants(program, liveness, graph, profile, frequencies, config, runs, record_trace):
    """Five policies, one immutable problem/profile; no speculative ECU charges."""
    allocations = [("greedy", greedy_allocate(graph, profile.num_registers,
                    liveness.intervals, record_trace=record_trace))]
    for trigger in ("all_decisions", "conflict_triggered"):
        for risk in ("sum", "max"):
            variant = replace(config, trigger=trigger, risk=risk)
            allocations.append((f"{trigger}/{risk}", search_allocate(
                graph, profile.num_registers, liveness.intervals, program=program,
                execution_profile=frequencies, execution_costs=profile.execution_costs,
                config=variant, record_trace=record_trace)))
    baseline = None
    compatible = profile.unit == "analytical_time" or (
        profile.allocator_clock_ghz is not None and profile.target_clock_ghz is not None)
    unit = "ATU" if profile.unit == "analytical_time" else "cycles"
    total_unit = "ATU" if profile.unit == "analytical_time" else "microseconds"
    print(f"\n=== Five-Variant Comparison: {profile.name}, K={profile.num_registers}, R={runs} ===")
    print(profile.description)
    print(f"variant | spills | ECU | AWU | allocation {unit} | speculative nodes | Q expansions | total {total_unit}")
    for name, allocation in allocations:
        execution = estimate_execution_cost(program, allocation, frequencies)
        timing = estimate_timing(allocation.work, execution, profile,
                  workload_id=workload_fingerprint(program), execution_profile=frequencies,
                  num_registers=profile.num_registers)
        stats = getattr(allocation, "search", None)
        total = f"{timing.total_for_runs(runs):.9g}" if compatible else "unavailable"
        print(f"{name} | {sorted(allocation.spills)} | {execution.allocation_overhead_ecu:g} | "
              f"{AllocatorCostTable().estimate(allocation.work):g} | {timing.allocation_cost:g} | "
              f"{stats.speculative_nodes if stats else 0} | "
              f"{stats.quiescence_expansions if stats else 0} | {total}")
        print(f"  allocations: {dict(sorted(allocation.assignments.items()))}")
        print(f"  committed attempts/evictions/retries: {allocation.metrics.allocation_attempts}/"
              f"{allocation.metrics.evictions}/{allocation.metrics.retries}")
        if stats:
            print(f"  search statistics: {stats}")
        if baseline is None:
            baseline = timing
        elif compatible:
            comparison = compare_allocations(baseline, timing, runs)
            print(f"  versus Greedy: {comparison.status}; break-even R={comparison.break_even_runs}; "
                  f"strictly better from R={comparison.strictly_better_from}")
        if record_trace:
            print(f"  committed trace: {allocation.trace}")
    print("Totals exclude common preprocessing and original-program costs; timing is hypothetical.")


def main(argv=()):
    # Empty argv keeps existing programmatic main() calls independent of the
    # host process's arguments; the script entry point passes None for sys.argv.
    cli = argparse.ArgumentParser(description="Analytical register-allocation simulation")
    cli.add_argument("--config", type=Path, default=Path(__file__).with_name("timing_profiles.json"))
    cli.add_argument("--profile", default="baseline")
    cli.add_argument("--runs", type=int, default=1, help="Nonnegative program execution count")
    cli.add_argument("--frequency", type=float, default=1, help="Expected executions per instruction per invocation")
    cli.add_argument("--no-trace", action="store_true")
    cli.add_argument("--allocator", choices=("greedy", "search", "all"), default="greedy")
    cli.add_argument("--trigger", choices=("all_decisions", "conflict_triggered"), default="conflict_triggered")
    cli.add_argument("--risk", choices=("sum", "max"), default="sum")
    cli.add_argument("--depth", type=int, default=2)
    cli.add_argument("--width", type=int, default=3)
    cli.add_argument("--quiescence-depth", type=int, default=2)
    cli.add_argument("--search-work-budget", type=int, default=100_000)
    cli.add_argument("--decision-work-budget", type=int, default=10_000)
    args = cli.parse_args(argv)
    try:
        profiles = load_timing_profiles(args.config)
        if args.profile not in profiles:
            raise ValueError(f"Unknown profile {args.profile}; choose from {', '.join(profiles)}")
        if args.runs < 0:
            raise ValueError("Execution count must be nonnegative")
        profile = profiles[args.profile]
        search_config = SearchConfig(args.trigger, args.risk, args.depth, args.width,
                       args.quiescence_depth, args.search_work_budget, args.decision_work_budget)
    except (OSError, ValueError) as exc:
        cli.error(str(exc))
    assembly_file = Path(__file__).parent / "program.asm"
    program = parse_assembly(assembly_file)
    result = analyze_liveness(program)
    try:
        execution_profile = ExecutionProfile.uniform(len(program), args.frequency)
    except ValueError as exc:
        cli.error(str(exc))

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


    if args.allocator == "all":
        try:
            compare_variants(program, result, graph, profile, execution_profile,
                             search_config, args.runs, not args.no_trace)
        except ValueError as exc:
            cli.error(str(exc))
        return
    if args.allocator == "search":
        allocation = search_allocate(graph, profile.num_registers, result.intervals,
                     program=program, execution_profile=execution_profile,
                     execution_costs=profile.execution_costs, config=search_config,
                     record_trace=not args.no_trace)
    else:
        allocation = greedy_allocate(graph, num_registers=profile.num_registers,
                                     intervals=result.intervals, record_trace=not args.no_trace)

    print("\n=== LLVM-Inspired Greedy Register Allocation ===" if args.allocator == "greedy"
          else f"\n=== Bounded Search: {args.trigger}/{args.risk} ===")
    if args.allocator == "search":
        print(allocation.search)

    for reg, physical in sorted(allocation.assignments.items()):
        assigned = physical if physical is not None else "SPILL"
        print(f"{reg} -> {assigned}")

    print(f"\nSpilled registers: {sorted(allocation.spills)}")
    metrics = allocation.metrics
    print(f"Estimated stores / reloads: {metrics.estimated_stores} / {metrics.estimated_reloads}")
    print(f"Attempts / evictions / retries: {metrics.allocation_attempts} / "
          f"{metrics.evictions} / {metrics.retries}")
    execution = estimate_execution_cost(program, allocation, execution_profile)
    print("\n=== Modeled Execution Overhead (unit ECU costs) ===")
    for operation, static in execution.allocation_static_counts.items():
        print(f"{operation}: static={static}, "
              f"expected_dynamic={execution.allocation_dynamic_counts[operation]:g}, "
              f"ECU={execution.overhead_ecu_by_operation[operation]:g}")
    print(f"Allocation-induced overhead: {execution.allocation_overhead_ecu:g} ECU")
    print("Original-program cost: unspecified (no opcode cost table)")
    allocator_costs = AllocatorCostTable()
    print("\n=== Modeled Allocator Work ===")
    for operation, awu in sorted(allocator_costs.breakdown(allocation.work).items()):
        print(f"{operation}: quantity={allocation.work.counts[operation]}, AWU={awu:g}")
    print(f"Total allocator work: {allocator_costs.estimate(allocation.work):g} AWU")
    try:
        timing = estimate_timing(
            allocation.work, execution, profile, workload_id=workload_fingerprint(program),
            execution_profile=execution_profile, num_registers=profile.num_registers,
        )
        compatible = profile.unit == "analytical_time" or (
            profile.target_clock_ghz is not None and profile.allocator_clock_ghz is not None
        )
        total = timing.total_for_runs(args.runs) if compatible else None
    except ValueError as exc:
        cli.error(str(exc))
    print(f"\n=== Illustrative Analytical Timing: {profile.name} ===")
    print(profile.description)
    print(f"Physical registers: {profile.num_registers}; invocations: {args.runs}")
    timing_unit = "cycles" if profile.unit == "cycles" else "ATU"
    print("Allocator timing contributions:")
    for operation, cost in sorted(timing.allocation_by_operation.items()):
        print(f"  {operation}: {cost:g} {timing_unit}")
    print(f"Modeled allocation cost: {timing.allocation_cost:g} {timing_unit}")
    if timing.allocation_us is not None:
        print(f"Modeled allocation time: {timing.allocation_us:.9g} microseconds "
              f"(allocator clock {profile.allocator_clock_ghz:g} GHz)")
    print("Execution-overhead timing contributions per invocation:")
    for operation, cost in timing.overhead_by_operation.items():
        print(f"  {operation}: dynamic={execution.allocation_dynamic_counts[operation]:g}, "
              f"cost={cost:g} {timing_unit}")
    print(f"Modeled execution overhead per invocation: {timing.execution_overhead:g} {timing_unit}")
    if timing.execution_overhead_us is not None:
        print(f"Modeled execution overhead time: {timing.execution_overhead_us:.9g} microseconds "
              f"(target clock {profile.target_clock_ghz:g} GHz)")
    if timing.original_by_opcode is not None:
        print(f"Original-program modeled cost (separate): {sum(timing.original_by_opcode.values()):g} {timing_unit}")
    if total is not None:
        print(f"Modeled allocation + execution overhead for R={args.runs}: "
              f"{total:.9g} {timing.comparable_costs[2]}")
        print("Identical preprocessing and original-program execution costs excluded.")
    else:
        print("Combined total unavailable: separate allocator and target clocks are required.")
    if metrics.allocation_seconds is not None:
        print(f"Host runtime diagnostic: {metrics.allocation_seconds:.6f}s")
    print("\n=== Allocation Decisions ===")
    for decision in allocation.trace:
        print(f"{decision.action}: {decision.register} -> "
              f"{decision.physical_register or '-'}; evicted={list(decision.evicted)}")


if __name__ == "__main__":
    main(None)
