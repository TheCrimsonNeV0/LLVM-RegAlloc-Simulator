from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import unittest
from unittest.mock import patch

from allocator import AllocationDecision, greedy_allocate
from cost_model import AllocatorCostTable, ExecutionProfile, estimate_execution_cost
from interference import build_interference_graph
from liveness import LiveInterval, analyze_liveness
from main import main
from parser import parse_assembly


class TestPerformanceIntegration(unittest.TestCase):
    def setUp(self):
        path = Path(__file__).resolve().parents[1] / "program.asm"
        self.program = parse_assembly(path)
        self.liveness = analyze_liveness(self.program)
        self.graph = build_interference_graph(self.liveness)

    def allocate(self, **options):
        return greedy_allocate(self.graph, 2, self.liveness.intervals, **options)

    def test_sample_policy_and_trace_are_unchanged(self):
        result = self.allocate()
        self.assertEqual(result.assignments,
                         {"v1": None, "v2": "R1", "v3": "R0", "v4": "R0", "v5": "R0"})
        self.assertEqual(result.trace, [
            AllocationDecision("assign", "v1", "R0"),
            AllocationDecision("assign", "v2", "R1"),
            AllocationDecision("evict_assign", "v3", "R0", ("v1",)),
            AllocationDecision("retry", "v1"),
            AllocationDecision("spill", "v1"),
            AllocationDecision("assign", "v4", "R0"),
            AllocationDecision("assign", "v5", "R0"),
        ])
        self.assertEqual(result.spill_weights,
                         {"v1": 0.75, "v2": 0.75, "v3": 1, "v4": 1, "v5": 1})
        report = estimate_execution_cost(self.program, result)
        self.assertEqual(report.allocation_overhead_ecu, 3)
        self.assertEqual(report.allocation_static_counts,
                         {"spill_store": 1, "spill_reload": 2, "register_move": 0})

    def test_frequency_changes_cost_only(self):
        result = self.allocate()
        before = result.work.counts.copy()
        baseline = estimate_execution_cost(self.program, result)
        hot = estimate_execution_cost(self.program, result,
                                       ExecutionProfile.uniform(len(self.program), 10))
        self.assertEqual(hot.allocation_overhead_ecu, baseline.allocation_overhead_ecu * 10)
        self.assertEqual(hot.allocation_static_counts, baseline.allocation_static_counts)
        self.assertEqual(result.work.counts, before)
        again = self.allocate()
        self.assertEqual(again.assignments, result.assignments)
        self.assertEqual(again.trace, result.trace)
        self.assertEqual(again.work, result.work)

    def test_failed_candidate_and_retry_work_is_counted(self):
        result = self.allocate()
        work = result.work.counts
        # v3 evaluates both occupied registers; v1's retry inspects both and
        # rejects them by weight before reaching eviction-limit checks.
        self.assertEqual(work["candidate_evaluations"], 4)
        self.assertEqual(work["victim_weight_reads"], 4)
        self.assertEqual(work["eviction_limit_checks"], 2)
        self.assertEqual(work["candidate_records"], 2)
        self.assertEqual(work["candidate_selection_comparisons"], 1)
        self.assertEqual(work["retry_checks"], 6)
        self.assertEqual(work["retries"], 1)
        self.assertEqual(work["heap_build_calls"], 1)
        self.assertEqual(work["heap_build_items"], 5)
        self.assertEqual(work["heap_pushes"], 1)  # eviction only, not initialization
        self.assertEqual(work["heap_push_units"], 3)  # queue size 3 after push
        self.assertEqual(work["heap_pops"], 6)
        self.assertEqual(work["heap_pop_units"], 16)  # sizes 5,4,3,3,2,1
        self.assertEqual(work["conflict_queries"], 18)
        self.assertEqual(work["neighbor_inspections"], 33)
        self.assertEqual(AllocatorCostTable().estimate(result.work), 160)

    def test_trace_and_runtime_diagnostics_do_not_change_modeled_totals(self):
        traced = self.allocate()
        with patch("allocator.perf_counter", side_effect=[10, 10.125]):
            untraced = self.allocate(record_trace=False, measure_runtime=True)
        self.assertEqual(untraced.trace, [])
        self.assertEqual(untraced.assignments, traced.assignments)
        self.assertEqual(untraced.work, traced.work)
        self.assertEqual(untraced.metrics.allocation_seconds, 0.125)
        self.assertIsNone(traced.metrics.allocation_seconds)
        self.assertEqual(estimate_execution_cost(self.program, untraced),
                         estimate_execution_cost(self.program, traced))
        with patch("allocator.perf_counter", side_effect=AssertionError("Unexpected timer")):
            self.allocate(record_trace=False)

    def test_single_isolated_node_has_hand_counted_work(self):
        result = greedy_allocate({"a": set()}, 1, {"a": LiveInterval("a", 0, 1, [1])})
        self.assertEqual(AllocatorCostTable().estimate(result.work), 15)
        self.assertEqual(result.work.counts["conflict_queries"], 2)
        self.assertEqual(result.work.counts.get("neighbor_inspections", 0), 0)
        self.assertEqual(result.work.counts.get("heap_pushes", 0), 0)

    def test_eviction_guard_short_circuits_after_first_blocked_victim(self):
        graph = {"a": {"c"}, "b": {"c"}, "c": {"a", "b"}}
        intervals = {"a": LiveInterval("a", 0, 4, [4]),
                     "b": LiveInterval("b", 1, 4, [4]),
                     "c": LiveInterval("c", 2, 3, [3])}
        result = greedy_allocate(graph, 1, intervals, max_evictions_per_register=0)
        self.assertEqual(result.work.counts["victim_weight_reads"], 2)
        self.assertEqual(result.work.counts["eviction_limit_checks"], 1)
        self.assertEqual(result.metrics.eviction_limit_blocks, 1)
        self.assertEqual(result.work.counts["conflict_sort_units"], 4)

    def test_main_reports_analytical_units(self):
        output = StringIO()
        with redirect_stdout(output):
            main()
        self.assertIn("Allocation-induced overhead: 3 ECU", output.getvalue())
        self.assertIn("Total allocator work: 160 AWU", output.getvalue())
        self.assertNotIn("Host runtime diagnostic", output.getvalue())
