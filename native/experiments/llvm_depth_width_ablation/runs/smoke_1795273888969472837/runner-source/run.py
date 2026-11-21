#!/usr/bin/env python3
"""Single entry point: dependency checks, preflight, interleaved study, analysis."""
from support import *
import argparse,time,random,statistics,re,sys
PRESETS=('smoke','pilot','full')

def parse_args(argv=None):
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--preset',choices=PRESETS,default='smoke');p.add_argument('--manifest',type=Path,default=EXP/'study.json');p.add_argument('--cpu',default='auto');p.add_argument('--process-limit',type=float,default=180)
    p.add_argument('--fresh-stock',action='store_true');p.add_argument('--build-only',action='store_true');p.add_argument('--jobs',type=int,choices=(1,2,4),default=2)
    p.add_argument('--dry-run',action='store_true');p.add_argument('--reuse-preflight',type=Path);p.add_argument('--analyze-only',type=Path);p.add_argument('--no-analysis',action='store_true')
    a=p.parse_args(argv)
    if a.process_limit<=0:p.error('--process-limit must be positive')
    return a

def phase_failure(p):
    if p.returncode==124:return 'timeout'
    if re.search(r'Bad machine code|MachineVerifier|LLVM ERROR.*verif|Found [0-9]+ machine code errors',p.stderr,re.I):return 'verifier_failure'
    if 'no legal hybrid action' in p.stderr:return 'unsupported_allocation'
    return 'compilation_failure'

def text_hash(tc,obj,dest):
    p=run(['objcopy','--dump-section','.text='+str(dest),obj]);
    if p.returncode:raise StudyError('Could not extract .text: '+p.stderr)
    return sha(dest)

def cpp_smoke(tc,d,out,art,limit):
    rows=[]
    body='int main(){volatile unsigned x=0;for(unsigned i=1;i<=20;++i)x=x+i;return x!=210;}\n'
    for lang in ('c','cpp'):
        src=art/('input-smoke.'+lang);src.write_text(body)
        for hybrid in (False,True):
            exe=art/f'input-smoke-{lang}-{hybrid}';case=dict(trigger='conflict',risk='sum',mode='forced',depth=2,width=3,quiescence=2) if hybrid else dict(trigger=None)
            cmd=[tc['clang'] if hybrid else tc['stock_clang'],*flags(d,tc),*options(case),'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc',src,'-o',exe]
            p=run(cmd,timeout=limit);row=dict(language=lang,hybrid=hybrid,command=list(map(str,cmd)),compile_returncode=p.returncode,stderr=p.stderr)
            if p.returncode==0:r=run([exe],timeout=limit);row.update(execute_returncode=r.returncode,passed=r.returncode==0)
            else:row['passed']=False
            rows.append(row)
    (out/'input-smoke.json').write_text(json.dumps(rows,indent=2)+'\n')
    if not all(r['passed'] for r in rows):raise StudyError('Minimal C/C++ smoke failed; inspect '+str(out/'input-smoke.json'))

