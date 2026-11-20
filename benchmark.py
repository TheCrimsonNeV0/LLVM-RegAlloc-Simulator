"""Reproducible measurement and one-factor ablations; no policy modification."""

import argparse
from collections import Counter, defaultdict
import csv
from dataclasses import asdict, dataclass, replace
import hashlib
import json
from pathlib import Path
import platform
from statistics import mean, pstdev

from allocator import greedy_allocate, validate_allocation
from benchmark_workloads import GENERATOR_VERSION, generate_suite
from cost_model import (AllocatorCostTable, ExecutionProfile, WorkCounters,
                        estimate_execution_cost, estimate_spill_penalties)
from interference import build_interference_graph
from liveness import analyze_liveness
from interval_model import peak_register_pressure
from parser import parse_assembly
from search_allocator import SearchConfig, search_allocate
from timing_model import compare_allocations, estimate_timing, load_timing_profiles, workload_fingerprint


ROOT = Path(__file__).resolve().parent
RUNS = (1, 100, 1000, 10000)
SOURCE_FILES = ("allocator.py", "search_allocator.py", "cost_model.py", "timing_model.py",
                "instruction.py", "parser.py", "liveness.py", "interference.py",
                "benchmark.py", "benchmark_workloads.py", "interval_model.py")
FIELDS = [
    "run_id", "workload", "kind", "seed", "density_category", "distribution", "frequency_category",
    "instructions", "virtual_registers", "edges", "graph_density", "peak_live", "mean_interval_span",
    "penalty_min", "penalty_max", "penalty_cv", "workload_hash", "frequency_hash", "profile", "k",
    "algorithm", "setting", "trigger", "risk", "depth", "width", "quiescence_depth",
    "global_work_budget", "decision_work_budget", "symmetry_reduction", "eviction_cap",
    "status", "valid", "error", "assignments", "spilled_registers", "spill_count", "decision_trace",
    "ecu", "awu", "allocation_atu", "execution_overhead_atu", "allocation_attempts", "evictions", "retries",
    "speculative_nodes", "speculative_evictions", "speculative_retries", "quiescence_expansions",
    "search_invocations", "budget_exhaustions", "fallback_decisions", "search_spent_awu", "discarded_nodes",
    "total_atu_r1", "total_atu_r100", "total_atu_r1000", "total_atu_r10000",
    "comparison_status", "allocation_delta_atu", "execution_delta_atu", "execution_cost_advantage", "break_even_algorithm",
    "break_even_runs", "strictly_better_from", "search_payback_status", "search_break_even_runs",
    "work_counts", "work_awu", "work_atu",
]


@dataclass(frozen=True)
class Experiment:
    algorithm: str
    setting: str
    config: SearchConfig | None = None


def configurations(base: SearchConfig) -> list[Experiment]:
    experiments = [Experiment("greedy", "reference")]
    settings = [("primary", {}), ("depth_1", {"depth": 1}), ("depth_3", {"depth": 3}),
                ("quiescence_0", {"quiescence_depth": 0}),
                ("width_1", {"width": 1}), ("width_2", {"width": 2})]
    for trigger in ("all_decisions", "conflict_triggered"):
        for risk in ("sum", "max"):
            for setting, changed in settings:
                config = replace(base, trigger=trigger, risk=risk, **changed)
                experiments.append(Experiment(f"{trigger}/{risk}", setting, config))
    return experiments


def payback_fields(baseline, alternative):
    comparison = compare_allocations(baseline, alternative, 1)
    da, de = comparison.allocation_difference, comparison.execution_difference
    if da == 0 and de == 0:
        status = "equal_all_costs"
    elif da <= 0 and de <= 0:
        status = "dominates_without_positive_threshold"
    elif de >= 0:
        status = "no_execution_cost_advantage"
    else:
        status = "positive_threshold"
    return {
        "comparison_status": comparison.status, "allocation_delta_atu": da, "execution_delta_atu": de,
        "execution_cost_advantage": de < 0,
        "break_even_algorithm": comparison.investment_algorithm or "",
        "break_even_runs": comparison.break_even_runs,
        "strictly_better_from": comparison.strictly_better_from,
        "search_payback_status": status,
        "search_break_even_runs": comparison.break_even_runs if status == "positive_threshold" else
                                   0 if status == "dominates_without_positive_threshold" else None,
    }


def source_hashes():
    return {name: hashlib.sha256((ROOT / name).read_bytes()).hexdigest() for name in SOURCE_FILES}


