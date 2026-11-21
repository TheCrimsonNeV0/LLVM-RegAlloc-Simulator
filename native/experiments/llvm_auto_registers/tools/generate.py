#!/usr/bin/env python3
"""Deterministic unsigned, observable workloads; no inline-asm pressure tricks."""
from pathlib import Path
import json,random,hashlib
EXP=Path(__file__).resolve().parents[1]
HEADER='#include <stdint.h>\n#include <stdatomic.h>\n'
SIGN='__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p)'
def main():
    rng=random.Random(611213);cases=[]
    def add(name,body,kind,rounds,reps,**extra):
        source=HEADER+SIGN+' {\n'+body+'\n}\n'
        path=EXP/'workloads'/f'{name}.c';path.write_text(source)
        cases.append(dict(name=name,source=str(path.relative_to(EXP)),seed=611213,kind=kind,rounds=rounds,repetitions=reps,sha256=hashlib.sha256(source.encode()).hexdigest(),**extra))
    add('linear','return seed+4*p[0]+5+n;','low',1,3000000)
    add('chain','uint64_t a=p[0]+seed,b=p[1]; return 3*a+5*b+7+n;','low',1,2000000)
    add('repeated','uint64_t a=p[0]+seed; return a+8*a+7+n;','low',1,3000000)
    add('memory','p[0]=p[0]; uint64_t a=p[1], b=p[2], c=p[3]; return (a+4*b)^c^seed^n;','memory',1,1500000)
    for count,kind in [(6,'moderate'),(14,'high'),(28,'high')]:
        decl='\n'.join(f'uint64_t a{i}=p[{i}]+seed*{rng.choice([3,5,9,17])}u;' for i in range(count))
        # Values are repeatedly used after a real fence, then in a loop. Actual
        # pressure is measured from live intervals rather than presumed here.
        updates='\n'.join(f'a{i}=((a{i}<<{1+i%5})^(a{i}>>{3+i%7}))+a{(i+1)%count}+i;' for i in range(count))
        result=' ^ '.join(f'(a{i}*{2*i+3}u)' for i in range(count))
        body=decl+'\natomic_thread_fence(memory_order_seq_cst);\nfor(uint64_t i=0;i<n;++i){\n'+updates+'\n}\nreturn '+result+';'
        add(f'pressure_{count}',body,kind,32,10000)
    add('staggered','uint64_t r=seed; for(uint64_t i=0;i<n;++i){uint64_t a=p[i&31],b=p[(i+1)&31],c=p[(i+2)&31];r=(r+a*3)^b;r=(r<<3)+(r>>11)+c;}return r;','staggered',256,20000)
    add('nested','uint64_t a=p[0]+seed,b=p[1],c=p[2],r=seed;for(uint64_t i=0;i<n;++i){uint64_t x=p[i&31]+a;for(uint64_t j=0;j<4;++j){r=(r+x*3)^b^(c+j);x+=r>>7;}b+=i;}return r+a+b+c;','nested',64,10000)
    add('branches','uint64_t a=p[0]+seed,b=p[1],r=0;for(uint64_t i=0;i<n;++i){if((i^seed)&1)r=(r+a*3)^b;else r=(r+b*5)+a;a+=p[i&31];b^=r>>3;}return r;','blocks',256,15000)
    add('mixed_classes','double x=(double)(p[0]&1023);uint64_t r=seed;for(uint64_t i=0;i<n;++i){x=x*1.0009765625+(double)(p[i&31]&1023)*0.125;r=(r<<1)^(r>>9)^p[(i+3)&31];}return ((uint64_t)x)^r;','mixed',128,20000)
    add('calls','extern uint64_t helper(uint64_t);uint64_t a=p[0]+seed,b=p[1];for(uint64_t i=0;i<n;++i){uint64_t x=helper(a+i);a=(a+x)^b;b+=p[i&31];}return a+b;','calls',64,15000)
    for count in (8,12):
        decl='\n'.join(f'uint64_t a{i}=p[{i}]+seed*{2*i+3}u;' for i in range(count))
        result=' ^ '.join(f'(a{i}*{2*i+5}u)' for i in range(count))
        body='extern uint64_t helper(uint64_t);\n'+decl+'\nuint64_t h=helper(seed+n);\nreturn h ^ '+result+';'
        add(f'call_live_{count}',body,'long ranges across call',1,1000000)
    (EXP/'workloads/manifest.json').write_text(json.dumps(cases,indent=2)+'\n')
if __name__=='__main__':main()
