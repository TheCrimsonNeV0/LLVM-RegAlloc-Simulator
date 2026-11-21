"""Pinned public LLVM test-suite, native CMake/lit verification and real-time files."""
from common import *
import re,hashlib
REVISION='2834619c5f535a36498daffc470cf3f4ae12a4f9'
URL='https://github.com/llvm/llvm-test-suite.git'
SUITE=ROOT/'build/realworld-test-suite'

def obtain(fetch=False):
    if not (SUITE/'.git').exists():
        if not fetch:raise StudyError('Public LLVM suite missing: run --fetch-suite.')
        p=run(['git','clone','--depth','1','--branch','llvmorg-21.1.0',URL,SUITE],timeout=900)
        if p.returncode:raise StudyError('Test-suite clone failed: '+p.stderr)
    p=run(['git','rev-parse','HEAD'],cwd=SUITE)
    if p.stdout.strip()!=REVISION:raise StudyError('LLVM test-suite revision mismatch; require '+REVISION)
    p=run(['git','status','--porcelain','--untracked-files=no'],cwd=SUITE)
    if p.stdout:raise StudyError('Pinned public suite source has local changes.')
    return SUITE

def lit_path():
    # PyPI does not provide lit 21.1.0. Use the exact version in the pinned LLVM
    # source downloaded by the stock/hybrid build, rather than a newer pip lit.
    roots=[ROOT/'build/realworld-llvm/llvm-project-llvmorg-21.1.0',ROOT/'build/depth-width-llvm/llvm-project-llvmorg-21.1.0',ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0']
    for root in roots:
        p=root/'llvm/utils/lit/lit.py'
        if p.exists():
            v=run([sys.executable,p,'--version'])
            if v.returncode==0 and v.stdout.startswith('lit 21.1.0'):return p
    raise StudyError('Pinned lit source missing. Build pinned LLVM with --fresh-stock; its llvm/utils/lit/lit.py is used directly.')

def run_lit(w,b,dest,limit):
    test=b['build']/w['test_file'];dest.mkdir(parents=True,exist_ok=True)
    for old in (test.parent/'Output').glob(test.name+'*.time'):old.unlink()
    cmd=[sys.executable,lit_path(),'-j','1','-v','-o',dest/'lit.json',test]
    env=dict(os.environ,LC_ALL='C',TZ='UTC',OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1');env.update(w.get('runtime',{}).get('env',{}))
    start=time.perf_counter();p=run(cmd,timeout=limit,env=env);elapsed=time.perf_counter()-start
    result=dict(status='timeout' if p.returncode==124 else 'verification_failure',returncode=p.returncode,verification_wall_seconds=elapsed,command=relative(cmd))
    (dest/'lit.stdout').write_text(p.stdout);(dest/'lit.stderr').write_text(p.stderr)
    if (dest/'lit.json').exists():
        data=read(dest/'lit.json');tests=data.get('tests',[]);result['lit_tests']=[dict(name=t['name'],code=t['code'],metrics=t.get('metrics',{})) for t in tests]
        if p.returncode==0 and len(tests)==1 and tests[0]['code']=='PASS':result['status']='passed'
        elif tests and tests[0]['code'] in ('UNSUPPORTED','NOEXE'):result['status']='unsupported' if tests[0]['code']=='UNSUPPORTED' else 'missing_executable'
    # Upstream exec_time is USER CPU time. Preserve it, but measure program WALL
    # time from the same upstream timeit summary's real field, not from lit launch.
    if result['status']=='passed':
        timefiles=list((test.parent/'Output').glob(test.name+'*.time'))
        summaries=[]
        for file in sorted(timefiles):
            text=file.read_text();values={m.group(1):float(m.group(2)) for m in re.finditer(r'^(real|user|sys)\s+([0-9.]+)',text,re.M)}
            if 'real' in values:summaries.append(dict(file=relative(str(file)),**values))
        if not summaries:result['status']='missing_wall_timer'
        else:result.update(runtime_seconds=sum(t['real'] for t in summaries),user_seconds=sum(t.get('user',0) for t in summaries),system_seconds=sum(t.get('sys',0) for t in summaries),timeit_summaries=summaries,timing_method='LLVM test-suite timeit real (4 decimal seconds); lit/user CPU metric stored separately')
        result['test_definition']=test.read_text()
        result['output_sha256']={p.name:sha(p) for p in (test.parent/'Output').glob(test.name+'*.out')}
    return result

def public_inputs(w):
    root=Path(w['resolved_root']);files=[]
    for p in sorted(root.rglob('*')):
        if p.is_file():files.append(dict(path=str(p.relative_to(root)),sha256=sha(p),bytes=p.stat().st_size))
    return files

def profile_command(w,b):
    # Reuse the pinned suite's shell-command parser, never execute a reconstructed
    # shell string. Complex/multiple-run plans are explicitly unsupported here.
    import importlib.util,shlex
    spec=importlib.util.spec_from_file_location('e4_suite_shell',Path(w['suite_root'])/'litsupport/shellcommand.py');module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
    test=b['build']/w['test_file'];runs=[l.split(':',1)[1].strip() for l in test.read_text().splitlines() if l.startswith('RUN:')]
    if len(runs)!=1:return dict(status='unsupported',reason='Profiling requires one upstream RUN command; lit still verifies all commands.')
    text=runs[0].replace('%S',shlex.quote(str(test.parent))).replace('%s',shlex.quote(str(test))).replace('%o',shlex.quote(str(b['directory']/'profile-output')))
    try:c=module.parse(text)
    except Exception as e:return dict(status='unsupported',reason=str(e))
    return dict(args=c.arguments,cwd=c.workdir or str(test.parent),stdin=c.stdin,env=c.envvars)
