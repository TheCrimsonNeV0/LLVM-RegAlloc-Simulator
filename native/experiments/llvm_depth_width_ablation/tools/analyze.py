#!/usr/bin/env python3
"""Analysis consumes saved data only; no compiler or executable is invoked."""
from support import *
import csv,statistics,math,random,collections
METRICS=('compile_seconds','ra_seconds','search_seconds','peak_rss_kib','runtime_seconds')
TELEMETRY=('searches','completed_searches','budget_exhaustions','budget_fallbacks','nodes','pruned','logical_work','assignments','evictions','splits','split_attempts','spill_actions','final_stores','final_reloads','final_folded_stores','final_folded_reloads')

def lines(path):return [json.loads(l) for l in path.read_text().splitlines()] if path.exists() else []
def stats(xs):
    if not xs:return dict(n=0,mean=None,median=None,sd=None,iqr=None,minimum=None,maximum=None)
    q=statistics.quantiles(xs,n=4,method='inclusive') if len(xs)>1 else None
    return dict(n=len(xs),mean=statistics.mean(xs),median=statistics.median(xs),sd=statistics.stdev(xs) if len(xs)>1 else None,iqr=q[2]-q[0] if q else None,minimum=min(xs),maximum=max(xs))
def write_csv(path,rows):
    if not rows:return
    fields=list(dict.fromkeys(k for r in rows for k in r))
    with path.open('w') as f:
        w=csv.DictWriter(f,fields);w.writeheader();w.writerows(rows)
def paired(xs,ys,seed=611213,iterations=10000):
    ids=sorted(set(xs)&set(ys));a=[xs[i] for i in ids];b=[ys[i] for i in ids]
    if not ids:return dict(pairs=0,mean_delta_seconds=None,mean_delta_percent=None,speedup=None,ci95_low_seconds=None,ci95_high_seconds=None,ci99_low_seconds=None,ci99_high_seconds=None,ci95_low_percent=None,ci95_high_percent=None,favoring=0)
    ma=statistics.mean(a);mb=statistics.mean(b);ds=[x-y for x,y in zip(a,b)];result=dict(pairs=len(ids),mean_delta_seconds=ma-mb,mean_delta_percent=100*(ma/mb-1),speedup=mb/ma,favoring=sum(x<0 for x in ds))
    if len(ids)>1:
        rng=random.Random(seed);boot=[];percent=[]
        for _ in range(iterations):
            ix=rng.choices(range(len(ids)),k=len(ids));ax=sum(a[i] for i in ix)/len(ix);bx=sum(b[i] for i in ix)/len(ix);boot.append(ax-bx);percent.append(100*(ax/bx-1))
        boot.sort();percent.sort();result.update(ci95_low_seconds=boot[int(iterations*.025)],ci95_high_seconds=boot[int(iterations*.975)-1],ci99_low_seconds=boot[int(iterations*.005)],ci99_high_seconds=boot[int(iterations*.995)-1],ci95_low_percent=percent[int(iterations*.025)],ci95_high_percent=percent[int(iterations*.975)-1])
    else:result.update({k:None for k in ('ci95_low_seconds','ci95_high_seconds','ci99_low_seconds','ci99_high_seconds','ci95_low_percent','ci95_high_percent')})
    return result

