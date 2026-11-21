#!/usr/bin/env python3
"""Check the clean-build patch against a pinned release, without an LLVM build."""
from pathlib import Path
import sys,json,tarfile,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from support import *

archive=Path(sys.argv[1]);record=json.loads((E2/'build.json').read_text())
if sha(archive)!=ARCHIVE_SHA:raise StudyError('Archive checksum mismatch.')
patch=E2/'llvm-21.1.0-hybrid.patch'
if sha(patch)!=record['patch_sha256']:raise StudyError('Hybrid patch checksum mismatch.')
with tempfile.TemporaryDirectory(prefix='depth-width-patch-',dir=ROOT/'build') as tmp:
    source=Path(tmp);cg=source/'llvm/lib/CodeGen';cg.mkdir(parents=True)
    with tarfile.open(archive) as tar:
        for name in ('RegAllocGreedy.h','RegAllocGreedy.cpp','CMakeLists.txt'):
            (cg/name).write_bytes(tar.extractfile('llvm-project-llvmorg-21.1.0/llvm/lib/CodeGen/'+name).read())
    p=run(['patch','--batch','-p1','--input',patch,'--directory',source])
    actual={name:sha(source/name) for name in record['source_sha256']} if p.returncode==0 else {}
    result=dict(archive_sha256=sha(archive),patch_sha256=sha(patch),patch_returncode=p.returncode,patch_stdout=p.stdout,patch_stderr=p.stderr,source_sha256=actual,all_source_hashes_match=actual==record['source_sha256'],scope='Isolated upstream source files plus added files; no complete LLVM rebuild or independent clone.')
    print(json.dumps(result,indent=2))
    raise SystemExit(0 if result['all_source_hashes_match'] else 1)
