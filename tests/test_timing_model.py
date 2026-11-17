from contextlib import redirect_stderr, redirect_stdout
from dataclasses import replace
from io import StringIO
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from allocator import greedy_allocate
from cost_model import AllocatorCostTable, ExecutionCostTable, ExecutionProfile, WorkCounters, estimate_execution_cost
from interference import build_interference_graph
from liveness import analyze_liveness
from main import main
from parser import parse_assembly
from timing_model import compare_allocations, estimate_timing, load_timing_profiles, workload_fingerprint


ROOT = Path(__file__).resolve().parents[1]


class TimingFixture(unittest.TestCase):
    def setUp(self):
        self.profiles = load_timing_profiles(ROOT / "timing_profiles.json")
        self.program = parse_assembly(ROOT / "program.asm")
        self.liveness = analyze_liveness(self.program)
        self.graph = build_interference_graph(self.liveness)
        self.result = greedy_allocate(self.graph, 2, self.liveness.intervals)
        self.frequencies = ExecutionProfile.uniform(len(self.program))
        self.execution = estimate_execution_cost(self.program, self.result, self.frequencies)

    def timing(self, profile=None, work=None, execution=None, frequencies=None, num_registers=2):
        return estimate_timing(
            self.result.work if work is None else work,
            self.execution if execution is None else execution,
            self.profiles["baseline"] if profile is None else profile,
            workload_id=workload_fingerprint(self.program),
            execution_profile=self.frequencies if frequencies is None else frequencies,
            num_registers=num_registers,
        )


class TestTimingAggregation(TimingFixture):
    def test_unit_profile_preserves_abstract_counts_and_decisions(self):
        timing = self.timing()
        self.assertEqual(timing.allocation_cost, 160)
        self.assertEqual(timing.execution_overhead, 3)
        self.assertIsNone(timing.allocation_us)
        self.assertIsNone(timing.execution_overhead_us)
        self.assertEqual(timing.total_for_runs(100), 460)
        self.assertEqual(self.execution.allocation_overhead_ecu, 3)
        self.assertEqual(AllocatorCostTable().estimate(self.result.work), 160)
        self.assertEqual(self.result.spills, {"v1"})

    def test_cycles_use_distinct_clocks(self):
        timing = self.timing(self.profiles["low_memory_cost"])
        self.assertEqual(timing.allocation_cost, 302)
        self.assertEqual(timing.overhead_by_operation, {"spill_store": 4, "spill_reload": 8, "register_move": 0})
        self.assertAlmostEqual(timing.allocation_us, 302 / 3000)
        self.assertAlmostEqual(timing.execution_overhead_us, 12 / 2000)
        self.assertAlmostEqual(timing.total_for_runs(100), 302 / 3000 + 100 * 12 / 2000)

    def test_rescoring_does_not_rerun_allocation_or_use_awu_ecu_totals(self):
        before = (self.result.assignments.copy(), self.result.trace.copy(), self.result.work.counts.copy())
        low = self.timing(self.profiles["low_memory_cost"])
        high = self.timing(self.profiles["high_memory_cost"])
        self.assertEqual(low.allocation_cost, high.allocation_cost)
        self.assertEqual(high.execution_overhead, 200)
        profile = replace(self.profiles["low_memory_cost"], allocator_costs=AllocatorCostTable({"priority_calculations": 9}))
        custom = self.timing(profile)
        # All other costs here revert to their explicit unit coefficients.
        self.assertEqual(custom.allocation_cost, 160 + 8 * 6)
        self.assertEqual(before, (self.result.assignments, self.result.trace, self.result.work.counts))

    def test_frequencies_scale_only_execution_time(self):
        frequencies = ExecutionProfile.uniform(len(self.program), 10)
        execution = estimate_execution_cost(self.program, self.result, frequencies)
        base = self.timing(self.profiles["low_memory_cost"])
        hot = self.timing(self.profiles["low_memory_cost"], execution=execution, frequencies=frequencies)
        self.assertEqual(hot.allocation_cost, base.allocation_cost)
        self.assertEqual(hot.execution_overhead, base.execution_overhead * 10)
        with self.assertRaises(ValueError):
            self.timing(execution=execution)  # mismatched frequency metadata

    def test_clockless_cycles_cannot_be_added(self):
        profile = replace(self.profiles["low_memory_cost"], allocator_clock_ghz=None)
        timing = self.timing(profile)
        self.assertEqual(timing.allocation_cost, 302)
        self.assertIsNone(timing.allocation_us)
        with self.assertRaises(ValueError):
            timing.total_for_runs(1)

    def test_original_cost_is_separate_and_not_added_to_comparison_total(self):
        profile = replace(self.profiles["baseline"], execution_costs=ExecutionCostTable(
            opcode_costs={"INPUT": 2, "ADD": 2, "MUL": 5, "OUTPUT": 1}))
        timing = self.timing(profile)
        self.assertEqual(sum(timing.original_by_opcode.values()), 14)
        self.assertEqual(timing.total_for_runs(1), 163)
        self.assertEqual(compare_allocations(timing, timing, 1).baseline_total, 163)

    def test_missing_original_cost_is_rejected(self):
        profile = replace(self.profiles["baseline"], execution_costs=ExecutionCostTable(opcode_costs={"INPUT": 1}))
        with self.assertRaises(ValueError):
            self.timing(profile)

    def test_trace_independence(self):
        untraced = greedy_allocate(self.graph, 2, self.liveness.intervals, record_trace=False)
        self.assertEqual(self.timing(work=untraced.work), self.timing())
        self.assertEqual(untraced.assignments, self.result.assignments)
        self.assertEqual(untraced.trace, [])

    def test_register_count_mismatch_requires_rerun(self):
        profile = replace(self.profiles["baseline"], num_registers=3)
        with self.assertRaises(ValueError):
            self.timing(profile)
        rerun = greedy_allocate(self.graph, 3, self.liveness.intervals)
        execution = estimate_execution_cost(self.program, rerun)
        timing = self.timing(profile, work=rerun.work, execution=execution, num_registers=3)
        self.assertEqual(timing.execution_overhead, 0)

    def test_zero_and_extreme_values(self):
        profile = replace(self.profiles["baseline"],
                          execution_costs=ExecutionCostTable(0, 0, 0),
                          allocator_costs=AllocatorCostTable({key: 0 for key in self.profiles["baseline"].allocator_costs.coefficients}))
        zero = self.timing(profile)
        self.assertEqual(zero.total_for_runs(10**400), 0)
        self.assertEqual(self.timing().total_for_runs(0), 160)
        with self.assertRaises(ValueError):
            self.timing().total_for_runs(10**400)
        with self.assertRaises(ValueError):
            self.timing(replace(profile, allocator_costs=AllocatorCostTable({"neighbor_inspections": 1e308})))
        with self.assertRaises(ValueError):
            self.timing(replace(self.profiles["low_memory_cost"], allocator_clock_ghz=1e-320))


