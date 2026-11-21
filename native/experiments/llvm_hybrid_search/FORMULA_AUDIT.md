# Formula and control-flow audit

This documentation audits **Experiment 2 at `c55ae94`** on
`codex/chess-llvm-hybrid-search`. The C++ source is authoritative. No allocator,
heuristic, test, benchmark, report, or existing result is changed by this task.
`METHODOLOGY.tex` is an inclusion unit; `METHODOLOGY_PREVIEW.tex` supplies a
minimal standalone preamble. The methodology deliberately contains no measured
performance results.

## Source identities and notation

Repository-relative aliases used below:

- **H**: `native/hybrid/ChessHybrid.inc` (194 lines).
- **S**: `native/hybrid/search.cpp` (146 lines).
- **D**: `native/hybrid/search.h` (53 lines).
- **C**: `native/hybrid/ChessHybrid.h` (26 lines).
- **T**: `native/hybrid/tests.cpp` (37 lines).
- **L/**: `build/llvm-download/llvm-project-llvmorg-21.1.0/llvm/`.
- **G**: `L/lib/CodeGen/RegAllocGreedy.cpp`, the generated hybrid integration.
- **GH**: `L/lib/CodeGen/RegAllocGreedy.h`.
- **B**: `L/lib/CodeGen/RegAllocBase.cpp`.
- **M**: `L/lib/CodeGen/LiveRegMatrix.cpp`.
- **F**: `L/include/llvm/CodeGen/MachineBlockFrequencyInfo.h`.
- **BF**: `L/include/llvm/Support/BlockFrequency.h` and
  `L/lib/Support/BlockFrequency.cpp`.
- **AO**: `L/lib/CodeGen/AllocationOrder.{h,cpp}`.

The LLVM source is tag `llvmorg-21.1.0`, upstream commit
`3623fe661ae35c6c80ac221f14d85be76aa870f1`. Generated integration files are also
represented in the preserved `llvm-21.1.0-hybrid.patch`. The existing
`build.json` records their hashes; the separate `METHODOLOGY_VALIDATION.json`
records hashes read for this documentation audit. Line references below refer
to the inspected files, not hypothetical future LLVM releases.

**Exact transcription** means the implemented relationship and branches,
subject to the source's types and evaluation order. It does not mean an exact
prediction of native spilling or CPU performance. **Delegated** means an LLVM
API supplies an input or decision. **Derived bound** is an explanatory bound
with explicit assumptions, not an implemented formula or measured result.

The paper uses dense snapshot indices `i`, dense physical indices `p`, ordered
pending vector `Q`, locations `ell`, cascades `gamma`, eviction counts `e`,
obligation flags `omega`, and path charge `c`. These correspond directly to
`State` members. `z`, `b_spill`, `b_split`, `w`, `pi`, and `nu` denote immutable
value metadata. Auxiliary mathematical names such as `A_copy` decompose source
expressions; they are not additional C++ fields or independent cached values.

## Equation-by-equation traceability

Every numbered equation in the LaTeX unit appears below, in display order.

| No. / LaTeX label | Source function / lines and implemented expression | Constants, units, status |
|---|---|---|
| 1 `eq:chra-state` | D:8,23–28 `State`; H:88–111 snapshot initialization. `locations`, `queue`, `cascades`, `evictions`, `unresolved`, `cost`. | Pending/split/spill = −1/−2/−3; path cost starts at 0; flags value-initialized to zero. Exact representation. Dense physical union is storage, not K. |
| 2 `eq:chra-candidates` | H:124–129 `chessSelect`: `AllocationOrder::create`, then skip reserved, `checkRegMaskInterference`, `checkRegUnitInterference`. AO.cpp:29–50 and AO.h:32–99 define class order, target hints, hard-hint iteration and omission of hinted entries from the ordinary tail. | Ordered list; static legal constraints delegated to LLVM. Assigned virtual interference deliberately retained. No prefix limit. |
| 3 `eq:chra-lanes` | H:131–148: `TRI->regsOverlap`, main `LI.overlaps`, optional `laneConflict`; `range` returns the first matching subrange. S:15–16 `clash` combines graph, aliases and optional callback. M:87–108 `foreachUnit` confirms LLVM's first-match convention. | Exact adapter predicate with delegated target units/lane masks/range overlap. No-lane-callback case is logical true. Absent/empty ranges cannot overlap. |
| 4 `eq:chra-victims` | S:18–24 `conflicts`: all `n=0..N-1`; collect if `clash(r,p,n,s.locations[n])`. | Snapshot index order; all N scanned; negative locations do not conflict. Exact. |
| 5 `eq:chra-flags-weight` | H:108–110: stage/cascade; `urgent=!LI.isSpillable()`; `urgent?1e30:max(0.0,double(LI.weight()))`; split iff stage < RS_Spill and nonempty, spill iff spillable and stage < RS_Done. | Literal 10^30 and zero clamp; LLVM normalized weight is delegated, not the wrapper's frequency estimate. `CalcSpillWeights.h`:34–41 gives default normalizer; `CalcSpillWeights.cpp`:141 onward and 330–351 supply special handling/remat/class scaling. Exact wrapper; delegated upstream weight. |
| 6 `eq:chra-cascade` | S:25–27 `eligible`; S:60–61 `apply`: existing incoming cascade, otherwise max of private cascades plus one. | Integer ordering, not penalty. Private maximum differs from native GH:116–122 `NextCascade++`; relative progress is modeled, not exact native numbering; non-wrapping cascade arithmetic is assumed by the mathematical ordering. |
| 7 `eq:chra-eligible` | S:28–34: reject victim stage >=5, eviction count >=2, or cascade >= incoming threshold; then empty victims, incoming urgency, or strict `incoming.weight > sum(victim.weight)`. H:61 static assertion RS_Done==5. | Equality fails strict density test. Urgency bypasses only weight test. Stage 5 / cap 2 exact. Scalar sum uses victim order and ordinary double arithmetic. |
| 8 `eq:chra-victim-update` | S:55–69 `apply`: clone, pop root, clear its obligation, update location/cost; victims become Pending, get incoming cascade, count++, unresolved=1, append to queue. | Exact private transition. No native instructions/intervals are generated. Native histories use H:166–169 on actual commitment. |
| 9 `eq:chra-priority` | H:109 `PriorityAdvisor->getPriority(LI)` and `Regs[I].id()`; S:66 stable sort by descending priority then ascending number, only when victims exist. G:421–437 native enqueue uses `(priority, ~Reg.id())`. | Priority is delegated, then frozen. Initial queue is copied, not initially resorted by this comparator. Full LLVM register ID is used, not Python lexical `vN` order. |
| 10 `eq:chra-frequency` | F:69–76 `getBlockFreqRelativeToEntryBlock`: double block frequency / double entry frequency; H:69,122 use max(uint64_t(1), entry) for CSR/split only. | LLVM frequency estimates, not measurements. Relative API asserts entry >0. Exact distinction between E and E+. |
| 11 `eq:chra-target-cost` | G:2880 initializes `RegCosts=TRI->getRegisterCosts(*MF)`; H:67–68 converts `RegCosts[R.id()]` to double. | Target-defined scalar cost, not normalized block frequency or a universal cycle latency. Delegated input, exact conversion. |
| 12 `eq:chra-csr-raw` | G:114–116 option default 0; G:2361–2367 `initializeCSRCost`: explicit option else max(option default, `TRI->getCSRFirstUseCost()`). | Native target/option input. No invented coefficient. Exact native branch. |
| 13 `eq:chra-csr-scale` | G:2368–2386: early zero; entry-zero zero; fixed entry `1<<14`; multiply by `BranchProbability(E,FixedEntry)` when E smaller; divide by inverse fraction through UINT32_MAX; else unsigned product with integer `E/FixedEntry`. BF.cpp:21–40 delegates to `scale` / `scaleByInverse`. | 2^14, 2^32−1 literal native constants. Operation-level LLVM transcription; probability objects rescale costs and are not invented stochastic chess models. Integer rounding is preserved as named LLVM operations. Last product has source unsigned arithmetic. |
| 14 `eq:chra-csr-penalty` | G:658–663 `isUnusedCalleeSavedReg`: last callee-saved alias exists and `!Matrix->isPhysRegUsed(p)`; H:69 adds double(CSRCost.freq)/max(1,entry). | Exact query and normalization. Usage is actual snapshot usage; no hypothetical CSR-use update or shared-cost amortization. |
| 15 `eq:chra-copy-cost` | H:70–71: if `HasHint && !Hint`, traverse all non-debug register instructions, add relative frequency of every `TII->isFullCopyInstr`. H:75,124 set HasHint from `begin().isHint()`; per-entry bit is iterator `isHint()`. | Algebraic cost component, not stored separately. Counts all full-copy sites, not only copies proven broken by candidate p. No physical-hint-distance or probability term. |
| 16 `eq:chra-assignment-cost` | H:67–74 `assignmentCost`. Initialize C=target cost; conditionally add CSR term; then add each selected copy frequency directly into C. H:128 stores cost in each Choice. | Exact algebraic decomposition, with explicit source-order floating-point evaluation in the text. A separately rounded copy subtotal is **not** computed by C++. |
| 17 `eq:chra-spill-raw` | H:112–117: per instruction, boolean OR over matching operands' `isDef()` and `readsReg()`; add relative frequency times `unsigned(Def)+unsigned(Read)`. LLVM `MachineRegisterInfo.h`:346–360 documents stepping by instruction and skipping debug. | One read plus one def maximum per instruction, not per operand; read-modify-write can contribute 2. Includes implicit matching operands and non-debug meta instructions if present. Exact estimate. |
| 18 `eq:chra-remat` | H:118: `!LI.empty() && VirtRegAuxInfo::isRematerializable(...)`, then `Penalty*=0.5`. Native predicate in `CalcSpillWeights.cpp`:81–139. | Literal 0.5 heuristic multiplier; predicate delegated to LLVM. No assumed success probability. |
| 19 `eq:chra-spill-cost` | H:119 `V.spillCost=max(1e-6,Penalty)`. | Literal positive floor 10^-6. Weighted heuristic, not exact generated memory traffic, spill-byte cost, class-size scale, or seconds. |
| 20 `eq:chra-split-native` | H:120–122 calls SA analyze then `calcSpillCost`; G:985–997 iterates use blocks, adds `SpillPlacer` frequency once and a second time for `LiveIn && LiveOut && FirstDef`. BF.h:51–66 defines saturating addition. | Exact operation-level native accumulator, delegated analysis inputs. `FirstDef` is the source SlotIndex boolean test. SatSum avoids falsely replacing saturating arithmetic with an unbounded sum. |
| 21 `eq:chra-split-cost` | H:119 initializes splitCost=spillCost; H:120–122 overwrites when canSplit with max(10^-6,double(native cost)/max(1,entry)). | Exact wrapper estimate. It is a block-isolation estimate, not a full prediction of selected regions/products; t=s when unavailable does not enable splitting. |
| 22 `eq:chra-action-cost` | S:44–53 `actions`: physical Choice.cost, Split splitCost, Spill spillCost. D:29 `Action`. | Exact stored action charge. Physical action cost excludes displacement and victim weights. |
| 23 `eq:chra-path-cost` | D:27 default 0; H:100–101 creates State; S:58 `child.cost+=a.cost`. | Exact path sum; no cost refund on later eviction, no charge for pre-existing actual assignments. Not a recomputed placement objective. |
| 24 `eq:chra-displacement` | S:71–79: empty victims =>0; copy state, set root physical, mark all victims Pending; for each victim without `freeChoice`, add min(spillCost, canSplit?splitCost:infinity). | Exact heuristic. **No canSpill guard** on victim spillCost. No charge for successful recovery's assignment cost, and victims can all be deemed recoverable using the same hypothetical register. |
| 25 `eq:chra-risk-initial` | S:81–86: infinity; set spill estimate only if canSpill; minimize with split estimate only if canSplit. | Exact conditional initialization. Distinct from displacement's unconditional use of spillCost. |
| 26 `eq:chra-risk-scan` | S:88–92: free => min(cost), break only if resulting risk exactly zero; occupied+eligible => min(cost+displacement); otherwise unchanged. | Exact ordered scan. Nonnegative-input min characterization is stated with its assumption. Free registers do not necessarily give zero risk. |
| 27 `eq:chra-sum` | S:82,93,95: total starts 0; `total+risk`; return `s.cost+total`. | Exact heuristic with ordinary left-to-right double summation in queue order. |
| 28 `eq:chra-max` | S:82,93,95: total starts 0; `std::max(total,risk)`; add `s.cost`. | Maximum only of pending risks, not path charges or victims' individual weights. No adversarial minimax. |
| 29 `eq:chra-terminal` | S:81–95 with empty queue: total remains 0; return path cost. S:121 separately carries existing terminal entry. | Exact normally evaluated terminal score; not a final native runtime or universal allocation cost. |
| 30 `eq:chra-move-order` | S:124–126: physical `a.cost+displacement-spillCost`; split/spill `a.cost`; stable ascending sort. | Ordering only. Minus spill estimate applies even to unspillable incoming values and can make ordering keys negative. It is not a path discount. |
| 31 `eq:chra-free-choice` | S:36–42: all candidates, discard conflicts, prefer hint before cost, strict `<` cost preserves earlier equal choices. H:75–85 does same on actual Order with Matrix IK_Free. | Exact lexicographic transcription. Root scans O with actual Matrix; private helper scans filtered saved choices with snapshot conflicts. Hint preference is not just scalar minimum. |
| 32 `eq:chra-fallback-score` | S:101–104: score starts 0 for physical, a.cost for negative; add victim weights. | Exact density-aware fallback ranking. Physical assignment/hint/displacement costs ignored. Mixed normalization is intentional transcription, not endorsement. |
| 33 `eq:chra-fallback-choice` | S:97–107: freeChoice first, first matching Choice's cost; otherwise actions and first strict-min rank; throw runtime_error if none. | Exact ordering/ties. Physical candidates precede split/spill. Fallback runs with charging inactive. |
| 34 `eq:chra-retain` | S:115–118: debit, stable sort `(score,serial)`, resize to width, increment pruned count. | Exact stable retention. Width 3 default from H:15/D:9. It is not branch-and-bound or alpha–beta. |
| 35 `eq:chra-quiescence` | S:133–140: nonempty queue and unresolved flag on head only; carry other entries; break if no entry expanded. | Exact scheduled quiescence, maximum 2 rounds. Flags start false each actual snapshot. |
| 36 `eq:chra-trigger` | H:75–87 returns actual free register only in conflict mode; otherwise search. H:149/D:9 show trigger is absent from private Config. | Root-only trigger. Future nodes always use `actions`, even under conflict-triggered outer policy. |
| 37 `eq:chra-budget-limits` | H:17–18 and D:9. | Literal function-global 100000 and decision-local 10000 logical units; neither is time. CLI can override. |
| 38 `eq:chra-budget-entry` | S:110,113: reset decisionWork, set active; if not forced and (work>=global or decision limit zero), throw. H:25–26 resets machine-function Context. | Exact `>=` entry check. A zero global limit is caught by work>=global. |
| 39 `eq:chra-budget-test` | S:9–12: if active, not forced, and either `work+n>global` or `decisionWork+n>decision`, throw before debit. D:32 counters uint64_t. | Exact strict `>` debit comparison, unsigned additions. No explicit overflow protection. |
| 40 `eq:chra-budget-update` | S:12: update both counters only after successful check and only if active. | Exact modular unsigned arithmetic; ordinary addition only while representable. No refund on later exhaustion. |
| 41 `eq:chra-sort-debit` | S:116: `v.size()*(1+unsigned(log2(max(size_t(1),v.size()))))`. | Exact computed-log/truncation expression, not actual comparator count; floating log rounding caveat retained. m=0 gives debit 0. |
| 42 `eq:chra-complexity-helpers` | S:18–24,36–42,71–79 nested scans and state copy. | Derived upper bounds with N values, R candidates, pair-test cost tau; Q<=N, finite inputs assumed. Not a cost-model coefficient or measurement. |
| 43 `eq:chra-complexity-evaluate` | S:81–95: N pending × R candidates × displacement bound. | Derived conservative O(R^2 N^3 tau); early exits and failed eligibility can lower work. |
| 44 `eq:chra-successor-bound` | S:120–140: first expansion <=B, later normal/quiescent layers <=wB each; only applied children count as new successors. | Derived finite-tree bound B+(d−1+q)wB; d=2,w=3,q=2 =>10B. Not full-function allocation bound. |
| 45 `eq:chra-complexity-search` | S:55–69,115–140: cloning/requeue sorting, full child evaluation, beam sorting. | Derived upper bound excluding snapshot/native action costs; assumes buffered stable-sort path, ordinary arithmetic. Text qualifies fallback sorting bounds. |
| 46 `eq:chra-complexity-space` | D:17–29; H:100–148; S:111,124,128–139. Dense N^2 graph/P^2 alias matrix, NR choices, wB materialized children with O(N) state/root action. | Derived peak model/search storage, not just retained width; excludes LLVM and telemetry allocations. |

## Exact charging audit

The work table is exhaustive for calls to `charge` in S. A default call has
n=1. All execute only while `active` is true:

- S:19: one at `conflicts` entry; S:21: one for every tested model entry.
- S:29: one for each victim actually visited before an eligibility early return.
- S:39: one per free-choice candidate, plus the nested conflict calls.
- S:47: one per generated physical candidate, plus conflict and eligibility calls.
  Appending split/spill actions has no separate charge.
- S:56: `4*N + parent.queue.size() + 1` before cloning/applying a successor.
- S:77: one per displacement victim, plus the nested free-choice/conflict calls.
- S:84: one per evaluated pending value; S:89: one per visited physical candidate,
  plus its nested helper calls. Candidate scans can stop at exactly-zero free risk.
- S:116: one computed retain debit before sorting.

There are **no other call sites**. `candidate_evaluations`, `nodes`, pruning,
quiescence, and speculative-eviction counters are diagnostics; incrementing
them is not an extra work debit. Snapshot analysis, move-order sorting,
cascade-max scans, displacement-state copies, victim queue sorting, wall-clock
timing, fallback selection, and actual commitment are not separately charged.
Partial diagnostic increments survive a caught budget exception. The source
has a logical proxy budget, not a precise accounting of all computational work.

## Major statements and pseudocode traceability

| Methodology location / statement | Actual call flow and evidence | Qualification |
|---|---|---|
| A: callback ownership and old-mode bypass | G:2289–2297 returns `chessSelect` before ordinary selection; G:2862–2871 guards historical hooks; G:2890–2918 initializes advisors/spiller/analyses, begins hybrid context, runs normal driver, disables ordinary hint recoloring, then normal postOptimization. | Inspected source flow, not an inference from timing. |
| A: eviction execution | H:161–173 uses `Matrix->unassign`, actual cascade setter, per-vreg eviction map, NewVRegs and final matrix check. B:132–150 assigns returned register and queues returned ranges. | Wrapper reproduces LLVM mutation/requeue primitives; does **not** call native `tryEvict`/`evictInterference` to choose or execute the victim set. |
| A/H: native split boundaries | H:174–182 -> G:1936–1970 `trySplit`, local/instruction split or region then block split; those helpers use SplitAnalysis/SplitEditor/LiveRangeEdit. | Selecting “split” remains chess-controlled; native boundary/region/subclass decisions remain LLVM-controlled. |
| A/H: native spill and rewrite | H:183–189 constructs LiveRangeEdit, invokes spiller, updates debug variables; B:156–163 normal spiller postOptimization. `L/lib/CodeGen/VirtRegMap.cpp`:329–346,639 onward implements VirtRegRewriter and subsequent rewriting; `LiveRegMatrix.cpp`:111 onward updates VRM on actual assign. | No speculative LLVM IR edit, whole-range scratch lowering, or private target reload emission. |
| B: initial state and frozen metadata | H:88–149 snapshots actual queue and assignments; D:11–27 declares fields; Search stores `const Model&` in D:35–43. | Model's stored Value.cascade is redundant; State.cascades is actually used. Histories/stages/priorities are not generically all reset for split products. |
| B/H: isolation checks | H:151–157 fingerprints MRI count, VRM physical mapping, virtual LI sizes, and block instruction counts before/after search; S mutates only private State vectors. | Fingerprint is not a complete serialization or proof of all internal immutability. Lazy analysis/query caches are allowed. |
| C: private reassignment / split surrogate | S:55–79 updates private locations and queue; split/spill marks pop the value without new products or native stage changes. | Search cannot model exact future split products; actual products are introduced after commitment. |
| Algorithm 1, direct path | H:65–85 scans actual order, computes cost, chooses hint/cost/order winner, and returns early for Conflict. | No search, voluntary move, fingerprint comparison, or wrapper post-action verifier on this early-return path. Native driver/pipeline still verifies where configured. |
| Algorithm 1, searched path | H:88–159 builds model, optional fingerprint, calls Engine.select, handles non-budget exception by reporting/fatal error, checks unchanged state; H:161–193 commits and optionally verifies. | “CommitLLVM” is pseudocode for the three explicit source branches, not an existing C++ function. |
| Algorithm 2, initialization and fixed depth | S:109–118 creates one beam entry with score 0, no root and serial 0; S:132 executes d complete layers unless a budget exception interrupts. | Root position is not initially evaluated. Budgeted can interrupt before all children are scored. |
| Algorithm 2, quiescence | S:133–140 extends only entries with unresolved head, carries others; if none extended, breaks without retain. | No unrestricted “search until quiet”; at most q rounds. |
| Algorithm 2, result and exceptions | S:141–145 deactivates charging; tests empty/no-root only; returns first sorted root; catches only Exhausted for fallback. H:156 turns other std::exceptions into explicit error. | No requirement that winning score be finite. No fallback merely because Forced computation is expensive. |
| Algorithm 3, terminal/dead handling | S:121 carries terminal entry; S:123 copies actionless entry with infinity while retaining root, serial, state, and flags. | Dead entries are not removed, and a previously existing root can still be returned. |
| Algorithm 3, ordering and child construction | S:124–130 orders by m, increments quiescence count only after nonempty actions, applies child, evaluates it, **then** increments serial, propagates the original root and sets hasRoot=true. | An exception during evaluation can leave a node count without a completed/appended child. No change to actual LLVM state. |
| E: one-agent rather than minimax | S:117 always sorts ascending `(score,serial)`; S:93 selects Sum/Max inside pending evaluation only; no opponent/alpha–beta code exists. | Chess-inspired metaphor only; no game-theoretic optimality claim. |
| F: trigger only at actual callback | H:81–87; H:149 copies forced/sum/depth/width/q/budgets, **no trigger**, into Config; D:9 has no trigger field. | Every hypothetical future node generates the same full action set for both triggers. |
| G: Forced identity and budget fallback | S:11 and113 guard both comparisons by `!cfg.forced`; all later logic is shared. S:144 disables charging before calling fallback. | No logical cutoff in Forced; finite depth/beam/q and progress guards still apply. |
| G: external timeout | `tools/benchmark.py`:7 defines default process-limit 180; `tools/common.py`:8–13 runs a process group, kills on timeout, returns 124. | Operational wrapper parameter, not a C++ action/fallback or score penalty. |
| H: final physical legality ordering | H:164–165 repeats snapshot conflicts/eligibility; H:168 mutates actual matrix; H:171 checks actual IK_Free; B:132–133 later assigns root. | No independently reconstructed live victim set before unassignment, and no rollback if the final check fails. This is a fatal consistency path, not an invalid allocation silently accepted. |
| H: failed split progresses by requeue | H:176 raises low stage; H:178 calls native split; H:179–182 marks RS_Spill/requeues same root only if no register and no returned ranges. | A later callback chooses spill or another available action. The selected split is not silently replaced with a same-callback spill. |
| H: stage helper and cloning | H:186 invokes range setter; GH:132–139 updates only RS_New entries. G:371–394 erase/shrink delegates can unassign, clear or requeue actual intervals; G:400–411 clone delegate resets old stage to RS_Assign and copies metadata to new ID. | “Set every returned product to RS_Done” would be inaccurate. |
| H: new snapshots and actual priorities | B:102–115 invalidates matrix before callback, B:135–150 queues used returned ranges; G:421–437 gets current priority; H:88–149 builds next searched snapshot. | Actual product costs/interference change after native edits. Private-tree metadata is frozen until the next callback. |
| H/I: progress and scope of guarantee | S:30–31 cap/stage/cascade checks; G:1936–1970 split stages; GH:116–122 actual cascades; H:179–180 failed-split advance. | Finite per-snapshot tree is justified; no universal theorem bounds native product creation or proves all LLVM functions allocatable. |
| Telemetry interpreted as evidence | H:38 writes `greedy_decisions=0`, `whole_function_fallbacks=0`, `permanent_scratch=0` as literal values. | These are by-construction declarations, **not dynamic call counters**. The no-Greedy-selection claim is audited from call flow, not proved solely by asserting these JSON values. |

## Differences and precision gaps in the existing prose

The existing ARCHITECTURE.md and REPORT.md are preserved. The methodology
resolves the following issues from source; most are omissions or compressed
wording rather than contradictory algorithm definitions.

1. **Mixed score units (substantive simplification).** ARCHITECTURE.md says
   costs are in normalized block-frequency units. H:68 adds a target register
   cost directly, and fallback compares normalized weights against stack
   estimates. The new text calls this a heterogeneous heuristic score.
2. **Accumulated path cost (clarification).** Existing descriptions say
   accumulated action cost, but do not explain that an evicted speculative
   assignment's earlier cost remains, or that initial real placements are
   uncharged. Equation 23 makes both explicit.
3. **Copy-hint estimate (clarification).** “Broken copy cost” is an estimate
   counting all full-copy sites under one hint condition; the implementation
   does not prove which specific copies a candidate breaks.
4. **Displacement legality (omission).** Victim spillCost is used without a
   canSpill guard; simultaneous recovery does not reserve separate physical
   registers. Equation 24 preserves both optimistic features.
5. **Trigger scope (omission).** Conflict mode's direct-free guarantee applies
   to actual callbacks. Trigger is absent from Search::Config; hypothetical
   future free nodes still offer voluntary actions.
6. **Quiescence scope (omission).** Only the pending head's obligation matters,
   and all obligations reset to zero on each real snapshot.
7. **Logical ledger completeness (compressed description).** The existing
   prose's sorting/work description is broader than the actual debits. Only
   retain sorting receives an explicit sorting proxy; other expensive sorts,
   copies, and analyses are uncharged except for nested charged helpers.
8. **Infinite/dead entries (omission).** No-action entries are retained at
   infinity, and root selection does not reject infinite scores. “Completed”
   means the configured procedure completed, not future feasibility.
9. **Commitment order (clarification).** The actual matrix-free check follows
   victim unassignment. Rechecking victims is against the original snapshot.
   There is no transactional rollback of committed LLVM edits.
10. **Product stages (precision gap).** The range stage-setting helper changes
    RS_New entries only. New components can inherit/reset LLVM metadata via
    clone delegates; “all returned products are overwritten to Done” is false.
11. **Termination (qualification).** Native stages/cascades/caps promote
    progress; finite depth bounds a single snapshot tree. No universal bound
    on dynamically generated intervals is established by this implementation.
12. **Telemetry zeros (evidence qualification).** The three zero fields at H:38
    are constants. The source call graph, not those fields alone, establishes
    bypass of ordinary allocation decisions.
13. **Exact arithmetic (new precision).** Costs use ordinary floating-point
    additions; CSR and split native helpers use integer scaling/saturation;
    work additions are uint64_t without overflow guards. The paper preserves
    those operation-level distinctions rather than implying exact real sums.

## Delegated or deliberately unexpanded relationships

No missing custom coefficient was invented. The methodology represents the
following native inputs/operations by their actual LLVM API names:

- Target register costs and CSR first-use cost; target-specific implementation
  depends on subtarget and function. No conversion to cycles is asserted.
- Block-frequency estimates and SpillPlacement block frequencies; estimates
  are not assumed to be hardware measurements.
- Full spill-weight computation and priority-advisor output; the default
  normalizer is identified, but target/class/hint/stage adjustments are not
  replaced by a universal simplified formula.
- Rematerializability predicate, fixed/mask/lane queries and allocation hints.
- Exact split boundaries, native spill folding/rematerialization, and eventual
  memory-operation costs, which are not predicted exactly by this search.
- LLVM BranchProbability scaling/rounding is named explicitly in Equation 13;
  its operation sequence is inspected, not silently replaced with real arithmetic.

The asymptotic bounds are conditional analyses, not performance claims. They
exclude LLVM snapshot-analysis/commitment costs and retain an explicit cost for
live-range/subrange queries. No experimental runtime or speedup appears in the
methodology.

## Validation and use

The module has **46 numbered equations, nine required subsections, three
pseudocode algorithms, and two compact tables**. All equation labels and major
statements are mapped above. `METHODOLOGY_VALIDATION.json` records source hashes,
label/reference/environment checks, compiler outcome and preservation checks.
The separate preview uses the module without altering it or existing results.

To include it in Overleaf, add the following to the parent preamble and upload
the module next to the parent document:

```tex
\usepackage{amsmath,amssymb,booktabs,algorithm,algpseudocode}
% In the document body:
\input{METHODOLOGY.tex}
```

The preview selects standard Computer Modern/OT1 fonts and adds geometry, hyperlink and microtype packages;
these are preview conveniences, not new algorithm requirements. If using a
narrow two-column journal class, typeset the algorithms/displays for that
class's available width; the supplied preview validates a conventional
single-column article layout.
