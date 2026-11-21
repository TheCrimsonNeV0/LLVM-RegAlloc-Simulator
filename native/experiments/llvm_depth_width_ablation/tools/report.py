#!/usr/bin/env python3
"""Assemble the experiment-level report from one analyzed full session."""
from support import *
from analyze import table,f,lines,write_csv
import argparse,collections,re

def loop_sites(assembly):
    """Static instructions/annotation sites in a single LLVM-annotated backedge."""
    ls=assembly.splitlines();out=[]
    for i,line in enumerate(ls):
        if 'This Inner Loop Header:' not in line:continue
        start=next((j for j in range(i-1,-1,-1) if re.match(r'^\.LBB\w+:',ls[j])),None)
        if start is None:continue
        label=ls[start].split(':')[0]
        end=next((j for j in range(i+1,len(ls)) if re.search(r'^\s*j\w+\s+'+re.escape(label)+r'\s*$',ls[j])),None)
        if end is None:continue
        body=ls[start:end+1]
        out.append(dict(label=label,instructions=sum(bool(re.match(r'^\t[a-z]',l)) for l in body),spill_sites=sum('Spill' in l for l in body),reload_sites=sum('Reload' in l for l in body)))
    return out

def report(path):
    path=Path(path).resolve();relative=str(path.relative_to(EXP))
    cfg=json.loads((path/'configuration.json').read_text())
    if cfg['preset']!='full':raise StudyError('The experiment-level report requires a full session. Smoke/pilot reports are produced by --analyze-only.')
    rows=json.loads((path/'analysis/summary.json').read_text())
    models=json.loads((path/'models.json').read_text())
    integrity=json.loads((path/'integrity.json').read_text())
    env=json.loads((path/'environment-before.json').read_text())
    cs=lines(path/'compilation.jsonl');rs=lines(path/'runtime.jsonl')
    hybrid=[r for r in rows if r['trigger']];complete=[r for r in rows if r['completion_status']=='complete']
    controls=[m for m in models if m['control']]
    code_ok=sum(m.get('experiment2_control_reproduction',{}).get('code_identical',False) for m in controls)
    behavior_ok=sum(m.get('experiment2_control_reproduction',{}).get('behavior_equal',False) for m in controls)
    winners=[r for r in hybrid if r.get('greedy_saving_screen')]
    study=cfg['manifest'];parameters=cfg['parameters']
    loops={r['id']:loop_sites((path/r['id']/'kernel.s').read_text()) for r in rows if (path/r['id']/'kernel.s').exists()}
    write_csv(path/'analysis/loop-sites.csv',[dict(id=k,**a) for k,ls in loops.items() for a in ls])
    text=['# Experiment 3: Depth–Width Ablation\n',
      f"Selected full session: `{relative}`. Runner revision: `{cfg['git_revision']}`. Allocator unchanged from Experiment 2 `c55ae94`; the inherited documentation commit `8b6223f` is also preserved. Branch: `codex/chess-depth-width-ablation`.\n",
      f"**{len(complete)}/{len(rows)} cases completed.** Saved observations contain {sum(r['status']=='passed' for r in cs)} successful compilation samples, {sum(r['status']=='passed' and r['sample']>=0 for r in rs)} recorded runtime samples, and {sum(r['status']=='passed' and r['sample']<0 for r in rs)} warmups. Failed observations: {sum(r['status']!='passed' for r in cs+rs)}. Raw accounting audit: `{integrity['raw_accounting_valid']}`. All outcomes, including any missing/failed cases, appear in the numerical tables below.\n",
      '## Implementation and reproducibility\n',
      f"The new manifest/runner varies existing search options: depths `{study['depths']}`, widths `{study['widths']}`, quiescences `{study['quiescences']}`, policies `{study['policies']}`, workloads `{[w['id'] for w in study['workloads']]}`. There are {len(hybrid)} hybrid cells and {len(rows)-len(hybrid)} same-session stock Greedy baselines. No allocator scoring, legal resources, splitting/spilling behavior or progress safeguard was changed. No register-count restriction is applied.\n",
      'Experiment 2 process-group timeouts, allocator options, telemetry parsing and the byte-identical kernel driver are reused read-only. The separate clean-build entry point downloads and checks LLVM 21.1.0, builds/copies stock tools, then applies the unchanged checked hybrid patch and verifies source hashes. This session reused hash-verified existing LLVM binaries; it did not repeat a full LLVM build. Clean-build source/patch validation evidence is saved separately; a second-machine clean-clone replication has not been performed.\n',
      f"Per-process timeout: {cfg['process_limit_seconds']} seconds. Measurements use {parameters['compile_samples']} compilation rounds and {parameters['runtime_samples']} runtime rounds after {parameters['warmups']} warmups. New full-run timings were collected for every successful case, including controls. Preflight evidence, when reused, required toolchain/source/target/driver/GCC/flag/executable checks; no pilot timing sample was reused.\n",
      '## Correctness and provenance\n',
      f"Depth-2/width-3 controls: {code_ok}/{len(controls)} reproduce Experiment 2 kernel text hashes; {behavior_ok}/{len(controls)} reproduce the selected scalar allocation/search counters. This checks unchanged-source behavior across sessions, not equality of historical absolute timing. The timed object hash is checked against its verified preflight on every compilation. The audit checks deterministic allocation counters, requested dimensions, forced completion and zero Greedy rescue decisions.\n",
      'Implementation-session validation logs are in [validation/](validation/): 102 existing Python tests, five native CTest groups (including original differential/candidate tests), one hybrid CTest group, and the new tooling tests. These standalone logs are separate from the selected session\'s own preflight evidence. Kernel preflight uses LLVM machine/allocation verifiers and speculative-state snapshot checks, independent GCC references, sixteen input seeds, and output/checksum validation. Minimal C and C++ compile/execute smoke checks run with both compilers. No full LLVM lit suite, new allocator sanitizer campaign, or arbitrary-program compatibility is claimed. The initial tooling-test floating-point assertion failure is retained; the corrected numeric-tolerance test passes without changing allocator semantics.\n',
      '## Environment and measurement limits\n',
      f"Selected CPU {cfg['cpu']} from permitted mask `{cfg['original_allowed_cpus']}`. Runtime includes amortized kernel call/loop cost with n=32; reference checking, process startup and checksum validation are outside its clock. Compiler wall time includes launch/front end/object emission and instrumentation, excluding linking. RA time uses the same LLVM pass boundary; search time covers the native Search::run timer and excludes surrounding snapshot/model construction. LLVM allocation/split/spill work and policy setup remain in RA time. Instrumentation overhead is included, not independently estimated or subtracted.\n",
      '```text\n'+env['uname -a'].strip()+'\n'+ '\n'.join(l for l in env['lscpu'].splitlines() if any(k in l for k in ('Architecture:','Model name:','CPU(s):','Thread(s) per core:')))+'\n```\n',
      'The recorded governor/frequency/turbo/temperature observations are in environment-before/after and per-round conditions JSON. Affinity and sequential measurement reduce interference; governor, turbo, SMT sibling activity, thermals and unrelated OS work are not fixed. The tested Python/plotting versions and toolchain/cache/source hashes are preserved. Independent reproduction should compare within-machine relative performance.\n',
      '## Observed compilation/runtime ranges\n',
      'Ranges retain every completed hybrid cell; they are descriptive, not selected optimum estimates. The complete per-cell mean/median/SD/IQR, confidence intervals and code statistics follow.\n']
    overview=[]
    for w in sorted({r['workload'] for r in rows}):
        ds=[r for r in hybrid if r['workload']==w and r['completion_status']=='complete'];g=next(r for r in rows if r['workload']==w and r['policy']=='greedy')
        def span(key,scale=1):
            xs=[r[key]*scale for r in ds if r.get(key) is not None]
            return f'{f(min(xs))} to {f(max(xs))}' if xs else 'NA'
        overview.append([w,f(g['compile_seconds_mean']*1000 if g['compile_seconds_mean'] is not None else None),f(g['runtime_seconds_mean']*1e9 if g['runtime_seconds_mean'] is not None else None),span('greedy_mean_delta_percent'),span('compile_seconds_mean',1000),len({r['code_sha256'] for r in ds}),sum(r.get('greedy_code_equal',False) for r in ds),sum(r.get('greedy_saving_screen',False) for r in ds)])
    text.append(table(['Kernel','Greedy compile mean ms','Greedy runtime mean ns/call','Hybrid runtime Δ/G % range','Hybrid compile mean ms range','Hybrid code variants','Hybrid code=G cells','Saving-screen cells'],overview))
    text+=['## Search, code quality and controls\n',
      'More depth/width explores a different finite tree; forced completion disables logical-work limits, not finite depth/beam bounds. Budgeted mode is configurable through the manifest but is not measured in this predefined forced-only study. Stage/eviction progress safeguards remain unchanged.\n']
    evidence=[]
    for w in sorted({r['workload'] for r in hybrid}):
        ds=[r for r in hybrid if r['workload']==w];pairs=[]
        for a in ds:
            if a['risk']!='sum':continue
            b=next((b for b in ds if b['risk']=='max' and (b['depth'],b['width'],b['quiescence'])==(a['depth'],a['width'],a['quiescence'])),None)
            if b and a.get('code_sha256') and b.get('code_sha256'):pairs.append(a['code_sha256']==b['code_sha256'])
        evidence.append([w,len(pairs),sum(pairs),len(pairs)-sum(pairs),sum(r['searches'] or 0 for r in ds),sum(r['completed_searches'] or 0 for r in ds),sum(r['budget_fallbacks'] or 0 for r in ds)])
    text.append(table(['Kernel','Matched Sum/Max cells','Same code','Different code','Searches across cells','Completed','Budget fallbacks'],evidence))
    text+=['Changing depth/width can change native splitting, eviction, spill sites and register selection, so neither larger search nor either risk policy is assumed to improve code. Static spill/reload annotations are compiler-labeled sites; they are not counts of all loads/stores or dynamic memory traffic. Kernel .text hashes compare relevant machine code, not whole linked files. Instruction counts include decoded static kernel text/padding. Object and linked sizes are in the saved summary.\n',
      '## Exploratory inference and break-even\n',
      f"{len(winners)} cells pass the predeclared practical saving screen against same-session Greedy: at least twelve paired rounds, nonidentical code, negative upper 99% paired-mean difference bound, at least eleven favoring rounds, and at least 5% mean saving. Descriptive 95% intervals in the tables are not multiplicity corrected. Screening 72 cells can select noise; one session is not confirmation and favorable medians alone are not evidence of significance.\n"]
    # Explicitly inspect the predefined moderate-pressure Max experiment without
    # presenting the observed best cell as a preregistered optimum.
    moderate=[r for r in hybrid if r['workload']=='pressure_14' and r['risk']=='max' and r['completion_status']=='complete']
    if moderate:
        best=min(moderate,key=lambda r:r['runtime_seconds_mean']);control=next((r for r in moderate if r['control']),None);g=next((r for r in rows if r['workload']=='pressure_14' and not r['trigger']),None)
        if control and g and g['runtime_seconds_mean'] and g['compile_seconds_mean']:
            text.append(f"The exploratory best observed pressure_14/Max cell is d{best['depth']}/w{best['width']}: {f(best['runtime_seconds_mean']*1e9)} ns/call versus Greedy {f(g['runtime_seconds_mean']*1e9)} and its newly measured control {f(control['runtime_seconds_mean']*1e9)}. Mean differences are {f(best['greedy_mean_delta_percent'])}% versus Greedy (95% paired interval [{f(best['greedy_ci95_low_percent'])}, {f(best['greedy_ci95_high_percent'])}]%) and {f(best['control_mean_delta_percent'])}% versus control. Compilation takes {f(best['compile_seconds_mean']*1000)} ms versus Greedy {f(g['compile_seconds_mean']*1000)} ms ({f(best['compile_seconds_mean']/g['compile_seconds_mean'])} times), and control {f(control['compile_seconds_mean']*1000)} ms. Selection used observed means across the matrix and needs a new confirmation session.\n")
            inspected=[g,best,control]+[r for r in moderate if r['depth']==3 and r['width']==5 and r['id']!=best['id']]
            text.append(table(['Selected pressure_14 case','Whole-kernel insts','Text bytes','Whole spill/reload sites','Loop insts','Loop spill/reload sites'],[[r['policy']+(' d'+str(r['depth'])+'/w'+str(r['width']) if r['trigger'] else ''),r['instruction_count'],r['text_bytes'],str(r['asm_spill_markers'])+'/'+str(r['asm_reload_markers']),sum(a['instructions'] for a in loops.get(r['id'],[])),str(sum(a['spill_sites'] for a in loops.get(r['id'],[])))+'/'+str(sum(a['reload_sites'] for a in loops.get(r['id'],[])))] for r in inspected]))
            text.append('Loop counts parse LLVM-annotated single-backedge assembly regions; the saved loop-sites.csv identifies labels. They are static sites, not hardware-event measurements. Whole-function instruction/annotation count alone does not rank runtime: the observed best Max cell is larger than the control. Register choices, dependency placement and where memory operations occur can matter; this experiment does not isolate their individual causal effects.\n')
    heavy=[r for r in hybrid if r['workload']=='pressure_28' and r['risk']=='sum' and r['depth']==3 and r['width']==5 and r['completion_status']=='complete']
    if heavy:
        a=heavy[0];g=next((r for r in rows if r['workload']=='pressure_28' and not r['trigger']),None)
        if g and g['compile_seconds_mean']:
            text.append(f"At pressure_28, Sum d3/w5 requires {f(a['compile_seconds_mean'])} seconds to compile ({f(a['compile_seconds_mean']/g['compile_seconds_mean'])} times Greedy), including {f(a['search_seconds_mean'])} seconds in search. Its {a['nodes']} nodes and {a['logical_work']} logical work yield {f(a['greedy_mean_delta_percent'])}% mean runtime difference versus Greedy, but {f(a.get('control_mean_delta_percent'))}% versus its control; that control comparison's descriptive 95% mean-percent interval is [{f(a.get('control_ci95_low_percent'))}, {f(a.get('control_ci95_high_percent'))}]%. Greedy practical saving screen: {a.get('greedy_saving_screen')}.\n")
            if a.get('control_ci95_low_percent') is not None and a['control_ci95_low_percent']<=0<=a['control_ci95_high_percent']:text.append('This control interval includes zero, so additional maximal search does not establish a runtime benefit over the default in this session.\n')
    if winners:
        text.append(table(['Configuration','Mean saving/G %','Additional compile mean s','Break-even kernel calls'],[[r['id'],f(-r['greedy_mean_delta_percent']),f(r['compile_seconds_mean']-next(g['compile_seconds_mean'] for g in rows if g['workload']==r['workload'] and g['policy']=='greedy')),r['greedy_break_even_kernel_calls']] for r in winners]))
        text.append('These are conditional same-session amortization estimates requiring independent confirmation, not dependable speedup claims or executable-process invocation counts.\n')
    else:text.append('No break-even count is established against Greedy under that screen. Smaller changes and regressions remain visible; this does not prove every small effect is zero.\n')
    control_winners=[r for r in hybrid if r.get('control_saving_screen')]
    text.append(f"Configurations passing the same screen against their same-session, same-policy d2/w3 control: {len(control_winners)}. Conditional per-kernel break-even counts are in summary.csv. Identical-code timing differences never qualify. Replicate full sessions before selecting search parameters.\n")
    text+=['## Reproduction and remaining scope\n',
      'See [README.md](README.md) for dependencies, clean clone/build, all three presets, independent correctness tests, CPU selection and manifest extension. The current workload family comprises three deterministic scalar C pressure kernels; it is not representative of arbitrary applications or all LLVM targets/classes. C/C++ arbitrary-program arguments/stdin/reference-output/repetition fields are reserved and rejected today; the README describes the separate future execution contract.\n',
      '```bash\npython3 native/experiments/llvm_depth_width_ablation/tools/run.py --preset full\npython3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/'+relative+'\npython3 native/experiments/llvm_depth_width_ablation/tools/check_results.py native/experiments/llvm_depth_width_ablation/'+relative+'\npython3 native/experiments/llvm_depth_width_ablation/tools/report.py native/experiments/llvm_depth_width_ablation/'+relative+'\n```\n',
      'Raw observations are separate from regenerated analysis. Regeneration uses no benchmark/compiler invocation. Historical E1/E2 files, revisions and Python data are unchanged; exact Git preservation checks are recorded in validation. No results are tuned or discarded for being unfavorable.\n',
      '## Complete numerical tables and figures\n']
    body=(path/'REPORT.md').read_text().split('\n',1)[1]
    text.append(body.replace('](figures/',']('+relative+'/figures/'))
    points=EXP/'publication/figures/points.json'
    # Published interpretation belongs to this immutable session, never a new
    # researcher's newly measured full run with potentially different findings.
    if points.exists() and path.name=='full_1795272226374717872':
        from publication_figures import tradeoff_text
        text.insert(text.index('## Search, code quality and controls\n'),tradeoff_text(json.loads(points.read_text())))
    (EXP/'REPORT.md').write_text('\n'.join(text))
    print('REPORT',EXP/'REPORT.md')

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('run',type=Path);a=p.parse_args();report(a.run)
