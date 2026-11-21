"""Baseline-only perf self-sample attribution; restrictions stay explicit."""
from common import *
import re,collections

def parse_report(text,threshold=5,min_samples=200):
    rows=[]
    for line in text.splitlines():
        if line.lstrip().startswith('#'):continue
        a=[x.strip() for x in line.split('\t')]
        if len(a)<4:continue
        try:count=int(a[1].replace(',',''))
        except ValueError:continue
        symbol=re.sub(r'^\[[.k?]\]\s*','',a[3]);rows.append(dict(dso=a[2],symbol=symbol,samples=count))
    total=sum(r['samples'] for r in rows)
    for r in rows:r['sample_percent']=100*r['samples']/total if total else None
    hot=[r for r in rows if r['sample_percent'] is not None and r['sample_percent']>=threshold]
    return dict(status='profiled' if total else 'no_samples',attribution='self sample-count share over all captured user-space DSOs; not children/call-chain time or period-weighted perf percentage',threshold_percent=threshold,total_samples=total,reliability='adequate_sample_count_only' if total>=min_samples else 'low_sample_count',minimum_samples=min_samples,functions=sorted(rows,key=lambda r:(-r['samples'],r['dso'],r['symbol'])),hot_functions=sorted(hot,key=lambda r:-r['samples']) if total else None)

def profile(exe,args,cwd,stdin,dest,threshold=5,timeout=60,environment=None):
    dest.mkdir(parents=True,exist_ok=True)
    if not shutil.which('perf'):return dict(status='unavailable',reason='perf executable not installed',hot_functions=None)
    data=dest/'perf.data';cmd=['perf','record','-q','-e','cycles:u','-F','499','-o',data,'--',exe,*args]
    inp=Path(stdin).read_text() if stdin else None
    env=dict(os.environ,LC_ALL='C',TZ='UTC',OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1');env.update(environment or {})
    p=run(cmd,cwd=cwd,input=inp,timeout=timeout,env=env)
    (dest/'perf.stderr').write_text(p.stderr)
    if p.returncode:
        return dict(status='timeout' if p.returncode==124 else 'permission_or_profiler_failure',returncode=p.returncode,reason=relative(p.stderr[:4000]),command=relative(list(map(str,cmd))),hot_functions=None)
    q=run(['perf','report','--stdio','--no-children','--no-demangle','--show-nr-samples','--percent-limit','0','--field-separator','\t','--sort','dso,symbol','-i',data],timeout=timeout)
    (dest/'perf-report.txt').write_text(q.stdout)
    if q.returncode:return dict(status='report_failure',reason=q.stderr,hot_functions=None)
    result=parse_report(q.stdout,threshold);result['command']=relative(list(map(str,cmd)));return result
