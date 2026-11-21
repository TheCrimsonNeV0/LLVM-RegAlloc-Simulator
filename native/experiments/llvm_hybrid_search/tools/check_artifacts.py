#!/usr/bin/env python3
"""Check saved observations/source hashes and dry-run the standalone LLVM patch."""
from common import *
import collections,tempfile,tarfile

def main():
    b=json.loads((EXP/'build.json').read_text());checks={}
    checks['inputs_match_hashes']=all(sha(ROOT/p)==h for p,h in b['input_sha256'].items())
    source=ROOT/'build/llvm-download/llvm-project-llvmorg-21.1.0'
    checks['llvm_sources_match_hashes']=all(sha(source/p)==h for p,h in b['source_sha256'].items())
    checks['clang_matches_tested_binary']=sha(BIN/'clang')==b['toolchain_sha256']['clang']
    checks['prior_repository_files_preserved']=not run(['git','diff',b['base_revision'],'--','.',':!native/hybrid',':!native/experiments/llvm_hybrid_search']).stdout
    checks['patch_matches_hash']=sha(EXP/'llvm-21.1.0-hybrid.patch')==b['patch_sha256']
    path=EXP/json.loads((EXP/'benchmark-run.json').read_text())['path'];models=json.loads((path/'models.json').read_text());cs=[json.loads(l) for l in (path/'compilation.jsonl').read_text().splitlines()];rs=[json.loads(l) for l in (path/'runtime.jsonl').read_text().splitlines()]
    cc=collections.Counter(x['id'] for x in cs);rc=collections.Counter(x['id'] for x in rs if x['sample']>=0)
    checks['full_126_case_sample_counts']=len(models)==len(cc)==len(rc)==126 and set(cc.values())=={5} and set(rc.values())=={12}
    checks['all_processes_successful']=all(x['returncode']==0 for x in cs+rs)
    checks['deterministic_code']=all(len({x['code_sha256'] for x in cs if x['id']==m['id']})==1 for m in models)
    checks['all_forced_searches_complete']=all(a.get('completed_searches',0)==a.get('searches',0) and a.get('budget_fallbacks',0)==0 for m in models if m['mode']=='forced' for a in m['records'])
    checks['no_greedy_rescue']=all(a['whole_function_fallbacks']==a['greedy_decisions']==0 for m in models for a in m['records'])
    with tempfile.TemporaryDirectory(prefix='hybrid-patch-') as directory:
        dest=Path(directory)/'llvm/lib/CodeGen';dest.mkdir(parents=True)
        with tarfile.open(ROOT/'build/llvm-download/llvmorg-21.1.0.tar.gz') as tar:
            for n in ('RegAllocGreedy.h','RegAllocGreedy.cpp','CMakeLists.txt'):(dest/n).write_bytes(tar.extractfile(source.name+'/llvm/lib/CodeGen/'+n).read())
        p=run(['patch','--dry-run','-p1','-i',EXP/'llvm-21.1.0-hybrid.patch'],cwd=directory);checks['patch_applies_to_clean_upstream']=p.returncode==0
    # Preserve the exact producer-only difference that triggered the old check.
    producer={}
    olddir=ROOT/'build/hybrid-historical-validation'
    for name in ('c_stock.o','c_disabled.o'):
        original=olddir/name;neutral=original.with_suffix('.stripped.o')
        if original.exists():
            assert run(['objcopy','--remove-section=.comment',original,neutral]).returncode==0
            producer[name]=dict(original_sha256=sha(original),neutral_sha256=sha(neutral),producer=run(['readelf','-p','.comment',original]).stdout)
    if producer:checks['historical_identity_diff_is_only_producer_metadata']=len({x['neutral_sha256'] for x in producer.values()})==1
    result=dict(status='passed' if all(checks.values()) else 'failed',checks=checks,implementation_revision=b['implementation_revision'],counts=dict(configurations=len(models),compile_samples=len(cs),recorded_runtime_samples=sum(x['sample']>=0 for x in rs),warmups=sum(x['sample']<0 for x in rs)),report_sha256=sha(EXP/'REPORT.md'),patch_dry_run=dict(returncode=p.returncode,stdout=p.stdout,stderr=p.stderr),producer_identity_evidence=producer,policy_test_binaries={str(x.relative_to(ROOT)):sha(x) for x in (ROOT/'build/hybrid-core/chesshybrid_tests',ROOT/'build/hybrid-sanitize/chesshybrid_tests')})
    (EXP/'artifact-integrity.json').write_text(json.dumps(result,indent=2)+'\n');assert result['status']=='passed',checks;print(json.dumps(checks,indent=2))
if __name__=='__main__':main()
