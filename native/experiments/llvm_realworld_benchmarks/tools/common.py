"""Experiment 4 infrastructure; historical modules are imported read-only."""
from pathlib import Path
import importlib.util,json,hashlib,os,sys,subprocess,platform,shutil,time
ROOT=Path(__file__).resolve().parents[4]
EXP=ROOT/'native/experiments/llvm_realworld_benchmarks'
BASE='9a9e0fd1be4237560175afe512db0a879f7e6eac'
E3=ROOT/'native/experiments/llvm_depth_width_ablation'
E2=ROOT/'native/experiments/llvm_hybrid_search'
sys.path.insert(0,str(E3/'tools'))
import support as prior
spec=importlib.util.spec_from_file_location('e4_prior_metrics',E3/'tools/analyze.py');metrics=importlib.util.module_from_spec(spec);spec.loader.exec_module(metrics)
sys.path.pop(0)
records=prior.records;append=prior.append
def sha(path):
    with Path(path).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def run(cmd,timeout=180,**kw):
    # Historical helper has no stdin parameter. Keep its process-group semantics
    # for application input as well, without changing the historical module.
    if 'input' not in kw:return prior.run(cmd,timeout=timeout,**kw)
    import signal
    data=kw.pop('input');cmd=list(map(str,cmd))
    p=subprocess.Popen(cmd,text=True,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,start_new_session=True,**kw)
    try:out,err=p.communicate(input=data,timeout=timeout)
    except subprocess.TimeoutExpired:
        os.killpg(p.pid,signal.SIGKILL);out,err=p.communicate()
        return subprocess.CompletedProcess(cmd,124,out,err+'\nEXTERNAL_PROCESS_WALL_LIMIT '+str(timeout)+' seconds\n')
    return subprocess.CompletedProcess(cmd,p.returncode,out,err)
stats=metrics.stats;paired=metrics.paired
class StudyError(Exception):pass
POLICIES=[dict(id='greedy',trigger=None),dict(id='conflict_max_d1_w2',trigger='conflict',risk='max',mode='forced',depth=1,width=2,quiescence=2),dict(id='conflict_max_d2_w3',trigger='conflict',risk='max',mode='forced',depth=2,width=3,quiescence=2),dict(id='conflict_sum_d2_w3',trigger='conflict',risk='sum',mode='forced',depth=2,width=3,quiescence=2)]

def write(path,value):
    path=Path(path);path.parent.mkdir(parents=True,exist_ok=True);tmp=path.with_name(path.name+'.tmp');tmp.write_text(json.dumps(value,indent=2,sort_keys=True,default=str)+'\n');tmp.replace(path)
def read(path):return json.loads(Path(path).read_text())
def lines(path):return [json.loads(l) for l in Path(path).read_text().splitlines()] if Path(path).exists() else []
def protected():
    p=run(['git','diff',BASE,'--name-only','--','.',':!native/experiments/llvm_realworld_benchmarks',':!README.md'],cwd=ROOT)
    if p.returncode or p.stdout:raise StudyError('Protected historical/allocator files changed: '+p.stdout)
def toolchain():
    local=ROOT/'build/realworld-llvm/toolchain.json'
    tc=read(local) if local.exists() else prior.toolchain()
    for k,v in tc['sha256'].items():
        if not Path(tc[k]).is_file() or sha(tc[k])!=v:raise StudyError('Compiler/tool hash mismatch: '+k)
    return tc

def environment(tc):
    env=prior.environment(tc)
    if 'uname -a' in env:
        a=env['uname -a'].split();a[1]='<collector-host>';env['uname -a']=' '.join(a)
    return env
def cpu(value):return prior.cpu_choice(value)
def allocator_flags(p):return prior.options(p) if p['trigger'] else []
def native_ok(recs,p):
    if not p['trigger']:return dict(status='stock',functions=0,searching_functions=0)
    if not recs:return dict(status='not_invoked',functions=0,searching_functions=0)
    bad=[r for r in recs if r.get('status')!='hybrid' or r.get('greedy_decisions',0) or r.get('whole_function_fallbacks',0) or r.get('logical_budget_enabled') or r.get('budget_fallbacks',0) or r.get('completed_searches',0)!=r.get('searches',0)]
    return dict(status='invalid_hybrid_coverage' if bad else 'hybrid',functions=len(recs),eligible_functions=sum(r.get('decisions_count',0)>0 for r in recs),searching_functions=sum(r.get('searches',0)>0 for r in recs))
def status(p):
    if p.returncode==124:return 'timeout'
    if 'Bad machine code' in p.stderr or 'MachineVerifier' in p.stderr:return 'verifier_failure'
    if p.returncode<0:return 'crash'
    return 'compilation_failure' if p.returncode else 'passed'

def relative(value):
    """Portable metadata only; commands still execute against resolved paths."""
    if isinstance(value,Path):value=str(value)
    if isinstance(value,str):return value.replace(str(ROOT),'${CHECKOUT}')
    if isinstance(value,list):return [relative(x) for x in value]
    if isinstance(value,dict):return {relative(k):relative(v) for k,v in value.items()}
    return value
