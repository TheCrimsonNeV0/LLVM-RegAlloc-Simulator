#!/usr/bin/env python3
from common import *

def main():
    stamp=str(time.time_ns());out=EXP/'validation'/('extra_'+stamp);out.mkdir();art=ROOT/'build/hybrid-extra'/stamp;art.mkdir(parents=True);logs=[]
    def checked(label,cmd):
        p=run(cmd);logs.append(dict(label=label,command=list(map(str,cmd)),returncode=p.returncode,stdout=p.stdout,stderr=p.stderr));(out/'commands.json').write_text(json.dumps(dict(status='running',logs=logs),indent=2)+'\n');assert p.returncode==0,(label,p.stderr);return p
    for extension in ('c','cpp'):
        for source in ('whole','pilot'):
            for name,t,r,m in POLICIES:
                exe=art/f'{source}_{extension}_{name}'
                checked('retained compile '+exe.name,[(BIN if t else STOCK)/'clang',*FLAGS,*options(t,r,m),'-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc',ROOT/f'native/tests/programs/{source}.{extension}','-o',exe]);checked('retained execute '+exe.name,[exe])
    tests=ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0/llvm/test/CodeGen/X86'
    regressions={'2011-10-11-SpillDead.ll':['-mtriple=x86_64-apple-macosx10.7','-no-integrated-as'],'2008-03-10-RegAllocInfLoop.ll':['-mtriple=i386-pc-linux-gnu','-relocation-model=pic','-frame-pointer=all'],'2009-09-10-SpillComments.ll':['-mtriple=x86_64-unknown-linux']}
    for source,flags in regressions.items():
        for name,t,r,m in POLICIES:
            asm=art/(source+'_'+name+'.s');checked('upstream '+source+' '+name,[(BIN if t else STOCK)/'llc','-O2','-regalloc=greedy','-verify-machineinstrs','-verify-regalloc',*flags,*(options(t,r,m)[1::2] if t else []),tests/source,'-o',asm])
            if source=='2009-09-10-SpillComments.ll':checked('FileCheck '+name,[STOCK/'FileCheck',tests/source,'--input-file='+str(asm)])
    for source in ('chain','pressure_6','mixed_classes'):
        mir=art/(source+'.mir');checked('generate MIR '+source,[BIN/'clang',*FLAGS,'-mllvm','-stop-before=greedy','-S',EXP/f'workloads/{source}.c','-o',mir])
        for name,t,r,m in POLICIES:
            checked('MIR '+source+' '+name,[(BIN if t else STOCK)/'llc','-O2','-regalloc=greedy','-start-before=greedy','-verify-machineinstrs','-verify-regalloc',*(options(t,r,m)[1::2] if t else []),mir,'-o',art/(source+'_'+name+'.s')])
    (out/'commands.json').write_text(json.dumps(dict(status='passed',logs=logs),indent=2)+'\n');(EXP/'extra-run.json').write_text(json.dumps(dict(path=str(out.relative_to(EXP))),indent=2)+'\n');print(len(logs),'commands passed')
if __name__=='__main__':main()
