# Chess-Inspired Heuristic Search for Register Allocation

A high-level Python simulator for comparing modeled register-allocation
decisions. The current baseline is **LLVM-inspired Greedy**, not an
implementation equivalent to LLVM Greedy. No learning or neural networks are
used. A configurable chess-inspired bounded single-agent search allocator runs
alongside the unchanged LLVM-inspired Greedy baseline.

## Run

Python 3.10 or newer; no third-party dependencies.

```text
python main.py
python -m unittest discover -s tests -v
```

`main.py` parses `program.asm`, computes liveness and interference, then allocates
with the selected profile's physical-register count (two by default). It prints
assignments, separate ECU/AWU breakdowns, illustrative timing estimates,
effort, and a decision trace. Select register count in the external JSON profile;
each CLI run allocates again using that count.

```text
python main.py --profile baseline --runs 100
python main.py --profile low_memory_cost --runs 100 --no-trace
python main.py --profile high_memory_cost --runs 100 --frequency 10
python main.py --config my_profiles.json --profile my_profile --runs 100
```

## Simulation model

- One straight-line basic block; each virtual register is defined once before
  use. Supported operations: INPUT, MOV, ADD, SUB, MUL, OUTPUT.
- Operands are read before destinations are written. A dying source and its
  destination may share a register. Dead destinations still conflict with
  other values live after their instruction.
- Physical registers R0 through R(K-1) are interchangeable. Graph edges are
  the legality constraints; there are no aliases, register classes, fixed
  operands, early clobbers, calls, or control-flow frequencies.
- A spill marks an entire virtual register as memory-resident in an abstract
  model. No assembly is rewritten and reload temporaries are not allocated.
  Graph legality is checked, but executable machine-code feasibility is not.

## LLVM-inspired Greedy policy

`greedy_allocate(graph, num_registers, intervals, *, max_evictions_per_register=2,
record_trace=True, measure_runtime=False)`
requires live intervals in addition to the interference graph. This replaces
the previous graph-only degree-order allocator API.

1. Queue ordinary local ranges by increasing definition position. Promote
   ranges whose inclusive instruction span exceeds `2*K`, ordering these by
   decreasing span before ordinary ranges. Register names break ties.
2. Choose the first legal physical register in R0, R1, ... order.
3. If none is free, collect **all** interfering occupants of each physical
   register. Noninterfering occupants stay allocated.
4. A candidate is profitable only if the incoming spill weight strictly exceeds
   the **sum** of its conflicting occupants' weights. Choose the candidate with
   the lowest summed weight, breaking ties by physical-register order.
5. Evict those occupants, assign the incoming range, and requeue every victim
   at its original priority. Eviction is not itself a spill.
6. If there is no eligible candidate, mark the incoming range spilled.
   Final spills are not reconsidered in this unsplit policy.

Each virtual register can be evicted at most `max_evictions_per_register` times.
Zero disables eviction. With N virtual registers and cap E, there are at most
`N*(E+1)` queue attempts. The cap is a simulator termination/budget rule, not
LLVM's cascade mechanism.

### Weights and cost accounting

Let `U(v)` be the number of distinct instructions using v and
`L(v) = end - start + 1`:

- Heuristic spill weight: `(1 + U(v)) / L(v)`.
- Estimated stores: one per finally spilled virtual register.
- Estimated reloads: `U(v)` per finally spilled virtual register.
- Weighted spill cost: total stores plus total reloads, with unit operation
  costs and unit execution frequencies.

Repeated operands in one instruction count as one modeled reload. Even a dead
spilled definition is charged one store under this deliberately simple model;
dead-code elimination, reload reuse across instructions, memory folding,
rematerialization, and target-specific latencies are not modeled. Evictions
and retries have no spill cost unless the value ultimately spills. Density
weights guide decisions; their sum is **not** the reported total spill cost.

`AllocationState` centralizes placement and conflict checks for reuse by a
search policy. `validate_allocation` checks complete coverage, physical
register legality, interference, and agreement between spills and assignments.
The allocator does not mutate its graph or interval inputs.

Metrics retain queue attempts, evicted virtual registers, retries, profitable
candidate registers blocked by the eviction cap, and the legacy static unit-cost
spill estimate. `AllocationResult.work` adds analytical work accounting.
Decisions and modeled quantities are deterministic. Trace collection can be
disabled without changing them. Host timing is disabled by default
(`allocation_seconds=None`). Setting `measure_runtime=True` measures queue
processing, including instrumentation and trace overhead, as an optional host
diagnostic only; it is not the primary algorithmic performance metric.

## Analytical performance evaluation (default-v1 model)

The research evaluates whether modeled execution benefits justify allocation
effort. Greedy correctness means following its documented heuristic; it need
not minimize spill count or cost. The policy above is unchanged by accounting.
An optimality oracle is not required. Bounded search is implemented; splitting
is not supported.
The separate timing layer below adds hypothetical operation timings and
amortization; it does not turn ECU/AWU into measured CPU/compilation time.

### Execution cost units (ECU)

`cost_model.py` provides a scorer independent of allocation policy:

```python
from cost_model import (
    AllocatorCostTable, ExecutionCostTable, ExecutionProfile,
    estimate_execution_cost,
)

# program, liveness, graph, and allocation are the pipeline's existing values.
profile = ExecutionProfile.uniform(len(program))
costs = ExecutionCostTable(spill_store=1, spill_reload=1, register_move=1)
execution = estimate_execution_cost(program, allocation, profile, costs)
allocator_awu = AllocatorCostTable().estimate(allocation.work)
```

`ExecutionProfile.frequencies` contains expected executions of each instruction
per program invocation, indexed by its existing zero-based position. Omitting
the profile defaults every instruction to 1. Frequencies must be finite and
nonnegative; fractional expectations and zero are allowed. The scorer validates
profile length. Instruction objects and assembly syntax remain unchanged.

