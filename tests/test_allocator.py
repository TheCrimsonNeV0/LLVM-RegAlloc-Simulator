import unittest

from allocator import AllocationResult, greedy_allocate, validate_allocation
from liveness import LiveInterval


class TestGreedyAllocator(unittest.TestCase):

    def setUp(self):
        self.graph = {
            "v1": {"v2", "v3"},
            "v2": {"v1", "v3", "v4"},
            "v3": {"v1", "v2"},
            "v4": {"v2"},
            "v5": set(),
        }
        self.intervals = {
            "v1": LiveInterval("v1", 0, 3, [2, 3]),
            "v2": LiveInterval("v2", 1, 4, [2, 4]),
            "v3": LiveInterval("v3", 2, 3, [3]),
            "v4": LiveInterval("v4", 3, 4, [4]),
            "v5": LiveInterval("v5", 4, 5, [5]),
        }

    def test_three_registers_no_spills(self):
        result = greedy_allocate(self.graph, 3, self.intervals)
        self.assertEqual(result.spills, set())

    def test_two_registers_requires_spill(self):
        result = greedy_allocate(self.graph, 2, self.intervals)
        # v3 has higher density than v1, so it evicts v1 on R0.
        self.assertEqual(result.spills, {"v1"})
        self.assertEqual(result.metrics.weighted_spill_cost, 3.0)

    def test_interfering_registers_differ(self):
        result = greedy_allocate(self.graph, 3, self.intervals)

        for reg, neighbors in self.graph.items():
            for neighbor in neighbors:
                self.assertNotEqual(
                    result.assignments[reg],
                    result.assignments[neighbor]
                )

    def test_local_priority_uses_definition_order_not_degree(self):
        graph = {"a": {"b"}, "b": {"a", "c"}, "c": {"b"}}
        intervals = {
            "a": LiveInterval("a", 0, 2, [2]),
            "b": LiveInterval("b", 1, 3, [3]),
            "c": LiveInterval("c", 2, 4, [4]),
        }
        result = greedy_allocate(graph, 2, intervals)
        self.assertEqual([d.register for d in result.trace], ["a", "b", "c"])

    def test_evicted_register_can_be_reassigned(self):
        # Abstract graph fixture: a and x share R0; y takes R1. c evicts a,
        # which can then share R1 with y. Eviction is not an immediate spill.
        graph = {"a": {"c"}, "x": {"y"}, "y": {"x", "c"}, "c": {"a", "y"}}
        intervals = {
            "a": LiveInterval("a", 0, 3, [3]),
            "x": LiveInterval("x", 1, 4, [4]),
            "y": LiveInterval("y", 2, 4, [3, 4]),
            "c": LiveInterval("c", 3, 4, [4]),
        }
        result = greedy_allocate(graph, 2, intervals)
        self.assertEqual(result.spills, set())
        self.assertEqual(result.assignments["a"], "R1")
        self.assertEqual(result.metrics.evictions, 1)
        self.assertEqual(result.metrics.retries, 1)
        self.assertEqual(result.metrics.allocation_attempts, 5)
        self.assertIn(("a",), [d.evicted for d in result.trace])

    def test_all_conflicting_occupants_are_evicted(self):
        graph = {"a": {"c"}, "b": {"c"}, "c": {"a", "b"}}
        intervals = {
            "a": LiveInterval("a", 0, 4, [4]),
            "b": LiveInterval("b", 1, 4, [4]),
            "c": LiveInterval("c", 2, 3, [3]),
        }
        result = greedy_allocate(graph, 1, intervals)
        self.assertEqual(result.spills, {"a", "b"})
        self.assertEqual(result.metrics.evictions, 2)
        self.assertEqual(result.metrics.retries, 2)
        self.assertIn(("a", "b"), [d.evicted for d in result.trace])
        validate_allocation(graph, 1, result)

    def test_eviction_limit_and_spill_accounting(self):
        graph = {"a": {"b"}, "b": {"a"}}
        intervals = {
            "a": LiveInterval("a", 0, 5, [5]),
            "b": LiveInterval("b", 1, 2, [2, 2]),
        }
        result = greedy_allocate(graph, 1, intervals, max_evictions_per_register=0)
        self.assertEqual(result.spills, {"b"})
        self.assertEqual(result.metrics.evictions, 0)
        self.assertEqual(result.metrics.eviction_limit_blocks, 1)
        self.assertEqual(result.metrics.estimated_stores, 1)
        self.assertEqual(result.metrics.estimated_reloads, 1)
        self.assertEqual(result.metrics.weighted_spill_cost, 2.0)
        self.assertEqual(result.spill_weights["b"], 1.0)

    def test_eviction_compares_combined_victim_weight(self):
        graph = {"a": {"c"}, "b": {"c"}, "c": {"a", "b"}}
        intervals = {
            "a": LiveInterval("a", 0, 3, [3]),
            "b": LiveInterval("b", 1, 4, [4]),
            "c": LiveInterval("c", 2, 5, [4, 5]),
        }
        result = greedy_allocate(graph, 1, intervals)
        # c outweighs each occupant individually, but not their combined cost.
        self.assertEqual(result.spills, {"c"})
        self.assertEqual(result.metrics.evictions, 0)

    def test_equal_weight_does_not_evict(self):
        graph = {"a": {"b"}, "b": {"a"}}
        intervals = {
            "a": LiveInterval("a", 0, 1, [1]),
            "b": LiveInterval("b", 1, 2, [2]),
        }
        result = greedy_allocate(graph, 1, intervals)
        self.assertEqual(result.spills, {"b"})
        self.assertEqual(result.metrics.evictions, 0)

    def test_results_are_deterministic_and_inputs_unchanged(self):
        graph_before = {reg: neighbors.copy() for reg, neighbors in self.graph.items()}
        uses_before = {reg: i.uses.copy() for reg, i in self.intervals.items()}
        first = greedy_allocate(self.graph, 2, self.intervals)
        second = greedy_allocate(dict(reversed(list(self.graph.items()))), 2, self.intervals)
        self.assertEqual(first.assignments, second.assignments)
        self.assertEqual(first.trace, second.trace)
        self.assertEqual(self.graph, graph_before)
        self.assertEqual({reg: i.uses for reg, i in self.intervals.items()}, uses_before)

    def test_invalid_inputs_and_empty_program(self):
        self.assertEqual(greedy_allocate({}, 1, {}).assignments, {})
        with self.assertRaises(ValueError):
            greedy_allocate(self.graph, 0, self.intervals)
        with self.assertRaises(ValueError):
            greedy_allocate(self.graph, 2, {})
        with self.assertRaises(ValueError):
            greedy_allocate(self.graph, 2, self.intervals, max_evictions_per_register=-1)

    def test_validator_checks_legality_and_spill_consistency(self):
        graph = {"a": {"b"}, "b": {"a"}}
        with self.assertRaises(ValueError):
            validate_allocation(graph, 1, AllocationResult({"a": "R0", "b": "R0"}, set()))
        validate_allocation(graph, 1, AllocationResult({"a": None, "b": None}, {"a", "b"}))
        with self.assertRaises(ValueError):
            validate_allocation(graph, 1, AllocationResult({"a": None, "b": None}, set()))


if __name__ == "__main__":
    unittest.main()
