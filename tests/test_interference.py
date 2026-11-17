import unittest

from instruction import Instruction
from interference import build_interference_graph
from liveness import analyze_liveness


class TestInterference(unittest.TestCase):
    def test_dead_destination_cannot_clobber_live_value(self):
        program = [
            Instruction("INPUT", "a", ()),
            Instruction("INPUT", "dead", ()),
            Instruction("OUTPUT", None, ("a",)),
        ]
        self.assertEqual(
            build_interference_graph(analyze_liveness(program)),
            {"a": {"dead"}, "dead": {"a"}},
        )

    def test_destination_can_reuse_dying_source(self):
        program = [
            Instruction("INPUT", "a", ()),
            Instruction("MOV", "b", ("a",)),
            Instruction("OUTPUT", None, ("b",)),
        ]
        self.assertEqual(
            build_interference_graph(analyze_liveness(program)),
            {"a": set(), "b": set()},
        )
