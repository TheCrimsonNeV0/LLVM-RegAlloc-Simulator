# Reproducing Real-World and Hot-Function Experiments

Experiment 4 adds trusted C/C++ applications and a public LLVM test-suite pilot.
The LLVM 21.1.0 hybrid allocator remains unchanged from Experiment 2 (`c55ae94`).
Experiments 1–3 remain preserved. Source baseline is Experiment 3 publication
commit `9a9e0fd1be4237560175afe512db0a879f7e6eac`; work is on
`codex/llvm-realworld-hot-functions`. See [REPORT.md](REPORT.md) for measured
outcomes and precise untested features, and [EXTERNAL.md](EXTERNAL.md) for
optional profiling and future licensed-input requirements.

## Clean Linux checkout and dependencies

Supported execution/build environment: x86-64 Linux, Python >=3.12, CMake >=3.20,
Ninja, GCC/G++, lld, binutils, GNU time, curl, patch, Git, C/C++ development
headers/libraries. The default `x86-64-v3` target requires AVX2/BMI2/FMA support;
use a copied manifest's `target.cpu` for older hardware, identical for all policies.
Vectorization/inlining use normal `-O3` defaults. Upstream benchmark-specific
flags remain active. `perf` is optional and needs existing permissions.

```bash
sudo apt-get update
sudo apt-get install git build-essential cmake ninja-build lld curl patch binutils time python3 python3-venv

git clone --branch codex/llvm-realworld-hot-functions https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git
cd LLVM-RegAlloc-Simulator
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r native/experiments/llvm_realworld_benchmarks/requirements.txt

# Sequential stock build -> save stock tools -> unchanged checked hybrid patch
# -> build hybrid tools. Potentially hours and many GB; no benchmark runs yet.
python native/experiments/llvm_realworld_benchmarks/tools/run.py --fresh-stock --build-only --jobs 2

# Pinned official public suite, not a dependency for standalone smoke
python native/experiments/llvm_realworld_benchmarks/tools/run.py --fetch-only
python -B -m unittest discover -s native/experiments/llvm_realworld_benchmarks/tests -v
python native/experiments/llvm_realworld_benchmarks/tools/reference_examples.py
python native/experiments/llvm_realworld_benchmarks/tools/run.py --preset smoke
python native/experiments/llvm_realworld_benchmarks/tools/run.py --preset pilot --build-limit 60
```

Repository visibility/access permissions still apply to cloning. No credentials
are distributed. Commands run from the repository root. `--jobs` accepts 1 or 2
for LLVM building. The unchanged Experiment 3 sequential builder is reused, with
only its historical-preservation guard updated for the Experiment 4 directory.
Its ignored workspace remains `build/depth-width-llvm`. The stock source lists
and headers are restored from the checked archive before building stock; patch
and resulting allocator source hashes are checked. LLVM upstream commit is
`3623fe661ae35c6c80ac221f14d85be76aa870f1`; archive SHA-256 is
`fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f`.
Checked patch: `native/experiments/llvm_hybrid_search/llvm-21.1.0-hybrid.patch`
(SHA-256 `1dca0de56423c6f767983beb5b412d1814ca934b2dc4c975042d5e722f8bc496`).

Existing hash-verified Experiment 2/3 compilers are an optional local optimization;
a fresh user must build them. No prebuilt compiler is shipped. The measured
session reused those compilers; a new full LLVM build and a second-machine build
were **not** performed. The fresh builder is shared tested code, but its new thin
wrapper has only structural/unit validation here. LLVM's pinned
`llvm/utils/lit/lit.py` is invoked directly; **do not install `lit==21.1.0` from
PyPI**, where that version is unavailable. No home-directory cache is required.

## Workload matrix and commands

`manifests/applications.json` schema version 1 selects workloads and fixed inputs
before inspecting performance. Public suite pin:
`llvmorg-21.1.0` / `2834619c5f535a36498daffc470cf3f4ae12a4f9`.
`--fetch-only` shallow-clones the official repository into ignored
`build/realworld-test-suite`, checks its revision and rejects modified tracked
sources. It is about 2.4 GB. No public suite sources/inputs are vendored here;
source/input SHA-256 inventories accompany results.

