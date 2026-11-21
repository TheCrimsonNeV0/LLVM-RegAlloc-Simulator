#!/usr/bin/env python3
"""Deterministic legal abstract-state probes, independent of whole-program fixtures."""
import argparse
import json
from pathlib import Path
import random
from differential import state_case, ROOT
from provenance import verify_policy_source
from search_allocator import SearchConfig

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--runner',type=Path,default=ROOT/'build/native/chessra_runner')
    ap.add_argument('--seeds',type=int,default=100)
    args=ap.parse_args()
    verify_policy_source()
    cases=0
    for seed in range(args.seeds):
        rng=random.Random(seed+932148)
        names=['v10','v2','a','z','q','r'][:rng.randint(2,6)]; rng.shuffle(names)
        graph={r:set() for r in names}
        for i,a in enumerate(names):
            for b in names[i+1:]:
                if rng.random()<.5: graph[a].add(b); graph[b].add(a)
        k=rng.randint(1,3); assignments={}
        for r in names[:-1]:
            if rng.random()<.6:
                options=[f'R{i}' for i in range(k) if all(assignments.get(n)!=f'R{i}' for n in graph[r])]
                if options: assignments[r]=rng.choice(options)
                elif rng.random()<.5: assignments[r]=None
        pending=[r for r in names if r not in assignments]
        attempts=set(assignments)|{r for r in pending if rng.random()<.5}
        unresolved={r for r in pending if r in attempts and rng.random()<.5}
        weights={r:rng.choice([.1,.2,.3,.4,.5,1.,2.,3.]) for r in names}
        penalties={r:rng.choice([0.,.1,.2,1.,7.,1e10]) for r in names}
        counts={r:rng.randrange(3) for r in names}
        starts={r:rng.randrange(6) for r in names}
        for risk in ('sum','max'):
            for symmetry in (True,False):
                config=SearchConfig(trigger='all_decisions',risk=risk,symmetry_reduction=symmetry)
                state_case(args.runner,graph,weights,penalties,k,assignments,pending,config,
                           attempts=attempts,unresolved=unresolved,starts=starts,counts=counts)
                cases+=1
    report=dict(status='passed',cases=cases,seeds=args.seeds,seed_offset=932148,
                scope='Actions, order, evaluator, select, valid/invalid/interrupted transactions, branch isolation and ledgers on legal abstract states')
    (ROOT/'native/results/state-fuzz.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report))
if __name__=='__main__': main()
