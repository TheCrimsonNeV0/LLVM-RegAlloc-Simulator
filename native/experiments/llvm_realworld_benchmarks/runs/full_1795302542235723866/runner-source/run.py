#!/usr/bin/env python3
"""Experiment 4: trusted C/C++ applications, native suite verification and telemetry."""
from common import *
from manifest import load,choose
from build_app import prepare,do_build,executable
from execution import execute
from machine_code import inspect,function_table
from profiling import profile
import argparse,random,math,collections

def parser():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--preset',choices=('smoke','pilot','full'),default='smoke');p.add_argument('--manifest',type=Path,default=EXP/'manifests/applications.json')
    p.add_argument('--cpu',default='auto');p.add_argument('--build-limit',type=float,default=180);p.add_argument('--trust-root',type=Path,action='append',default=[])
    p.add_argument('--workloads',help='Comma-separated IDs within the chosen preset');p.add_argument('--policies',help='Comma-separated configuration IDs')
    p.add_argument('--fetch-suite',action='store_true');p.add_argument('--fetch-only',action='store_true');p.add_argument('--fresh-stock',action='store_true');p.add_argument('--build-only',action='store_true');p.add_argument('--jobs',type=int,choices=(1,2),default=2)
    p.add_argument('--preflight-only',action='store_true');p.add_argument('--dry-run',action='store_true');p.add_argument('--no-profile',action='store_true');p.add_argument('--hot-threshold',type=float,default=5);p.add_argument('--analyze-only',type=Path);p.add_argument('--no-analysis',action='store_true')
    return p

def program_run(w,b,dest,correctness=False):
    if w['kind']=='llvm-test-suite':
        from suite import run_lit
        return run_lit(w,b,dest,w.get('runtime',{}).get('correctness_timeout' if correctness else 'timeout',60))
    return execute(w,executable(w,b),dest,correctness)

def app_records(result):return [r for j in result.get('jobs',[]) if j.get('benchmark_source') for r in j['records']]

