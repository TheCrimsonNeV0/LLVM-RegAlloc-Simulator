import unittest,sys,json,tempfile,copy
from unittest.mock import patch
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from support import *
from run import parse_args,phase_failure
from analyze import stats,paired,summarize
class Tools(unittest.TestCase):
 def setUp(self):self.study=load_study(EXP/'study.json')
 def test_default_matrix(self):
  c=matrix(self.study,'full');self.assertEqual(len(c),75);self.assertEqual(sum(x['control'] for x in c),6);self.assertEqual(sum(not x['trigger'] for x in c),3);self.assertEqual({x['quiescence'] for x in c if x['trigger']},{2})
 def test_smoke_and_explicit_options(self):
  c=matrix(self.study,'smoke');self.assertEqual(len(c),2);c[1].update(depth=3,width=5,quiescence=0);o=options(c[1]);self.assertIn('-chess-hybrid-width=5',o);self.assertIn('-chess-hybrid-depth=3',o);self.assertIn('-chess-hybrid-quiescence=0',o);self.assertNotIn('-chess-hybrid-width=3',o)
 def test_control_added_to_alternate_grid(self):
  self.study['depths']=[1];self.study['widths']=[1];c=matrix(self.study,'full');self.assertEqual(len(c),15);self.assertEqual(sum(x['control'] for x in c),6)
 def test_cli(self):
  self.assertEqual(parse_args(['--preset','full','--cpu','auto','--process-limit','8']).process_limit,8)
  for a in (['--preset','unknown'],['--process-limit','0']):
   with self.assertRaises(SystemExit):parse_args(a)
 def test_invalid_cpu(self):
  with self.assertRaises(StudyError):cpu_choice('999999')
  with patch('support.os.sched_getaffinity',return_value={4,7}):self.assertEqual(cpu_choice('auto'),4)
 def test_dependencies(self):
  import subprocess
  with patch('support.shutil.which',return_value=None):
   with self.assertRaisesRegex(StudyError,'Missing commands'):require_commands(['missing-test-command'])
  with patch('support.run',return_value=subprocess.CompletedProcess([],0,'cmake version 3.19.0','')):
   with self.assertRaisesRegex(StudyError,'CMake >=3.20'):check_cmake()
 def test_forced_telemetry_guard(self):
  c=matrix(self.study,'smoke')[1];r=dict(status='hybrid',searches=3,completed_searches=3)
  check_telemetry(c,[r])
  for update in (dict(completed_searches=2),dict(budget_fallbacks=1),dict(budget_exhaustions=1),dict(greedy_decisions=1)):
   with self.assertRaises(StudyError):check_telemetry(c,[dict(r,**update)])
 def test_invalid_manifest(self):
  d=json.loads((EXP/'study.json').read_text());d['widths']=[0]
  with tempfile.TemporaryDirectory() as tmp:
   p=Path(tmp)/'study.json';p.write_text(json.dumps(d))
   with self.assertRaises(StudyError):load_study(p)
 def test_missing_values_and_single_sample(self):
  self.assertIsNone(stats([])['mean']);self.assertIsNone(stats([1])['sd']);self.assertEqual(stats([1,2,3])['mean'],2)
 def test_mean_based_paired_ci(self):
  p=paired({0:1,1:2,2:3},{0:2,1:3,2:4},iterations=1000);self.assertEqual(p['mean_delta_seconds'],-1);self.assertAlmostEqual(p['ci95_low_seconds'],-1,places=12);self.assertAlmostEqual(p['ci95_high_seconds'],-1,places=12)
  self.assertEqual(paired({},{})['pairs'],0)
 def test_timeout_and_verifier_classification(self):
  import subprocess
  self.assertEqual(phase_failure(subprocess.CompletedProcess([],124,'','')),'timeout');self.assertEqual(phase_failure(subprocess.CompletedProcess([],1,'','Bad machine code')),'verifier_failure')
  p=run([sys.executable,'-c','import time;time.sleep(2)'],timeout=.03);self.assertEqual(p.returncode,124)
 def test_missing_and_failed_results(self):
  with tempfile.TemporaryDirectory() as tmp:
   p=Path(tmp);cases=matrix(self.study,'smoke');(p/'configuration.json').write_text(json.dumps(dict(matrix=cases,parameters=dict(compile_samples=5,runtime_samples=12))))
   (p/'models.json').write_text(json.dumps([dict(cases[1],preflight_status='timeout',measurement_status='not_measured_preflight_failed')]))
   _,rows,_,_=summarize(p);self.assertEqual(rows[0]['preflight_status'],'missing');self.assertEqual(rows[1]['preflight_status'],'timeout');self.assertIsNone(rows[1]['compile_seconds_mean'])
if __name__=='__main__':unittest.main()