def new_experiment(suite, timing_config, profile_name, base):
    return {
        "version": 1, "generator_version": GENERATOR_VERSION, "suite": suite,
        "python_version": platform.python_version(), "source_sha256": source_hashes(),
        "profile_name": profile_name, "timing_configuration": timing_config,
        "search_base": asdict(base), "runs": list(RUNS), "eviction_cap": 2,
        "workloads": generate_suite(ROOT, suite),
    }


def write_csv(path, rows, fields):
    with path.open("w", newline="", encoding="utf-8") as output:
        writer = csv.DictWriter(output, fieldnames=fields, extrasaction="raise")
        writer.writeheader()
        for row in rows:
            writer.writerow({key: json.dumps(value, sort_keys=True, separators=(",", ":"))
                             if isinstance(value, (dict, list, tuple)) else value for key, value in row.items()})


def _metadata(workload, program, live, graph, profile):
    n = len(graph)
    edges = sum(map(len, graph.values())) // 2
    penalties = list(estimate_spill_penalties(program, ExecutionProfile(tuple(workload["frequencies"])),
                    profile.execution_costs, WorkCounters()).values())
    return {
        "instructions": len(program), "virtual_registers": n, "edges": edges,
        "graph_density": 2 * edges / (n * (n - 1)) if n > 1 else 0,
        "peak_live": peak_register_pressure(live),
        "mean_interval_span": mean(i.end - i.start + 1 for i in live.intervals.values()) if n else 0,
        "penalty_min": min(penalties, default=0), "penalty_max": max(penalties, default=0),
        "penalty_cv": pstdev(penalties) / mean(penalties) if penalties and mean(penalties) else 0,
        "workload_hash": workload_fingerprint(program),
        "frequency_hash": hashlib.sha256(json.dumps(workload["frequencies"]).encode()).hexdigest(),
    }


