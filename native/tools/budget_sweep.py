#!/usr/bin/env python3
"""Exercise every low-budget admission boundary, independent local/global resets."""
import argparse
import json
from dataclasses import replace
from pathlib import Path
from differential import full, ROOT
from parser import parse_assembly
from search_allocator import SearchConfig

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--runner',type=Path,default=ROOT/'build/native/chessra_runner')
    ap.add_argument('--limit',type=int,default=250)
    args=ap.parse_args()
    p=parse_assembly(ROOT/'program.asm')
    count=0
    for trigger in ('all_decisions','conflict_triggered'):
        for risk in ('sum','max'):
            base=SearchConfig(trigger=trigger,risk=risk)
            for b in [*range(args.limit+1),999,1000,1001,9999,10000,10001]:
                for g,d in [(b,10000),(100000,b)]:
                    full(args.runner,p,2,replace(base,global_work_budget=g,decision_work_budget=d))
                    count+=1
    report=dict(status='passed',cases=count,exhaustive_budgets=[0,args.limit],
                extra_budgets=[999,1000,1001,9999,10000,10001],
                scope='Global and per-decision limits varied independently; full traces and ledgers compared')
    (ROOT/'native/results/budget-sweep.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report))
if __name__=='__main__': main()
