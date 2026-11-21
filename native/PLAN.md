# Implementation sequence and gates

The source of truth is Python commit `516862d9f9610f2ea648452bdf049eb41c75ff68`.
Initial Linux HEAD was `691384237562ac828857fbd3206a382fa864ae77`; both remote
experiment branches already contained the requested commit. No prior native
implementation or dirty files were present. Implementation branch:
`codex/native-policy-port`. Original Python and saved results remain untouched.

1. Inspect policy and environment; run existing Python suite (102 passed).
2. Transcribe the policy into an LLVM-independent C++17 library. Validate depth
   one, then depth two, with full counters, scores, actions, transactions,
   rollback, branch isolation, roots, traces, and generated problems.
3. Add a narrow, preflighted LLVM adapter at the whole-function allocation
   boundary. Do not route experimental decisions through Greedy's driver.
4. Build official LLVM 21.1.0, Release with assertions, X86 and Clang only,
   two compile jobs, one link job. Compare unmodified upstream and disabled
   experimental behavior. Test enabled C/C++, verifier and MIR regressions.
5. Only after those correctness gates pass, record pilot native measurements
   for Greedy and the four configurations. Preserve samples and coverage.

## Initial LLVM subset

A single-block, single-definition machine function mapped to a homogeneous
common physical pool, without
subregister, tied, early-clobber, inline-assembly, call or bundle constraints.
The common physical pool contains registers legal for every value and no
pairwise aliases. Symmetry reduction is disabled because target equivalence
is not established. Target liveness supplies interference; instruction
positions supply inclusive spans. Uniform execution counts and unit spill
operation costs are explicit modeling inputs, not LLVM spill weights.

The engine computes the entire allocation privately. By default a spill
causes explicit LLVM fallback before allocation changes. An opt-in fixed
scratch pool outside K enables mechanical whole-range stack lowering, without
new virtual intervals or another allocator. Its full plan is preflighted.
This changes the target resource mapping explicitly, not the search policy.
General splitting and target constraints remain outside the initial subset.
