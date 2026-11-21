#!/usr/bin/env python3
"""Compare a real adapter dump with Python, preserving explicit neighbor scan order."""
import argparse
from pathlib import Path
import shlex
import json
from differential import full, ROOT
from provenance import verify_policy_source
from cost_model import ExecutionCostTable
from instruction import Instruction
from liveness import LiveInterval
from search_allocator import SearchConfig

class OrderedNeighbors(set):
    def __init__(self, values):
        self.order=list(values)
        super().__init__(self.order)
    def __iter__(self):
        return iter(self.order)

def verify(path,runner):
    verify_policy_source()
    tokens=iter(shlex.split(path.read_text()))
    take=lambda:next(tokens)
    integer=lambda:int(take())
    number=lambda:float(take())
    vector=lambda:[integer() for _ in range(integer())]
    assert take()=='CHESSRA1'
    assert take() in ('run','audit')
    n,k,cap=integer(),integer(),integer()
    config=SearchConfig(trigger=take(),risk=take(),depth=integer(),width=integer(),quiescence_depth=integer(),
                        global_work_budget=integer(),decision_work_budget=integer(),symmetry_reduction=bool(integer()))
    names=[]; values=[]
    for _ in range(n):
        names.append(take()); start,end=integer(),integer(); uses,neighbors=vector(),vector(); number(); number()
        values.append((start,end,uses,neighbors))
    costs=ExecutionCostTable(number(),number())
    program=[]; frequencies=[]
    for _ in range(integer()):
        dest=integer(); frequencies.append(number()); sources=vector()
        program.append(Instruction('MIR',names[dest] if dest>=0 else None,tuple(names[s] for s in sources)))
    graph={r:OrderedNeighbors(names[j] for j in v[3]) for r,v in zip(names,values)}
    intervals={r:LiveInterval(r,v[0],v[1],v[2]) for r,v in zip(names,values)}
    return full(runner,program,k,config,frequencies,costs,audit=True,frozen_problem=(graph,intervals),cap=cap)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('input',type=Path)
    ap.add_argument('--runner',type=Path,default=ROOT/'build/native/chessra_runner')
    ap.add_argument('--output',type=Path)
    args=ap.parse_args()
    result=verify(args.input,args.runner)
    if args.output: args.output.write_text(json.dumps(result,indent=2)+'\n')
    print('Python/C++ adapter-input equivalence passed:',args.input)
if __name__=='__main__': main()
