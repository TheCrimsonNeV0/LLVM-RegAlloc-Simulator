#!/usr/bin/env python3
"""All nine configurations, real timers, pinned and interleaved observations."""
from common import *
import argparse,random,statistics,re

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--cpu',type=int,default=0);ap.add_argument('--compile-samples',type=int,default=5);ap.add_argument('--runtime-samples',type=int,default=12);ap.add_argument('--warmups',type=int,default=2);ap.add_argument('--process-limit',type=int,default=180);args=ap.parse_args()
    assert args.compile_samples>=5 and args.runtime_samples>=12
    vpath=EXP/json.loads((EXP/'validation-run.json').read_text())['path'];validation=json.loads((vpath/'correctness.json').read_text());assert validation['status']=='passed' and validation['complete']
    assert validation['toolchain_sha256']=={n:sha(BIN/n) for n in ('clang','llc')} and validation['stock_clang_sha256']==sha(STOCK/'clang')
    extra=EXP/json.loads((EXP/'extra-run.json').read_text())['path'];assert json.loads((extra/'commands.json').read_text())['status']=='passed'
    stamp=str(time.time_ns());out=EXP/'runs'/stamp;out.mkdir(parents=True);art=ROOT/'build/hybrid-experiments'/stamp;art.mkdir(parents=True)
    os.sched_setaffinity(0,{args.cpu});rng=random.Random(211611)
    cases=json.loads((EXP/'workloads/manifest.json').read_text());assert validation['workloads_sha256']=={w['name']:sha(EXP/w['source']) for w in cases}
    # Reuse Experiment 1's final batch counts exactly; current stock still gets
    # warmup and interleaved timings, with no cross-run speedup inference.
    e1run=E1/json.loads((E1/'primary-run.json').read_text())['path'];calibration=json.loads((e1run/'calibration.json').read_text())
    (out/'calibration.json').write_text(json.dumps(calibration,indent=2)+'\n')
    for w in cases:w['repetitions']=calibration[w['name']]['repetitions']
    config=dict(arguments=vars(args),flags=FLAGS,git_revision=run(['git','rev-parse','HEAD']).stdout.strip(),llvm_source_revision='3623fe661ae35c6c80ac221f14d85be76aa870f1',toolchain_sha256=validation['toolchain_sha256'],stock_clang_sha256=sha(STOCK/'clang'),validation=str(vpath.relative_to(EXP)),seed=211611,source_hashes=validation['workloads_sha256'])
    (out/'configuration.json').write_text(json.dumps(config,indent=2)+'\n');(out/'environment-before.json').write_text(json.dumps(environment(),indent=2)+'\n')
    driver=art/'driver.o';p=run(['gcc','-O2','-march=x86-64-v3','-ffp-contract=off','-c',EXP/'workloads/driver.c','-o',driver]);assert p.returncode==0
    jobs=[];models=[]
    for w in cases:
        ref=art/(w['name']+'_reference.o');p=run(['gcc','-O2','-march=x86-64-v3','-fno-tree-vectorize','-ffp-contract=off','-Dkernel=reference_kernel','-c',EXP/w['source'],'-o',ref]);assert p.returncode==0,p.stderr
        for name,t,r,m in POLICIES:
            ident=w['name']+'_'+name;d=out/ident;d.mkdir();a=art/ident;a.mkdir();compiler=(BIN if t else STOCK)/'clang';base=[compiler,*FLAGS,*options(t,r,m)]
            cmd=[compiler,*FLAGS,*options(t,r,m,trace=True,dump=d/'resources'),'-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(d/'diagnostic-statistics.json'),'-S',EXP/w['source'],'-o',d/'kernel.s']
            st=time.perf_counter();p=run(cmd,timeout=args.process_limit);(d/'diagnostic.stderr').write_text(p.stderr);rec=records(p.stderr)
            status=('hybrid' if t else 'greedy') if p.returncode==0 else ('incomplete_resource' if p.returncode==124 else 'compile_failure')
            model=dict(id=ident,workload=w['name'],policy=name,trigger=t,risk=r,mode=m,status=status,records=rec,rounds=w['rounds'],repetitions=w['repetitions'],diagnostic_returncode=p.returncode,diagnostic_wall_seconds=time.perf_counter()-st,diagnostic_command=list(map(str,cmd)))
            models.append(model)
            if p.returncode==0:
                assert not t or (len(rec)==1 and rec[0]['status']=='hybrid' and rec[0]['greedy_decisions']==0 and rec[0]['whole_function_fallbacks']==0)
                jobs.append(dict(w=w,name=name,t=t,r=r,m=m,id=ident,d=d,a=a,base=base,ref=ref,model=model,good=True))
            else:append(out/'failures.jsonl',model)
            (out/'models.json').write_text(json.dumps(models,indent=2)+'\n')
    for sample in range(args.compile_samples):
        batch=[j for j in jobs if j['good']];rng.shuffle(batch)
        for j in batch:
            obj=j['a']/f'compile_{sample}.o';trace=j['a']/f'compile_{sample}.trace.json';stats=j['a']/f'compile_{sample}.stats.json';rss=j['a']/f'compile_{sample}.rss'
            cmd=[*j['base'],'-ftime-trace='+str(trace),'-ftime-trace-granularity=0','-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(stats),'-c',EXP/j['w']['source'],'-o',obj]
            st=time.perf_counter_ns();p=run(['/usr/bin/time','-f','%M','-o',rss,*cmd],timeout=args.process_limit);wall=(time.perf_counter_ns()-st)*1e-9
            row=dict(id=j['id'],workload=j['w']['name'],policy=j['name'],mode=j['m'],sample=sample,returncode=p.returncode,compile_seconds=wall,command=list(map(str,cmd)),stderr=p.stderr)
            if p.returncode==0:
                events=json.loads(trace.read_text())['traceEvents'];ra=[e for e in events if e.get('name')=='RunPass' and 'Greedy Register Allocator' in e.get('args',{}).get('detail','') and 'dur' in e];assert ra
                rec=records(p.stderr);assert not j['t'] or len(rec)==1 and rec[0]['status']=='hybrid'
                if j['m']=='forced':assert rec[0].get('budget_fallbacks',0)==0 and rec[0].get('completed_searches',0)==rec[0].get('searches',0)
                p2=run(['objcopy','--dump-section','.text='+str(j['a']/f'compile_{sample}.text'),obj]);assert p2.returncode==0
                ch=sha(j['a']/f'compile_{sample}.text')
                if sample==0:j['model']['code_sha256']=ch
                else:assert ch==j['model']['code_sha256'],'nondeterministic code'
                row.update(ra_seconds=sum(e['dur'] for e in ra)*1e-6,peak_rss_kib=int(rss.read_text().strip()),records=rec,statistics=json.loads(stats.read_text()),code_sha256=ch)
            else:
                j['good']=False;j['model']['status']='incomplete_resource' if p.returncode==124 else 'compile_failure';append(out/'failures.jsonl',row)
            append(out/'compilation.jsonl',row)
            if p.returncode==0 and sample==args.compile_samples-1:
                exe=j['a']/'program';p2=run(['gcc',obj,j['ref'],driver,'-o',exe]);assert p2.returncode==0,p2.stderr
                p2=run([exe,j['w']['rounds'],64]);assert p2.returncode==0,(j['id'],p2.stderr);j['exe']=exe
                dis=run([BIN/'llvm-objdump','-dr','--no-show-raw-insn',obj]);(j['d']/'kernel.objdump').write_text(dis.stdout)
                asm=(j['d']/'kernel.s').read_text();(j['d']/'sizes.txt').write_text(run([BIN/'llvm-size',exe,obj]).stdout)
                j['model'].update(executable_bytes=exe.stat().st_size,object_bytes=obj.stat().st_size,text_bytes=(j['a']/f'compile_{sample}.text').stat().st_size,instruction_count=sum(bool(re.match(r'^\s*[0-9a-f]+:\s+[a-z][a-z0-9.]*\b',l)) for l in dis.stdout.splitlines()),asm_spill_markers=asm.count('Spill'),asm_reload_markers=asm.count('Reload'),executable_sha256=sha(exe))
        (out/'models.json').write_text(json.dumps(models,indent=2)+'\n');print('compile round',sample+1,'complete',flush=True)
    for sample in range(-args.warmups,args.runtime_samples):
        batch=[j for j in jobs if j['good'] and 'exe' in j];rng.shuffle(batch)
        for j in batch:
            cmd=[j['exe'],j['w']['rounds'],j['w']['repetitions']];p=run(cmd,timeout=args.process_limit)
            row=dict(id=j['id'],workload=j['w']['name'],policy=j['name'],mode=j['m'],sample=sample,returncode=p.returncode,command=list(map(str,cmd)),stdout=p.stdout,stderr=p.stderr,repetitions=j['w']['repetitions'])
            if p.returncode==0:
                seconds,checksum=p.stdout.split();row.update(runtime_seconds=float(seconds),checksum=checksum)
            else:j['good']=False;j['model']['status']='runtime_failure';append(out/'failures.jsonl',row)
            append(out/'runtime.jsonl',row)
        append(out/'conditions.jsonl',dict(round=sample,environment=environment()));print('runtime round',sample,'complete',flush=True)
    # Approximate optional JSON reporting overhead, outside main measurements.
    for j in jobs:
        if j['w']['name']!='chain' or not j['t']:continue
        for sample in range(5):
            for report in (False,True):
                cmd=[*j['base'],*(['-mllvm','-chess-hybrid-report=false'] if not report else []),'-c',EXP/j['w']['source'],'-o',j['a']/f'report_{sample}_{report}.o'];st=time.perf_counter_ns();p=run(cmd,timeout=args.process_limit)
                append(out/'report-overhead.jsonl',dict(id=j['id'],sample=sample,report=report,seconds=(time.perf_counter_ns()-st)*1e-9,returncode=p.returncode))
    (out/'models.json').write_text(json.dumps(models,indent=2)+'\n');(out/'environment-after.json').write_text(json.dumps(environment(),indent=2)+'\n')
    complete=dict(status='passed' if all(m['status'] in ('hybrid','greedy') for m in models) else 'incomplete',compile_samples=args.compile_samples,runtime_samples=args.runtime_samples,warmups=args.warmups,cases=len(models),completed_cases=sum(m['status'] in ('hybrid','greedy') for m in models))
    (out/'COMPLETE.json').write_text(json.dumps(complete,indent=2)+'\n');(EXP/'benchmark-run.json').write_text(json.dumps(dict(path=str(out.relative_to(EXP))),indent=2)+'\n');print(out)
if __name__=='__main__':main()
