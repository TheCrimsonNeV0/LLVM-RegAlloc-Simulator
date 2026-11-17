# Chess-Inspired Heuristic Search for Register Allocation

A high-level Python simulator for comparing modeled register-allocation
decisions. The current baseline is **LLVM-inspired Greedy**, not an
implementation equivalent to LLVM Greedy. No learning or neural networks are
used. The proposed bounded search allocator is a subsequent milestone.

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
future search policy. `validate_allocation` checks complete coverage, physical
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
An optimality oracle is not required. No search or splitting is implemented.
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
algorithmic work model, not exhaustive host execution accounting. Both future
policies must use these same boundaries. Count future hypothetical-state work,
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

All profiles additionally specify future placeholders: `state_clone_entries=2`,
`search_expansions=1`, `evaluation_features=1`, and `pruning_tests=1`. They cost
nothing until work is recorded. A future expansion counter would represent
fixed expansion overhead only, excluding separately charged feature evaluation,
copying, and successor operations. These placeholders implement no search.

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

## Next comparison milestone

Implement bounded single-agent search over the same graph, register set,
placement operations, and spill-cost model. Measure search effort explicitly
and include a deterministic Greedy fallback. Splitting can be introduced later
as a shared capability. Simulated spill-cost improvements describe modeled
algorithm behavior, not demonstrated application speedups.