Frequencies are synthetic workload annotations, not a control-flow/loop
simulation. Use a uniform multiplier for repeated whole-block execution, or
document why a nonuniform hotness scenario is meaningful. Evaluation frequencies
do not change the existing unweighted Greedy spill-weight formula or decisions.

For each operation kind, static count is the number of modeled sites, expected
dynamic count is the sum of site frequencies, and ECU is dynamic count times
the configured operation cost. A store inherits its definition's frequency;
a reload inherits its consuming instruction's frequency. Static sites remain
counted even when their frequency is zero. Repeated sources are deduplicated
per virtual register and instruction; different spilled sources each reload.
The scorer derives these sites from the program and final spill set, not from
allocation trace events.

`ExecutionCostTable` defaults:

| Key | Default ECU per expected operation | Scope |
| --- | ---: | --- |
| `spill_store` | 1 | Inserted spill stores, including dead definitions |
| `spill_reload` | 1 | Inserted reloads |
| `register_move` | 1 | Reserved for inserted moves; count is zero in the current unsplit model |
| `opcode_costs` | Unspecified (`None`) | Optional separate original-program instruction costs |

All costs must be nonnegative and finite. If `opcode_costs` is supplied, it must
cover every encountered opcode (case-sensitive names as stored in instructions),
including MOV. Missing entries raise an error instead of silently costing zero.
Original MOVs are counted once in the original opcode report, never again as
allocation-induced moves. There is no assumed move elimination or coalescing.
`register_move` does not override original MOV cost.

The execution report separates:

- `allocation_static_counts` and `allocation_dynamic_counts` by operation.
- `overhead_ecu_by_operation` and `allocation_overhead_ecu`.
- `original_static_counts` and `original_dynamic_counts` by opcode.
- `original_ecu_by_opcode` and `original_program_ecu` (both unspecified without
  an opcode table; unspecified is distinct from zero).

The scorer expects the pipeline's validated, single-definition program and final
allocation result. No generated assembly, scratch registers, memory folding,
cache behavior, instruction overlap, reload reuse, or actual CPU latency is
simulated. Legacy `metrics.weighted_spill_cost` stays the original static
unit-frequency/unit-cost estimate; configurable/profiled ECU comes exclusively
from the shared scorer. It must not be added to that estimate again.

### Allocator work units (AWU)

`WorkCounters.counts` records executed operations and size-dependent quantities.
`AllocatorCostTable.breakdown(work)` multiplies each quantity by its coefficient;
`estimate(work)` sums the resulting AWU. Tables can rescore the same counts
without rerunning allocation. Supplied coefficients override the defaults.
New observed operation names require an explicit coefficient, so future search
work cannot silently become free.

The default table assigns **1 AWU per quantity** in every charged row below.
These primitives are analytical abstractions, not Python bytecodes or measured
machine instructions. Hash lookups, scalar arithmetic, and key comparisons use
constant-cost assumptions; key length and hash collisions are not modeled.

| Charged keys | Quantity and charging boundary |
| --- | --- |
| `interval_spans` | One interval-length calculation per virtual register |
| `use_entries` | Raw use entries processed for distinct-use sets; duplicates still take work |
| `spill_weight_calculations` | One normalized density calculation per virtual register, excluding use traversal |
| `priority_calculations` | One fixed priority-key calculation, initially and on each requeue |
| `physical_register_creations` | Physical register entries constructed |
| `bookkeeping_initializations` | Entries initialized in the eviction-count map |
| `heap_build_items` | N items in the single linear heap construction, not N pushes |
| `heap_push_units`, `heap_pop_units` | Per operation: `1 + ceil(log2(q))`; q is size after push or before pop |
| `retry_checks`, `attempt_marks` | Attempt-set membership tests and set insertions, including repeated attempts |
| `conflict_queries` | Fixed query/result initialization overhead, excluding traversal and sorting |
| `neighbor_inspections` | Neighbor assignment lookups in every conflict query |
| `conflicts_collected` | Matching neighbors appended to a conflict collection |
| `conflict_sort_units` | Per collection of m conflicts: `m * ceil(log2(m))`, zero for m <= 1 |
| `candidate_evaluations` | Fixed candidate visit/profitability comparison, including failed candidates; excludes component queries and sums |
| `victim_weight_reads` | Victim weight reads/accumulations actually performed |
| `eviction_limit_checks` | Per-victim cap tests actually reached; respect short circuiting |
| `candidate_records` | Eligible candidate records appended |
| `candidate_selection_comparisons` | `eligible_candidates - 1` comparisons for minimum selection |
| `eviction_status_checks`, `assignment_deletions` | Eviction precondition lookup and placement removal |
| `eviction_count_updates` | Victim eviction-count increments |
| `assignment_status_checks` | Pending-status checks on assign/spill |
| `physical_register_comparisons` | Entries visited in assignment's physical-register legality scan |
| `assignment_writes` | Committed placement writes, including final spill markers |

The following counters have coefficient **0** and cannot be given a nonzero
coefficient: `heap_build_calls`, `heap_pushes`, `heap_pops`, `retries`,
`free_register_probes`, and `eviction_decisions`. They describe events whose
component work is already charged. An eviction has no additional inclusive
penalty beyond its checks, deletion, bookkeeping, requeue, and subsequent work.
A retry pays for its actual executed operations without a second retry penalty.

Heap and sort quantities are deterministic complexity proxies, not counts of
internal CPython comparisons. Early exits limit which operations are recorded.
Repeated work remains charged: for example, the free-register scan, eviction
candidate scan, and assignment revalidation may inspect the same neighbors.

