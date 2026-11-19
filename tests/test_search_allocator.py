from contextlib import redirect_stdout
from copy import deepcopy
from dataclasses import replace
from io import StringIO
from pathlib import Path
import unittest

from allocator import greedy_allocate, validate_allocation
from cost_model import (AllocatorCostTable, ExecutionCostTable, ExecutionProfile,
                        WorkCounters, estimate_execution_cost, estimate_spill_penalties)
from instruction import Instruction
from interference import build_interference_graph
from liveness import LiveInterval, analyze_liveness
from main import main
from parser import parse_assembly
from search_allocator import (BudgetExhausted, Move, SearchConfig, SearchEnvironment,
                              SearchState, search_allocate)
from timing_model import compare_allocations, estimate_timing, load_timing_profiles, workload_fingerprint


ROOT = Path(__file__).resolve().parents[1]


def environment(graph, weights, penalties, k=1, config=None):
    intervals = {reg: LiveInterval(reg, i, i, []) for i, reg in enumerate(graph)}
    return SearchEnvironment(graph, intervals, tuple(f"R{i}" for i in range(k)),
                             weights, penalties, config or SearchConfig(), 2)


class TestSearchTransactions(unittest.TestCase):
    def multi_victim(self):
        graph = {"a": {"c"}, "b": {"c"}, "c": {"a", "b"}}
        env = environment(graph, {"a": .4, "b": .5, "c": 1}, {"a": 3, "b": 4, "c": 10})
        state = SearchState({"a": "R0", "b": "R0"}, [(1, 2, "c")],
                            dict.fromkeys(graph, 0), {"a", "b"})
        return env, state

    def test_multi_victim_transaction_and_branch_isolation(self):
        env, state = self.multi_victim()
        before = deepcopy(state)
        child = env.transaction(state, Move("R0", ("a", "b")), speculative=True)
        self.assertEqual(state, before)
        self.assertEqual(child.assignments, {"c": "R0"})
        self.assertEqual(child.unresolved, {"a", "b"})
        self.assertEqual({item[2] for item in child.queue}, {"a", "b"})
        self.assertEqual(child.metrics.evictions, 2)
        self.assertEqual(env.stats.speculative_evictions, 2)
        sibling = env.transaction(state, Move(None))
        self.assertEqual(sibling.assignments["c"], None)
        child.eviction_counts["a"] = 99
        child.attempted.clear()
        self.assertEqual(state.eviction_counts["a"], 0)
        self.assertEqual(sibling.eviction_counts["a"], 0)
        self.assertEqual(state.attempted, {"a", "b"})

    def test_illegal_move_rolls_back_all_state(self):
        env, state = self.multi_victim()
        before = deepcopy(state)
        for move in (Move("R0", ("a",)), Move("R9"), Move(None, ("a",))):
            with self.assertRaises(ValueError):
                env.transaction(state, move)
            self.assertEqual(state, before)

    def test_budget_abort_never_exposes_partial_transaction(self):
        for budget in (1, 10, 40, 70):
            env, state = self.multi_victim()
            before = deepcopy(state)
            env.work.begin(SearchConfig(global_work_budget=budget, decision_work_budget=budget))
            try:
                env.transaction(state, Move("R0", ("a", "b")), speculative=True)
            except BudgetExhausted:
                pass
            finally:
                env.work.active = False
            self.assertEqual(state, before)
            self.assertLessEqual(env.work.search_spent, budget)
            self.assertGreater(sum(env.work.counts.values()), 0)

    def test_eviction_density_and_cap_are_preserved(self):
        env, state = self.multi_victim()
        state.eviction_counts["a"] = 2
        self.assertEqual(env.actions(state, "c"), [Move(None)])
        state.eviction_counts["a"] = 0
        env.weights["c"] = .9  # equality rejects eviction
        self.assertEqual(env.actions(state, "c"), [Move(None)])


