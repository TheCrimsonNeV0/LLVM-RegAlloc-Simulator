#!/usr/bin/env python3
"""One batch is ONE observation; never treat child invocations as independent."""
from pathlib import Path
import json,subprocess,time,sys,os,hashlib

def execute(plan):
    env=dict(os.environ,LC_ALL='C',TZ='UTC',OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1');env.update(plan.get('env',{}));observations=[];start=time.perf_counter()
    inp=Path(plan['stdin']).read_bytes() if plan.get('stdin') else None
    for i in range(plan['repetitions']):
        begin=time.perf_counter_ns()
        try:p=subprocess.run(plan['command'],cwd=plan['cwd'],env=env,input=inp,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=plan['invocation_timeout'])
        except subprocess.TimeoutExpired:return dict(status='timeout',completed=i,invocations=observations)
        duration=(time.perf_counter_ns()-begin)*1e-9;digest=hashlib.sha256(p.stdout).hexdigest()
        observations.append(dict(seconds=duration,returncode=p.returncode,stdout_sha256=digest))
        if p.returncode!=plan['expected_exit_code'] or digest!=plan['stdout_sha256']:return dict(status='output_or_exit_mismatch',completed=i,invocations=observations)
    return dict(status='passed',runtime_seconds=sum(x['seconds'] for x in observations),batch_wall_seconds=time.perf_counter()-start,completed=len(observations),invocations=observations,timing_unit='one batch; sum executable-launch wall durations including startup/output capture, excludes parent verification between invocations')
if __name__=='__main__':
    result=execute(json.loads(Path(sys.argv[1]).read_text()));print(json.dumps(result));raise SystemExit(0 if result['status']=='passed' else 2)
