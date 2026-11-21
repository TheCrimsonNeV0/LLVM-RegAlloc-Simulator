# LLVM integration contract

The exact upstream source is LLVM 21.1.0, commit
`3623fe661ae35c6c80ac221f14d85be76aa870f1`. The patch changes two upstream
files and adds four files under `llvm/lib/CodeGen`. No eviction adviser,
priority adviser, Greedy heuristic, target implementation or Python source
is modified.

## Policy boundary and inspected APIs

| Upstream component | Actual interface used / reason |
|---|---|
| `RegAllocGreedy.cpp`, `RAGreedy::run` | An early guarded hook after `RegAllocBase::init` and the virtual-register check; before Greedy priority, adviser, splitting and spilling setup |
| `RegAllocRegistry.h` / `RegisterRegAlloc` | Existing production `greedy` registration is retained; `-chessra-enable` selects the complete alternative policy at that boundary |
| `RegAllocBase` | Initialization supplies target information, reserved-register state and register class allocation orders. `allocatePhysRegs`, enqueue/dequeue and `selectOrSplit` are bypassed on successful experimental allocation |
| `RegAllocEvictionAdvisor` | A conflict-only adviser cannot schedule definition-order work, voluntarily spill at free placements, retain beam branches, or commit complete root transactions; therefore it is not the integration interface |
| `LiveIntervals` / `LiveInterval` | Actual target overlap edges and original virtual interval flags; slot-index maintenance and interval removal after physical spill lowering |
| `RegisterClassInfo::getOrder` / `TargetRegisterInfo` | Common target-legal candidate pool, aliases, class membership, spill sizes and alignment |
| `LiveRegMatrix::checkInterference` | Fixed/register-mask constraints before search and final assignments before mutation |
| `LiveRegMatrix::assign` / `VirtRegMap` | Commit final original-value physical locations; whole-range spill stack slots via `assignVirt2StackSlot` |
| `TargetInstrInfo` | `loadRegFromStackSlot` / `storeRegToStackSlot` implement physical scratch lowering. The inline spiller is not used because it would introduce virtual split/reload products requiring another policy |
| `LiveStacks` / `SlotIndexes` | Conservative distinct whole-block spill-slot lifetimes and correct indices for inserted instructions |
| `VirtRegRewriter` | Existing LLVM pass rewrites remaining assigned virtual operands and emits mapped debug values; ABI frame lowering handles stack frames and callee-saved registers |

The same pinned upstream sources were inspected locally and built. The
production binaries are copied before the patch is applied. Disabled-mode
assembly and C/C++ object identity are checked against those stock binaries.

## Supported input mapping

Virtual names are `v<original MRI index>` and retain lexical tie-breaking.
Problem storage preserves MRI insertion order. Instruction positions count
non-debug original machine instructions. Source operands are recorded with
multiplicity; spill reloads and density use distinct instruction sites.
Definitions must precede uses and be unique. The graph comes from target
live-interval overlap, rather than approximate span overlap. The exact
original graph-neighbor scan order and a separate lexical evaluator order
are preserved by the core.

Every candidate must belong to every participating register class and be
legal for every original interval. Distinct pool entries must not alias.
This is deliberately conservative: per-value legal candidates outside the
intersection are excluded. K is the resulting original-value pool size,
optionally prefix-limited by `-chessra-registers`. Target symmetry is not
assumed. Costs/frequencies are explicitly unit values; LLVM normalized
spill weights are not policy inputs.

With `-chessra-spill-scratch=N`, the final N common candidates are reserved
before K is formed. Original values cannot use them. The complete engine
run makes the same choices as Python on this explicit abstract input,
including voluntary spills, evictions, retry histories and budget fallback.
A separate mechanical plan maps distinct spilled sources and a spilled
destination to instruction-local physical scratch locations. All operand,
alignment and capacity checks occur before any allocation or stack mutation.
There is no subsequent allocator making decisions about original values or
reload temporaries. The scratch pool is an explicit implementation resource
constraint, not an invisible extra set of allocatable policy colors.

After preflight, physical assignments and stack slots are committed. Each
spilled definition is stored once; each distinct spilled source is loaded
once before each original instruction. Repeated operands share that reload.
No new virtual registers or split products are introduced. Stack-slot
lifetimes conservatively span the block, so their reuse cannot invalidate
whole-range memory locations. Reported insertions precede later machine
optimizations and ABI frame/save/restore insertion.

## Explicit unsupported cases

Multiple blocks, calls, inline assembly, PHIs, bundles, non-debug meta
instructions, tied/early-clobber/undef/internal-read/subregister operands,
multiple definitions, empty/lane-subrange/unspillable intervals, filtered
allocation, empty common pools and aliasing candidate pools are rejected.
Spill alignment requiring a frame extension, terminator spill definitions,
unlowered debug spills or insufficient scratch also cause preflight fallback.
Without a scratch reservation, a selected spill causes fallback.

A fallback leaves target allocation state unchanged and proceeds through
production Greedy. `-chessra-report` logs coverage and reasons;
`-chessra-require` turns any unsupported function into an error. Functions
requiring no virtual allocation are handled by LLVM's existing early return
and are not counted as experimental successes.

The engine's budget fallback is different: it executes Python's own greedy
transaction with the current attempt/eviction history. It remains an
experimental-policy run and is reported separately from LLVM delegation.
Budgets reset per function/allocation, with per-decision reset boundaries
matching Python. Setup and legal commits remain counted but non-abortable.

## Verification and measurements

Actual LLVM-derived problem dumps are compared with Python, including
intermediate events and complete ledgers, and frozen under `tests/llvm-fixtures`.
The native runner can replay those records without invoking Python. Native
C/C++ programs exercise the policy with and without whole-range spills.
MIR, machine verification, determinism, zero budgets, disabled identity,
planned fallback identity and a named upstream regression subset are tested.
See `results/llvm-validation.json` and `results/expanded-validation.json`.

RA time is the legacy `RunPass` event named `Greedy Register Allocator` in
LLVM time traces, covering whichever policy the guarded boundary selects.
This includes pass overhead and experimental mapping/preflight. The adapter
also reports its own elapsed scope. Compiler wall time includes instrumentation
and startup; linking is separate. Logical AWU is never used as native time.
