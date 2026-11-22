#!/usr/bin/env python3
"""Read-only perf access gate. No sudo, sysctl writes, capabilities or fallback."""
from pathlib import Path
import sys
EXT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(EXT.parent/'tools'))
from common import *
import argparse,re,ctypes,errno
import common as parent_common
from processes import run as session_run
# Extend the shared helpers for this process only; historical files are intact.
parent_common.run=session_run
run=session_run
BASE='4ee55325c6554c8784d59c9d954225b0e888cb5a'

def proc_security(text):
    wanted=('CapInh','CapPrm','CapEff','CapBnd','CapAmb','NoNewPrivs','Seccomp','Seccomp_filters')
    return {k:v.strip() for k,v in (line.split(':',1) for line in text.splitlines() if ':' in line) if k in wanted}

def event_open_probe():
    # Linux x86_64 perf_event_attr, cpu-clock, disabled/exclude_kernel/exclude_hv.
    # Test current-thread counting permissions separately from perf sampling.
    if platform.machine() not in ('x86_64','AMD64'):return dict(status='unsupported_architecture',errno=None)
    attr=ctypes.create_string_buffer(128)
    import struct
    struct.pack_into('<IIQQQQQ',attr,0,1,128,0,0,0,0,1|(1<<5)|(1<<6))
    libc=ctypes.CDLL(None,use_errno=True);ctypes.set_errno(0)
    fd=libc.syscall(298,ctypes.byref(attr),0,-1,-1,8)
    if fd>=0:os.close(fd);return dict(status='opened',errno=0,event='PERF_TYPE_SOFTWARE/PERF_COUNT_SW_CPU_CLOCK',user_space_only=True)
    n=ctypes.get_errno();return dict(status='denied' if n in (errno.EPERM,errno.EACCES) else 'error',errno=n,error=os.strerror(n),event='PERF_TYPE_SOFTWARE/PERF_COUNT_SW_CPU_CLOCK',user_space_only=True)

def captured(command,where,timeout=20):
    start=time.perf_counter();p=run(command,timeout=timeout,env=dict(os.environ,LC_ALL='C'))
    result=dict(command=relative(command),returncode=p.returncode,wall_seconds=time.perf_counter()-start,stdout=relative(p.stdout),stderr=relative(p.stderr))
    write(where,result);return result

def protection():
    p=run(['git','diff',BASE,'--name-only','--','.',':!native/experiments/llvm_realworld_benchmarks/hot_function_profiling'],cwd=ROOT)
    if p.returncode or p.stdout:raise StudyError('Historical/allocator modification detected: '+p.stdout)

