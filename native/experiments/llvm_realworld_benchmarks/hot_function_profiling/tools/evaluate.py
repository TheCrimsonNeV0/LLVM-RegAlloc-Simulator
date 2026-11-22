#!/usr/bin/env python3
"""Stage-gated extension of Experiment 4's builders and native correctness gates."""
from preflight import *
from manifest import load
from suite import obtain,profile_command,public_inputs
from build_app import prepare,do_build,executable
from run import program_run,app_records
from machine_code import inspect,function_table
from collect import collect
import argparse,math,random

def restore(x):
    if isinstance(x,str):return x.replace('${CHECKOUT}',str(ROOT))
    if isinstance(x,list):return [restore(v) for v in x]
    if isinstance(x,dict):return {k:restore(v) for k,v in x.items()}
    return x

def checked_batch(j,phase,block=None,sample=None):
    p=run([sys.executable,EXT/'tools/batch.py',j['plan_file']],timeout=90)
    try:r=json.loads(p.stdout)
    except json.JSONDecodeError:r=dict(status='timeout' if p.returncode==124 else 'batch_crash' if p.returncode<0 else 'invalid_batch_output',stderr=p.stderr)
    if p.returncode and r.get('status')=='passed':r['status']='batch_process_failure'
    r.update(id=j['id'],block=block,sample=sample,phase=phase)
    return r

