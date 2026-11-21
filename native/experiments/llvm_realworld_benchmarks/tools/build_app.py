"""One isolated CMake/Ninja graph per application/configuration; sequential builds."""
from common import *
import shlex

def cmake_literal(value):
    n=1
    while ']'+'='*n+']' in str(value):n+=1
    return '['+'='*n+'['+str(value)+']'+'='*n+']'

def create_source_project(w,where):
    root=Path(w['resolved_root']);where.mkdir(parents=True,exist_ok=True)
    src='\n'.join(cmake_literal(root/s) for s in w['sources'])
    text='cmake_minimum_required(VERSION 3.20)\nproject(e4_application LANGUAGES C CXX)\nadd_executable(e4_app\n'+src+'\n)\n'
    for prop,key in [('target_include_directories','include_dirs'),('target_compile_options','compiler_flags'),('target_link_options','linker_flags'),('target_link_libraries','libraries')]:
        values=[root/x for x in w.get(key,[])] if key=='include_dirs' else w.get(key,[])
        if values:text+=prop+'(e4_app PRIVATE '+' '.join(cmake_literal(x) for x in values)+')\n'
    (where/'CMakeLists.txt').write_text(text);return where

def prepare(w,p,tc,target,work,verify=True):
    work.mkdir(parents=True,exist_ok=True);build=work/'build';launch=work/'launcher.json';logs=work/'configure-logs'
    compiler=tc['clang'] if p['trigger'] else tc['stock_clang']
    config=dict(policy=p,verify=verify,log_dir=str(logs),benchmark_root=w['resolved_root'])
    if w['kind']=='llvm-test-suite':config.update(harness_root=str(Path(w['suite_root'])/'tools'),stock_compiler=tc['stock_clang'])
    write(launch,config)
    source=create_source_project(w,work/'source-project') if w['kind']=='sources' else Path(w['resolved_root'])
    flags=[target['optimization'],'-target',target['triple'],'-march='+target['cpu'],'-gline-tables-only','-resource-dir',tc['resource_dir']]
    launcher=';'.join([sys.executable,str(EXP/'tools/compiler_launcher.py'),'--config',str(launch),'--'])
    args=['cmake','-G','Ninja','-S',str(source),'-B',str(build),'-DCMAKE_BUILD_TYPE=Release','-DCMAKE_EXPORT_COMPILE_COMMANDS=ON','-DCMAKE_C_COMPILER='+compiler,'-DCMAKE_CXX_COMPILER='+compiler,'-DCMAKE_CXX_COMPILER_ARG1=--driver-mode=g++','-DCMAKE_CXX_STANDARD=17','-DCMAKE_C_FLAGS='+shlex.join(flags),'-DCMAKE_CXX_FLAGS='+shlex.join(flags),'-DCMAKE_C_COMPILER_LAUNCHER='+launcher,'-DCMAKE_CXX_COMPILER_LAUNCHER='+launcher]
    if w['kind']=='cmake':
        # Apply manifest options to the selected target after the existing
        # project's top-level CMakeLists has declared it. No shell interpolation.
        hook=work/'manifest-options.cmake';text='function(e4_manifest_options)\n'
        for prop,key in [('target_include_directories','include_dirs'),('target_compile_options','compiler_flags'),('target_link_options','linker_flags'),('target_link_libraries','libraries')]:
            values=[source/x for x in w.get(key,[])] if key=='include_dirs' else w.get(key,[])
            if values:text+=prop+'('+cmake_literal(w['target'])+' PRIVATE '+' '.join(cmake_literal(x) for x in values)+')\n'
        text+='endfunction()\nif(CMAKE_CURRENT_SOURCE_DIR STREQUAL CMAKE_SOURCE_DIR)\ncmake_language(DEFER CALL e4_manifest_options)\nendif()\n';hook.write_text(text)
        args+=['-DCMAKE_PROJECT_INCLUDE='+str(hook),*w.get('cmake_args',[])]
    if w['kind']=='llvm-test-suite':
        # Configured from the complete suite root to retain all parent settings.
        args[args.index('-S')+1]=str(Path(w['suite_root']))
        args+=['-DTEST_SUITE_SUBDIRS=MultiSource;SingleSource','-DTEST_SUITE_BENCHMARKING_ONLY=ON','-DTEST_SUITE_RUN_TYPE=ref','-DSMALL_PROBLEM_SIZE=ON','-DTEST_SUITE_COLLECT_CODE_SIZE=OFF','-DTEST_SUITE_COLLECT_COMPILE_TIME=OFF','-DTEST_SUITE_COLLECT_STATS=OFF',*w.get('cmake_args',[])]
    start=time.perf_counter();r=run(args,timeout=w.get('configure_timeout',120));elapsed=time.perf_counter()-start
    (work/'configure.stdout').write_text(r.stdout);(work/'configure.stderr').write_text(r.stderr)
    return dict(directory=work,build=build,launcher=launch,configure=dict(status=status(r),returncode=r.returncode,wall_seconds=elapsed,command=relative(args),stderr=relative(r.stderr[-3000:])))