def main(argv=None):
    args=parse_args(argv)
    if args.analyze_only:
        from analyze import analyze
        analyze(args.analyze_only.resolve());return
    d=load_study(args.manifest);cases=matrix(d,args.preset);params=d['presets'][args.preset]
    if args.preset=='full' and (params['compile_samples']<5 or params['runtime_samples']<12 or params['warmups']<2):raise StudyError('Full preset requires >=5 compile, >=12 runtime and >=2 warmup samples.')
    if args.dry_run:print(json.dumps(dict(preset=args.preset,samples=params,cases=cases),indent=2));return
    if sys.version_info<(3,12):raise StudyError('Python >=3.12 is required (including safe archive extraction); see README.')
    require_commands(['git','gcc','g++','objcopy','readelf','cmake','ninja','/usr/bin/time'])
    check_cmake()
    if platform.machine() not in ('x86_64','AMD64'):raise StudyError('This LLVM experiment currently requires x86_64 Linux.')
    if args.fresh_stock:
        from build import build
        tc=build(args.jobs)
    else:tc=toolchain()
    if args.build_only:print(json.dumps(tc,indent=2));return
    cpu=cpu_choice(args.cpu);allowed=sorted(os.sched_getaffinity(0));os.sched_setaffinity(0,{cpu});preserved()
    stamp=str(time.time_ns());out=EXP/'runs'/f'{args.preset}_{stamp}';out.mkdir(parents=True);art=ROOT/'build/depth-width-runs'/stamp;art.mkdir(parents=True)
    wmap={w['id']:w for w in d['workloads']};rng=random.Random(d['random_seed'])
    config=dict(preset=args.preset,parameters=params,cpu=cpu,original_allowed_cpus=allowed,process_limit_seconds=args.process_limit,manifest=d,matrix=cases,toolchain=tc,git_revision=run(['git','rev-parse','HEAD']).stdout.strip(),base_allocator_commit=BASE,llvm_source_revision=LLVM,patch_sha256=sha(E2/'llvm-21.1.0-hybrid.patch'),source_sha256={w['id']:sha(w['resolved_sources'][0]) for w in d['workloads']},driver_sha256=sha(EXP/'workloads/driver.c'),gcc_sha256=sha(shutil.which('gcc')),runtime_input_seeds=list(range(7331,7347)),script_sha256={p.name:sha(p) for p in Path(__file__).parent.glob('*.py')},artifacts=str(art),random_seed=d['random_seed'],reuse_preflight=str(args.reuse_preflight) if args.reuse_preflight else None)
    (out/'configuration.json').write_text(json.dumps(config,indent=2)+'\n');(out/'environment-before.json').write_text(json.dumps(environment(tc),indent=2)+'\n');(out/'status.json').write_text(json.dumps(dict(status='running',phase='preflight'))+'\n')
    snapshot=out/'runner-source';snapshot.mkdir()
    for p in Path(__file__).parent.glob('*.py'):shutil.copy2(p,snapshot/p.name)
    shutil.copy2(E2/'tools/common.py',snapshot/'exp2-common.py')
    config['reused_support_sha256']=sha(E2/'tools/common.py')
    config['allocator_source_sha256']={str(p.relative_to(ROOT)):sha(p) for p in (ROOT/'native/hybrid').glob('*') if p.is_file()}
    config['manifest_sha256']=sha(args.manifest)
    (out/'configuration.json').write_text(json.dumps(config,indent=2)+'\n')
    cpp_smoke(tc,d,out,art,args.process_limit)
    driver=art/'driver.o';p=run(['gcc',d['target']['optimization'],'-march='+d['target']['cpu'],'-ffp-contract=off','-c',EXP/'workloads/driver.c','-o',driver]);
    if p.returncode:raise StudyError('Reference driver compilation failed: '+p.stderr)
    refs={}
    for name in {c['workload'] for c in cases}:
        w=wmap[name];obj=art/(name+'_reference.o');cmd=['gcc',d['target']['optimization'],'-march='+d['target']['cpu'],'-fno-tree-vectorize','-ffp-contract=off',*w.get('reference_flags',[]),'-Dkernel=reference_kernel','-c',w['resolved_sources'][0],'-o',obj];p=run(cmd,timeout=args.process_limit)
        if p.returncode:raise StudyError('GCC reference compilation failed: '+p.stderr)
        refs[name]=obj
    previous={}
    if args.reuse_preflight:
        oldpath=args.reuse_preflight.resolve();oc=json.loads((oldpath/'configuration.json').read_text())
        if oc['toolchain']['sha256']!=tc['sha256'] or oc['source_sha256']!=config['source_sha256'] or oc['manifest']['target']!=d['target'] or oc.get('driver_sha256')!=config['driver_sha256'] or oc.get('gcc_sha256')!=config['gcc_sha256']:raise StudyError('Preflight reuse rejected: source/toolchain/target mismatch.')
        previous={m['id']:m for m in json.loads((oldpath/'models.json').read_text()) if m['preflight_status']=='passed'}
    e2path=E2/json.loads((E2/'benchmark-run.json').read_text())['path'];e2models={m['id']:m for m in json.loads((e2path/'models.json').read_text())}
    models=[];jobs=[]
    for c in cases:
        w=wmap[c['workload']];dest=out/c['id'];dest.mkdir();a=art/c['id'];a.mkdir();model=dict(c,preflight_status='running',measurement_status='pending',rounds=w['rounds']);models.append(model)
        compiler=tc['clang'] if c['trigger'] else tc['stock_clang'];base=[compiler,*flags(d,tc,w),*options(c)];obj=a/'preflight.o';exe=a/'preflight-program'
        oldm=previous.get(c['id']);reused=False
        if oldm and oldm.get('preflight_signature')==dict(case=c,source=sha(w['resolved_sources'][0]),compiler_flags=flags(d,tc,w),reference_flags=w.get('reference_flags',[])):
            oldexe=Path(oldm.get('preflight_executable',''))
            if oldexe.is_file() and sha(oldexe)==oldm.get('preflight_executable_sha256'):
                for n in ('kernel.s','kernel.objdump','preflight.stderr','statistics.json'):
                    if (oldpath/c['id']/n).exists():shutil.copy2(oldpath/c['id']/n,dest/n)
                if (oldpath/c['id']/'resources').is_dir():shutil.copytree(oldpath/c['id']/'resources',dest/'resources')
                model.update({k:v for k,v in oldm.items() if k not in ('measurement_status','repetitions')});model.update(measurement_status='pending',reused_preflight_from=str(oldpath));exe=oldexe;reused=True
        if not reused:
            cmd=[compiler,*flags(d,tc,w),*options(c,trace=True,dump=dest/'resources'),'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc','-mllvm','-chess-hybrid-verify-snapshot'] if c['trigger'] else [compiler,*flags(d,tc,w),'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc']
            cmd += ['-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(dest/'statistics.json'),'-c',w['resolved_sources'][0],'-o',obj]
            st=time.perf_counter();p=run(cmd,timeout=args.process_limit);(dest/'preflight.stderr').write_text(p.stderr);rec=records(p.stderr);model.update(preflight_command=list(map(str,cmd)),preflight_wall_seconds=time.perf_counter()-st,preflight_returncode=p.returncode,records=rec)
            if p.returncode==0:
                model['code_sha256']=text_hash(tc,obj,a/'preflight.text');p=run(['gcc',obj,refs[c['workload']],driver,'-o',exe],timeout=args.process_limit)
                if p.returncode==0:
                    p=run([exe,w['rounds'],64],timeout=args.process_limit);model['preflight_output']=p.stdout;model['preflight_execution_stderr']=p.stderr
                    model['preflight_status']='passed' if p.returncode==0 else 'correctness_failure'
                else:model['preflight_status']='link_failure'
                if model['preflight_status']=='passed':
                    check_telemetry(c,rec)
                    # Assembly is a separate verified diagnostic compile outside timers.
                    acmd=[*base,'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc','-S',w['resolved_sources'][0],'-o',dest/'kernel.s'];ap=run(acmd,timeout=args.process_limit)
                    model['assembly_command']=list(map(str,acmd));model['assembly_returncode']=ap.returncode
                    if ap.returncode:model['preflight_status']='assembly_'+phase_failure(ap);(dest/'assembly-failure.stderr').write_text(ap.stderr)
                    else:
                        dis=run([tc['objdump'],'-dr','--no-show-raw-insn',obj]);(dest/'kernel.objdump').write_text(dis.stdout);asm=(dest/'kernel.s').read_text();model.update(instruction_count=sum(bool(re.match(r'^\s*[0-9a-f]+:\s+[a-z][a-z0-9.]*\b',l)) for l in dis.stdout.splitlines()),asm_spill_markers=asm.count('Spill'),asm_reload_markers=asm.count('Reload'),object_bytes=obj.stat().st_size,text_bytes=(a/'preflight.text').stat().st_size,executable_bytes=exe.stat().st_size)
            else:model['preflight_status']=phase_failure(p)
            model.update(preflight_executable=str(exe),preflight_executable_sha256=sha(exe) if exe.exists() else None,preflight_signature=dict(case=c,source=sha(w['resolved_sources'][0]),compiler_flags=flags(d,tc,w),reference_flags=w.get('reference_flags',[])))
        if model['preflight_status']=='passed':
            check_telemetry(c,model['records'])
            if c['control']:
                old=e2models.get(c['workload']+'_'+c['policy'])
                if old:
                    metrics=('decisions_count','assignments','evictions','splits','spill_actions','nodes','pruned','logical_work')
                    behavior={k:model['records'][0].get(k,0)==old['records'][0].get(k,0) for k in metrics}
                    model['experiment2_control_reproduction']=dict(code_identical=model['code_sha256']==old['code_sha256'],behavior_equal=all(behavior.values()),metrics=behavior)
            jobs.append(dict(case=c,w=w,d=dest,a=a,base=base,model=model,exe=exe,good=True))
        else:model['measurement_status']='not_measured_preflight_failed'
        append(out/'preflight.jsonl',model);(out/'models.json').write_text(json.dumps(models,indent=2)+'\n');print('PREFLIGHT',c['id'],model['preflight_status'],'reused' if reused else '',flush=True)
    baseline_ok={j['case']['workload'] for j in jobs if not j['case']['trigger']}
    for j in jobs:
        if j['case']['workload'] not in baseline_ok:j['good']=False;j['model']['measurement_status']='not_measured_no_valid_baseline'
    jobs=[j for j in jobs if j['good']]
    # Calibrate only stock, then use identical batches across every configuration.
    calibration={}
    for j in jobs:
        if j['case']['trigger']:continue
        w=j['w'];obs=[]
        for i in range(3):
            p=run([j['exe'],w['rounds'],w['initial_repetitions']],timeout=args.process_limit)
            if p.returncode:raise StudyError('Stock calibration/checksum failed: '+p.stderr)
            obs.append(dict(stdout=p.stdout,seconds=float(p.stdout.split()[0])))
        reps=max(w['initial_repetitions'],int(w['initial_repetitions']*d['calibration_target_seconds']/statistics.median(x['seconds'] for x in obs))+1);reps=((reps+15)//16)*16
        calibration[w['id']]=dict(pilot=obs,repetitions=reps)
    (out/'calibration.json').write_text(json.dumps(calibration,indent=2)+'\n')
    for j in jobs:j['model']['repetitions']=calibration[j['case']['workload']]['repetitions']
    (out/'status.json').write_text(json.dumps(dict(status='running',phase='compilation'))+'\n')
    for sample in range(params['compile_samples']):
        batch=[j for j in jobs if j['good']];rng.shuffle(batch)
        for j in batch:
            obj=j['a']/f'compile-{sample}.o';tr=j['a']/f'trace-{sample}.json';stfile=j['a']/f'stats-{sample}.json';rss=j['a']/f'rss-{sample}.txt'
            cmd=[*j['base'],'-ftime-trace='+str(tr),'-ftime-trace-granularity=0','-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(stfile),'-c',j['w']['resolved_sources'][0],'-o',obj]
            t=time.perf_counter_ns();p=run(['/usr/bin/time','-f','%M','-o',rss,*cmd],timeout=args.process_limit);elapsed=(time.perf_counter_ns()-t)*1e-9
            row=dict(id=j['case']['id'],sample=sample,returncode=p.returncode,observed_wall_seconds=elapsed,command=list(map(str,cmd)),stderr=p.stderr)
            if p.returncode==0:
                events=json.loads(tr.read_text())['traceEvents'];ra=[e for e in events if e.get('name')=='RunPass' and 'Greedy Register Allocator' in e.get('args',{}).get('detail','') and 'dur' in e]
                if not ra:raise StudyError('RA timer absent for '+j['case']['id'])
                h=text_hash(tc,obj,j['a']/f'text-{sample}.bin')
                if h!=j['model']['code_sha256']:raise StudyError('Machine code changed between verified and timed compile: '+j['case']['id'])
                row.update(status='passed',compile_seconds=elapsed,ra_seconds=sum(e['dur'] for e in ra)*1e-6,peak_rss_kib=int(rss.read_text().strip()),records=records(p.stderr),statistics=json.loads(stfile.read_text()),code_sha256=h)
                check_telemetry(j['case'],row['records'])
                if sample==params['compile_samples']-1:
                    exe=j['a']/'program';link=run(['gcc',obj,refs[j['case']['workload']],driver,'-o',exe],timeout=args.process_limit)
                    if link.returncode:raise StudyError('Measured-object linking failed: '+link.stderr)
                    checked=run([exe,j['w']['rounds'],64],timeout=args.process_limit)
                    if checked.returncode:raise StudyError('Measured executable correctness failed: '+j['case']['id'])
                    j['exe']=exe;j['model']['measurement_status']='compiled'
            else:row['status']=phase_failure(p);j['good']=False;j['model']['measurement_status']=row['status']
            append(out/'compilation.jsonl',row)
        (out/'models.json').write_text(json.dumps(models,indent=2)+'\n');print('COMPILE ROUND',sample+1,'complete',flush=True)
    (out/'status.json').write_text(json.dumps(dict(status='running',phase='runtime'))+'\n')
    for sample in range(-params['warmups'],params['runtime_samples']):
        batch=[j for j in jobs if j['good']];rng.shuffle(batch)
        for j in batch:
            reps=j['model']['repetitions'];cmd=[j['exe'],j['w']['rounds'],reps];p=run(cmd,timeout=args.process_limit);row=dict(id=j['case']['id'],sample=sample,returncode=p.returncode,repetitions=reps,command=list(map(str,cmd)),stdout=p.stdout,stderr=p.stderr)
            if p.returncode==0:seconds,checksum=p.stdout.split();row.update(status='passed',runtime_seconds=float(seconds),checksum=checksum)
            else:row['status']='timeout' if p.returncode==124 else 'correctness_failure';j['good']=False;j['model']['measurement_status']=row['status']
            append(out/'runtime.jsonl',row)
        append(out/'conditions.jsonl',dict(round=sample,environment=environment(tc)));print('RUNTIME ROUND',sample,'complete',flush=True)
    for j in jobs:
        if j['good']:j['model']['measurement_status']='complete'
    (out/'models.json').write_text(json.dumps(models,indent=2)+'\n');(out/'environment-after.json').write_text(json.dumps(environment(tc),indent=2)+'\n');preserved()
    final=dict(status='complete' if all(m['measurement_status']=='complete' for m in models) else 'complete_with_failures',planned_cases=len(cases),completed_cases=sum(m['measurement_status']=='complete' for m in models),parameters=params)
    (out/'COMPLETE.json').write_text(json.dumps(final,indent=2)+'\n');(out/'status.json').write_text(json.dumps(final,indent=2)+'\n');(EXP/(args.preset+'-run.json')).write_text(json.dumps(dict(path=str(out.relative_to(EXP))),indent=2)+'\n');print('RUN',out,flush=True)
    if not args.no_analysis:
        from analyze import analyze
        analyze(out)
if __name__=='__main__':
    try:main()
    except StudyError as e:print('ERROR:',e,file=sys.stderr);sys.exit(2)
