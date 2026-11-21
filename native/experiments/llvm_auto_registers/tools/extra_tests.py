#!/usr/bin/env python3
from common import *
import sys

def main():
    out=ROOT/'build/auto-extra-tests';out.mkdir(exist_ok=True);logs=[]
    def checked(label,cmd):
        p=run(cmd);logs.append(dict(label=label,command=list(map(str,cmd)),returncode=p.returncode,stdout=p.stdout,stderr=p.stderr))
        (EXP/'validation/extra-tests.json').write_text(json.dumps(dict(status='running',logs=logs),indent=2)+'\n')
        assert p.returncode==0,(label,p.stderr)
        return p
    for extension in ('c','cpp'):
        for source in ('whole','pilot'):
            for name,t,r in POLICIES:
                exe=out/f'{source}_{extension}_{name}'
                p=checked('retained C/C++ '+str(exe.name),[(BIN if t else STOCK)/'clang',*FLAGS,*options(t,r),'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc',ROOT/f'native/tests/programs/{source}.{extension}','-o',exe])
                checked('execute '+str(exe.name),[exe])
    tests=ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0/llvm/test/CodeGen/X86'
    regression={'2011-10-11-SpillDead.ll':['-mtriple=x86_64-apple-macosx10.7','-no-integrated-as'],
                '2008-03-10-RegAllocInfLoop.ll':['-mtriple=i386-pc-linux-gnu','-relocation-model=pic','-frame-pointer=all'],
                '2009-09-10-SpillComments.ll':['-mtriple=x86_64-unknown-linux']}
    for source,flags in regression.items():
        for name,t,r in POLICIES:
            llvmopts=options(t,r)[1::2] if t else []
            asm=out/(source+'_'+name+'.s')
            checked('upstream regression '+source+' '+name,[(BIN if t else STOCK)/'llc','-O2','-regalloc=greedy','-verify-machineinstrs','-verify-regalloc',*flags,*llvmopts,tests/source,'-o',asm])
    for source in ('chain','pressure_6','mixed_classes'):
        mir=out/(source+'.mir')
        checked('generate MIR '+source,[BIN/'clang',*FLAGS,'-mllvm','-stop-before=greedy','-S',EXP/f'workloads/{source}.c','-o',mir])
        for name,t,r in POLICIES:
            llvmopts=options(t,r)[1::2] if t else []
            checked('MIR '+source+' '+name,[(BIN if t else STOCK)/'llc','-O2','-regalloc=greedy','-start-before=greedy','-verify-machineinstrs','-verify-regalloc',*llvmopts,mir,'-o',out/(source+'_'+name+'_mir.s')])
    (EXP/'validation/extra-tests.json').write_text(json.dumps(dict(status='passed',logs=logs,scope='Retained C/C++ programs, three compiler regressions, three generated MIR programs; not the full LLVM test suite'),indent=2)+'\n')
    print(len(logs),'additional integration commands passed')
if __name__=='__main__':main()
