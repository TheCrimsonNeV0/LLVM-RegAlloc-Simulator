#!/usr/bin/env python3
"""Reproducible stock-then-experimental build from the pinned official archive."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tarfile
import time
ROOT=Path(__file__).resolve().parents[2]
TAG='llvmorg-21.1.0'
SHA256='fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f'
CONFIG=['-G','Ninja','-DCMAKE_BUILD_TYPE=Release','-DLLVM_ENABLE_ASSERTIONS=ON',
        '-DLLVM_TARGETS_TO_BUILD=X86','-DLLVM_ENABLE_PROJECTS=clang',
        '-DLLVM_PARALLEL_COMPILE_JOBS=2','-DLLVM_PARALLEL_LINK_JOBS=1',
        '-DLLVM_USE_LINKER=lld','-DLLVM_INCLUDE_TESTS=ON','-DLLVM_INCLUDE_BENCHMARKS=OFF',
        '-DLLVM_BUILD_EXAMPLES=OFF','-DLLVM_ENABLE_ZSTD=OFF','-DLLVM_ENABLE_ZLIB=OFF']
TARGETS=['clang','llc','llvm-size','llvm-as','llvm-dis','FileCheck']

def run(cmd):
    print(' '.join(map(str,cmd)),flush=True)
    subprocess.run(list(map(str,cmd)),cwd=ROOT,check=True)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--jobs',type=int,choices=(2,4),default=2,help='Start with 2; 4 is available after checking memory headroom')
    ap.add_argument('--skip-stock',action='store_true',help='Only if an already recorded stock toolchain exists')
    args=ap.parse_args()
    config=[f'-DLLVM_PARALLEL_COMPILE_JOBS={args.jobs}' if x.startswith('-DLLVM_PARALLEL_COMPILE_JOBS=') else x for x in CONFIG]
    download=ROOT/'build/llvm-download'; download.mkdir(parents=True,exist_ok=True)
    archive=download/(TAG+'.tar.gz')
    if not archive.exists(): run(['curl','-fL','--retry','2',f'https://codeload.github.com/llvm/llvm-project/tar.gz/refs/tags/{TAG}','-o',archive])
    assert hashlib.file_digest(archive.open('rb'),'sha256').hexdigest()==SHA256, 'archive checksum mismatch'
    source=download/('llvm-project-'+TAG)
    if not source.exists():
        with tarfile.open(archive) as tar:
            wanted=('llvm/','clang/','cmake/','third-party/')
            members=[m for m in tar.getmembers() if m.name[len(source.name)+1:].startswith(wanted)]
            tar.extractall(download,members=members,filter='data')
    build=ROOT/'build/llvm-release'
    stock=ROOT/'build/stock-bin'
    if not args.skip_stock:
        with tarfile.open(archive) as tar:
            for name in ('llvm/lib/CodeGen/RegAllocGreedy.cpp','llvm/lib/CodeGen/CMakeLists.txt'):
                (source/name).write_bytes(tar.extractfile(source.name+'/'+name).read())
        stash=ROOT/'build/llvm-adapter-stash'; stash.mkdir(exist_ok=True)
        for name in ('ChessRA.cpp','ChessRA.h','ChessPolicy.cpp','ChessPolicy.h','ChessAuto.cpp','ChessAuto.h'):
            generated=source/'llvm/lib/CodeGen'/name
            if generated.exists(): shutil.move(str(generated),str(stash/name))
        run(['cmake','-S',source/'llvm','-B',build,*config])
        run(['cmake','--build',build,'--target',*TARGETS,f'-j{args.jobs}'])
        stock.mkdir(exist_ok=True)
        for name in TARGETS: shutil.copy2(build/'bin'/name,stock/name)
        # Clang resource headers are shared; driver path follows the original build
        # and validation explicitly passes -resource-dir for the copied baseline.
        (stock/'manifest.json').write_text(json.dumps(dict(tag=TAG,archive_sha256=SHA256,config=config,
            sha256={n:hashlib.file_digest((stock/n).open('rb'),'sha256').hexdigest() for n in TARGETS}),indent=2)+'\n')
    else:
        assert (stock/'manifest.json').exists(), 'stock manifest required'
    run(['python3','-B',ROOT/'native/tools/prepare_llvm.py',source])
    run(['cmake','-S',source/'llvm','-B',build,*config])
    run(['cmake','--build',build,'--target',*TARGETS,f'-j{args.jobs}'])
    run(['python3','-B',ROOT/'native/tools/manifest.py'])
if __name__=='__main__': main()
