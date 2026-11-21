"""Independent Python integer references for the two smoke examples (seed 7331).
No compiler or measured executable is used to generate expected stdout.
"""
from common import EXP
MASK=(1<<64)-1
def mix(seed):
    a=[]
    for _ in range(32):
        seed^=(seed<<13)&MASK;seed^=seed>>7;seed^=(seed<<17)&MASK;a.append(seed)
    for _ in range(12):
        for i in range(32):a[i]=((a[i]+a[(i+7)&31])&MASK)^(a[(i+17)&31]>>3)
    h=0
    for x in a:h=((h*33)&MASK)^x
    return h

def graph(seed):
    n=48;dist=[1000000]*n;dist[0]=0;used=set()
    for _ in range(n):
        u=min((i for i in range(n) if i not in used),key=lambda i:(dist[i],i));used.add(u)
        for v in range(n):
            if v not in used:dist[v]=min(dist[v],dist[u]+1+(u*131+v*17+seed*23)%97)
    h=0
    for x in dist:h=(h*33+x)&MASK
    return h

def expected(fn,n):
    values=[fn(7331+i) for i in range(16)];q,r=divmod(n,16)
    return str((q*sum(values)+sum(values[:r]))&MASK)+'\n'
def check():
    for name,fn,n in [('c',mix,200000),('cpp',graph,10000)]:
        assert (EXP/'examples'/name/'expected.out').read_text()==expected(fn,n),name
    print('Independent C/C++ expected outputs verified.')
if __name__=='__main__':check()
