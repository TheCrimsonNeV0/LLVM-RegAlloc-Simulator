"""Saved observations only: mean-based paired comparisons and exploratory figures."""
from common import *
import csv,collections,math
TELEMETRY=('searches','completed_searches','budget_exhaustions','budget_fallbacks','nodes','pruned','logical_work','assignments','evictions','splits','split_attempts','spill_actions','final_stores','final_reloads','final_folded_stores','final_folded_reloads')
def summarize(path):
    path=Path(path);cfg=read(path/'configuration.json');models=read(path/'models.json');cs=lines(path/'compilation.jsonl');rs=lines(path/'runtime.jsonl');rows=[]
    for m in models:
        c=[x for x in cs if x['id']==m['id'] and x['status']=='passed'];r=[x for x in rs if x['id']==m['id'] and x['status']=='passed' and x['sample']>=0]
        row={k:m.get(k) for k in ('id','workload','category','kind','policy','status','preflight_status')}
        if row['status']=='complete' and (len(c)!=cfg['parameters']['compile_samples'] or len(r)!=cfg['parameters']['runtime_samples']):row['status']='incomplete_samples'
        for key in ('build_seconds','ra_seconds','search_seconds','peak_rss_kib','runtime_seconds'):
            values=[x[key] for x in (r if key=='runtime_seconds' else c) if x.get(key) is not None]
            row.update({key+'_'+k:v for k,v in stats(values).items()})
        row.update(m.get('code',{}));pre=path/m['id']/'preflight-build.json';rec=[];app=[]
        if pre.exists():
            app=[j for j in read(pre).get('jobs',[]) if j.get('benchmark_source')];rec=[r for j in app for r in j.get('records',[])]
        keys=sorted({k for j in app for k in j.get('llvm_statistics',{}) if k.startswith('regalloc.')})
        row.update({'llvm_stat_'+k:sum(j.get('llvm_statistics',{}).get(k,0) for j in app) for k in keys})
        row.update({k:sum(r.get(k,0) for r in rec) if rec else None for k in TELEMETRY});row['chess_functions']=len(rec) if m['policy']!='greedy' else 0
        row['functions_with_decisions']=sum(r.get('decisions_count',0)>0 for r in rec)
        row['functions_with_search']=sum(r.get('searches',0)>0 for r in rec)
        rows.append(row)
    for row in rows:
        base=next((r for r in rows if r['workload']==row['workload'] and r['policy']=='greedy'),None)
        if not base:continue
        row['same_executable_code_as_greedy']=row.get('executable_code_sha256')==base.get('executable_code_sha256') if row.get('executable_code_sha256') and base.get('executable_code_sha256') else None
        comparable=row['status']=='complete' and base['status']=='complete';row['comparable_to_greedy']=comparable
        if not comparable:continue
        for metric,source in [('runtime_seconds',rs),('build_seconds',cs)]:
            a={x['sample']:x[metric] for x in source if x['id']==row['id'] and x['status']=='passed' and x['sample']>=0 and x.get(metric) is not None}
            b={x['sample']:x[metric] for x in source if x['id']==base['id'] and x['status']=='passed' and x['sample']>=0 and x.get(metric) is not None}
            row.update({metric+'_vs_greedy_'+k:v for k,v in paired(a,b).items()})
        pfx='runtime_seconds_vs_greedy_';saving=-row[pfx+'mean_delta_seconds'];extra=row['build_seconds_mean']-base['build_seconds_mean']
        supported=row[pfx+'pairs']>=12 and row.get(pfx+'ci99_high_seconds',0)<0 and not row['same_executable_code_as_greedy'] and min(row['runtime_seconds_mean'],base['runtime_seconds_mean'])>=.05
        row['break_even_program_executions']=max(0,math.ceil(extra/saving)) if supported and saving>0 else None
        row['short_runtime_warning']=min(row['runtime_seconds_mean'],base['runtime_seconds_mean'])<.05
    return cfg,rows

