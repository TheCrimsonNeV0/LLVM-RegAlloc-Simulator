# LLVM hybrid chess policy

This experiment is separate from `llvm_auto_registers`. Its source overlay lives
in `native/hybrid`; the original core, adapter, experiment directory, fixtures
and historical Python data are unchanged. The builder overlays the pinned LLVM
21.1.0 archive and reuses its existing assertion-enabled Release build with two
compile jobs. Stock tools remain separate and hash-verified. The former compiler
and nine generated integration files were also copied into `build/exp1-bin` and
`build/exp1-llvm-source` before modifying the external build tree.

## Ownership and lifecycle

`RAGreedy::selectOrSplit` dispatches to `chessSelect` when
`-chess-hybrid-enable` is set. The normal RegAllocBase driver, allocation queue,
priority advisor, spill-weight/hint analysis, matrix, split editor, inline
spiller and virtual rewriting remain in use. The old whole-function adapters
are bypassed in hybrid mode. Ordinary `selectOrSplitImpl`, `tryAssign`,
`tryEvict`, last-chance recoloring and post-allocation hint recoloring do not
supply hybrid decisions. Failed legality/progress is an explicit compilation
failure, not an unreported ordinary-Greedy rescue.

Chess selects a physical register (possibly evicting every eligible interfering
value), a native split attempt, or native inline spilling. LLVM executes the
mutation. Exact split boundaries, regions, subclass selection and copy placement
remain LLVM-driven through `trySplit`/SplitAnalysis/SplitEditor; chess decides
whether to pursue splitting versus the available physical/spill alternatives.
A failed split advances the interval to RS_Spill and requeues it for another
chess decision, without silently replacing the selected action with spilling.
Native successful split stages and progress rules are retained. New intervals
and evictees return through NewVRegs to RegAllocBase, which refreshes matrix
queries and enqueues them using LLVM's current spill weights/hints and priority.
Every new call reconstructs its snapshot, so products do not retain stale
whole-range candidates or interference. No physical registers are withheld.

The previous span > 2K ordering heuristic is replaced by LLVM's priority advisor
and native stage ordering. This is necessary for split products, register-class
priorities and allocation progress. It is not the historical Python scheduler.

## Snapshot and legal actions

A snapshot contains the root, all remaining real queue entries and all assigned
live intervals. AllocationOrder supplies individual candidates and hint order;
fixed regunit/regmask interference and reserved registers are excluded.
LiveInterval overlaps and actual physical aliases provide a coarse graph. Where
lane subranges exist, an exact per-unit/subrange overlap test matching LLVM's
matrix convention refines the graph. Tied operands and ABI constraints remain
represented by the real machine intervals/classes and target allocation order.

Search owns locations, pending priorities, cascades, eviction counts and retry
obligations. It does not clone or edit LLVM IR. Each branch privately evicts and
requeues victims and explores reassignment. Only the selected root action is
committed, with a final LiveRegMatrix legality check. Verifier-mode tests compare
MRI/VRM/virtual-live-range-size/instruction-count fingerprints before/after
search and run LLVM verification after each committed action. Cache population
and SplitAnalysis analysis are permitted; speculative allocation mutations are
not. Fingerprints supplement the read-only API structure, rather than proving
all LLVM internals immutable.

Eviction requires incoming normalized LLVM spill weight > sum of victims'
normalized weights, except urgent/unspillable roots. Victims must precede the
incoming cascade, must not be RS_Done spill products, and must remain below a
two-eviction cap per interval (in both branch and committed histories). New
split products have their own histories. These safeguards are distinct from
search-work limits. They are intentionally more restrictive than all production
Greedy emergency recoloring/urgent-eviction options.

Conflict mode assigns a legal free register without search, splitting, spilling
or eviction. It prefers legal LLVM hints, then the modeled target/CSR/copy cost,
then stable AllocationOrder order. All mode searches every decision, retaining
all legal physical actions plus available split and spill alternatives even
when free registers exist. There is no physical-candidate prefix cap.

## Search and costs

Both modes share depth 2, beam width 3, quiescence depth 2, move ordering,
evaluation and serial tie-breaking. All legal actions at expanded nodes are
scored before beam pruning. Quiescence expands when the next queued value is an
eviction obligation. Search ends after the configured finite tree, not after
allocating every future interval or globally optimizing the function.

Costs are estimates in normalized block-frequency units, not elapsed time:

* Spill cost counts weighted distinct read/definition instruction sites, with
  LLVM's rematerializability predicate applying a 0.5 discount.
* Split cost uses LLVM `calcSpillCost` after SplitAnalysis: cost of isolating use
  blocks, normalized by entry frequency. This is not the exact eventual region
  split or spill cost. The native splitter may reject the attempt.
* Assignment cost includes target register cost, first-use CSR cost and weighted
  copy-site cost when a known hint is broken. Costs/hints are held fixed during
  one speculative tree. Speculative first-use CSR reuse is therefore approximate.
* Position score is accumulated action cost plus Sum or Max of pending minimum
  estimated assignment/displacement/split/spill risks. Displacement includes a
  victim's estimated stack cost only if immediate reassignment is unavailable.

A hypothetical split/spill removes that range and charges its estimate; it does
not predict the exact new intervals/instructions. Real products enter search
only after commitment. This is a major modeling limitation. The actual outcome
is measured through native split attempts/successes/products, product decisions,
spill actions, final stack operations, LLVM statistics and final machine code.

Budgeted mode retains global 100,000 / per-decision 10,000 logical limits. Work
is charged for candidate/conflict/neighbor probes, state copying (4N+Q+1), score
terms and sort/pruning work. The representation has changed, so these units
are an adaptation, not numerically identical to Experiment 1's AWU ledger.
Budget exhaustion discards speculation and uses a deterministic density-aware
fallback: preferred free assignment, otherwise the minimum summed victim-weight
physical action or estimated split/spill cost. This inherited normalized-density
versus stack-cost ranking is an additional heuristic calibration limitation.
It never calls ordinary Greedy selection.

Forced mode explicitly disables both logical comparisons while still counting
work. It never calls budget fallback because of computation cost. Finite depth,
beam pruning, quiescence and allocation progress safeguards remain unchanged.
An external process-group wall limit is 180 seconds per command. Limit hits are
recorded as incomplete, not treated as completed or as zero-cost observations.

## Telemetry and reproduction

`CHESS_HYBRID` JSON includes completed/exhausted searches, nodes, pruning,
quiescence, assignment/eviction/split/spill actions, product reallocation,
free-position voluntary actions, stage failures, phase timers and final native
stack/copy counts. `-chess-hybrid-trace` adds per-decision actions, legal names,
victims, stages, estimates and product counts. Detailed trace/dumps are collected
outside the measured compiles; compact summaries and LLVM tracing/statistics
remain enabled during measurements. InlineSpiller rematerializations, folded
operations, spills and reloads are also available in LLVM's statistics JSON.

The parent simulator repository hash is automatically embedded by LLVM CMake in
Clang's `.comment` producer string, even though the LLVM source is an archive.
Stock and current binaries consequently have different producer strings. The
original byte-identity test failure is preserved. A separate identity check
removes only `.comment` and compares all remaining object bytes; the historical
gate is additionally run with `-fno-ident` on both compilers. No verifier or
executable correctness check is disabled. Actual upstream source revision,
patch, tested binary hashes and implementation revision are recorded separately.
