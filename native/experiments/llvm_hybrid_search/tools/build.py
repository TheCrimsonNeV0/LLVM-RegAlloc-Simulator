#!/usr/bin/env python3
"""Pinned-source hybrid build. Historical repository files are never edited."""
from pathlib import Path
import argparse,hashlib,json,subprocess,tarfile,shutil
ROOT=Path(__file__).resolve().parents[4];EXP=ROOT/'native/experiments/llvm_hybrid_search'
SOURCE=ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0';BUILD=ROOT/'build/llvm-release'
def run(cmd):subprocess.run(list(map(str,cmd)),check=True,cwd=ROOT)
def restore():
    with tarfile.open(ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz') as tar:
        for name in ('RegAllocGreedy.h','RegAllocGreedy.cpp','CMakeLists.txt'):
            rel='llvm/lib/CodeGen/'+name;(SOURCE/rel).write_bytes(tar.extractfile(SOURCE.name+'/'+rel).read())
def prepare():
    restore();run(['python3','-B',ROOT/'native/tools/prepare_llvm.py',SOURCE]);cg=SOURCE/'llvm/lib/CodeGen'
    for src,dst in [('search.h','ChessHybridSearch.h'),('search.cpp','ChessHybridSearch.cpp'),('ChessHybrid.h','ChessHybrid.h'),('ChessHybrid.inc','ChessHybrid.inc')]:
        (cg/dst).write_text((ROOT/'native/hybrid'/src).read_text().replace('#include "search.h"','#include "ChessHybridSearch.h"'))
    h=cg/'RegAllocGreedy.h';s=h.read_text();s=s.replace('#define LLVM_CODEGEN_REGALLOCGREEDY_H_','#define LLVM_CODEGEN_REGALLOCGREEDY_H_\n#include "ChessHybrid.h"')
    assert '#include "ChessHybrid.h"' in s
    s=s.replace('  bool ReverseLocalAssignment = false;','  bool ReverseLocalAssignment = false;\n  chesshybrid::Context Hybrid;\n  void chessBegin();\n  void chessEnd(bool Failed=false);\n  MCRegister chessSelect(const LiveInterval &, SmallVectorImpl<Register> &);')
    h.write_text(s)
    cpp=cg/'RegAllocGreedy.cpp';s=cpp.read_text().replace('  if (tryChessAuto(', '  if (!chesshybrid::enabled() && tryChessAuto(').replace('  if (tryChessRA(', '  if (!chesshybrid::enabled() && tryChessRA(')
    s=s.replace('  CutOffInfo = CO_None;','  if (chesshybrid::enabled()) return chessSelect(VirtReg, NewVRegs);\n  CutOffInfo = CO_None;')
    s=s.replace('  allocatePhysRegs();\n  tryHintsRecoloring();','  if (chesshybrid::enabled()) chessBegin();\n  allocatePhysRegs();\n  if (!chesshybrid::enabled()) tryHintsRecoloring();')
    s=s.replace('  reportStats();\n\n  releaseMemory();','  reportStats();\n  if (chesshybrid::enabled()) chessEnd();\n\n  releaseMemory();')
    s+='\n#include "ChessHybrid.inc"\n';cpp.write_text(s)
    p=cg/'CMakeLists.txt';s=p.read_text().replace('  ChessAuto.cpp\n','  ChessAuto.cpp\n  ChessHybridSearch.cpp\n')
    s+='\nset_source_files_properties(ChessHybridSearch.cpp RegAllocGreedy.cpp PROPERTIES COMPILE_FLAGS "-fexceptions -fno-fast-math -ffp-contract=off")\n';p.write_text(s)
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--fresh-stock',action='store_true');ap.add_argument('--prepare-only',action='store_true');args=ap.parse_args()
    if args.fresh_stock:
        if SOURCE.exists():restore()
        run(['python3','-B',ROOT/'native/tools/build_llvm.py','--jobs','2'])
    manifest=json.loads((ROOT/'build/stock-bin/manifest.json').read_text())
    for n,h in manifest['sha256'].items():assert hashlib.file_digest((ROOT/'build/stock-bin'/n).open('rb'),'sha256').hexdigest()==h
    prepare()
    if not args.prepare_only:run(['cmake','--build',BUILD,'--target','clang','llc','llvm-objdump','-j2'])
if __name__=='__main__':main()
