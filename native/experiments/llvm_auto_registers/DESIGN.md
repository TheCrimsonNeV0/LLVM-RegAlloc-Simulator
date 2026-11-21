# Target-aware experiment design

Historical policy/results are preserved in `history/native-before.tar.gz` and
are still exercised using `CHESSRA1` fixtures. Git started at
516862d9f9610f2ea648452bdf049eb41c75ff68 with the previous native implementation
untracked; `history/baseline.json` records every original native file hash.

The generalized mode is separate from the historical `-chessra-enable` mode.
It obtains an ordered candidate set for EACH virtual register from LLVM
RegisterClassInfo, filtering reserved registers, fixed live ranges, masks and
operand subregister requirements. Physical aliases conflict through register
units even when their dense policy color numbers differ. No common pool,
manufacturer count or manual K is used in the primary mode. A prefix limit
on each per-value legal order is offered only for internal sensitivity studies.

The long-span scheduling rule uses each value's target-derived independent
candidate capacity (deterministic greedy nonoverlapping candidates), with a
minimum threshold capacity of one when the entire range has no legal color.
Density and positional spill penalty use weighted machine definition/use
sites and block frequencies. Multiple definitions and block layouts replace
the straight-line single-definition simulator model. Bounded beam/root
transactions, strict density eviction, histories, quiescence, sum/max and
logical work budgets are retained. Actual search time is measured separately.

Normal spill lowering has no permanently reserved registers. It preflights
instruction-local temporary registers from the spilled value's actual class,
excluding fixed operands, live assigned values and overlapping temporary
register units. If the full plan is safe, target stack slots/loads/stores,
LiveStacks, SlotIndexes and VirtRegRewriter provide lowering. If no temporary
is free, or a selected spilled operand requires unsupported subregister
lowering, the whole function delegates before mutation. No unsupported split
products are allocated by an unreported secondary allocator. This is a safe
coverage limitation, not an equivalent implementation of Greedy splitting.

All unrestricted comparisons use the same target/CPU/O2 and inputs, and a
stock binary. K=2/4/8 uses no scratch reservation and is explicitly an INTERNAL
per-value candidate-prefix ablation: Greedy is not restricted equivalently.
Failed and delegated functions remain in coverage records and measurements.
Correctness is validated before collecting performance observations. Runtime
uses 12 measured samples, warmups, CPU affinity and randomized interleaving;
assembly/code equality gates interpretation of small timing differences.
