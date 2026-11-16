import unittest

from allocator import greedy_allocate


class TestGreedyAllocator(unittest.TestCase):

    def setUp(self):
        self.graph = {
            "v1": {"v2", "v3"},
            "v2": {"v1", "v3", "v4"},
            "v3": {"v1", "v2"},
            "v4": {"v2"},
            "v5": set(),
        }

    def test_three_registers_no_spills(self):
        result = greedy_allocate(self.graph, 3)
        self.assertEqual(result.spills, set())

    def test_two_registers_requires_spill(self):
        result = greedy_allocate(self.graph, 2)
        self.assertEqual(result.spills, {"v3"})

    def test_interfering_registers_differ(self):
        result = greedy_allocate(self.graph, 3)

        for reg, neighbors in self.graph.items():
            for neighbor in neighbors:
                self.assertNotEqual(
                    result.assignments[reg],
                    result.assignments[neighbor]
                )


if __name__ == "__main__":
    unittest.main()