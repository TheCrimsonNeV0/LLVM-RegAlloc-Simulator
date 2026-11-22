#!/usr/bin/env python3
"""One-time portable publication projection; never edits historical experiments."""
from preflight import *
import gzip,re

def project_text(text):
    return text.replace(str(ROOT),'${CHECKOUT}').replace(str(Path.home()),'${USER_HOME}')

def finalize():
    root=EXT
    for folder in (root/'runs').glob('evaluation_*'):
        if not (folder/'COMPLETE.json').exists():raise StudyError('Active/incomplete cohort: '+folder.name)
        if not (folder/'EXCLUDED.json').exists() and read(folder/'COMPLETE.json')['status']=='profiles_and_correctness_only':raise StudyError('Measurements still pending: '+folder.name)
    # Projection only changes path presentation and collector names. Exact numeric
    # observations and compiled-binary/raw-perf hashes are not transformed.
    for p in sorted((root/'runs').rglob('*')):
        if not p.is_file() or 'analysis' in p.parts or 'runner-source' in p.parts or 'phase-source' in p.parts:continue
        if p.suffix in ('.json','.jsonl','.txt','.md') and p.name!='DATA_SHA256.json':
            text=project_text(p.read_text())
            if p.name=='capabilities.json':text=re.sub(r'(?<=\d)\([^)]*\)','(<collector>)',text)
            p.write_text(text)
        elif p.name=='decoded-samples.json.gz':
            raw=gzip.decompress(p.read_bytes()).decode();updated=project_text(raw)
            if updated!=raw:p.write_bytes(gzip.compress(updated.encode(),mtime=0))
    # Refresh portable-export checksums; underlying perf.data hashes remain exact
    # hashes of retained binary records and cannot be regenerated from exports.
    for p in (root/'runs').glob('evaluation_*/*/profile*/summary.json'):
        archive=p.parent/'decoded-samples.json.gz'
        if archive.exists():s=read(p);s['export_sha256']=sha(archive);write(p,s)
    from report import analyze
    for folder in (root/'runs').glob('preflight_*'):
        inventory={p.name:sha(p) for p in sorted(folder.glob('*.json')) if p.name!='DATA_SHA256.json'};write(folder/'DATA_SHA256.json',inventory);analyze(folder)
    for p in (root/'validation').glob('*.txt'):
        text=project_text(p.read_text());text=re.sub(r'/tmp/tmp[a-zA-Z0-9_]+','${TEST_TMP}',text);p.write_text(text)
    write(root/'PORTABILITY.json',dict(projection='collector checkout/home prefixes and collector names redacted; decoded sample paths projected consistently; numeric observations unchanged; export hashes refer to committed portable archives; raw perf-data/ELF hashes unchanged',raw_perf_data_published=False,portable_decoded_samples_published=True))
    files=[p for base in [root/'runs',root/'diagnostics'] for p in base.rglob('*') if p.is_file() and 'analysis' not in p.relative_to(root).parts and '__pycache__' not in p.parts]
    files.extend([root/'profiling.json',root/'probe.c',root/'PORTABILITY.json'])
    write(root/'DATA_SHA256.json',{str(p.relative_to(root)):sha(p) for p in sorted(files)});print('FINALIZED',len(files),'immutable dataset files')
if __name__=='__main__':finalize()