AWU covers weight/priority preparation, queue initialization, and allocation
processing. It excludes parsing/liveness/graph construction, preflight input
validation, final correctness validation, final reporting/cost aggregation,
generic unlisted Python control-flow overhead, trace collection/formatting,
counter bookkeeping, and cost-table evaluation. The scope is an explicit
algorithmic work model, not exhaustive host execution accounting. Both
policies use these same boundaries. Count hypothetical-state work,
discarded branches, cache checks, and fallback work with explicit coefficients;
score generated-program ECU only from final committed decisions.

AWU and ECU remain separate dimensions and must not be added. All coefficients
are assumptions, not empirical hardware measurements. Compare sensitivity
across execution-operation ratios and allocator primitive coefficients, recording
the chosen tables and profiles with each experiment. The timing layer uses its
own explicit coefficients and clocks; there is no implicit AWU-to-cycle or
ECU-to-cycle conversion.

### Sample result and validation

For `program.asm` with K=2, default frequencies and tables:

- Final spill: v1; one eviction; one retry; six allocation attempts.
- Static/expected dynamic spill stores: 1 / 1; reloads: 2 / 2; inserted moves: 0 / 0.
- Allocation-induced overhead: **3 ECU** (1 store + 2 reloads).
- Original-program ECU: unspecified by default.
- Allocator work: **160 AWU**, broken down below.

| Work group | AWU |
| --- | ---: |
| Span/use/weight/priority preparation, register creation, bookkeeping initialization | 30 |
| Heap build/push/pop quantities | 24 |
| Conflict queries, neighbor inspections, collection and ordering | 60 |
| Candidate visits, weight reads, cap checks, records and selection | 13 |
| Placement checks, physical legality, writes, eviction removal and count updates | 21 |
| Attempt membership checks and marks | 12 |

Golden integration tests preserve the original assignments, spill weights, and
full decision trace. Hand-counted tests verify queue initialization, failed
candidates, short-circuited cap checks, repeated operands, optional opcode costs,
frequency scaling, and independence from trace/timer settings. Correctness
validation checks heuristic conformance and legal assignments, not optimality.

## Configurable analytical timing

`timing_profiles.json` contains named profiles in a version-1 JSON document:
`{"version": 1, "profiles": {"profile_name": { ... }}}`. Every supplied parameter
is an **illustrative assumption**, not an empirical measurement or a calibrated
prediction for a particular processor. Effective operation costs absorb
unmodeled effects; no pipeline overlap, cache hierarchy, memory contention,
out-of-order execution, or instruction scheduling is simulated.

Each profile specifies:

- `description`: the assumptions/provenance of the scenario.
- `num_registers`: positive integer register budget.
- `unit`: `analytical_time` for a common hypothetical analytical time unit
  (ATU), or `cycles` for separately modeled allocator and target cycles.
- `execution_costs`: explicit `spill_store`, `spill_reload`, and `register_move`
  effective timing costs; optional `opcode_costs` for original instructions.
- `allocator_costs`: explicit coefficients for **all existing work counters**.
  The parser does not silently inherit abstract AWU coefficients as timing
  prices. Additional future operation names can have explicit coefficients.
- `allocator_clock_ghz` and `target_clock_ghz`: independent optional clocks for
  cycle profiles. Clocks must be positive and finite; they are prohibited for
  ATU profiles, where no physical-time conversion is defined.

Coefficients and frequencies must be nonnegative and finite. Zero-cost charged
primitives mean the scenario intentionally neglects that cost; they are not
claims that physical hardware performs the work for free. The informational
counter prices (`heap_build_calls`, `heap_pushes`, `heap_pops`, `retries`,
`free_register_probes`, `eviction_decisions`) must always be zero because their
component primitives already carry charges. Duplicate JSON keys, unknown
structural fields, missing coefficients, invalid register counts, non-finite
numbers, and negative/zero clocks are rejected. Finite inputs whose timing
products/totals overflow, or positive time conversions that underflow to zero,
raise explicit errors rather than silently producing misleading estimates.

### Supplied illustrative profiles

All three profiles have K=2 and no original-opcode timing table by default.

| Profile | Timing unit | Store | Reload | Inserted move | Allocator clock | Target clock |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `baseline` | ATU | 1 | 1 | 1 | Unspecified | Unspecified |
| `low_memory_cost` | cycles | 4 | 4 | 1 | 3 GHz | 2 GHz |
| `high_memory_cost` | cycles | 40 | 80 | 1 | 3 GHz | 2 GHz |

Baseline explicitly assigns one ATU per existing charged work quantity and zero
to informational events. This is a validation scenario with an explicitly
assumed common ATU for compilation and execution, not a physical clock model.

The two cycle profiles use identical allocator prices. Relative to the unit
table, their explicit prices are: `interval_spans=2`, `use_entries=2`,
`spill_weight_calculations=4`, `priority_calculations=3`, `heap_build_items=2`,
`heap_push_units=3`, `heap_pop_units=3`, `conflict_queries=2`,
`neighbor_inspections=2`, `conflict_sort_units=3`, `candidate_evaluations=3`,
and `candidate_selection_comparisons=2` cycles per quantity. All other existing
charged primitives are 1, and informational events are 0. These prices are
hypothetical modeling coefficients, not measured instruction latencies.

All profiles additionally specify search coefficients: `state_clone_entries=2`,
`search_expansions=1`, `evaluation_features=1`, and `pruning_tests=1`. They cost
nothing unless work is recorded. The expansion counter represents
fixed expansion overhead only, excluding separately charged feature evaluation,
copying, and successor operations. Additional search primitives are documented below.

### Timing aggregation and units

`estimate_timing(work, execution, profile, *, workload_id, execution_profile,
num_registers)` reuses recorded `WorkCounters` and the shared execution report's
**dynamic counts**. It never multiplies the scalar AWU or ECU total by an assumed
conversion factor. It returns per-operation allocation and execution-overhead
contributions, optional separate original-opcode contributions, and totals:

