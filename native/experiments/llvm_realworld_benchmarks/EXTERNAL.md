# Optional external and hot-function inputs

The framework needs no SPEC or RL4ReAl materials. `manifests/external-disabled.json`
is a versioned interface template and is deliberately **not an executable SPEC,
IR, or MIR adapter**. Enabling its `external-spec` kind fails clearly. It contains
no licensed code, inputs, invented benchmark names, or measurements.

For legally obtained source applications, use the tested `sources` or `cmake`
manifest interface and an explicitly approved `--trust-root`. Supply exact source
revision/hash, include/library dependencies, fixed datasets and their SHA-256,
arguments/stdin, output verification, and timeouts. Original CMake projects retain
their build graph, with separate clean builds for each compiler. Review build
scripts: they execute trusted native code, not sandboxed code.

LLVM test-suite supports external installations through
`TEST_SUITE_SPEC2006_ROOT` / `TEST_SUITE_SPEC2017_ROOT` and its native External/SPEC
integration. A future adapter should configure those existing facilities using
an authorized local installation, account for benchmark-specific run/verification
rules, and record the exact selected CPU2006/2017 subsets and dataset licenses.
Those external CMake paths have not been built or tested here. Never commit or
download restricted sources/inputs without authorization.

Preprocessed LLVM IR requires its producer revision, target triple, data layout,
compatible LLVM 21 IR syntax and ABI, external definitions/libraries, and a
validated executable driver. Pre-RA MIR additionally requires matching LLVM
version, target/subtarget, pass pipeline, function dependencies, and a valid
pre-allocation state. LLVM 10-era MIR is not assumed readable by LLVM 21.1.0.
Neither input type is accepted by the application runner yet; add a separate
version-checked compiler adapter with round-trip/verifier tests before enabling.
MIR, IR or assembly alone does not establish executable performance.

A future hot-function import must supply exact symbol names and source/object
identity, baseline profile provenance, input hashes, event/sampling definition,
threshold and reliability. Use a fixed baseline profile, never select functions
by favorable chess outcomes. Function-specific runtime needs its own validated
driver; whole-program timing and static function sizes are different quantities.

Current profiling: baseline Greedy executables only, `cycles:u`, 499 Hz,
self sample-count share across all captured user DSOs, default hot threshold
5%, deterministic ranking by count/name. This differs from weighted event share
or inclusive call-chain attribution. The 200-sample flag is a coarse sample-count
warning, not a confidence guarantee. Only exact unique symbol associations are
eligible for machine-function mapping; ambiguous local symbols remain unmapped.
`functions.json` exposes native telemetry and final linked symbols where uniquely
matched, with actual source lines from `addr2line`. LLVM pressure, interference
edges and original live-interval counts are unavailable. No invented proxies.

`perf` is optional. Permission/event failures produce a structured reason and
`hot_functions: null`. No sudo, capability changes or sysctl edits are performed.
Profiling is unavailable on the measured host (`perf_event_paranoid=4`). The
positive sampling/parser path has unit tests but no successful host profile.
