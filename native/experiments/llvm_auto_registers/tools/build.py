#!/usr/bin/env python3
"""Reuse the recorded stock build, or invoke historical clean stock builder."""
import argparse,subprocess,json,sys
from common import *
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--fresh-stock',action='store_true');args=ap.parse_args()
    if args.fresh_stock:
        subprocess.run([sys.executable,'-B',str(ROOT/'native/tools/build_llvm.py'),'--jobs','2'],check=True)
    manifest=json.loads((STOCK/'manifest.json').read_text())
    assert sha(STOCK/'clang')==manifest['sha256']['clang'] and sha(STOCK/'llc')==manifest['sha256']['llc']
    for cmd in ([sys.executable,'-B',ROOT/'native/tools/prepare_llvm.py',ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0'],['cmake','--build',BUILD,'--target','clang','llc','llvm-objdump','-j2']):
        subprocess.run(list(map(str,cmd)),check=True)
    (EXP/'build.json').write_text(json.dumps(dict(stock_manifest=manifest,source_commit='3623fe661ae35c6c80ac221f14d85be76aa870f1',clang_sha256=sha(BIN/'clang'),llc_sha256=sha(BIN/'llc'),cmake_cache=(BUILD/'CMakeCache.txt').read_text(),commands=['python3 -B native/experiments/llvm_auto_registers/tools/build.py']),indent=2)+'\n')
if __name__=='__main__':main()