```text
allocation_cost = sum(work_quantity[op] * allocator_timing_coefficient[op])
execution_overhead = sum(dynamic_count[op] * execution_timing_coefficient[op])
microseconds = cycles / clock_GHz / 1000
```

Allocation uses the allocator clock; execution uses the target clock. Without
both clocks, cycle-domain contributions can still be reported separately but
cannot be added into an end-to-end total. Original-program timing is optional
and separate. Existing MOVs remain original instructions, not extra inserted
moves. Shared preprocessing, validation, and reporting remain excluded under
the previously documented AWU scope. Host Python timing does not enter any of
these formulas.

The execution report now carries its frequency tuple. Timing rejects a supplied
frequency context that differs from the report. Use `workload_fingerprint(program)`
for a deterministic identifier of the original instruction stream. The caller
must supply the actual allocation register count and its matching execution
report. Changing coefficients can rescore the same result without allocation;
changing register count requires rerunning allocation. The CLI does rerun with
the selected count, and timing rejects a mismatching count argument.

### Generic amortized comparison

`compare_allocations(baseline_timing, alternative_timing, runs)` accepts timing
reports from any allocation policies; it does not require a second allocator
implementation. Comparisons require equal timing profiles, workload identifiers,
frequency tuples, and original-program cost reports. This conservative check
prevents comparing different workloads or target assumptions as policy benefits.

For each policy it computes one allocation plus R invocations' overhead:

```text
T(R) = allocation_time + R * execution_overhead_per_invocation
```

The result is ATU for common-ATU profiles, or microseconds after separate clock
conversions. R is a nonnegative integer, including zero. Identical preprocessing
and original-program execution costs are excluded from both sides. Thus these
totals compare allocation-dependent costs, not complete application runtime.
They assume one allocation reused for all R invocations, without recompilation.

Reported differences are **alternative minus baseline**. `status` distinguishes
`tradeoff`, `equal_for_all_runs`, `equal_allocation_cost`, `baseline_dominates`,
and `alternative_dominates`. When an algorithm costs more to allocate but saves
per invocation, `investment_algorithm` identifies it, `break_even_runs` is the
first integer R at which it is no worse, and `strictly_better_from` is the first
integer R at which it is cheaper. At an integer crossing these differ by one.
Dominance has no break-even (`None`); equal costs at all R are explicitly labeled.
Equal allocation costs tie at R=0; a per-invocation advantage wins from R=1.
Thresholds use the exact ratio of represented floating-point differences;
they are still estimates conditional on the timing assumptions.

Example: baseline allocation=10 ATU and overhead=5 ATU, alternative allocation=20
ATU and overhead=3 ATU. The alternative ties at R=5, wins from R=6, and at R=10
costs 50 ATU versus 60 ATU. This is an arithmetic test scenario, not a search
allocator result or empirical speedup.

### Sample timing output (R=100, frequencies=1)

| Profile | Allocation | Overhead per invocation | Allocation + R overhead |
| --- | --- | --- | --- |
| `baseline` | 160 ATU | 3 ATU | 460 ATU |
| `low_memory_cost` | 302 allocator cycles = 0.100666667 us | 12 target cycles = 0.006 us | 0.700666667 us |
| `high_memory_cost` | 302 allocator cycles = 0.100666667 us | 200 target cycles = 0.1 us | 10.100666667 us |

All retain the same allocation decisions, 160 AWU, and 3 ECU. Different-profile
rows are sensitivity scenarios, not directly interchangeable inputs to the
policy-comparison function. The nanosecond-scale numbers result solely from
illustrative coefficients and clocks; they do not predict a compiler or CPU.

`--frequency` sets the uniform per-instruction expectation per invocation;
`--runs` sets how often the already-compiled program is invoked. A factor of
10 in both intentionally means 100 times the original dynamic execution work,
not two interchangeable ways of annotating the same repetitions.

### Relationship to LLVM

LLVM's `DefaultPriorityAdvisor::getPriority` distinguishes local ranges from
global/split ranges, with instruction-order scheduling for eligible original
local ranges and size priority for other ranges. It also has a long-range
fallback. This simulator borrows that structure using instruction spans rather
than LLVM slot indices; it omits stages, hints, and target-dependent priority.

LLVM Greedy also performs eviction, splitting, and recoloring. This simulator
models whole-range eviction and requeuing, using its own conservative summed
density rule. It does not reproduce LLVM's eviction profitability tests,
cascades, spill-weight formula, splitting, recoloring, or spiller.

Reference source consulted on 2026-11-17:

