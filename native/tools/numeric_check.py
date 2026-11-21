#!/usr/bin/env python3
"""Compare finite binary64 summation, including ties and wide dynamic ranges."""
import argparse
import json
import math
from pathlib import Path
import random
import subprocess
ROOT=Path(__file__).resolve().parents[2]
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--runner',type=Path,default=ROOT/'build/native/chessra_runner')
    args=ap.parse_args()
    cases=[[],[1e16,1,1], [1e16,1,-1e16], [1e-16,1,1e16], [1e16,1,1e-16],
           [2**53,.5,.5], [2**53,1,2**-53], [5e-324]*8, [0.,-0.,0.], [.1]*1000]
    rng=random.Random(783465)
    for _ in range(100):
        cases.append([math.ldexp(rng.random()-.5,rng.randint(-1000,1000)) for _ in range(rng.randrange(1,100))])
    for values in cases:
        text='CHESSRA_SUM '+str(len(values))+' '+' '.join(map(repr,values))+'\n'
        result=json.loads(subprocess.run([str(args.runner)],input=text,text=True,capture_output=True,check=True).stdout)
        assert result['fsum']==math.fsum(values),(values,result,math.fsum(values))
        assert result['sum']==sum(values),(values,result,sum(values))
    for values in ([1e308,1e308], [1e308,1e308,-1e308]):
        try:
            math.fsum(values)
            raise AssertionError('Expected reference fsum overflow')
        except OverflowError:
            text='CHESSRA_SUM '+str(len(values))+' '+' '.join(map(repr,values))+'\n'
            proc=subprocess.run([str(args.runner)],input=text,text=True,capture_output=True)
            assert proc.returncode!=0 and 'overflow' in proc.stderr
    print(f'{len(cases)} numeric cases and 2 overflow cases passed')
if __name__=='__main__': main()
