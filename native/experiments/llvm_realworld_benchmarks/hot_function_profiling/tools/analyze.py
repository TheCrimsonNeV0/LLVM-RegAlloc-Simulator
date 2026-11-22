#!/usr/bin/env python3
"""Portable analysis: no compiler, executable, perf, or external suite required."""
from preflight import *
import csv,collections,statistics,random,math,gzip

def csv_file(path,rows):
    if not rows:return
    keys=list(dict.fromkeys(k for r in rows for k in r))
    with path.open('w') as f:
        w=csv.DictWriter(f,keys);w.writeheader();w.writerows(rows)

def paired_blocks(a,b,iterations=10000):
    keys=sorted(set(a)&set(b));blocks=sorted({k[0] for k in keys})
    if not keys:return dict(pairs=0,blocks=0,delta_percent=None,ci95_low=None,ci95_high=None,ci99_low=None,ci99_high=None,interval_includes_zero=None)
    ma=statistics.mean(a[k] for k in keys);mb=statistics.mean(b[k] for k in keys);result=dict(pairs=len(keys),blocks=len(blocks),delta_percent=100*(ma/mb-1),delta_seconds=ma-mb,speedup=mb/ma)
    per={j:[k for k in keys if k[0]==j] for j in blocks};result['per_block_delta_percent']={str(j):100*(statistics.mean(a[k] for k in per[j])/statistics.mean(b[k] for k in per[j])-1) for j in blocks}
    if len(blocks)<3:return dict(result,ci95_low=None,ci95_high=None,ci99_low=None,ci99_high=None,interval_includes_zero=None)
    rng=random.Random(7331611);boot=[]
    for _ in range(iterations):
        chosen=[]
        for j in rng.choices(blocks,k=len(blocks)):chosen.extend(rng.choices(per[j],k=len(per[j])))
        boot.append(100*(sum(a[k] for k in chosen)/sum(b[k] for k in chosen)-1))
    boot.sort();lo,hi=boot[int(iterations*.025)],boot[int(iterations*.975)-1]
    return dict(result,ci95_low=lo,ci95_high=hi,ci99_low=boot[int(iterations*.005)],ci99_high=boot[int(iterations*.995)-1],interval_includes_zero=lo<=0<=hi)

def unique_symbols(path):
    if not path.exists():return {}
    grouped=collections.defaultdict(list)
    for s in read(path):grouped[s['symbol']].append(s)
    return {name:values[0] for name,values in grouped.items() if len(values)==1}

def profile_folder(case):
    if case and (case/'profile-extended/summary.json').exists():return case/'profile-extended'
    return case/'profile' if case else None

def mnemonic_map(file):
    if not file.exists():return {}
    out={};name=None
    for line in file.read_text().splitlines():
        m=re.match(r'^[0-9a-f]+ <(.+)>:',line)
        if m:name=m[1];out[name]=[]
        elif name:
            m=re.match(r'^\s*[0-9a-f]+:\s+([a-z][a-z0-9.]*)\b',line)
            if m:out[name].append(m[1])
    return out

