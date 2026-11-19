import csv
from copy import deepcopy
from dataclasses import asdict, replace
import json
from pathlib import Path
import random
import tempfile
import unittest
from unittest.mock import patch

from benchmark import (FIELDS, ROOT, RUNS, ablation_analysis, configurations,
                       execute, new_experiment, payback_fields, sum_max_analysis)
from benchmark_workloads import generate_suite, synthetic_program
from cost_model import (DIAGNOSTIC_OPERATIONS, ExecutionProfile, WorkCounters,
                        estimate_spill_penalties)
from interference import build_interference_graph
from liveness import LiveInterval, analyze_liveness
from parser import parse_assembly
from search_allocator import SearchConfig, SearchEnvironment, SearchState
from timing_model import TimingEstimate, load_timing_profiles


class TestBenchmarkWorkloads(unittest.TestCase):
    def test_fixed_seeds_are_reproducible_without_global_rng_side_effects(self):
        state = random.getstate()
        first = generate_suite(ROOT)
        self.assertEqual(first, generate_suite(ROOT))
        self.assertEqual(random.getstate(), state)
        self.assertNotEqual(synthetic_program(12, "medium", "moderate", 1),
                            synthetic_program(12, "medium", "moderate", 2))
        self.assertEqual(len(first), 13)
        self.assertGreater(len(generate_suite(ROOT, "large")), len(first))

    def test_every_workload_parses_and_has_requested_density_and_cost_coverage(self):
        workloads = generate_suite(ROOT)
        seen_k, seen_distribution, seen_frequency = set(), set(), set()
        densities = {}
        profile = load_timing_profiles(ROOT / "timing_profiles.json")["baseline"]
        with tempfile.TemporaryDirectory() as directory:
            for workload in workloads:
                path = Path(directory) / "program.asm"
                path.write_text(workload["assembly"])
                program = parse_assembly(path)
                live = analyze_liveness(program)
                graph = build_interference_graph(live)
                frequencies = ExecutionProfile(tuple(workload["frequencies"]))
                frequencies.validate_length(len(program))
                self.assertEqual(set(graph), set(live.intervals))
                seen_k.update(workload["register_counts"])
                if workload["kind"] == "regression":
                    continue
                seen_distribution.add(workload["distribution"])
                seen_frequency.add(workload["frequency_category"])
                n = len(graph)
                densities[(workload["density_category"], n)] = sum(map(len, graph.values())) / (n * (n - 1))
                penalties = list(estimate_spill_penalties(program, frequencies, profile.execution_costs, WorkCounters()).values())
                if workload["distribution"] == "uniform":
                    self.assertEqual(min(penalties), max(penalties))
                else:
                    self.assertGreater(max(penalties), min(penalties))
        self.assertEqual(seen_k, {2, 3, 4, 8})
        self.assertEqual(seen_distribution, {"uniform", "moderate", "skewed"})
        self.assertEqual(seen_frequency, {"uniform", "nonuniform"})
        for n in (6, 12):
            self.assertLess(densities[("low", n)], densities[("medium", n)])
            self.assertLess(densities[("medium", n)], densities[("high", n)])

    def test_ablation_pairs_change_exactly_one_factor(self):
        base = SearchConfig(global_work_budget=50000, decision_work_budget=5000)
        experiments = configurations(base)
        self.assertEqual(len(experiments), 25)
        for experiment in experiments[1:]:
            anchor = asdict(replace(base, trigger=experiment.config.trigger, risk=experiment.config.risk))
            changed = [key for key, value in asdict(experiment.config).items() if value != anchor[key]]
            self.assertEqual(len(changed), 0 if experiment.setting == "primary" else 1)
            self.assertEqual(experiment.config.global_work_budget, 50000)
            self.assertEqual(experiment.config.decision_work_budget, 5000)
        self.assertEqual({e.config.depth for e in experiments[1:]}, {1, 2, 3})
        self.assertEqual({e.config.width for e in experiments[1:]}, {1, 2, 3})
        self.assertEqual({e.config.quiescence_depth for e in experiments[1:]}, {0, 2})


