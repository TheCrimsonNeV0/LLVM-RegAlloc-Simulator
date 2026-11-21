# Experiment 3 architecture and measurement contract

No LLVM allocator source or mathematical evaluation function changes in this
experiment. `study.json` generates command-line choices for the existing hybrid
implementation at `c55ae94`. The inherited methodology-only commit `8b6223f` is
also preserved. Experiment 2's checked patch remains the source of the LLVM build.

`tools/support.py` imports Experiment 2's process-group timeout, telemetry parser,
hashing and allocator-option functions. It overrides only the exposed depth,
width and quiescence values. It never calls historical result writers.
`workloads/driver.c` is byte-identical to the historical driver. Workload sources
are read from Experiment 2 and verified by hash. The fixed generation/input seeds
are retained. Different matrix values change finite search limits, without
changing the policy's scoring, candidate generation, tie-breaking or commitment.

`tools/build.py` offers a separate clean-source/build directory. It checks the
official release archive, builds upstream stock first, copies its tools, applies
the preserved patch and checks every patched source hash before building hybrid.
Stock and hybrid share compiler configuration and resource headers. Existing
Experiment 2 artifacts are accepted only with recorded binary hash checks.

`tools/run.py` performs manifest/dependency/affinity checks, C/C++ smoke tests and
verified kernel preflight before timing. It separately collects assembly,
disassembly, static spill/reload annotations and per-function decision traces.
Detailed trace/snapshot verification is outside measurement. Timed compilation
uses the same whole-pass ftime-trace boundary and LLVM statistics for all cases;
the hybrid's scalar counters/native search timer are additional instrumentation.
Both instrumentation costs remain included, as in Experiment 2. Their overhead
is not independently subtracted or claimed negligible.

A successful hybrid case must report zero whole-function and Greedy-decision
fallbacks. Forced searches must all complete without logical-budget fallback.
Object text hashes must match between verified and timed compilation, otherwise
the run stops with evidence retained. The final measured object is linked and
checked before its executable enters runtime measurement. Timeout processes are
killed as a group and receive status `timeout`, never a valid duration sample.

The randomization seed is fixed, but rounds contain every eligible case and are
reshuffled independently. Paired comparisons match round numbers, which reduces
some between-round drift but cannot remove within-round clock/thermal drift.
Full measurements use five compilation rounds and twelve recorded runtime rounds
after two interleaved warmup rounds. The common stock-only calibration fixes
equal batch repetition counts for every configuration of a workload. Runtime is
reported per amortized kernel call, including loop/call overhead; process startup,
the independent reference checks, and final checksum validation are outside the
driver's runtime clock.

`tools/analyze.py` reads only saved files, fills missing planned cases explicitly,
excludes failed outcomes/warmups from performance statistics, and emits all cells
to CSV/JSON/tables/figures. It records its own source hash and plotting versions.
Bootstrap confidence intervals use paired means, with no claim of multiplicity
correction. The practical break-even screen is specified in README before the
full run. The analysis preserves small/unfavorable effects and code identity.

Raw sessions are unique, append-only observations. Derived analysis is
regenerable and may be overwritten within that session; old experiments and
other sessions are not touched. A reused preflight requires matching sources,
flags, target, driver, GCC and toolchain, plus a surviving validated executable.
It reuses no timing samples. Run configuration, script snapshots and raw command
records distinguish initial pilot tooling from subsequent reporting improvements.

The workload schema reserves application arguments, stdin, reference/expected
output and repetition-procedure fields, but rejects their use today. Future
application benchmarking needs a separate execution/checking contract; current
arbitrary C++ support is limited to the explicit compiler smoke test.
