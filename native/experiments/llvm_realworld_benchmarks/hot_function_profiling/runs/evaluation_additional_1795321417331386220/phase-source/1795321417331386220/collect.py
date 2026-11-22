"""Single declared event, user-only call chains, portable decoded sample archive."""
from preflight import *
from samples import parse_samples,summarize,lost_samples
import gzip

def collect(plan_file,exe_name,cfg,dest,artifact):
    dest.mkdir(parents=True,exist_ok=True);artifact.mkdir(parents=True,exist_ok=True);data=artifact/'perf.data';timeout=cfg['process_timeout_seconds']+30
    cmd=['perf','record','-q','-e',cfg['event'],'-F',str(cfg['frequency_hz']),'--strict-freq','--call-graph',cfg['call_graph'],'--user-callchains','-o',data,'--',sys.executable,EXT/'tools/batch.py',plan_file]
    r=captured(cmd,dest/'record.json',timeout);result=dict(status='profiler_failure',event=cfg['event'],returncode=r['returncode'],hot_functions=None)
    if data.exists():result.update(perf_data_sha256=sha(data),perf_data_bytes=data.stat().st_size,raw_retention=relative(data))
    if r['returncode']==0:
        try:verified=json.loads(r['stdout'])
        except json.JSONDecodeError:verified=dict(status='invalid_batch_output')
        write(dest/'batch-correctness.json',verified)
        if verified['status']!='passed':result['status']='profiled_output_failure';write(dest/'summary.json',result);return result
        script=captured(['perf','script','--ns','--show-lost-events','--no-demangle','--no-inline','-i',data],artifact/'script.json',timeout)
        report=captured(['perf','report','--stdio','--no-children','--no-demangle','--call-graph','none','--show-nr-samples','--percent-limit','0','--field-separator','\t','--sort','dso,symbol','-i',data],dest/'perf-report.json',timeout)
        samples,unknown=parse_samples(script['stdout']);summary=summarize(samples,exe_name,cfg['hot_threshold_percent']);summary.update(lost_samples=lost_samples(report['stdout']),unparsed_lines=unknown,export_stderr=script['stderr'])
        raw=json.dumps(relative(dict(samples=samples,unparsed_lines=unknown)),sort_keys=True,separators=(',',':')).encode()
        (dest/'decoded-samples.json.gz').write_bytes(gzip.compress(raw,mtime=0));result.update(summary)
        result.update(profiled_batch_seconds=verified.get('runtime_seconds'),export_sha256=sha(dest/'decoded-samples.json.gz'),export_returncode=script['returncode'],report_returncode=report['returncode'])
        result['status']='profiled' if script['returncode']==0 and report['returncode']==0 and not unknown and summary['lost_samples']==0 and summary['application_samples']>=cfg['minimum_samples'] and (summary['application_symbol_resolution_fraction'] or 0)>=.95 else 'insufficient_or_unreliable_samples'
    write(dest/'summary.json',relative(result));return result