class TestStaticEvaluation(unittest.TestCase):
    def test_exact_sum_max_and_terminal_cost(self):
        graph = {"a": {"b", "c"}, "b": {"a"}, "c": {"a"}, "z": set()}
        env = environment(graph, {"a": 10, "b": 1, "c": 1, "z": 1},
                          {"a": 20, "b": 2, "c": 3, "z": 7})
        state = SearchState({"a": "R0", "z": None}, [(1, 1, "b"), (1, 2, "c")],
                            dict.fromkeys(graph, 0), unresolved={"b", "c"})
        self.assertEqual(env.evaluate(state), 7 + 2 + 3)
        env.config = replace(env.config, risk="max")
        self.assertEqual(env.evaluate(state), 7 + 3)
        state.queue.clear()
        state.assignments.update(b=None, c=None)
        for risk in ("sum", "max"):
            env.config = replace(env.config, risk=risk)
            self.assertEqual(env.evaluate(state), 12)

    def test_displacement_is_capped_and_not_added_twice(self):
        env, state = TestSearchTransactions().multi_victim()
        self.assertEqual(env.evaluate(state), 7)  # C(a)+C(b), no extra victim term
        env.penalties["c"] = 2
        self.assertEqual(env.evaluate(state), 2)
        child = env.transaction(state, Move("R0", ("a", "b")))
        self.assertEqual(env.evaluate(child), 7)  # one entry per pending victim
        env.config = replace(env.config, risk="max")
        self.assertEqual(env.evaluate(child), 4)

    def recovery(self, quiescence_depth=2):
        graph = {"a": {"c"}, "y": {"c"}, "c": {"a", "y"}}
        env = environment(graph, {"a": .5, "y": 2, "c": 1}, {"a": 3, "y": 8, "c": 5},
                          2, SearchConfig(depth=1, quiescence_depth=quiescence_depth))
        state = SearchState({"a": "R0", "y": "R1"}, [(1, 2, "c")], dict.fromkeys(graph, 0), {"a", "y"})
        return env, state

    def test_recoverable_eviction_has_zero_static_spill_risk(self):
        env, state = self.recovery()
        before = deepcopy(state)
        self.assertIsNone(env.free_register(state, "c"))
        self.assertEqual(env.displacement(state, "c", Move("R0", ("a",))), 0)
        self.assertEqual(env.evaluate(state), 0)
        self.assertEqual(state, before)
        child = env.transaction(state, Move("R0", ("a",)))
        self.assertEqual(env.evaluate(child), 0)
        repaired = env.transaction(child, Move("R1"))
        self.assertEqual(repaired.assignments["a"], "R1")
        self.assertEqual(repaired.unresolved, set())
        self.assertEqual(env.evaluate(repaired), 0)

    def test_quiescence_extends_chain_but_returns_root_transaction(self):
        env, state = self.recovery()
        child, move = env.select(state)
        self.assertEqual(move, Move("R0", ("a",)))
        self.assertEqual(child.unresolved, {"a"})
        self.assertEqual(child.queue[0][2], "a")
        self.assertGreater(env.stats.quiescence_expansions, 0)
        env, state = self.recovery(quiescence_depth=0)
        env.select(state)
        self.assertEqual(env.stats.quiescence_expansions, 0)

    def test_quiescence_does_not_skip_unrelated_scheduled_register(self):
        env, state = self.recovery()
        env.graph["p"] = set()
        env.neighbors["p"] = ()
        env.weights["p"], env.penalties["p"] = 1, 1
        env.intervals["p"] = LiveInterval("p", 5, 5, [])
        env.intervals["a"] = LiveInterval("a", 10, 10, [])
        state.eviction_counts["p"] = 0
        state.queue.append((1, 5, "p"))
        env.select(state)
        self.assertEqual(env.stats.quiescence_expansions, 0)

    def test_execution_penalties_match_shared_scorer_with_repeated_operands(self):
        program = [Instruction("INPUT", "a", ()), Instruction("ADD", "b", ("a", "a")),
                   Instruction("OUTPUT", None, ("b",))]
        frequencies = ExecutionProfile((2, 10, 1))
        costs = ExecutionCostTable(3, 5, 1)
        penalties = estimate_spill_penalties(program, frequencies, costs, WorkCounters())
        self.assertEqual(penalties, {"a": 56, "b": 35})