def summarize(path):
    cfg=json.loads((path/'configuration.json').read_text());models={m['id']:m for m in json.loads((path/'models.json').read_text())} if (path/'models.json').exists() else {}
    cs=lines(path/'compilation.jsonl');rs=lines(path/'runtime.jsonl');C=collections.defaultdict(list);R=collections.defaultdict(list)
    for x in cs:
        if x.get('status')=='passed' and x.get('returncode')==0:C[x['id']].append(x)
    for x in rs:
        if x.get('status')=='passed' and x.get('returncode')==0 and x['sample']>=0:R[x['id']].append(x)
    out=[]
    for case in cfg['matrix']:
        m=models.get(case['id'],{});c=C[case['id']];r=R[case['id']];row=dict(case)
        row.update(preflight_status=m.get('preflight_status','missing'),completion_status=m.get('measurement_status','missing'),compile_samples=len(c),runtime_samples=len(r))
        if len(c)<cfg['parameters']['compile_samples'] or len(r)<cfg['parameters']['runtime_samples']:
            if row['completion_status'] in ('complete','pending','compiled'):row['completion_status']='incomplete_samples'
        for metric in METRICS:
            if metric=='runtime_seconds':values=[x['runtime_seconds']/x['repetitions'] for x in r]
            elif metric=='search_seconds':values=[sum(a.get('search_seconds',0) for a in x['records']) for x in c]
            else:values=[x[metric] for x in c]
            row.update({metric+'_'+k:v for k,v in stats(values).items()})
        rec=m.get('records',[]);a=rec[0] if rec else {}
        search_only={'searches','completed_searches','budget_exhaustions','budget_fallbacks','nodes','pruned','logical_work'}
        for k in TELEMETRY:row[k]=(a.get(k,0) if case['trigger'] or k in search_only else None) if m else None
        for k in ('code_sha256','instruction_count','asm_spill_markers','asm_reload_markers','object_bytes','text_bytes','executable_bytes'):row[k]=m.get(k)
        row['experiment2_control_code_equal']=m.get('experiment2_control_reproduction',{}).get('code_identical');row['experiment2_control_behavior_equal']=m.get('experiment2_control_reproduction',{}).get('behavior_equal')
        out.append(row)
    D={x['id']:x for x in out}
    for row in out:
        w=row['workload'];greedy=next((x for x in out if x['workload']==w and x['policy']=='greedy'),None);control=next((x for x in out if x['workload']==w and x['policy']==row['policy'] and x['control']),None)
        mine={x['sample']:x['runtime_seconds']/x['repetitions'] for x in R[row['id']]}
        for name,base in [('greedy',greedy),('control',control)]:
            if not base:continue
            other={x['sample']:x['runtime_seconds']/x['repetitions'] for x in R[base['id']]};p=paired(mine,other)
            row.update({name+'_'+k:v for k,v in p.items()});equal=bool(row['code_sha256'] and row['code_sha256']==base['code_sha256']);row[name+'_code_equal']=equal if row['code_sha256'] and base['code_sha256'] else None
            for metric in ('compile_seconds','ra_seconds'):
                pc=paired({x['sample']:x[metric] for x in C[row['id']]},{x['sample']:x[metric] for x in C[base['id']]})
                row.update({name+'_'+metric+'_'+k:v for k,v in pc.items()})
            bc=base.get('compile_seconds_mean');br=base.get('ra_seconds_mean');row[name+'_compile_overhead_percent']=100*(row['compile_seconds_mean']/bc-1) if row.get('compile_seconds_mean') and bc else None;row[name+'_ra_overhead_percent']=100*(row['ra_seconds_mean']/br-1) if row.get('ra_seconds_mean') and br else None
            supported=p['pairs']>=12 and not equal and p.get('ci99_high_seconds') is not None and p['ci99_high_seconds']<0 and p['favoring']>=11 and p['mean_delta_percent']<=-5
            row[name+'_saving_screen']=supported
            extra=row['compile_seconds_mean']-bc if row.get('compile_seconds_mean') and bc else None;saving=-p['mean_delta_seconds'] if p['mean_delta_seconds'] is not None else None
            row[name+'_break_even_kernel_calls']=max(0,math.ceil(extra/saving)) if supported and extra is not None and saving else None
    return cfg,out,cs,rs

