#!/usr/bin/env python3
import json,shutil,re,sys,time,tarfile
from common import *
def main():
    out=ROOT/'build/auto-registers-validation';out.mkdir(exist_ok=True)
    data=EXP/'validation'
    if data.exists():
        archive=EXP/'history'/('validation_'+str(time.time_ns())+'.tar.gz')
        with tarfile.open(archive,'w:gz') as tar:tar.add(data,arcname='validation')
    data.mkdir(exist_ok=True)
    cases=json.loads((EXP/'workloads/manifest.json').read_text());rows=[]
    driver=out/'driver.o';p=run(['gcc','-O2','-march=x86-64-v3','-ffp-contract=off','-c',EXP/'workloads/driver.c','-o',driver]);assert p.returncode==0,p.stderr
    for w in cases:
        source=EXP/w['source'];ref=out/(w['name']+'_ref.o')
        p=run(['gcc','-O2','-march=x86-64-v3','-fno-tree-vectorize','-ffp-contract=off','-Dkernel=reference_kernel','-c',source,'-o',ref]);assert p.returncode==0,p.stderr
        for k in (0,2,4,8):
            for name,t,r in POLICIES:
                if not t and k:continue
                ident=f'{w["name"]}_{name}_k{k}';obj=out/(ident+'.o');exe=out/ident;meta=data/'resources'/ident
                compiler=BIN/'clang' if t else STOCK/'clang'
                command=[compiler,*FLAGS,*options(t,r,k,dump=meta),'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc','-c',source,'-o',obj]
                p=run(command);(data/(ident+'.stderr')).write_text(p.stderr)
                row=dict(workload=w['name'],policy=name,requested_k=k,compile_command=list(map(str,command)),compile_returncode=p.returncode,records=records(p.stderr),correct=False)
                if p.returncode==0:
                    linked=run(['gcc',obj,ref,driver,'-o',exe]);row['link_returncode']=linked.returncode
                    if linked.returncode==0:
                        checked=run([exe,w['rounds'],64]);row['runtime_returncode']=checked.returncode;row['stdout']=checked.stdout;row['stderr']=checked.stderr;row['correct']=checked.returncode==0
                if t and p.returncode==0:
                    if row['records'] and all(x['status']=='llvm_fallback' for x in row['records']):
                        assert obj.read_bytes()==(out/(w['name']+'_greedy_k0.o')).read_bytes(), ident+' fallback altered stock output'
                    rec=row['records'];assert rec,ident+' missing allocator coverage'
                    for item in rec:
                        if item['status'].startswith('experimental'):
                            if t=='conflict_triggered':assert item['search_with_free']==0 and item['voluntary_spills_free']==0 and item['evictions_free']==0,item
                            assert item['permanent_scratch']==0
                            for value in item['values']:
                                assert set(value['effective_legal'])<=set(value['full_legal'])
                                if not k:assert value['effective_legal']==value['full_legal']
                                else:assert len(value['effective_legal'])<=k
                                assert not set(value['effective_legal'])&set(value['reserved'])
                            locations={v['name']:v['effective_legal'] for v in item['values']}
                            for loc in item['locations']:
                                assert loc['location']=='stack' or loc['location'] in locations[loc['name']]
                    # Same input/options must produce identical object bytes and trace counters.
                    again=out/(ident+'_repeat.o');repeat=run([compiler,*FLAGS,*options(t,r,k,compact=True),'-c',source,'-o',again])
                    assert repeat.returncode==0 and obj.read_bytes()==again.read_bytes(),ident+' determinism'
                rows.append(row)
                print(ident,'correct' if row['correct'] else 'FAILED',[(x['status'],x['reason']) for x in row['records']],flush=True)
                (data/'correctness.json').write_text(json.dumps(dict(status='passed' if all(x['correct'] for x in rows) else 'failed',complete=False,rows=rows),indent=2)+'\n')
    # Unchanged baseline identity, budget handling, actual mixed candidate sets.
    source=EXP/'workloads/chain.c';a=out/'stock_identity.o';b=out/'disabled_identity.o'
    p=run([STOCK/'clang',*FLAGS,'-c',source,'-o',a]);q=run([BIN/'clang',*FLAGS,'-c',source,'-o',b]);assert p.returncode==q.returncode==0 and a.read_bytes()==b.read_bytes()
    budget=run([BIN/'clang',*FLAGS,*options('all_decisions','sum',budget=0),'-mllvm','-verify-machineinstrs','-c',source,'-o',out/'zero_budget.o'])
    assert budget.returncode==0 and any(x.get('fallback_decisions',0)>0 for x in records(budget.stderr)),budget.stderr
    result=dict(status='passed' if all(x['correct'] for x in rows) else 'failed',complete=True,rows=rows,environment=environment(),toolchain_sha256={'stock_clang':sha(STOCK/'clang'),'clang':sha(BIN/'clang'),'llc':sha(BIN/'llc')},zero_budget=records(budget.stderr),disabled_identity=True)
    (data/'correctness.json').write_text(json.dumps(result,indent=2)+'\n')
    if result['status']!='passed':sys.exit(1)
if __name__=='__main__':main()