class TestBenchmarkExports(unittest.TestCase):
    def experiment(self):
        config = json.loads((ROOT / "timing_profiles.json").read_text())
        experiment = new_experiment("default", config, "baseline", SearchConfig())
        experiment["workloads"] = experiment["workloads"][:1]
        return experiment

    def test_csv_structure_replay_correctness_and_regression(self):
        with tempfile.TemporaryDirectory() as directory:
            left, right = Path(directory) / "left", Path(directory) / "right"
            rows = execute(self.experiment(), left, progress=False)
            self.assertEqual(len(rows), 25)
            self.assertTrue(all(r["valid"] and r["status"] == "ok" for r in rows))
            greedy = rows[0]
            self.assertEqual((greedy["awu"], greedy["ecu"], greedy["total_atu_r1"]), (160, 3, 163))
            self.assertEqual([greedy[f"total_atu_r{r}"] for r in RUNS], [160 + r * 3 for r in RUNS])
            with (left / "results.csv").open(newline="") as source:
                reader = csv.DictReader(source)
                self.assertEqual(reader.fieldnames, FIELDS)
                exported = list(reader)
            self.assertEqual(len(exported), 25)
            self.assertEqual(json.loads(exported[0]["spilled_registers"]), ["v1"])
            for row in rows:
                self.assertEqual(sum(row["work_awu"].values()), row["awu"])
                for op in DIAGNOSTIC_OPERATIONS & row["work_awu"].keys():
                    self.assertEqual(row["work_awu"][op], 0)
            replay = json.loads((left / "experiment.json").read_text())
            execute(replay, right, progress=False)
            for filename in ("results.csv", "work_counters.csv", "sum_max.csv", "ablations.csv"):
                self.assertEqual((left / filename).read_bytes(), (right / filename).read_bytes())
            self.assertEqual(len(sum_max_analysis(rows)), 12)
            ablations = ablation_analysis(rows)
            self.assertEqual(len(ablations), 20)
            self.assertTrue(all(r["status"] == "ok" for r in ablations))
            self.assertIn("Primary per-algorithm results", (left / "summary.md").read_text())

    def test_failed_programs_and_allocators_are_not_discarded(self):
        experiment = self.experiment()
        experiment["workloads"][0]["assembly"] = "OUTPUT undefined\n"
        with tempfile.TemporaryDirectory() as directory:
            rows = execute(experiment, Path(directory), progress=False)
            self.assertEqual(len(rows), 25)
            self.assertTrue(all(r["status"] == "error" and not r["valid"] and r["error"] for r in rows))
        with tempfile.TemporaryDirectory() as directory, patch("benchmark.greedy_allocate", side_effect=RuntimeError("fixture failure")):
            rows = execute(self.experiment(), Path(directory), progress=False)
            self.assertEqual(rows[0]["status"], "error")
            self.assertTrue(all(r["comparison_status"] == "baseline_failed" for r in rows[1:]))

    def test_cycle_profiles_are_explicitly_unsupported_for_atu_exports(self):
        experiment = self.experiment()
        experiment["profile_name"] = "low_memory_cost"
        with tempfile.TemporaryDirectory() as directory:
            rows = execute(experiment, Path(directory), progress=False)
            self.assertEqual(len(rows), 25)
            self.assertTrue(all(r["status"] == "unsupported" and r["allocation_atu"] is None for r in rows))
            self.assertIn("unsupported", (Path(directory) / "summary.md").read_text())

    def test_budget_limits_are_reported_not_treated_as_failures(self):
        experiment = self.experiment()
        experiment["search_base"]["global_work_budget"] = 0
        with tempfile.TemporaryDirectory() as directory:
            rows = execute(experiment, Path(directory), progress=False)
            self.assertTrue(all(r["status"] == "ok" for r in rows))
            self.assertTrue(all(r["budget_exhaustions"] > 0 and r["fallback_decisions"] > 0 for r in rows[1:]))


class TestBenchmarkAnalysis(unittest.TestCase):
    def test_actual_timing_break_even_and_no_advantage_cases(self):
        profile = load_timing_profiles(ROOT / "timing_profiles.json")["baseline"]
        def timing(allocation, execution):
            return TimingEstimate(profile, "same-workload", (1,), {"test": allocation},
                                  {"test": execution}, None)
        baseline = timing(10, 5)
        fields = payback_fields(baseline, timing(20, 3))
        self.assertEqual(fields["search_break_even_runs"], 5)
        self.assertEqual(fields["strictly_better_from"], 6)
        self.assertEqual(fields["search_payback_status"], "positive_threshold")
        self.assertEqual(payback_fields(baseline, timing(20, 5))["search_payback_status"], "no_execution_cost_advantage")
        self.assertEqual(payback_fields(baseline, timing(5, 3))["search_break_even_runs"], 0)
        no_execution_gain = payback_fields(baseline, timing(5, 5))
        self.assertEqual(no_execution_gain["search_payback_status"], "dominates_without_positive_threshold")
        self.assertFalse(no_execution_gain["execution_cost_advantage"])
        self.assertEqual(payback_fields(baseline, baseline)["search_payback_status"], "equal_all_costs")
        reverse = payback_fields(baseline, timing(5, 6))
        self.assertEqual(reverse["break_even_algorithm"], "baseline")
        self.assertIsNone(reverse["search_break_even_runs"])

    def test_static_risk_distributions_differ_without_requiring_decision_disagreement(self):
        # Unit-test fixture, deliberately not added to the benchmark suite.
        # Risk vectors (3,3) and (0,5) reverse the ranking under sum versus max.
        graph = {"a": {"b", "c"}, "b": {"a"}, "c": {"a"}}
        intervals = {v: LiveInterval(v, i, i, []) for i, v in enumerate(graph)}
        state = SearchState({"a": "R0"}, [(1, 1, "b"), (1, 2, "c")], dict.fromkeys(graph, 0))
        scores = {}
        for risk in ("sum", "max"):
            scores[risk] = []
            for penalties in ({"a": 10, "b": 3, "c": 3}, {"a": 10, "b": 0, "c": 5}):
                env = SearchEnvironment(graph, intervals, ("R0",), {"a": 10, "b": 1, "c": 1},
                                        penalties, SearchConfig(risk=risk), 2)
                scores[risk].append(env.evaluate(state))
        self.assertEqual(scores, {"sum": [6, 5], "max": [3, 5]})
        self.assertGreater(scores["sum"][0], scores["sum"][1])
        self.assertLess(scores["max"][0], scores["max"][1])