def do_build(w,b,verify,phase,limit):
    cfg=read(b['launcher']);cfg['verify']=verify;write(b['launcher'],cfg)
    logs=b['directory']/phase;logs.mkdir(parents=True,exist_ok=True)
    env=dict(os.environ,CCACHE_DISABLE='1',SOURCE_DATE_EPOCH='1',E4_LOG_DIR=str(logs),OMP_NUM_THREADS='1',OPENBLAS_NUM_THREADS='1')
    clean=run(['cmake','--build',b['build'],'--target','clean','--parallel','1'],timeout=limit,env=env)
    if clean.returncode:return dict(status='clean_failure',returncode=clean.returncode,stderr=relative(clean.stderr))
    if w['kind']=='llvm-test-suite':
        helper_env=dict(env,E4_LOG_DIR=str(b['directory']/('harness-'+phase)))
        helper=run(['cmake','--build',b['build'],'--target','build-fpcmp','build-timeit','timeit-target','fpcmp-target','build-HashProgramOutput.sh','build-litsupport','--parallel','1'],timeout=limit,env=helper_env)
        if helper.returncode:return dict(status='harness_build_failure',returncode=helper.returncode,stderr=relative(helper.stderr[-4000:]))
    target=w.get('target','e4_app');cmd=['cmake','--build',b['build'],'--target',target,'--parallel','1'];rss=logs/'rss.txt'
    start=time.perf_counter_ns();p=run(['/usr/bin/time','-f','%M','-o',rss,*cmd],timeout=limit,env=env);elapsed=(time.perf_counter_ns()-start)*1e-9
    (logs/'build.stdout').write_text(p.stdout);(logs/'build.stderr').write_text(p.stderr)
    data=harvest(logs)
    result=dict(status=status(p),returncode=p.returncode,observed_wall_seconds=elapsed,command=relative(cmd),jobs=data,stderr=relative(p.stderr[-4000:]))
    if p.returncode==0:
        result.update(build_seconds=elapsed,peak_rss_kib=int(rss.read_text().strip()),ra_seconds=sum(j.get('ra_seconds') or 0 for j in data) if any(j.get('ra_seconds') is not None for j in data) else None,search_seconds=sum(r.get('search_seconds',0) for j in data for r in j['records']))
    return result

def harvest(logs):
    result=[]
    for path in sorted(Path(logs).glob('*.job.json')):
        j=read(path);err=path.with_name(path.name.replace('.job.json','.stderr'))
        if err.exists():j['records']=records(err.read_text(errors='replace'))
        j.setdefault('records',[])
        # Match real source paths using the source token in the command. Only
        # application TUs count toward experimental allocation coverage.
        result.append(j)
    return result

def executable(w,b):
    rel=w.get('executable','e4_app')
    return (b['build']/rel).resolve()