def analyze(path):
    path=Path(path);cfg,rows=summarize(path);dest=path/'analysis';dest.mkdir(exist_ok=True);write(dest/'summary.json',rows)
    write(dest/'code-equivalence-groups.json',code_groups(rows))
    fields=list(dict.fromkeys(k for r in rows for k in r))
    with (dest/'summary.csv').open('w') as f:
        w=csv.DictWriter(f,fields);w.writeheader();w.writerows(rows)
    geomeans=[]
    for policy in sorted({r['policy'] for r in rows if r['policy']!='greedy'}):
        ds=[r for r in rows if r['policy']==policy and r.get('comparable_to_greedy') and r['kind']=='llvm-test-suite'];missing=[r['workload'] for r in rows if r['policy']==policy and r['kind']=='llvm-test-suite' and not r.get('comparable_to_greedy')]
        geomeans.append(dict(policy=policy,included_workloads=[r['workload'] for r in ds],excluded_workloads=missing,geomean_greedy_over_chess=math.exp(sum(math.log(r['runtime_seconds_vs_greedy_speedup']) for r in ds)/len(ds)) if ds else None,interpretation='exploratory complete comparable public subset; omissions explicit'))
    write(dest/'geomeans.json',geomeans)
    def fmt(x):return 'NA' if x is None else str(x) if isinstance(x,bool) else f'{x:.6g}' if isinstance(x,(int,float)) else str(x)
    text=['# Saved-data results','', 'Exploratory single session; wall time per complete executable invocation, not function timing. Missing/failed cases remain listed. Paired percentile bootstrap intervals resample matched rounds (10,000 deterministic draws); no multiplicity correction. Short tests and low sample counts do not establish reliable improvements.','', '|Workload|Configuration|Status|Build mean (s)|RA mean (s)|Search mean (s)|Runtime mean (s)|Runtime SD (s)|Runtime vs Greedy (%)|Build vs Greedy (%)|Code equal|','|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|']
    for r in rows:text.append('|'+ '|'.join(fmt(r.get(k)) for k in ('workload','policy','status','build_seconds_mean','ra_seconds_mean','search_seconds_mean','runtime_seconds_mean','runtime_seconds_sd','runtime_seconds_vs_greedy_mean_delta_percent','build_seconds_vs_greedy_mean_delta_percent','same_executable_code_as_greedy'))+'|')
    (dest/'TABLES.md').write_text('\n'.join(text)+'\n');function_comparisons(path,dest,rows);hot_functions(path,dest,cfg,rows);plot(dest,rows);print('ANALYSIS',dest)

def hot_functions(path,dest,cfg,rows):
    result=[]
    for base in [r for r in rows if r['policy']=='greedy']:
        file=path/base['id']/'profile.json'
        if not file.exists():result.append(dict(workload=base['workload'],status='not_profiled',hot_functions=None));continue
        profile=read(file);entry=dict(workload=base['workload'],status=profile['status'],hot_functions=None)
        if profile.get('hot_functions') is not None:
            w=next(w for w in cfg['manifest']['workloads'] if w['id']==base['workload']);exe=Path(w.get('executable','e4_app')).name;hot=[]
            for h in profile['hot_functions']:
                item=dict(h);item['allocation_by_policy']={};item['mapping_status']='other_dso_or_ambiguous'
                if Path(h['dso']).name==exe:
                    symbols=read(path/base['id']/'symbols.json');matches=[s for s in symbols if s['symbol']==h['symbol']]
                    if len(matches)==1:
                        item.update(mapping_status='exact_baseline_symbol',baseline_machine=matches[0])
                        for r in rows:
                            fn=path/r['id']/'functions.json'
                            if r['workload']!=base['workload'] or not fn.exists():continue
                            matches=[f for f in read(fn) if f['llvm_function']==h['symbol'] and f['association']=='exact_unique_symbol']
                            item['allocation_by_policy'][r['policy']]=matches[0] if len(matches)==1 else None
                hot.append(item)
            entry['hot_functions']=hot
        else:entry['reason']=profile.get('reason')
        result.append(entry)
    write(dest/'hot-function-analysis.json',result)

def code_groups(rows):
    groups=collections.defaultdict(list)
    for r in rows:
        if r.get('executable_code_sha256'):groups[(r['workload'],r['executable_code_sha256'])].append(r['policy'])
    return [dict(workload=w,code_sha256=h,policies=ps) for (w,h),ps in sorted(groups.items()) if len(ps)>1]