def analysis(paths,out):
    out=Path(out);out.mkdir(parents=True,exist_ok=True);models={};origins={};C=collections.defaultdict(list);R=collections.defaultdict(list)
    attempts=[]
    for folder in paths:
        folder=Path(folder)
        if (folder/'EXCLUDED.json').exists():raise StudyError('Explicitly excluded diagnostic cohort: '+str(folder)+'. Read EXCLUDED.json; use the clean repeat.')
        for m in read(folder/'models.json'):
            models[m['id']]=m;origins[m['id']]=folder/m['id'];attempts.append(dict(run=folder.name,**m))
    for folder in paths:
        folder=Path(folder)
        for r in lines(folder/'compilation.jsonl'):
            if r['status']=='passed' and origins[r['id']].parent==folder:C[r['id']].append(r)
        for r in lines(folder/'runtime.jsonl'):
            if r['status']=='passed' and r['sample']>=0 and origins[r['id']].parent==folder:R[r['id']].append(r)
    write(out/'case-attempts.json',attempts)
    cfg=read(EXT/'profiling.json');rows=[];function_rows=[];profiles=[];hot_list=[];process_attribution=[]
    for w in cfg['initial_workloads']+cfg['additional_workloads']:
        base=w+'_greedy';basefolder=origins.get(base);baseprofdir=profile_folder(basefolder);baseprofile=read(baseprofdir/'summary.json') if baseprofdir and (baseprofdir/'summary.json').exists() else None;baseline_samples=[]
        if baseprofile:
            profiles.append(dict(workload=w,**baseprofile))
            if baseprofile.get('status')=='profiled':hot_list.extend(dict(workload=w,**h) for h in baseprofile.get('hot_functions') or [])
            archive=baseprofdir/'decoded-samples.json.gz'
            if archive.exists():
                samples=json.loads(gzip.decompress(archive.read_bytes()))['samples'];baseline_samples=samples;plan=read(basefolder/'batch-plan.json');exe=Path(plan['command'][0]).name;app_process=[s for s in samples if s['comm'].strip()==exe[:15]]
                counts=collections.Counter((s['frames'][0]['dso'],s['frames'][0]['symbol']) for s in app_process if s['frames'])
                rankings=[dict(dso=d,symbol=n,samples=c,application_process_self_share=100*c/len(app_process) if app_process else None) for (d,n),c in counts.most_common()]
                process_attribution.append(dict(workload=w,application_process_samples=len(app_process),driver_or_other_samples=len(samples)-len(app_process),classification='exact executable basename truncated to Linux 15-character comm; valid for these non-renaming workloads; not a general arbitrary-program process-tree classifier',rankings=rankings))
        base_symbols=unique_symbols(basefolder/'symbols.json') if basefolder else {};rank={r['symbol']:r for r in (baseprofile or {}).get('rankings',[]) if r['is_application']};hot={r['symbol'] for r in (baseprofile or {}).get('hot_functions') or []} if baseprofile and baseprofile.get('status')=='profiled' else set();bm=mnemonic_map(basefolder/'disassembly.txt') if basefolder else {}
        demangle=read(basefolder/'demangled.json') if basefolder and (basefolder/'demangled.json').exists() else {}
        for policy in POLICIES:
            id=w+'_'+policy['id'];m=models.get(id,{});folder=origins.get(id);cs=C[id];rs=R[id];row=dict(workload=w,policy=policy['id'],status=m.get('status','not_run'),profile_status=m.get('profile_status','not_run'))
            plan=read(folder/'batch-plan.json') if folder and (folder/'batch-plan.json').exists() else {};reps=plan.get('repetitions',1);row['batch_repetitions']=reps
            for key in ('build_seconds','ra_seconds','search_seconds','peak_rss_kib','runtime_seconds'):
                vals=[r[key]/reps if key=='runtime_seconds' else r[key] for r in (rs if key=='runtime_seconds' else cs) if r.get(key) is not None];row.update({key+'_'+k:v for k,v in stats(vals).items()})
            row.update(m.get('code',{}));row['code_equal_greedy']=bool(row.get('executable_code_sha256')==models.get(base,{}).get('code',{}).get('executable_code_sha256')) if row.get('executable_code_sha256') else None
            for name,source,key,denom in [('runtime',R,'runtime_seconds',reps),('compile',C,'build_seconds',1)]:
                mine={(r['block'],r['sample']):r[key]/denom for r in source[id] if r.get(key) is not None};other={(r['block'],r['sample']):r[key]/denom for r in source[base] if r.get(key) is not None};comparison=paired_blocks(mine,other)
                row.update({name+'_'+k:v for k,v in comparison.items()})
            expected_c=m.get('expected_compile_samples',10);row['expected_compile_samples']=expected_c;row['compile_precision']='resource-limited pilot' if expected_c<10 else 'full'
            complete=len(cs)==expected_c and len(rs)==30 and row['runtime_blocks']==3 and row['runtime_pairs']==30 and row['compile_pairs']==expected_c and len(C[base])==expected_c and len(R[base])==30 and m.get('status')=='complete' and models.get(base,{}).get('status')=='complete';row['comparable_complete']=complete
            if m.get('status')=='complete' and not complete:row['status']='incomplete_samples'
            row['break_even_executions']=None
            if complete and expected_c>=10 and not row['code_equal_greedy'] and row.get('runtime_ci99_high') is not None and row['runtime_ci99_high']<0 and all(v<0 for v in row['runtime_per_block_delta_percent'].values()):
                extra=row['build_seconds_mean']-statistics.mean(r['build_seconds'] for r in C[base]);saving=-row['runtime_delta_seconds'];row['break_even_executions']=max(0,math.ceil(extra/saving)) if saving>0 else None
            profdir=profile_folder(folder);profile=read(profdir/'summary.json') if profdir and (profdir/'summary.json').exists() else {};row['profile_status']=profile.get('status',row['profile_status']);row['profile_source']=profdir.name if profdir else None
            if row['status']=='output_or_exit_mismatch' and profdir and profdir.name=='profile-extended' and profile.get('status')=='profiled':row['original_status']=row['status'];row['status']='reference_repaired_profile_only'
            profplan=read(folder/'profile-extended-plan.json') if folder and (folder/'profile-extended-plan.json').exists() else read(folder/'profile-plan.json') if folder and (folder/'profile-plan.json').exists() else plan;prof_reps=profplan.get('repetitions',reps);profmean=profile.get('profiled_batch_seconds');row['profile_overhead_percent']=100*((profmean/prof_reps)/row['runtime_seconds_mean']-1) if profmean and row.get('runtime_seconds_mean') else None
            rows.append(row)
            if not folder or not policy['trigger']:continue
            ledger=read(folder/'functions.json') if (folder/'functions.json').exists() else [];by=collections.defaultdict(list)
            for f in ledger:by[f['llvm_function']].append(f)
            own=unique_symbols(folder/'symbols.json');mm=mnemonic_map(folder/'disassembly.txt');observed={r['symbol']:r for r in profile.get('rankings',[]) if r['is_application']}
            # Processed function records include absent/ambiguous linked symbols;
            # do not silently turn these into successful hot-function matches.
            for name in sorted(set(by)|hot):
                matches=by[name];verified=len(matches)==1 and matches[0]['association']=='exact_unique_symbol';f=matches[0] if verified else None;x,y=own.get(name),base_symbols.get(name)
                aliases=[s for s in own.values() if x and s['address']==x['address']]
                basealiases=[s for s in base_symbols.values() if y and s['address']==y['address']]
                if len(aliases)>1 or len(basealiases)>1:verified=False;f=None
                rec=f['allocator'] if f else {};metric=[]
                for c in cs:
                    rsym=[r for j in c.get('jobs',[]) if j.get('benchmark_source') for r in j.get('records',[]) if r['function']==name]
                    if len(rsym)==1:metric.append(rsym[0])
                fn=dict(workload=w,policy=policy['id'],symbol=name,demangled=demangle.get(name,name),baseline_samples=rank.get(name,{}).get('samples',0),baseline_app_share=rank.get(name,{}).get('app_self_sample_percent',0) if baseprofile and baseprofile.get('status')=='profiled' else None,baseline_all_user_share=rank.get(name,{}).get('all_user_self_sample_percent',0),baseline_hot=name in hot,chess_app_share=observed.get(name,{}).get('app_self_sample_percent',0) if profile.get('status')=='profiled' else None,mapping='verified_unique_symbol' if verified else 'ambiguous_or_absent',translation_unit=f['translation_unit'] if f else None,object=f['object'] if f else None,source=x['source_location'] if x else None,searched=rec.get('searches',0)>0 if f else None,searches=rec.get('searches',0) if f else None,nodes=rec.get('nodes',0) if f else None,logical_work=rec.get('logical_work',0) if f else None,evictions=rec.get('evictions',0) if f else None,splits=rec.get('splits',0) if f else None,spill_actions=rec.get('spill_actions',0) if f else None,final_stores=rec.get('final_stores',0) if f else None if f else None,final_reloads=rec.get('final_reloads',0) if f else None if f else None,mean_search_seconds=statistics.mean(r['search_seconds'] for r in metric) if metric else None,search_time_samples=len(metric),baseline_bytes=y['bytes'] if y else None,chess_bytes=x['bytes'] if x else None,baseline_instructions=y['instructions'] if y else None,chess_instructions=x['instructions'] if x else None,code_equal=bool(x['code_sha256']==y['code_sha256']) if x and y and x.get('code_sha256') and y.get('code_sha256') else None,mnemonic_sequence_equal=mm.get(name)==bm.get(name) if name in mm and name in bm else None,per_function_runtime=None,llvm_tu_spill_reload_attribution='TU statistics retained in raw compiler jobs; not assigned to function',llvm_pressure=None,llvm_interference_edges=None)
                address_ok=address_bad=0
                for sample in baseline_samples:
                    leaf=sample['frames'][0] if sample['frames'] else None
                    if leaf and leaf['symbol']==name and leaf['dso'] in {r['dso'] for r in (baseprofile or {}).get('rankings',[]) if r['is_application']}:
                        off=re.search(r'\+0x([0-9a-fA-F]+)$',leaf['symbol_with_offset']);offset=int(off[1],16) if off else 0
                        if y and 0<=offset<y['bytes']:address_ok+=1
                        else:address_bad+=1
                fn.update(address_validated_samples=address_ok,address_outside_or_unmapped_samples=address_bad,mean_native_split_seconds=statistics.mean(r.get('split_seconds',0) for r in metric) if metric else None,mean_native_spill_seconds=statistics.mean(r.get('spill_seconds',0) for r in metric) if metric else None)
                if address_bad and fn['mapping']=='verified_unique_symbol':fn['mapping']='unique_symbol_with_sample_address_ambiguity'
                function_rows.append(fn)
    planned=cfg['initial_workloads']+cfg['additional_workloads'];sets={p['id']:{r['workload'] for r in rows if r['policy']==p['id'] and r['comparable_complete']} for p in POLICIES[1:]};common=set.intersection(*sets.values())
    geomeans=[]
    for p in POLICIES[1:]:
        included=sorted(common);ratios=[r['runtime_speedup'] for r in rows if r['policy']==p['id'] and r['workload'] in common]
        geomeans.append(dict(policy=p['id'],included_common_workloads=included,excluded_planned_workloads=sorted(set(planned)-common),geomean_greedy_over_chess=math.exp(sum(math.log(x) for x in ratios)/len(ratios)) if ratios else None,definition='same complete comparable workload intersection for all three chess policies; exploratory, no incomplete cases silently aggregated'))
    write(out/'geomeans.json',geomeans)
    codegroups=collections.defaultdict(list)
    for r in rows:
        if r.get('executable_code_sha256'):codegroups[(r['workload'],r['executable_code_sha256'])].append(r['policy'])
    write(out/'code-equivalence-groups.json',[dict(workload=w,code_sha256=h,policies=ps) for (w,h),ps in sorted(codegroups.items()) if len(ps)>1])
    effort=[]
    for r in rows:
        if r['policy']=='greedy':continue
        fs=[f for f in function_rows if f['workload']==r['workload'] and f['policy']==r['policy']]
        mapped=[f for f in fs if f['mapping']=='verified_unique_symbol' and f['baseline_app_share'] is not None and f['mean_search_seconds'] is not None]
        hot_time=sum(f['mean_search_seconds'] for f in mapped if f['baseline_hot']);below_time=sum(f['mean_search_seconds'] for f in mapped if not f['baseline_hot']);total=r.get('search_seconds_mean')
        effort.append(dict(workload=r['workload'],policy=r['policy'],hot_search_seconds=hot_time if total is not None else None,below_threshold_search_seconds=below_time if total is not None else None,unattributed_search_seconds=max(0,total-hot_time-below_time) if total is not None else None,total_search_seconds=total,hot_fraction=hot_time/total if total else None,mapped_functions=len(mapped),ambiguous_or_absent_functions=sum(f['mapping']!='verified_unique_symbol' for f in fs),definition='per-function native search timer averaged over clean compilation samples; not all RA/compile overhead; below threshold is not proof of coldness'))
    write(out/'effort.json',effort);csv_file(out/'effort.csv',effort);write(out/'process-attribution.json',process_attribution)
    allhot=[dict(workload=p['workload'],**r) for p in profiles for r in p.get('rankings',[]) if r['all_user_self_sample_percent']>=5];write(out/'all-user-hot-functions.json',allhot);csv_file(out/'all-user-hot-functions.csv',allhot)
    write(out/'summary.json',rows);csv_file(out/'summary.csv',rows);write(out/'functions.json',function_rows);csv_file(out/'functions.csv',function_rows);write(out/'baseline-profiles.json',profiles);write(out/'hot-functions.json',hot_list);csv_file(out/'hot-functions.csv',hot_list)
    text=['# Multi-block observations','', 'Runtime is seconds per original program invocation, averaged within each batch. A batch is one observation. Intervals use paired hierarchical bootstrap: resample the three blocks, then matched rounds within each sampled block (10,000 deterministic draws). Three sequential blocks on one host are not three independent machines/days. Comparisons are exploratory and unadjusted for multiplicity.','', '|Workload|Policy|Status|Runtime n|Mean (s)|SD (s)|Runtime change (%)|95% interval (%)|Compile n|Build mean (s)|Compile change (%)|','|---|---|---|---:|---:|---:|---:|---|---:|---:|---:|']
    def fmt(x):return 'NA' if x is None else f'{x:.6g}' if isinstance(x,(int,float)) else str(x)
    for r in rows:
        ci='NA' if r.get('runtime_ci95_low') is None else f'[{r["runtime_ci95_low"]:.3f}, {r["runtime_ci95_high"]:.3f}]'
        text.append('|'+ '|'.join([r['workload'],r['policy'],r['status'],fmt(r['runtime_seconds_n']),fmt(r['runtime_seconds_mean']),fmt(r['runtime_seconds_sd']),fmt(r['runtime_delta_percent']),ci,fmt(r['build_seconds_n']),fmt(r['build_seconds_mean']),fmt(r['compile_delta_percent'])])+'|')
    (out/'TABLES.md').write_text('\n'.join(text)+'\n');figures(out,rows,function_rows,profiles)
    print('ANALYSIS',out)

