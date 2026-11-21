# Validation and reporting provenance

The main full session was measured at runner revision `37272ca`, with a snapshot
and hashes of its scripts. All allocator sources and LLVM compiler binaries were
unchanged. The final CLI was also executed as a new smoke session at `01eb0b5`;
the earlier development smoke session remains preserved separately.

The pilot was collected before the initial runner commit. Its recorded script
hashes and saved runner-source copies identify the collection implementation.
The earliest development smoke retains script hashes but no full script snapshot;
it is diagnostic evidence, not the primary reproducibility anchor. The later
committed-source smoke and the full session provide that anchor.

Reporting tools were completed after collection. The analyzer's own source hash,
Python version, bootstrap configuration and plotting versions are recorded in
each analysis/provenance.json. The full run's final analysis uses NA for
unavailable stock Greedy assignment/eviction/split counters; search counters are
zero because the stock binary has no chess searches. LLVM's available native
statistics are preserved in raw JSON. This reporting correction changes no
measured duration, code, algorithm or allocation decision.

The initial new tooling test had an exact floating-point bootstrap assertion
failure near 2e-16. Its log is retained as tools-initial.txt. A numeric-tolerance
assertion replaced it; existing allocator/Python tests were not changed.
Later logs record the expanding tooling checks, ending with sixteen passing
tests. tests-summary.json identifies the final logs and their hashes.

clean-patch-check.json comes from applying the preserved patch to isolated
upstream files in the SHA-verified release archive and checking all thirteen
resulting source hashes. It does not claim an additional complete LLVM build.
This experiment reused the validated stock/hybrid binaries and recorded CMake
cache. An independent clean-clone build was not run on a second machine.

regeneration-proof.json verifies final full-session analysis regeneration without
any compiler/executable measurement: raw hashes remain unchanged and the summary
CSV is identical. integrity.json in each completed session audits sample
accounting, forced completion, code/counter determinism and failure handling.
preservation.json records unchanged allocator, historical experiments, tests and
all other tracked files outside Experiment 3.
