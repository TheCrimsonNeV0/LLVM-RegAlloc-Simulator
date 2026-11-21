from pathlib import Path
import hashlib,json,os,subprocess
EXP=Path(__file__).resolve().parents[1];ROOT=EXP.parents[2]
BUILD=ROOT/'build/llvm-release';STOCK=ROOT/'build/stock-bin';BIN=BUILD/'bin'
FLAGS=['-O2','-target','x86_64-unknown-linux-gnu','-march=x86-64-v3','-fno-vectorize','-fno-slp-vectorize','-ffp-contract=off','-resource-dir',str(BUILD/'lib/clang/21')]
POLICIES=[('greedy',None,None)]+[(f'{t}_{r}',t,r) for t in ('all_decisions','conflict_triggered') for r in ('sum','max')]
def sha(p):return hashlib.file_digest(Path(p).open('rb'),'sha256').hexdigest()
def run(cmd,**kwargs):return subprocess.run(list(map(str,cmd)),text=True,capture_output=True,**kwargs)
def records(stderr):return [json.loads(line[len('CHESSRA_AUTO '):]) for line in stderr.splitlines() if line.startswith('CHESSRA_AUTO ')]
def options(trigger,risk,k=0,compact=False,dump=None,budget=None):
    if not trigger:return []
    flags=['-chessra-auto-enable',f'-chessra-auto-trigger={trigger}',f'-chessra-auto-risk={risk}',f'-chessra-auto-register-limit={k}','-chessra-auto-depth=2','-chessra-auto-width=3','-chessra-auto-quiescence=2','-chessra-auto-global-budget=100000',f'-chessra-auto-decision-budget={10000 if budget is None else budget}']
    if compact:flags+=['-chessra-auto-compact-report']
    if dump:flags+=['-chessra-auto-dump-dir='+str(dump)]
    return [x for flag in flags for x in ('-mllvm',flag)]
def environment():
    out={}
    for cmd in (['uname','-a'],['lscpu'],['free','-h'],['gcc','--version'],[str(BIN/'clang'),'--version']):
        p=run(cmd);out[' '.join(cmd)]=p.stdout+p.stderr
    for p in [*Path('/sys/devices/system/cpu').glob('cpu[0-9]*/cpufreq/scaling_governor'),*Path('/sys/class/thermal').glob('thermal_zone*/temp'),*Path('/sys/class/thermal').glob('thermal_zone*/type'),Path('/sys/devices/system/cpu/intel_pstate/no_turbo')]:
        try:out[str(p)]=p.read_text().strip()
        except OSError:pass
    out['os_release']=Path('/etc/os-release').read_text()
    out['affinity']=sorted(os.sched_getaffinity(0));return out
