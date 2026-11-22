import unittest,sys,tempfile,json,hashlib
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from samples import *
from analyze import paired_blocks,mnemonic_map,analysis
from preflight import proc_security,EXT,read
from report import verify_data
from batch import execute
from processes import run as bounded_run

SAMPLE='''known 123 10.000000001: 2000 cpu-clock:u:
  abc profile_inner+0x4 (known-probe)
  def profile_outer+0x1 (known-probe)
  123 main+0x2 (known-probe)

known 123 10.100000001: 2000 cpu-clock:u:
  345 malloc+0xa (/usr/lib/libc.so)
'''
class Profiling(unittest.TestCase):
    def test_sample_colon_event(self):
        s,u=parse_samples(SAMPLE);self.assertEqual(s[0]['event'],'cpu-clock:u');self.assertEqual(u,[])
    def test_sample_not_inclusive_count(self):
        s,_=parse_samples(SAMPLE);d=summarize(s,'known-probe');self.assertEqual(d['total_samples'],2);self.assertEqual(d['application_samples'],1);self.assertEqual(d['hot_functions'][0]['symbol'],'profile_inner');self.assertEqual(d['hot_functions'][0]['app_self_sample_percent'],100)
    def test_all_user_denominator(self):
        s,_=parse_samples(SAMPLE);d=summarize(s,'known-probe');r=next(r for r in d['rankings'] if r['is_application']);self.assertEqual(r['all_user_self_sample_percent'],50)
    def test_unresolved_app_in_denominator(self):
        s,_=parse_samples(SAMPLE.replace('malloc+0xa (/usr/lib/libc.so)','[unknown] (known-probe)'));d=summarize(s,'known-probe');self.assertEqual(d['application_samples'],2);self.assertEqual(d['application_symbol_resolution_fraction'],.5);self.assertEqual(len(d['hot_functions']),1)
    def test_missing_leaf(self):
        s,_=parse_samples('known 1 1.0: 200 cycles:u:\n');d=summarize(s,'app');self.assertEqual(d['missing_leaf_samples'],1);self.assertIsNone(d['hot_functions'])
    def test_unsupported_line_preserved(self):self.assertEqual(parse_samples('mystery record')[1],['mystery record'])
    def test_offsets_only_removed(self):self.assertEqual(symbol_name('_Z3foov+0xabc'),'_Z3foov');self.assertEqual(symbol_name('x+operator'),'x+operator')
    def test_unknown_lost_not_zero(self):self.assertIsNone(lost_samples('no header'))
    def test_lost_header(self):self.assertEqual(lost_samples('# Total Lost Samples: 17\n'),17)
    def test_probe_validation(self):
        s,_=parse_samples(SAMPLE);s=[s[0]]*200;d=summarize(s,'known-probe');d.update(lost_samples=0,unparsed_lines=[]);self.assertTrue(validate_probe(d,s)['passed'])
    def test_probe_reject_loss(self):
        s,_=parse_samples(SAMPLE);d=summarize(s,'known-probe');d.update(lost_samples=1,unparsed_lines=[]);self.assertFalse(validate_probe(d,s,1)['passed'])
    def test_bootstrap_paired_blocks(self):
        a={(b,i):9 for b in range(3) for i in range(10)};c={(b,i):10 for b in range(3) for i in range(10)};r=paired_blocks(a,c,100);self.assertAlmostEqual(r['delta_percent'],-10);self.assertEqual(r['pairs'],30);self.assertEqual(r['blocks'],3);self.assertFalse(r['interval_includes_zero'])
    def test_no_ci_with_one_block(self):
        r=paired_blocks({(0,0):1},{(0,0):1},100);self.assertIsNone(r['ci95_low'])
    def test_matched_rounds_only(self):self.assertEqual(paired_blocks({(0,0):1,(1,1):5},{(0,0):2},100)['pairs'],1)
    def test_security_fields(self):self.assertEqual(proc_security('Name: private\nSeccomp: 2\nCapEff: 000\n'),{'Seccomp':'2','CapEff':'000'})
    def test_pinned_manifest(self):
        d=read(EXT/'profiling.json');self.assertEqual(d['hot_threshold_percent'],5);self.assertEqual(d['planned_measurement']['blocks']*d['planned_measurement']['runtime_observations_per_block'],30);self.assertEqual(sum(d['planned_measurement']['clean_compilation_observations_per_block']),10);self.assertFalse(d['automatic_security_changes'])
    def test_hash_tampering(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d);(p/'data').write_text('a');(p/'DATA_SHA256.json').write_text(json.dumps({'data':hashlib.sha256(b'a').hexdigest()}));verify_data(p);(p/'data').write_text('b')
            with self.assertRaises(ValueError):verify_data(p)
    def test_batch_preserves_crlf_bytes(self):
        with tempfile.TemporaryDirectory() as d:
            plan=dict(command=[sys.executable,'-c','import sys;sys.stdout.buffer.write(b"a\\r\\n")'],cwd=d,env={},repetitions=2,invocation_timeout=2,expected_exit_code=0,stdout_sha256=hashlib.sha256(b'a\r\n').hexdigest())
            result=execute(plan);self.assertEqual(result['status'],'passed');self.assertEqual(result['completed'],2)
    def test_timeout_kills_ninja_style_job_group(self):
        with tempfile.TemporaryDirectory() as d:
            marker=Path(d)/'leak'
            child='import time,pathlib;time.sleep(.4);pathlib.Path('+repr(str(marker))+').touch()'
            parent='import subprocess,sys,time;subprocess.Popen([sys.executable,"-c",'+repr(child)+'],process_group=0);print("job group started",flush=True);time.sleep(5)'
            result=bounded_run([sys.executable,'-c',parent],timeout=.1)
            self.assertEqual(result.returncode,124)
            self.assertIn('job group started',result.stdout)
            import time;time.sleep(.5);self.assertFalse(marker.exists())
    def test_mnemonics_not_code_equivalence(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'asm';p.write_text('00000000 <f>:\n 0: movq %rax, %rcx\n 3: retq\n');self.assertEqual(mnemonic_map(p)['f'],['movq','retq'])
    def test_missing_results_explicit(self):
        with tempfile.TemporaryDirectory() as d:
            root=Path(d);(root/'models.json').write_text('[]');out=root/'analysis'
            with patch('analyze.figures'):analysis([root],out)
            rows=json.loads((out/'summary.json').read_text());self.assertEqual(len(rows),32);self.assertTrue(all(r['status']=='not_run' for r in rows));self.assertTrue(all(r['runtime_seconds_n']==0 for r in rows))
if __name__=='__main__':unittest.main()
