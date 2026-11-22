#!/usr/bin/env python3
"""Explicit baseline-sized profiling retry, preserving every earlier attempt."""
from evaluate import *

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('run',type=Path);p.add_argument('--workload',required=True);p.add_argument('--multiplier',type=int,default=1);p.add_argument('--reason',required=True);a=p.parse_args()
    if a.multiplier<1:raise StudyError('Positive profile multiplier required.')
    protection();runfolder=a.run.resolve();meta=read(runfolder/'configuration.json');cfg=meta['manifest'];tc=toolchain();os.sched_setaffinity(0,{meta['cpu']});models=read(runfolder/'models.json');artifact=ROOT/'build/hot-function-evaluation'/runfolder.name
    stamp=str(time.time_ns());write(runfolder/(a.workload+'-profile-retry-'+stamp+'.json'),dict(workload=a.workload,multiplier=a.multiplier,reason=a.reason,event=cfg['event'],baseline_first=True,unchanged_original_inputs=True,source_sha256=sha(__file__)))
    for p in POLICIES:
        id=a.workload+'_'+p['id'];dest=runfolder/id;verified=dest/'verified.json';oldplan=dest/'batch-plan.json'
        if not verified.exists() or read(verified)['status']!='passed' or not oldplan.exists():continue
        # The previous plan is provenance; write a new exact-byte reference and
        # separate profile. Do not alter the previous plan or failed outputs.
        plan=restore(read(oldplan));cmd=plan['command'];exe=Path(cmd[0]);broot=artifact/id/'build'
        if not exe.exists():raise StudyError('Original verified executable missing: '+str(exe))
        model=next(m for m in models if m['id']==id)
        if sha(exe)!=model['code']['executable_sha256']:raise StudyError('Verified executable hash changed: '+id)
        w=next(w for w in meta['workloads'] if w['id']==a.workload);w=restore(w);w['suite_root']=str(obtain(False));b=dict(build=broot)
        verification=program_run(w,b,artifact/id/('retry-verify-'+stamp),True);write(dest/('retry-correctness-'+stamp+'.json'),relative(verification))
        if verification['status']!='passed':continue
        env=dict(os.environ,LC_ALL='C',TZ='UTC',OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1');env.update(plan.get('env',{}))
        raw=subprocess.run(cmd,cwd=plan['cwd'],input=Path(plan['stdin']).read_bytes() if plan.get('stdin') else None,env=env,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=60)
        if raw.returncode<0 or raw.returncode==124:raise StudyError('Direct reference execution failed: '+id)
        plan['stdout_sha256']=hashlib.sha256(raw.stdout).hexdigest();plan['expected_exit_code']=raw.returncode;plan['repetitions']*=a.multiplier
        f=artifact/id/('retry-plan-'+stamp+'.json');write(f,plan);write(dest/'profile-extended-plan.json',relative(dict(plan,reason=a.reason)))
        if (dest/'profile-extended').exists():raise StudyError('Extended profile already exists; preserve it and use a new cohort.')
        result=collect(f,exe.name,cfg,dest/'profile-extended',artifact/id/('profile-extended-'+stamp));print('REPROFILE',id,result['status'],result.get('application_samples'),flush=True)
        if not p['trigger']:
            write(runfolder/(a.workload+'-frozen-hot-set-extended.json'),dict(source=id,profile_sha256=sha(dest/'profile-extended/summary.json'),hot_functions=result.get('hot_functions') if result['status']=='profiled' else None,status=result['status']))
            if result['status']!='profiled':raise StudyError('Baseline extended profile remains unreliable; do not select chess hot sets.')
if __name__=='__main__':main()
