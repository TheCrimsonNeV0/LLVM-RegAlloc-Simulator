"""Decoded perf-script self samples. Counts are distinct from inclusive hotness."""
import re,collections
from pathlib import Path
HEADER=re.compile(r'^(.+?)\s+(\d+)(?:/(\d+))?\s+(\d+\.\d+):\s+(\d+)\s+(\S+):\s*(.*)$')
FRAME=re.compile(r'^\s*([0-9a-fA-F]+)\s+(.+?)\s+\((.*)\)\s*$')
def symbol_name(text):return re.sub(r'\+0x[0-9a-fA-F]+$','',text)
def parse_samples(text):
    samples=[];current=None;unknown=[]
    for line in text.splitlines():
        if not line.strip():continue
        h=HEADER.match(line)
        if h:
            current=dict(comm=h[1],pid=int(h[2]),tid=int(h[3] or h[2]),timestamp=h[4],period=int(h[5]),event=h[6],frames=[]);samples.append(current)
            line=h[7]
            if not line.strip():continue
        f=FRAME.match(line)
        if f and current is not None:current['frames'].append(dict(ip=f[1],symbol=symbol_name(f[2]),symbol_with_offset=f[2],dso=f[3]))
        elif line.strip() and not line.startswith('#'):unknown.append(line)
    return samples,unknown

def lost_samples(report):
    m=re.search(r'^#\s*Total Lost Samples:\s*(\d+)',report,re.M)
    return int(m[1]) if m else None

def summarize(samples,executable,threshold=5):
    counts=collections.Counter();missing=0
    for s in samples:
        if not s['frames']:missing+=1;continue
        f=s['frames'][0];counts[(f['dso'],f['symbol'])]+=1
    total=len(samples);app=sum(n for (d,s),n in counts.items() if Path(d).name==executable);resolved=sum(n for (d,s),n in counts.items() if Path(d).name==executable and s not in ('[unknown]','unknown','0x0'))
    rows=[]
    for (d,s),n in sorted(counts.items(),key=lambda t:(-t[1],t[0])):
        own=Path(d).name==executable;share=100*n/app if own and app else None
        rows.append(dict(dso=d,symbol=s,samples=n,is_application=own,app_self_sample_percent=share,all_user_self_sample_percent=100*n/total if total else None,hot=bool(own and share is not None and share>=threshold and s!='[unknown]')))
    return dict(total_samples=total,application_samples=app,application_resolved_samples=resolved,application_symbol_resolution_fraction=resolved/app if app else None,missing_leaf_samples=missing,events=sorted({s['event'] for s in samples}),threshold_percent=threshold,denominator='all sampled leaves in the selected application executable, including unresolved application symbols; shared libraries and driver excluded; all-user share retained separately',rankings=rows,hot_functions=[r for r in rows if r['hot']] if app else None)

def validate_probe(summary,samples,minimum=200):
    stacks=sum(all(n in [f['symbol'] for f in s['frames']] for n in ['profile_inner','profile_outer','main']) for s in samples)
    fraction=stacks/len(samples) if samples else 0
    checks=dict(enough_samples=len(samples)>=minimum,known_stack_fraction=fraction>=.95,symbol_resolution=(summary.get('application_symbol_resolution_fraction') or 0)>=.99,no_lost_samples=summary.get('lost_samples')==0,all_lines_parsed=not summary.get('unparsed_lines'))
    return dict(passed=all(checks.values()),checks=checks,expected_stack_sample_fraction=fraction)