- [RegAllocGreedy.cpp](https://github.com/llvm/llvm-project/blob/main/llvm/lib/CodeGen/RegAllocGreedy.cpp)
- [CalcSpillWeights.cpp](https://github.com/llvm/llvm-project/blob/main/llvm/lib/CodeGen/CalcSpillWeights.cpp)

These links track a changing branch. Pin a reference revision before reporting
research results.

## Chess-inspired bounded lookahead

`search_allocator.py` implements deterministic beam lookahead over the existing
unsplit allocation model. It introduces no opponent or minimax objective. The
baseline `greedy_allocate()` implementation is unchanged. Search uses the same
definition-order/long-range scheduling, normalized density weights, strict summed
victim-density eligibility, and per-value eviction cap (default 2).

Run one variant or all five policies on identical inputs:

```text
python main.py --allocator search --trigger all_decisions --risk sum --runs 100
python main.py --allocator search --trigger conflict_triggered --risk max --no-trace
python main.py --allocator all --profile baseline --runs 100 --no-trace
python main.py --allocator all --profile high_memory_cost --runs 100 --no-trace
```

`--allocator greedy` remains the default. `--allocator all` evaluates Greedy and
all four trigger/risk combinations. It reports final assignments, spills, unit
ECU, AWU, profile-specific allocation time, speculative nodes, quiescence
expansions, and allocation-plus-execution cost for `--runs`. Existing workload,
frequency, timing-profile, and comparison interfaces are reused. Search
configuration is separate from the hardware timing profile, so comparing the
four policies does not require changing timing coefficients or physical inputs.

### Configuration and deterministic control

`SearchConfig` exposes independent `trigger` and `risk` dimensions:

- `all_decisions`: invoke search for every allocation attempt, including retries.
- `conflict_triggered`: use the exact first-free Greedy choice when available;
  search only when no conflict-free register exists.
- `sum`: sum future unresolved risks.
- `max`: use the highest individual future unresolved risk.

CLI bounds are `--depth 2`, `--width 3`, `--quiescence-depth 2`,
`--search-work-budget 100000`, and `--decision-work-budget 10000` by default.
Depth and retained width must be positive integers; quiescence depth and budgets
must be nonnegative integers. `symmetry_reduction` is configurable through the
Python `SearchConfig` interface. No wall-clock search cutoff is used.

One ply applies one complete assignment, spill, or eviction-and-assignment.
For a pending register, search can choose any conflict-free register, any
eligible eviction target, or a final whole-range spill. Voluntary spill and
alternative assignment choices are search decisions, while Greedy keeps its
existing first-free/eviction/final-spill control flow. A branch cannot reopen a
final spill. Queue priorities and eviction eligibility are never relaxed.

Move ordering favors protecting the current value's execution-side spill cost
against the estimated displacement cost below. Spill is ordered by its immediate
penalty. Ordering ties use physical-register order, with spill after assignment
candidates. Beam ties use deterministic generation order. Every generated child
is evaluated before beam retention; width bounds retained positions, not the
number of legal actions generated. No heuristic score is used as a supposedly
admissible pruning bound.

Only globally empty interchangeable physical registers are symmetry-reduced,
using the lowest register index as representative. Occupied registers are never
merged just because they currently have identical conflicts. The reduction is
safe for this model's register-interchangeable execution constraints; actual
register-index-dependent lookup work is still charged. There is no state cache
or general graph-isomorphism canonicalization in this milestone.

### Transactions and quiescence

Each branch independently copies assignments, pending heap, attempted-register
history, eviction counts, outstanding victims, and committed-event metrics.
Graph data, intervals, execution penalties, and one monotonic work ledger are
shared. A transaction validates its full victim set, creates a private child,
dequeues the current register, updates all placements and histories, and
requeues every victim before returning. It never modifies its parent. A failed
or budget-interrupted private child is discarded without evaluation or commit;
its already performed work is not erased.

Search returns only its selected **first transaction**, not a deeper speculative
allocation. The next real decision searches again. Committing a selected child
does not replay and charge its transaction a second time. Committed traces and
`AllocationMetrics` describe only selected first moves; `SearchMetrics` separately
records speculative evictions/retries, nodes, discarded beam positions, search
invocations, quiescence expansions, and budget fallbacks. Speculative node counts
include completed child transactions even if later evaluation is interrupted;
aborted partial transactions are not nodes, but their work remains charged.

At the depth horizon, quiescence extends only if the next priority-queue item is
an outstanding evicted value. It resolves chains for at most the configured
additional plies, respecting the same width and work limits. If an unrelated
register is next, the extension stops rather than changing scheduling. A quiet
position may therefore still have ordinary pending registers or deferred victim
obligations. Their risk is evaluated statically. The eviction cap and final-spill
semantics continue to bound committed attempts by `N*(cap+1)`.

### Static execution-cost evaluation

`estimate_spill_penalties()` in the shared cost module prepares one whole-range
penalty per virtual register from the selected profile's execution-operation
prices and the same per-instruction frequency profile used for final scoring:

```text
C(v) = frequency(def(v))*store_cost
       + sum(frequency(i)*reload_cost for distinct consuming instructions i)
```

Repeated source operands within an instruction are deduplicated; dead definitions
retain the existing one-store convention. This cost is not normalized Greedy
density and is not an allocator-work estimate. A single preprocessing pass is
charged to search. The evaluator never recursively allocates or completes a
program, and does not call the full final scorer for each position.

For each distinct pending register v, its risk is zero when a directly legal
conflict-free assignment exists. Otherwise the evaluator inspects eligible
eviction actions. For each, a read-only overlay removes every victim and assigns
v to the target. Its displacement estimate is the sum of C(u) for displaced
victims u with no immediately conflict-free alternative under that overlay.
Risk(v) is the least eligible displacement estimate, capped by C(v); without
an eligible eviction, it is C(v).

The overlay is static feature inspection, not a partially applied allocation
position: it is never committed or passed to the position evaluator. Alternative
victim placements are tested independently; they are not an uncharged recursive
repair algorithm. Multiple victims may compete for the same alternative, and
later chains may recover a victim whose immediate alternatives are blocked.
Consequently these values are heuristics, not probabilities, admissible bounds,
or guarantees of future spills.

Let S be the additive cost of final committed spills and U the distinct pending
registers (including any outstanding victims):

```text
E_sum = S + sum(risk(v) for v in U)
E_max = S + max(risk(v) for v in U, default=0)
```

Committed spills never enter U. Each pending victim contributes once; no separate
eviction surcharge or second displacement term is added to the score. The
displacement estimate is used to estimate an unresolved decision's risk, not to
mark assigned victims permanently spilled. Different unresolved decisions can
have correlated risks, so sum/max are alternative approximations, not calibrated
expectations. At a completed allocation U is empty and both scores equal the
same additive modeled spill cost (subject to ordinary floating-point rounding).
Original instructions are common costs; only final committed spills determine
reported execution ECU and dynamic overhead. Search exploration incurs no
generated-program execution cost.

### Search-work accounting and limits

All branches share a monotonic `SearchWork` ledger. Primitive placement, neighbor,
heap, eligibility, and assignment operations reuse existing counters. Search
also charges the following explicit quantities:

| Counter | Default AWU / timing coefficient | Quantity |
| --- | ---: | --- |
| `spill_penalty_features` | 1 | Instruction/source entries processed during penalty preparation |
| `trigger_checks`, `budget_checks` | 1 | Trigger and algorithmic budget polls |
| `state_clone_calls` | 1 | Fixed clone overhead |
| `state_clone_entries` | 2 | Entries copied across maps, heap, sets, and metric fields |
| `search_expansions` | 1 | Fixed expansion overhead, excluding component work |
| `evaluation_features` | 1 | Position/value and displacement features inspected |
| `action_candidates`, `move_order_features` | 1 | Action candidates and move-order feature records visited |
| `move_order_units`, `beam_sort_units`, `evaluation_order_units`, `neighbor_order_units` | 1 | Each sort: `n*ceil(log2(n))`, zero for n<=1 |
| `pruning_tests` | 1 | Candidate entries considered for beam retention |
| `symmetry_entries`, `symmetry_checks` | 1 | Occupancy entries and equivalence tests |
| `obligation_updates` | 1 | Outstanding-victim set updates |
| `quiescence_checks` | 1 | Chain-extension eligibility checks |
| `quiescence_expansions` | 0 | Informational event; generic expansion and component work already charged |
| `commit_operations` | 1 | Adoption of a selected completed root state |

These keys are added to every supplied external timing profile explicitly.
Existing coefficients are preserved; Greedy emits none of the new search
operations, so its 160-AWU/3-ECU regression remains unchanged. New coefficients
are illustrative defaults, not calibrated hardware measurements. Sorting and
container costs remain abstract complexity quantities, not Python bytecodes.
Trace creation and ledger bookkeeping are excluded.

Budgets constrain admitted **speculative AWU under the default abstract work
table**, independently of hardware timing coefficients. Global and per-decision
limits are both enforced before a charged speculative primitive executes.
Mandatory setup, trigger/budget-entry polling, legal fallback transactions, and
commits remain counted but are outside the abortable speculative budget. Thus
total allocator AWU can exceed the search budget. `work.search_spent` reports
the bounded admitted speculative quantity. Exhaustion discards that decision's
search and chooses a deterministic legal Greedy move with the current history
and caps; it does not restart Greedy on a residual graph. All previously executed
speculative work remains in the reported AWU/ATU.

### Default sample comparison

For `program.asm`, K=2, frequency=1, baseline hypothetical ATU profile, default
search bounds, and R=100:

| Policy | Spills | ECU | AWU / allocation ATU | Speculative nodes | Quiescence expansions | Total ATU |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Greedy | v1 | 3 | 160 | 0 | 0 | 460 |
| all_decisions / sum | v3 | 2 | 3393 | 37 | 2 | 3593 |
| all_decisions / max | v3 | 2 | 3393 | 37 | 2 | 3593 |
| conflict_triggered / sum | v3 | 2 | 1091 | 8 | 0 | 1291 |
| conflict_triggered / max | v3 | 2 | 1091 | 8 | 0 | 1291 |

Greedy maps `(v1,v2,v3,v4,v5)` to `(SPILL,R1,R0,R0,R0)`. These search runs map
them to `(R0,R1,SPILL,R0,R0)`. Sum and max need not differ on a particular
workload; unit tests exercise positions where their scores differ. Search
reduces modeled execution overhead here, but neither trigger pays back within
100 invocations under the unit ATU assumptions. This fixture is not evidence of
general improvement; no heuristic parameters are tuned to it.

Regression tests cover baseline trace preservation, all four configurations,
empty/disconnected/dense workloads at several register budgets, legal actions,
rollback/isolation, multi-victim eviction, reassignment, bounded quiescence,
sum/max terminal scoring, budget fallback, safe empty-register symmetry,
discarded-work accounting, and five-policy reporting. Future controlled
experiments should vary workload size/shape, pressure, frequency, operation
prices, and search budgets. Simulated improvements remain modeled behavior,
not demonstrated application speedups.

## Reproducible benchmark and controlled ablations

`benchmark.py` and `benchmark_workloads.py` call the existing allocators and
scorers without changing policies or scoring. No dependencies are added.

```text
python -B benchmark.py --output benchmark_results/default
python -B benchmark.py --replay benchmark_results/default/experiment.json --output benchmark_results/replay
python -B benchmark.py --suite large --output benchmark_results/large
python -B benchmark.py --search-work-budget 50000 --decision-work-budget 5000 --output benchmark_results/budget50000
```

The default has 13 saved workload/frequency definitions, 37 workload/frequency/K
cases, and 925 allocation runs. The optional large suite has 109 definitions,
325 cases, and 8,125 runs. These are fixed coverage designs, not adaptive searches
for favorable results. Seeds derive from 7331 plus density/size/distribution
offsets in the generator. Local `random.Random` instances do not affect global
RNG state.

### Workloads and reproduction

Synthetic programs contain INPUT definitions and shuffled OUTPUT uses within
independent live-value groups. Destinations are defined once before use. Small
groups generate low density, half-program groups medium density, and a single
whole-program group high density. Graphs come from the actual parser, liveness,
and interference builder. Actual graph density, peak liveness, interval spans,
instruction count, and virtual-register count are recorded.

The default covers 6 and 12 virtual registers. Uniform use counts, moderately
varied counts (1–3), and one hot value (12 uses versus 1) produce different
spill-penalty distributions. Low-density cases use K={2,4}, medium K={2,3,4},
and high K={2,3,4,8}; K above live pressure is an intentional no-spill control.
The large suite crosses all density/distribution settings with sizes {6,12,24}
and two seeds. The existing `program.asm` is saved separately as a regression,
not used to tune the suite or policies.

Each synthetic program has uniform frequency 1 and a nonuniform scenario with
definition frequency 1 and consuming frequency 10. These are synthetic hot-use
annotations, not actual loop execution. Generation labels describe use-count
patterns; actual frequency-weighted penalty range and coefficient of variation
are exported. These simple INPUT/OUTPUT clique groups do not represent real
compiler arithmetic, control flow, or workload distributions.

`experiment.json` freezes complete assembly, instruction frequencies, register
budgets, seeds, timing tables, search settings, cap, and execution counts. Python
version and source SHA-256 hashes are recorded. Replay uses these saved inputs,
not the current generator or `program.asm`; experiment overrides are rejected.
Changed source or Python versions produce explicit warnings. Tests verify
byte-identical CSV replay under identical code/environment.

### Controlled design and measurement

Each case runs Greedy once and each of four search variants under six settings:

- Anchor: depth 2, width 3, quiescence depth 2.
- Depth 1 or 3, with all other settings unchanged.
- Width 1 or 2, with all other settings unchanged.
- Quiescence depth 0, with search depth and width unchanged.

This is one-factor-at-a-time measurement, not a Cartesian sweep or automatic
optimization. Matched runs retain identical budgets (default 100,000 global /
10,000 per decision), symmetry setting, eviction cap 2, profile, frequencies,
and K. Budget truncation may mask the intended depth/width effect, so exhaustion
and fallback events are reported. Committed traces are saved; trace bookkeeping
is outside AWU. Python wall-clock time is not collected.

The default profile is hypothetical `baseline` ATU. `--config` and `--profile`
select external tables. Each workload's explicit K overrides the profile's K
for all policies in that matched case, and allocation is rerun. Cycle profiles
are **unsupported for these ATU exports**: every planned row is preserved with
an explanation instead of relabeling cycles or microseconds as ATU.

Each successful run records validated assignments, spill identities/count, ECU,
AWU, allocation ATU, per-invocation overhead ATU, search statistics, primitive
work breakdowns, and totals for R={1,100,1000,10000}. Totals use the existing
model: allocation once plus R times final execution overhead. Identical common
compilation preprocessing and original-instruction costs are excluded.

Break-even uses `compare_allocations()` and actual modeled costs. The
`search_payback_status` field distinguishes equal costs, no execution advantage,
dominance without a positive threshold, and a positive threshold.
`execution_cost_advantage` independently reports whether overhead improves:
equal execution cost with cheaper allocation can still dominate. Search payback
is blank when absent, zero for immediate dominance, or the positive integer
threshold. Generic break-even fields preserve reverse tradeoffs where Greedy
becomes the better investment. At an integer tie, strict improvement starts
one invocation later. No optimization oracle is involved.

### Artifacts and failure handling

- `results.csv`: every planned run, settings, metadata, status/error, allocations,
  traces, totals, thresholds, and JSON-encoded raw/weighted work dictionaries.
- `work_counters.csv`: long-form per-operation quantities, AWU, and ATU,
  including informational zero-priced events for successful runs.
- `sum_max.csv`: pairs at fixed workload/K/trigger/bounds; separate flags for
  different decisions, assignments, spills, execution cost, and identical
  assignments with different work.
- `ablations.csv`: matched candidate-minus-anchor deltas; tests ensure only
  one factor differs in each pair.
- `summary.md`: metadata, primary per-policy and category aggregates, sum/max
  cases, ablations, dominant work contributors, regression, and limitations.
- `experiment.json`, `timing_profiles.json`, and `workloads/*.asm`: exact input
  and configuration snapshots.

Program-analysis, allocator, validation, and scoring failures remain explicit
rows with error text, not zero-cost successes. Missing Greedy comparisons are
labeled. The runner completes exports and exits nonzero for failures or
unsupported cases. Legal budget-limited outcomes remain successful.
Primary synthetic aggregates exclude regression/ablations and disclose case
counts; full observations remain in CSVs. Category means are descriptive and
equally weighted per case, not population estimates or causal results from the
small nonfactorial default design.

A unit-test-only fixture compares future risks (3,3) and (0,5): sum scores are
6 and 5; max scores are 3 and 5. It demonstrates evaluator differences without
requiring different final allocations and is not inserted into the benchmark
to manufacture a winner. The suite reports observed differences or their
absence without adapting workloads or heuristics based on results.

## Diagnostic evaluation and independent optimality certificates

This stage adds metadata, workload families, and diagnostic solvers only.
`allocator.py`, `search_allocator.py`, execution/scoring formulas, and timing
coefficients are unchanged. The prior `default`/`large` suite definitions and
`benchmark_results/default` outputs remain control artifacts.

```text
python -B diagnostic_benchmark.py --output benchmark_results/diagnostic
python -B diagnostic_benchmark.py --replay benchmark_results/diagnostic/experiment.json --output benchmark_results/diagnostic_replay
python -B diagnostic_benchmark.py --runs 1 100 1000 10000 --oracle-work 1000000 --reference-work 50000
```

The default freezes 43 program/frequency definitions, 87 workload/K cases, and
435 runs of the five existing policies. Families are independent cliques,
staggered ranges, nesting, shared pressure peaks, short expensive versus long
inexpensive values, eviction/reassignment-chain opportunities, and connected
mixed structures. Sizes are 6, 12, and 32 values, with mixed cases up to 64;
K is 2/3, 2/4, or 4/8 by size. The original program is also evaluated at K=1,2,3.
Uniform, moderately varied, and skewed extra-use patterns are fixed before
allocation. Uniform/nonuniform frequencies are explicit workload annotations.
No workload is selected according to a policy's outcome.

`diagnostic_workloads.py` uses only the existing opcodes. Arithmetic/MOV chains
exercise the already supported USE/DEF patterns. Fixed seeds permute names and
extra-use locations; profiles, assembly, frequencies, budgets, and seeds are
saved in `experiment.json`. Structural contracts check actual graph properties:
cluster graphs for controls, partial overlap, nesting, shared maximal cliques,
and connected mixed structures. Eviction families describe opportunities, not
guaranteed actual eviction events or favorable results. Original-program costs
and common preprocessing remain excluded from policy comparison totals.

### Correct read/write boundaries and pressure

`interval_model.py` derives half-open event intervals from existing liveness:
start=`2*definition+1`, end=`2*last_use+1`. Sources read at `2*i`, before the
destination write at `2*i+1`. An unused definition occupies `[write,write+1)`.
This distinguishes a dying source from its destination even when their raw
instruction-index ranges touch. It changes no allocator scheduling intervals.

`validate_representation()` checks graph/interval vertex equality, symmetry,
missing overlaps, and extra edges. `peak_register_pressure()` takes the maximum
of read live-ins and write sets `LIVE_OUT union DEF`. Benchmark `peak_live`
metadata now uses this quantity, including dead destinations that were absent
from boundary-only live sets. Current old-suite programs have no such dead
definitions, so their pressure values do not change.

### Oracle objective, algorithm, and proof scope

`optimality_oracle.py` minimizes the additive execution-side cost of whole
spilled values, under graph legality and K interchangeable registers. It ignores
heuristic density, scheduling, and eviction caps: those restrict policies, not
the legality of final solutions. It implements two independent diagnostic methods:

1. **Interval flow:** validate the supplied geometry against the actual graph;
   create a compressed timeline, capacity-K forward edges, and capacity-one
   interval shortcuts priced at minus the retained value's spill penalty.
   Integral min-cost flow maximizes retained penalty. Bellman-Ford shortest
   augmenting paths handle negative prices and residual reverse edges. Selected
   intervals are independently colored in start order to produce a witness.
2. **Exhaustive reference:** search color/spill choices on the graph only, without
   interval data or flow. Only exact accumulated nonnegative spill cost prunes
   branches. Unused-color permutations are reduced. It uses an explicit stack
   rather than relying on Python recursion depth.

Both use `Fraction` to optimize supplied numeric penalties exactly, including
the exact binary-float values supplied by the cost model. This does not claim
that hypothetical cost coefficients are empirically accurate. CSV includes the
rational optimum as well as its floating display. Gap display clamps only tiny
roundoff discrepancies (relative tolerance 1e-12); proof status is not inferred
from a near-zero heuristic gap.

The interval solver does not infer interval geometry for arbitrary external
graphs. A mismatching supplied representation returns `unsupported`; the
generic reference can still solve a valid noninterval graph within its limits.
Every returned incumbent is a complete feasible allocation; interrupted private
flow or witness construction never becomes a certificate. `optimal` means full
completion with proof, `incomplete` means a limit was reached, and `unsupported`
means the required structure was not validated. An incomplete result has a legal
incumbent and trivial nonnegative lower bound, but no reported optimum.

Default limits are 1,000,000 diagnostic work operations, 20,000 network nodes,
100,000 residual edges, and 20,000 reference frontier states. The reference has
a separate default work limit of 50,000. These are configurable resource bounds,
not an arbitrary N cutoff. Work includes validation, network processing,
augmentations, and witness/reference operations. Preprocessing the program and
constructing the original graph are outside solver limits. Counters are not
calibrated runtime costs and do not model rational-number bit complexity.

An oracle is computed once per workload/K/objective, outside all five policy
work ledgers. Unit ECU is solved independently of the selected profile's
execution-ATU objective when their spill prices differ. Exhaustive/flow results
are compared whenever both complete; disagreement is a visible correctness
failure, not a discarded workload. All available witnesses pass the existing
allocation validator.

### Results and calibration

Exports under `benchmark_results/diagnostic` include:

- `results.csv`: final allocations and model costs, proof status/method, exact
  optimal ECU when certified, absolute/relative gaps, profile-specific optimum,
  search events, and totals for configurable R values.
- `oracles.csv`: each method's status, reason, witness, incumbent, optimum,
  diagnostic work breakdown, and network size. Incomplete costs are never used
  as exact optima. A zero optimum with positive gap has undefined relative gap,
  recorded explicitly rather than infinity or zero.
- `oracle_calibration.csv`: separate structural-solver experiments at N=32,128,512
  and K=2,8 on staggered and nested families, under the same explicit limits.
- `sum_max.csv`, `work_counters.csv`, `summary.md`, and frozen source/configuration
  metadata and assembly definitions. Metadata also records source hashes and
  Python version; replay rejects overrides and warns about source/version drift.

The default measured run certified all 87 cases with interval flow, independently
cross-checked 73 with exhaustive search, and reported the other 14 references as
incomplete. The interval solver used at most 18,408 diagnostic operations on
these policy cases. All 12 separate calibration cases completed: at N=512/K=8,
staggered ranges used 118,665 operations and nested ranges 615,823. Both had
1,024 timeline nodes and 3,070 residual edges. This demonstrates structure-dependent
cost, not a universal guarantee for all 512-value programs or larger cases.

Under the default unit ATU profile, Greedy attains the exact optimum in 58/87
cases; all-decisions/sum in 76, all-decisions/max in 73, and both conflict-triggered
variants in 70. The sum variant with all-decision triggering improves execution
cost versus Greedy in 19 cases, ties in 66, and worsens in 2. Budget limits affect
102 policy runs, with 2,593 fallbacks. These results include regression controls;
family/size/K/distribution breakdowns and every observation are exported. They
demonstrate both benefits and limitations of the unchanged search, not general
speedups or a reason to tune the heuristic to this suite.
