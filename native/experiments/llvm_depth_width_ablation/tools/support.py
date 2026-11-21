"""Portable orchestration; reuse Experiment 2 without writing to its directory."""
from pathlib import Path
import importlib.util,json,os,hashlib,subprocess,platform,shutil,sys,re
ROOT=Path(__file__).resolve().parents[4];EXP=ROOT/'native/experiments/llvm_depth_width_ablation';E2=ROOT/'native/experiments/llvm_hybrid_search'
spec=importlib.util.spec_from_file_location('exp2_process_support',E2/'tools/common.py');old=importlib.util.module_from_spec(spec);spec.loader.exec_module(old)
run=old.run;records=old.records;sha=old.sha;append=old.append
BASE='c55ae94';LLVM='3623fe661ae35c6c80ac221f14d85be76aa870f1';ARCHIVE_SHA='fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f'
class StudyError(Exception):pass

def require_commands(names):
    missing=[n for n in names if not shutil.which(n)]
    if missing:raise StudyError('Missing commands: '+', '.join(missing)+'. See README dependency installation; no measurement was started.')
def check_cmake():
    p=run(['cmake','--version']);m=re.search(r'cmake version (\d+)\.(\d+)\.(\d+)',p.stdout)
    if p.returncode or not m or tuple(map(int,m.groups()))<(3,20,0):raise StudyError('CMake >=3.20 is required. Install a newer CMake before --fresh-stock; no measurement was started.')
def check_telemetry(case,rec):
    if not case['trigger']:return
    if len(rec)!=1 or rec[0].get('status')!='hybrid' or rec[0].get('whole_function_fallbacks',0) or rec[0].get('greedy_decisions',0):raise StudyError('Unexpected hybrid coverage for '+case['id'])
    r=rec[0]
    if case['mode']=='forced' and (r.get('budget_fallbacks',0) or r.get('budget_exhaustions',0) or r.get('searches',0)!=r.get('completed_searches',0)):raise StudyError('Forced search did not complete: '+case['id'])
def cpu_choice(value):
    allowed=sorted(os.sched_getaffinity(0))
    if not allowed:raise StudyError('No allowed CPU affinity found.')
    try:cpu=allowed[0] if value=='auto' else int(value)
    except ValueError:raise StudyError('--cpu must be auto or an integer; available: '+str(allowed))
    if cpu not in allowed:raise StudyError(f'CPU {cpu} is not permitted; choose one of {allowed}.')
    return cpu

def load_study(path):
    path=Path(path).resolve()
    try:d=json.loads(path.read_text())
    except (OSError,json.JSONDecodeError) as e:raise StudyError('Cannot read study manifest: '+str(e))
    if d.get('schema_version')!=1:raise StudyError('Only manifest schema_version=1 is supported.')
    for name in ('smoke','pilot','full'):
        for key,minimum in (('compile_samples',1),('runtime_samples',1),('warmups',2)):
            n=d.get('presets',{}).get(name,{}).get(key)
            if type(n)!=int or n<minimum:raise StudyError(f'Preset {name}: {key} must be an integer >= {minimum}.')
    if not isinstance(d.get('calibration_target_seconds'),(int,float)) or d['calibration_target_seconds']<=0:raise StudyError('Positive calibration_target_seconds required.')
    for key,zero in [('depths',False),('widths',False),('quiescences',True)]:
        xs=d.get(key,[])
        if not xs or len(set(xs))!=len(xs) or any(type(x)!=int or x<(0 if zero else 1) for x in xs):raise StudyError(f'{key} must contain distinct valid integers.')
    if not d.get('policies') or not d.get('workloads'):raise StudyError('At least one policy and workload are required.')
    for k,minimum in [('depth',1),('width',1),('quiescence',0)]:
        if type(d.get('control',{}).get(k))!=int or d['control'][k]<minimum:raise StudyError('Invalid control '+k)
    seen=set()
    for w in d['workloads']:
        if not w.get('id') or w['id'] in seen or not all(c.isalnum() or c in '_-' for c in w['id']):raise StudyError('Workload IDs must be unique, portable names.')
        seen.add(w['id'])
        if any('chess-hybrid' in f or 'chessra-' in f or 'regalloc=' in f for f in w.get('compiler_flags',[])):raise StudyError('Allocator flags belong in the matrix, not shared compiler_flags.')
        if w.get('kind')!='kernel_u64_v1' or w.get('language')!='c' or len(w.get('sources',[]))!=1:raise StudyError('Runtime support currently requires one C source with kind=kernel_u64_v1; arbitrary C/C++ programs are not implemented.')
        if any(v is not None for v in w.get('future_program_input',{}).values()):raise StudyError('future_program_input fields are reserved; custom program execution is not implemented.')
        src=(path.parent/w['sources'][0]).resolve()
        if not src.is_file():raise StudyError('Missing workload source: '+str(src))
        w['resolved_sources']=[str(src)]
        if w.get('sha256') and sha(src)!=w['sha256']:raise StudyError('Workload source hash mismatch: '+w['id'])
        for k in ('rounds','initial_repetitions'):
            if type(w.get(k))!=int or w[k]<=0:raise StudyError(f'Workload {w["id"]}: positive {k} required.')
    for p in d['policies']:
        if p.get('trigger') not in ('all','conflict') or p.get('risk') not in ('sum','max') or p.get('mode') not in ('forced','budgeted'):raise StudyError('Unsupported policy values.')
    if len({json.dumps(p,sort_keys=True) for p in d['policies']})!=len(d['policies']):raise StudyError('Duplicate policies.')
    d['manifest_path']=str(path);return d

