from fractions import Fraction
from io import StringIO
from pathlib import Path
import random
import unittest
from unittest.mock import patch

from allocator import validate_allocation
from benchmark import _metadata
from cost_model import ExecutionCostTable, ExecutionProfile, WorkCounters, estimate_spill_penalties
from instruction import Instruction
from interference import build_interference_graph
from interval_model import peak_register_pressure, refined_intervals, structural_features, validate_representation
from liveness import analyze_liveness
from optimality_oracle import OracleLimits, solve_exhaustive, solve_interval
from parser import parse_assembly
from timing_model import load_timing_profiles

ROOT = Path(__file__).resolve().parents[1]


def problem(source):
    with patch("builtins.open", return_value=StringIO(source)):
        program = parse_assembly("in-memory.asm")
    live = analyze_liveness(program)
    graph = build_interference_graph(live)
    return program, live, graph, refined_intervals(live)


class TestEventIntervals(unittest.TestCase):
    def test_read_before_write_and_disjoint_intervals(self):
        program, live, graph, intervals = problem("INPUT a\nMOV b, a\nOUTPUT b\nINPUT c\nOUTPUT c\n")
        self.assertEqual(graph, {"a": set(), "b": set(), "c": set()})
        self.assertEqual(intervals, {"a": (1, 3), "b": (3, 5), "c": (7, 9)})
        self.assertEqual(peak_register_pressure(live), 1)
        validate_representation(graph, intervals)

    def test_dead_write_pressure_and_repeated_reads(self):
        program, live, graph, intervals = problem("INPUT a\nINPUT dead\nADD b, a, a\nOUTPUT b\n")
        self.assertEqual(graph, {"a": {"dead"}, "dead": {"a"}, "b": set()})
        self.assertEqual(intervals["dead"], (3, 4))
        self.assertEqual(live.intervals["a"].uses, [2, 2])
        self.assertEqual(live.use[2], {"a"})
        self.assertEqual(max(map(len, live.live_in + live.live_out)), 1)
        self.assertEqual(peak_register_pressure(live), 2)
        profile = load_timing_profiles(ROOT / "timing_profiles.json")["baseline"]
        self.assertEqual(_metadata({"frequencies": [1]*4}, program, live, graph, profile)["peak_live"], 2)
        validate_representation(graph, intervals)

    def test_partial_nested_and_shared_pressure_peaks(self):
        for source, feature in [
            ("INPUT a\nINPUT b\nOUTPUT a\nINPUT c\nOUTPUT b\nOUTPUT c\n", "partial_overlap"),
            ("INPUT a\nINPUT b\nOUTPUT b\nINPUT c\nOUTPUT c\nOUTPUT a\n", "nested"),
            ("INPUT a\nINPUT b\nINPUT c\nOUTPUT a\nOUTPUT b\nINPUT d\nINPUT e\nOUTPUT c\nOUTPUT d\nOUTPUT e\n", "shared_clique_peaks")]:
            _, live, graph, intervals = problem(source)
            self.assertTrue(structural_features(graph, intervals)[feature])
            self.assertEqual(peak_register_pressure(live), structural_features(graph, intervals)["max_clique_size"])


class TestExactOracles(unittest.TestCase):
    def check(self, graph, intervals, prices, k):
        flow = solve_interval(graph, intervals, prices, k)
        reference = solve_exhaustive(graph, prices, k)
        self.assertEqual(flow.status, "optimal", flow.reason)
        self.assertEqual(reference.status, "optimal", reference.reason)
        self.assertEqual(flow.optimum_exact, reference.optimum_exact)
        for result in (flow, reference):
            validate_allocation(graph, k, result)
            self.assertEqual(sum((Fraction(prices[r]) for r in result.spills), Fraction()), result.optimum_exact)
        return flow

    def test_original_program_for_multiple_k(self):
        program = parse_assembly(ROOT / "program.asm")
        live = analyze_liveness(program)
        graph, intervals = build_interference_graph(live), refined_intervals(live)
        prices = estimate_spill_penalties(program, ExecutionProfile.uniform(len(program)), ExecutionCostTable(), WorkCounters())
        for k, expected in ((1, 5), (2, 2), (3, 0), (8, 0)):
            self.assertEqual(self.check(graph, intervals, prices, k).optimum_cost, expected)

    def test_small_random_valid_programs_against_independent_reference(self):
        for seed in range(12):
            rng = random.Random(seed)
            active, program = [], []
            for i in range(2 + seed % 7):
                reg = f"v{i}"
                program.append(Instruction("INPUT", reg, ()))
                active.append(reg)
                if len(active) > 1 and rng.random() < .6:
                    program.append(Instruction("OUTPUT", None, (active.pop(rng.randrange(len(active))),)))
            program.extend(Instruction("OUTPUT", None, (reg,)) for reg in active)
            live = analyze_liveness(program)
            graph, intervals = build_interference_graph(live), refined_intervals(live)
            prices = {reg: rng.randrange(0, 20) for reg in graph}
            for k in (1, 2, 3):
                with self.subTest(seed=seed, k=k):
                    self.check(graph, intervals, prices, k)

    def test_dead_definitions_zero_penalties_and_exact_fraction_prices(self):
        _, _, graph, intervals = problem("INPUT a\nINPUT dead\nOUTPUT a\n")
        self.check(graph, intervals, {"a": .1, "dead": .3}, 1)
        self.assertEqual(self.check(graph, intervals, {"a": 0, "dead": 0}, 1).optimum_cost, 0)
        self.assertEqual(self.check({}, {}, {}, 8).optimum_cost, 0)

    def test_limits_return_legal_unproven_incumbents(self):
        _, _, graph, intervals = problem("INPUT a\nINPUT b\nOUTPUT a\nOUTPUT b\n")
        for limits in (OracleLimits(max_work=0), OracleLimits(max_network_nodes=1), OracleLimits(max_network_edges=0)):
            result = solve_interval(graph, intervals, {"a": 2, "b": 3}, 1, limits)
            self.assertEqual(result.status, "incomplete")
            self.assertFalse(result.proven)
            self.assertIsNone(result.optimum_cost)
            validate_allocation(graph, 1, result)
            self.assertLessEqual(sum(result.work.values()), limits.max_work)
        result = solve_exhaustive(graph, {"a": 2, "b": 3}, 1, OracleLimits(max_work=1))
        self.assertEqual(result.status, "incomplete")
        validate_allocation(graph, 1, result)

    def test_manually_supplied_graph_is_not_assumed_interval(self):
        graph = {"a": {"b", "d"}, "b": {"a", "c"}, "c": {"b", "d"}, "d": {"a", "c"}}
        intervals = dict.fromkeys(graph, (0, 2))
        result = solve_interval(graph, intervals, dict.fromkeys(graph, 1), 2)
        self.assertEqual(result.status, "unsupported")
        self.assertFalse(result.proven)
        self.assertIsNone(result.incumbent_cost)
        reference = solve_exhaustive(graph, dict.fromkeys(graph, 1), 2)
        self.assertEqual(reference.optimum_cost, 0)
        validate_allocation(graph, 2, reference)

    def test_invalid_inputs_and_resource_configuration(self):
        for value in (-1, True, 1.5):
            with self.assertRaises(ValueError):
                OracleLimits(max_work=value)
        for price in (-1, float("inf"), float("nan"), True, "1"):
            with self.assertRaises(ValueError):
                solve_interval({"a": set()}, {"a": (0, 1)}, {"a": price}, 1)
