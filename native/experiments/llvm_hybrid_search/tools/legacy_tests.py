#!/usr/bin/env python3
"""Run the unchanged historical gate with all generated paths redirected."""
from common import *
import sys,argparse
ap=argparse.ArgumentParser();ap.add_argument("--producer-neutral",action="store_true");args,rest=ap.parse_known_args();sys.argv=[sys.argv[0],*rest]
source=ROOT/'native/tools/validate_llvm.py';sys.path.insert(0,str(source.parent))
text=source.read_text().replace("ROOT/'build/native-validation'","ROOT/'build/hybrid-historical-validation'").replace("ROOT/'native/results'","ROOT/'native/experiments/llvm_hybrid_search/validation/historical-results'").replace("ROOT/'native/tests/llvm-fixtures'","ROOT/'native/experiments/llvm_hybrid_search/validation/historical-fixtures'")
if args.producer_neutral:
    text=text.replace("common=['-O2'", "common=['-fno-ident','-O2'").replace('hybrid-historical-validation','hybrid-historical-neutral-validation').replace('historical-results','historical-neutral-results').replace('historical-fixtures','historical-neutral-fixtures')
exec(compile(text,str(source),'exec'),{'__name__':'__main__','__file__':str(source)})