def function_comparisons(path,dest,rows):
    out=[]
    for r in rows:
        if r['policy']=='greedy':continue
        mine=path/r['id']/'symbols.json';base=path/(r['workload']+'_greedy')/'symbols.json'
        if not mine.exists() or not base.exists():continue
        def unique(file):
            grouped=collections.defaultdict(list)
            for x in read(file):grouped[x['symbol']].append(x)
            return {k:v[0] for k,v in grouped.items() if len(v)==1}
        a,b=unique(mine),unique(base)
        for name in sorted(set(a)|set(b)):
            x,y=a.get(name),b.get(name)
            out.append(dict(workload=r['workload'],policy=r['policy'],symbol=name,status='matched_unique_symbol' if x and y else 'missing_in_one_binary',code_equal=(x['code_sha256']==y['code_sha256']) if x and y and x['code_sha256'] and y['code_sha256'] else None,chess_bytes=x['bytes'] if x else None,greedy_bytes=y['bytes'] if y else None,chess_instructions=x['instructions'] if x else None,greedy_instructions=y['instructions'] if y else None,source=x['source_location'] if x else y['source_location']))
    write(dest/'function-comparisons.json',out)
    if out:
        with (dest/'function-comparisons.csv').open('w') as f:
            w=csv.DictWriter(f,list(out[0]));w.writeheader();w.writerows(out)

def plot(dest,rows):
    if not any(r.get('comparable_to_greedy') for r in rows):
        for stem in ('comparison','search-overhead'):
            for suffix in ('.png','.svg'):(dest/(stem+suffix)).unlink(missing_ok=True)
        (dest/'NO_MEASUREMENTS.md').write_text('No complete comparable measurements; no performance figures generated. See TABLES.md for every case.\n')
        return
    os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'build/realworld-matplotlib'))
    try:
        import matplotlib;matplotlib.use('Agg');import matplotlib.pyplot as plt
    except ImportError as e:raise StudyError('Tables saved. Install requirements.txt to generate figures: '+str(e))
    plt.rcParams.update({'font.size':9,'svg.hashsalt':'experiment4'})
    workloads=list(dict.fromkeys(r['workload'] for r in rows));policies=list(dict.fromkeys(r['policy'] for r in rows if r['policy']!='greedy'));colors=['#0072B2','#D55E00','#009E73']
    fig,axes=plt.subplots(1,2,figsize=(12,4),layout='constrained');a,b=axes
    for i,p in enumerate(policies):
        ds=[r for r in rows if r['policy']==p and r.get('comparable_to_greedy')];x=[workloads.index(r['workload'])+(i-(len(policies)-1)/2)*.22 for r in ds];y=[-r['runtime_seconds_vs_greedy_mean_delta_percent'] for r in ds]
        errors=[[max(0,y[j]+r['runtime_seconds_vs_greedy_ci95_high_percent']) if r.get('runtime_seconds_vs_greedy_ci95_high_percent') is not None else 0 for j,r in enumerate(ds)],[max(0,-r['runtime_seconds_vs_greedy_ci95_low_percent']-y[j]) if r.get('runtime_seconds_vs_greedy_ci95_low_percent') is not None else 0 for j,r in enumerate(ds)]]
        a.errorbar(x,y,yerr=errors,fmt='o',capsize=3,color=colors[i%3],label=p)
        for r in ds:
            xx=1+r['build_seconds_vs_greedy_mean_delta_percent']/100;yy=-r['runtime_seconds_vs_greedy_mean_delta_percent'];b.scatter(xx,yy,color=colors[i%3],marker='s' if r.get('same_executable_code_as_greedy') else 'o');b.annotate(r['workload'],(xx,yy),fontsize=6,xytext=(3,3),textcoords='offset points')
    a.axhline(0,color='gray');a.set_xticks(range(len(workloads)),workloads,rotation=20,ha='right');a.set_ylabel('Mean runtime improvement vs Greedy (%)\n95% paired-round bootstrap interval');a.legend(fontsize=7)
    b.set_xscale('log');b.axhline(0,color='gray');b.axvline(1,color='gray');b.set_xlabel('Mean clean build time / Greedy (log scale)');b.set_ylabel('Mean runtime improvement (%)');b.set_title('Square = identical executable code')
    fig.suptitle('Experiment 4: exploratory application measurements (failures in tables)')
    fig.savefig(dest/'comparison.png',dpi=180);fig.savefig(dest/'comparison.svg',metadata={'Date':None});plt.close(fig)
    fig,ax=plt.subplots(figsize=(8,4),layout='constrained')
    for i,p in enumerate(policies):
        ds=[r for r in rows if r['policy']==p and r.get('build_seconds_mean') is not None];ax.scatter([r['build_seconds_mean'] for r in ds],[r['search_seconds_mean'] or 0 for r in ds],label=p,color=colors[i%3])
    ax.set_xlabel('Mean clean build wall time (s)');ax.set_ylabel('Sum of native chess search time (s)');ax.legend(fontsize=7);fig.savefig(dest/'search-overhead.png',dpi=180);fig.savefig(dest/'search-overhead.svg',metadata={'Date':None});plt.close(fig)