def plot(path,cfg,rows):
    os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'build/depth-width-matplotlib'))
    try:
        import matplotlib
        matplotlib.use('Agg')
        import matplotlib.pyplot as plt
        import numpy as np
    except ImportError as e:raise StudyError('CSV analysis is saved, but plotting requires requirements.txt. Activate a venv and install it, then rerun --analyze-only. '+str(e))
    dest=path/'figures';dest.mkdir(exist_ok=True);hy=[r for r in rows if r['trigger']];policies=sorted({r['policy'] for r in hy});figs=[]
    for w in sorted({r['workload'] for r in hy}):
        for policy in policies:
            for q in sorted({r['quiescence'] for r in hy if r['workload']==w and r['policy']==policy}):
                ds=[r for r in hy if r['workload']==w and r['policy']==policy and r['quiescence']==q];depths=sorted({r['depth'] for r in ds});widths=sorted({r['width'] for r in ds});lookup={(r['depth'],r['width']):r for r in ds}
                fig,axes=plt.subplots(1,3,figsize=(13,3.8),layout='constrained')
                control=cfg['manifest']['control'];ctitle=f'd{control["depth"]}/w{control["width"]}'
                for ax,key,title in zip(axes,['greedy_mean_delta_percent','control_mean_delta_percent','greedy_compile_overhead_percent'],['Runtime vs same-session Greedy (%)',f'Runtime vs same-policy {ctitle} (%)','Compilation overhead vs Greedy (%)']):
                    vals=np.array([[lookup.get((d,b),{}).get(key) if lookup.get((d,b),{}).get('completion_status')=='complete' else np.nan for b in widths] for d in depths],dtype=float)
                    vmax=max(1,float(np.nanmax(np.abs(vals)))) if np.isfinite(vals).any() else 1;im=ax.imshow(np.ma.masked_invalid(vals),cmap='RdBu_r',vmin=-vmax,vmax=vmax,aspect='auto');ax.set_xticks(range(len(widths)),widths);ax.set_yticks(range(len(depths)),depths);ax.set_xlabel('Beam width');ax.set_ylabel('Search depth');ax.set_title(title,fontsize=9)
                    for i,d in enumerate(depths):
                        for j,b in enumerate(widths):
                            r=lookup.get((d,b),{});v=vals[i,j]
                            txt=f'{v:+.1f}' if np.isfinite(v) else ('TO' if 'timeout' in r.get('preflight_status','') or r.get('completion_status')=='timeout' else 'missing/fail')
                            if key!='greedy_compile_overhead_percent' and r.get(('greedy' if key.startswith('greedy') else 'control')+'_code_equal'):txt+='\n=same code'
                            ax.text(j,i,txt,ha='center',va='center',fontsize=7,color='white' if np.isfinite(v) and abs(v)>vmax*.65 else 'black')
                    fig.colorbar(im,ax=ax,shrink=.8)
                fig.suptitle(f'{w} | {policy} | quiescence={q} | {cfg["preset"]} (exploratory)',fontsize=11)
                stem=f'{w}_{policy}_q{q}';fig.savefig(dest/(stem+'.png'),dpi=160);fig.savefig(dest/(stem+'.svg'));plt.close(fig);figs.append(stem+'.png')
    fig,ax=plt.subplots(figsize=(8,5),layout='constrained')
    for policy in policies:
        ds=[r for r in hy if r['policy']==policy and r['completion_status']=='complete' and r.get('greedy_mean_delta_percent') is not None]
        ax.scatter([1+r['greedy_compile_overhead_percent']/100 for r in ds],[r['greedy_mean_delta_percent'] for r in ds],s=[15+8*r['width'] for r in ds],alpha=.7,label=policy)
    ax.set_xscale('log');ax.axhline(0,color='black',lw=.8);ax.axvline(1,color='gray',lw=.8);ax.set_xlabel('Mean compilation time / same-session Greedy (log scale)');ax.set_ylabel('Mean runtime difference vs Greedy (%)');ax.set_title('Exploratory compile/runtime tradeoff; marker size = beam width');ax.legend(fontsize=8);fig.savefig(dest/'tradeoff.png',dpi=160);fig.savefig(dest/'tradeoff.svg');plt.close(fig)
    return figs

