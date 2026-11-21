import unittest,sys,tempfile,json,os,subprocess
from pathlib import Path
from unittest.mock import patch
TOOLS=Path(__file__).resolve().parents[1]/'tools';sys.path.insert(0,str(TOOLS))
from common import *
from manifest import load,choose
from execution import execute
from profiling import parse_report,profile
from build_app import prepare,cmake_literal
from analysis import summarize,code_groups
from run import parser

class Tools(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.root=Path(self.tmp.name);(self.root/'main.c').write_text('int main(){return 0;}');(self.root/'expected').write_text('ok\n')
        self.w=dict(id='app',kind='sources',root='.',language='c',sources=['main.c'],presets=['smoke'],runtime=dict(args=[],verification=dict(kind='stdout_file',path='expected'),timeout=2))
        self.d=dict(schema_version=1,presets={p:dict(compile_samples=1,runtime_samples=2,warmups=2) for p in ['smoke','pilot','full']},workloads=[self.w])
    def tearDown(self):self.tmp.cleanup()
    def manifest(self,**kw):
        p=self.root/'manifest.json';write(p,self.d);return load(p,[self.root],**kw)
    def program(self,body):
        p=self.root/'program';p.write_text('#!'+sys.executable+'\n'+body);p.chmod(0o755);return p
    def execute(self,body):return execute(dict(self.w,resolved_root=str(self.root)),self.program(body),self.root/'result')
    def test_manifest_valid(self):self.assertEqual(choose(self.manifest(),'smoke')[0]['id'],'app')
    def test_manifest_duplicate(self):
        self.d['workloads'].append(dict(self.w))
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_untrusted(self):
        p=self.root/'manifest.json';write(p,self.d)
        with self.assertRaisesRegex(StudyError,'approved'):load(p)
    def test_manifest_shell_string(self):
        self.w['runtime']['args']='echo bad'
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_flags(self):
        self.w['compiler_flags']=['-mllvm','-chess-hybrid-enable']
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_missing_source(self):
        self.w['sources']=['no.c']
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_missing_expected(self):
        self.w['runtime']['verification']['path']='no'
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_unknown_verification(self):
        self.w['runtime']['verification']['kind']='maybe'
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_input_hash(self):
        self.w['runtime']['inputs']=[dict(path='main.c',sha256='bad')]
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_timeout(self):
        self.w['runtime']['timeout']=float('inf')
        with self.assertRaises(StudyError):self.manifest()
    def test_manifest_executable_escape(self):
        self.w['executable']='../other'
        with self.assertRaises(StudyError):self.manifest()
    def test_compilation_failure_classification(self):
        self.assertEqual(status(subprocess.CompletedProcess([],1,'','bad source')),'compilation_failure')
        self.assertEqual(status(subprocess.CompletedProcess([],124,'','')),'timeout')
        self.assertEqual(status(subprocess.CompletedProcess([],1,'','Bad machine code')),'verifier_failure')
    def test_manifest_disabled_external(self):
        self.w.update(enabled=False,kind='external-spec');self.assertFalse(self.manifest()['workloads'][0]['enabled'])
    def test_manifest_smoke_does_not_require_suite(self):
        self.d['workloads'].append(dict(id='suite',kind='llvm-test-suite',presets=['full']));self.manifest(preset='smoke')
    def test_output_pass(self):self.assertEqual(self.execute('print("ok")')['status'],'passed')
    def test_output_mismatch(self):
        r=self.execute('print("wrong")');self.assertEqual(r['status'],'output_mismatch');self.assertNotIn('runtime_seconds',r)
    def test_stdout_digest(self):
        self.w['runtime']['verification']=dict(kind='stdout_sha256',sha256=sha(self.root/'expected'));self.assertEqual(self.execute('print("ok")')['status'],'passed')
    def test_exit_failure(self):self.assertEqual(self.execute('raise SystemExit(3)')['status'],'unexpected_exit')
    def test_crash(self):self.assertEqual(self.execute('import os,signal;os.kill(os.getpid(),signal.SIGKILL)')['status'],'crash')
    def test_stdin(self):
        (self.root/'input').write_text('ok\n');self.w['runtime']['stdin']='input';self.assertEqual(self.execute('import sys;print(sys.stdin.read(),end="")')['status'],'passed')
    def test_timeout(self):
        self.w['runtime']['timeout']=.05;r=self.execute('import time;time.sleep(5)');self.assertEqual(r['status'],'timeout');self.assertNotIn('runtime_seconds',r)
    def test_process_group_timeout(self):
        marker=self.root/'escaped'
        code='import subprocess,sys,time; subprocess.Popen([sys.executable,"-c",'+repr('import time,pathlib;time.sleep(.3);pathlib.Path('+repr(str(marker))+').touch()')+']);time.sleep(5)'
        self.assertEqual(run([sys.executable,'-c',code],input='',timeout=.1).returncode,124)
        import time;time.sleep(.4);self.assertFalse(marker.exists())
    def test_compiler_selection(self):
        tc=dict(clang='/hybrid/clang',stock_clang='/stock/clang',resource_dir='/resource')
        w=dict(self.w,resolved_root=str(self.root));target=dict(optimization='-O3',triple='x86_64-unknown-linux-gnu',cpu='x86-64-v3')
        with patch('build_app.run',return_value=subprocess.CompletedProcess([],0,'','')):
            for p,want in [(POLICIES[0],'/stock/clang'),(POLICIES[1],'/hybrid/clang')]:
                r=prepare(w,p,tc,target,self.root/p['id']);self.assertIn('-DCMAKE_C_COMPILER='+want,r['configure']['command']);self.assertIn('-DCMAKE_CXX_COMPILER_ARG1=--driver-mode=g++',r['configure']['command'])
    def test_forced_flags(self):
        self.assertEqual(allocator_flags(POLICIES[0]),[]);flags=allocator_flags(POLICIES[1]);self.assertIn('-chess-hybrid-mode=forced',flags);self.assertIn('-chess-hybrid-width=2',flags)
    def test_coverage_rejects_fallback(self):self.assertEqual(native_ok([dict(status='hybrid',greedy_decisions=1)],POLICIES[1])['status'],'invalid_hybrid_coverage')
    def test_coverage_absent(self):self.assertEqual(native_ok([],POLICIES[1])['status'],'not_invoked')
    def test_perf_parser(self):
        r=parse_report('80.0%\t80\tapp\t[.] hot\n20.0%\t20\tlibc.so\t[.] other\n');self.assertEqual(r['hot_functions'][0]['sample_percent'],80);self.assertEqual(r['reliability'],'low_sample_count')
    def test_perf_unavailable(self):
        with patch('profiling.shutil.which',return_value=None):self.assertIsNone(profile('/none',[],self.root,None,self.root/'perf')['hot_functions'])
    def test_cli(self):self.assertEqual(parser().parse_args(['--preset','pilot','--cpu','auto']).build_limit,180)
    def test_quoting(self):self.assertTrue(cmake_literal('a]=]b').startswith('[==['))
    def test_failed_analysis(self):
        write(self.root/'configuration.json',dict(parameters=dict(compile_samples=1,runtime_samples=2)));write(self.root/'models.json',[dict(id='x',workload='x',policy='greedy',status='timeout')]);_,r=summarize(self.root);self.assertEqual(r[0]['status'],'timeout');self.assertIsNone(r[0]['runtime_seconds_mean']);self.assertEqual(r[0]['runtime_seconds_n'],0)
    def test_paired_mean_convention(self):self.assertEqual(paired({0:2,1:4},{0:4,1:4})['mean_delta_percent'],-25)
    def test_code_identical_between_chess_policies(self):
        rows=[dict(workload='w',policy=p,executable_code_sha256='same') for p in ['max','sum']]
        self.assertEqual(code_groups(rows)[0]['policies'],['max','sum'])
    def test_incomplete_samples_not_complete(self):
        write(self.root/'configuration.json',dict(parameters=dict(compile_samples=1,runtime_samples=2)));write(self.root/'models.json',[dict(id='x',workload='x',policy='greedy',status='complete')]);_,r=summarize(self.root);self.assertEqual(r[0]['status'],'incomplete_samples');self.assertFalse(r[0]['comparable_to_greedy'])
    def test_builder_reuse_does_not_edit_history(self):
        import importlib.util
        spec=importlib.util.spec_from_file_location('checked_e3_builder',E3/'tools/build.py');module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        self.assertIn('-DLLVM_ENABLE_ASSERTIONS=ON',module.CONFIG)
        self.assertEqual(sha(E2/'llvm-21.1.0-hybrid.patch'),read(E2/'build.json')['patch_sha256'])
if __name__=='__main__':unittest.main()