def main(argv=None):
    args=parser().parse_args(argv)
    if args.analyze_only:
        from analysis import analyze
        analyze(args.analyze_only.resolve());return
    if not math.isfinite(args.build_limit) or args.build_limit<=0:raise StudyError('Positive finite --build-limit required.')
    if not 0<args.hot_threshold<=100:raise StudyError('--hot-threshold must be within (0,100].')
    raw=read(args.manifest);need_suite=any(w.get('enabled',True) and w.get('kind')=='llvm-test-suite' and args.preset in w.get('presets',[]) for w in raw['workloads'])
    suite_root=None
    if args.fetch_suite or args.fetch_only or need_suite:
        from suite import obtain
        suite_root=obtain(args.fetch_suite or args.fetch_only)
    if args.fetch_only:print('Pinned public suite ready:',suite_root);return
    d=load(args.manifest,args.trust_root,suite_root,args.preset);workloads=choose(d,args.preset)
    if args.workloads:
        selected=args.workloads.split(',');missing=set(selected)-{w['id'] for w in workloads}
        if missing:raise StudyError('Unknown workload IDs for preset: '+str(sorted(missing)))
        workloads=[w for w in workloads if w['id'] in selected]
    policies=POLICIES[:2] if args.preset=='smoke' else POLICIES
    if args.policies:
        want=args.policies.split(',');policies=[p for p in POLICIES if p['id'] in want]
        if set(want)-{p['id'] for p in policies}:raise StudyError('Unknown --policies ID.')
    if not workloads:raise StudyError('Empty workload selection.')
    if args.dry_run:print(json.dumps(relative(dict(preset=args.preset,workloads=workloads,policies=policies)),indent=2));return
    prior.require_commands(['cmake','ninja','nm','addr2line','/usr/bin/time'])
    prior.check_cmake()
    if args.fresh_stock:
        from build_llvm import build
        tc=build(args.jobs)
    else:tc=toolchain()
    if args.build_only:print(json.dumps(relative(tc),indent=2));return
    protected();selected_cpu=cpu(args.cpu);allowed=sorted(os.sched_getaffinity(0));os.sched_setaffinity(0,{selected_cpu})
    stamp=str(time.time_ns());out=EXP/'runs'/(args.preset+'_'+stamp);out.mkdir(parents=True);artifact=ROOT/'build/realworld-runs'/stamp;artifact.mkdir(parents=True)
    params=d['presets'][args.preset];rng=random.Random(d['random_seed']);models=[];jobs=[]
    cfg=dict(schema_version=1,preset=args.preset,git_revision=run(['git','rev-parse','HEAD'],cwd=ROOT).stdout.strip(),allocator_base='c55ae94',parent_experiment3=BASE,manifest=relative(d),policies=policies,parameters=params,cpu=selected_cpu,allowed_cpus=allowed,build_limit_seconds=args.build_limit,toolchain=relative(tc),toolchain_sha256=tc['sha256'],manifest_sha256=sha(args.manifest),scripts_sha256={p.name:sha(p) for p in Path(__file__).parent.glob('*.py')},reused_support_sha256=sha(E3/'tools/support.py'),random_seed=d['random_seed'],profiling_baseline_only=True,hot_threshold_percent=args.hot_threshold,preflight_only=args.preflight_only)
    if suite_root:
        from suite import REVISION
        cfg['test_suite_revision']=REVISION;cfg['lit_sha256']=sha(__import__('suite').lit_path())
    write(out/'configuration.json',cfg)
    env=environment(tc)
    paranoid=Path('/proc/sys/kernel/perf_event_paranoid');env['perf_event_paranoid']=paranoid.read_text().strip() if paranoid.exists() else None
    env['perf_version']=run(['perf','--version']).stdout.strip() if shutil.which('perf') else None
    if 'uname -a' in env:
        a=env['uname -a'].split();a[1]='<collector-host>';env['uname -a']=' '.join(a)
    write(out/'environment.json',relative(env))
    snapshot=out/'runner-source';snapshot.mkdir()
    for p in Path(__file__).parent.glob('*.py'):shutil.copy2(p,snapshot/p.name)
    for w in workloads:
        if w.get('kind')=='llvm-test-suite':w['suite_root']=str(suite_root)
        for policy in policies:
            key=w['id']+'_'+policy['id'];dest=out/key;dest.mkdir();m=dict(id=key,workload=w['id'],category=w.get('category'),kind=w['kind'],policy=policy['id'],status='pending',preflight_status='pending');models.append(m)
            write(out/'models.json',models)
            if not w.get('enabled',True):m.update(status='skipped_disabled',preflight_status='skipped_disabled');continue
            b=prepare(w,policy,tc,d['target'],artifact/key);m['configure']=b['configure']
            if b['configure']['status']!='passed':m.update(status='configuration_'+b['configure']['status'],preflight_status='configuration_failure');continue
            # Helpers are built outside timing. They never count as benchmark TUs.
            if w['kind']=='llvm-test-suite':
                q=run(['cmake','--build',b['build'],'--target','build-fpcmp','build-timeit','timeit-target','fpcmp-target','build-HashProgramOutput.sh','build-litsupport','--parallel','1'],timeout=args.build_limit)
                if q.returncode:m.update(status='harness_build_failure',preflight_status='harness_build_failure',reason=relative(q.stderr[-4000:]));continue
            check=do_build(w,b,True,'preflight-build',args.build_limit);write(dest/'preflight-build.json',relative(check));m['preflight_build_status']=check['status'];m['preflight_coverage']=native_ok(app_records(check),policy)
            if check['status']!='passed':m.update(status=check['status'],preflight_status=check['status']);print('PREFLIGHT',key,m['status'],flush=True);continue
            exe=executable(w,b)
            if not exe.exists():m.update(status='missing_executable',preflight_status='missing_executable');continue
            verification=program_run(w,b,artifact/key/'verify',True);write(dest/'correctness.json',relative(verification))
            if verification['status']!='passed':m.update(status=verification['status'],preflight_status=verification['status']);continue
            coverage=m['preflight_coverage']
            if policy['trigger'] and (coverage['status']!='hybrid' or coverage.get('eligible_functions',0)==0):m.update(status='allocator_not_exercised' if coverage['status'] in ('not_invoked','hybrid') else coverage['status'],preflight_status='coverage_failure');continue
            code=inspect(exe,tc,dest);m.update(code={k:v for k,v in code.items() if k!='symbols'},preflight_status='passed',status='verified')
            write(dest/'symbols.json',code['symbols']);write(dest/'functions.json',function_table(check['jobs'],code))
            if w['kind']=='llvm-test-suite':
                from suite import public_inputs
                write(dest/'source-input-hashes.json',public_inputs(w))
            else:write(dest/'source-input-hashes.json',[dict(path=str(p.relative_to(Path(w['resolved_root']))),sha256=sha(p)) for p in sorted(Path(w['resolved_root']).rglob('*')) if p.is_file()])
            jobs.append(dict(w=w,p=policy,b=b,model=m,dest=dest,artifact=artifact/key,good=True,baseline_code=code['executable_code_sha256']))
            print('PREFLIGHT',key,'passed',coverage,flush=True)
            write(out/'models.json',models)
    write(out/'models.json',models)
    # Profile only the fixed stock Greedy builds, before looking at outcomes from
    # measured runtime rounds. No allocator-dependent hot-function selection.
    for j in jobs:
        if j['p']['trigger'] or args.no_profile:continue
        w=j['w'];root=Path(w['resolved_root']);exe=executable(w,j['b']);rt=w.get('runtime',{})
        if w['kind']=='llvm-test-suite':
            from suite import profile_command
            command=profile_command(w,j['b'])
        else:command=dict(args=rt.get('args',[]),cwd=str((root/rt.get('cwd','.')).resolve()),stdin=str(root/rt['stdin']) if rt.get('stdin') else None)
        if command.get('status')=='unsupported':record=dict(status='unsupported_profile_command',reason=command['reason'],hot_functions=None)
        else:record=profile(exe,command['args'],command['cwd'],command.get('stdin'),j['artifact']/'profile',args.hot_threshold,rt.get('timeout',60),dict(rt.get('env',{}),**command.get('env',{})))
        write(j['dest']/'profile.json',relative(record))
    if args.preflight_only:
        write(out/'COMPLETE.json',dict(status='preflight_only',cases=len(models),verified=sum(m['preflight_status']=='passed' for m in models)));write(out/'models.json',models);print('RUN',out,flush=True)
        if not args.no_analysis:
            from analysis import analyze
            analyze(out)
        return
    baseline_valid={j['w']['id'] for j in jobs if not j['p']['trigger']}
    for j in jobs:
        if j['w']['id'] not in baseline_valid:j['good']=False;j['model']['status']='not_measured_without_valid_greedy'
    for sample in range(params['compile_samples']):
        batch=[j for j in jobs if j['good']];rng.shuffle(batch)
        for j in batch:
            result=do_build(j['w'],j['b'],False,'compile-'+str(sample),args.build_limit);result.update(id=j['model']['id'],sample=sample,coverage=native_ok(app_records(result),j['p']))
            if result['status']=='passed':
                code=inspect(executable(j['w'],j['b']),tc,j['artifact']/('code-'+str(sample)))
                if code['executable_code_sha256']!=j['baseline_code']:result['status']='code_determinism_failure'
                elif j['p']['trigger'] and (result['coverage']['status']!='hybrid' or not result['coverage'].get('eligible_functions',0)):result['status']='allocator_coverage_failure'
                result['code_sha256']=code['executable_code_sha256']
            if result['status']!='passed':
                result.pop('build_seconds',None);result.pop('ra_seconds',None);result.pop('search_seconds',None);j['good']=False;j['model']['status']=result['status']
            append(out/'compilation.jsonl',relative(result))
        write(out/'models.json',models);print('COMPILE ROUND',sample+1,'complete',flush=True)
    # Revalidate the final measured executable before accepting runtime samples.
    for j in jobs:
        if j['good']:
            result=program_run(j['w'],j['b'],j['artifact']/'final-correctness',True);write(j['dest']/'final-correctness.json',relative(result))
            if result['status']!='passed':j['good']=False;j['model']['status']=result['status']
    for sample in range(-params['warmups'],params['runtime_samples']):
        batch=[j for j in jobs if j['good']];rng.shuffle(batch)
        for j in batch:
            result=program_run(j['w'],j['b'],j['artifact']/('run-'+str(sample)));result.update(id=j['model']['id'],sample=sample)
            if result['status']!='passed':j['good']=False;j['model']['status']=result['status'];result.pop('runtime_seconds',None)
            append(out/'runtime.jsonl',relative(result))
        print('RUNTIME ROUND',sample,'complete',flush=True)
    for j in jobs:
        if j['good']:j['model']['status']='complete'
    write(out/'models.json',models);write(out/'environment-after.json',relative(environment(tc)));protected();write(out/'COMPLETE.json',dict(status='complete' if all(m['status']=='complete' for m in models) else 'complete_with_failures',cases=len(models),complete=sum(m['status']=='complete' for m in models),parameters=params));write(EXP/(args.preset+'-run.json'),dict(path=str(out.relative_to(EXP))));print('RUN',out,flush=True)
    if not args.no_analysis:
        from analysis import analyze
        analyze(out)

if __name__=='__main__':
    try:main()
    except (StudyError,prior.StudyError,OSError,json.JSONDecodeError) as e:print('ERROR:',e,file=sys.stderr);sys.exit(2)
