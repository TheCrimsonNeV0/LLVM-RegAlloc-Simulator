"""Saved Stage-A access evidence, not invented hot-function/performance data."""
from pathlib import Path
import json,csv,hashlib

def analyze(path):
    path=Path(path)
    if (path/'DATA_SHA256.json').exists():verify_data(path)
    trials=json.loads((path/'trials.json').read_text());env=json.loads((path/'environment.json').read_text());complete=json.loads((path/'COMPLETE.json').read_text());dest=path/'analysis';dest.mkdir(exist_ok=True)
    rows=[]
    for i,t in enumerate(trials):
        raw=json.loads((path/('record-'+str(i)+'.json')).read_text())
        rows.append(dict(event=t['event'],status=t['status'],returncode=t['returncode'],sample_count=t.get('parsed',{}).get('total_samples'),hot_functions=None,error=raw['stderr']))
    (dest/'event-status.json').write_text(json.dumps(rows,indent=2,sort_keys=True)+'\n')
    with (dest/'event-status.csv').open('w') as f:
        w=csv.DictWriter(f,list(rows[0]) if rows else ['event','status']);w.writeheader();w.writerows(rows)
    text=['# Stage A: actual profiling access','',f'Status: **{complete["status"]}**; downstream stages permitted: **{complete["downstream_allowed"]}**.', '',f'perf_event_paranoid: `{env["perf_event_paranoid"]}`. Direct user-only cpu-clock perf_event_open: `{env["perf_event_open"]}`.','', '|Diagnostic event|Status|Exit code|Collected samples|','|---|---|---:|---:|']
    for r in rows:text.append('|'+ '|'.join(str(r[k]) if r[k] is not None else 'unavailable' for k in ('event','status','returncode','sample_count'))+'|')
    text+=['','This known-executable diagnostic is not an application hot-function result. Event listing is not permission to open events. Diagnostic events are not interchangeable measurements.']
    text+=['','Stage A passed with the declared primary event; see the separate application evaluation for baseline hot functions and performance.'] if complete['status']=='passed' else ['','Figures A–F omitted for this attempt: the profiling gate did not pass. Existing Experiment 4 timings are preserved historical evidence, not new multi-block measurements.']
    (dest/'STATUS.md').write_text('\n'.join(text)+'\n')
    inventory={str(p.relative_to(path)):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(path.glob('*.json')) if p.name!='DATA_SHA256.json'}
    (dest/'DATA_SHA256.json').write_text(json.dumps(inventory,indent=2,sort_keys=True)+'\n')
    print('ANALYSIS',dest)

def verify_data(path):
    path=Path(path)
    for name,expected in json.loads((path/'DATA_SHA256.json').read_text()).items():
        if hashlib.sha256((path/name).read_bytes()).hexdigest()!=expected:raise ValueError('Dataset hash mismatch: '+name)