def f(x,n=3):return 'NA' if x is None else f'{x:.{n}f}' if isinstance(x,(int,float)) else str(x)
def table(head,rows):return '\n'.join(['| '+' | '.join(head)+' |','|'+'|'.join('---' for _ in head)+'|',*['| '+' | '.join(str(x) for x in r)+' |' for r in rows]])+'\n'
def analyze(path):
    path=Path(path).resolve();cfg,rows,cs,rs=summarize(path);dest=path/'analysis';dest.mkdir(exist_ok=True)
    import sys,importlib.metadata
    provenance=dict(script_sha256=sha(Path(__file__)),support_sha256=sha(Path(__file__).with_name('support.py')),python=sys.version,bootstrap_seed=611213,bootstrap_resamples=10000,packages={})
    for name in ('matplotlib','numpy'):
        try:provenance['packages'][name]=importlib.metadata.version(name)
        except importlib.metadata.PackageNotFoundError:provenance['packages'][name]=None
    (dest/'provenance.json').write_text(json.dumps(provenance,indent=2)+'\n')
    write_csv(dest/'summary.csv',rows);write_csv(dest/'compilation-raw.csv',[{k:json.dumps(v) if isinstance(v,(dict,list)) else v for k,v in r.items()} for r in cs]);write_csv(dest/'runtime-raw.csv',rs)
    (dest/'summary.json').write_text(json.dumps(rows,indent=2)+'\n');figs=plot(path,cfg,rows)
    complete=[r for r in rows if r['completion_status']=='complete'];bad=[r for r in rows if r['completion_status']!='complete'];winners=[r for r in complete if r.get('greedy_saving_screen')]
    doc=['# Depth–Width Ablation: '+cfg['preset']+'\n',f'This saved run planned {len(rows)} cases; {len(complete)} completed and {len(bad)} were failed, incomplete, or missing. Results are exploratory within this machine/session. Pilot/smoke observations are diagnostics, not substitutes for the full five-compilation/twelve-runtime design.\n','## Design and scope\n',f"Unchanged Experiment 2 allocator (`{cfg['base_allocator_commit']}`); LLVM `{cfg['llvm_source_revision']}`. Source and tool hashes, commands, seeds, selected CPU {cfg['cpu']}, permitted CPUs, timeout, dependency versions, clock/governor records and exact matrix are saved in configuration/environment JSON. Core evaluation and allocation semantics were not edited. The new run measures its own depth-2/width-3 controls.\n",'## Observations\n','Timing units below are milliseconds for compilation and nanoseconds per amortized kernel call. SD is sample SD; IQR uses inclusive quartiles. NA means unavailable, not zero. All raw observations, including warmups and failed processes, are preserved separately. Timeout wall observations are not compile/runtime performance samples.\n']
    doc.append(table(['Workload','Policy','d/w/q','Status','Compile mean ms','Median ms','SD ms','IQR ms','Runtime mean ns','Median ns','SD ns','IQR ns','Speedup/G','Δ runtime/control %'],[[r['workload'],r['policy'],f"{r['depth']}/{r['width']}/{r['quiescence']}" if r['trigger'] else 'baseline',r['completion_status'],*[f(r['compile_seconds_'+k]*1000 if r['compile_seconds_'+k] is not None else None) for k in ('mean','median','sd','iqr')],*[f(r['runtime_seconds_'+k]*1e9 if r['runtime_seconds_'+k] is not None else None) for k in ('mean','median','sd','iqr')],f(r.get('greedy_speedup'),4),f(r.get('control_mean_delta_percent'),2)] for r in rows]))
    doc+=['## Paired mean comparisons and compilation/search behavior\n','Comparisons pair recorded runtime rounds. Fixed-seed 10,000-resample paired bootstrap gives descriptive 95% intervals for mean differences; these are not formal multiplicity-corrected significance tests. Differences between byte-identical kernels are timing-condition noise, not allocator improvements. The saved summary also includes paired percentage intervals, RA/search moments, memory, all counters and comparisons against the same-policy control.\n']
    doc.append(table(['Workload','Policy','d/w','Δ mean/G %','95% mean Δ/G ns','Δ mean/control %','95% mean Δ/control ns','Code=G/control','RA mean ms','Search mean ms','Search completed/total','Nodes','Logical work','Spill/reload sites','Insts','Text bytes','Break-even calls/G'],[[r['workload'],r['policy'],f"{r['depth']}/{r['width']}",f(r.get('greedy_mean_delta_percent'),2),f"[{f(r.get('greedy_ci95_low_seconds')*1e9 if r.get('greedy_ci95_low_seconds') is not None else None)}, {f(r.get('greedy_ci95_high_seconds')*1e9 if r.get('greedy_ci95_high_seconds') is not None else None)}]",f(r.get('control_mean_delta_percent'),2),f"[{f(r.get('control_ci95_low_seconds')*1e9 if r.get('control_ci95_low_seconds') is not None else None)}, {f(r.get('control_ci95_high_seconds')*1e9 if r.get('control_ci95_high_seconds') is not None else None)}]",f"{r.get('greedy_code_equal')}/{r.get('control_code_equal')}",f(r['ra_seconds_mean']*1000 if r['ra_seconds_mean'] is not None else None),f(r['search_seconds_mean']*1000 if r['search_seconds_mean'] is not None else None),f"{r['completed_searches']}/{r['searches']}",r['nodes'],r['logical_work'],f"{r['asm_spill_markers']}/{r['asm_reload_markers']}",r['instruction_count'],r['text_bytes'],r.get('greedy_break_even_kernel_calls') if r.get('greedy_break_even_kernel_calls') is not None else 'not established'] for r in rows if r['trigger']]))
    doc+=['## Interpretation and limitations\n',f'{len(winners)} configurations clear the predeclared conservative saving screen against Greedy. The screen requires at least twelve paired observations, nonidentical code, a negative upper 99% paired-mean difference bound, at least eleven favoring rounds, and at least 5% mean saving. Smaller changes are retained in tables and can have informative intervals; the practical cutoff does not assert they are zero. Break-even uses additional mean whole-TU compilation seconds divided by mean saving seconds per kernel call, not process executions. No break-even is projected for unsupported/noisy/code-identical comparisons.\n','Depth/width selection creates many comparisons and possible winner selection bias. This is one small scalar workload family on one host/session. Clock/governor and SMT/OS effects remain uncontrolled beyond affinity and sequential execution. More search can change splits, evictions and code adversely. Repeated independent full sessions are needed before dependable configuration recommendations. Register resources, LLVM version, inputs and common flags are held fixed; depth/beam limits alone change.\n','Control reproduction against Experiment 2 is descriptive across sessions: text hashes and scalar allocation behavior are checked, while timings use newly measured controls. Custom arbitrary C/C++ runtime inputs are not supported; only the kernel contract and minimal C/C++ smoke are implemented.\n','## Figures\n']
    for name in figs:doc.append(f'![Depth/width heatmaps: {name}](figures/{name})\n')
    doc.append('![Compilation/runtime tradeoff](figures/tradeoff.png)\n');doc.append('## Regeneration\n\nFrom the repository root, activate the plotting environment and run:\n\n```sh\npython3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only '+str(path.relative_to(ROOT))+'\n```\nNo compiler or benchmark executable is run by this command.\n')
    resource_table=table(['Workload','Policy','d/w','RA mean ms','RA overhead/G %','Search mean ms','Peak RSS mean MiB','Evictions/splits/spill actions','Instructions/text bytes','Object bytes','Executable bytes'],[[r['workload'],r['policy'],f"{r['depth']}/{r['width']}" if r['trigger'] else 'baseline',f(r['ra_seconds_mean']*1000 if r['ra_seconds_mean'] is not None else None),f(r.get('greedy_ra_overhead_percent'),2),f(r['search_seconds_mean']*1000 if r['search_seconds_mean'] is not None else None),f(r['peak_rss_kib_mean']/1024 if r['peak_rss_kib_mean'] is not None else None),'/'.join(f(r.get(k),0) for k in ('evictions','splits','spill_actions')),f"{r['instruction_count']}/{r['text_bytes']}",r['object_bytes'],r['executable_bytes']] for r in rows])
    doc.insert(doc.index('## Interpretation and limitations\n'),'## Allocation, resources and code sizes\n\nUnavailable stock assignment/eviction/split counters are NA; its search counters are zero because chess is disabled. Available LLVM statistics remain in raw JSON. Peak RSS is the mean of per-compilation process maxima.\n\n'+resource_table)
    (path/'REPORT.md').write_text('\n'.join(doc))
    from publication_figures import render,supports_publication
    if supports_publication(cfg,rows):render(path,path/'figures/publication',prepared=(cfg,rows,cs,rs))
    print('ANALYSIS',path,'complete',len(complete),'of',len(rows),flush=True)
    return rows
if __name__=='__main__':
    import sys
    analyze(Path(sys.argv[1]))
