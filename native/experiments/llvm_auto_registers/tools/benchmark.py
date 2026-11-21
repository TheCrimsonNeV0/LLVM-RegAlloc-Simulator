#!/usr/bin/env python3
"""Correctness-gated primary/ablation experiments; every observation is appended."""
import argparse,csv,random,time,shutil,statistics
from common import *
def append(path,row):
    with path.open('a') as f:f.write(json.dumps(row)+'\n')
def code_bytes(obj,dest):
    p=run(['objcopy','--dump-section','.text='+str(dest),obj]);assert p.returncode==0,p.stderr
    return sha(dest)
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--mode',choices=('primary','ablation'),required=True)
    ap.add_argument('--compile-samples',type=int,default=5);ap.add_argument('--runtime-samples',type=int,default=12);ap.add_argument('--warmups',type=int,default=2);ap.add_argument('--cpu',type=int,default=0);args=ap.parse_args()
    assert args.runtime_samples>=10 and args.compile_samples>=3
    validation=json.loads((EXP/'validation/correctness.json').read_text());assert validation['status']=='passed' and validation['complete']
    assert validation['toolchain_sha256']['clang']==sha(BIN/'clang') and validation['toolchain_sha256']['stock_clang']==sha(STOCK/'clang')
    os.sched_setaffinity(0,{args.cpu});rng=random.Random(211611)
    stamp=str(time.time_ns());out=EXP/'runs'/f'{args.mode}_{stamp}';out.mkdir(parents=True)
    artifacts=ROOT/'build/auto-experiments'/stamp;artifacts.mkdir(parents=True)
    (out/'environment-before.json').write_text(json.dumps(environment(),indent=2)+'\n')
    (out/'configuration.json').write_text(json.dumps(dict(arguments=vars(args),flags=FLAGS,toolchain_sha256=validation['toolchain_sha256'],source_revision='3623fe661ae35c6c80ac221f14d85be76aa870f1',git_revision=run(['git','rev-parse','HEAD'],cwd=ROOT).stdout.strip(),random_seed=211611,comparison='resource-equivalent target settings' if args.mode=='primary' else 'INTERNAL per-value candidate-prefix sensitivity; no restricted Greedy comparison'),indent=2)+'\n')
    cases=json.loads((EXP/'workloads/manifest.json').read_text());jobs=[];models=[]
    assert {x['workload'] for x in validation['rows']}=={w['name'] for w in cases}
    assert all(sha(EXP/w['source'])==w['sha256'] for w in cases)
    # Pilot-calibrate batch length using ONLY the validated stock executable.
    # Every policy uses exactly the same repetitions for a given workload.
    if args.mode=='primary':
        calibration={}
        for w in cases:
            exe=ROOT/'build/auto-registers-validation'/(w['name']+'_greedy_k0')
            observations=[]
            for pilot in range(3):
                p=run([exe,w['rounds'],w['repetitions']]);assert p.returncode==0,p.stderr
                observations.append(dict(seconds=float(p.stdout.split()[0]),stdout=p.stdout))
            duration=statistics.median(x['seconds'] for x in observations)
            reps=max(w['repetitions'],int(w['repetitions']*0.05/max(duration,1e-9))+1)
            reps=((reps+15)//16)*16
            calibration[w['name']]=dict(initial_repetitions=w['repetitions'],pilot=observations,repetitions=reps,target_seconds=0.05)
    else:
        primary=EXP/json.loads((EXP/'primary-run.json').read_text())['path']
        assert (primary/'COMPLETE.json').exists()
        calibration=json.loads((primary/'calibration.json').read_text())
    (out/'calibration.json').write_text(json.dumps(calibration,indent=2)+'\n')
    for w in cases:w['repetitions']=calibration[w['name']]['repetitions']
    driver=artifacts/'driver.o';p=run(['gcc','-O2','-march=x86-64-v3','-ffp-contract=off','-c',EXP/'workloads/driver.c','-o',driver]);assert p.returncode==0,p.stderr
    for w in cases:
        ref=artifacts/(w['name']+'_reference.o')
        p=run(['gcc','-O2','-march=x86-64-v3','-fno-tree-vectorize','-ffp-contract=off','-Dkernel=reference_kernel','-c',EXP/w['source'],'-o',ref]);assert p.returncode==0,p.stderr
        choices=[(0,*p) for p in POLICIES] if args.mode=='primary' else [(k,*p) for k in (2,4,8) for p in POLICIES if p[1]]
        for k,name,t,r in choices:
            ident=f'{w["name"]}_{name}_k{k}';d=out/ident;d.mkdir();a=artifacts/ident;a.mkdir()
            compiler=BIN/'clang' if t else STOCK/'clang';base=[compiler,*FLAGS,*options(t,r,k,compact=True)]
            # Detailed metadata, assembly and statistics are collected outside
            # measured compiler samples; compact reporting is used for timings.
            diag=[compiler,*FLAGS,*options(t,r,k,dump=d/'resources'),'-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(d/'diagnostic-stats.json'),'-S',EXP/w['source'],'-o',d/'kernel.s']
            p=run(diag);(d/'diagnostic.stderr').write_text(p.stderr);assert p.returncode==0,(ident,p.stderr)
            rec=records(p.stderr);status='greedy' if not t else rec[0]['status'];assert not t or len(rec)==1
            model=dict(id=ident,workload=w['name'],policy=name,requested_k=k,status=status,records=rec,rounds=w['rounds'],repetitions=w['repetitions'],diagnostic_command=list(map(str,diag)))
            models.append(model)
            jobs.append(dict(w=w,k=k,name=name,t=t,r=r,id=ident,d=d,a=a,base=base,ref=ref,model=model))
    (out/'models.json').write_text(json.dumps(models,indent=2)+'\n')
    # Sequential, randomized/interleaved compilation: no heavy concurrent build.
    for sample in range(args.compile_samples):
        batch=list(jobs);rng.shuffle(batch)
        for j in batch:
            obj=j['a']/f'compile_{sample}.o';trace=j['a']/f'compile_{sample}.trace.json';stats=j['a']/f'compile_{sample}.stats.json';rss=j['a']/f'compile_{sample}.rss'
            cmd=[*j['base'],'-ftime-trace='+str(trace),'-ftime-trace-granularity=0','-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(stats),'-c',EXP/j['w']['source'],'-o',obj]
            started=time.perf_counter_ns();p=run(['/usr/bin/time','-f','%M','-o',rss,*cmd]);elapsed=(time.perf_counter_ns()-started)*1e-9
            row=dict(id=j['id'],workload=j['w']['name'],policy=j['name'],requested_k=j['k'],sample=sample,returncode=p.returncode,compile_seconds=elapsed,command=list(map(str,cmd)),stderr=p.stderr)
            if p.returncode==0:
                events=json.loads(trace.read_text())['traceEvents'];ra=[e for e in events if e.get('name')=='RunPass' and 'Greedy Register Allocator' in e.get('args',{}).get('detail','') and 'dur' in e]
                assert ra,(j['id'],'RA timer unavailable')
                rec=records(p.stderr);assert not j['t'] or [x['status'] for x in rec]==[x['status'] for x in j['model']['records']], 'coverage changed in timed compilation'
                row.update(ra_seconds=sum(e['dur'] for e in ra)*1e-6,peak_rss_kib=int(rss.read_text().strip()),records=rec,statistics=json.loads(stats.read_text()),ra_events=ra)
                ch=code_bytes(obj,j['a']/f'compile_{sample}.text');row['code_sha256']=ch
                if sample==0:j['model']['code_sha256']=ch
                else:assert ch==j['model']['code_sha256'],'nondeterministic machine code'
            append(out/'compilation.jsonl',row)
            assert p.returncode==0,(j['id'],p.stderr)
            if sample==args.compile_samples-1:
                exe=j['a']/'program';linked=run(['gcc',obj,j['ref'],driver,'-o',exe]);assert linked.returncode==0,linked.stderr;j['exe']=exe
                checked=run([exe,j['w']['rounds'],64]);assert checked.returncode==0,(j['id'],checked.stderr)
                dis=run([BIN/'llvm-objdump','-dr','--no-show-raw-insn',obj]);(j['d']/'kernel.objdump').write_text(dis.stdout)
                instructions=sum(bool(__import__('re').match(r'^\s*[0-9a-f]+:\s+[a-z][a-z0-9.]*\b',l)) for l in dis.stdout.splitlines())
                asm=(j['d']/'kernel.s').read_text();sizes=run([BIN/'llvm-size',exe,obj]).stdout;(j['d']/'sizes.txt').write_text(sizes)
                j['model'].update(executable_bytes=exe.stat().st_size,object_bytes=obj.stat().st_size,instruction_count=instructions,asm_spill_markers=asm.count('Spill'),asm_reload_markers=asm.count('Reload'),executable_sha256=sha(exe))
        print(args.mode,'compile round',sample+1,'complete',flush=True)
    (out/'models.json').write_text(json.dumps(models,indent=2)+'\n')
    for sample in range(-args.warmups,args.runtime_samples):
        batch=list(jobs);rng.shuffle(batch)
        for j in batch:
            cmd=[j['exe'],j['w']['rounds'],j['w']['repetitions']];p=run(cmd)
            row=dict(id=j['id'],workload=j['w']['name'],policy=j['name'],requested_k=j['k'],sample=sample,returncode=p.returncode,command=list(map(str,cmd)),stdout=p.stdout,stderr=p.stderr)
            if p.returncode==0:
                seconds,checksum=p.stdout.split();row.update(runtime_seconds=float(seconds),checksum=checksum,repetitions=j['w']['repetitions'])
            append(out/'runtime.jsonl',row);assert p.returncode==0,(j['id'],p.stderr)
        append(out/'conditions.jsonl',dict(round=sample,environment=environment()))
        print(args.mode,'runtime round',sample,'complete',flush=True)
    # Quantify optional report cost separately, without changing primary samples.
    if args.mode=='primary':
        for j in jobs:
            if not j['t'] or j['w']['name']!='chain':continue
            for sample in range(5):
                for report in (False,True):
                    cmd=[*j['base'],*(['-mllvm','-chessra-auto-report=false'] if not report else []),'-c',EXP/j['w']['source'],'-o',j['a']/f'overhead_{sample}_{report}.o']
                    st=time.perf_counter_ns();p=run(cmd);append(out/'instrumentation.jsonl',dict(id=j['id'],sample=sample,compact_report=report,seconds=(time.perf_counter_ns()-st)*1e-9,returncode=p.returncode));assert p.returncode==0
    (out/'environment-after.json').write_text(json.dumps(environment(),indent=2)+'\n')
    (out/'COMPLETE.json').write_text(json.dumps(dict(status='passed',compile_samples=args.compile_samples,runtime_samples=args.runtime_samples,warmups=args.warmups,cases=len(jobs)),indent=2)+'\n')
    pointer=EXP/(args.mode+'-run.json');pointer.write_text(json.dumps(dict(path=str(out.relative_to(EXP))),indent=2)+'\n');print(out)
if __name__=='__main__':main()
