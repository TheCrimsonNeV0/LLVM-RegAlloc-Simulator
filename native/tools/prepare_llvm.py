#!/usr/bin/env python3
"""Apply the version-checked adapter; idempotent and leaves upstream baseline logic intact."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
ROOT = Path(__file__).resolve().parents[2]

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('source',type=Path)
    args=ap.parse_args()
    source=args.source.resolve()
    codegen=source/'llvm/lib/CodeGen'
    version=(source/'cmake/Modules/LLVMVersion.cmake').read_text()
    assert 'set(LLVM_VERSION_MAJOR 21)' in version and 'set(LLVM_VERSION_MINOR 1)' in version and 'set(LLVM_VERSION_PATCH 0)' in version
    for name, expected, marker in [
        ('RegAllocGreedy.cpp','c1905eae0464f4f71f95122d34e2790e8209e5ee15c357548b363a4c3107dcf8','#include "ChessRA.h"'),
        ('CMakeLists.txt','2c4b8f78356dccf432ffc32be4131d02bac066299d4c1013496b6cf7bf25866a','  ChessRA.cpp\n')]:
        path=codegen/name
        if marker not in path.read_text():
            assert hashlib.sha256(path.read_bytes()).hexdigest()==expected, 'Unexpected upstream edits: '+str(path)
    for src,dst in [('native/llvm/ChessAuto.h','ChessAuto.h'),('native/llvm/ChessAuto.cpp','ChessAuto.cpp'),('native/llvm/ChessRA.h','ChessRA.h'),('native/llvm/ChessRA.cpp','ChessRA.cpp'),
                    ('native/core/policy.h','ChessPolicy.h'),('native/core/policy.cpp','ChessPolicy.cpp')]:
        text=(ROOT/src).read_text().replace('#include "policy.h"','#include "ChessPolicy.h"')
        (codegen/dst).write_text(text)
    greedy=codegen/'RegAllocGreedy.cpp'
    text=greedy.read_text()
    if '#include "ChessRA.h"' not in text:
        text=text.replace('#include "RegAllocGreedy.h"','#include "RegAllocGreedy.h"\n#include "ChessRA.h"')
        anchor='  // Renumber to get accurate and consistent results from'
        assert text.count(anchor)==1
        text=text.replace(anchor, '  if (tryChessRA(*MF, *MRI, *LIS, *Matrix, *VRM, *LSS, *TRI, RegClassInfo,\n                 [&](Register R) { return shouldAllocateRegister(R); })) {\n    if (VerifyEnabled) MF->verify(LIS, Indexes, "After ChessRA", &errs());\n    return true;\n  }\n\n'+anchor)
        greedy.write_text(text)
    text=greedy.read_text()
    if '#include "ChessAuto.h"' not in text:
        text=text.replace('#include "ChessRA.h"','#include "ChessRA.h"\n#include "ChessAuto.h"')
        anchor='  if (tryChessRA('
        pos=text.index(anchor)
        hook='  if (tryChessAuto(*MF, *MRI, *LIS, *Matrix, *VRM, *LSS, *TRI, RegClassInfo, *MBFI, *DomTree,\n                   [&](Register R) { return shouldAllocateRegister(R); })) {\n    if (VerifyEnabled) MF->verify(LIS, Indexes, "After ChessAuto", &errs());\n    return true;\n  }\n\n'
        text=text[:pos]+hook+text[pos:]
        greedy.write_text(text)
    text=greedy.read_text().replace('RegClassInfo, *MBFI,\n','RegClassInfo, *MBFI, *DomTree,\n')
    greedy.write_text(text)
    cmake=codegen/'CMakeLists.txt'
    text=cmake.read_text()
    if '  ChessRA.cpp\n' not in text:
        text=text.replace('  RegAllocGreedy.cpp\n','  RegAllocGreedy.cpp\n  ChessRA.cpp\n  ChessPolicy.cpp\n')
        text += '\n# The standalone policy uses exceptions for transactional budget interruption.\nset_source_files_properties(ChessPolicy.cpp PROPERTIES COMPILE_FLAGS "-fexceptions -fno-fast-math -ffp-contract=off")\n'
        cmake.write_text(text)
    text=cmake.read_text()
    if '  ChessAuto.cpp\n' not in text:
        cmake.write_text(text.replace('  ChessRA.cpp\n','  ChessRA.cpp\n  ChessAuto.cpp\n'))
    print('Prepared LLVM source at', source)
if __name__=='__main__': main()
