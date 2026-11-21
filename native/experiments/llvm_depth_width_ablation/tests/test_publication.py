import copy,json,statistics,subprocess,sys,unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from support import EXP,ROOT,sha
from analyze import summarize,lines
from publication_data import DATASET,SOURCE,verify,project
from publication_figures import prepare,pareto,selections,mean_ci,tradeoff_text,supports_publication

class Publication(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.cfg,cls.rows=prepare(DATASET)
        cls.byid={r['id']:r for r in cls.rows}

    def test_immutable_observation_counts(self):
        m=verify();self.assertEqual((m['cases'],m['compile_observations'],m['recorded_runtime_observations'],m['warmups']),(75,375,900,150))
        self.assertEqual(len(self.rows),75);self.assertTrue(all(r['completion_status']=='complete' for r in self.rows))
        self.assertTrue(all(r['compile_samples']==5 and r['runtime_samples']==12 for r in self.rows))

    def test_full_study_guard_preserves_smoke_custom_workflows(self):
        self.assertTrue(supports_publication(self.cfg,self.rows))
        self.assertFalse(supports_publication(dict(self.cfg,preset='smoke'),self.rows[:2]))
        self.assertFalse(supports_publication(self.cfg,self.rows[:-1]))
        failed=copy.deepcopy(self.rows);failed[1]['completion_status']='timeout'
        self.assertTrue(supports_publication(self.cfg,failed))

    def test_projection_preserves_every_observation(self):
        cfg,models,comp,runtime=project(SOURCE)
        self.assertEqual(cfg,json.loads((DATASET/'configuration.json').read_text()))
        self.assertEqual(models,json.loads((DATASET/'models.json').read_text()))
        self.assertEqual(comp,lines(DATASET/'compilation.jsonl'));self.assertEqual(runtime,lines(DATASET/'runtime.jsonl'))
        for name,s in verify()['source_sha256'].items():self.assertEqual(sha(SOURCE/name),s)

    def test_existing_summary_values_unchanged(self):
        # Recalculate with the same existing analyzer on original versus compact inputs.
        _,old,_,_=summarize(SOURCE)
        for r in old:
            self.assertEqual(r,{k:self.byid[r['id']][k] for k in r})

    def test_documented_numeric_anchors_and_sign(self):
        a=self.byid['pressure_14_conflict_max_forced_d1_w2_q2'];g=self.byid['pressure_14_greedy'];c=self.byid['pressure_14_conflict_max_forced_d2_w3_q2'];h=self.byid['pressure_28_conflict_sum_forced_d3_w5_q2']
        for value,expected in [(a['runtime_seconds_mean']*1e9,127.350),(g['runtime_seconds_mean']*1e9,145.712),(a['improvement_percent'],12.602),(a['compile_seconds_mean']*1000,195.029),(g['compile_seconds_mean']*1000,22.232),(c['runtime_seconds_mean']*1e9,134.742),(c['compile_seconds_mean']*1000,491.884),(h['compile_seconds_mean'],47.685),(h['improvement_percent'],2.820)]:self.assertAlmostEqual(value,expected,places=3)
        for r in self.rows:
            self.assertEqual(r['improvement_percent'],-r['greedy_mean_delta_percent'])
            self.assertEqual(r['improvement_ci95_low'],-r['greedy_ci95_high_percent'])
            self.assertEqual(r['improvement_ci95_high'],-r['greedy_ci95_low_percent'])
        self.assertTrue(any(r['improvement_percent']<0 for r in self.rows))

    def test_empirical_pareto_and_failures(self):
        def row(name,x,y,status='complete'):return dict(id=name,compile_seconds_mean=x,runtime_seconds_mean=y,completion_status=status)
        rs=[row('g',1,10),row('a',2,8),row('b',3,9),row('tie',2,8),row('failed',.1,.1,'timeout')]
        self.assertEqual(pareto(rs),{'g','a','tie'})

    def test_selected_controls_not_duplicated(self):
        ds=[r for r in self.rows if r['workload']=='pressure_6'];s=selections(ds)
        ids=[a['row']['id'] for a in s];self.assertEqual(len(ids),len(set(ids)));self.assertEqual(len(ids),3)
        self.assertTrue(all(len(a['roles'])==2 for a in s if a['row']['trigger']))

    def test_mean_interval_determinism(self):
        self.assertEqual(mean_ci([1,1,1],1000),(1,1));self.assertEqual(mean_ci([]),(None,None))
        self.assertEqual(mean_ci([1,2,5],1000),mean_ci([1,2,5],1000))

    def test_portable_inputs_and_original_simulator_reference(self):
        for name in verify()['files_sha256']:
            text=(DATASET/name).read_text();self.assertNotIn('/home/',text);self.assertNotIn('/Users/',text);self.assertNotIn('preflight_executable',text)
        original=subprocess.check_output(['git','show','004f227:README.md'],cwd=ROOT) if (ROOT/'.git').exists() else (ROOT/'docs/PYTHON_SIMULATOR.md').read_bytes()
        self.assertEqual(original,(ROOT/'docs/PYTHON_SIMULATOR.md').read_bytes())
        section=tradeoff_text(self.rows);self.assertIn('Compilation–Execution Tradeoff',section);self.assertIn('127.350',section)

if __name__=='__main__':unittest.main()
