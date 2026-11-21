#!/usr/bin/env python3
"""Independent sequential stock/patch build; no historical result writer runs."""
from support import *
import tarfile
CONFIG=['-G','Ninja','-DCMAKE_BUILD_TYPE=Release','-DLLVM_ENABLE_ASSERTIONS=ON','-DLLVM_TARGETS_TO_BUILD=X86','-DLLVM_ENABLE_PROJECTS=clang','-DLLVM_PARALLEL_COMPILE_JOBS=2','-DLLVM_PARALLEL_LINK_JOBS=1','-DLLVM_USE_LINKER=lld','-DLLVM_INCLUDE_TESTS=ON','-DLLVM_INCLUDE_BENCHMARKS=OFF','-DLLVM_BUILD_EXAMPLES=OFF','-DLLVM_ENABLE_ZSTD=OFF','-DLLVM_ENABLE_ZLIB=OFF']

def build(jobs=2):
    require_commands(['cmake','ninja','gcc','g++','ld.lld','curl','patch','git'])
    check_cmake()
    if platform.machine() not in ('x86_64','AMD64'):raise StudyError('This pinned build/study currently supports x86_64 Linux only.')
    home=ROOT/'build/depth-width-llvm';home.mkdir(parents=True,exist_ok=True);archive=home/'llvmorg-21.1.0.tar.gz'
    def checked(cmd):
        print('BUILD', ' '.join(map(str,cmd)),flush=True);p=subprocess.run(list(map(str,cmd)),cwd=ROOT)
        if p.returncode:raise StudyError('Build command failed: '+' '.join(map(str,cmd)))
    cached=ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz'
    if not archive.exists():
        if cached.exists():shutil.copy2(cached,archive)
        else:checked(['curl','-fL','--retry','2','https://codeload.github.com/llvm/llvm-project/tar.gz/refs/tags/llvmorg-21.1.0','-o',archive])
    if sha(archive)!=ARCHIVE_SHA:raise StudyError('Pinned LLVM archive checksum mismatch: '+str(archive))
    source=home/'llvm-project-llvmorg-21.1.0';cg=source/'llvm/lib/CodeGen'
    names=('RegAllocGreedy.h','RegAllocGreedy.cpp','CMakeLists.txt')
    with tarfile.open(archive) as tar:
        if not source.exists():
            wanted=('llvm/','clang/','cmake/','third-party/')
            tar.extractall(home,members=[m for m in tar.getmembers() if m.name[len(source.name)+1:].startswith(wanted)],filter='data')
        for name in names:(cg/name).write_bytes(tar.extractfile(source.name+'/llvm/lib/CodeGen/'+name).read())
    release=home/'release';stock=home/'stock-bin';stock.mkdir(exist_ok=True)
    cfg=[f'-DLLVM_PARALLEL_COMPILE_JOBS={jobs}' if x.startswith('-DLLVM_PARALLEL_COMPILE_JOBS=') else x for x in CONFIG]
    targets=['clang','llc','llvm-size','llvm-objdump','FileCheck']
    checked(['cmake','-S',source/'llvm','-B',release,*cfg]);checked(['cmake','--build',release,'--target',*targets,f'-j{jobs}'])
    for n in targets:shutil.copy2(release/'bin'/n,stock/n)
    patch=E2/'llvm-21.1.0-hybrid.patch';record=json.loads((E2/'build.json').read_text())
    if sha(patch)!=record['patch_sha256']:raise StudyError('Checked Experiment 2 patch hash mismatch.')
    # Remove generated added files on a repeated clean-stock build; restore was
    # sufficient for stock because its source list/header no longer refers to them.
    for n in record['source_sha256']:
        p=source/n
        if p.name not in names and p.exists():p.unlink()
    checked(['patch','-p1','--input',patch,'--directory',source])
    for name,expected in record['source_sha256'].items():
        if sha(source/name)!=expected:raise StudyError('Applied LLVM source hash mismatch: '+name)
    checked(['cmake','--build',release,'--target',*targets,f'-j{jobs}'])
    d=dict(clang=str(release/'bin/clang'),llc=str(release/'bin/llc'),stock_clang=str(stock/'clang'),stock_llc=str(stock/'llc'),objdump=str(release/'bin/llvm-objdump'),size=str(release/'bin/llvm-size'),resource_dir=str(release/'lib/clang/21'),origin='sequential clean stock then checked Experiment 2 patch',archive_sha256=sha(archive),patch_sha256=sha(patch),config=cfg,llvm_source_revision=LLVM,cmake_cache=(release/'CMakeCache.txt').read_text())
    d['source_sha256']={name:sha(source/name) for name in record['source_sha256']}
    d['sha256']={k:sha(d[k]) for k in ('clang','llc','stock_clang','stock_llc','objdump','size')};(home/'toolchain.json').write_text(json.dumps(d,indent=2)+'\n');preserved();return d