def figures(out,rows,functions,profiles):
    os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'build/hot-function-matplotlib'))
    import matplotlib;matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    import numpy as np
    from matplotlib.colors import TwoSlopeNorm,LogNorm,LinearSegmentedColormap
    plt.rcParams.update({'font.size':9,'svg.hashsalt':'hot-functions-v1','pdf.fonttype':42,'ps.fonttype':42})
    dest=out/'figures';dest.mkdir(exist_ok=True)
    def save(fig,name):
        for ext in ('png','svg','pdf'):fig.savefig(dest/(name+'.'+ext),dpi=200,bbox_inches='tight',pad_inches=.1,metadata={'Date':None} if ext=='svg' else {'CreationDate':None,'ModDate':None} if ext=='pdf' else None)
        plt.close(fig)
    good=[p for p in profiles if p['status']=='profiled']
    if good:
        def draw_distribution(ax,p):
            top=[r for r in p['rankings'] if r['is_application']][:20];other=max(0,100-sum(r['app_self_sample_percent'] for r in top));labels=[f'F{i+1:02}: '+(r['symbol'] if len(r['symbol'])<30 else r['symbol'][:26]+'…') for i,r in enumerate(top)]+['Other application symbols'];vals=[r['app_self_sample_percent'] for r in top]+[other]
            ax.barh(range(len(vals)),vals,color=['#0072B2' if v>=5 else '#999999' for v in vals]);ax.set_yticks(range(len(vals)),labels,fontsize=8);ax.invert_yaxis();ax.axvline(5,color='black',ls='--',lw=.8);ax.set_xlabel('Application self-sample share (%)');ax.set_title(p['workload']+f'\napp {p["application_samples"]}/{p["total_samples"]} all-user samples')
        nc=min(3,len(good));nr=math.ceil(len(good)/nc)
        fig,axes=plt.subplots(nr,nc,figsize=(6*nc,5*nr),squeeze=False,layout='constrained')
        for ax,p in zip(axes.flat,good):draw_distribution(ax,p)
        for ax in list(axes.flat)[len(good):]:ax.set_visible(False)
        fig.suptitle('A · Fixed Greedy baseline profiles; dashed threshold = 5%\nOther excludes shared libraries/driver; full names/rankings in CSV',fontsize=11);save(fig,'A_baseline_hot_functions')
        for p in good:
            fig,ax=plt.subplots(figsize=(8,5),layout='constrained');draw_distribution(ax,p);save(fig,'A_'+p['workload'])
    hot=[f for f in functions if f['baseline_hot']];ps=[p['id'] for p in POLICIES[1:]];names=list(dict.fromkeys((f['workload'],f['symbol']) for f in hot))
    ranks={(p['workload'],r['symbol']):i+1 for p in profiles for i,r in enumerate([r for r in p.get('rankings',[]) if r['is_application']])}
    names.sort(key=lambda pair:([p['workload'] for p in profiles].index(pair[0]),ranks.get(pair,999)))
    if names:
        matrix=np.full((len(names),len(ps)*3),np.nan);labels=np.full(matrix.shape,'?',dtype=object)
        for i,(w,n) in enumerate(names):
            for j,p in enumerate(ps):
                f=next((f for f in hot if (f['workload'],f['symbol'],f['policy'])==(w,n,p)),None)
                if not f:continue
                for k,key in enumerate(('searches','nodes')):
                    v=f[key]
                    if v is not None:matrix[i,j*3+k]=math.log1p(v);labels[i,j*3+k]=str(v)
                if f['code_equal'] is not None:matrix[i,j*3+2]=0 if f['code_equal'] else 1;labels[i,j*3+2]='=' if f['code_equal'] else 'diff'
        for j in range(matrix.shape[1]):
            finite=matrix[:,j][np.isfinite(matrix[:,j])]
            if len(finite) and finite.max()>0:matrix[:,j]/=finite.max()
        fig,ax=plt.subplots(figsize=(13,max(4,.30*len(names)+1.8)),layout='constrained');ax.imshow(np.ma.masked_invalid(matrix),cmap='Blues',vmin=0,vmax=1,aspect='auto');ax.set_yticks(range(len(names)),[w.replace('llvm_','')+f': F{ranks.get((w,n),0):02} '+(n if len(n)<28 else n[:25]+'…') for w,n in names],fontsize=7);ax.set_xticks(range(len(ps)*3),[p.replace('conflict_','')+'\n'+k for p in ps for k in ['searches','nodes','code vs Greedy']],fontsize=7)
        for i in range(len(names)):
            for j in range(len(ps)*3):ax.text(j,i,labels[i,j],ha='center',va='center',fontsize=7,color='white' if np.isfinite(matrix[i,j]) and matrix[i,j]>.6 else 'black')
        ax.set_title('B · Baseline-selected hot machine functions\nColor normalized within columns; code “diff” is not a speedup; ? = unmapped');save(fig,'B_hot_allocation')
        for workload in dict.fromkeys(w for w,n in names):
            indices=[i for i,(w,n) in enumerate(names) if w==workload];sub=matrix[indices,:].copy()
            for j in range(sub.shape[1]):
                valid=sub[:,j][np.isfinite(sub[:,j])]
                if len(valid) and valid.max()>0:sub[:,j]/=valid.max()
            fig,ax=plt.subplots(figsize=(10,max(3,.40*len(indices)+1.7)),layout='constrained');ax.imshow(np.ma.masked_invalid(sub),cmap='Blues',vmin=0,vmax=1,aspect='auto')
            ax.set_yticks(range(len(indices)),[f'F{ranks.get(names[i],0):02}: '+names[i][1][:25] for i in indices],fontsize=9);ax.set_xticks(range(len(ps)*3),[p.replace('conflict_','')+'\n'+k for p in ps for k in ['searches','nodes','code']],fontsize=8)
            for ii,i in enumerate(indices):
                for j in range(sub.shape[1]):ax.text(j,ii,labels[i,j],ha='center',va='center',fontsize=10,color='white' if np.isfinite(sub[ii,j]) and sub[ii,j]>.6 else 'black')
            ax.set_title(workload+' · Hot functions; = byte-identical, diff byte-different, ? unknown\nColor normalized within each shown column; full symbols in CSV',fontsize=10);save(fig,'B_'+workload)
    ws=read(EXT/'profiling.json')['initial_workloads']+read(EXT/'profiling.json')['additional_workloads'];allp=[p['id'] for p in POLICIES]
    for name,metric,title in [('C_runtime','runtime','C · Unprofiled whole-program mean runtime vs Greedy'),('D_compilation','compile','D · Clean build mean time / Greedy')]:
        vals=np.full((len(ws),len(allp)),np.nan);labels=np.full(vals.shape,'not measured',dtype=object)
        for i,w in enumerate(ws):
            for j,p in enumerate(allp):
                r=next(r for r in rows if r['workload']==w and r['policy']==p);v=r.get(metric+'_delta_percent')
                if 'timeout' in r['status']:labels[i,j]='timeout\nno valid timing'
                elif r['status']=='no_valid_experimental_configuration':labels[i,j]='no supported chess\nnot timed'
                elif r['status']=='reference_repaired_profile_only':labels[i,j]='profile only\nreference repaired'
                elif r['status']=='verified':labels[i,j]='verified/profiled\nnot timed'
                if v is not None and r['comparable_complete']:
                    vals[i,j]=v if metric=='runtime' else 1+v/100
                    lo,hi=r.get(metric+'_ci95_low'),r.get(metric+'_ci95_high');labels[i,j]=f'{v:+.2f}%\n[{lo:+.2f},{hi:+.2f}]' if metric=='runtime' and lo is not None else f'{1+v/100:.2f}×'
                    if metric=='runtime' and r.get('code_equal_greedy') and p!='greedy':labels[i,j]+='\n=same code'
        fig,ax=plt.subplots(figsize=(8,6),layout='constrained')
        if metric=='runtime':vmax=max(1,np.nanmax(np.abs(vals))) if np.isfinite(vals).any() else 1;im=ax.imshow(np.ma.masked_invalid(vals),cmap=LinearSegmentedColormap.from_list('runtime_delta',['#218b45','#fafafa','#c7302f']),norm=TwoSlopeNorm(0,-vmax,vmax),aspect='auto')
        else:finite=vals[np.isfinite(vals)];im=ax.imshow(np.ma.masked_invalid(vals),cmap='YlOrRd',norm=LogNorm(min(.95,float(finite.min())) if len(finite) else .95,max(1.1,float(finite.max())) if len(finite) else 1.1),aspect='auto')
        ax.set_facecolor('#eeeeee');ax.set_yticks(range(len(ws)),[w.replace('llvm_','') for w in ws]);ax.set_xticks(range(len(allp)),[p.replace('conflict_','') for p in allp]);ax.set_title(title+('\nnegative/green = faster; brackets = hierarchical 95% CI; exploratory' if metric=='runtime' else '\nlog color scale; values printed; helpers/configuration excluded'),fontsize=10)
        for i in range(len(ws)):
            for j in range(len(allp)):
                txt=labels[i,j]
                if j==0 and np.isfinite(vals[i,j]):txt='0% (reference)' if metric=='runtime' else '1.00× (reference)'
                white=np.isfinite(vals[i,j]) and (abs(vals[i,j])>vmax*.65 if metric=='runtime' else im.norm(vals[i,j])>.65)
                ax.text(j,i,txt,ha='center',va='center',fontsize=8,color='white' if white else 'black')
        fig.colorbar(im,ax=ax,shrink=.8);save(fig,name)
    observed=[f for f in functions if f['baseline_app_share'] is not None and f['mean_search_seconds'] is not None]
    if observed:
        fig,axes=plt.subplots(1,3,figsize=(14,4.5),layout='constrained')
        for ax,p in zip(axes,ps):
            fs=[f for f in observed if f['policy']==p];ax.scatter([max(f['mean_search_seconds']*1000,.0001) for f in fs],[f['baseline_app_share'] for f in fs],c=['#D55E00' if f['baseline_hot'] else '#0072B2' for f in fs],alpha=.75);ax.axhline(5,color='gray',ls='--');ax.set_xscale('log');ax.set_xlabel('Mean native search time (ms, log; zero at 0.0001)');ax.set_ylabel('Baseline application self-sample share (%)');ax.set_title(p.replace('conflict_',''))
            expensive=sorted([f for f in fs if not f['baseline_hot']],key=lambda f:-f['mean_search_seconds'])[:2]
            for f in expensive:ax.annotate(f['symbol'][:22],(max(f['mean_search_seconds']*1000,.0001),f['baseline_app_share']),fontsize=7,xytext=(-4,7),ha='right',textcoords='offset points')
        fig.suptitle('E · Profiling relevance versus search effort\norange = ≥5% baseline samples; blue = below threshold, not proof of coldness');save(fig,'E_hotness_search_work')
        for policy in ps:
            fs=[f for f in observed if f['policy']==policy];fig,ax=plt.subplots(figsize=(6,4.5),layout='constrained')
            ax.scatter([max(f['mean_search_seconds']*1000,.0001) for f in fs],[f['baseline_app_share'] for f in fs],c=['#D55E00' if f['baseline_hot'] else '#0072B2' for f in fs],alpha=.75);ax.axhline(5,color='gray',ls='--');ax.set_xscale('log');ax.set_xlabel('Mean native search time (ms; zero at 0.0001)');ax.set_ylabel('Baseline application self-sample share (%)');ax.set_title(policy+'\nOrange ≥5%; below threshold does not prove coldness',fontsize=10)
            for f in sorted([f for f in fs if not f['baseline_hot']],key=lambda f:-f['mean_search_seconds'])[:2]:ax.annotate(f['symbol'][:25],(max(f['mean_search_seconds']*1000,.0001),f['baseline_app_share']),fontsize=8,xytext=(-4,7),ha='right',textcoords='offset points')
            save(fig,'E_'+policy)
    complete=[r for r in rows if r['comparable_complete'] and r['policy']!='greedy'];chosen=[]
    for role,sorted_rows in [('lowest observed runtime change',sorted(complete,key=lambda r:r['runtime_delta_percent'])),('closest to zero',sorted(complete,key=lambda r:abs(r['runtime_delta_percent']))),('highest observed runtime change',sorted(complete,key=lambda r:-r['runtime_delta_percent']))]:
        if sorted_rows:chosen.append(dict(role=role,**sorted_rows[0]))
    write(out/'selected-cases.json',chosen)
    if chosen:
        fig,axes=plt.subplots(1,len(chosen),figsize=(5*len(chosen),4),squeeze=False,layout='constrained')
        for ax,r in zip(axes[0],chosen):
            v=r['runtime_delta_percent'];lo,hi=r['runtime_ci95_low'],r['runtime_ci95_high'];ax.errorbar([0],[v],yerr=[[v-lo],[hi-v]] if lo is not None else None,fmt='o',capsize=4,color='#0072B2');ax.axhline(0,color='gray');ax.set_xticks([]);ax.set_ylabel('Whole-program runtime change (%)');ax.set_title(r['role']+'\n'+r['workload']+'\n'+r['policy'].replace('conflict_',''),fontsize=9);fs=[f for f in functions if f['workload']==r['workload'] and f['policy']==r['policy'] and f['baseline_hot']];note=f'Build: {1+r["compile_delta_percent"]/100:.2f}× Greedy\nHot functions: {len(fs)}; byte-different: {sum(f["code_equal"] is False for f in fs)}\nWhole executable code equal: {r["code_equal_greedy"]}';ax.text(.03,.03,note,transform=ax.transAxes,fontsize=8,va='bottom')
        fig.suptitle('F · Prespecified descriptive case selection; these are not confirmed winners/losers');save(fig,'F_selected_cases')

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('runs',type=Path,nargs='+');p.add_argument('--output',type=Path,default=EXT/'analysis');a=p.parse_args();analysis(a.runs,a.output)
