"""Five unchanged policies versus independent interval and exhaustive certificates."""

import argparse
from collections import Counter, defaultdict
from dataclasses import asdict, replace
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import platform
from statistics import mean

from allocator import greedy_allocate, validate_allocation
from benchmark import FIELDS, ROOT, RUNS, _metadata, _table, payback_fields, source_hashes, sum_max_analysis, write_csv
from cost_model import (AllocatorCostTable, ExecutionCostTable, ExecutionProfile, WorkCounters,
                        estimate_execution_cost, estimate_spill_penalties)
from diagnostic_workloads import generate_diagnostics, make_workload, verify_family
from interference import build_interference_graph
from interval_model import refined_intervals, structural_features
from liveness import analyze_liveness
from optimality_oracle import OracleLimits, solve_exhaustive, solve_interval
from parser import parse_assembly
from search_allocator import SearchConfig, search_allocate
from timing_model import estimate_timing, load_timing_profiles


EXTRA_FIELDS = ["family", "size_category", "structure", "geometry_verified", "oracle_status", "oracle_proven",
                "oracle_method", "optimal_ecu", "absolute_ecu_gap", "relative_ecu_gap", "relative_gap_status",
                "optimal_execution_atu", "execution_atu_gap", "flow_work", "reference_work"]
ORACLE_FIELDS = ["workload", "k", "objective", "method", "status", "proven", "reason", "optimum", "optimum_exact",
                 "incumbent", "lower_bound", "spills", "assignments", "work", "work_total", "network_nodes", "network_edges"]


def hashes():
    result = source_hashes()
    for name in ("interval_model.py", "optimality_oracle.py", "diagnostic_workloads.py", "diagnostic_benchmark.py"):
        result[name] = hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
    return result


def new_experiment(config_path, profile="baseline", search=None, limits=None, reference_work=50000, runs=RUNS):
    calibration = []
    for family in ("staggered", "nested"):
        for n in (32, 128, 512):
            workload = make_workload(family, n, 1950000 + n, "moderate", "uniform")
            workload.update(name="calibration_" + workload["name"], register_counts=[2, 8])
            calibration.append(workload)
    return {"diagnostic_version": 1, "source_sha256": hashes(), "python_version": platform.python_version(),
            "profile_name": profile, "timing_configuration": json.loads(config_path.read_text(encoding="utf-8")),
            "search_base": asdict(search or SearchConfig()), "oracle_limits": asdict(limits or OracleLimits()),
            "reference_work": reference_work, "runs": list(runs), "eviction_cap": 2,
            "workloads": generate_diagnostics(ROOT), "calibration_workloads": calibration}


def optimality_gap(cost, optimum):
    if optimum is None:
        return None, None, "unknown"
    absolute = float(Fraction(cost) - optimum)
    # Display tolerance only; the solver's rational proof is never relaxed.
    if absolute < -1e-12 * (1 + abs(float(optimum))):
        raise ValueError("Heuristic score is below the exact oracle objective")
    absolute = max(0.0, absolute)
    if optimum == 0:
        return absolute, 0.0 if absolute == 0 else None, "zero_optimum" if absolute == 0 else "undefined_zero_optimum"
    return absolute, absolute / float(optimum), "defined"


def _oracle_row(workload, k, objective, result):
    return dict(workload=workload, k=k, objective=objective, method=result.method, status=result.status,
        proven=result.proven, reason=result.reason, optimum=result.optimum_cost,
        optimum_exact=str(result.optimum_exact) if result.proven else None,
        incumbent=result.incumbent_cost, lower_bound=result.lower_bound, spills=sorted(result.spills),
        assignments=result.assignments, work=result.work, work_total=sum(result.work.values()),
        network_nodes=result.network_nodes, network_edges=result.network_edges)


def _prepare(workload, directory, profile):
    path = directory / (workload["name"] + ".asm")
    path.write_text(workload["assembly"], encoding="utf-8")
    program = parse_assembly(path)
    live = analyze_liveness(program)
    graph = build_interference_graph(live)
    intervals = refined_intervals(live)
    features = structural_features(graph, intervals)
    frequencies = ExecutionProfile(tuple(workload["frequencies"]))
    prices = estimate_spill_penalties(program, frequencies, profile.execution_costs, WorkCounters())
    verify_family(workload, features, intervals, prices)
    return program, live, graph, intervals, features, frequencies, prices


