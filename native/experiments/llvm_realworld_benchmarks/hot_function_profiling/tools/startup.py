#!/usr/bin/env python3
"""Diagnostic empty C/C++ process launch costs; not subtracted from workloads."""
from preflight import *
from batch import execute

def main():
    protection();tc=toolchain();selected=cpu('auto');os.sched_setaffinity(0,{selected});stamp=str(time.time_ns());dest=EXT/'runs'/('startup_'+stamp);dest.mkdir(parents=True);artifact=ROOT/'build/hot-function-startup'/stamp;artifact.mkdir(parents=True)
    write(dest/'environment.json',relative(environment(tc)));write(dest/'toolchain.json',relative(tc));rng=__import__('random').Random(7331);plans={}
    for kind,code in [('c','int main(void){return 0;}\n'),('cpp','#include <iostream>\nint main(){return 0;}\n')]:
        source=artifact/('empty.'+('c' if kind=='c' else 'cpp'));source.write_text(code);exe=artifact/('empty-'+kind);cmd=[tc['stock_clang'],*(['--driver-mode=g++'] if kind=='cpp' else []),'-O3','-march=x86-64-v3','-resource-dir',tc['resource_dir'],source,'-o',exe];r=captured(cmd,dest/(kind+'-build.json'))
        if r['returncode']:raise StudyError('Startup fixture compile failed.')
        plans[kind]=dict(command=[str(exe)],cwd=str(artifact),env={},repetitions=1,invocation_timeout=10,expected_exit_code=0,stdout_sha256=hashlib.sha256(b'').hexdigest())
        write(dest/(kind+'-source.json'),dict(source=code,executable_sha256=sha(exe),diagnostic_only=True))
    for block in range(3):
        for sample in range(10):
            kinds=list(plans);rng.shuffle(kinds)
            for kind in kinds:
                r=execute(plans[kind]);r.update(kind=kind,block=block,sample=sample);append(dest/'observations.jsonl',r)
    write(dest/'summary.json',{k:stats([r['runtime_seconds'] for r in lines(dest/'observations.jsonl') if r['kind']==k and r['status']=='passed']) for k in plans});print('STARTUP',dest)
if __name__=='__main__':main()
