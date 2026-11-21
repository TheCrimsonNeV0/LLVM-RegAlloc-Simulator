#!/usr/bin/env python3
"""Broaden real executable checks after the first LLVM acceptance gate."""
import hashlib
import json
from pathlib import Path
import subprocess
from workloads import ROOT,WORKLOADS

def main():
    gate=json.loads((ROOT/'native/results/llvm-validation.json').read_text())
    assert gate['status']=='passed'
    build=ROOT/'build/llvm-release/bin'; stock=ROOT/'build/stock-bin'
    digest=lambda p:hashlib.file_digest(p.open('rb'),'sha256').hexdigest()
    assert gate['enabled_sha256']==digest(build/'llc') and gate['stock_sha256']==digest(stock/'llc')
    out=ROOT/'build/native-expanded-validation';out.mkdir(parents=True,exist_ok=True)
    logs=[]
    def run(label,cmd):
        p=subprocess.run(list(map(str,cmd)),capture_output=True,text=True)
        logs.append(dict(label=label,command=list(map(str,cmd)),returncode=p.returncode,stdout=p.stdout,stderr=p.stderr))
        if p.returncode:
            print(p.stderr)
            p.check_returncode()
        return p
    policies=[('greedy',None,None)]+[(f'{t}/{r}',t,r) for t in ('all_decisions','conflict_triggered') for r in ('sum','max')]
    for name,w in WORKLOADS.items():
        driver=out/(name+'_driver.o')
        run(name+' driver',['gcc','-O2',f'-DKERNEL_SCALE={w["scale"]}',f'-DKERNEL_OFFSET={w["offset"]}',
                          '-c',ROOT/'native/tests/programs/runtime_driver.c','-o',driver])
        for policy,trigger,risk in policies:
            for spill_mode in ([False,True] if trigger else [False]):
                label=name+'_'+policy.replace('/','_')+('_spills' if spill_mode else '')
                obj=out/(label+'.o');exe=out/(label+'.exe')
                compiler=(build if trigger else stock)/'clang'
                opts=['-O2','-target','x86_64-unknown-linux-gnu','-mllvm','-regalloc=greedy',
                      '-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc']
                if trigger:
                    opts+=['-mllvm','-chessra-enable','-mllvm','-chessra-report','-mllvm','-chessra-require',
                           '-mllvm',f'-chessra-trigger={trigger}','-mllvm',f'-chessra-risk={risk}']
                if spill_mode: opts+=['-mllvm','-chessra-registers=1','-mllvm','-chessra-spill-scratch=3']
                proc=run(label+' compile',[compiler,*opts,'-c',w['source'],'-o',obj])
                if trigger:
                    assert 'status=experimental' in proc.stderr and 'status=llvm_fallback' not in proc.stderr,proc.stderr
                    if spill_mode and name!='repeated':
                        import re
                        assert re.search(r'spills=[1-9]',proc.stderr),proc.stderr
                run(label+' link',['gcc',obj,driver,'-o',exe])
                run(label+' run',[exe,10000])
    # Multiple simultaneous spilled sources, spilled pointer operands and
    # full-plan failure after private planning must preserve stock output.
    memory=ROOT/'native/tests/programs/memory.c';memory_driver=out/'memory_driver.o'
    run('memory driver',['gcc','-O2','-c',ROOT/'native/tests/programs/memory_driver.c','-o',memory_driver])
    stock_object=out/'memory_stock.o'
    run('memory stock compile',[stock/'clang','-O2','-target','x86_64-unknown-linux-gnu','-c',memory,'-o',stock_object])
    for policy,trigger,risk in policies:
        for force in ([False,True] if trigger else [False]):
            label='memory_'+policy.replace('/','_')+('_spills' if force else '')
            obj=out/(label+'.o');exe=out/(label+'.exe')
            compiler=(build if trigger else stock)/'clang'
            opts=['-O2','-target','x86_64-unknown-linux-gnu','-mllvm','-regalloc=greedy','-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc']
            if trigger:opts+=['-mllvm','-chessra-enable','-mllvm','-chessra-report','-mllvm','-chessra-require',
                              '-mllvm',f'-chessra-trigger={trigger}','-mllvm',f'-chessra-risk={risk}']
            if force:opts+=['-mllvm','-chessra-registers=1','-mllvm','-chessra-spill-scratch=3']
            run(label+' compile',[compiler,*opts,'-c',memory,'-o',obj])
            run(label+' link',['gcc',obj,memory_driver,'-o',exe])
            run(label+' run',[exe])
        if trigger:
            obj=out/('memory_'+policy.replace('/','_')+'_fallback.o')
            opts=['-O2','-target','x86_64-unknown-linux-gnu','-mllvm','-regalloc=greedy','-mllvm','-chessra-enable','-mllvm','-chessra-report',
                  '-mllvm','-chessra-registers=1','-mllvm','-chessra-spill-scratch=1',
                  '-mllvm',f'-chessra-trigger={trigger}','-mllvm',f'-chessra-risk={risk}']
            proc=run('memory planned fallback '+policy,[build/'clang',*opts,'-c',memory,'-o',obj])
            assert 'status=llvm_fallback reason=insufficient_instruction_scratch' in proc.stderr,proc.stderr
            assert obj.read_bytes()==stock_object.read_bytes(), 'preflight fallback changed the original function'
    report=dict(status='passed',workloads={n:dict(source=str(w['source'].relative_to(ROOT)),sha256=digest(w['source']),
                    expected_scale=w['scale'],expected_offset=w['offset']) for n,w in WORKLOADS.items()},
                commands=logs,memory_source_sha256=digest(memory),scope='Three arithmetic kernels and one memory kernel; all policies, verifier, default pool and K=1/three-scratch lowering; no general LLVM coverage claim')
    (ROOT/'native/results/expanded-validation.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f'Expanded LLVM validation passed: {len(logs)} commands')
if __name__=='__main__':main()
