# Chess-Inspired Register Allocation: Simulator and LLVM Experiments

This research project tests bounded chess-inspired allocation decisions against
**real LLVM Greedy**, using LLVM 21.1.0 on x86-64 Linux. It also preserves the
original Python simulator and its LLVM-inspired simulated baseline. Simulator
cost units are not machine-code runtime or real compilation measurements.

The native hybrid delegates legality, live-range splitting, spilling and
rewriting to LLVM while chess selects allocation actions. Experiment 3 varies
finite search depth/beam width without changing allocator equations or semantics.
Its results are exploratory, from one host/session, with all unfavorable outcomes
retained. Deeper/wider search does not consistently improve executable runtime.

![Compilation–execution tradeoff](native/experiments/llvm_depth_width_ablation/publication/figures/A_compilation_runtime_tradeoff.png)

## Experiment history and repository structure

| Component | Description | Documentation |
|---|---|---|
| Python simulator | Historical conceptual model; no native machine-code rewriting | [Complete simulator reference](docs/PYTHON_SIMULATOR.md) |
| Native core | C++ simulator port and historical differential/candidate tests | [Native README](native/README.md) |
| Experiment 1 | Target-aware whole-function LLVM allocator; limitations/fallbacks retained | [Report](native/experiments/llvm_auto_registers/REPORT.md) |
| Experiment 2 | Chess inside LLVM Greedy's native allocation lifecycle; Budgeted vs Forced | [Report](native/experiments/llvm_hybrid_search/REPORT.md), [architecture](native/experiments/llvm_hybrid_search/ARCHITECTURE.md) |
| Experiment 3 | Forced Conflict/Sum and Conflict/Max, depths 1/2/3, widths 1/2/3/5, q=2 | [Report](native/experiments/llvm_depth_width_ablation/REPORT.md), [reproduction guide](native/experiments/llvm_depth_width_ablation/README.md) |
| Experiment 4 | Trusted standalone C/C++, pinned public LLVM test-suite pilot, optional baseline profiling | [Report](native/experiments/llvm_realworld_benchmarks/REPORT.md), [clean-clone reproduction](native/experiments/llvm_realworld_benchmarks/README.md), [external-input limitations](native/experiments/llvm_realworld_benchmarks/EXTERNAL.md) |

`native/hybrid/` contains the hybrid search policy and standalone C++ tests.
`native/experiments/llvm_hybrid_search/llvm-21.1.0-hybrid.patch` is the preserved
checked LLVM patch. Experiment 3's `tools/`, `study.json`, `datasets/`, and
`publication/` hold orchestration, the configurable matrix, immutable portable
observations, and publication figures. `build/` and virtual environments are
ignored: no LLVM build tree or prebuilt compiler is distributed in Git.

Experiment 4 lives on `codex/llvm-realworld-hot-functions`. Its three public pilot
benchmarks passed all twelve allocator configurations. Six runtime rounds are
exploratory; two inputs run for only milliseconds, and this pilot does not
establish a real-application speedup. Raw observations and regenerable figures
are tracked. Hot-function profiling is unavailable on the measured host because
perf access is denied. The Experiment 4 guide provides its own build/smoke/pilot
commands; the commands below continue to describe the preserved Experiment 3.

## Clone and install dependencies

The native workflow supports x86-64 Linux, Python >=3.12 and CMake >=3.20.
Default target `x86-64-v3` needs compatible AVX2/BMI2/FMA hardware. For older
x86-64 machines, use a copied manifest with a supported `target.cpu`, identical
for Greedy and chess; code hashes can then differ from the published controls.
The Python simulator alone needs Python >=3.10 and no third-party packages.

For Ubuntu/Debian with Python >=3.12 available:

```bash
sudo apt-get update
sudo apt-get install git build-essential cmake ninja-build lld curl patch binutils time python3 python3-venv

git clone --branch codex/chess-depth-width-ablation https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git
cd LLVM-RegAlloc-Simulator
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r native/experiments/llvm_depth_width_ablation/requirements.txt
```

