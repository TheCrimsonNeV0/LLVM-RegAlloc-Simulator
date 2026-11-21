#!/usr/bin/env python3
from common import *
import tarfile,difflib,shutil

def main():
    source=ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0';archive=ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz'
    assert sha(archive)=='fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f'
    names=['llvm/lib/CodeGen/'+n for n in ('RegAllocGreedy.h','RegAllocGreedy.cpp','CMakeLists.txt','ChessRA.h','ChessRA.cpp','ChessAuto.h','ChessAuto.cpp','ChessPolicy.h','ChessPolicy.cpp','ChessHybrid.h','ChessHybrid.inc','ChessHybridSearch.h','ChessHybridSearch.cpp')]
    diff=[]
    with tarfile.open(archive) as tar:
        for name in names:
            try:old=tar.extractfile(source.name+'/'+name).read().decode()
            except KeyError:old=''
            new=(source/name).read_text();diff.extend(difflib.unified_diff(old.splitlines(keepends=True),new.splitlines(keepends=True),fromfile='a/'+name if old else '/dev/null',tofile='b/'+name))
    patch=EXP/'llvm-21.1.0-hybrid.patch';patch.write_text(''.join(diff))
    status=run(['git','diff','91cb6cade2d4c17106167148bb79a3bd62851d6f','--','.',':!native/hybrid',':!native/experiments/llvm_hybrid_search']);assert status.returncode==0 and not status.stdout,'previous tracked files changed'
    stock=json.loads((STOCK/'manifest.json').read_text());assert all(sha(STOCK/n)==h for n,h in stock['sha256'].items())
    files=[*list((ROOT/'native/hybrid').glob('*')),*list((EXP/'tools').glob('*.py')),*list((EXP/'workloads').glob('*')),EXP/'ARCHITECTURE.md']
    d=dict(base_revision='91cb6cade2d4c17106167148bb79a3bd62851d6f',implementation_revision=run(['git','rev-parse','HEAD']).stdout.strip(),branch=run(['git','branch','--show-current']).stdout.strip(),llvm_tag='llvmorg-21.1.0',llvm_commit='3623fe661ae35c6c80ac221f14d85be76aa870f1',archive_sha256=sha(archive),patch_sha256=sha(patch),source_sha256={p:sha(source/p) for p in names},input_sha256={str(p.relative_to(ROOT)):sha(p) for p in files if p.is_file()},toolchain_sha256={n:sha(BIN/n) for n in ('clang','llc','llvm-objdump','llvm-size')},stock_manifest=stock,cmake_cache=(BUILD/'CMakeCache.txt').read_text(),environment=environment(),experiment1_and_all_prior_tracked_files_unchanged=True,experiment1_compiler_snapshot_sha256={n:sha(ROOT/'build/exp1-bin'/n) for n in ('clang','llc') if (ROOT/'build/exp1-bin'/n).exists()})
    (EXP/'build.json').write_text(json.dumps(d,indent=2)+'\n')
    logs=EXP/'validation/logs';logs.mkdir(exist_ok=True)
    for p in (ROOT/'build').glob('hybrid-*.log'):
        if p.name!='hybrid-benchmark.log' or (EXP/'benchmark-run.json').exists():shutil.copy2(p,logs/(p.stem+'.txt'))
    print('Saved pinned patch, hashes, build configuration, hardware and preservation proof')
if __name__=='__main__':main()