class TestSearchIntegration(unittest.TestCase):
    def setUp(self):
        self.program = parse_assembly(ROOT / "program.asm")
        self.live = analyze_liveness(self.program)
        self.graph = build_interference_graph(self.live)

    def allocate(self, config=None, k=2, **kwargs):
        return search_allocate(self.graph, k, self.live.intervals,
                               program=self.program, config=config, **kwargs)

    def test_all_four_variants_and_unchanged_baseline(self):
        before = deepcopy((self.graph, self.live))
        baseline = greedy_allocate(self.graph, 2, self.live.intervals)
        for trigger in ("all_decisions", "conflict_triggered"):
            for risk in ("sum", "max"):
                result = self.allocate(SearchConfig(trigger=trigger, risk=risk))
                validate_allocation(self.graph, 2, result)
                self.assertEqual(result.assignments.keys(), self.graph.keys())
                if trigger == "all_decisions":
                    self.assertEqual(result.search.search_invocations, result.metrics.allocation_attempts)
                self.assertGreater(result.search.speculative_nodes, 0)
                self.assertLessEqual(result.work.search_spent, 100_000)
        again = greedy_allocate(self.graph, 2, self.live.intervals)
        self.assertEqual(baseline, again)
        self.assertEqual(AllocatorCostTable().estimate(again.work), 160)
        self.assertEqual(estimate_execution_cost(self.program, again).allocation_overhead_ecu, 3)
        self.assertEqual((self.graph, self.live), before)

    def test_zero_budget_is_exact_greedy_fallback_including_retries(self):
        baseline = greedy_allocate(self.graph, 2, self.live.intervals)
        for trigger in ("all_decisions", "conflict_triggered"):
            result = self.allocate(SearchConfig(trigger=trigger, global_work_budget=0))
            self.assertEqual(result.assignments, baseline.assignments)
            self.assertEqual(result.trace, baseline.trace)
            self.assertEqual(result.metrics.evictions, baseline.metrics.evictions)
            self.assertEqual(result.metrics.retries, baseline.metrics.retries)
            self.assertEqual(result.search.speculative_nodes, 0)
            self.assertGreater(result.search.fallback_decisions, 0)
            self.assertEqual(result.work.search_spent, 0)
            if trigger == "all_decisions":
                self.assertEqual(result.search.search_invocations, 6)

    def test_small_budget_terminates_with_legal_deterministic_result(self):
        config = SearchConfig(trigger="all_decisions", global_work_budget=150, decision_work_budget=100)
        left, right = self.allocate(config), self.allocate(config)
        validate_allocation(self.graph, 2, left)
        self.assertEqual(left.assignments, right.assignments)
        self.assertEqual(left.trace, right.trace)
        self.assertEqual(left.work.counts, right.work.counts)
        self.assertLessEqual(left.work.search_spent, 150)
        self.assertGreater(left.search.budget_exhaustions, 0)

    def test_conflict_trigger_skips_search_with_enough_registers(self):
        result = self.allocate(k=3)
        baseline = greedy_allocate(self.graph, 3, self.live.intervals)
        self.assertEqual(result.trace, baseline.trace)
        self.assertEqual(result.search.search_invocations, 0)

    def test_discarded_branches_are_charged_and_trace_independent(self):
        config = SearchConfig(trigger="all_decisions", width=1)
        left = self.allocate(config)
        right = self.allocate(config, record_trace=False)
        self.assertEqual(left.work.counts, right.work.counts)
        self.assertEqual(left.assignments, right.assignments)
        self.assertEqual(right.trace, [])
        self.assertGreater(left.search.discarded_nodes, 0)
        self.assertGreater(left.search.speculative_nodes, left.metrics.allocation_attempts)
        self.assertGreater(left.work.counts["state_clone_entries"], 0)
        self.assertGreater(left.work.counts["pruning_tests"], 0)
        self.assertGreater(left.work.counts["evaluation_features"], 0)

    def test_equal_completed_allocations_have_equal_execution_cost(self):
        results = [self.allocate(SearchConfig(trigger="all_decisions", risk=risk)) for risk in ("sum", "max")]
        equivalent = replace(results[0], trace=[])
        self.assertEqual(estimate_execution_cost(self.program, results[0]),
                         estimate_execution_cost(self.program, equivalent))
        frequencies = ExecutionProfile.uniform(len(self.program))
        profile = load_timing_profiles(ROOT / "timing_profiles.json")["baseline"]
        penalties = estimate_spill_penalties(self.program, frequencies, profile.execution_costs, WorkCounters())
        for result in results:
            for risk in ("sum", "max"):
                env = SearchEnvironment(self.graph, self.live.intervals, ("R0", "R1"),
                      result.spill_weights, penalties, SearchConfig(risk=risk), 2)
                terminal = SearchState(result.assignments.copy(), [], dict.fromkeys(self.graph, 0))
                self.assertEqual(env.evaluate(terminal), estimate_execution_cost(self.program, result).allocation_overhead_ecu)
        timings = [estimate_timing(r.work, estimate_execution_cost(self.program, r), profile,
                   workload_id=workload_fingerprint(self.program), execution_profile=frequencies,
                   num_registers=2) for r in results]
        comparison = compare_allocations(*timings, runs=100)
        self.assertEqual(comparison.unit, "ATU")

    def test_cli_five_variant_comparison(self):
        output = StringIO()
        with redirect_stdout(output):
            main(["--allocator", "all", "--runs", "100", "--no-trace"])
        for trigger in ("all_decisions", "conflict_triggered"):
            for risk in ("sum", "max"):
                self.assertIn(f"{trigger}/{risk}", output.getvalue())
        self.assertIn("greedy | ['v1'] | 3 | 160 | 160", output.getvalue())
        self.assertIn("total ATU", output.getvalue())

    def test_configuration_validation(self):
        for options in ({"depth": 0}, {"width": 0}, {"quiescence_depth": -1},
                        {"global_work_budget": -1}, {"decision_work_budget": True},
                        {"trigger": "other"}, {"risk": "other"}):
            with self.assertRaises(ValueError):
                SearchConfig(**options)

    def test_other_workload_shapes_and_register_pressures(self):
        workloads = [
            [],
            [Instruction("INPUT", "a", ()), Instruction("OUTPUT", None, ("a",)),
             Instruction("INPUT", "b", ()), Instruction("OUTPUT", None, ("b",))],
            [Instruction("INPUT", "a", ()), Instruction("INPUT", "b", ()),
             Instruction("ADD", "c", ("a", "a")), Instruction("MUL", "d", ("c", "b")),
             Instruction("ADD", "e", ("a", "d")), Instruction("OUTPUT", None, ("e",))],
        ]
        for program in workloads:
            live = analyze_liveness(program)
            graph = build_interference_graph(live)
            for k in (1, 2, 3):
                for trigger in ("all_decisions", "conflict_triggered"):
                    for risk in ("sum", "max"):
                        with self.subTest(size=len(program), k=k, trigger=trigger, risk=risk):
                            config = SearchConfig(trigger=trigger, risk=risk,
                                      global_work_budget=5000, decision_work_budget=2000)
                            result = search_allocate(graph, k, live.intervals, program=program, config=config)
                            validate_allocation(graph, k, result)
                            self.assertLessEqual(result.metrics.allocation_attempts, len(graph) * 3)
                            self.assertLessEqual(result.work.search_spent, 5000)


class TestSymmetry(unittest.TestCase):
    def test_only_globally_empty_registers_are_merged(self):
        graph = {"a": set(), "b": set(), "c": set()}
        env = environment(graph, dict.fromkeys(graph, 1), dict.fromkeys(graph, 2), 3)
        empty = SearchState({}, [(1, 2, "c")], dict.fromkeys(graph, 0))
        self.assertEqual(env.actions(empty, "c"), [Move("R0"), Move(None)])
        occupied = SearchState({"a": "R0", "b": "R1"}, [(1, 2, "c")], dict.fromkeys(graph, 0))
        self.assertEqual(env.actions(occupied, "c"), [Move("R0"), Move("R1"), Move("R2"), Move(None)])
        env.config = replace(env.config, symmetry_reduction=False)
        self.assertEqual(len(env.actions(empty, "c")), 4)