def run(experiment, output, progress=True):
    if experiment.get("diagnostic_version") != 1:
        raise ValueError("Unsupported diagnostic experiment version")
    runs = experiment["runs"]
    if not runs or len(runs) != len(set(runs)) or any(type(r) is not int or r < 0 for r in runs):
        raise ValueError("Execution counts must be distinct nonnegative integers")
    if type(experiment["reference_work"]) is not int or experiment["reference_work"] < 0:
        raise ValueError("Reference work limit must be a nonnegative integer")
    if experiment["eviction_cap"] != 2:
        raise ValueError("Existing eviction cap must remain 2")
    limits = OracleLimits(**experiment["oracle_limits"])
    reference_limits = replace(limits, max_work=experiment["reference_work"])
    base = SearchConfig(**experiment["search_base"])
    workload_names = [w["name"] for w in experiment["workloads"] + experiment["calibration_workloads"]]
    if len(workload_names) != len(set(workload_names)) or any(Path(n).name != n or n in (".", "..") for n in workload_names):
        raise ValueError("Workload names must be unique safe filenames")
    for workload in experiment["workloads"] + experiment["calibration_workloads"]:
        ks = workload["register_counts"]
        if not ks or len(ks) != len(set(ks)) or any(type(k) is not int or k < 1 for k in ks):
            raise ValueError("Register budgets must be distinct positive integers")
    output.mkdir(parents=True, exist_ok=True)
    directory = output / "workloads"
    directory.mkdir(exist_ok=True)
    (output / "experiment.json").write_text(json.dumps(experiment, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    timing_path = output / "timing_profiles.json"
    timing_path.write_text(json.dumps(experiment["timing_configuration"], indent=2) + "\n", encoding="utf-8")
    selected = load_timing_profiles(timing_path)[experiment["profile_name"]]
    rows, oracles, calibration = [], [], []
    warnings = []
    if hashes() != experiment["source_sha256"] or platform.python_version() != experiment["python_version"]:
        warnings.append("Current source hashes or Python version differ from the frozen experiment.")
    policies = [("greedy", None)] + [(f"{trigger}/{risk}", replace(base, trigger=trigger, risk=risk))
        for trigger in ("all_decisions", "conflict_triggered") for risk in ("sum", "max")]
    for workload in experiment["workloads"]:
        problem = metadata = None
        error = None
        try:
            problem = _prepare(workload, directory, selected)
            program, live, graph, intervals, features, frequencies, prices = problem
            metadata = _metadata(workload, program, live, graph, selected)
        except Exception as exc:
            error = f"{type(exc).__name__}: {exc}"
        for k in workload["register_counts"]:
            profile = replace(selected, num_registers=k)
            certificate = time_certificate = flow = reference = None
            oracle_error = None
            if problem:
                try:
                    unit_prices = estimate_spill_penalties(program, frequencies, ExecutionCostTable(), WorkCounters())
                    flow = solve_interval(graph, intervals, unit_prices, k, limits)
                    reference = solve_exhaustive(graph, unit_prices, k, reference_limits)
                    for result in (flow, reference):
                        oracles.append(_oracle_row(workload["name"], k, "ECU", result))
                        if result.incumbent_exact is not None:
                            validate_allocation(graph, k, result)
                    if flow.proven and reference.proven and flow.optimum_exact != reference.optimum_exact:
                        raise ValueError("Interval/exhaustive oracle disagreement")
                    certificate = flow if flow.proven else reference if reference.proven else None
                    if unit_prices == prices:
                        time_certificate = certificate
                    else:
                        time_flow = solve_interval(graph, intervals, prices, k, limits)
                        oracles.append(_oracle_row(workload["name"], k, "execution_ATU", time_flow))
                        if time_flow.incumbent_exact is not None:
                            validate_allocation(graph, k, time_flow)
                        time_certificate = time_flow if time_flow.proven else None
                except Exception as exc:
                    oracle_error = f"{type(exc).__name__}: {exc}"
            baseline = None
            for algorithm, config in policies:
                row = dict.fromkeys(FIELDS + EXTRA_FIELDS, None)
                row.update({key: workload.get(key) for key in ("kind", "seed", "distribution", "frequency_category", "family", "size_category")})
                row.update(metadata or {})
                row.update(run_id=len(rows), workload=workload["name"], profile=profile.name, k=k,
                    algorithm=algorithm, setting="reference" if config is None else "primary",
                    status="error", valid=False, eviction_cap=2, geometry_verified=problem is not None,
                    structure=features if problem else {}, oracle_status="error" if oracle_error else
                    "optimal" if certificate else flow.status if flow else "unavailable",
                    oracle_proven=certificate is not None and oracle_error is None,
                    oracle_method=certificate.method if certificate else None,
                    optimal_ecu=certificate.optimum_cost if certificate and not oracle_error else None,
                    optimal_execution_atu=time_certificate.optimum_cost if time_certificate and not oracle_error else None,
                    flow_work=sum(flow.work.values()) if flow else None,
                    reference_work=sum(reference.work.values()) if reference else None)
                if config:
                    row.update(asdict(config))
                try:
                    if error:
                        raise ValueError(error)
                    if oracle_error:
                        raise ValueError(oracle_error)
                    if profile.unit != "analytical_time":
                        row["status"] = "unsupported"
                        raise ValueError("Diagnostic ATU export requires analytical_time profile")
                    allocation = (greedy_allocate(graph, k, live.intervals) if config is None else
                        search_allocate(graph, k, live.intervals, program=program, execution_profile=frequencies,
                                        execution_costs=profile.execution_costs, config=config))
                    validate_allocation(graph, k, allocation)
                    execution = estimate_execution_cost(program, allocation, frequencies)
                    timing = estimate_timing(allocation.work, execution, profile, workload_id=metadata["workload_hash"],
                                             execution_profile=frequencies, num_registers=k)
                    awu = AllocatorCostTable().breakdown(allocation.work)
                    gap, relative, relative_status = optimality_gap(execution.allocation_overhead_ecu,
                        certificate.optimum_exact if certificate else None)
                    time_gap = optimality_gap(timing.execution_overhead,
                        time_certificate.optimum_exact if time_certificate else None)[0]
                    row.update(status="ok", valid=True, error="", assignments=allocation.assignments,
                        spilled_registers=sorted(allocation.spills), spill_count=len(allocation.spills),
                        decision_trace=[asdict(d) for d in allocation.trace], ecu=execution.allocation_overhead_ecu,
                        awu=sum(awu.values()), allocation_atu=timing.allocation_cost,
                        execution_overhead_atu=timing.execution_overhead, absolute_ecu_gap=gap,
                        relative_ecu_gap=relative, relative_gap_status=relative_status, execution_atu_gap=time_gap,
                        work_counts=allocation.work.counts, work_awu=awu, work_atu=timing.allocation_by_operation,
                        allocation_attempts=allocation.metrics.allocation_attempts, evictions=allocation.metrics.evictions,
                        retries=allocation.metrics.retries, search_spent_awu=getattr(allocation.work, "search_spent", 0))
                    for name in ("speculative_nodes", "speculative_evictions", "speculative_retries", "quiescence_expansions",
                                 "search_invocations", "budget_exhaustions", "fallback_decisions", "discarded_nodes"):
                        row[name] = getattr(getattr(allocation, "search", None), name, 0)
                    for r in runs:
                        row[f"total_atu_r{r}"] = timing.total_for_runs(r)
                    if config is None:
                        baseline = timing
                    elif baseline:
                        row.update(payback_fields(baseline, timing))
                    else:
                        row["comparison_status"] = "baseline_failed"
                except Exception as exc:
                    row["error"] = f"{type(exc).__name__}: {exc}"
                rows.append(row)
        if progress:
            print(f"Completed {workload['name']}: {len(rows)} policy runs", flush=True)
    for workload in experiment["calibration_workloads"]:
        try:
            program, live, graph, intervals, features, frequencies, prices = _prepare(workload, directory, selected)
            for k in workload["register_counts"]:
                result = solve_interval(graph, intervals, prices, k, limits)
                calibration.append(_oracle_row(workload["name"], k, "calibration", result))
        except Exception as exc:
            calibration.append({"workload": workload["name"], "status": "error", "reason": str(exc)})
    result_fields = list(dict.fromkeys(FIELDS + EXTRA_FIELDS + [f"total_atu_r{r}" for r in runs]))
    write_csv(output / "results.csv", rows, result_fields)
    counters = [{"run_id": r["run_id"], "operation": op, "quantity": count,
                 "awu": r["work_awu"][op], "atu": r["work_atu"][op]}
                for r in rows if r["status"] == "ok" for op, count in sorted(r["work_counts"].items())]
    write_csv(output / "work_counters.csv", counters, ["run_id", "operation", "quantity", "awu", "atu"])
    write_csv(output / "oracles.csv", oracles, ORACLE_FIELDS)
    write_csv(output / "oracle_calibration.csv", calibration, ORACLE_FIELDS)
    pairs = sum_max_analysis(rows)
    write_csv(output / "sum_max.csv", pairs, ["workload", "k", "trigger", "setting", "status", "decisions_differ",
        "assignments_differ", "spills_differ", "execution_cost_differs", "identical_allocations_different_work",
        "sum_ecu", "max_ecu", "sum_awu", "max_awu"])
    (output / "summary.md").write_text(summarize(rows, oracles, calibration, pairs, warnings, experiment), encoding="utf-8")
    return rows


def summarize(rows, oracles, calibration, pairs, warnings, experiment):
    ok = [r for r in rows if r["status"] == "ok"]
    lines = ["# Diagnostic allocation evaluation\n", "Hypothetical simulator workloads and costs, not SPEC/LLVM or hardware runtime measurements.\n",
        f"Policy runs: {len(rows)}; valid: {len(ok)}; errors/unsupported: {len(rows)-len(ok)}. "
        f"K values: {sorted({r['k'] for r in rows})}; execution counts: {experiment['runs']}.\n",
        "[Policy results](results.csv), [oracle certificates/witnesses](oracles.csv), "
        "[oracle calibration](oracle_calibration.csv), [sum/max cases](sum_max.csv), "
        "[primitive work](work_counters.csv), [frozen inputs/settings](experiment.json).\n",
        f"Search: `{json.dumps(experiment['search_base'], sort_keys=True)}`. "
        f"Oracle limits: `{json.dumps(experiment['oracle_limits'], sort_keys=True)}`; reference work cap: {experiment['reference_work']}.\n"]
    lines.extend(w + "\n" for w in warnings)
    lines.append("Oracle work is excluded from every allocator's AWU/ATU. Exact rational solvers optimize supplied numeric "
        "penalties; displayed gaps use a 1e-12 relative rounding tolerance. Incomplete incumbent costs are never labeled optima. "
        "Unit-ECU and selected-profile execution objectives are solved separately when prices differ.\n")
    lines.append("## Per-policy results\n")
    algorithms = list(dict.fromkeys(r["algorithm"] for r in ok))
    lines.append(_table(["Policy", "Cases", "Mean ECU", "Mean AWU", "Mean allocation ATU", "Certified cases", "At optimum", "Better/tie/worse vs Greedy", "Budget limited"], [
        (a, len(group), mean(r["ecu"] for r in group), mean(r["awu"] for r in group), mean(r["allocation_atu"] for r in group),
         sum(r["oracle_proven"] for r in group), sum(r["absolute_ecu_gap"] == 0 for r in group),
         "reference" if a == "greedy" else "/".join(str(sum(r["execution_delta_atu"] is not None and predicate(r["execution_delta_atu"]) for r in group))
                  for predicate in (lambda x: x < 0, lambda x: x == 0, lambda x: x > 0)),
         sum(r["budget_exhaustions"] > 0 for r in group))
        for a in algorithms for group in [[r for r in ok if r["algorithm"] == a]]]))
    lines.append("Example improvements and regressions (first three in fixed suite order, excluding regression; all outcomes are in CSV):\n")
    examples = []
    for label, predicate in (("improves", lambda x: x < 0), ("worsens", lambda x: x > 0)):
        examples.extend((label, r) for r in [r for r in ok if r["kind"] != "regression" and
            r["execution_delta_atu"] is not None and predicate(r["execution_delta_atu"])][:3])
    lines.append(_table(["Outcome", "Workload", "K", "Policy", "ECU", "Optimum ECU", "Overhead delta vs Greedy"],
        [(label, r["workload"], r["k"], r["algorithm"], r["ecu"], r["optimal_ecu"], r["execution_delta_atu"]) for label, r in examples]))
    lines.append("## Aggregates by family, size, K, and use-cost pattern\n\nMeans weight each successful case equally; "
                 "the design is deterministic coverage, not a population sample.\n")
    groups = defaultdict(list)
    for r in ok:
        for dimension in ("family", "size_category", "k", "distribution"):
            groups[(dimension, str(r[dimension]), r["algorithm"])].append(r)
    lines.append(_table(["Dimension", "Value", "Policy", "Cases", "Mean ECU", "Mean AWU", "Mean proven absolute gap"], [
        (d, v, a, len(g), mean(r["ecu"] for r in g), mean(r["awu"] for r in g),
         mean(r["absolute_ecu_gap"] for r in g if r["oracle_proven"]) if any(r["oracle_proven"] for r in g) else "unknown")
        for (d, v, a), g in groups.items()]))
    lines.append("## Cases with nonzero Greedy gaps\n")
    gaps = [r for r in ok if r["algorithm"] == "greedy" and r["oracle_proven"] and r["absolute_ecu_gap"] > 0]
    lines.append(_table(["Workload", "K", "Greedy ECU", "Optimal ECU", "Gap"],
        [(r["workload"], r["k"], r["ecu"], r["optimal_ecu"], r["absolute_ecu_gap"]) for r in gaps]))
    lines.append("## Sum/max and trigger differences\n")
    lines.append("; ".join(f"{key}: {sum(r.get(key, False) for r in pairs if r['status']=='ok')}" for key in
        ("decisions_differ", "spills_differ", "execution_cost_differs", "identical_allocations_different_work")) + ".\n")
    paired = defaultdict(dict)
    for r in ok:
        if r["trigger"]:
            paired[(r["workload"], r["k"], r["risk"])][r["trigger"]] = r
    trigger_pairs = [g for g in paired.values() if len(g) == 2]
    lines.append(f"Trigger pairs: {len(trigger_pairs)}; execution costs differ in "
        f"{sum(g['all_decisions']['execution_overhead_atu'] != g['conflict_triggered']['execution_overhead_atu'] for g in trigger_pairs)}.\n")
    lines.append("## Oracle proof/computational limits\n")
    lines.append(str(dict(Counter((r["method"], r["status"]) for r in oracles))) + "\n")
    lines.append(_table(["Calibration", "K", "Status", "Work", "Network nodes", "Residual edges", "Reason"],
        [(r["workload"], r.get("k"), r["status"], r.get("work_total"), r.get("network_nodes"), r.get("network_edges"), r.get("reason")) for r in calibration]))
    lines.append("## Search work and failures\n")
    costs = Counter()
    for r in ok:
        if r["trigger"]:
            costs.update(r["work_awu"])
    lines.append(_table(["Operation", "Total AWU"], costs.most_common(10)))
    lines.append(f"Budget-limited policy runs: {sum(r['budget_exhaustions']>0 for r in ok)}; "
                 f"fallback events: {sum(r['fallback_decisions'] for r in ok)}.\n")
    failed = [r for r in rows if r["status"] != "ok"]
    lines.append(_table(["Workload", "K", "Policy", "Error"], [(r["workload"], r["k"], r["algorithm"], r["error"]) for r in failed]))
    lines.append("Each workload's structural contract and graph/interval equality are checked before measurement. "
        "Families describe interference opportunities, not guaranteed eviction events or wins. Nonuniform frequencies are "
        "annotations, not a CFG model. Old control suite definitions/outputs remain unchanged. Scoring, policies, and search "
        "budgets are not tuned from outcomes. Bellman-Ford and rational arithmetic favor auditability over speed; diagnostic "
        "work counts do not account for bigint bit complexity and are not allocator AWU or CPU cycles.\n")
    return "\n".join(lines)


def main(argv=None):
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--output", type=Path)
    cli.add_argument("--replay", type=Path)
    cli.add_argument("--config", type=Path)
    cli.add_argument("--profile")
    cli.add_argument("--oracle-work", type=int)
    cli.add_argument("--reference-work", type=int)
    cli.add_argument("--search-work-budget", type=int)
    cli.add_argument("--decision-work-budget", type=int)
    cli.add_argument("--runs", nargs="+", type=int)
    args = cli.parse_args(argv)
    try:
        if args.replay:
            if any(x is not None for x in (args.config, args.profile, args.oracle_work, args.reference_work,
                       args.search_work_budget, args.decision_work_budget, args.runs)):
                raise ValueError("Replay uses frozen experiment settings")
            experiment = json.loads(args.replay.read_text(encoding="utf-8"))
        else:
            experiment = new_experiment(args.config or ROOT / "timing_profiles.json", args.profile or "baseline",
                SearchConfig(global_work_budget=100000 if args.search_work_budget is None else args.search_work_budget,
                             decision_work_budget=10000 if args.decision_work_budget is None else args.decision_work_budget),
                OracleLimits(max_work=1000000 if args.oracle_work is None else args.oracle_work),
                reference_work=50000 if args.reference_work is None else args.reference_work, runs=args.runs or RUNS)
        destination = args.output or ROOT / "benchmark_results" / ("diagnostic_replay" if args.replay else "diagnostic")
        rows = run(experiment, destination)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        cli.error(str(exc))
    print(f"Exported {len(rows)} policy runs to {destination}")
    return int(any(r["status"] != "ok" for r in rows))


if __name__ == "__main__":
    raise SystemExit(main())
