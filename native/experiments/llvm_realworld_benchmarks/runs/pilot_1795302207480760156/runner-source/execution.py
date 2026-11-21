"""Standalone application execution with mandatory output validation."""
from common import *
import hashlib

def execute(w,exe,dest,correctness=False):
    rt=w['runtime'];root=Path(w['resolved_root']);dest.mkdir(parents=True,exist_ok=True)
    env=dict(os.environ,LC_ALL='C',TZ='UTC',OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1');env.update(rt.get('env',{}));cwd=(root/rt.get('cwd','.')).resolve()
    stdin=(root/rt['stdin']).read_text() if rt.get('stdin') else None
    args=[str(exe),*rt.get('args',[])];start=time.perf_counter_ns();p=run(args,timeout=rt.get('correctness_timeout' if correctness else 'timeout',60),cwd=cwd,env=env,input=stdin);elapsed=(time.perf_counter_ns()-start)*1e-9
    output=p.stdout.encode();record=dict(returncode=p.returncode,command=relative(args),stdout_sha256=hashlib.sha256(output).hexdigest(),stdout_preview=p.stdout[:256],stderr_preview=relative(p.stderr[:2000]),status='passed',timing_method='monotonic wall around executable process; includes process startup/loader, excludes correctness comparison')
    (dest/'stdout.txt').write_bytes(output);(dest/'stderr.txt').write_text(p.stderr)
    if p.returncode==124:record['status']='timeout'
    elif p.returncode<0:record['status']='crash'
    elif p.returncode!=rt.get('expected_exit_code',0):record['status']='unexpected_exit'
    else:
        v=rt['verification'];good=False
        if v['kind']=='stdout_file':good=output==(root/v['path']).read_bytes()
        elif v['kind']=='stdout_sha256':good=record['stdout_sha256']==v['sha256']
        elif v['kind']=='reference_executable':
            ref=(root/v['path']).resolve()
            if not ref.is_file() or (v.get('sha256') and sha(ref)!=v['sha256']):record['status']='missing_or_changed_reference'
            else:
                q=run([ref,*rt.get('args',[])],timeout=rt.get('correctness_timeout',60),cwd=cwd,env=env,input=stdin);good=q.returncode==p.returncode and q.stdout==p.stdout
        else:record['status']='unsupported_verification'
        if record['status']=='passed' and not good:record['status']='output_mismatch'
    if record['status']=='passed':record['runtime_seconds']=elapsed
    else:record['observed_wall_seconds']=elapsed
    return record
