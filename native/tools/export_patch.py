#!/usr/bin/env python3
"""Produce a self-contained patch against the checksum-pinned upstream archive."""
import argparse
import difflib
from pathlib import Path
import subprocess
import tarfile
ROOT=Path(__file__).resolve().parents[2]
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('source',type=Path)
    args=ap.parse_args()
    source=args.source.resolve()
    archive=ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz'
    files=['llvm/lib/CodeGen/'+n for n in ('CMakeLists.txt','RegAllocGreedy.cpp','ChessRA.h','ChessRA.cpp','ChessPolicy.h','ChessPolicy.cpp')]
    patch=[]
    with tarfile.open(archive) as tar:
        for name in files:
            try: old=tar.extractfile(source.name+'/'+name).read().decode()
            except KeyError: old=''
            new=(source/name).read_text()
            patch.extend(difflib.unified_diff(old.splitlines(keepends=True),new.splitlines(keepends=True),
                fromfile='a/'+name if old else '/dev/null',tofile='b/'+name))
    (ROOT/'native/llvm/llvm-21.1.0-chessra.patch').write_text(''.join(patch))
    print('Exported native/llvm/llvm-21.1.0-chessra.patch')
if __name__=='__main__': main()