def execute(experiment: dict, output: Path, progress=True):
    """Execute every planned row. Allocation/preparation failures are exported."""
    if experiment.get("version") != 1 or experiment.get("runs") != list(RUNS):
        raise ValueError("Unsupported experiment version or execution counts")
    base = SearchConfig(**experiment["search_base"])
    if (base.depth, base.width, base.quiescence_depth) != (2, 3, 2):
        raise ValueError("Controlled ablations require anchor depth=2, width=3, quiescence=2")
    if experiment.get("eviction_cap") != 2:
        raise ValueError("This experiment fixes the existing eviction cap at 2")
    workloads = experiment["workloads"]
    names = [workload["name"] for workload in workloads]
    if len(names) != len(set(names)):
        raise ValueError("Workload names must be unique")
    for workload in workloads:
        if Path(workload["name"]).name != workload["name"] or workload["name"] in (".", ".."):
            raise ValueError("Workload names must be safe filenames")
        counts = workload["register_counts"]
        if not counts or len(counts) != len(set(counts)) or any(type(k) is not int or k < 1 for k in counts):
            raise ValueError("Register budgets must be distinct positive integers")
    output.mkdir(parents=True, exist_ok=True)
    (output / "workloads").mkdir(exist_ok=True)
    (output / "experiment.json").write_text(json.dumps(experiment, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    timing_path = output / "timing_profiles.json"
    timing_path.write_text(json.dumps(experiment["timing_configuration"], indent=2) + "\n", encoding="utf-8")
    selected = load_timing_profiles(timing_path)[experiment["profile_name"]]
    configs = configurations(base)
    rows, counter_rows = [], []
    warnings = []
    if experiment["source_sha256"] != source_hashes():
        warnings.append("Source hashes differ from the saved experiment; exact reproduction is not guaranteed.")
    if experiment["python_version"] != platform.python_version():
        warnings.append("Python version differs from the saved experiment; floating-point/RNG behavior may differ.")
    for workload in workloads:
        source = output / "workloads" / (workload["name"] + ".asm")
        source.write_text(workload["assembly"], encoding="utf-8")
        preparation_error = None
        metadata = {}
        try:
            program = parse_assembly(source)
            live = analyze_liveness(program)
            graph = build_interference_graph(live)
            frequencies = ExecutionProfile(tuple(workload["frequencies"]))
            frequencies.validate_length(len(program))
            metadata = _metadata(workload, program, live, graph, selected)
        except Exception as exc:
            preparation_error = f"{type(exc).__name__}: {exc}"
        for k in workload["register_counts"]:
            profile = replace(selected, num_registers=k)  # same profile for all algorithms in this case
            baseline_timing = None
            for setting in configs:
                config = setting.config
                row = dict.fromkeys(FIELDS, None)
                row.update({key: workload.get(key) for key in
                            ("kind", "seed", "density_category", "distribution", "frequency_category")})
                row.update(metadata)
                row.update(run_id=len(rows), workload=workload["name"], profile=profile.name, k=k,
                           algorithm=setting.algorithm, setting=setting.setting,
                           status="error", valid=False, eviction_cap=2)
                if config:
                    row.update(asdict(config))
                try:
                    if preparation_error:
                        raise ValueError(preparation_error)
                    if profile.unit != "analytical_time":
                        row["status"] = "unsupported"
                        raise ValueError("ATU benchmark requires an analytical_time profile; cycles are not relabeled as ATU")
                    if config is None:
                        allocation = greedy_allocate(graph, k, live.intervals, record_trace=True)
                    else:
                        allocation = search_allocate(graph, k, live.intervals, program=program,
                                     execution_profile=frequencies, execution_costs=profile.execution_costs,
                                     config=config, record_trace=True)
                    validate_allocation(graph, k, allocation)
                    row["valid"] = True
                    execution = estimate_execution_cost(program, allocation, frequencies)
                    timing = estimate_timing(allocation.work, execution, profile,
                               workload_id=metadata["workload_hash"], execution_profile=frequencies, num_registers=k)
                    awu = AllocatorCostTable().breakdown(allocation.work)
                    stats = getattr(allocation, "search", None)
                    row.update(assignments=allocation.assignments, spilled_registers=sorted(allocation.spills),
                               spill_count=len(allocation.spills), decision_trace=[asdict(d) for d in allocation.trace],
                               ecu=execution.allocation_overhead_ecu, awu=sum(awu.values()),
                               allocation_atu=timing.allocation_cost, execution_overhead_atu=timing.execution_overhead,
                               allocation_attempts=allocation.metrics.allocation_attempts,
                               evictions=allocation.metrics.evictions, retries=allocation.metrics.retries,
                               work_counts=allocation.work.counts, work_awu=awu, work_atu=timing.allocation_by_operation,
                               search_spent_awu=getattr(allocation.work, "search_spent", 0))
                    for name in ("speculative_nodes", "speculative_evictions", "speculative_retries",
                                 "quiescence_expansions", "search_invocations", "budget_exhaustions",
                                 "fallback_decisions", "discarded_nodes"):
                        row[name] = getattr(stats, name, 0)
                    for runs in RUNS:
                        row[f"total_atu_r{runs}"] = timing.total_for_runs(runs)
                    if config is None:
                        baseline_timing = timing
                        row["search_payback_status"] = "reference"
                    elif baseline_timing is None:
                        row["comparison_status"] = "baseline_failed"
                    else:
                        row.update(payback_fields(baseline_timing, timing))
                    row.update(status="ok", error="")
                    for operation, count in sorted(allocation.work.counts.items()):
                        counter_rows.append({"run_id": row["run_id"], "workload": row["workload"], "k": k,
                            "algorithm": setting.algorithm, "setting": setting.setting, "operation": operation,
                            "quantity": count, "awu": awu[operation], "atu": timing.allocation_by_operation[operation]})
                except Exception as exc:
                    row["error"] = f"{type(exc).__name__}: {exc}"
                rows.append(row)
        if progress:
            print(f"Completed {workload['name']}: {len(rows)} recorded runs", flush=True)
    disagreements = sum_max_analysis(rows)
    ablations = ablation_analysis(rows)
    write_csv(output / "results.csv", rows, FIELDS)
    write_csv(output / "work_counters.csv", counter_rows,
              ["run_id", "workload", "k", "algorithm", "setting", "operation", "quantity", "awu", "atu"])
    write_csv(output / "sum_max.csv", disagreements, ["workload", "k", "trigger", "setting", "status",
              "decisions_differ", "assignments_differ", "spills_differ", "execution_cost_differs",
              "identical_allocations_different_work", "sum_ecu", "max_ecu", "sum_awu", "max_awu"])
    write_csv(output / "ablations.csv", ablations, ["workload", "k", "algorithm", "factor", "anchor_value",
              "value", "status", "ecu_delta", "awu_delta", "allocation_atu_delta", "budget_exhaustions_delta",
              "anchor_ecu", "candidate_ecu", "anchor_awu", "candidate_awu"])
    (output / "summary.md").write_text(summary(rows, disagreements, ablations, warnings, experiment), encoding="utf-8")
    return rows


def sum_max_analysis(rows):
    pairs = defaultdict(dict)
    for row in rows:
        if row["trigger"]:
            pairs[(row["workload"], row["k"], row["trigger"], row["setting"])][row["risk"]] = row
    result = []
    for (workload, k, trigger, setting), pair in pairs.items():
        left, right = pair["sum"], pair["max"]
        row = dict(workload=workload, k=k, trigger=trigger, setting=setting, status="unavailable")
        if left["status"] == right["status"] == "ok":
            row.update(status="ok", decisions_differ=left["decision_trace"] != right["decision_trace"],
                assignments_differ=left["assignments"] != right["assignments"],
                spills_differ=left["spilled_registers"] != right["spilled_registers"],
                execution_cost_differs=left["ecu"] != right["ecu"] or left["execution_overhead_atu"] != right["execution_overhead_atu"],
                identical_allocations_different_work=left["assignments"] == right["assignments"] and left["work_counts"] != right["work_counts"],
                sum_ecu=left["ecu"], max_ecu=right["ecu"], sum_awu=left["awu"], max_awu=right["awu"])
        result.append(row)
    return result


def ablation_analysis(rows):
    groups = defaultdict(dict)
    for row in rows:
        if row["trigger"]:
            groups[(row["workload"], row["k"], row["algorithm"])][row["setting"]] = row
    result = []
    for (workload, k, algorithm), settings in groups.items():
        anchor = settings["primary"]
        for setting, candidate in settings.items():
            if setting == "primary":
                continue
            factor = "quiescence_depth" if setting.startswith("quiescence") else setting.split("_")[0]
            row = dict(workload=workload, k=k, algorithm=algorithm, factor=factor,
                       anchor_value=anchor[factor], value=candidate[factor], status="unavailable")
            if anchor["status"] == candidate["status"] == "ok":
                row.update(status="ok", ecu_delta=candidate["ecu"] - anchor["ecu"],
                    awu_delta=candidate["awu"] - anchor["awu"],
                    allocation_atu_delta=candidate["allocation_atu"] - anchor["allocation_atu"],
                    budget_exhaustions_delta=candidate["budget_exhaustions"] - anchor["budget_exhaustions"],
                    anchor_ecu=anchor["ecu"], candidate_ecu=candidate["ecu"],
                    anchor_awu=anchor["awu"], candidate_awu=candidate["awu"])
            result.append(row)
    return result


def _table(headers, records):
    def cell(value):
        if isinstance(value, float):
            return f"{value:.4g}"
        return str(value).replace("|", "\\|").replace("\n", " ")
    return "\n".join(["| " + " | ".join(headers) + " |",
                       "| " + " | ".join("---" for _ in headers) + " |"] +
                      ["| " + " | ".join(map(cell, record)) + " |" for record in records]) + "\n"


def summary(rows, disagreements, ablations, warnings, experiment):
    primary = [r for r in rows if r["status"] == "ok" and r["kind"] == "synthetic"
               and r["setting"] in ("primary", "reference")]
    failures = [r for r in rows if r["status"] != "ok"]
    lines = ["# Reproducible synthetic allocation benchmark\n",
        "Hypothetical analytical costs only; these programs are not representative real compiler workloads. "
        "No Python runtime measurements are used. ATU, AWU, and ECU remain distinct dimensions.\n",
        f"Suite: `{experiment['suite']}`; profile: `{experiment['profile_name']}`; "
        f"rows: **{len(rows)}**; failures/unsupported: **{len(failures)}**.\n",
        "[Full per-run results](results.csv), [all primitive counters](work_counters.csv), "
        "[sum/max pairs](sum_max.csv), [matched ablations](ablations.csv), "
        "[exact inputs and settings](experiment.json).\n",
        "Replay: `python benchmark.py --replay benchmark_results/default/experiment.json --output benchmark_results/replay`.\n",
        "## Settings and workload metadata\n",
        f"Anchor search configuration: `{json.dumps(experiment['search_base'], sort_keys=True)}`. "
        "Depth {1,2,3}, width {1,2,3}, and quiescence {0,2} are one-factor comparisons, not a Cartesian sweep. "
        "The same budgets, symmetry setting, cap, costs, and frequencies are used for each matched pair.\n",
        "All totals exclude common preprocessing and original instruction costs. "
        "Search sees the selected execution prices; Greedy retains its unchanged density heuristic. "
        "Budget exhaustion is a valid bounded-search outcome, not a failed allocation.\n"]
    lines.extend(warning + "\n" for warning in warnings)
    metadata = {}
    for row in rows:
        metadata.setdefault(row["workload"], row)
    lines.append(_table(["Workload", "Category", "Use distribution", "Frequency", "Instructions", "Vregs", "Density", "Peak live", "Penalty range"],
        [(r["workload"], r["density_category"], r["distribution"], r["frequency_category"], r["instructions"],
          r["virtual_registers"], r["graph_density"], r["peak_live"], f"{r['penalty_min']}–{r['penalty_max']}") for r in metadata.values()]))
    lines.append("## Primary per-algorithm results\n\nRegression workload and ablations are excluded from aggregates. "
                 "Means weight each workload/frequency/K case equally; these are descriptive, not statistical population estimates.\n")
    algorithms = list(dict.fromkeys(r["algorithm"] for r in primary))
    lines.append(_table(["Algorithm", "Cases", "Mean ECU", "Mean AWU", "Mean allocation ATU", "ECU better/tied/worse", "Budget-limited cases", "Wins at R=10000"],
        [(algorithm, len(group), mean(r["ecu"] for r in group), mean(r["awu"] for r in group),
          mean(r["allocation_atu"] for r in group),
          "reference" if algorithm == "greedy" else "/".join(str(sum(r.get("execution_delta_atu") is not None and predicate(r["execution_delta_atu"]) for r in group))
                   for predicate in (lambda x: x < 0, lambda x: x == 0, lambda x: x > 0)),
          sum(r["budget_exhaustions"] > 0 for r in group),
          sum(r.get("allocation_delta_atu") is not None and r["allocation_delta_atu"] + 10000 * r["execution_delta_atu"] < 0 for r in group))
         for algorithm in algorithms for group in [[r for r in primary if r["algorithm"] == algorithm]]]))
    lines.append("## Aggregate results by workload category\n")
    category_records = []
    for dimension in ("density_category", "distribution", "frequency_category"):
        for category in sorted({r[dimension] for r in primary}):
            for algorithm in algorithms:
                group = [r for r in primary if r[dimension] == category and r["algorithm"] == algorithm]
                category_records.append((dimension, category, algorithm, len(group), mean(r["ecu"] for r in group),
                                         mean(r["awu"] for r in group)))
    lines.append(_table(["Dimension", "Category", "Algorithm", "Cases", "Mean ECU", "Mean AWU"], category_records))
    lines.append("## Sum versus max\n")
    synthetic_names = {r["workload"] for r in rows if r["kind"] == "synthetic"}
    for label, pairs in (("Primary synthetic", [r for r in disagreements if r["setting"] == "primary" and r["workload"] in synthetic_names]),
                         ("All settings including regression", disagreements)):
        ok = [r for r in pairs if r["status"] == "ok"]
        lines.append(f"{label}: {len(ok)} available pairs; " + "; ".join(
            f"{key}={sum(r[key] for r in ok)}" for key in ("decisions_differ", "assignments_differ", "spills_differ",
              "execution_cost_differs", "identical_allocations_different_work")) + ".\n")
    different = [r for r in disagreements if r["status"] == "ok" and any(r[k] for k in
                 ("decisions_differ", "spills_differ", "execution_cost_differs", "identical_allocations_different_work"))]
    if different:
        lines.append("Examples (first 12 in fixed suite order; complete cases in sum_max.csv):\n")
        lines.append(_table(["Workload", "K", "Trigger", "Setting", "Different decisions", "Different spills", "ECU sum/max", "AWU sum/max"],
            [(r["workload"], r["k"], r["trigger"], r["setting"], r["decisions_differ"], r["spills_differ"],
              f"{r['sum_ecu']}/{r['max_ecu']}", f"{r['sum_awu']}/{r['max_awu']}") for r in different[:12]]))
    else:
        lines.append("No observed decision, spill, execution-cost, or work differences. No workload was adapted to make one risk variant win.\n")
    lines.append("## Controlled ablations\n\nSynthetic cases only (the CSV also includes regression). Deltas are candidate minus the depth=2/width=3/quiescence=2 anchor; "
                 "budget truncation can mask the intended factor. Each pair differs in one factor only.\n")
    groups = defaultdict(list)
    for row in ablations:
        if row["status"] == "ok" and row["workload"] in synthetic_names:
            groups[(row["algorithm"], row["factor"], row["value"])].append(row)
    lines.append(_table(["Algorithm", "Factor", "Value", "Pairs", "Mean ECU delta", "Mean AWU delta", "Mean budget-exhaustion delta"],
        [(algorithm, factor, value, len(group), mean(r["ecu_delta"] for r in group), mean(r["awu_delta"] for r in group),
          mean(r["budget_exhaustions_delta"] for r in group)) for (algorithm, factor, value), group in groups.items()]))
    lines.append("## Largest search-work contributors\n\nSum across successful primary synthetic search rows; "
                 "includes reused primitives as well as search-specific overhead. Composite informational counters remain zero-priced.\n")
    costs = Counter()
    for row in primary:
        if row["trigger"]:
            costs.update(row["work_awu"])
    total = sum(costs.values())
    lines.append(_table(["Operation", "AWU", "Share"], [(op, cost, f"{100*cost/total:.1f}%")
                         for op, cost in costs.most_common(10)] if total else []))
    lines.append("## Regression, correctness, and limitations\n")
    regression = [r for r in rows if r["kind"] == "regression" and r["setting"] in ("primary", "reference")]
    lines.append(_table(["Algorithm", "Status", "Spills", "ECU", "AWU", "Total R=1", "Total R=100"],
        [(r["algorithm"], r["status"], r["spilled_registers"], r["ecu"], r["awu"], r["total_atu_r1"], r["total_atu_r100"]) for r in regression]))
    lines.append(f"All rows: {sum(r['status']=='ok' for r in rows)} successful; "
                 f"{sum(r['status']=='ok' and r['budget_exhaustions']>0 for r in rows)} budget-limited; "
                 f"{sum((r['budget_exhaustions'] or 0) for r in rows)} exhaustion events; "
                 f"{sum((r['fallback_decisions'] or 0) for r in rows)} fallback events.\n")
    if failures:
        lines.append(_table(["Run", "Workload", "K", "Algorithm", "Setting", "Status", "Error"],
            [(r["run_id"], r["workload"], r["k"], r["algorithm"], r["setting"], r["status"], r["error"]) for r in failures]))
    else:
        lines.append("No correctness failures or unsupported configurations occurred.\n")
    lines.append("Synthetic programs use single-definition INPUT/OUTPUT groups: they deliberately exercise live-value overlap, "
        "not realistic arithmetic, CFGs, or compiler input distributions. Nonuniform profiles annotate definitions at 1 and uses at 10; "
        "no actual loops are simulated. Distribution labels describe use-count generation; measured penalty range/CV is exported. "
        "The default suite is a small balanced coverage subset, not a full factorial experiment. "
        "Cloning costs and budget fallbacks can dominate; hypothetical ATU coefficients are not CPU measurements. "
        "Static sum/max risks are correlated heuristic estimates. No policy was tuned or changed based on outcomes.\n")
    return "\n".join(lines)


def main(argv=None):
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--suite", choices=("default", "large"))
    cli.add_argument("--output", type=Path)
    cli.add_argument("--replay", type=Path, help="Saved experiment.json; uses its frozen workloads/settings/profile")
    cli.add_argument("--config", type=Path)
    cli.add_argument("--profile")
    cli.add_argument("--search-work-budget", type=int)
    cli.add_argument("--decision-work-budget", type=int)
    args = cli.parse_args(argv)
    try:
        if args.replay:
            if any(value is not None for value in (args.suite, args.config, args.profile,
                       args.search_work_budget, args.decision_work_budget)):
                raise ValueError("Replay uses frozen settings; do not combine it with experiment overrides")
            experiment = json.loads(args.replay.read_text(encoding="utf-8"))
        else:
            config_path = args.config or ROOT / "timing_profiles.json"
            profile_name = args.profile or "baseline"
            timing = json.loads(config_path.read_text(encoding="utf-8"))
            load_timing_profiles(config_path)[profile_name]
            base = SearchConfig(global_work_budget=100_000 if args.search_work_budget is None else args.search_work_budget,
                                decision_work_budget=10_000 if args.decision_work_budget is None else args.decision_work_budget)
            experiment = new_experiment(args.suite or "default", timing, profile_name, base)
        destination = args.output or ROOT / "benchmark_results" / ("replay" if args.replay else args.suite or "default")
        rows = execute(experiment, destination)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        cli.error(str(exc))
    failures = sum(row["status"] != "ok" for row in rows)
    print(f"Wrote {len(rows)} runs to {destination}; failures/unsupported={failures}")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