| Preset | Workloads | Policies | Build samples | Runtime samples | Warmups |
|---|---|---|---:|---:|---:|
| smoke | Multi-file C and existing-CMake C++ examples | Greedy, Max d1/w2 | 1 | 2 | 2 |
| pilot | Olden mst, BitBench uuencode, C++ stepanov_v1p2 | All four below | 2 | 6 | 2 |
| full | Pilot plus basicmath, siod, minisat, sgefa, AMGmk | All four | 5 | 12 | 2 |

Policies: stock Greedy; forced Conflict/Max d1/w2/q2; forced Conflict/Max d2/w3/q2;
forced Conflict/Sum d2/w3/q2. Forced search has finite depth/beam/quiescence and no
logical-work fallback. No allocator logic is modified or silently replaced.
Telemetry guards reject missing allocator invocation, Greedy fallback, enabled
logical budgets, or incomplete searches. All-decision modes are outside this
predefined real-world study.

```bash
# Inspect matrix without compiling (suite must be obtained for suite presets)
python native/experiments/llvm_realworld_benchmarks/tools/run.py --preset full --dry-run
# Compilation, verifier, output, and coverage preflight only
python native/experiments/llvm_realworld_benchmarks/tools/run.py --preset pilot --preflight-only
# Subset / operational limits / available CPU selection
python native/experiments/llvm_realworld_benchmarks/tools/run.py --preset pilot --workloads llvm_mst,llvm_uuencode --policies greedy,conflict_max_d1_w2 --cpu auto --build-limit 180 --no-profile
# Larger planned study: review cost first; not yet a completed published full run
python native/experiments/llvm_realworld_benchmarks/tools/run.py --preset full --build-limit 180
```

Default build-process limit is 180 seconds, configurable; the measured pilot used
60. Runtime/correctness limits belong to each workload (public default 60 s).
Whole build process groups, including compiler descendants, are killed on a
limit. Timeout observations retain observed wall duration and partial telemetry,
but are not accepted as performance samples. Failures, crashes, verifier/output
mismatches, missing dependencies, missing allocator invocation, unsupported or
disabled entries remain explicit in `models.json` and summaries.

`--cpu auto` chooses the first permitted affinity-mask CPU, never assumes CPU 0.
Only one sequential Ninja application build or runtime is timed at once. No
incremental object reuse: every build observation cleans its graph. Suite helper
tools are rebuilt using stock outside the timer and excluded from coverage.
CMake configure/helper time is recorded separately or left untimed; measured
build wall includes application compilation/linking and launcher overhead.
The upstream suite retains parent CMake settings by configuring MultiSource and
SingleSource, but builds/runs **only the manifest target**. Full-suite support is
not claimed. `SMALL_PROBLEM_SIZE=ON`, `TEST_SUITE_RUN_TYPE=ref`; some small inputs
are short enough to be timer-noise dominated. No input is retuned after results.

Each case passes machine/regalloc verifiers and speculative-state checks before
measurement. Every execution, including recorded samples, is output-verified.
Final measured executable code must equal its verifier-build code. Inputs use
upstream reference/tolerance/hash checks; examples use independently generated
integer outputs (`reference_examples.py`, seed 7331). Runtime rounds and clean
build rounds are separately randomized/interleaved with seed 421611. Two warmups
are excluded; sample indices pair configurations within rounds.

Standalone wall time includes process/loader startup and output capture, measured
around executable launch. Public suite time is the sum of upstream `timeit`
**real** fields (four-decimal-second resolution), excluding lit launch and output
verification. Upstream lit `exec_time` is user CPU time and is retained separately.
Do not combine these unlike workload categories into a single speedup aggregate.

## Saved-data analysis, outputs, and figures

```bash
python native/experiments/llvm_realworld_benchmarks/tools/run.py --analyze-only native/experiments/llvm_realworld_benchmarks/runs/pilot_1795302207480760156
python native/experiments/llvm_realworld_benchmarks/tools/run.py --analyze-only native/experiments/llvm_realworld_benchmarks/runs/smoke_1795302052618943405
```

Analysis requires only tracked files and plotting dependencies, **no LLVM build,
public-suite checkout, perf permissions or executable**. JSONL observations,
configuration/environment/tool hashes, compiler commands/stats, per-function
telemetry, output-verification results, disassembly and symbol/code hashes are
committed under `runs/`. Binary/build trees remain ignored. `runner-source/`
captures the script versions actually used; analysis uses current `tools/`.
Paths in committed observations use `${CHECKOUT}` as metadata, not an executable
path. `smoke-run.json` and `pilot-run.json` identify latest completed runs.

