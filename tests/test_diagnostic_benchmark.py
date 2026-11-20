from copy import deepcopy
from fractions import Fraction
import csv
import json
from pathlib import Path
import random
import tempfile
import unittest

from diagnostic_benchmark import ROOT, _prepare, new_experiment, optimality_gap, run
from diagnostic_workloads import FAMILIES, generate_diagnostics, verify_family
from interval_model import structural_features
from optimality_oracle import solve_interval
from timing_model import load_timing_profiles


class TestDiagnosticWorkloads(unittest.TestCase):
    def test_generation_is_reproducible_and_structures_are_present(self):
        state = random.getstate()
        workloads = generate_diagnostics(ROOT)
        self.assertEqual(workloads, generate_diagnostics(ROOT))
        self.assertEqual(state, random.getstate())
        self.assertEqual({w["family"] for w in workloads}, set(FAMILIES) | {"regression"})
        self.assertEqual({w["size_category"] for w in workloads}, {"small", "medium", "large"})
        self.assertEqual(len(workloads), 43)
        profile = load_timing_profiles(ROOT / "timing_profiles.json")["baseline"]
        with tempfile.TemporaryDirectory() as directory:
            for workload in workloads:
                with self.subTest(workload=workload["name"]):
                    p, live, graph, intervals, features, frequencies, prices = _prepare(workload, Path(directory), profile)
                    self.assertEqual(len(p), len(workload["frequencies"]))
                    self.assertEqual(features, structural_features(graph, intervals))
                    self.assertEqual(len(graph), workload["intended_registers"])
        corrupted = deepcopy(workloads[1])
        corrupted["intended_registers"] = 999
        with self.assertRaises(ValueError):
            verify_family(corrupted, {"cluster_graph": True, "partial_overlap": True, "nested": True,
                "shared_clique_peaks": True, "components": 1}, {}, {})


class TestDiagnosticEvaluation(unittest.TestCase):
    def experiment(self):
        experiment = new_experiment(ROOT / "timing_profiles.json")
        experiment["workloads"] = experiment["workloads"][:2]
        experiment["calibration_workloads"] = []
        return experiment

    def test_proofs_gaps_exports_and_exact_replay(self):
        with tempfile.TemporaryDirectory() as directory:
            left, right = Path(directory) / "left", Path(directory) / "right"
            rows = run(self.experiment(), left, progress=False)
            self.assertEqual(len(rows), 25)
            self.assertTrue(all(r["valid"] and r["status"] == "ok" and r["geometry_verified"] for r in rows))
            greedy = next(r for r in rows if r["workload"] == "regression_five_registers" and r["k"] == 2 and r["algorithm"] == "greedy")
            self.assertEqual((greedy["awu"], greedy["ecu"], greedy["optimal_ecu"], greedy["absolute_ecu_gap"]), (160, 3, 2, 1))
            self.assertEqual(greedy["relative_ecu_gap"], .5)
            self.assertEqual(greedy["total_atu_r100"], 460)
            search = next(r for r in rows if r["k"] == 2 and r["algorithm"] == "all_decisions/sum")
            self.assertEqual(search["absolute_ecu_gap"], 0)
            # Oracle work is separate and never added to the work dictionaries.
            self.assertEqual(sum(search["work_awu"].values()), search["awu"])
            self.assertNotIn("residual_edge_inspections", search["work_counts"])
            replay = json.loads((left / "experiment.json").read_text())
            run(replay, right, progress=False)
            for filename in ("results.csv", "oracles.csv", "sum_max.csv", "oracle_calibration.csv", "work_counters.csv"):
                self.assertEqual((left / filename).read_bytes(), (right / filename).read_bytes())
            with (left / "oracles.csv").open(newline="") as source:
                oracles = list(csv.DictReader(source))
            self.assertTrue(all(r["proven"] == "True" for r in oracles))

    def test_incomplete_oracles_do_not_become_zero_cost_optima(self):
        experiment = self.experiment()
        experiment["oracle_limits"]["max_work"] = 0
        experiment["reference_work"] = 0
        with tempfile.TemporaryDirectory() as directory:
            rows = run(experiment, Path(directory), progress=False)
            self.assertTrue(all(r["status"] == "ok" for r in rows))
            self.assertTrue(all(not r["oracle_proven"] and r["oracle_status"] == "incomplete" for r in rows))
            self.assertTrue(all(r["optimal_ecu"] is None and r["absolute_ecu_gap"] is None for r in rows))

    def test_unit_ecu_and_profile_timing_optima_have_separate_units(self):
        experiment = self.experiment()
        experiment["workloads"] = experiment["workloads"][:1]
        experiment["timing_configuration"]["profiles"]["baseline"]["execution_costs"].update(spill_store=3, spill_reload=7)
        with tempfile.TemporaryDirectory() as directory:
            rows = run(experiment, Path(directory), progress=False)
            greedy = next(r for r in rows if r["algorithm"] == "greedy" and r["k"] == 2)
            self.assertEqual(greedy["optimal_ecu"], 2)
            self.assertEqual(greedy["optimal_execution_atu"], 10)
            self.assertEqual(greedy["execution_atu_gap"], 7)

    def test_gap_unknown_zero_and_suboptimal_cases(self):
        self.assertEqual(optimality_gap(3, Fraction(2)), (1, .5, "defined"))
        self.assertEqual(optimality_gap(3, None), (None, None, "unknown"))
        self.assertEqual(optimality_gap(0, Fraction(0)), (0, 0, "zero_optimum"))
        self.assertEqual(optimality_gap(2, Fraction(0)), (2, None, "undefined_zero_optimum"))
        with self.assertRaises(ValueError):
            optimality_gap(1, Fraction(2))

    def test_corrupt_workload_is_not_silently_discarded(self):
        experiment = self.experiment()
        experiment["workloads"] = experiment["workloads"][:1]
        experiment["workloads"][0]["assembly"] = "OUTPUT undefined\n"
        with tempfile.TemporaryDirectory() as directory:
            rows = run(experiment, Path(directory), progress=False)
            self.assertEqual(len(rows), 15)
            self.assertTrue(all(r["status"] == "error" and r["error"] for r in rows))
