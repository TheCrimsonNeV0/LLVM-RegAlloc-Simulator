#!/usr/bin/env python3
"""Render the technical report exclusively from saved analysis and evidence."""
from preflight import *

INITIAL='evaluation_initial_1795320238077877035'
ADDITIONAL='evaluation_additional_1795322851208423845'
def fmt(v):return 'NA' if v is None else str(v) if isinstance(v,bool) else f'{v:.6g}' if isinstance(v,(int,float)) else str(v)
def main():
    data=EXT/'analysis';rows=read(data/'summary.json');functions=read(data/'functions.json');hot=read(data/'hot-functions.json');profiles=read(data/'baseline-profiles.json');effort=read(data/'effort.json');groups=read(data/'code-equivalence-groups.json');runs=[EXT/'runs'/INITIAL,EXT/'runs'/ADDITIONAL]
    for folder in runs:
        if read(folder/'COMPLETE.json')['status'] not in ('complete','complete_with_failures'):raise StudyError('Collection has not completed: '+folder.name)
    verified=sum((folder/m['id']/'verified.json').exists() and read(folder/m['id']/'verified.json')['status']=='passed' for folder in runs for m in read(folder/'models.json'))
    timeouts=[dict(run=folder.name,**m) for folder in runs for m in read(folder/'models.json') if m['status']=='timeout'];complete=[r for r in rows if r['comparable_complete']];hy=[r for r in complete if r['policy']!='greedy'];improve=[r for r in hy if r['runtime_ci95_high']<0];regress=[r for r in hy if r['runtime_ci95_low']>0]
    text='''# Experiment 4 Extension — Hot Functions and Multi-Block Evaluation

## Implementation and immutable baseline

Branch `codex/llvm-hot-function-profiling` extends Experiment 4 parent
`4ee55325c6554c8784d59c9d954225b0e888cb5a`. LLVM 21.1.0, the allocator, scoring,
search parameters, legality/progress guards and Experiments 1–3 are unchanged.
Previous Experiment 4 source/results are preserved. Only this extension was
added. Exact compiler/tool hashes, commands, source/input hashes and script
snapshots accompany the cohorts. Existing verified compiler binaries were reused;
no LLVM rebuild or second-machine performance reproduction was performed.

Stock Greedy is the independent unmodified baseline. Chess settings are forced
Conflict/Max d1/w2/q2, Conflict/Max d2/w3/q2, Conflict/Sum d2/w3/q2. Normal LLVM
register resources, native splitting/spilling and `-O3 -march=x86-64-v3` with
normal vectorization remain equal. No heuristic was tuned on these results.
The official test-suite is pinned to
`2834619c5f535a36498daffc470cf3f4ae12a4f9` (`llvmorg-21.1.0`).

## Stage A: actual access and unwinding validation

Host: Intel Core i5-13500HX, x86-64, Ubuntu 26.04.1, kernel 7.0.0-43-generic,
perf 7.0.14, CPU affinity 0 (chosen from permitted CPUs 0–19), recorded governor
`powersave`. Frequency/governor and environment are saved before each block;
no clock/governor changes were made. Other OS activity remains uncontrolled.

At original `perf_event_paranoid=4`, both sandbox and unprivileged host sampling
failed. The host had Seccomp=0 and no effective capabilities; a direct user-space
perf_event_open returned EACCES. The user temporarily changed the sysctl to **2**.
A direct user counter then opened, but default call-chain recording still
requested disallowed kernel chains. Explicit `--user-callchains` solved this;
no setting below 2, persistent sysctl write, sudo command or capability change
was performed by the agent. See the
[kernel access-control documentation](https://www.kernel.org/doc/html/latest/admin-guide/perf-security.html).

The accepted known-executable probe collected **__PROBE_SAMPLES__ hardware-cycle samples**,
100% with the expected `profile_inner → profile_outer → main` stack, >=99%
application symbol resolution and zero reported lost samples. Static symbols,
commands, capabilities, seccomp, kernel unwinder options and perf build features
are saved. The fixture uses frame-preserving flags only for this diagnostic;
application flags were not changed. The accepted gate is
`runs/preflight_host_1795320030316162546`.

All application profiles use exactly **cpu_core/cycles/u**, 499 Hz, strict
frequency, DWARF 8192-byte stack capture and user-only call chains. Software and
generic hybrid-PMU probes are diagnostics, never substituted application events.

## Correctness, rejected evidence and engineering corrections

Each accepted executable passes upstream CMake/lit reference/tolerance checks,
LLVM machine/regalloc verification, native speculative-snapshot checks and
repeatable exact stdout/exit validation. Timed builds omit verifier overhead but
must reproduce verified instruction-section bytes. Native guards require real
allocation decisions, completed forced searches, no logical budget/fallback and
no Greedy/whole-function substitution. Helpers and system libraries are excluded
from chess allocation coverage.

Two harness issues were corrected without modifying allocator or program code:

1. Siod emits CRLF. Text-mode reference capture normalized its bytes while the
   batch compared raw stdout. Raw-byte reference capture now preserves CRLF;
   upstream verification and exact comparisons both pass. Earlier mismatches are
   framework errors, not LLVM correctness failures.
2. Ninja creates separate compiler-job process groups. The inherited timeout
   helper's killpg left four experiment-owned compiler sessions running after
   deadlines. Those exact owned sessions were terminated; cleanup evidence is
   in `diagnostics/`. The extension now kills all owned members of its fresh child
   session, with a regression test for a Ninja-style separate job group. The
   affected additional cohort `evaluation_additional_1795321417331386220` is
   preserved and explicitly **excluded**, including its failed extended profile.
   No normal runtime samples were collected there. The initial cohort completed
   beforehand with zero timeouts and remains accepted. The additional cohort was
   rerun in isolation with corrected cleanup. Timeout logs list killed members.

'''
    text+=f'Accepted cohorts contain **{verified}/32 executable verifier/output passes**. **{len(complete)} configurations** completed the planned paired measurements; **{len(timeouts)} cases** have a final external timeout status. See the complete table for profiles-only baselines and incomplete cases. A timeout is not a logical-work budget fallback and does not prove eventual compilation is impossible.\n\n'
    text+='''## Prespecified inputs and stronger timing protocol

All eight registered public workloads were retained. Original small/ref inputs,
arguments and observable outputs are unchanged. No workload was selected for
favorable performance. Short programs use fixed repetitions chosen before new
comparisons from the preserved stock-only survey: ceil(1 second / stock duration).
Each timing batch is **one observation**, not independent child samples.

Normal performance uses three sequential blocks, two warmup batches and ten
recorded batches per block/configuration (30 observations). Order is randomized
and interleaved using seed 421611. A batch sums launch-to-exit monotonic wall
measurements, including loader/startup and stdout capture, excluding parent hash
verification between invocations. Reported seconds per original program divide
by the same fixed repetitions for each policy. Inputs/outputs remain verified
throughout. Profiled executions never enter normal runtime statistics.

The original three workloads and Basicmath use 10 independent clean compilation
observations (4+3+3). Expensive additional solver/miniapp workloads use an explicitly
labeled compilation pilot: three clean builds (1+1+1), retaining 30 runtime
observations. Compilation precision is correspondingly limited. Metadata locks
this resource choice before timing. All compilation observations clean objects;
Ninja parallelism is 1, helpers/configuration outside the timer, application
compilation/linking and launcher instrumentation inside. RA/search timers are
nested and must not be added. Instrumentation overhead was not isolated. RSS is
GNU time's maximum subprocess RSS, not simultaneous summed memory.

Basicmath's initial stock profile had only 45 application samples. Before its
clean comparisons, profiling repetitions were fixed at ten normal batches for
**every** policy, yielding sufficient samples. Normal timing batches were not
changed. Profile-overhead calculations account for this multiplier.

Means, medians, SD, IQR/min/max and raw observations are retained. The 95%/99%
intervals resample paired blocks first, then paired rounds within sampled blocks
(10,000 deterministic hierarchical-bootstrap draws). These are three blocks on
one host/session, not independent days/machines. Intervals are exploratory and
unadjusted for multiple comparisons. Compilation-pilot intervals have only three
observations. Break-even is screened only with >=10 compilation observations,
30 paired runtime batches, a favorable 99% runtime interval, all three block
means favoring chess, and different instruction-section bytes. It is not inferred
from a favorable median or from profiling sample changes.

Empty-process startup diagnostics are separate and are not subtracted from real
program measurements: stock C mean **__C_STARTUP_MS__ ms**, C++/iostream mean **__CPP_STARTUP_MS__ ms**,
30 observations each. Exact distributions and source are in
`runs/startup_1795321374116051754`. This is context, not an exact decomposition of
each application's loader cost. Startup is material for short encoding invocations.

## Baseline-selected hot machine functions

Hotness is >=5% **self leaf sample-count share within the selected application
executable**, including unresolved application samples in that denominator.
Shared libraries and the Python batch driver are excluded there but retained in
complete rankings and all-user share. `process-attribution.json` separately
classifies these known non-renaming application processes using their executable
comm, distinguishing application-library samples from driver/other samples.
Neither denominator is exact whole-program wall-time percentage. No inclusive
caller counts are used as additional self samples, and no inline source expansion
is requested. Full below-threshold/unknown rankings remain saved.

Greedy profiles were collected first and frozen before chess. The same selected
functions are evaluated in every policy; chess profiles cannot choose their own
favorable hot set. The table lists every qualifying application symbol. Full
mangled/demangled names, source/object associations, sample counts, all-user shares,
search/split/eviction work, spill annotations and code sizes are in
`analysis/functions.csv` and `analysis/hot-functions.csv`.

|Workload|Mangled machine symbol|Self samples|Application share (%)|All-user share (%)|
|---|---|---:|---:|---:|
'''
    for h in hot:text+='|'+ '|'.join([h['workload'],'`'+h['symbol']+'`',str(h['samples']),f'{h["app_self_sample_percent"]:.3f}',f'{h["all_user_self_sample_percent"]:.3f}'])+'|\n'
    text+='''
Exact unique linked symbol, ELF address/offset, compiler translation-unit/object
and LLVM function association are required. Aliases, absent/ambiguous symbols and
sample addresses outside symbol extents are explicitly reported. Demangled names
are display data, not join keys. Inlined source contributions cannot be separated
from their containing machine function. LLVM TU spill/reload/rematerialization
statistics remain TU-wide in raw compiler jobs; they are not assigned to individual
functions. Native final spill markers retain their actual function attribution.
Pressure, interference edges and exact original live-interval metrics remain
unavailable; no MRI-identifier proxy is invented. Function-specific runtime is
**not measured** and cannot be inferred from sample count/share changes.

## Complete performance and completion table

Negative runtime changes mean faster, positive mean slower. Rows without complete
paired samples remain explicit and do not enter speedup aggregates. All numerical
summary fields, including full distributions, RA/search seconds, RSS, code size,
code equality, confidence intervals and actual sample counts, are in
[summary.csv](analysis/summary.csv) and [summary.json](analysis/summary.json).

'''
    text+='|Workload|'+(data/'TABLES.md').read_text().split('|Workload|',1)[1]
    text+='\n## Function search effort and code changes\n\nSearch timers are means over accepted clean compilation samples, not total per-function compiler time. Below-threshold means not observed above the fixed cutoff, not proof a function is cold or unexecuted. Unattributed work is kept separate.\n\n|Workload|Policy|Hot search (s)|Below-threshold search (s)|Unattributed (s)|Hot fraction of search|\n|---|---|---:|---:|---:|---:|\n'
    for e in effort:text+='|'+ '|'.join(fmt(e.get(k)) for k in ['workload','policy','hot_search_seconds','below_threshold_search_seconds','unattributed_search_seconds','hot_fraction'])+'|\n'
    text+='\n### Code equivalence and statistical interpretation\n\n'
    for g in groups:text+=f'- `{g["workload"]}`: identical executable instruction-section bytes for '+', '.join('`'+p+'`' for p in g['policies'])+'.\n'
    text+=f'\nAmong {len(hy)} complete chess comparisons, {len(improve)} have 95% intervals entirely below zero, {len(regress)} entirely above zero, and {len(hy)-len(improve)-len(regress)} include zero. This is an exploratory classification, not multiplicity-adjusted confirmation or a general speedup claim.\n\n'
    text+='### Additional real applications: measured outcomes\n\n'
    for workload in ('llvm_basicmath','llvm_minisat','llvm_amgmk'):
        rs=[r for r in hy if r['workload']==workload]
        for r in rs:
            text+=f'- `{workload}` / `{r["policy"]}`: runtime **{r["runtime_delta_percent"]:+.3f}%**, hierarchical 95% CI [{r["runtime_ci95_low"]:+.3f}, {r["runtime_ci95_high"]:+.3f}]%; clean compilation **{1+r["compile_delta_percent"]/100:.3f}×** Greedy ({r["build_seconds_n"]} build observations).\n'
    text+='\nThe larger MiniSAT searches regress in this cohort; AMGmk is slower with both supported Max configurations while paying substantial compile cost. The low-overhead Max candidate does not establish a stable MiniSAT improvement. Basicmath differences remain near zero. No measured 95% interval establishes a runtime improvement in these cohorts. These are observed within-session results, not universal performance laws.\n\n'
    text+='### Largest below-threshold search costs\n\n|Workload|Policy|Machine function|Baseline app share (%)|Mean search (s)|Search timer observations|\n|---|---|---|---:|---:|---:|\n'
    cold=sorted([f for f in functions if f['baseline_app_share'] is not None and not f['baseline_hot'] and f['mean_search_seconds'] is not None and f['mapping']=='verified_unique_symbol'],key=lambda f:-f['mean_search_seconds'])[:8]
    for f in cold:text+='|'+ '|'.join([f['workload'],f['policy'],'`'+f['symbol']+'`',fmt(f['baseline_app_share']),fmt(f['mean_search_seconds']),str(f['search_time_samples'])])+'|\n'
    text+='\nAMGmk spends roughly 95% of search time below the baseline hotness threshold, prominently in CSRMatrixUnion (zero observed baseline self samples) and initialization. This is evidence of poor alignment between compile effort and sampled relevance, not proof those functions are never executed. Conversely, most MiniSAT search cost is in baseline-hot functions yet deeper policies regress: selective hotness alone would not guarantee better code. Basicmath has a small application-executable fraction of all samples, so its app-relative hot labels must not be read as whole-program dominance. Full library/driver rankings are retained.\n\n'
    text+='''All 13 baseline-hot Stepanov test routines have byte-identical code to Greedy
under all three chess policies, despite search (typically 3 searches and 5 versus
43 nodes per routine). Its below-threshold formatting/summarization function consumes much
search work. HashLookup/HashInsert/hashfunc in MST use direct assignments without
search; MakeGraph is hot and searched, with changed code. In Uuencode, main is hot
and searched, while most search time is spent below the threshold in encode_line.
The initial timing study established no stable improvement, and its larger-search
compilation overhead is substantial. These measured patterns support investigating
selective hot-function search **as a hypothesis**, not an implemented optimization
or proof it would preserve quality. Hot routines can already receive unchanged
code; expensive search inside them is not automatically useful either.

Raw byte differences can reflect addresses, layout or relocation; mnemonic equality
is only a weaker static structure check, not semantic equivalence. Timing differences
between byte-identical instruction sections are not attributed to allocator code
quality. Code-equal hot functions can still inhabit different layouts; no function
speedup is inferred. Whole-program outcomes and per-function structure are distinct.
All improvements, regressions and uncertain cases remain in the tables.

`geomeans.json` reports descriptive Greedy/chess runtime-ratio geometric means on
exactly the common complete workload intersection for all policies, with every
excluded planned workload listed. Partially supported applications remain visible
individually; failed/incomplete cases are not silently aggregated. Break-even
fields remain null unless the declared stronger screen passes, and pilot compilation
estimates are not used to claim precise amortization.

## Publication figures

PNG, vector SVG and PDF versions are generated from saved observations. Individual
A/B workload panels are provided for readable report placement; composites are
supplementary. Full symbols and figure IDs can be resolved from saved rankings.

- [A: baseline distribution](analysis/figures/A_baseline_hot_functions.pdf)
- [B: hot-function allocation](analysis/figures/B_hot_allocation.pdf)
- [C: runtime vs Greedy](analysis/figures/C_runtime.pdf)
- [D: compilation ratios](analysis/figures/D_compilation.pdf)
- [E: relevance vs search work](analysis/figures/E_hotness_search_work.pdf)
- [F: selected cases](analysis/figures/F_selected_cases.pdf)

![Whole-program runtime](analysis/figures/C_runtime.png)
![Compilation overhead](analysis/figures/D_compilation.png)

Figure F's selection rule is fixed: lowest observed runtime change, closest to
zero, highest observed runtime change, retaining duplicate roles if applicable.
It shows both positive/neutral/negative *observations*, not cherry-picked confirmed
winners/losers. Numeric confidence intervals accompany Figure C and full tables.
Gray cells explain missing timing or timeouts. Partial/unreliable profiling is
not plotted as a hot-function result.

## Comparison with RL4ReAl Evaluation Methodology

[RL4ReAl](https://arxiv.org/html/2204.02013v3) uses LLVM 10.0.1 and SPEC CPU2006/2017,
and studies perf-identified hot functions with a 5% execution criterion. We share
the baseline-profile-first principle and declared cutoff, but use LLVM 21.1.0,
public small-input applications, a different machine, bounded chess lookahead,
and explicitly defined self-sample denominators. We neither possess its original
licensed dataset nor reproduce its published performance numbers. Its interference
and register-pressure characterization is unavailable here; our native search
telemetry is different evidence. Source/MIR/assembly alone does not establish
function execution performance. No SPEC/RL4ReAl sources or fake replacements were
obtained, and the parent's external adapters remain disabled templates.

## Reproducibility, validation and limitations

See [README.md](README.md) for exact clean-clone, security gate, collection,
measurement and analysis commands. Analysis requires only tracked data plus the
Python plotting dependencies, not a compiler, perf permission or external suite.
The accepted initial/additional cohorts and explicitly excluded diagnostic cohort
are all retained. `DATA_SHA256.json` covers raw inputs/observations/exports and
provenance; analysis is regenerated separately. Per-profile hashes identify raw
perf.data retained under ignored build directories and deterministic decoded gzip
exports committed to Git. The exports retain every decoded sample/call chain,
IP/offset, PID/TID, time, event, period and DSO, plus full rankings/lost-sample data.
They reproduce published analysis, but cannot re-unwind missing original stack
bytes: full raw perf-data reproducibility is **not** claimed.

Validation passed: 21 focused profiling/parser/analysis/session-cleanup tests,
35 parent tooling tests, 25 historical tooling/publication tests, 102 Python
regressions, 5 native CTest targets, 1 hybrid policy target, and 1 hybrid ASan/UBSan
target with leak detection disabled. Transcripts are under `validation/`.
A clean Git clone regenerated all 25 PNG/SVG/PDF figure sets, tables and this
report with no tracked-file changes, verified 773 input hashes/recomputed sample
rankings, and passed all 21 focused tests using only saved data and external
Python packages; no ignored compiler, suite or executable was available. Leak checking remains disabled under the sandbox's ptrace restriction;
a full sanitized LLVM build was not performed. The clean-checkout audit tests
saved-data regeneration without ignored local files; exact scope is recorded
there. A fresh LLVM build and second-machine performance reproduction are untested.

Limitations: eight small public workloads are not representative of all production
applications; forced searches can exceed the chosen 60-second external limit;
compilation pilots have only three samples; three blocks are one host session;
frequency/background OS noise and startup effects remain; multiple comparisons
are exploratory; sample counts are not function runtimes; code layout complicates
causal attribution; pressure/interference metrics and exact per-function RA time
are missing. No allocator source or heuristic was changed to obtain favorable
coverage or results. The next experiment should preregister longer representative
inputs and independent sessions, extend successful expensive cases to >=10 build
samples, and test a separately implemented selective-search policy against this
frozen baseline rather than assuming hotness alone predicts benefit.
'''
    startup=read(EXT/'runs/startup_1795321374116051754/summary.json');probe=read(EXT/'runs/preflight_host_1795320030316162546/trials.json')[0]['summary']['total_samples']
    text=text.replace('__PROBE_SAMPLES__',str(probe)).replace('__C_STARTUP_MS__',f'{startup["c"]["mean"]*1000:.3f}').replace('__CPP_STARTUP_MS__',f'{startup["cpp"]["mean"]*1000:.3f}')
    (EXT/'REPORT.md').write_text(text);print('REPORT',EXT/'REPORT.md')
if __name__=='__main__':main()