`analysis/summary.csv` and `.json` include n/mean/median/SD/IQR/min/max,
paired mean differences and percentile bootstrap intervals (10,000 draws),
RA/search times, code sizes and telemetry. `analysis/TABLES.md` lists every case;
`geomeans.json` lists the exact complete public subset and exclusions. Figures
`comparison.{png,svg}` and `search-overhead.{png,svg}` are generated from raw data.
Square tradeoff markers mean identical whole-executable instruction-section
bytes; timing changes then cannot be attributed to allocator code quality.
Function comparisons also retain exact symbol bytes; different relocation/layout
bytes need not mean a different allocation. Final spill annotations come from
native allocator counters, not classifying every load/store as a spill.

Pilot/smoke results are exploratory and underpowered. Paired-round bootstrap
intervals are mean based, unadjusted for multiple comparisons and subject to
within-session system drift. Full-program seconds are never converted to
per-function execution time. Break-even counts require >=12 pairs, a 99% interval
entirely favoring chess, different code and runtime >=50 ms; no pilot break-even
claim. Figures retain regressions; invalid/incomplete cases remain in tables.
Reproducibility means correct outputs and comparable within-machine relative
measurements, not identical absolute timing. Frequency/governor, hardware,
allocator source/tool hashes and compiler instrumentation are recorded; no
clock/security setting is modified. Instrumentation overhead has not been
isolated from clean compilation overhead.

## Register a trusted C/C++ application

Copy the manifest, retain its schema/target/preset fields, and add a workload:

```json
{
  "id":"my_application", "category":"application", "kind":"sources",
  "root":"/approved/application", "language":"c++",
  "sources":["main.cpp","solver.cpp"], "include_dirs":["include"],
  "libraries":["m"], "compiler_flags":["-std=c++17"], "linker_flags":[],
  "presets":["smoke","pilot","full"],
  "runtime":{"args":["fixed-input.txt"], "env":{}, "stdin":null,
    "inputs":[{"path":"fixed-input.txt","sha256":"REPLACE_WITH_REAL_SHA256"}],
    "timeout":60,"correctness_timeout":60,
    "verification":{"kind":"stdout_file","path":"expected.txt"}}
}
```

```bash
python native/experiments/llvm_realworld_benchmarks/tools/run.py --manifest /path/to/my-manifest.json --trust-root /approved/application --preset smoke
```

Paths resolve from workload root; manifest `root` resolves from the manifest.
Single/multi-file sources and existing CMake projects are supported. For
`kind:"cmake"`, specify existing `target`, build-relative `executable`, optional
`cmake_args` arrays; manifest include/compiler/link/library options apply to that
selected target after project configuration. Complex CMake projects with custom
compiler invocations may bypass CMake launchers and are not validated; inspect
coverage and commands. LTO/custom build systems/cross compilation are untested.
Verification kinds: exact `stdout_file`, `stdout_sha256`, or
`reference_executable` with optional reference SHA-256; matching exit codes and
stdout are required. Text stdin is supported; binary stdin/output comparison is
not a general binary-stream interface. Expected files and referenced datasets
must exist; configured input SHA-256 checks are mandatory.

Arguments/options/environment use structured arrays/maps, never manifest shell
commands. Existing CMake code and programs themselves execute native code and
must be reviewed/trusted within the explicitly designated `--trust-root`.
This is **not** an OS security sandbox; do not run untrusted submissions. New
sources can be registered without editing the runner, but applications requiring
interactive I/O, nondeterministic output or elaborate runtime fixtures need an
additional tested verification adapter.

## Validation commands

```bash
python -B -m unittest discover -s tests -v
python -B -m unittest discover -s native/experiments/llvm_depth_width_ablation/tests -v
python -B -m unittest discover -s native/experiments/llvm_realworld_benchmarks/tests -v
cmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
cmake -S native/hybrid -B build/hybrid-core -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/hybrid-core -j2
ctest --test-dir build/hybrid-core --output-on-failure
```

Actual executed gates, clean-checkout audit scope and unrun larger experiments
are listed in REPORT.md. Run heavy builds/tests before benchmarking, not during
timed rounds. Future SPEC/IR/MIR adapters and function-specific drivers are
outlined in EXTERNAL.md; they are not claimed implemented.
