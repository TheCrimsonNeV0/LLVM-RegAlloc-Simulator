#!/usr/bin/env python3
"""Replay frozen text inputs and compare complete JSON; Python policy is not imported."""
import argparse
import json
from pathlib import Path
import subprocess
ROOT=Path(__file__).resolve().parents[2]
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--runner',type=Path,default=ROOT/'build/native/chessra_runner')
    args=ap.parse_args()
    paths=sorted((ROOT/'native/tests/fixtures').glob('*.input'))+sorted((ROOT/'native/tests/llvm-fixtures').glob('*.input'))
    assert paths, 'No frozen fixtures found'
    for path in paths:
        expected=json.loads(path.with_suffix('.expected.json').read_text())
        proc=subprocess.run([str(args.runner)],input=path.read_text(),capture_output=True,text=True,check=True)
        assert json.loads(proc.stdout)==expected, path.name
    print(f'{len(paths)} frozen fixtures passed')
if __name__=='__main__': main()