class TestComparisons(TimingFixture):
    def synthetic(self, allocation, overhead):
        # Generic policy outputs: no second allocator implementation is needed.
        execution = replace(self.execution, allocation_dynamic_counts={"spill_store": overhead,
                            "spill_reload": 0, "register_move": 0})
        return self.timing(work=WorkCounters({"priority_calculations": allocation}), execution=execution)

    def test_integer_break_even_and_strict_improvement(self):
        comparison = compare_allocations(self.synthetic(10, 5), self.synthetic(20, 3), 10)
        self.assertEqual(comparison.allocation_difference, 10)
        self.assertEqual(comparison.execution_difference, -2)
        self.assertEqual(comparison.status, "tradeoff")
        self.assertEqual(comparison.investment_algorithm, "alternative")
        self.assertEqual(comparison.break_even_runs, 5)
        self.assertEqual(comparison.strictly_better_from, 6)
        self.assertEqual((comparison.baseline_total, comparison.alternative_total), (60, 50))

    def test_noninteger_threshold_and_reversed_algorithms(self):
        left, right = self.synthetic(10, 5), self.synthetic(21, 3)
        forward = compare_allocations(left, right, 6)
        reverse = compare_allocations(right, left, 6)
        self.assertEqual((forward.break_even_runs, forward.strictly_better_from), (6, 6))
        self.assertEqual(reverse.break_even_runs, 6)
        self.assertEqual(reverse.investment_algorithm, "baseline")

    def test_no_break_even_equal_execution_and_equal_allocation(self):
        baseline = self.synthetic(10, 5)
        for alternative in (self.synthetic(20, 6), self.synthetic(20, 5)):
            comparison = compare_allocations(baseline, alternative, 100)
            self.assertEqual(comparison.status, "baseline_dominates")
            self.assertIsNone(comparison.break_even_runs)
        comparison = compare_allocations(baseline, self.synthetic(5, 3), 100)
        self.assertEqual(comparison.status, "alternative_dominates")
        equality = compare_allocations(baseline, baseline, 0)
        self.assertEqual(equality.status, "equal_for_all_runs")
        equal_allocation = compare_allocations(baseline, self.synthetic(10, 3), 0)
        self.assertEqual((equal_allocation.break_even_runs, equal_allocation.strictly_better_from), (0, 1))

    def test_comparison_context_and_run_validation(self):
        baseline = self.timing()
        for other in (replace(baseline, workload_id="other"),
                      replace(baseline, frequencies=(2,) * 6),
                      self.timing(self.profiles["low_memory_cost"]),
                      replace(baseline, original_by_opcode={"INPUT": 2})):
            with self.assertRaises(ValueError):
                compare_allocations(baseline, other, 1)
        for runs in (-1, 1.5, True):
            with self.assertRaises(ValueError):
                compare_allocations(baseline, baseline, runs)


