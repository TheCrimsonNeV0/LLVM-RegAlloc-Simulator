#!/usr/bin/env python3
"""Create/verify a portable, immutable projection of the recorded full session."""
from support import EXP, sha, StudyError
from analyze import lines
from pathlib import Path
import argparse,json

SOURCE = EXP/'runs/full_1795272226374717872'
DATASET = EXP/'datasets/exp3-full-v1'
MODEL_KEYS = ('id','preflight_status','measurement_status','rounds','code_sha256',
              'instruction_count','asm_spill_markers','asm_reload_markers','object_bytes',
              'text_bytes','executable_bytes','experiment2_control_reproduction')

def scalar_records(records):
    return [{k:v for k,v in r.items() if k!='decisions'} for r in records]

def project(source):
    c=json.loads((source/'configuration.json').read_text())
    manifest=c['manifest']
    cfg={k:c[k] for k in ('preset','parameters','matrix','git_revision','base_allocator_commit',
        'llvm_source_revision','patch_sha256','source_sha256','driver_sha256','gcc_sha256',
        'runtime_input_seeds','random_seed','allocator_source_sha256') if k in c}
    cfg['cpu']=c['cpu']
    cfg['manifest']={k:manifest[k] for k in ('schema_version','name','target','depths','widths',
        'quiescences','policies','control','presets','calibration_target_seconds')}
    cfg['manifest']['workloads']=[{k:v for k,v in w.items() if k not in ('resolved_sources',)} for w in manifest['workloads']]
    cfg['toolchain_sha256']=c['toolchain']['sha256']
    models=[]
    for m in json.loads((source/'models.json').read_text()):
        a={k:m[k] for k in MODEL_KEYS if k in m}
        a['records']=scalar_records(m.get('records',[]));models.append(a)
    comp=[]
    for r in lines(source/'compilation.jsonl'):
        a={k:v for k,v in r.items() if k not in ('command','stderr','records')}
        a['records']=scalar_records(r.get('records',[]));comp.append(a)
    runtime=[{k:v for k,v in r.items() if k not in ('command','stderr')} for r in lines(source/'runtime.jsonl')]
    return cfg,models,comp,runtime

def create(source=SOURCE,dest=DATASET):
    if (dest/'MANIFEST.json').exists():verify(dest);return
    cfg,models,comp,runtime=project(source);dest.mkdir(parents=True,exist_ok=True)
    for name,v in [('configuration.json',cfg),('models.json',models)]:
        (dest/name).write_text(json.dumps(v,indent=2,sort_keys=True)+'\n')
    for name,rows in [('compilation.jsonl',comp),('runtime.jsonl',runtime)]:
        (dest/name).write_text(''.join(json.dumps(r,sort_keys=True)+'\n' for r in rows))
    files={name:sha(dest/name) for name in ('configuration.json','models.json','compilation.jsonl','runtime.jsonl')}
    meta=dict(dataset='exp3-full-v1',schema_version=1,source_commit='004f227895aa0bfbaee4c47c17fb8011d2435ae0',
        source_session=source.name,source_sha256={n:sha(source/n) for n in files},files_sha256=files,
        cases=len(models),compile_observations=len(comp),recorded_runtime_observations=sum(r['sample']>=0 for r in runtime),
        warmups=sum(r['sample']<0 for r in runtime),
        projection='Every observation, outcome, elapsed value, round, checksum and scalar counter retained exactly; duplicate stderr/decision traces and local executable/source paths omitted. Original tracked session remains unchanged.',
        hardware=dict(cpu='Intel Core i5-13500HX',architecture='x86_64',os='Ubuntu 26.04.1 LTS',kernel='7.0.0-43-generic',governor='powersave',turbo_enabled=True))
    (dest/'MANIFEST.json').write_text(json.dumps(meta,indent=2,sort_keys=True)+'\n');verify(dest)

def verify(dest=DATASET):
    m=json.loads((dest/'MANIFEST.json').read_text())
    for n,s in m['files_sha256'].items():
        if sha(dest/n)!=s:raise StudyError('Immutable dataset hash mismatch: '+n)
    return m

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--create',action='store_true');a=p.parse_args()
    if a.create:create()
    print(json.dumps(verify(),indent=2))
