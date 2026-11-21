#!/usr/bin/env python3
"""Correctness-gated pilot with native timing, raw samples and explicit coverage."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import random
import re
import statistics
import subprocess
import time
from workloads import ROOT,WORKLOADS

SEARCH_PARAMETERS=dict(depth=2,width=3,quiescence_depth=2,global_budget=100000,decision_budget=10000,eviction_cap=2)
METRICS=('compile_seconds','ra_seconds','runtime_seconds','binary_bytes','text_bytes','object_text_bytes')

def run(cmd):
    return subprocess.run(list(map(str,cmd)),capture_output=True,text=True,check=True)

def digest(path):
    return hashlib.file_digest(path.open('rb'),'sha256').hexdigest()

def conditions():
    paths=[*Path('/sys/devices/system/cpu').glob('cpu[0-9]*/cpufreq/scaling_governor'),
           *Path('/sys/class/thermal').glob('thermal_zone*/temp'),
           *Path('/sys/class/thermal').glob('thermal_zone*/type'),
           Path('/sys/devices/system/cpu/intel_pstate/no_turbo'),
           Path('/sys/devices/system/cpu/intel_pstate/min_perf_pct'),
           Path('/sys/devices/system/cpu/intel_pstate/max_perf_pct')]
    values={}
    for p in sorted(paths):
        try: values[str(p)]=p.read_text().strip()
        except OSError: pass
    return values

def size_text(tool,path):
    return int(run([tool,path]).stdout.splitlines()[1].split()[0])

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--build',type=Path,default=ROOT/'build/llvm-release')
    ap.add_argument('--stock',type=Path,default=ROOT/'build/stock-bin')
    ap.add_argument('--suite',choices=('pilot','expanded'),default='pilot')
    ap.add_argument('--samples',type=int,default=7)
    ap.add_argument('--warmups',type=int,default=2)
    ap.add_argument('--iterations',type=int,default=100000000)
    ap.add_argument('--cpu',type=int)
    args=ap.parse_args()
    assert args.samples>=3 and args.warmups>=1 and 0<args.iterations<=1000000000
    validation=json.loads((ROOT/'native/results/llvm-validation.json').read_text())
    assert validation['status']=='passed', 'LLVM correctness gate required'
    assert validation['enabled_sha256']==digest(args.build/'bin/llc'), 'revalidate changed toolchain'
    assert validation['stock_sha256']==digest(args.stock/'llc'), 'revalidate changed baseline'
    assert validation['enabled_clang_sha256']==digest(args.build/'bin/clang'), 'revalidate changed Clang'
    assert validation['stock_clang_sha256']==digest(args.stock/'clang'), 'revalidate changed stock Clang'
    assert json.loads((ROOT/'native/results/depth2.json').read_text())['status']=='passed'
    expanded=json.loads((ROOT/'native/results/expanded-validation.json').read_text())
    assert expanded['status']=='passed'
    workloads=WORKLOADS if args.suite=='expanded' else {'linear':WORKLOADS['linear']}
    for name,w in workloads.items():
        assert expanded['workloads'][name]['sha256']==digest(w['source']), 'validate changed workload'
    affinity=os.sched_getaffinity(0)
    cpu=args.cpu if args.cpu is not None else min(affinity)
    assert cpu in affinity
    os.sched_setaffinity(0,{cpu})
    work=ROOT/'build/native-measurements'/str(time.time_ns());work.mkdir(parents=True)
    output=ROOT/'native/results'/('expanded-pilot' if args.suite=='expanded' else 'pilot')
    output.mkdir(parents=True,exist_ok=True)
    drivers={}
    for name,w in workloads.items():
        drivers[name]=work/(name+'_driver.o')
        run(['gcc','-O2',f'-DKERNEL_SCALE={w["scale"]}',f'-DKERNEL_OFFSET={w["offset"]}',
             '-c',ROOT/'native/tests/programs/runtime_driver.c','-o',drivers[name]])
    policies=[('greedy',None,None)]+[(f'{t}/{r}',t,r) for t in ('all_decisions','conflict_triggered') for r in ('sum','max')]
    rows=[];raw=[];order=[];env_before=conditions();rng=random.Random(435824)
    for sample in range(-args.warmups,args.samples):
        batch=[(w,*p) for w in workloads for p in policies];rng.shuffle(batch)
        for workload,name,trigger,risk in batch:
            label=workload+'_'+name.replace('/','_')+f'_{sample}'
            obj=work/(label+'.o');exe=work/(label+'.exe');trace=work/(label+'.json');stats_file=work/(label+'.stats.json')
            compiler=(args.stock if trigger is None else args.build/'bin')/'clang'
            cmd=[compiler,'-O2','-target','x86_64-unknown-linux-gnu','-c',workloads[workload]['source'],'-o',obj,
                 '-mllvm','-regalloc=greedy','-ftime-trace='+str(trace),'-ftime-trace-granularity=0',
                 '-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(stats_file)]
            if trigger:
                cmd+=['-mllvm','-chessra-enable','-mllvm','-chessra-require','-mllvm','-chessra-report',
                      '-mllvm','-chessra-trigger='+trigger,'-mllvm','-chessra-risk='+risk]
                for key,value in SEARCH_PARAMETERS.items():cmd+=['-mllvm',f'-chessra-{key.replace("_","-")}={value}']
            started=time.perf_counter_ns();compiled=run(cmd);elapsed=(time.perf_counter_ns()-started)*1e-9
            llvm_stats=json.loads(stats_file.read_text())
            events=json.loads(trace.read_text())['traceEvents']
            alloc=[e for e in events if e.get('name')=='RunPass' and
                   'Greedy Register Allocator' in e.get('args',{}).get('detail','') and 'dur' in e]
            assert alloc, 'No RA-specific events: never substitute total compile time'
            stats={}
            if trigger:
                reports=[l for l in compiled.stderr.splitlines() if l.startswith('CHESSRA function=')]
                assert len(reports)==1 and 'status=experimental' in reports[0],compiled.stderr
                stats=dict(re.findall(r'(\w+)=([^\s]+)',reports[0]))
            run(['gcc',obj,drivers[workload],'-o',exe])
            executed=run([exe,args.iterations]);seconds,checksum=executed.stdout.split()
            record=dict(workload=workload,sample=sample,policy=name,compile_seconds=elapsed,
                ra_seconds=sum(e['dur'] for e in alloc)*1e-6,runtime_seconds=float(seconds),
                binary_bytes=exe.stat().st_size,text_bytes=size_text(args.build/'bin/llvm-size',exe),
                object_text_bytes=size_text(args.build/'bin/llvm-size',obj),checksum=checksum,
                experimental_functions=int(bool(trigger)),llvm_fallback_functions=0,policy_splits=0 if trigger else '')
            for key in ('k','scratch','search_invocations','speculative_nodes','budget_exhaustions','algorithmic_fallbacks',
                        'evictions','retries','search_awu','spills','spill_stores','spill_reloads'):
                record['policy_'+key]=stats.get(key,'')
            record['engine_seconds']=stats.get('seconds','')
            for key in ('NumSpillSlots','NumSpilledRanges','NumSpills','NumReloads','NumEvicted','NumGlobalSplits','NumLocalSplits'):
                record['llvm_'+key]=llvm_stats.get('regalloc.'+key,0)
            order.append(dict(workload=workload,sample=sample,policy=name))
            raw.append(dict(**record,compile_command=list(map(str,cmd)),stderr=compiled.stderr,
                runtime_stdout=executed.stdout,conditions=conditions(),ra_trace_events=alloc,llvm_statistics=llvm_stats,
                object_sha256=digest(obj),executable_sha256=digest(exe)))
            if sample>=0:rows.append(record)
    with (output/'samples.csv').open('w',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
    summaries=[]
    for workload in workloads:
        for name,_,_ in policies:
            selected=[r for r in rows if r['policy']==name and r['workload']==workload]
            summary=dict(workload=workload,policy=name,samples=len(selected))
            for metric in METRICS:
                values=[r[metric] for r in selected];center=statistics.median(values)
                summary[metric+'_median']=center
                summary[metric+'_mad']=statistics.median(abs(x-center) for x in values)
                summary[metric+'_min']=min(values);summary[metric+'_max']=max(values)
            summaries.append(summary)
    (output/'summary.json').write_text(json.dumps(summaries,indent=2)+'\n')
    metadata=dict(status='pilot',suite=args.suite,toolchain_sha256={k:validation[k] for k in ('stock_sha256','enabled_sha256','stock_clang_sha256','enabled_clang_sha256')},cpu=cpu,affinity_before=sorted(affinity),warmups=args.warmups,
        samples=args.samples,iterations=args.iterations,order=order,search_parameters=SEARCH_PARAMETERS,
        driver_source_sha256=digest(ROOT/'native/tests/programs/runtime_driver.c'),
        driver_source_text=(ROOT/'native/tests/programs/runtime_driver.c').read_text(),
        workloads={n:dict(source=str(w['source'].relative_to(ROOT)),sha256=digest(w['source']),text=w['source'].read_text(),
                         expected_scale=w['scale'],expected_offset=w['offset']) for n,w in workloads.items()},
        conditions_before=env_before,conditions_after=conditions(),
        measurement_scope='Instrumented compiler wall time includes startup, frontend, backend, reports, statistics and trace output. RA time sums RunPass events including legacy pass overhead. Runtime measures the native call loop, excluding startup. Linking is excluded. Binary/text sizes include the common driver; object_text_bytes is llvm-size text for the isolated kernel object, including read-only/unwind sections.',
        comparability='Identical source, O2 and x86_64 settings within each workload. Experimental common legal pools are conservative and target hints are absent from the policy. No speedup generalization from these small spill-free timed kernels. Forced spills are validated separately.',
        conditions_scope='One CPU affinity, fixed order seed, warmups and interleaved samples. Governors and temperatures observed, not forced; pilot only, not controlled power/thermal research evidence.',
        statistics_scope='Core spill/eviction/retry counters are distinct from LLVM -stats-json regalloc counters. In the assertions build absent LLVM counter keys mean zero increments. Scratch lowering uses target helpers, so its insertions are adapter counters rather than InlineSpiller counters.',raw=raw)
    (output/'metadata.json').write_text(json.dumps(metadata,indent=2)+'\n')
    print('Pilot samples saved to',output)
if __name__=='__main__':main()
