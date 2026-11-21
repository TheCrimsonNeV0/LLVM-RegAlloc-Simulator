from pathlib import Path
import hashlib,json,os,subprocess,signal,time
EXP=Path(__file__).resolve().parents[1];ROOT=EXP.parents[2]
E1=ROOT/'native/experiments/llvm_auto_registers';BUILD=ROOT/'build/llvm-release';BIN=BUILD/'bin';STOCK=ROOT/'build/stock-bin'
FLAGS=['-O2','-target','x86_64-unknown-linux-gnu','-march=x86-64-v3','-fno-vectorize','-fno-slp-vectorize','-ffp-contract=off','-resource-dir',str(BUILD/'lib/clang/21')]
POLICIES=[('greedy',None,None,None)]+[(f'{t}_{r}_{m}',t,r,m) for t in ('all','conflict') for r in ('sum','max') for m in ('budgeted','forced')]
def sha(p):return hashlib.file_digest(Path(p).open('rb'),'sha256').hexdigest()
def run(cmd,timeout=180,**kw):
    # Kill the process group on timeout, including a /usr/bin/time child compiler.
    cmd=list(map(str,cmd));p=subprocess.Popen(cmd,text=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE,start_new_session=True,**kw)
    try:out,err=p.communicate(timeout=timeout);return subprocess.CompletedProcess(cmd,p.returncode,out,err)
    except subprocess.TimeoutExpired:
        os.killpg(p.pid,signal.SIGKILL);out,err=p.communicate();return subprocess.CompletedProcess(cmd,124,out,err+'\nEXTERNAL_PROCESS_WALL_LIMIT '+str(timeout)+' seconds\n')
def options(t,r,m,trace=False,dump=None,budget=None,global_budget=None,depth=2):
    if not t:return []
    flags=['-chess-hybrid-enable',f'-chess-hybrid-trigger={t}',f'-chess-hybrid-risk={r}',f'-chess-hybrid-mode={m}',f'-chess-hybrid-depth={depth}','-chess-hybrid-width=3','-chess-hybrid-quiescence=2',f'-chess-hybrid-global-budget={100000 if global_budget is None else global_budget}',f'-chess-hybrid-decision-budget={10000 if budget is None else budget}']
    if trace:flags+=['-chess-hybrid-trace']
    if dump:flags+=['-chess-hybrid-dump='+str(dump)]
    return [x for f in flags for x in ('-mllvm',f)]
def records(stderr):return [json.loads(l[len('CHESS_HYBRID '):]) for l in stderr.splitlines() if l.startswith('CHESS_HYBRID ')]
def environment():
    out={}
    for cmd in (['uname','-a'],['lscpu'],['free','-h'],['gcc','--version'],[BIN/'clang','--version']):
        p=run(cmd);out[' '.join(map(str,cmd))]=p.stdout+p.stderr
    for p in [*Path('/sys/devices/system/cpu').glob('cpu[0-9]*/cpufreq/scaling_governor'),*Path('/sys/devices/system/cpu').glob('cpu[0-9]*/cpufreq/scaling_cur_freq'),*Path('/sys/class/thermal').glob('thermal_zone*/temp'),Path('/sys/devices/system/cpu/intel_pstate/no_turbo')]:
        try:out[str(p)]=p.read_text().strip()
        except OSError:pass
    out['affinity']=sorted(os.sched_getaffinity(0));out['os_release']=Path('/etc/os-release').read_text();return out
def append(path,row):
    with path.open('a') as f:f.write(json.dumps(row)+'\n')
