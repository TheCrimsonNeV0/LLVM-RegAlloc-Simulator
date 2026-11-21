#!/usr/bin/env python3
"""Focused integration gate: baseline identity, executable correctness, MIR and fallback."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import shutil
from verify_frozen import verify
ROOT=Path(__file__).resolve().parents[2]

def run(cmd, **kwargs):
    proc=subprocess.run(list(map(str,cmd)),capture_output=True,text=True,**kwargs)
    if proc.returncode:
        print(proc.stderr,file=sys.stderr)
        proc.check_returncode()
    return proc

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--build',type=Path,default=ROOT/'build/llvm-release')
    ap.add_argument('--stock',type=Path,default=ROOT/'build/stock-bin')
    args=ap.parse_args()
    out=ROOT/'build/native-validation'; out.mkdir(parents=True,exist_ok=True)
    results=ROOT/'native/results'; results.mkdir(exist_ok=True)
    log=[]
    def checked(label,cmd):
        proc=run(cmd)
        log.append(dict(label=label,command=list(map(str,cmd)),stdout=proc.stdout,stderr=proc.stderr))
        return proc
    llc=args.build/'bin/llc'; clang=args.build/'bin/clang'
    stock=args.stock
    checked('stock LLVM version',[stock/'llc','--version'])
    checked('experimental LLVM version',[llc,'--version'])
    checked('stock Clang version',[stock/'clang','--version'])
    checked('experimental Clang version',[clang,'--version'])
    flags=['-O2','-mtriple=x86_64-unknown-linux-gnu','-regalloc=greedy','-verify-machineinstrs','-verify-regalloc']
    fixture_dir=ROOT/'native/tests/llvm-fixtures'
    fixture_dir.mkdir(parents=True,exist_ok=True)
    def freeze(dump,reference,label):
        (fixture_dir/(label+'.input')).write_text(dump.read_text().replace('CHESSRA1 run','CHESSRA1 audit',1))
        (fixture_dir/(label+'.expected.json')).write_text(json.dumps(reference,sort_keys=True,indent=2)+'\n')
        for suffix in ('.mapping.txt','.scratch.txt'):
            shutil.copy2(dump.with_suffix(suffix),fixture_dir/(label+suffix))
    kernel=ROOT/'native/tests/programs/kernel.ll'
    upstream=out/'stock.s'; disabled=out/'disabled.s'
    checked('stock baseline',[stock/'llc',*flags,kernel,'-o',upstream])
    checked('disabled mode',[llc,*flags,kernel,'-o',disabled])
    assert upstream.read_bytes()==disabled.read_bytes(), 'disabled behavior differs from stock'
    # Round-trip a real pre-allocation MIR fixture and force actual engine coverage.
    mir=out/'kernel.mir'
    checked('create MIR',[llc,*flags,'-stop-before=greedy',kernel,'-o',mir])
    shutil.copy2(mir,fixture_dir/'kernel.mir')
    for trigger in ('all_decisions','conflict_triggered'):
        for risk in ('sum','max'):
            opts=['-chessra-enable','-chessra-report','-chessra-trace','-chessra-require',
                  f'-chessra-trigger={trigger}',f'-chessra-risk={risk}']
            name=f'{trigger}_{risk}'
            a=out/(name+'.s'); b=out/(name+'_repeat.s')
            first=checked(name,[llc,*flags,*opts,f'-chessra-dump-prefix={out/name}',kernel,'-o',a])
            dumped=out/(name+'.chess_kernel.input')
            reference=verify(dumped,ROOT/'build/native/chessra_runner')
            freeze(dumped,reference,name)
            mapping=(out/(name+'.chess_kernel.mapping.txt')).read_text().splitlines()
            frozen_names=[]
            import shlex
            frozen_tokens=shlex.split(dumped.read_text())
            cursor=13
            # Use emitted trace identifiers, preserving original MRI names.
            for _ in range(int(frozen_tokens[2])):
                frozen_names.append(frozen_tokens[cursor]); cursor+=3
                cursor+=1+int(frozen_tokens[cursor])
                cursor+=1+int(frozen_tokens[cursor])
                cursor+=2
            expected_trace=[]
            for decision in reference['trace']:
                m=decision['move']
                phys=mapping[m['physical']] if m['physical']>=0 else 'none'
                victims=''.join(frozen_names[v]+',' for v in m['victims'])
                expected_trace.append(f"CHESSRA_TRACE function=chess_kernel action={decision['action']} value={frozen_names[decision['reg']]} physical={phys} victims={victims}")
            assert [l for l in first.stderr.splitlines() if l.startswith('CHESSRA_TRACE')]==expected_trace
            second=checked(name+' determinism',[llc,*flags,*opts,kernel,'-o',b])
            assert a.read_bytes()==b.read_bytes(), 'nondeterministic assembly'
            assert 'status=experimental' in first.stderr
            assert 'status=llvm_fallback' not in first.stderr
            if trigger=='all_decisions':
                assert re.search(r'speculative_nodes=[1-9]',first.stderr), 'search was not used'
            traces=lambda s:'\n'.join(l for l in s.splitlines() if l.startswith('CHESSRA_TRACE'))
            assert traces(first.stderr)==traces(second.stderr)
            checked(name+' MIR',[llc,*flags,*opts,'-start-before=greedy',mir,'-o',out/(name+'_mir.s')])
            # Zero AWU is an algorithmic fallback inside the engine, still experimental.
            zero=checked(name+' zero budget',[llc,*flags,*opts,'-chessra-global-budget=0',kernel,'-o',out/(name+'_zero.s')])
            if trigger=='all_decisions': assert re.search(r'algorithmic_fallbacks=[1-9]',zero.stderr)
    # Opt-in whole-range lowering: K=1 forces spills, two disjoint scratch
    # registers are kept outside K. The same frozen policy input is checked.
    for trigger in ('all_decisions','conflict_triggered'):
        for risk in ('sum','max'):
            name=f'spill_{trigger}_{risk}'
            options=['-chessra-enable','-chessra-report','-chessra-require','-chessra-trace',
                     '-chessra-spill-scratch=2','-chessra-registers=1',
                     f'-chessra-trigger={trigger}',f'-chessra-risk={risk}']
            proc=checked(name,[llc,*flags,*options,f'-chessra-dump-prefix={out/name}',kernel,'-o',out/(name+'.s')])
            reference=verify(out/(name+'.chess_kernel.input'),ROOT/'build/native/chessra_runner')
            freeze(out/(name+'.chess_kernel.input'),reference,name)
            assert -1 in reference['state']['assignments'], 'pressure fixture did not spill'
            assert 'status=experimental' in proc.stderr and re.search(r'spills=[1-9]',proc.stderr),proc.stderr
            assert re.search(r'spill_stores=[1-9]',proc.stderr) and re.search(r'spill_reloads=[1-9]',proc.stderr)
            checked(name+' MIR',[llc,*flags,*options,'-start-before=greedy',mir,'-o',out/(name+'_mir.s')])
    # Each whole program may contain a rejected main; the kernel itself must succeed.
    for lang in ('c','cpp'):
        source=ROOT/f'native/tests/programs/pilot.{lang}'
        common=['-O2','-target','x86_64-unknown-linux-gnu','-resource-dir',args.build/'lib/clang/21',
                '-mllvm','-regalloc=greedy','-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc']
        stock_obj=out/(lang+'_stock.o'); disabled_obj=out/(lang+'_disabled.o')
        checked(lang+' stock object',[stock/'clang',*common,'-c',source,'-o',stock_obj])
        checked(lang+' disabled object',[clang,*common,'-c',source,'-o',disabled_obj])
        assert stock_obj.read_bytes()==disabled_obj.read_bytes(), 'disabled C/C++ object differs'
        for trigger,risk in [('greedy','none'),('all_decisions','sum'),('all_decisions','max'),('conflict_triggered','sum'),('conflict_triggered','max')]:
            exe=out/f'{lang}_{trigger}_{risk}'
            options=[] if trigger=='greedy' else ['-mllvm','-chessra-enable','-mllvm','-chessra-report',
                '-mllvm',f'-chessra-trigger={trigger}','-mllvm',f'-chessra-risk={risk}']
            proc=checked(str(exe.name)+' compile',[clang,*common,*options,source,'-o',exe])
            if options:
                name='chess_kernel' if lang=='c' else 'chess_cpp_kernel'
                assert re.search(r'function='+name+r' status=experimental',proc.stderr),proc.stderr
            checked(str(exe.name)+' run',[exe])
        for trigger in ('all_decisions','conflict_triggered'):
            for risk in ('sum','max'):
                exe=out/f'{lang}_spills_{trigger}_{risk}'
                opts=['-mllvm','-chessra-enable','-mllvm','-chessra-report',
                      '-mllvm','-chessra-spill-scratch=2','-mllvm','-chessra-registers=1',
                      '-mllvm',f'-chessra-trigger={trigger}','-mllvm',f'-chessra-risk={risk}']
                proc=checked(exe.name+' compile',[clang,*common,*opts,source,'-o',exe])
                kernel_name='chess_kernel' if lang=='c' else 'chess_cpp_kernel'
                assert re.search(r'function='+kernel_name+r' status=experimental.*spills=[1-9]',proc.stderr),proc.stderr
                checked(exe.name+' run',[exe])
    # Entire C/C++ compilation units with no Greedy delegation, including main.
    for lang in ('c','cpp'):
        source=ROOT/f'native/tests/programs/whole.{lang}'
        for trigger,risk in [('greedy','none'),('all_decisions','sum'),('all_decisions','max'),('conflict_triggered','sum'),('conflict_triggered','max')]:
            exe=out/f'whole_{lang}_{trigger}_{risk}'
            opts=['-O2','-target','x86_64-unknown-linux-gnu','-mllvm','-regalloc=greedy',
                  '-mllvm','-verify-machineinstrs','-mllvm','-verify-regalloc']
            compiler=stock/'clang' if trigger=='greedy' else clang
            if trigger!='greedy':opts+=['-mllvm','-chessra-enable','-mllvm','-chessra-report','-mllvm','-chessra-require',
                '-mllvm',f'-chessra-trigger={trigger}','-mllvm',f'-chessra-risk={risk}']
            proc=checked(exe.name+' compile',[compiler,*opts,source,'-o',exe])
            if trigger!='greedy':
                assert 'function=main status=experimental' in proc.stderr and 'status=llvm_fallback' not in proc.stderr
            checked(exe.name+' run',[exe])
    unsupported=ROOT/'native/tests/programs/unsupported.ll'
    raw=out/'unsupported_stock.s'; delegated=out/'unsupported_fallback.s'
    checked('unsupported stock',[stock/'llc',*flags,unsupported,'-o',raw])
    rejected=checked('unsupported preflight fallback',[llc,*flags,'-chessra-enable','-chessra-report',unsupported,'-o',delegated])
    assert 'status=llvm_fallback' in rejected.stderr
    assert raw.read_bytes()==delegated.read_bytes(), 'fallback changed baseline machine state'
    # Force pressure to obtain a whole-range spill, without committing its result.
    spill=checked('spill policy fallback',[llc,*flags,'-chessra-enable','-chessra-report',
                '-chessra-registers=1',kernel,'-o',out/'spill_fallback.s'])
    assert 'status=llvm_fallback reason=whole_range_spill_requires_lowering' in spill.stderr,spill.stderr
    assert (out/'spill_fallback.s').read_bytes()==upstream.read_bytes(), 'spill fallback changed original function'
    # Small named upstream regression subset, not the complete LLVM suite.
    tests=args.build.parent/'llvm-download/llvm-project-llvmorg-21.1.0/llvm/test/CodeGen/X86'
    regression={
        '2011-10-11-SpillDead.ll':['-mtriple=x86_64-apple-macosx10.7','-no-integrated-as'],
        '2008-03-10-RegAllocInfLoop.ll':['-mtriple=i386-pc-linux-gnu','-relocation-model=pic','-frame-pointer=all'],
        '2009-09-10-SpillComments.ll':['-mtriple=x86_64-unknown-linux'],
    }
    for name,specific in regression.items():
        reg_flags=['-O2','-regalloc=greedy','-verify-machineinstrs','-verify-regalloc',*specific]
        checked('upstream regression '+name,[stock/'llc',*reg_flags,tests/name,'-o',out/(name+'_stock.s')])
        checked('disabled regression '+name,[llc,*reg_flags,tests/name,'-o',out/(name+'.s')])
        assert (out/(name+'_stock.s')).read_bytes()==(out/(name+'.s')).read_bytes()
        checked('enabled regression '+name,[llc,*reg_flags,'-chessra-enable','-chessra-report',tests/name,'-o',out/(name+'_enabled.s')])
        if name=='2009-09-10-SpillComments.ll':
            for suffix in ('_stock.s','.s','_enabled.s'):
                checked('FileCheck '+name+suffix,[args.build/'bin/FileCheck',tests/name,'--input-file='+str(out/(name+suffix))])
    report=dict(status='passed',checks=len(log),regression_tests=regression,
                scope='Focused commands and executable checks; not the complete LLVM test suite',
                stock_sha256=hashlib.file_digest((stock/'llc').open('rb'),'sha256').hexdigest(),
                enabled_sha256=hashlib.file_digest(llc.open('rb'),'sha256').hexdigest(),
                stock_clang_sha256=hashlib.file_digest((stock/'clang').open('rb'),'sha256').hexdigest(),
                enabled_clang_sha256=hashlib.file_digest(clang.open('rb'),'sha256').hexdigest(),commands=log)
    (results/'llvm-validation.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f'LLVM validation passed: {len(log)} commands')
if __name__=='__main__': main()