def main(argv=None):
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--gate',type=Path,required=True);p.add_argument('--scope',choices=('initial','additional'),default='initial');p.add_argument('--profiles-only',action='store_true');p.add_argument('--build-limit',type=float,default=60);p.add_argument('--cpu',default='auto');p.add_argument('--resume',type=Path);p.add_argument('--workloads',help='Comma-separated IDs within the selected scope');p.add_argument('--profile-multiplier',action='append',default=[],help='ID=N; same explicit profile-only repetition multiplier for every policy');p.add_argument('--compile-pilot-workloads',default='',help='Explicit resource-limited workloads: 1 clean build per block (3 total), retaining 30 runtime observations');a=p.parse_args(argv)
    protection();gate=read(a.gate/'COMPLETE.json');cfg=read(a.gate/'configuration.json')['manifest']
    if not gate.get('downstream_allowed'):raise StudyError('Stage A did not pass. No application matrix permitted.')
    if cfg['hot_threshold_percent']<5:raise StudyError('This study requires a hot threshold of at least 5%.')
    tc=toolchain();suite=obtain(False);d=load(EXT.parent/'manifests/applications.json',suite=suite,preset='full');ids=cfg['initial_workloads'] if a.scope=='initial' else cfg['additional_workloads'];ws=[w for w in d['workloads'] if w['id'] in ids]
    if a.workloads:
        selected_ids=set(a.workloads.split(','))
        if selected_ids-set(ids):raise StudyError('Unknown workload for scope.')
        ws=[w for w in ws if w['id'] in selected_ids]
    multipliers={}
    for item in a.profile_multiplier:
        name,sep,n=item.partition('=')
        if not sep or name not in ids or not n.isdigit() or int(n)<1:raise StudyError('Expected --profile-multiplier workload_id=positive_integer.')
        multipliers[name]=int(n)
    compile_pilots=set(filter(None,a.compile_pilot_workloads.split(',')))
    if compile_pilots-set(ids):raise StudyError('Unknown compilation-pilot workload.')
    selected=cpu(a.cpu);os.sched_setaffinity(0,{selected});stamp=str(time.time_ns());out=a.resume.resolve() if a.resume else EXT/'runs'/('evaluation_'+a.scope+'_'+stamp);out.mkdir(parents=True,exist_ok=True)
    artifact=ROOT/'build/hot-function-evaluation'/out.name;artifact.mkdir(parents=True,exist_ok=True);rng=random.Random(421611);jobs=[];models=read(out/'models.json') if (out/'models.json').exists() else []
    provenance=relative(dict(schema_version=1,scope=a.scope,manifest=cfg,stage_a=str(a.gate),stage_a_hash=sha(a.gate/'COMPLETE.json'),toolchain=tc,workloads=ws,policies=POLICIES,cpu=selected,build_limit=a.build_limit,profiles_only=a.profiles_only,source_revision=run(['git','rev-parse','HEAD'],cwd=ROOT).stdout.strip(),script_hashes={q.name:sha(q) for q in (EXT/'tools').glob('*.py')}))
    provenance['profile_multipliers']=multipliers
    provenance['compile_pilot_workloads']=sorted(compile_pilots)
    if (out/'configuration.json').exists():
        previous=read(out/'configuration.json')
        if previous['scope']!=a.scope or previous['manifest']!=cfg or previous['cpu']!=selected or previous.get('profile_multipliers',{})!=multipliers:raise StudyError('Resume requires unchanged scope, manifest, CPU and profile multipliers. Use a new cohort.')
    else:write(out/'configuration.json',provenance)
    append(out/'phase-history.jsonl',provenance)
    if not a.profiles_only:
        measurement_plan=dict(compile_pilot_workloads=sorted(compile_pilots),runtime_batches_per_block=10,blocks=3,default_compile_per_block=[4,3,3],pilot_compile_per_block=[1,1,1])
        if (out/'measurement-plan.json').exists() and read(out/'measurement-plan.json')!=measurement_plan:raise StudyError('Measurement plan is frozen. Use a new cohort to change sample counts.')
        write(out/'measurement-plan.json',measurement_plan)
    write(out/'environment-before.json',relative(environment(tc)))
    snapshot=out/'phase-source'/stamp;snapshot.mkdir(parents=True,exist_ok=True)
    for source in (EXT/'tools').glob('*.py'):shutil.copy2(source,snapshot/source.name)
    # All Greedy baselines/profile-selected sets are frozen before chess builds.
    for policy in POLICIES:
        for w0 in ws:
            w=dict(w0,suite_root=str(suite));id=w['id']+'_'+policy['id'];dest=out/id;dest.mkdir(exist_ok=True);m=next((x for x in models if x['id']==id),None)
            if m is None:m=dict(id=id,workload=w['id'],policy=policy['id'],status='pending');models.append(m)
            m['expected_compile_samples']=3 if w['id'] in compile_pilots else 10;m['expected_runtime_samples']=30
            if m['status'] not in ('pending','verified','complete'):
                print('PRESERVED FAILURE',id,m['status'],flush=True);continue
            b=prepare(w,policy,tc,d['target'],artifact/id);write(dest/'configure.json',b['configure'])
            if b['configure']['status']!='passed':m['status']='configuration_failure';write(out/'models.json',models);continue
            exe=executable(w,b)
            existing=(dest/'verified.json').exists() and exe.exists()
            if not existing:
                built=do_build(w,b,True,'preflight',a.build_limit);write(dest/'preflight.json',relative(built));coverage=native_ok(app_records(built),policy)
                if built['status']!='passed' or (policy['trigger'] and (coverage['status']!='hybrid' or not coverage.get('eligible_functions'))):m['status']=built['status'] if built['status']!='passed' else 'coverage_failure';write(out/'models.json',models);print('PREFLIGHT',id,m['status'],flush=True);continue
                verified=program_run(w,b,artifact/id/'lit-verify',True);write(dest/'verified.json',relative(verified))
                if verified['status']!='passed':m['status']=verified['status'];write(out/'models.json',models);continue
                code=inspect(exe,tc,dest);write(dest/'symbols.json',code.pop('symbols'));m['code']=code
                # function_table needs the full symbol array.
                write(dest/'functions.json',function_table(built['jobs'],dict(code,symbols=read(dest/'symbols.json'))));write(dest/'source-hashes.json',public_inputs(w))
            elif read(dest/'verified.json')['status']!='passed':m['status']='previous_verification_failure';continue
            symbols=read(dest/'symbols.json')
            if shutil.which('c++filt'):
                names=[s['symbol'] for s in symbols];demangled=run(['c++filt'],input='\n'.join(names)+'\n').stdout.splitlines()
                write(dest/'demangled.json',dict(zip(names,demangled)))
            command=profile_command(w,b)
            if command.get('status')=='unsupported':m['status']='unsupported_run_command';write(dest/'command-error.json',command);continue
            env=dict(os.environ,LC_ALL='C',TZ='UTC',OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1');env.update(command.get('env',{}));inp=Path(command['stdin']).read_text() if command.get('stdin') else None
            # Preserve stdout bytes (including CRLF), rather than hashing a
            # text-mode normalized reference against raw batch output.
            direct=subprocess.run(list(map(str,[exe,*command['args']])),cwd=command['cwd'],env=env,input=Path(command['stdin']).read_bytes() if command.get('stdin') else None,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=60)
            if direct.returncode==124 or direct.returncode<0:m['status']='direct_run_failure';write(out/'models.json',models);continue
            plan=dict(command=[str(exe),*command['args']],cwd=command['cwd'],stdin=command.get('stdin'),env=command.get('env',{}),expected_exit_code=direct.returncode,stdout_sha256=hashlib.sha256(direct.stdout).hexdigest(),invocation_timeout=60)
            # Fixed from prior stock-only durations, before new comparisons.
            survey=read(EXT.parent/'runs/full_1795302542235723866'/(w['id']+'_greedy')/'correctness.json');reference=survey['runtime_seconds'];reps=max(1,math.ceil(cfg['planned_measurement']['batch_target_seconds']/reference));plan['repetitions']=reps
            planfile=artifact/id/'batch.json';write(planfile,plan);write(dest/'batch-plan.json',relative(dict(plan,reference_stock_seconds=reference,selection_rule='ceil(1 second / preserved stock-only duration); original inputs unchanged')))
            j=dict(id=id,w=w,p=policy,b=b,model=m,dest=dest,plan_file=planfile,code=m['code'],good=True)
            test=checked_batch(j,'batch-validation');write(dest/'batch-verification.json',test)
            if test['status']!='passed':m['status']=test['status'];write(out/'models.json',models);continue
            jobs.append(j);m['status']='verified';write(out/'models.json',models)
            if not (dest/'profile/summary.json').exists():
                profplan=dict(plan,repetitions=plan['repetitions']*multipliers.get(w['id'],1));profplanfile=artifact/id/'profile-plan.json';write(profplanfile,profplan);write(dest/'profile-plan.json',relative(profplan))
                result=collect(profplanfile,exe.name,cfg,dest/'profile',artifact/id/'profile');m['profile_status']=result['status']
                if not policy['trigger']:write(out/(w['id']+'-frozen-hot-set.json'),dict(source=id,profile_sha256=sha(dest/'profile/summary.json'),hot_functions=result.get('hot_functions'),status=result['status']))
            else:m['profile_status']=read(dest/'profile/summary.json')['status']
            write(out/'models.json',models);print('CASE',id,m['status'],m['profile_status'],flush=True)
    if a.profiles_only:
        write(out/'COMPLETE.json',dict(status='profiles_and_correctness_only',cases=len(models),verified=len(jobs)));print('RUN',out,flush=True);return
    valid={j['w']['id'] for j in jobs if j['p']['id']=='greedy'}
    experimental={j['w']['id'] for j in jobs if j['p']['trigger']}
    for j in jobs:
        if j['w']['id'] not in valid:j['good']=False;j['model']['status']='no_valid_greedy'
        elif j['w']['id'] not in experimental:j['good']=False;j['model']['status']='no_valid_experimental_configuration'
    # Measurements are unprofiled. Resumptions skip exact completed block/round IDs.
    oldc={(r['id'],r['block'],r['sample']) for r in lines(out/'compilation.jsonl')};oldr={(r['id'],r['block'],r['sample']) for r in lines(out/'runtime.jsonl')}
    for block,nc in enumerate(cfg['planned_measurement']['clean_compilation_observations_per_block']):
        write(out/('environment-block-'+str(block)+'.json'),relative(environment(tc)))
        for sample in range(nc):
            batch=list(jobs);rng.shuffle(batch)
            for j in batch:
                if not j['good'] or (j['id'],block,sample) in oldc:continue
                if j['w']['id'] in compile_pilots and sample>0:continue
                r=do_build(j['w'],j['b'],False,f'block-{block}-compile-{sample}',a.build_limit);coverage=native_ok(app_records(r),j['p'])
                if r['status']=='passed':
                    code=inspect(executable(j['w'],j['b']),tc,artifact/j['id']/'last-code')
                    if code['executable_code_sha256']!=j['code']['executable_code_sha256']:r['status']='code_determinism_failure'
                    elif j['p']['trigger'] and (coverage['status']!='hybrid' or not coverage.get('eligible_functions')):r['status']='coverage_failure'
                if r['status']!='passed':j['good']=False;j['model']['status']=r['status'];r.pop('build_seconds',None)
                r.update(id=j['id'],block=block,sample=sample,coverage=coverage);append(out/'compilation.jsonl',relative(r))
        for sample in range(-2,cfg['planned_measurement']['runtime_observations_per_block']):
            batch=list(jobs);rng.shuffle(batch)
            for j in batch:
                if not j['good'] or (j['id'],block,sample) in oldr:continue
                r=checked_batch(j,'warmup' if sample<0 else 'measurement',block,sample)
                if r['status']!='passed':j['good']=False;j['model']['status']=r['status'];r.pop('runtime_seconds',None)
                append(out/'runtime.jsonl',relative(r))
            print('ROUND',block,sample,flush=True)
        write(out/'models.json',models)
    for j in jobs:
        if j['good']:j['model']['status']='complete'
    write(out/'models.json',models);write(out/'environment-after.json',relative(environment(tc)));protection();write(out/'COMPLETE.json',dict(status='complete' if all(m['status']=='complete' for m in models) else 'complete_with_failures',cases=len(models),complete=sum(m['status']=='complete' for m in models)));print('RUN',out,flush=True)
if __name__=='__main__':
    try:main()
    except (StudyError,prior.StudyError,OSError) as e:print('ERROR:',e,file=sys.stderr);sys.exit(2)
