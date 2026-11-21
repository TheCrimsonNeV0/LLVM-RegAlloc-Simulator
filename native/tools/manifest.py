#!/usr/bin/env python3
"""Freeze source identity, environment, and build configuration without editing Python."""
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
from provenance import PYTHON_REVISION, verify_policy_source
ROOT=Path(__file__).resolve().parents[2]
SOURCES=['search_allocator.py','allocator.py','cost_model.py','timing_model.py','timing_profiles.json',
         'instruction.py','parser.py','liveness.py','interference.py','interval_model.py','program.asm',
         'README.md','benchmark.py','diagnostic_benchmark.py','diagnostic_workloads.py','benchmark_workloads.py']

def command(cmd):
    p=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True)
    return dict(command=cmd,returncode=p.returncode,stdout=p.stdout,stderr=p.stderr)

def main():
    verify_policy_source()
    sources=SOURCES+[str(p.relative_to(ROOT)) for p in sorted((ROOT/'tests').glob('*.py'))]
    pinned=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    out=dict(python_revision=PYTHON_REVISION,repository_head=pinned,python=platform.python_version(),platform=platform.platform(),
             initial_head='691384237562ac828857fbd3206a382fa864ae77',
             llvm_tag='llvmorg-21.1.0',llvm_commit=None,
             source_sha256={p:hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in sources},
             native_source_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest()
                 for p in sorted((ROOT/'native').rglob('*')) if p.is_file() and
                 (p.suffix in ('.h','.cpp','.py','.c','.patch') or p.name=='CMakeLists.txt')},
             saved_results_sha256={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest()
                                   for p in sorted((ROOT/'benchmark_results').rglob('*')) if p.is_file()},
             commands=[command(c) for c in (['uname','-a'],['lscpu'],['free','-h'],['df','-h',str(ROOT)],
                                           ['g++','--version'],['cmake','--version'],['ninja','--version'])],
             note='Environment captured during development; not evidence of controlled benchmark conditions.')
    tag=ROOT/'build/llvm-download/tag-object.json'
    if tag.exists(): out['llvm_commit']=json.loads(tag.read_text())['object']['sha']
    archive=ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz'
    if archive.exists():
        out['llvm_archive_sha256']=hashlib.file_digest(archive.open('rb'),'sha256').hexdigest()
    cache=ROOT/'build/llvm-release/CMakeCache.txt'
    if cache.exists():
        out['cmake_cache']=[l for l in cache.read_text().splitlines() if l.startswith(('CMAKE_BUILD_TYPE:',
            'CMAKE_CXX_COMPILER:', 'LLVM_ENABLE_ASSERTIONS:', 'LLVM_TARGETS_TO_BUILD:', 'LLVM_ENABLE_PROJECTS:',
            'LLVM_PARALLEL_COMPILE_JOBS:', 'LLVM_PARALLEL_LINK_JOBS:', 'LLVM_USE_LINKER:'))]
    (ROOT/'native/results/environment.json').write_text(json.dumps(out,indent=2)+'\n')
if __name__=='__main__': main()
