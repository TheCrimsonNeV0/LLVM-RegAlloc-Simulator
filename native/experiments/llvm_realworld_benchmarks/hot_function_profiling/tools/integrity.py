#!/usr/bin/env python3
"""Verify publication inventory and accepted cohorts without external binaries."""
from preflight import *
import gzip,collections
from samples import summarize

def verify(root=EXT):
    root=Path(root);manifest=read(root/'DATA_SHA256.json')
    for name,want in manifest.items():
        path=(root/name).resolve()
        if root.resolve() not in path.parents or not path.is_file() or sha(path)!=want:raise StudyError('Dataset hash mismatch: '+name)
    cohorts=[]
    for folder in sorted((root/'runs').glob('evaluation_*')):
        models=read(folder/'models.json');cs=lines(folder/'compilation.jsonl');rs=lines(folder/'runtime.jsonl')
        for m in models:
            if m['status']=='complete':
                c=[r for r in cs if r['id']==m['id'] and r['status']=='passed'];r=[r for r in rs if r['id']==m['id'] and r['status']=='passed' and r['sample']>=0]
                if len(c)!=m.get('expected_compile_samples',10) or len(r)!=30 or len({x['block'] for x in r})!=3:raise StudyError('Complete-case sample counts invalid: '+m['id'])
            for f in [folder/m['id']/'profile/summary.json']:
                if not f.exists():continue
                summary=read(f);archive=f.parent/'decoded-samples.json.gz'
                if archive.exists():
                    samples=json.loads(gzip.decompress(archive.read_bytes()))['samples']
                    if len(samples)!=summary['total_samples']:raise StudyError('Decoded sample count mismatch: '+m['id'])
                    if sha(archive)!=summary['export_sha256']:raise StudyError('Sample export hash mismatch: '+m['id'])
                    plan=read(folder/m['id']/'batch-plan.json');again=summarize(samples,Path(plan['command'][0]).name,summary['threshold_percent'])
                    for key in ('total_samples','application_samples','application_resolved_samples','missing_leaf_samples'):
                        if again[key]!=summary[key]:raise StudyError('Recomputed sample metric differs: '+m['id']+' '+key)
                    key=lambda r:(r['dso'],r['symbol'],r['samples'])
                    if sorted(map(key,again['rankings']))!=sorted(map(key,summary['rankings'])):raise StudyError('Recomputed function ranking differs: '+m['id'])
        cohorts.append(dict(run=folder.name,cases=len(models),complete=sum(m['status']=='complete' for m in models),compile_rows=len(cs),runtime_rows_including_warmups=len(rs)))
    result=dict(hash_checked_files=len(manifest),cohorts=cohorts);print(json.dumps(result,indent=2));return result
if __name__=='__main__':verify()
