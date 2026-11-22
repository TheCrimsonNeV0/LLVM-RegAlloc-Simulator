# Reproducing Hot-Function Profiling and Evaluation

This is a separate Experiment 4 extension, based on commit
`4ee55325c6554c8784d59c9d954225b0e888cb5a`, branch
`codex/llvm-hot-function-profiling`. Allocator/LLVM sources, Experiments 1–3,
and previous Experiment 4 datasets/reports/tools are unchanged. The extension
imports the existing builders, target flags, suite verifier and telemetry gates.
New evidence lives entirely in this directory.

```bash
git clone --branch codex/llvm-hot-function-profiling https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git
cd LLVM-RegAlloc-Simulator
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r native/experiments/llvm_realworld_benchmarks/requirements.txt
python native/experiments/llvm_realworld_benchmarks/tools/run.py --fresh-stock --build-only --jobs 2
python native/experiments/llvm_realworld_benchmarks/tools/run.py --fetch-only
```

## Preparation and access gate

Follow the parent [clean Linux setup](../README.md) for Python >=3.12, plotting
requirements, LLVM stock/hybrid builds and the pinned public test-suite. Clone
this branch instead. The exact LLVM 21.1.0 binaries are SHA-256 checked; no LLVM
rebuild was necessary for this study. Test-suite revision remains
`2834619c5f535a36498daffc470cf3f4ae12a4f9`. The existing `-O3`, x86-64-v3,
normal vectorization and `-gline-tables-only` settings remain unchanged.
Install your distribution's matching `perf` package; optional `strace`, `capsh`
and `getcap` improve diagnostics. No command below requires sudo except the
explicit, optional administrator security action.

```bash
# Activate the Python environment created from ../requirements.txt first.
perf --version
cat /proc/sys/kernel/perf_event_paranoid
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/preflight.py --context terminal
```