class TestProfileParsing(unittest.TestCase):
    def setUp(self):
        self.config = json.loads((ROOT / "timing_profiles.json").read_text(encoding="utf-8"))

    def load(self, config=None, raw=None):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "profiles.json"
            path.write_text(json.dumps(config) if raw is None else raw, encoding="utf-8")
            return load_timing_profiles(path)

    def test_profiles_and_explicit_future_categories(self):
        profiles = self.load(self.config)
        self.assertEqual(set(profiles), {"baseline", "low_memory_cost", "high_memory_cost"})
        for profile in profiles.values():
            for name in ("state_clone_entries", "search_expansions", "evaluation_features", "pruning_tests"):
                self.assertIn(name, profile.allocator_costs.coefficients)

    def test_bad_numerical_values(self):
        for value in (-1, float("nan"), float("inf"), True, "1", 10**400):
            for category in ("execution", "allocator"):
                with self.subTest(value=value, category=category):
                    config = json.loads(json.dumps(self.config))
                    baseline = config["profiles"]["baseline"]
                    if category == "execution":
                        baseline["execution_costs"]["spill_store"] = value
                    else:
                        baseline["allocator_costs"]["priority_calculations"] = value
                    with self.assertRaises(ValueError):
                        self.load(config)

    def test_invalid_register_counts_and_clocks(self):
        for value in (0, -1, 1.5, True):
            config = json.loads(json.dumps(self.config))
            config["profiles"]["baseline"]["num_registers"] = value
            with self.assertRaises(ValueError):
                self.load(config)
        for value in (0, -1, float("inf"), True):
            config = json.loads(json.dumps(self.config))
            config["profiles"]["low_memory_cost"]["target_clock_ghz"] = value
            with self.assertRaises(ValueError):
                self.load(config)

    def test_missing_unknown_and_composite_fields(self):
        mutations = [
            lambda p: p["allocator_costs"].pop("priority_calculations"),
            lambda p: p["allocator_costs"].update(retries=1),
            lambda p: p["execution_costs"].update(unknown=1),
            lambda p: p.update(unknown=1),
            lambda p: p.update(unit="seconds"),
            lambda p: p.update(target_clock_ghz=2),  # clocks on analytical-time profile
        ]
        for mutate in mutations:
            config = json.loads(json.dumps(self.config))
            mutate(config["profiles"]["baseline"])
            with self.assertRaises(ValueError):
                self.load(config)
        with self.assertRaises(ValueError):
            self.load(raw='{"version": 1, "version": 1, "profiles": {}}')


class TestTimingCLI(unittest.TestCase):
    def run_main(self, arguments):
        output = StringIO()
        with redirect_stdout(output):
            main(arguments)
        return output.getvalue()

    def test_profile_runs_and_frequency_options(self):
        output = self.run_main(["--profile", "high_memory_cost", "--runs", "100", "--no-trace"])
        self.assertIn("Modeled allocation cost: 302 cycles", output)
        self.assertIn("Modeled execution overhead per invocation: 200 cycles", output)
        self.assertIn("10.1006667 microseconds", output)
        self.assertIn("Total allocator work: 160 AWU", output)
        self.assertIn("Allocation-induced overhead: 3 ECU", output)
        self.assertNotIn("evict_assign:", output)
        hot = self.run_main(["--frequency", "10", "--runs", "0"])
        self.assertIn("Allocation-induced overhead: 30 ECU", hot)
        self.assertIn("Modeled allocation + execution overhead for R=0: 160 ATU", hot)

    def test_config_register_count_reruns_allocator(self):
        config = json.loads((ROOT / "timing_profiles.json").read_text())
        config["profiles"]["baseline"]["num_registers"] = 3
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "profiles.json"
            path.write_text(json.dumps(config))
            with patch("main.greedy_allocate", wraps=greedy_allocate) as allocate:
                output = self.run_main(["--config", str(path), "--no-trace"])
                self.assertEqual(allocate.call_args.kwargs["num_registers"], 3)
        self.assertIn("Spilled registers: []", output)
        self.assertIn("Allocation-induced overhead: 0 ECU", output)

    def test_cli_rejects_invalid_arguments(self):
        for arguments in (["--profile", "missing"], ["--runs", "-1"],
                          ["--frequency", "nan"], ["--runs", "1.5"]):
            with self.subTest(arguments=arguments), redirect_stderr(StringIO()), redirect_stdout(StringIO()):
                with self.assertRaises(SystemExit) as error:
                    main(arguments)
                self.assertEqual(error.exception.code, 2)
