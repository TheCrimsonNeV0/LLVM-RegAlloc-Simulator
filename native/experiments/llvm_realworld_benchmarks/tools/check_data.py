"""Verify immutable observation hashes, sample counts, and verifier evidence."""
from common import *
def verify():
    expected=read(EXP/'DATA_SHA256.json')
    for name,digest in expected.items():
        p=EXP/name
        if not p.is_file() or sha(p)!=digest:raise StudyError('Published dataset differs: '+name)
    counts=[]
    for folder in sorted((EXP/'runs').iterdir()):
        if not (folder/'configuration.json').exists():continue
        cfg=read(folder/'configuration.json');models=read(folder/'models.json') if (folder/'models.json').exists() else [];c=lines(folder/'compilation.jsonl');r=lines(folder/'runtime.jsonl')
        for m in models:
            if m['status']!='complete':continue
            cs=[x for x in c if x['id']==m['id'] and x['status']=='passed'];rs=[x for x in r if x['id']==m['id'] and x['status']=='passed' and x['sample']>=0];ws=[x for x in r if x['id']==m['id'] and x['status']=='passed' and x['sample']<0]
            for got,key in [(len(cs),'compile_samples'),(len(rs),'runtime_samples'),(len(ws),'warmups')]:
                if got!=cfg['parameters'][key]:raise StudyError('Sample-count mismatch: '+m['id']+' '+key)
            if read(folder/m['id']/'correctness.json')['status']!='passed':raise StudyError('Missing correctness: '+m['id'])
            if any(x.get('code_sha256')!=m['code']['executable_code_sha256'] for x in cs):raise StudyError('Code mismatch: '+m['id'])
        counts.append(dict(run=folder.name,cases=len(models),complete=sum(m['status']=='complete' for m in models),compilation_observations=len(c),runtime_observations_including_warmups=len(r)))
    print(json.dumps(dict(hash_checked_files=len(expected),runs=counts),indent=2))
if __name__=='__main__':verify()
