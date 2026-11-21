# Fidelity and LLVM compatibility

This document describes the historical `-chessra-enable` adapter and frozen
Python compatibility semantics. The new `-chessra-auto-enable` mode supports
per-value target register sets, aliases and multiple blocks without a common
pool or permanent scratch reservation. Its exact supported subset, spill
restrictions and measured coverage are documented in
[the target-aware report](experiments/llvm_auto_registers/REPORT.md).

Source: Python revision `516862d9f9610f2ea648452bdf049eb41c75ff68`.
See `results/environment.json` for exact source SHA-256s. CPython 3.14.4 is
the numerical reference. No epsilon comparison or tuning is introduced.

| Feature | Standalone native core | LLVM mapping / restriction |
|---|---|---|
| Four trigger/risk configurations | Transcribed | Same engine and explicit CLI parameters |
| Inclusive span, promotion at `span > 2*K` | Exact | Non-debug machine-instruction index; definition to last use |
| Definition order, lexical identifier ties | Exact | Stable `v<original MRI index>` strings; lexical, not numeric ties |
| Original-priority retry | Exact | Branch queue stores values ordered by original metadata |
| Free assignment, all eligible multi-victim evictions, voluntary spill | Exact | Search runs all actions privately; whole-range spills lower with an opt-in scratch pool; otherwise explicit LLVM fallback |
| Strict incoming density > sum of victim densities | Exact | Density = (1 + distinct use sites) / inclusive span; no LLVM normalized spill weights |
| Eviction cap and per-branch history | Exact | Default 2; independent state per branch |
| Complete transactions and root-only commit | Exact | Entire engine result validated before any `LiveRegMatrix::assign`; Greedy does not select supported-function decisions |
| Beam depth/width, serial ties, scheduled quiescence | Exact | Same core, defaults 2/3/2 |
| Recoverability and displacement | Exact | Interference supplied by target live intervals, common physical pool |
| Sum / max risk | Exact | Displacement always summed; max only on pending risks |
| Execution spill penalties, operand deduplication | Exact | One store per original virtual def, one reload per distinct virtual source per instruction; unit costs and uniform frequencies explicitly assumed |
| Static score / terminal cost | Exact sum of prepared per-value penalties | A modeled estimate, not native execution cost; floating-point aggregation may differ by rounding from instruction-major final execution scorer |
| Symmetry | Only globally empty abstract registers merge | Disabled: target equivalence has not been established |
| Logical AWU, charge order, threshold and resets | Exact for frozen input order | Same engine; mapping/preflight time is outside AWU and included in native instrumentation |
| Graph neighbor scan order | Explicitly frozen separately from lexical evaluator order | Stable MRI-index insertion order in adapter; Python hash-set layout is not inferred |
| Physical candidates / K | `R0` ... `R(K-1)` in numeric creation order | Ordered common legal pool from first value's target allocation order; every candidate must belong to every class and be legal for every original interval; optional prefix limit |
| Register classes | Abstract homogeneous model | Different classes allowed only through a common pool individually legal for all values; class-specific candidates outside intersection are excluded |
| Aliases / fixed registers / register masks | Absent | Pairwise candidate aliases rejected; candidates with fixed/register-mask interference with any interval excluded; final all-pairs alias check before commit |
| Calling constraints | Absent | Calls rejected; argument/return physical live ranges checked by LLVM matrix |
| Multiple blocks, PHIs, inline asm, bundles | Absent | Preflight LLVM fallback |
| Multiple definitions, tied or early-clobber operands, subregisters, internal reads, undef | Absent | Preflight LLVM fallback |
| Unspillable/empty intervals, lane subranges | Absent | Preflight LLVM fallback |
| Split products and machine spill insertion | Whole-range spills are final abstract locations | Opt-in fixed scratch pool outside K; one store per spilled def and one load per distinct spilled source per instruction; no split products or Greedy decisions |
| Frequency / nonuniform cost profile | Frozen explicit inputs supported | Adapter currently uses only unit frequencies/costs; MBFI probabilities are not substituted |
| Production Greedy disabled mode | Separate Python baseline untouched | One guarded early hook; production allocation implementation otherwise unchanged |

## Two distinct fallbacks

**Algorithmic budget fallback** is the Python `greedy_move` and transaction
inside the native engine. It retains committed attempt/eviction history and
all speculative accounting. It is not LLVM production Greedy.

**LLVM fallback** means the function is unsupported by the current lowering.
It is logged with `status=llvm_fallback` and a reason. No experimental mapping
has been committed. Production Greedy receives its original function state.
A speculative policy run that yields a spill without a sufficient/legal scratch pool can precede this fallback;
it is explicitly not counted as an experimental allocation success.
`-chessra-require` converts this fallback into a hard error for coverage tests.

## Numerical and representation limits

The engine uses binary64, CPython >=3.12 compensated `sum` for victim weights,
and an expansion-based `math.fsum` equivalent for risk aggregation. Fast-math
and contraction are disabled. Reproduction of pre-3.12 `sum` rounding is not
claimed. Work/budgets use unsigned 64-bit counts; priorities use signed native
instruction indices. Inputs exceeding those ranges are unsupported. The
runner freezes graph and value insertion order, source operand multiplicity,
physical order and stable names. UTF-8 lexical comparison follows Unicode
code-point order for valid UTF-8. The token protocol uses quoted names;
embedded control-character identifiers are outside the frozen runner subset.
The library itself stores identifiers as byte strings.

Queues are stored sorted rather than as Python heap arrays. Only top/pop,
original-priority push and sorted evaluation are observed by the policy;
heap charges depend on queue size and are reproduced independently of C++
container operation counts. Eight allocation-metric fields are included in
clone charges even though only three are decision-relevant native fields.

## Whole-range spill lowering

`-chessra-spill-scratch=N` reserves the last N common legal physical registers
before K is formed. Default 0 retains the spill-free subset and explicitly
falls back when search chooses a spill. A separate `-chessra-registers=K`
can limit the remaining original-value pool. Both constraints are explicit.
The engine's physical moves and decisions are unchanged for that input K.

For each original instruction, lowering assigns distinct reserved scratch
registers to its distinct spilled sources and its spilled destination. It
loads each source once, rewrites repeated operands to the same scratch, and
stores the destination once (including a dead definition). Scratch selection
is deterministic and rejects any overlap with original physical operands.
It is instruction-local target legalization, not a new search policy, new
virtual ranges, or an invocation of another allocator. LLVM provides spill
slots, target loads/stores, slot-index maintenance, conservative stack
liveness, ABI frame handling and the remaining virtual-register rewriting.

The complete lowering plan, alignment, fixed-operand legality and final
original-value assignments are checked before target mutation. Insufficient
scratch, spill alignment exceeding existing target stack alignment, a
terminator definition or unlowered debug spill cause preflight fallback.
Whole-block stack-slot lifetimes deliberately retain distinct spill slots;
slot reuse is outside the abstract policy. Inserted store/reload counters are
before later machine optimizations and ABI save/restore insertion.

## Outstanding semantic work

No general LLVM coverage is claimed. Split products, non-common candidate
sets, multi-block execution frequencies and more complex tied/subregister
constraints remain unsupported. Introducing search scheduling for newly
created split products would be a genuine policy extension and requires user
approval. The current lowering avoids that issue by using physical scratch
registers outside the original policy's K.
