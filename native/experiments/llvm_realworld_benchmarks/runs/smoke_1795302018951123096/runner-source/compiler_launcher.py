#!/usr/bin/env python3
"""CMake compiler launcher. Inherits the build process group for safe timeouts."""
from pathlib import Path
import sys,os,json,time,subprocess,uuid
sys.path.insert(0,str(Path(__file__).resolve().parent))
from common import read,write,allocator_flags,records,relative,sha

def main():
    i=sys.argv.index('--');cfg=read(sys.argv[sys.argv.index('--config')+1]);cmd=sys.argv[i+1:]
    log=Path(os.environ.get('E4_LOG_DIR',cfg['log_dir']));log.mkdir(parents=True,exist_ok=True);key=uuid.uuid4().hex;prefix=log/key
    args=cmd[1:];compiling='-c' in args or '-S' in args
    source=next((a for a in args if Path(a).suffix in ('.c','.cc','.cpp','.cxx','.C','.ll')),None)
    harness=bool(source and cfg.get('harness_root') and Path(cfg['harness_root']).resolve() in Path(source).resolve().parents)
    policy=dict(id='greedy',trigger=None) if harness else cfg['policy']
    if harness:cmd[0]=cfg['stock_compiler']
    extra=[]
    if compiling:
        extra=[*allocator_flags(policy),'-ftime-trace='+str(prefix)+'.trace.json','-ftime-trace-granularity=0','-mllvm','-stats','-mllvm','-stats-json','-mllvm','-info-output-file='+str(prefix)+'.stats.json']
        if cfg['verify']:
            extra+=['-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc']
            if policy['trigger']:extra+=['-mllvm','-chess-hybrid-verify-snapshot']
    command=[cmd[0],*extra,*args]
    obj=args[args.index('-o')+1] if '-o' in args else None
    start=time.perf_counter();meta=dict(status='started',command=relative(command),source=relative(source),object=relative(obj),compiling=compiling,benchmark_source=bool(source and not harness),effective_policy=policy['id'])
    write(str(prefix)+'.job.json',meta)
    # No setsid here: the runner owns one process group for the entire sequential
    # Ninja build, including this launcher and any cc1 descendants.
    with open(str(prefix)+'.stdout','wb') as out,open(str(prefix)+'.stderr','wb') as err:
        p=subprocess.run(command,stdout=out,stderr=err)
    elapsed=time.perf_counter()-start;stderr=Path(str(prefix)+'.stderr').read_text(errors='replace');recs=records(stderr)
    meta.update(status='passed' if p.returncode==0 else 'compilation_failure',returncode=p.returncode,wall_seconds=elapsed,records=recs)
    trace=Path(str(prefix)+'.trace.json')
    if trace.exists():
        events=read(trace).get('traceEvents',[]);ra=[e for e in events if e.get('name')=='RunPass' and 'Greedy Register Allocator' in e.get('args',{}).get('detail','') and 'dur' in e]
        meta['ra_seconds']=sum(e['dur'] for e in ra)*1e-6 if ra else None
    stat=Path(str(prefix)+'.stats.json')
    if stat.exists():
        try:meta['llvm_statistics']=read(stat)
        except json.JSONDecodeError:meta['llvm_statistics_status']='unparseable'
    write(str(prefix)+'.job.json',meta)
    if p.returncode:sys.stderr.write(stderr[-12000:])
    return p.returncode if p.returncode>=0 else 128-p.returncode
if __name__=='__main__':raise SystemExit(main())
