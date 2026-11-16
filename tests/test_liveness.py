
import unittest

from instruction import Instruction
from liveness import analyze_liveness


class TestLiveness(unittest.TestCase):

    def test_simple_program(self):
        program = [
            Instruction("INPUT", "v1", ()),
            Instruction("INPUT", "v2", ()),
            Instruction("ADD", "v3", ("v1", "v2")),
            Instruction("OUTPUT", None, ("v3",)),
        ]

        intervals = analyze_liveness(program)

        self.assertEqual(
            (intervals["v1"].start, intervals["v1"].end),
            (1, 5)
        )

        self.assertEqual(
            (intervals["v2"].start, intervals["v2"].end),
            (3, 5)
        )

        self.assertEqual(
            (intervals["v3"].start, intervals["v3"].end),
            (5, 7)
        )

        self.assertTrue(
            intervals["v1"].overlaps(intervals["v2"])
        )

        self.assertFalse(
            intervals["v1"].overlaps(intervals["v3"])
        )

    def test_undefined_register(self):
        program = [
            Instruction("OUTPUT", None, ("v1",))
        ]

        with self.assertRaises(ValueError):
            analyze_liveness(program)

    def test_duplicate_definition(self):
        program = [
            Instruction("INPUT", "v1", ()),
            Instruction("INPUT", "v1", ()),
        ]

        with self.assertRaises(ValueError):
            analyze_liveness(program)


if __name__ == "__main__":
    unittest.main()