A failing gate exits nonzero and writes raw errors; **do not run an application
matrix yet**. Event enumeration does not establish permission. At this host's
original setting of 4, both hardware and software perf recording were denied,
even outside the Codex sandbox. With the user's temporary change to 2, direct
user-only counters opened, but default call-chain recording still failed.
Explicit `--user-callchains` with DWARF succeeded without lowering the setting
further. The runner now always specifies it.
See the [kernel access-control documentation](https://www.kernel.org/doc/html/latest/admin-guide/perf-security.html)
and [upstream perf recording documentation](https://github.com/torvalds/linux/blob/master/tools/perf/Documentation/perf-record.txt).

If your administrator approves user-space process profiling, they can execute:

```bash
sudo sysctl -w kernel.perf_event_paranoid=2
# After ALL profiling is finished, restore the original value (4 on our host):
sudo sysctl -w kernel.perf_event_paranoid=4
```

This is a temporary system-wide security change. The scripts never execute
sudo, write sysctls, persist settings or grant capabilities. Record your own
original value and restore that value, not necessarily 4. No value below 2 was
needed here. A sandbox may independently deny perf: the recorded host process
had Seccomp=0/NoNewPrivs=0, whereas the initial sandbox had Seccomp=2. In Codex,
the actual collection commands required approved unprivileged execution outside
the sandbox. Ordinary researchers should run them in their approved terminal.

The tested primary event is **`cpu_core/cycles/u`**, 499 Hz, strict frequency,
DWARF stack dumps of 8192 bytes, user-only call chains, permitted CPU auto-selected
from the affinity mask (CPU 0 here). Diagnostic `cycles:u`/`cpu-clock:u` probes
are not alternative application measurements. On other CPUs, explicitly select
one available event in a copied version-1 profiling manifest and pass
`--manifest /path/to/profiling.json` to preflight. The evaluation inherits that
exact gate manifest; it never silently switches events. Default x86-64-v3 code
requires compatible hardware. Other targets and event formats need validation.

The known probe is a separate frame-preserving diagnostic executable, not an
application benchmark. It is stock-compiled with symbols and expected noinline
frames. The gate requires >=200 samples, >=99% application symbol resolution,
>=95% samples containing `profile_inner`, `profile_outer`, `main`, zero reported
lost samples, and no unparsed sample lines. Application optimization flags are
not changed to obtain stacks. The actual successful gate is:
`runs/preflight_host_1795320030316162546`.

## Application collection and measurement

```bash
# First collect/verify the three original public applications.
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/evaluate.py \
  --gate native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/preflight_host_1795320030316162546 \
  --scope initial --profiles-only

# Resume the reported initial cohort for unprofiled timing. Use YOUR printed run path.
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/evaluate.py \
  --gate native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/preflight_host_1795320030316162546 \
  --scope initial --resume native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/evaluation_initial_1795320238077877035

# Additional five applications: correctness and profiles before costly timing.
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/evaluate.py \
  --gate native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/preflight_host_1795320030316162546 \
  --scope additional --profiles-only --build-limit 60 --profile-multiplier llvm_basicmath=10
# Resume YOUR clean additional run; retain the exact profiling multiplier.
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/evaluate.py \
  --gate native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/preflight_host_1795320030316162546 \
  --scope additional --profile-multiplier llvm_basicmath=10 \
  --compile-pilot-workloads llvm_minisat,llvm_sgefa,llvm_amgmk \
  --resume native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/evaluation_additional_1795322851208423845
```

A recorded gate is provenance, not a substitute for permission on a new machine:
run a fresh local gate and pass its printed directory for new measurements.
The commands above identify the measured cohort so saved evidence is traceable.
`--cpu auto` selects the first permitted CPU; `--build-limit` defaults to 60 s.
No concurrent LLVM builds, benchmark builds, sampling or unprofiled timing are
performed. Run analysis/tests after timed collection, not concurrently.

Baseline Greedy executables are compiled, verified and profiled before chess.
Each case passes upstream CMake/lit output checks, LLVM machine/regalloc and
speculative-state verification, then exact repeated direct-output checks. The
baseline hot set is frozen from its own profile; chess profiles never select a
more favorable function set. All four original policies remain fixed. Missing
search/decision coverage, Greedy fallback or incomplete forced search fails the
experimental case. Timeouts and failed outputs remain explicit, not timings.

Original upstream arguments, data, small-problem settings and inputs are retained.
Short applications use deterministic repetitions of that *same* complete program.
Batch counts are fixed before new comparisons using the preserved **stock-only**
correctness survey: `max(1, ceil(1 second / stock duration))`. This is repeated
original input, not a new long-running input or SPEC/RL4ReAl surrogate.
`batch-plan.json` records args, stdin, environment, output digest, reference
duration and repetitions. Programs with unstable direct stdout are rejected
rather than weakening correctness. Existing upstream tolerance verification still
establishes each policy's accepted output before the exact repeated-output gate.

The fixed normal timing protocol is 3 sequential blocks, 2 warmup batches and
10 measured batches per block/configuration: **30 independent batch observations**
per configuration. A batch's children are NOT independent statistical samples.
One observation sums monotonic launch-to-exit wall durations; it includes loader,
process startup and captured output, excludes parent SHA verification between
children. Raw child durations are retained for audit only. Reports divide batch
time by fixed repetitions to express seconds per original program invocation.
Profiling times are separate and never substituted for normal execution times.
Clean compilation observations are 4+3+3 = **10** per configuration; CMake/helper
work is outside the timer, compilation/linking/launcher instrumentation inside.
Environment/governor/frequency metadata are captured before each block.

Unprofiled and profiled batches both verify every output/exit code. Timed builds
must reproduce verifier-build executable instruction bytes. `--resume` skips
previously recorded block/round IDs and requires existing build artifacts; if
the ignored build tree has been removed, create a new cohort. Keep original
cohort inputs/settings unchanged. Failed cases remain failures; do not relabel
partial cohorts as complete. Three blocks in one execution on one host are not
independent days or machines. CI calculations resample whole blocks first, then
matched rounds within sampled blocks, using means and a deterministic 10,000-draw
hierarchical bootstrap. Multiple comparisons remain exploratory.

## Attribution and portable data

Sampling hotness is **self leaf sample-count share within the selected application
executable**, including unresolved application samples in its denominator. Shared
libraries and the Python batch driver are excluded from that denominator; their
samples and all-user share are retained separately. Inclusive frames are stored
for unwinding validation, never counted as extra self samples. Sample share is
not exact wall-time percentage. All rankings, including below-threshold and
unknown entries, remain available. Default hot threshold is 5%.

Machine functions are matched only by exact mangled symbol and unique linked
ELF/LLVM association; source/object data come from existing compiler jobs and
addr2line. Aliases/duplicates/absent symbols remain ambiguous. Demangled names
are a display field, not a join key. No inline source expansion is requested.
The machine function may contain inlined source functions; their separate
runtime is unknown. Native per-function search/eviction/split/final spill markers
are retained. LLVM TU-wide spill/reload/rematerialization statistics stay in TU
compiler jobs; they are not copied into function rows. LLVM pressure and
interference metrics remain unavailable. Function execution speedup is not
inferred from sampling counts.

`code_equal` is exact symbol-byte equality; differences can reflect relocation,
layout, addresses or allocation. Mnemonic-sequence equality is a weaker static
structure check and is **not semantic equivalence**. Whole-executable instruction
byte equality is recorded separately. Neither raw byte difference nor a sample
share change proves an allocator performance benefit.

Raw `perf.data` stays in ignored `build/hot-function-evaluation/<run>/<case>/profile/`
with size/hash and retention path recorded. Git carries deterministic gzip exports
of every decoded sample (time, event, period, PID/TID, IP, symbol/offset, DSO and
all resolved frames), complete rankings, lost-sample reports, commands and metadata.
These exports suffice to reproduce published counts/plots, but cannot re-unwind
original stack bytes or recover unexported perf records. **Full raw perf-data
reproducibility is not claimed.** Raw binary files are not release assets.

## Saved-data regeneration and tests

```bash
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/analyze.py \
  native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/evaluation_initial_1795320238077877035
python -B -m unittest discover -s native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tests -v
python -B -m unittest discover -s native/experiments/llvm_realworld_benchmarks/tests -v
python -B -m unittest discover -s tests -v
```

Analysis uses only saved files and Python/Matplotlib, not LLVM, perf, executable
builds or the external suite. Supply both initial/additional run directories to
combine completed scopes. CSV/JSON tables and PNG/SVG/PDF figures are written to
`analysis/` (or `--output PATH`). Workloads without complete comparable samples
remain gray/unmeasured; profiling-only evidence is not a runtime comparison.
Full observed results, incomplete stages and the tested clean-checkout scope
are in REPORT.md. No report subsection or figure is populated with synthetic
hot functions or fabricated performance data.

## Extension validation corrections and resource-limited compilation pilot

The first additional cohort, `evaluation_additional_1795321417331386220`, is
**explicitly excluded** in `EXCLUDED.json`. Ninja creates separate job process
groups: the inherited process-group timeout helper left four compiler jobs
running after deadlines, contaminating later collection. Those owned sessions
were identified and killed with exact-path/UID checks; commands/results are in
`diagnostics/`. `processes.py` now terminates all owned members of each fresh
child session, including Ninja job groups. A regression test creates a separate
child process group and verifies it cannot survive the timeout. Historical
helper files remain unchanged; the extension replaces their run helper only
inside its own Python process. The initial cohort had no timeouts and completed
before any of those jobs existed. It remains accepted. Do not analyze the
excluded diagnostic cohort as comparable performance evidence.

The clean additional cohort is `evaluation_additional_1795322851208423845`.
It also fixes byte-reference capture: Siod emits CRLF, and text-mode Popen had
normalized the reference before a raw-byte batch comparison. No program output
or verification criterion was weakened. The repaired baseline passes upstream
verification and exact raw-byte checks. The old mismatch is retained as a
framework error, not classified as an allocator correctness failure.

Basicmath initially had only 45 application samples, mostly shared-library work.
Before the clean additional comparisons, profiling repetitions were fixed at
**10 times the normal batch** for every Basicmath policy. The original inputs
and normal timing repetitions remain unchanged. All policies use the same fixed
event/frequency. `profile-plan.json` records the distinct profiling repetitions;
profile-overhead calculations normalize them rather than comparing 10 batches
to one. The failed extended-profile retry in the contaminated cohort is retained.

The initial three workloads and cheap Basicmath use 10 compilation observations
per case. The additional solver/miniapp workloads explicitly designated by
`--compile-pilot-workloads llvm_minisat,llvm_sgefa,llvm_amgmk` use **3 clean builds
(one per block)** to bound cost; their observed preflight compilation was much
more expensive. This is a compilation-precision pilot, not the requested full
10-build characterization. All supported timed cases still use 30 runtime batch
observations across 3 blocks. Tables report actual n and compilation precision.
`measurement-plan.json` locks this choice before new measurements. Omit the flag
in a **new cohort** to request the full 10-build protocol; do not change a saved
cohort's sample-count plan after seeing outcomes. Cases with no verified chess
configuration are profiled but not timed just to create a baseline-only speedup.

To regenerate the publication after collection (no profiling/compiler access):

```bash
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/integrity.py
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/analyze.py \
  native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/evaluation_initial_1795320238077877035 \
  native/experiments/llvm_realworld_benchmarks/hot_function_profiling/runs/evaluation_additional_1795322851208423845
python native/experiments/llvm_realworld_benchmarks/hot_function_profiling/tools/make_report.py
```

Do **not** include the explicitly excluded contaminated cohort in analysis.
`case-attempts.json`, the quarantined raw records, and `EXCLUDED.json` retain the
negative/failed outcomes. `finalize_data.py` is a publication-maintainer step for
new datasets, not an analysis prerequisite: it projects collector paths/names,
refreshes portable decoded-export hashes and creates the immutable inventory.
Do not rerun it to bless modified measurements. Ordinary readers run integrity
verification and analysis only. The exports cannot reconstitute full raw perf
stack/register records. Current reports use self-sample counts, not period-weighted
percentages. Per-process library attribution is a diagnostic for these known
executables; it is not a general arbitrary-program process-tree classifier.
