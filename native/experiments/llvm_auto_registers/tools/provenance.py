#!/usr/bin/env python3
"""Snapshot the exact tested integration and preserve upstream patch/build inputs."""
import difflib,tarfile,shutil
from common import *
def main():
    source=ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0'
    archive=ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz'
    names=['llvm/lib/CodeGen/'+n for n in ('CMakeLists.txt','RegAllocGreedy.cpp','ChessRA.h','ChessRA.cpp','ChessPolicy.h','ChessPolicy.cpp','ChessAuto.h','ChessAuto.cpp')]
    diff=[]
    with tarfile.open(archive) as tar:
        for name in names:
            try:old=tar.extractfile(source.name+'/'+name).read().decode()
            except KeyError:old=''
            new=(source/name).read_text()
            diff.extend(difflib.unified_diff(old.splitlines(keepends=True),new.splitlines(keepends=True),fromfile='a/'+name if old else '/dev/null',tofile='b/'+name))
    patch=EXP/'llvm-21.1.0-auto.patch';patch.write_text(''.join(diff))
    stock=json.loads((STOCK/'manifest.json').read_text())
    assert all(sha(STOCK/n)==h for n,h in stock['sha256'].items())
    inputs=[*list((ROOT/'native/core').glob('*.*')),*list((ROOT/'native/llvm').glob('*.cpp')),*list((ROOT/'native/llvm').glob('*.h')),*list((EXP/'workloads').glob('*')),*list((EXP/'tools').glob('*.py')),ROOT/'native/tools/prepare_llvm.py',ROOT/'native/tools/build_llvm.py',ROOT/'native/CMakeLists.txt',ROOT/'native/tests/target_candidates.cpp']
    data=dict(git_revision=run(['git','rev-parse','HEAD'],cwd=ROOT).stdout.strip(),branch=run(['git','branch','--show-current'],cwd=ROOT).stdout.strip(),git_status=run(['git','status','--short'],cwd=ROOT).stdout,source_commit='3623fe661ae35c6c80ac221f14d85be76aa870f1',source_tag='llvmorg-21.1.0',archive_sha256=sha(archive),patch_sha256=sha(patch),llvm_source_sha256={n:sha(source/n) for n in names},input_sha256={str(p.relative_to(ROOT)):sha(p) for p in inputs if p.is_file()},stock_manifest=stock,toolchain_sha256={n:sha(BIN/n) for n in ('clang','llc','llvm-objdump','llvm-size')},cmake_cache=(BUILD/'CMakeCache.txt').read_text(),environment=environment())
    (EXP/'build.json').write_text(json.dumps(data,indent=2)+'\n')
    logs=EXP/'validation/logs';logs.mkdir(exist_ok=True)
    for name in ('auto-python-baseline.log','auto-core-baseline.log','auto-llvm-baseline.log','auto-build.log','auto-sanitize.log','auto-core-final.log','auto-sanitize-final.log','auto-validation-expanded.log','auto-extra-tests.log'):
        if (ROOT/'build'/name).exists():shutil.copy2(ROOT/'build'/name,logs/name)
    # Keep the historical result files byte-for-byte, even if a retained test
    # command updated its usual result path. New evidence lives here instead.
    before=EXP/'history/native-before.tar.gz'
    baseline=json.loads((EXP/'history/baseline.json').read_text())
    restored=[]
    with tarfile.open(before) as tar:
        for name,h in baseline['native_files_sha256'].items():
            if name.startswith('native/results/') and (ROOT/name).exists() and sha(ROOT/name)!=h:
                restored.append(dict(path=name,new_sha256=sha(ROOT/name)))
                shutil.copy2(ROOT/name,logs/('rerun-'+Path(name).name))
                (ROOT/name).write_bytes(tar.extractfile(name).read())
    if restored:(EXP/'history/restored-historical-results.json').write_text(json.dumps(restored,indent=2)+'\n')
    print('Pinned upstream patch, build provenance, validation logs saved')
if __name__=='__main__':main()
