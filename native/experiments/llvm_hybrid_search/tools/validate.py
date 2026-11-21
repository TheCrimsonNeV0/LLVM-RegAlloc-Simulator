#!/usr/bin/env python3
"""Executable/verifier/determinism gate for all nine hybrid configurations."""
from common import *
import sys,argparse

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--resume');args=ap.parse_args()
    stamp=Path(args.resume).name if args.resume else str(time.time_ns());out=EXP/'validation'/stamp;out.mkdir(parents=True,exist_ok=True);art=ROOT/'build/hybrid-validation'/stamp;art.mkdir(parents=True,exist_ok=True)
    rows=[];checks=[];cases=json.loads((EXP/'workloads/manifest.json').read_text())
    if args.resume:
        previous=json.loads((out/'correctness.json').read_text());assert previous['toolchain_sha256']=={n:sha(BIN/n) for n in ('clang','llc')}
        assert previous['workloads_sha256']=={w['name']:sha(EXP/w['source']) for w in cases}
        rows=previous['rows'];checks=previous['checks'];assert len(rows)==len(cases)*len(POLICIES) and all(r['correct'] for r in rows)

    def save():
        result=dict(status='running',rows=rows,checks=checks,toolchain_sha256={n:sha(BIN/n) for n in ('clang','llc')},stock_clang_sha256=sha(STOCK/'clang'),workloads_sha256={w['name']:sha(EXP/w['source']) for w in cases})
        (out/'correctness.json').write_text(json.dumps(result,indent=2)+'\n');return result
    def checked(label,cmd):
        p=run(cmd);checks.append(dict(label=label,command=list(map(str,cmd)),returncode=p.returncode,stdout=p.stdout,stderr=p.stderr));save();assert p.returncode==0,(label,p.stderr);return p
    driver=art/'driver.o';checked('build common driver',['gcc','-O2','-march=x86-64-v3','-ffp-contract=off','-c',EXP/'workloads/driver.c','-o',driver])
    verify=['-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc','-mllvm','-chess-hybrid-verify-snapshot']
    for w in cases:
        if args.resume:continue
        assert sha(EXP/w['source'])==w['sha256'] and (EXP/w['source']).read_bytes()==(E1/w['source']).read_bytes()
        ref=art/(w['name']+'_reference.o');checked('GCC independent reference '+w['name'],['gcc','-O2','-march=x86-64-v3','-fno-tree-vectorize','-ffp-contract=off','-Dkernel=reference_kernel','-c',EXP/w['source'],'-o',ref])
        for name,t,r,m in POLICIES:
            ident=w['name']+'_'+name;dest=out/ident;dest.mkdir();obj=art/(ident+'.o');exe=art/ident
            compiler=(BIN if t else STOCK)/'clang';vf=verify if t else verify[:4]
            cmd=[compiler,*FLAGS,*options(t,r,m,trace=True,dump=dest/'resources'),*vf,'-c',EXP/w['source'],'-o',obj]
            st=time.monotonic();p=run(cmd);(dest/'compile.stderr').write_text(p.stderr);rec=records(p.stderr)
            row=dict(id=ident,workload=w['name'],policy=name,trigger=t,risk=r,mode=m,command=list(map(str,cmd)),returncode=p.returncode,wall_seconds=time.monotonic()-st,records=rec,correct=False)
            if p.returncode==0:
                checked('link '+ident,['gcc',obj,ref,driver,'-o',exe]);p2=run([exe,w['rounds'],64]);row.update(execute_returncode=p2.returncode,stdout=p2.stdout,stderr=p2.stderr,correct=p2.returncode==0)
                if t:
                    assert len(rec)==1 and rec[0]['status']=='hybrid',ident
                    a=rec[0];assert a['greedy_decisions']==a['whole_function_fallbacks']==a['permanent_scratch']==0
                    assert a.get('snapshot_checks',0)==a.get('searches',0),ident+' speculation check coverage'
                    if m=='forced':assert a.get('budget_fallbacks',0)==0 and a.get('budget_exhaustions',0)==0 and a.get('completed_searches',0)==a.get('searches',0)
                    if t=='all':assert a.get('searches',0)==a['decisions_count']
                    else:
                        assert all(not d['had_free'] or d['action']=='direct' for d in a['decisions'])
                        assert a.get('searches_with_free',0)==a.get('evictions_with_free',0)==a.get('spills_with_free',0)==a.get('splits_with_free',0)==0
                    if w['name'] in ('pressure_6','pressure_14','pressure_28'):assert a.get('splits',0)>0 and a.get('product_decisions',0)>0
                    repeat=art/(ident+'_repeat.o');p3=run([compiler,*FLAGS,*options(t,r,m),'-c',EXP/w['source'],'-o',repeat]);row['repeat_returncode']=p3.returncode
                    assert p3.returncode==0 and obj.read_bytes()==repeat.read_bytes(),ident+' nondeterministic code'
                    base={k:v for k,v in a.items() if k not in ('decisions','snapshot_checks') and not k.endswith('_seconds')}
                    other={k:v for k,v in records(p3.stderr)[0].items() if k not in ('decisions','snapshot_checks') and not k.endswith('_seconds')}
                    assert base==other,ident+' nondeterministic telemetry'
            rows.append(row);save();print(ident,p.returncode,'correct',row['correct'],flush=True)
    # Same finite search, modes identical when a deliberately generous budget is unexhausted.
    for t in ('all','conflict'):
        for r in ('sum','max'):
            w='chain' if t=='all' else 'pressure_6';objects=[];traces=[]
            for m in ('budgeted','forced'):
                obj=art/f'parity_{t}_{r}_{m}.o';p=checked('mode parity '+t+' '+r+' '+m,[BIN/'clang',*FLAGS,*options(t,r,m,trace=True,budget=10**12,global_budget=10**12),*verify,'-c',EXP/f'workloads/{w}.c','-o',obj]);objects.append(obj.read_bytes());a=records(p.stderr)[0];assert a.get('budget_exhaustions',0)==0;traces.append(a['decisions'])
            assert objects[0]==objects[1] and traces[0]==traces[1],(t,r,'unexhausted modes differ')
    for t,w in (('all','chain'),('conflict','pressure_6')):
        for m in ('budgeted','forced'):
            p=checked('tiny budget '+t+' '+m,[BIN/'clang',*FLAGS,*options(t,'sum',m,budget=1,global_budget=1),*verify,'-c',EXP/f'workloads/{w}.c','-o',art/f'tiny_{t}_{m}.o']);a=records(p.stderr)[0]
            assert (a.get('budget_fallbacks',0)>0) if m=='budgeted' else (a.get('budget_fallbacks',0)==0 and a.get('completed_searches',0)==a.get('searches',0))
    # Disabled identity and explicit bypass of the old whole-function adapter.
    a=art/'disabled.o';b=art/'stock.o';source=EXP/'workloads/chain.c'
    checked('disabled baseline identity',[BIN/'clang',*FLAGS,'-c',source,'-o',a]);checked('stock identity',[STOCK/'clang',*FLAGS,'-c',source,'-o',b])
    checked('remove only producer metadata from disabled',['objcopy','--remove-section=.comment',a,art/'disabled-neutral.o'])
    checked('remove only producer metadata from stock',['objcopy','--remove-section=.comment',b,art/'stock-neutral.o'])
    assert (art/'disabled-neutral.o').read_bytes()==(art/'stock-neutral.o').read_bytes()
    p=checked('old interception disabled',[BIN/'clang',*FLAGS,*options('all','sum','budgeted'),'-mllvm','-chessra-auto-enable','-c',source,'-o',art/'bypass.o']);assert 'CHESSRA_AUTO ' not in p.stderr and records(p.stderr)
    result=save();result.update(status='passed' if all(r['correct'] for r in rows) else 'failed',complete=True,environment=environment(),artifacts=str(art),old_interception_disabled=True,mode_parity=True,disabled_identity_excludes_only_comment=True)
    (out/'correctness.json').write_text(json.dumps(result,indent=2)+'\n');(EXP/'validation-run.json').write_text(json.dumps(dict(path=str(out.relative_to(EXP))),indent=2)+'\n')
    print('FINAL',result['status'],len(rows),flush=True)
    if result['status']!='passed':sys.exit(1)
if __name__=='__main__':main()