A private repository requires collaborator access. If HTTPS authentication is
needed, use SSH, a suitable Git credential manager, or GitHub CLI browser sign-in;
GitHub account passwords cannot authenticate Git pushes. For example, install
`gh`, run `gh auth login --hostname github.com --git-protocol https --web`, then
`gh auth setup-git`. Follow the [official authentication instructions](https://cli.github.com/manual/gh_auth_login).
No credentials belong in source files, result archives or Git remote URLs.

Plotting uses Matplotlib 3.10.8; the detailed guide includes a tested transitive
lock file. Plotting dependencies are unnecessary for standalone Python/C++ policy
tests. Tool/dependency checks print actionable errors before measurement.

## Regenerate published figures without LLVM or benchmarks

All necessary data are tracked in Git; no external results download or original
home directory is required. The portable dataset preserves **75 cases, 375
compilation observations, 900 runtime observations and 150 warmups**, including
round IDs, checksums, outcomes, scalar telemetry, and code hashes.

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/publication_data.py
python3 native/experiments/llvm_depth_width_ablation/tools/publication_figures.py
```

The first command verifies immutable input SHA-256 checksums. The second derives
statistics/uncertainty from observations and writes PNG, vector PDF and SVG to
`native/experiments/llvm_depth_width_ablation/publication/figures/`:

- **A**: six-panel compilation-cost/runtime-improvement comparison, paired mean
  intervals, original controls and empirical Pareto points.
- **B**: absolute compilation/runtime comparison, one figure per workload.
- **C**: matched runtime-improvement/compilation-overhead heatmaps, six pairs.
- **D**: compact Greedy/control/exploratory-best comparisons, one per workload.

`points.csv`, `pareto.csv`, `selected.csv`, and `MANIFEST.json` record every point,
selection, method and input/source hash. See the [figure captions](native/experiments/llvm_depth_width_ablation/publication/README.md).
The [immutable dataset](native/experiments/llvm_depth_width_ablation/datasets/exp3-full-v1/README.md)
explains projection and verification. Original tracked raw sessions and complete
numerical results remain unchanged. A summary CSV alone is not the dataset.

The existing full-session analysis interface also works without LLVM:

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/runs/full_1795272226374717872
```

It regenerates legacy tables/plots plus publication plots under that session's
`figures/publication/`. It changes only derived outputs, not recorded observations.

## Build pinned stock and hybrid LLVM

No local cache is assumed. The command downloads the official LLVM 21.1.0 archive,
checks its pinned SHA-256, builds stock and copies its tools, applies/verifies the
preserved patch, then builds the hybrid compiler sequentially:

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --fresh-stock --build-only --jobs 2
```

LLVM commit: `3623fe661ae35c6c80ac221f14d85be76aa870f1`.
Archive SHA-256: `fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f`.
The Release/assertions/X86/Clang CMake/Ninja configuration and source/tool hashes
are saved under `build/depth-width-llvm/`. Allow hours, many GB of disk and several
GB of RAM. `--jobs 1` reduces memory pressure. Do not time benchmarks during a
build or another heavy job. The detailed guide documents flags and safeguards.

## Correctness and new measurements

Run these commands from the repository root after activating the environment:

```bash
python3 -B -m unittest discover -s tests -v
python3 -B -m unittest discover -s native/experiments/llvm_depth_width_ablation/tests -v
cmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
cmake -S native/hybrid -B build/hybrid-core -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/hybrid-core -j2
ctest --test-dir build/hybrid-core --output-on-failure

python3 native/experiments/llvm_depth_width_ablation/tools/run.py --preset smoke
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --preset pilot
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --preset full
```

Every benchmark run verifies outputs/checksums and LLVM machine allocation before
expensive timing. Smoke tests one control and Greedy; pilot tests the whole matrix
with reduced repetitions; full records five compilation and twelve runtime samples
with two warmups. `--cpu auto` chooses an allowed CPU; `--cpu N` validates a choice.
`--process-limit 180` is the initial per-command limit; timeouts remain failures,
not timing samples. Runs get unique directories, preserving previous data.
Use `--manifest PATH` to change the matrix without editing the allocator.

Use a full Git clone for the historical native provenance tests: two groups call
`git show` on the frozen Python revision. A source ZIP/Git archive is sufficient
for saved-data analysis and figures, but lacks that history. Do not substitute a
shallow clone or remove these checks to make them pass.

Expected outputs: `configuration.json`, `models.json`, `preflight.jsonl`,
`compilation.jsonl`, `runtime.jsonl`, environment/condition metadata, assembly,
LLVM statistics, completion status, and derived CSV/JSON/tables/figures inside
`native/experiments/llvm_depth_width_ablation/runs/PRESET_TIMESTAMP/`.
Intermediate binaries/traces stay under ignored `build/`. The detailed guide
shows saved-data audits, report regeneration and preflight-reuse options.

## Interpretation, reproducibility and limits

Compilation is a one-time whole-translation-unit cost; execution values are
nanoseconds per amortized kernel call, including harness call/loop overhead.
They are different quantities, not interchangeable percentages. Positive runtime
improvement in the new figures means `100 × (1 − chess mean / Greedy mean)`.
The original numerical tables retain their documented runtime-difference sign.

Comparisons use same-session Greedy and identical target/resources/input flags.
Bootstrapped mean intervals are descriptive, not multiplicity corrected. Empirical
Pareto points use observed means, not statistical dominance. Exploratory best cells
were selected on these data; neither selection nor small timing differences in
byte-identical code establish an independently confirmed improvement.

The published session used an Intel i5-13500HX, powersave governor and enabled
turbo. Affinity/sequential execution do not fix thermals, SMT activity or OS load.
Reproduction means correct outputs and comparable **within-machine relative**
performance, not identical absolute times across machines. A complete new LLVM
build and second-machine benchmark replication were not performed for the figure
update; clean-archive analysis validation is documented separately.

The three pressure kernels are a small scalar workload family. General LLVM
production coverage and arbitrary C/C++ application benchmarking are not claimed.
The manifest reserves source/language/flags, arguments, stdin, expected output or
reference executable, and repetition procedure. Current runtime support requires
the documented single-C-kernel contract; only minimal standalone C/C++ compiler
smoke tests are available. The detailed guide describes the next extension.

Historical provenance includes collector paths/host identifiers, retained to
preserve original experiments and Git history. New portable figure inputs contain
neither. No public release asset, compiler binary, credential or visibility change
is required for reproduction.
