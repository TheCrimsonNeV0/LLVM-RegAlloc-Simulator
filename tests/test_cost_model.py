import unittest

from allocator import AllocationResult
from cost_model import (
    AllocatorCostTable,
    ExecutionCostTable,
    ExecutionProfile,
    WorkCounters,
    estimate_execution_cost,
)
from instruction import Instruction


class TestExecutionCostModel(unittest.TestCase):
    def setUp(self):
        self.program = [
            Instruction("INPUT", "a", ()),
            Instruction("ADD", "b", ("a", "a")),
            Instruction("OUTPUT", None, ("b",)),
        ]
        self.allocation = AllocationResult({"a": None, "b": "R0"}, {"a"})

    def test_default_profile_and_repeated_operand(self):
        report = estimate_execution_cost(self.program, self.allocation)
        self.assertEqual(ExecutionProfile.uniform(3).frequencies, (1, 1, 1))
        self.assertEqual(report.allocation_static_counts,
                         {"spill_store": 1, "spill_reload": 1, "register_move": 0})
        self.assertEqual(report.allocation_dynamic_counts, report.allocation_static_counts)
        self.assertEqual(report.allocation_overhead_ecu, 2)
        self.assertIsNone(report.original_program_ecu)

    def test_nonuniform_frequencies_and_costs(self):
        report = estimate_execution_cost(
            self.program, self.allocation, ExecutionProfile((2, 10, 0)),
            ExecutionCostTable(spill_store=3, spill_reload=5, register_move=7),
        )
        self.assertEqual(report.allocation_static_counts["spill_reload"], 1)
        self.assertEqual(report.allocation_dynamic_counts["spill_store"], 2)
        self.assertEqual(report.allocation_dynamic_counts["spill_reload"], 10)
        self.assertEqual(report.allocation_overhead_ecu, 56)

    def test_zero_and_fractional_frequencies_keep_static_sites(self):
        report = estimate_execution_cost(
            self.program, self.allocation, ExecutionProfile((0, 0.5, 1)),
        )
        self.assertEqual(report.allocation_static_counts["spill_store"], 1)
        self.assertEqual(report.allocation_dynamic_counts["spill_store"], 0)
        self.assertEqual(report.allocation_overhead_ecu, 0.5)

    def test_existing_mov_is_counted_only_as_original_instruction(self):
        program = [
            Instruction("INPUT", "a", ()),
            Instruction("MOV", "b", ("a",)),
            Instruction("OUTPUT", None, ("b",)),
        ]
        costs = ExecutionCostTable(register_move=99,
                                   opcode_costs={"INPUT": 2, "MOV": 5, "OUTPUT": 3})
        report = estimate_execution_cost(program, self.allocation, costs=costs)
        self.assertEqual(report.allocation_static_counts["register_move"], 0)
        self.assertEqual(report.allocation_overhead_ecu, 2)
        self.assertEqual(report.original_static_counts["MOV"], 1)
        self.assertEqual(report.original_ecu_by_opcode["MOV"], 5)
        self.assertEqual(report.original_program_ecu, 10)

    def test_distinct_spilled_sources_each_need_reload(self):
        program = [Instruction("INPUT", "a", ()), Instruction("INPUT", "b", ()),
                   Instruction("ADD", "c", ("a", "b"))]
        allocation = AllocationResult({"a": None, "b": None, "c": "R0"}, {"a", "b"})
        report = estimate_execution_cost(program, allocation)
        self.assertEqual(report.allocation_static_counts["spill_reload"], 2)
        self.assertEqual(report.allocation_overhead_ecu, 4)

    def test_dead_spilled_definition_retains_store_convention(self):
        report = estimate_execution_cost(
            [Instruction("INPUT", "dead", ())], AllocationResult({"dead": None}, {"dead"}),
        )
        self.assertEqual(report.allocation_overhead_ecu, 1)
        self.assertEqual(report.allocation_static_counts["spill_reload"], 0)

    def test_empty_program(self):
        report = estimate_execution_cost([], AllocationResult({}, set()),
                                         costs=ExecutionCostTable(opcode_costs={}))
        self.assertEqual(report.allocation_overhead_ecu, 0)
        self.assertEqual(report.original_program_ecu, 0)

    def test_profile_validation(self):
        for value in (-1, float("nan"), float("inf"), -float("inf"), True, "1"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                ExecutionProfile((value,))
        for count in (-1, 1.5, True):
            with self.subTest(count=count), self.assertRaises(ValueError):
                ExecutionProfile.uniform(count)
        with self.assertRaises(ValueError):
            estimate_execution_cost(self.program, self.allocation, ExecutionProfile((1,)))

    def test_cost_table_validation_and_missing_opcodes(self):
        for value in (-1, float("nan"), float("inf")):
            with self.subTest(value=value), self.assertRaises(ValueError):
                ExecutionCostTable(spill_reload=value)
            with self.subTest(value=value), self.assertRaises(ValueError):
                ExecutionCostTable(opcode_costs={"INPUT": value})
        with self.assertRaises(ValueError):
            estimate_execution_cost(self.program, self.allocation,
                                     costs=ExecutionCostTable(opcode_costs={"INPUT": 1}))
        with self.assertRaises(ValueError):
            estimate_execution_cost(self.program, AllocationResult({"missing": None}, {"missing"}))


class TestAllocatorCostModel(unittest.TestCase):
    def test_heap_and_sort_size_proxies(self):
        work = WorkCounters()
        work.heap("push", 4)  # 1 + ceil(log2(4)) = 3
        work.heap("pop", 5)   # 1 + ceil(log2(5)) = 4
        work.sort_conflicts(0)
        work.sort_conflicts(1)
        work.sort_conflicts(3)  # 3 * ceil(log2(3)) = 6
        self.assertEqual(work.counts, {"heap_pushes": 1, "heap_push_units": 3,
                                     "heap_pops": 1, "heap_pop_units": 4,
                                     "conflict_sort_units": 6})
        self.assertEqual(AllocatorCostTable().estimate(work), 13)

    def test_coefficients_can_rescore_same_counts(self):
        work = WorkCounters()
        work.add("neighbor_inspections", 5)
        work.add("retries", 2)
        self.assertEqual(AllocatorCostTable().estimate(work), 5)
        self.assertEqual(AllocatorCostTable({"neighbor_inspections": 3}).estimate(work), 15)
        self.assertEqual(work.counts["neighbor_inspections"], 5)
        with self.assertRaises(ValueError):
            AllocatorCostTable({"retries": 1})

    def test_unknown_operations_cannot_be_silently_free(self):
        work = WorkCounters()
        work.add("future_feature_visits", 3)
        with self.assertRaises(ValueError):
            AllocatorCostTable().estimate(work)
        self.assertEqual(AllocatorCostTable({"future_feature_visits": 2}).estimate(work), 6)

    def test_invalid_work_or_coefficients(self):
        for count in (-1, 1.5, True):
            with self.subTest(count=count), self.assertRaises(ValueError):
                WorkCounters().add("neighbor_inspections", count)
        for cost in (-1, float("nan"), float("inf")):
            with self.subTest(cost=cost), self.assertRaises(ValueError):
                AllocatorCostTable({"neighbor_inspections": cost})
        with self.assertRaises(ValueError):
            AllocatorCostTable().estimate(WorkCounters({"neighbor_inspections": -1}))