def matrix(d,preset):
    out=[];c=d['control']
    ws=d['workloads'][:1] if preset=='smoke' else d['workloads']
    ps=d['policies'][:1] if preset=='smoke' else d['policies']
    for w in ws:
        out.append(dict(id=w['id']+'_greedy',workload=w['id'],policy='greedy',trigger=None,risk=None,mode=None,depth=None,width=None,quiescence=None,control=False))
        dims=[(c['depth'],c['width'],c['quiescence'])] if preset=='smoke' else [(a,b,q) for a in d['depths'] for b in d['widths'] for q in d['quiescences']]
        if (c['depth'],c['width'],c['quiescence']) not in dims:dims.append((c['depth'],c['width'],c['quiescence']))
        for p in ps:
            name='_'.join(p[k] for k in ('trigger','risk','mode'))
            for depth,width,q in dims:
                out.append(dict(id=f'{w["id"]}_{name}_d{depth}_w{width}_q{q}',workload=w['id'],policy=name,**p,depth=depth,width=width,quiescence=q,control=(depth==c['depth'] and width==c['width'] and q==c['quiescence'])))
    if len({x['id'] for x in out})!=len(out):raise StudyError('Generated duplicate matrix IDs.')
    return out

def options(case,trace=False,dump=None):
    if not case['trigger']:return []
    a=old.options(case['trigger'],case['risk'],case['mode'],trace=trace,dump=dump,depth=case['depth'])
    return [f'-chess-hybrid-width={case["width"]}' if x.startswith('-chess-hybrid-width=') else f'-chess-hybrid-quiescence={case["quiescence"]}' if x.startswith('-chess-hybrid-quiescence=') else x for x in a]

def flags(study,tc,w=None):
    t=study['target'];a=[t['optimization'],'-target',t['triple'],'-march='+t['cpu'],'-fno-vectorize','-fno-slp-vectorize','-ffp-contract=off','-resource-dir',tc['resource_dir']]
    return a+(w.get('compiler_flags',[]) if w else [])

def toolchain():
    local=ROOT/'build/depth-width-llvm/toolchain.json'
    if local.exists():
        d=json.loads(local.read_text())
        if all(Path(d[k]).is_file() for k in ('clang','llc','stock_clang','objdump','size')):
            if all(sha(d[k])==v for k,v in d['sha256'].items()):return d
            raise StudyError('Local toolchain hashes changed. Rebuild with --fresh-stock or inspect '+str(local))
    stock=ROOT/'build/stock-bin';binary=ROOT/'build/llvm-release/bin';manifest=stock/'manifest.json'
    if manifest.exists() and (binary/'clang').exists():
        sm=json.loads(manifest.read_text());expected=json.loads((E2/'build.json').read_text())
        if sha(stock/'clang')!=sm['sha256']['clang']:raise StudyError('Stock compiler hash mismatch.')
        if sha(binary/'clang')!=expected['toolchain_sha256']['clang'] or sha(binary/'llc')!=expected['toolchain_sha256']['llc']:raise StudyError('Existing hybrid binary differs from validated Experiment 2; use --fresh-stock.')
        return dict(clang=str(binary/'clang'),llc=str(binary/'llc'),stock_clang=str(stock/'clang'),stock_llc=str(stock/'llc'),objdump=str(binary/'llvm-objdump'),size=str(binary/'llvm-size'),resource_dir=str(ROOT/'build/llvm-release/lib/clang/21'),sha256={k:sha(v) for k,v in dict(clang=binary/'clang',llc=binary/'llc',stock_clang=stock/'clang',stock_llc=stock/'llc',objdump=binary/'llvm-objdump',size=binary/'llvm-size').items()},origin='hash-verified Experiment 2 artifacts')
    raise StudyError('No validated LLVM toolchain found. Run this entry point with --fresh-stock --build-only first; see README clean-clone instructions.')

def environment(tc):
    old.BIN=Path(tc['clang']).parent
    d=old.environment();d['platform']=platform.platform();d['runner_python']=dict(executable=sys.executable,version=sys.version);d['selected_environment']={k:os.environ[k] for k in ('CC','CXX','CFLAGS','CXXFLAGS','LDFLAGS','OMP_NUM_THREADS','OPENBLAS_NUM_THREADS') if k in os.environ}
    for cmd in (['cmake','--version'],['ninja','--version'],['ld.lld','--version'],['python3','--version'],[tc['stock_clang'],'--version']):
        if shutil.which(cmd[0]) or Path(cmd[0]).exists():p=run(cmd);d[' '.join(cmd)]=p.stdout+p.stderr
    return d

def preserved():
    # Publication updates the root guide and preserves its original simulator
    # text verbatim at this explicit documentation destination.
    p=run(['git','diff','8b6223f','--','.',':!native/experiments/llvm_depth_width_ablation',':!README.md',':!docs/PYTHON_SIMULATOR.md'])
    if p.returncode or p.stdout:raise StudyError('Historical tracked files changed outside Experiment 3. Inspect git diff before proceeding.')
    return True