def main(argv=None):
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--manifest',type=Path,default=EXT/'profiling.json');p.add_argument('--cpu',default='auto');p.add_argument('--context',choices=('sandbox','host','terminal'),required=True);p.add_argument('--analyze-only',type=Path);a=p.parse_args(argv)
    if a.analyze_only:
        from report import analyze
        analyze(a.analyze_only.resolve());return 0
    protection();cfg=read(a.manifest)
    if cfg.get('schema_version')!=1 or not cfg.get('event') or cfg.get('automatic_security_changes') is not False:raise StudyError('Invalid read-only profiling manifest.')
    cpu_id=cpu(a.cpu);allowed=sorted(os.sched_getaffinity(0));os.sched_setaffinity(0,{cpu_id})
    stamp=str(time.time_ns());dest=EXT/'runs'/('preflight_'+a.context+'_'+stamp);dest.mkdir(parents=True);artifact=ROOT/'build/hot-function-profiling'/stamp;artifact.mkdir(parents=True)
    tc=toolchain();env=environment(tc)
    env['perf_event_paranoid']=Path('/proc/sys/kernel/perf_event_paranoid').read_text().strip()
    env['security']=proc_security(Path('/proc/self/status').read_text());env['perf_event_open']=event_open_probe()
    env['pid_namespace_inode']=os.stat('/proc/self/ns/pid').st_ino
    env['perf_file_capabilities']=run(['getcap',shutil.which('perf') or '/usr/bin/perf']).stdout.strip() if shutil.which('getcap') else None
    env['uname -a']=' '.join([platform.system(),'<collector-host>',platform.release(),platform.machine()])
    write(dest/'environment.json',relative(env));write(dest/'configuration.json',dict(manifest=cfg,manifest_sha256=sha(a.manifest),git_revision=run(['git','rev-parse','HEAD'],cwd=ROOT).stdout.strip(),context=a.context,cpu=cpu_id,allowed_cpus=allowed,toolchain=relative(tc),probe_source_sha256=sha(EXT/'probe.c'),scripts_sha256={q.name:sha(q) for q in Path(__file__).parent.glob('*.py')},perf_data_retention='ignored build/hot-function-profiling; successful data require portable export before publication'))
    for name,cmd in [('perf-version',['perf','--version']),('hardware-events',['perf','list','--details','hardware']),('software-events',['perf','list','--details','software']),('perf-record-options',['perf','record','-h']),('capabilities',['capsh','--print'])]:
        if shutil.which(cmd[0]):captured(cmd,dest/(name+'.json'))
    pmus={}
    for q in Path('/sys/bus/event_source/devices').glob('*'):
        fields={}
        for name in ('type','cpus','cpumask','caps/max_precise'):
            f=q/name
            if f.exists():
                try:fields[name]=f.read_text().strip()
                except OSError:pass
        pmus[q.name]=fields
    write(dest/'pmus.json',pmus)
    exe=artifact/'known-probe';compile_cmd=[tc['stock_clang'],'-O3','-g','-fno-omit-frame-pointer','-fno-optimize-sibling-calls','-resource-dir',tc['resource_dir'],EXT/'probe.c','-o',exe]
    built=captured(compile_cmd,dest/'compile.json')
    if built['returncode']:
        write(dest/'COMPLETE.json',dict(status='probe_compile_failure',downstream_allowed=False));return 2
    nm=captured(['nm','-n','-S','--defined-only',exe],dest/'symbols.json');captured([tc['objdump'],'-d','--no-show-raw-insn',exe],dest/'disassembly.json')
    native=captured([exe],dest/'unprofiled.json')
    trials=[]
    for i,event in enumerate([cfg['event'],*cfg['diagnostic_events']]):
        data=artifact/('event-'+str(i)+'.data');cmd=['perf','record','-q','-e',event,'-F',str(cfg['frequency_hz']),'--call-graph',cfg['call_graph'],'--user-callchains','--strict-freq','-o',data,'--',exe]
        r=captured(cmd,dest/('record-'+str(i)+'.json'),cfg['process_timeout_seconds']);r=dict(event=event,returncode=r['returncode'],status='recorded_unvalidated' if r['returncode']==0 else 'timeout' if r['returncode']==124 else 'profiler_failure',hot_functions=None)
        if data.exists():r.update(perf_data_sha256=sha(data),perf_data_bytes=data.stat().st_size,retention_path=relative(data))
        if r['returncode']==0:
            # Save a portable full sample/call-chain export, never a summary-only
            # replacement. No empirical gate is passed solely by a zero exit.
            script=captured(['perf','script','--ns','--show-lost-events','--no-demangle','-i',data],dest/('samples-'+str(i)+'.json'))
            report=captured(['perf','report','--stdio','--no-children','--no-demangle','--show-nr-samples','--call-graph','none','--percent-limit','0','--field-separator','\t','--sort','dso,symbol','-i',data],dest/('report-'+str(i)+'.json'))
            from profiling import parse_report
            parsed=parse_report(report['stdout'],cfg['hot_threshold_percent'],cfg['minimum_samples'])
            r.update(export_returncode=script['returncode'],report_returncode=report['returncode'],parsed=parsed)
            # Keep manual validation mandatory until lost samples, source
            # resolution and expected stack frames are checked on real data.
            from samples import parse_samples, summarize, validate_probe
            samples,unknown=parse_samples(script['stdout']);summary=summarize(samples,'known-probe',cfg['hot_threshold_percent']);summary['unparsed_lines']=unknown
            summary['lost_samples']=__import__('samples').lost_samples(report['stdout'])
            r['validation']=validate_probe(summary,samples,cfg['minimum_samples']);r['summary']=summary
            write(dest/('parsed-'+str(i)+'.json'),summary)
            r['status']='validated' if r['validation']['passed'] else 'recorded_requires_unwind_validation'
        trials.append(r)
    write(dest/'trials.json',trials)
    status='passed' if trials[0]['status']=='validated' else 'blocked_perf_access' if all(t['returncode']!=0 for t in trials) else 'requires_unwind_validation'
    write(dest/'COMPLETE.json',dict(status=status,downstream_allowed=status=='passed',baseline_hot_functions=None,symbols_present=all(s in nm['stdout'] for s in ('profile_inner','profile_outer','main')),probe_exit_code=native['returncode']))
    protection()
    from report import analyze
    analyze(dest);print('STAGE_A',dest,status,flush=True)
    return 0 if status=='passed' else 2 if status=='blocked_perf_access' else 3
if __name__=='__main__':
    try:sys.exit(main())
    except (StudyError,prior.StudyError,OSError) as e:print('ERROR:',e,file=sys.stderr);sys.exit(2)
