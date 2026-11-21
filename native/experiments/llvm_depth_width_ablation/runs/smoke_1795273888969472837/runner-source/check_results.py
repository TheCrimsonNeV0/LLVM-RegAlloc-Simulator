#!/usr/bin/env python3
"""Audit saved observations and deterministic allocation; invokes no compiler."""
from support import *
from analyze import lines
import argparse,collections

def check(path):
    path=Path(path).resolve();cfg=json.loads((path/'configuration.json').read_text())
    models={m['id']:m for m in json.loads((path/'models.json').read_text())}
    planned={c['id']:c for c in cfg['matrix']};errors=[];counts=collections.Counter()
    deterministic=('assignments','decisions_count','direct_assignments','evictions',
                   'splits','split_attempts','spill_actions','searches',
                   'completed_searches','budget_fallbacks','nodes','pruned','logical_work')
    if set(models)!=set(planned):errors.append('Models do not cover the planned matrix.')
    seen=set()
    for phase in ('compilation','runtime'):
        for r in lines(path/(phase+'.jsonl')):
            key=(phase,r['id'],r['sample'])
            if key in seen:errors.append('Duplicate observation: '+str(key))
            seen.add(key)
            if r['id'] not in planned:errors.append('Unplanned observation: '+r['id']);continue
            counts[phase+'_'+r['status']]+=1
            if r['status']!='passed':
                if models.get(r['id'],{}).get('measurement_status')=='complete':errors.append('Completed model has failed raw outcome: '+str(key))
                metric='compile_seconds' if phase=='compilation' else 'runtime_seconds'
                if metric in r:errors.append('Failed outcome has performance sample: '+str(key))
                continue
            if r['returncode']!=0:errors.append('Passed outcome has nonzero return code: '+str(key))
            if phase=='compilation':
                if r['code_sha256']!=models[r['id']].get('code_sha256'):errors.append('Code nondeterminism: '+r['id'])
                try:check_telemetry(planned[r['id']],r['records'])
                except StudyError as e:errors.append(str(e))
                if planned[r['id']]['trigger']:
                    a=r['records'][0];b=models[r['id']]['records'][0]
                    for k in ('depth','width','quiescence','trigger','risk','mode'):
                        if a.get(k)!=planned[r['id']][k]:errors.append('Telemetry/matrix mismatch '+r['id']+' '+k)
                    for k in deterministic:
                        if a.get(k,0)!=b.get(k,0):errors.append('Allocation-counter nondeterminism '+r['id']+' '+k)
            elif r['runtime_seconds']<=0 or not r.get('checksum'):errors.append('Invalid elapsed time/checksum: '+str(key))
    complete=[];incomplete=[]
    for key,c in planned.items():
        m=models.get(key,{})
        expected={('compilation',key,i) for i in range(cfg['parameters']['compile_samples'])}
        expected|={('runtime',key,i) for i in range(-cfg['parameters']['warmups'],cfg['parameters']['runtime_samples'])}
        if m.get('measurement_status')=='complete':
            complete.append(key)
            if not expected<=seen:errors.append('Completed case is missing planned samples: '+key)
        else:incomplete.append(dict(id=key,preflight=m.get('preflight_status','missing'),measurement=m.get('measurement_status','missing')))
    hashes={n:sha(path/n) for n in ('configuration.json','models.json','preflight.jsonl','compilation.jsonl','runtime.jsonl') if (path/n).exists()}
    result=dict(raw_accounting_valid=not errors,completed_cases=len(complete),planned_cases=len(planned),all_cases_completed=len(complete)==len(planned),observations=dict(counts),incomplete=incomplete,errors=errors,raw_sha256=hashes)
    (path/'integrity.json').write_text(json.dumps(result,indent=2)+'\n')
    return result

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('run',type=Path);args=p.parse_args();r=check(args.run);print(json.dumps(r,indent=2));raise SystemExit(0 if r['raw_accounting_valid'] else 1)
