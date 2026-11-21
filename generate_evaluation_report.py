"""Read-only evidence audit and reproducible PDF reporting; never run an allocator.

Requires matplotlib, reportlab and pypdf. --bundled-site can expose Codex's
already installed pure-Python PDF packages without installing dependencies.
"""
import argparse
import ast
from collections import Counter, defaultdict
import csv
from fractions import Fraction
import hashlib
import json
import math
from pathlib import Path
import platform
import statistics as st
import subprocess
import sys
from types import SimpleNamespace
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'benchmark_results/report'
ALGS = ['greedy', 'all_decisions/sum', 'all_decisions/max',
        'conflict_triggered/sum', 'conflict_triggered/max']
LABELS = ['Greedy', 'All / sum', 'All / max', 'Conflict / sum', 'Conflict / max']
COLORS = ['#34495e', '#2673b8', '#68a5ce', '#c16a28', '#e0a75a']
RUNS = [1, 100, 1000, 10000]


def read_csv(path):
    with path.open(encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f))


def dump_csv(path, rows):
    with path.open('w', encoding='utf-8', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def f(row, key):
    return float(row[key])


def num(value, digits=3):
    if value is None:
        return 'undefined'
    if isinstance(value, str):
        return value
    if value == int(value):
        return f'{int(value):,}'
    return f'{value:,.{digits}f}'


def close(a, b):
    assert math.isclose(float(a), float(b), rel_tol=1e-11, abs_tol=1e-9), (a, b)


def stats(values):
    values = list(values)
    return dict(mean=st.mean(values), median=st.median(values), minimum=min(values),
                maximum=max(values), q1=st.quantiles(values, n=4)[0], q3=st.quantiles(values, n=4)[2])


def audit():
    from allocator import validate_allocation
    from benchmark import configurations, sum_max_analysis, ablation_analysis
    from cost_model import (ExecutionProfile, ExecutionCostTable, WorkCounters,
                            estimate_execution_cost, estimate_spill_penalties,
                            AllocatorCostTable)
    from parser import parse_assembly
    from liveness import analyze_liveness
    from interference import build_interference_graph
    from interval_model import refined_intervals, structural_features, peak_register_pressure
    from search_allocator import SearchConfig
    manifests, tables, inventory, problems, checks, hashes = {}, {}, [], {}, Counter(), []
    for suite in ('diagnostic', 'default'):
        base = ROOT / 'benchmark_results' / suite
        manifest = json.loads((base / 'experiment.json').read_text())
        manifests[suite] = manifest
        for name, expected in manifest['source_sha256'].items():
            actual = sha(ROOT / name)
            hashes.append(dict(suite=suite, path=name, recorded_sha256=expected,
                               current_sha256=actual, matches=actual == expected))
        rows = read_csv(base / 'results.csv')
        tables[suite] = rows
        workloads = manifest['workloads'] + manifest.get('calibration_workloads', [])
        for wi, w in enumerate(workloads):
            p = base / 'workloads' / (w['name'] + '.asm')
            assert p.is_file(), p
            assert p.read_text(encoding='utf-8') == w['assembly'], p
            program = parse_assembly(p)
            live = analyze_liveness(program)
            graph = build_interference_graph(live)
            intervals = refined_intervals(live)
            features = structural_features(graph, intervals)
            profile = ExecutionProfile(w['frequencies'])
            profile.validate_length(len(program))
            penalties = estimate_spill_penalties(program, profile, ExecutionCostTable(), WorkCounters())
            problems[suite, w['name']] = (w, program, live, graph, intervals, penalties)
            calibration = w in manifest.get('calibration_workloads', [])
            function = ('diagnostic_workloads.py:make_workload / _region' if suite == 'diagnostic'
                        else 'benchmark_workloads.py:synthetic_program')
            if w['kind'] == 'regression':
                function = 'program.asm; copied by ' + ('diagnostic_workloads.py:generate_diagnostics' if suite == 'diagnostic' else 'benchmark_workloads.py:generate_suite')
            inventory.append(dict(suite=suite, role='oracle calibration' if calibration else 'policy benchmark',
                workload=w['name'], family=w.get('family', w.get('density_category')),
                provenance='repository sample, manually defined' if w['kind'] == 'regression' else 'fixed-seed procedural synthetic instruction sequence',
                generator=function, program_path=p.relative_to(ROOT).as_posix(),
                serialized_location=f"benchmark_results/{suite}/experiment.json:{'calibration_workloads' if calibration else 'workloads'}[" + str(manifest.get('calibration_workloads', manifest['workloads']).index(w) if calibration else wi) + ']',
                seed=w['seed'], instructions=len(program), virtual_registers=len(graph),
                tested_k=json.dumps(w['register_counts']), edges=sum(map(len, graph.values()))//2,
                density=sum(map(len, graph.values())) / (len(graph)*(len(graph)-1)) if len(graph)>1 else 0,
                peak_pressure=peak_register_pressure(live), structure=json.dumps(features, sort_keys=True),
                frequency_category=w['frequency_category'], frequencies=json.dumps(w['frequencies']),
                distribution=w['distribution'], penalty_min=min(penalties.values()), penalty_max=max(penalties.values()),
                assembly_sha256=hashlib.sha256(w['assembly'].encode()).hexdigest()))
        expected = set()
        settings = configurations(SearchConfig(**manifest['search_base']))
        if suite == 'diagnostic':
            settings = [SimpleNamespace(algorithm=a, setting='reference' if a=='greedy' else 'primary') for a in ALGS]
        for w in manifest['workloads']:
            for k in w['register_counts']:
                expected.update((w['name'], str(k), s.algorithm, s.setting) for s in settings)
        keys = [(r['workload'], r['k'], r['algorithm'], r['setting']) for r in rows]
        assert len(keys) == len(set(keys)) and set(keys) == expected
        assert [int(r['run_id']) for r in rows] == list(range(len(rows)))
        for r in rows:
            assert r['status'] == 'ok' and r['valid'] == 'True' and not r['error']
            w, program, live, graph, intervals, penalties = problems[suite, r['workload']]
            k = int(r['k'])
            result = SimpleNamespace(assignments=json.loads(r['assignments']), spills=set(json.loads(r['spilled_registers'])))
            validate_allocation(graph, k, result)
            execution = estimate_execution_cost(program, result, ExecutionProfile(w['frequencies']))
            close(execution.allocation_overhead_ecu, r['ecu'])
            assert len(result.spills) == int(r['spill_count'])
            close(sum(penalties[v] for v in result.spills), r['ecu'])
            assert int(r['instructions']) == len(program) and int(r['virtual_registers']) == len(graph)
            assert int(r['edges']) == sum(map(len, graph.values())) // 2
            assert int(r['peak_live']) == peak_register_pressure(live)
            from timing_model import workload_fingerprint
            fingerprint = workload_fingerprint(program)
            assert fingerprint == r['workload_hash']
            assert hashlib.sha256(json.dumps(w['frequencies']).encode()).hexdigest() == r['frequency_hash']
            assert r['profile'] == manifest['profile_name'] == 'baseline'
            coefficients = manifest['timing_configuration']['profiles']['baseline']['allocator_costs']
            work = json.loads(r['work_counts'])
            awu = AllocatorCostTable().breakdown(WorkCounters(work))
            atu = {op: quantity * coefficients[op] for op, quantity in work.items()}
            assert awu == json.loads(r['work_awu']) and atu == json.loads(r['work_atu'])
            close(sum(awu.values()), r['awu']); close(sum(atu.values()), r['allocation_atu'])
            close(r['ecu'], r['execution_overhead_atu'])
            for runs in manifest['runs']:
                close(f(r, 'allocation_atu') + runs*f(r, 'execution_overhead_atu'), r[f'total_atu_r{runs}'])
            if r['algorithm'] != 'greedy':
                config = next(s.config for s in configurations(SearchConfig(**manifest['search_base']))
                              if s.algorithm == r['algorithm'] and s.setting == r['setting'])
                for field in vars(config):
                    assert str(getattr(config, field)) == r[field]
            assignments, eviction_counts = {}, Counter()
            weights = {reg: (1+len(set(iv.uses)))/(iv.end-iv.start+1) for reg,iv in live.intervals.items()}
            trace = json.loads(r['decision_trace'])
            for step in trace:
                action, reg = step['action'], step['register']
                if action == 'retry':
                    continue
                physical = step['physical_register']
                victims = step['evicted']
                if physical is not None:
                    conflicts = sorted(v for v in graph[reg] if assignments.get(v) == physical)
                    assert conflicts == victims
                if victims:
                    assert weights[reg] > sum(weights[v] for v in victims)
                    for v in victims:
                        assert eviction_counts[v] < manifest['eviction_cap']
                        eviction_counts[v] += 1
                        del assignments[v]
                assignments[reg] = physical
            assert assignments == result.assignments
            assert sum(eviction_counts.values()) == int(r['evictions'])
            assert sum(s['action'] != 'retry' for s in trace) == int(r['allocation_attempts'])
            checks[suite + '_policy_rows'] += 1
        counter_rows = read_csv(base / 'work_counters.csv')
        ledger = {(r['run_id'], r['operation']): (int(r['quantity']),float(r['awu']),float(r['atu'])) for r in counter_rows}
        assert len(ledger) == len(counter_rows)
        for r in rows:
            for op, quantity in json.loads(r['work_counts']).items():
                assert ledger.pop((r['run_id'], op)) == (quantity,json.loads(r['work_awu'])[op],json.loads(r['work_atu'])[op])
        assert not ledger
        # Recompute paired analysis using saved rows after JSON/numeric decoding.
        decoded = []
        for r in rows:
            rr = dict(r)
            for key in ('assignments','spilled_registers','decision_trace'):
                rr[key] = json.loads(rr[key])
            for key in ('ecu','awu','allocation_atu','budget_exhaustions'):
                rr[key] = float(rr[key])
            rr['k'] = int(rr['k'])
            decoded.append(rr)
        for name, generated in [('sum_max.csv',sum_max_analysis(decoded))] + ([('ablations.csv',ablation_analysis(decoded))] if suite=='default' else []):
            recorded = read_csv(base/name)
            assert len(generated) == len(recorded)
            for g, r in zip(generated,recorded):
                for key,value in g.items():
                    if isinstance(value,(int,float)) and not isinstance(value,bool): close(value,r[key])
                    else: assert str(value) == r[key], (name,key,value,r[key])
        if suite == 'diagnostic':
            oracles = read_csv(base/'oracles.csv')
            calibration_rows = read_csv(base/'oracle_calibration.csv')
            tables['oracles'], tables['calibration'] = oracles, calibration_rows
            oracle_index = {}
            for r in oracles + calibration_rows:
                w, program, live, graph, intervals, penalties = problems[suite,r['workload']]
                result = SimpleNamespace(assignments=json.loads(r['assignments']),spills=set(json.loads(r['spills'])))
                validate_allocation(graph,int(r['k']),result)
                cost = sum(Fraction(penalties[v]) for v in result.spills)
                close(cost,r['incumbent'])
                assert r['objective'] in ('ECU', 'calibration')
                if r['proven'] == 'True':
                    assert r['status']=='optimal' and Fraction(r['optimum_exact']) == cost
                    close(r['optimum'],cost)
                else:
                    assert r['status']=='incomplete' and not r['optimum'] and not r['optimum_exact']
                assert sum(json.loads(r['work']).values()) == int(r['work_total'])
                if r in oracles:
                    oracle_index[r['workload'],r['k'],r['method']] = r
                checks['oracle_witnesses'] += 1
            assert len(oracles)==2*len(expected)//5 and len(calibration_rows)==sum(len(w['register_counts']) for w in manifest['calibration_workloads'])
            for r in rows:
                oracle = oracle_index[r['workload'],r['k'],'interval_flow']
                assert r['oracle_proven']=='True' and r['geometry_verified']=='True'
                close(r['optimal_ecu'],oracle['optimum'])
                gap = f(r,'ecu')-f(r,'optimal_ecu')
                close(gap,r['absolute_ecu_gap'])
                if f(r,'optimal_ecu')>0: close(gap/f(r,'optimal_ecu'),r['relative_ecu_gap'])
                elif gap>0: assert not r['relative_ecu_gap']
                other = oracle_index[r['workload'],r['k'],'exhaustive_reference']
                if other['proven']=='True': assert Fraction(other['optimum_exact'])==Fraction(oracle['optimum_exact'])
    dump_csv(OUT/'workload_inventory.csv',inventory)
    dump_csv(OUT/'source_hashes.csv',hashes)
    tests=[]
    for path in sorted((ROOT/'tests').glob('test_*.py')):
        source=path.read_text(); tree=ast.parse(source)
        for cls in tree.body:
            if not isinstance(cls,ast.ClassDef): continue
            for method in cls.body:
                if not isinstance(method,ast.FunctionDef) or not method.name.startswith('test_'): continue
                snippet=ast.get_source_segment(source,method)
                tests.append(dict(test_id=path.stem+'.'+cls.name+'.'+method.name,
                    path=path.relative_to(ROOT).as_posix(),line=method.lineno,
                    provenance='repository-defined unit/regression/verification fixture; not an external benchmark',
                    definition=snippet,sha256=sha(path),
                    random_seed_expressions=json.dumps([ast.unparse(n) for n in ast.walk(method) if isinstance(n,ast.Call) and ('Random' in ast.unparse(n.func) or 'seed'==ast.unparse(n.func))]),
                    referenced_files=json.dumps(sorted({n.value for n in ast.walk(method) if isinstance(n,ast.Constant) and isinstance(n.value,str) and ('.asm' in n.value or '.json' in n.value)}))))
    assert len(tests)==102
    dump_csv(OUT/'test_provenance.csv',tests)
    audit_info=dict(checks=dict(checks), source_mismatches=[h for h in hashes if not h['matches']],
                    tests_inventory_count=len(tests),no_benchmark_policy_or_oracle_reruns=True)
    (OUT/'verification.json').write_text(json.dumps(audit_info,indent=2)+'\n')
    return manifests,tables,inventory,problems,tests,audit_info


def analyze(tables):
    rows=tables['diagnostic']; baseline={(r['workload'],r['k']):r for r in rows if r['algorithm']=='greedy'}
    aggregate=[]; pairs=[]
    for r in rows:
        b=baseline[r['workload'],r['k']]
        da=f(r,'allocation_atu')-f(b,'allocation_atu'); saving=f(b,'ecu')-f(r,'ecu')
        if r['algorithm']=='greedy': continue
        threshold=max(0,math.ceil(da/saving)) if saving>0 else (0 if da<=0 and saving==0 else None)
        strict=max(0,math.floor(da/saving)+1) if saving>0 else (0 if da<0 and saving==0 else None)
        if saving>0 and da<=0: status='dominates_without_positive_threshold'
        elif saving>0: status='positive_threshold'
        else: status='no_execution_cost_advantage'
        assert r['search_payback_status']==status
        if threshold is not None: close(threshold,r['search_break_even_runs'])
        close(da,r['allocation_delta_atu']); close(-saving,r['execution_delta_atu'])
        if saving>0: close(strict,r['strictly_better_from'])
        pairs.append(dict(workload=r['workload'],k=int(r['k']),algorithm=r['algorithm'],
            ecu_delta=-saving,saving_percent=100*saving/f(b,'ecu') if f(b,'ecu')>0 else None,
            allocation_delta=da,awu_ratio=f(r,'awu')/f(b,'awu'),break_even_no_worse=threshold,
            strictly_better_from=strict,status=status))
    for a in ALGS:
        rr=[r for r in rows if r['algorithm']==a]; pp=[p for p in pairs if p['algorithm']==a]
        costs=[f(r,'ecu') for r in rr]; gaps=[f(r,'absolute_ecu_gap') for r in rr]
        relative=[f(r,'relative_ecu_gap') for r in rr if r['relative_ecu_gap']]
        agg=dict(algorithm=a,cases=len(rr),optimal=sum(g==0 for g in gaps),optimal_percent=100*sum(g==0 for g in gaps)/len(rr),
            mean_ecu=st.mean(costs),sum_ecu=sum(costs),mean_spill_count=st.mean(int(r['spill_count']) for r in rr),
            sum_spill_count=sum(int(r['spill_count']) for r in rr),mean_awu=st.mean(f(r,'awu') for r in rr),
            mean_allocation_atu=st.mean(f(r,'allocation_atu') for r in rr),gap_stats=stats(gaps),
            gap_zero=sum(g==0 for g in gaps),gap_0_5=sum(0<g<=5 for g in gaps),gap_5_20=sum(5<g<=20 for g in gaps),gap_over20=sum(g>20 for g in gaps),
            relative_gap_defined=len(relative),relative_gap_mean=st.mean(relative) if relative else None,
            budget_runs=sum(int(r['budget_exhaustions'])>0 for r in rr),fallbacks=sum(int(r['fallback_decisions']) for r in rr),
            nodes=sum(int(r['speculative_nodes']) for r in rr),qexp=sum(int(r['quiescence_expansions']) for r in rr),
            totals={str(n):st.mean(f(r,f'total_atu_r{n}') for r in rr) for n in RUNS},
            total_wins={str(n):sum(f(r,f'total_atu_r{n}')<f(baseline[r['workload'],r['k']],f'total_atu_r{n}') for r in rr) for n in RUNS})
        if pp:
            thresholds=[p['break_even_no_worse'] for p in pp if p['break_even_no_worse'] is not None]
            agg.update(better=sum(p['ecu_delta']<0 for p in pp),tie=sum(p['ecu_delta']==0 for p in pp),worse=sum(p['ecu_delta']>0 for p in pp),
                delta_stats=stats(p['ecu_delta'] for p in pp),mean_paired_work_ratio=st.mean(p['awu_ratio'] for p in pp),
                savings_percent_mean=st.mean(p['saving_percent'] for p in pp if p['saving_percent'] is not None),
                savings_percent_n=sum(p['saving_percent'] is not None for p in pp),break_even_stats=stats(thresholds) if thresholds else None,
                never_preferable=sum(p['break_even_no_worse'] is None for p in pp))
        aggregate.append(agg)
    groups=[]
    for dimension in ('family','virtual_registers','k','frequency_category','distribution'):
        for value in sorted({r[dimension] for r in rows},key=lambda v:int(v) if v.isdecimal() else v):
            for a in ALGS:
                rr=[r for r in rows if r[dimension]==value and r['algorithm']==a]
                groups.append(dict(dimension=dimension,value=value,algorithm=a,n=len(rr),
                    mean_ecu=st.mean(f(r,'ecu') for r in rr),mean_awu=st.mean(f(r,'awu') for r in rr),
                    mean_gap=st.mean(f(r,'absolute_ecu_gap') for r in rr),optimal=sum(f(r,'absolute_ecu_gap')==0 for r in rr)))
    case_specs=[('A','independent_cliques_n6_s1907337_uniform_uniform',2),
                ('B','independent_cliques_n6_s1907337_uniform_nonuniform',2),
                ('C','eviction_chains_n32_s1912363_moderate_uniform',4),
                ('D','eviction_chains_n6_s1912337_skewed_uniform',2)]
    cases=[dict(letter=l,workload=w,k=k,rows=[r for r in rows if r['workload']==w and int(r['k'])==k]) for l,w,k in case_specs]
    data=dict(aggregate=aggregate,groups=groups,pairs=pairs,cases=cases)
    (OUT/'analysis.json').write_text(json.dumps(data,indent=2)+'\n')
    dump_csv(OUT/'paired_comparisons.csv',pairs); dump_csv(OUT/'grouped_results.csv',groups)
    return data


def figures(tables,data,problems):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    import numpy as np
    plt.rcParams.update({'font.family':'DejaVu Sans','font.size':9,'axes.spines.top':False,
        'axes.spines.right':False,'axes.labelcolor':'#243448','text.color':'#243448',
        'axes.titleweight':'bold','figure.dpi':140,'savefig.dpi':220})
    directory=OUT/'figures'; directory.mkdir(exist_ok=True)
    def save(name,fig):
        fig.savefig(directory/(name+'.png'),bbox_inches='tight',facecolor='white')
        fig.savefig(directory/(name+'.pdf'),bbox_inches='tight',facecolor='white',
                    metadata={'CreationDate':None,'ModDate':None})
        plt.close(fig)
    rows=tables['diagnostic']; ag=data['aggregate']
    fig,ax=plt.subplots(figsize=(8,3.1)); ax.bar(LABELS,[a['optimal_percent'] for a in ag],color=COLORS)
    for i,a in enumerate(ag): ax.text(i,a['optimal_percent']+1,f"{a['optimal']}/87",ha='center',fontsize=9)
    ax.set(ylim=(0,100),ylabel='Cases at proven optimum (%)',title='Diagnostic suite: exact-optimum attainment'); save('optimality',fig)
    fig,(ax,bx)=plt.subplots(1,2,figsize=(9,3.4))
    for a,c in zip(ALGS,COLORS):
        v=sorted(f(r,'absolute_ecu_gap') for r in rows if r['algorithm']==a)
        ax.step(v,np.arange(1,len(v)+1)/len(v),where='post',label=LABELS[ALGS.index(a)],color=c)
    ax.set(xlabel='Absolute optimality gap (ECU)',ylabel='Fraction of cases',title='Empirical cumulative gap distribution');ax.legend(fontsize=7)
    vals=[[p['ecu_delta'] for p in data['pairs'] if p['algorithm']==a] for a in ALGS[1:]]
    bx.boxplot(vals,tick_labels=['All/s','All/m','Conflict/s','Conflict/m'],whis=(0,100),showfliers=False)
    bx.axhline(0,color='#888',linewidth=.8);bx.set(ylabel='Search ECU - Greedy ECU',title='Paired quality differences (lower is better)')
    save('gaps_differences',fig)
    fig,(ax,bx)=plt.subplots(1,2,figsize=(9,3.4))
    ax.boxplot([[f(r,'awu') for r in rows if r['algorithm']==a] for a in ALGS],tick_labels=['G','All/s','All/m','C/s','C/m'],whis=(0,100),showfliers=False)
    ax.set(yscale='log',ylabel='Allocator work (AWU; logarithmic)',title='Work across matched cases')
    for a,c in zip(ALGS,COLORS):
        rr=[r for r in rows if r['algorithm']==a]
        bx.scatter([f(r,'awu') for r in rr],[f(r,'absolute_ecu_gap') for r in rr],label=LABELS[ALGS.index(a)],color=c,s=15,alpha=.6)
    bx.set(xscale='log',xlabel='Allocator work (AWU; logarithmic)',ylabel='Gap to optimum (ECU)',title='Quality versus effort'); bx.legend(fontsize=6)
    save('effort',fig)
    fig,(ax,bx)=plt.subplots(1,2,figsize=(9,3.4))
    for a,c in zip(ag,COLORS):
        ax.plot(RUNS,[a['totals'][str(n)] for n in RUNS],marker='o',label=LABELS[ALGS.index(a['algorithm'])],color=c)
        if a['algorithm']!='greedy': bx.plot(RUNS,[a['total_wins'][str(n)] for n in RUNS],marker='o',color=c)
    ax.set(xscale='log',yscale='log',xlabel='Program invocations R',ylabel='Mean total modeled cost (ATU)',title='Allocation + R x execution overhead');ax.legend(fontsize=6)
    bx.set(xscale='log',xlabel='Program invocations R',ylabel='Cases with strictly lower total ATU',title='Paired wins versus Greedy',ylim=(-1,87))
    save('amortization',fig)
    families=list(dict.fromkeys(r['family'] for r in rows))
    fig,ax=plt.subplots(figsize=(9,3.7)); x=np.arange(len(families))
    for i,(a,c) in enumerate(zip(ALGS,COLORS)):
        ax.bar(x+(i-2)*.15,[next(g['mean_gap'] for g in data['groups'] if g['dimension']=='family' and g['value']==v and g['algorithm']==a) for v in families],width=.15,color=c,label=LABELS[i])
    ax.set_xticks(x, [s.replace('_','\n') for s in families]);ax.set(ylabel='Mean gap to optimum (ECU)',title='Family-level quality (equal case weighting)');ax.legend(fontsize=7,ncol=3)
    save('families',fig)
    sums=read_csv(ROOT/'benchmark_results/diagnostic/sum_max.csv')
    fig,(ax,bx)=plt.subplots(1,2,figsize=(9,3.1))
    for t,c in [('all_decisions',COLORS[1]),('conflict_triggered',COLORS[3])]:
        rr=[r for r in sums if r['trigger']==t];ax.scatter([f(r,'sum_ecu') for r in rr],[f(r,'max_ecu') for r in rr],label=t,color=c,s=20,alpha=.6)
    lim=max(f(r,'sum_ecu') for r in sums);ax.plot([0,lim],[0,lim],'--',color='#888');ax.set(xlabel='Sum ECU',ylabel='Max ECU',title='174 paired evaluator comparisons');ax.legend(fontsize=7)
    bx.bar(LABELS[1:],[a['budget_runs'] for a in ag[1:]],color=COLORS[1:]);bx.set(ylabel='Budget-limited runs (of 87)',title='Limits affect interpretation');bx.tick_params(axis='x',labelsize=7)
    save('sum_budget',fig)
    counters=Counter()
    for r in rows:
        if r['algorithm']!='greedy': counters.update(json.loads(r['work_awu']))
    fig,ax=plt.subplots(figsize=(9,3.2)); top=counters.most_common(8)[::-1]
    ax.barh([p[0] for p in top],[p[1]/sum(counters.values())*100 for p in top],color='#2673b8');ax.set(xlabel='Share of all search-allocator AWU (%)',title='Largest charged primitives (including discarded branches)')
    save('work',fig)
    calibration=tables['calibration'];fig,ax=plt.subplots(figsize=(8,3.3))
    for family,color in [('staggered','#2673b8'),('nested','#c16a28')]:
        for k,style in [('2','-'),('8','--')]:
            rr=[r for r in calibration if f'calibration_{family}_' in r['workload'] and r['k']==k]
            rr.sort(key=lambda r:problems['diagnostic',r['workload']][0]['intended_registers'])
            ax.plot([problems['diagnostic',r['workload']][0]['intended_registers'] for r in rr],[f(r,'work_total') for r in rr],style,marker='o',color=color,label=f'{family}, K={k}')
    ax.axhline(1e6,color='#888',linestyle=':',label='work cap');ax.set(xscale='log',yscale='log',xlabel='Virtual registers (log scale)',ylabel='Oracle diagnostic operations (log scale)',title='Completed oracle calibration; no allocator-AWU equivalence');ax.legend(fontsize=7)
    save('calibration',fig)
    for case in data['cases']:
        w,prog,live,graph,intervals,penalties=problems['diagnostic',case['workload']]
        order=sorted(intervals,key=lambda r:intervals[r])
        if len(order)>16:
            fig,axes=plt.subplots(1,2,figsize=(8.6,3.2),sharex=True)
            cut=(len(order)+1)//2
            panels=[order[:cut],order[cut:]]
            fig.suptitle(f"Case {case['letter']}: actual live ranges; K={case['k']}; shared event scale",fontsize=10,fontweight='bold')
        else:
            fig,ax=plt.subplots(figsize=(8.6,2.1)); axes=[ax];panels=[order]
            ax.set_title(f"Case {case['letter']}: actual live ranges; K={case['k']}")
        for ax,regs in zip(axes,panels):
            for i,r in enumerate(regs):
                a,b=intervals[r];ax.broken_barh([(a,b-a)],(i-.34,.68),facecolors='#2673b8')
            ax.set_yticks(range(len(regs)),regs,fontsize=8)
            ax.set_xlabel('Read/write event coordinate' if len(order)>16 else 'Read/write event coordinate (read=2i; write=2i+1)')
            ax.invert_yaxis()
        save('case_'+case['letter'],fig)


def pdf_report(manifests,tables,inventory,problems,tests,verification,data,evidence):
    from interval_model import peak_register_pressure
    from reportlab.platypus import (SimpleDocTemplate, Paragraph, Spacer, Table,
        TableStyle, Image, PageBreak, Preformatted, KeepTogether)
    from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
    from reportlab.lib import colors
    from reportlab.lib.enums import TA_LEFT
    from reportlab.pdfgen.canvas import Canvas
    from reportlab.lib.utils import ImageReader
    W=516
    styles=getSampleStyleSheet()
    styles.add(ParagraphStyle(name='BodyReport',fontName='Helvetica',fontSize=9.2,leading=13,spaceAfter=8,textColor=colors.HexColor('#26374a')))
    styles.add(ParagraphStyle(name='SmallReport',parent=styles['BodyReport'],fontSize=7.5,leading=10,spaceAfter=5))
    styles.add(ParagraphStyle(name='CellReport',parent=styles['SmallReport'],fontSize=7,leading=9,spaceAfter=0,wordWrap='CJK'))
    styles.add(ParagraphStyle(name='CodeReport',fontName='Courier',fontSize=7.3,leading=9,spaceAfter=8))
    styles['Title'].fontName='Helvetica-Bold';styles['Title'].fontSize=30;styles['Title'].leading=35
    for name in ['Heading1','Heading2','Heading3']:
        styles[name].textColor=colors.HexColor('#174b70')
    styles['Heading1'].fontSize=19;styles['Heading1'].leading=23;styles['Heading1'].spaceAfter=14
    story=[]; section=0
    def para(text,small=False):
        story.append(Paragraph(text,styles['SmallReport' if small else 'BodyReport']))
    def title(text):
        nonlocal section
        if story: story.append(PageBreak())
        section+=1
        story.append(Paragraph(f'{section:02d} / {text}',styles['Heading1']))
    def sub(text): story.append(Paragraph(text,styles['Heading2']))
    def table(headers,records,widths=None,size=7):
        rows=[[Paragraph(escape(str(c)),styles['CellReport']) for c in headers]]
        rows += [[Paragraph(escape(str(c)),styles['CellReport']) for c in rr] for rr in records]
        t=Table(rows,colWidths=widths or [W/len(headers)]*len(headers),repeatRows=1,hAlign='LEFT')
        t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#e5eef4')),
            ('VALIGN',(0,0),(-1,-1),'TOP'),('TOPPADDING',(0,0),(-1,-1),6),
            ('BOTTOMPADDING',(0,0),(-1,-1),6),('LEFTPADDING',(0,0),(-1,-1),5),
            ('RIGHTPADDING',(0,0),(-1,-1),5),('LINEBELOW',(0,0),(-1,0),.7,colors.HexColor('#9db3c5')),
            ('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,colors.HexColor('#f5f7fa')])]))
        story.append(t);story.append(Spacer(1,8))
    def fig(name,caption,maxheight=245):
        p=OUT/'figures'/(name+'.png');iw,ih=ImageReader(str(p)).getSize()
        width=min(W,maxheight*iw/ih);height=width*ih/iw
        story.append(Image(str(p),width=width,height=height,hAlign='CENTER'))
        para(caption,True)
    def code(text): story.append(Preformatted(text,styles['CodeReport']))
    ag=data['aggregate']; rows=tables['diagnostic']; b=ag[0]
    def source(text='diagnostic/results.csv; report/analysis.json'):
        refs=[('benchmark_results/'+p.strip() if not p.strip().startswith('../') else p.strip()[3:]) for p in text.split(';')]
        para('Evidence: '+escape('; '.join(refs))+'.',True)
    story.append(Spacer(1,58))
    story.append(Paragraph('Register Allocation<br/>Evaluation Report',styles['Title']))
    story.append(Spacer(1,20))
    para('<b>LLVM-inspired Greedy and four chess-inspired bounded-lookahead variants</b>')
    para('A reproducible evaluation of allocation quality, modeled computational effort, and amortized execution overhead in a shared Python simulator.')
    story.append(Spacer(1,28))
    table(['Evidence set','Scope'],[
        ('Primary experiment','43 diagnostic program/profile definitions; 87 workload/K cases; 435 policy evaluations.'),
        ('Control experiment','13 earlier program/profile definitions; 37 workload/K cases; 925 evaluations including one-factor ablations.'),
        ('Oracle reference','87 interval-flow certificates, 73 completed independent exhaustive cross-checks, and 12 calibration solves.'),
        ('Implementation verification',f"{evidence['tests_run']} tests passed; recorded separately from analytical performance."),
        ('Source revision',evidence['git_head']),
        ('Report date','2026-11-20; saved experiments do not record a benchmark execution timestamp.')],[120,396])
    para('<b>All performance costs are hypothetical analytical quantities.</b> ATU is not measured CPU time or measured cycles. No real compiler benchmark corpus is present in these experiments.')
    para('The report generator rechecks saved assignments, traces, work ledgers, costs, witnesses and paired exports. No allocator, oracle, workload definition, heuristic, or timing coefficient was changed. Benchmark suites were not rerun.')
    para('Reading guide: sections 1-7 establish evidence and methods; sections 8-16 analyze quality, effort and controls; sections 17-18 cover oracle validation; sections 19-23 show actual programs and traces; sections 24-30 give limitations, conclusions, reproduction and appendices.',True)

    title('Executive summary')
    para(f"<b>Lookahead improves modeled spill quality on some diagnostic cases, but the additional allocation effort is substantial.</b> Greedy reaches the proven optimum in {b['optimal']}/87 cases ({b['optimal_percent']:.1f}%). All/sum reaches it in {ag[1]['optimal']}/87 ({ag[1]['optimal_percent']:.1f}%). These are deterministic suite coverage rates, not estimates of real compiler performance.")
    table(['Policy','Optimal / 87','Better / tie / worse','Mean ECU','Mean AWU'],[
        (LABELS[i],str(a['optimal']),'-' if i==0 else f"{a['better']} / {a['tie']} / {a['worse']}",num(a['mean_ecu']),num(a['mean_awu'],1)) for i,a in enumerate(ag)],[110,70,116,92,128])
    para(f"All/sum saves {b['sum_ecu']-ag[1]['sum_ecu']:.0f} ECU in the sum of one invocation per case ({100*(b['sum_ecu']-ag[1]['sum_ecu'])/b['sum_ecu']:.1f}% of the corresponding Greedy total). Its ratio of mean allocation work to Greedy is {ag[1]['mean_awu']/b['mean_awu']:.1f}x. Conflict/sum uses {100*(1-ag[3]['mean_awu']/ag[1]['mean_awu']):.1f}% less mean work than All/sum, but has fewer optimal outcomes.")
    para('No search variant wins total modeled ATU against Greedy at R=1 or R=100 on any diagnostic case. At R=10,000, strict paired wins range from 16 to 18 of 87. A useful execution saving can therefore justify search for individual repeated workloads; it does not establish a suite-wide advantage at these invocation counts.')
    para('The earlier synthetic suite contains simpler disjoint clique structures. Its synthetic cases show no execution-cost improvement for any recorded primary or ablation setting. The diagnostic suite adds overlapping/nested structures and differentiated frequency costs; the results of the two suites should not be pooled as if drawn from one population.')
    para('All 435 diagnostic and 925 control results pass allocation and analytical-cost verification. All diagnostic cases have interval-flow proofs; incomplete exhaustive checks on 14 cases indicate a verification budget limit, not a failed certificate. Search budgets bind on 102 diagnostic policy runs.')
    source()

    title('Evidence integrity and scope')
    table(['Verification','Result'],[
        ('Completeness','Every manifest workload/K/policy/setting combination is present exactly once; run IDs are contiguous.'),
        ('Programs','All saved workload .asm files equal the corresponding frozen assembly strings; frequency lengths and graph/interval equality validate.'),
        ('Allocations and traces','All final colorings legal; trace replay reconstructs final assignments. Recorded evictions satisfy combined density eligibility and the cap.'),
        ('Cost accounting','Per-operation quantities, AWU, ATU, spill penalties and all four invocation totals reconcile with saved ledgers.'),
        ('Oracle evidence','186 saved witnesses checked: 174 policy-case solver rows plus 12 calibration rows. Completed reference objectives agree exactly with flow.'),
        ('Paired exports','sum_max.csv and control ablations.csv recomputed from saved rows and checked field by field.'),
        ('Implementation state','All diagnostic recorded source hashes match current code; algorithm and cost-model hashes also match the older control manifest.')],[125,391])
    para('One historical source mismatch exists: benchmark.py differs from the earlier control manifest. The current file imports the refined pressure helper from interval_model.py; the old manifest has no interval_model.py entry. Exact historical source text is not embedded in that manifest, so this report does not claim a byte-identical replay of the old benchmark driver. Saved control inputs and outputs remain authoritative; current pressure metadata agrees for every saved control workload.')
    para('No missing/inconsistent result required a benchmark rerun. The verification here does not independently rerun either exact solver or reproduce the internal beam search. It validates saved proof status, objective/witness consistency and independently completed exhaustive cross-checks. Source-level and automated-test evidence support the solver implementation.')
    source('report/verification.json; report/source_hashes.csv; report/test_results.txt')

    title('Simulator architecture and instruction model')
    table(['Stage','Repository source / behavior'],[
        ('Frontend','parser.py:parse_assembly and instruction.py:Instruction. INPUT, MOV, ADD, SUB, MUL, OUTPUT; no constants, branches, calls or memory instructions.'),
        ('Liveness','liveness.py:analyze_liveness. One straight-line block, single definition per virtual register, definitions precede uses; backward live sets and whole live ranges.'),
        ('Interference','interference.py:build_interference_graph. Read/live cliques plus destination against LIVE_OUT; dead writes also occupy a physical register.'),
        ('Allocation','allocator.py:greedy_allocate and search_allocator.py:search_allocate return assignments, spills, committed traces, metrics and shared work counts.'),
        ('Scoring','cost_model.py computes modeled final spill operations; timing_model.py maps operation quantities to the selected hypothetical profile.'),
        ('Evaluation','benchmark.py and diagnostic_benchmark.py freeze inputs/settings and export results; optimality_oracle.py supplies independent diagnostic references.')],[100,416])
    para('These are syntactically valid synthetic assembly-like programs for this simulator. The tool does not execute their arithmetic, emit a machine-code program, rewrite spilled operands, or implement an ABI. Physical registers are homogeneous interchangeable locations; a spilled range can be consumed through a modeled reload even when scratch-register requirements would matter in a real backend.')
    sub('Read/write event geometry')
    para('At instruction index i, reads occur at 2i and the destination write at 2i+1. A used value has half-open interval [2*definition+1, 2*last_use+1). A dead definition occupies [write, write+1). A dying source can share a register with that instruction\'s destination. Peak pressure is max(|LIVE_IN|, |LIVE_OUT union DEF|), evaluated over instructions. This geometry is checked against every interference edge before interval-flow solving.')
    para('The refined event intervals are diagnostic/oracle metadata. Greedy scheduling and density still use the original inclusive instruction-index span, preserving the baseline behavior.')

    title('Where the programs came from')
    para('There are no verified external benchmark imports in these evidence sets. The programs were authored or generated inside the repository. RL4ReAl and LLVM motivate the research direction; they are not the provenance of these inputs.')
    table(['Input source','Exact generating location','Saved instructions'],[
        ('Repository regression','program.asm; copied by generate_suite / generate_diagnostics','benchmark_results/{default,diagnostic}/workloads/regression_five_registers.asm and each manifest workloads[0].assembly'),
        ('Earlier synthetic controls','benchmark_workloads.py:synthetic_program; generate_suite','benchmark_results/default/workloads/*.asm and default/experiment.json workloads[].assembly'),
        ('Diagnostic families','diagnostic_workloads.py:_region; make_workload; generate_diagnostics','benchmark_results/diagnostic/workloads/*.asm and diagnostic/experiment.json workloads[].assembly'),
        ('Oracle calibration','diagnostic_benchmark.py:new_experiment calls diagnostic_workloads.py:make_workload','diagnostic/workloads/calibration_*.asm and diagnostic/experiment.json calibration_workloads[].assembly'),
        ('Unit/regression fixtures','tests/test_*.py methods, inline Instruction objects, strings, manual graphs and temporary files','Exact test method source and line in report/test_provenance.csv. Temporary test programs are not persistent benchmark .asm files.')],[100,185,231])
    counts=Counter(r['suite'] for r in inventory)
    unique=len({r['assembly_sha256'] for r in inventory})
    para(f"The inventory contains {len(inventory)} suite-specific program/profile definitions: {counts['diagnostic']} diagnostic entries (including six calibration definitions) and {counts['default']} controls. They contain {unique} distinct saved assembly strings; uniform/nonuniform annotations reuse instruction sequences, and the sample is shared between suites. They are not {len(inventory)} independent application programs.")
    para('All actual paths are included in the complete companion workload_inventory.csv. It records each identifier, seed, generator, manifest index, .asm path, instruction/register counts, tested K, density, event pressure, graph features, full frequency vector and spill-penalty range.')

    title('Workload design and coverage')
    table(['Family','Construction and verified structure','Sizes; tested K'],[
        ('independent_cliques','Groups of at most three INPUTs followed by reverse OUTPUTs; disjoint clique components.','6: K2,3; 12: K2,4; 32: K4,8'),
        ('staggered','Sliding active window, partial overlaps and shared intervals; non-cluster graph.','6,12,32; same K schedule'),
        ('nested','Long-lived anchor values enclosing shorter leaves; proper containment, non-cluster graph.','6,12,32; same K schedule'),
        ('shared_peaks','Persistent anchors span successive groups, yielding intersecting maximal cliques.','6,12,32; same K schedule'),
        ('skewed_short_long','Long inexpensive anchors and short repeatedly consumed hot leaves; higher leaf penalties validated.','6,12,32; same K schedule'),
        ('eviction_chains','MOV/arithmetic value production while oldest active values are consumed; partial/shared overlaps. Name denotes an opportunity, not guaranteed evictions.','6,12,32; same K schedule'),
        ('mixed','Two anchors span staggered, nested, shared-peak and arithmetic subregions; connected nested/non-cluster structure.','12: K2,4; 32,64: K4,8'),
        ('regression','Manual six-instruction, five-register program.asm.','5: K1,2,3')],[104,290,122])
    para('Diagnostic seeds are 1907331 + 1000*family_index + N. Each family/size has a uniform and a nonuniform profile. Use-count labels rotate by family/size: uniform adds no extra reads, moderate adds 0/1/2 reads, skewed adds eight reads to one seeded value. Those labels do not imply equal measured penalties: opcode structure and frequency annotations also contribute.')
    para('Nonuniform OUTPUT frequencies are 12 on short-hot leaves, otherwise 8 on a selected quarter of names and 1 on others; selected arithmetic/MOV instructions have frequency 3. These are expected execution annotations, not coherent paths through a CFG. There is no simulated loop or flow-conservation constraint.')
    para('Controls use sizes 6/12 with low/medium/high clique group sizes 2, max(3,N/2), or N. They vary output-use counts 1, 1-3, or one value with 12 uses; nonuniform outputs have frequency 10. The optional larger control suite is defined in code but has no completed outputs analyzed here.')

    title('Greedy and bounded-search policies')
    para('<b>Common schedule and constraints.</b> A value whose inclusive instruction span exceeds 2K is promoted and ordered longest first; ordinary values use definition order. Register identifier breaks ties. Greedy probes R0 upward; when blocked, it may evict all conflicting occupants of one register only if incoming density is strictly greater than their combined density, and each victim has fewer than two evictions. Evicted values re-enter the original priority queue; final spills are permanent.')
    para('<b>Density is not execution cost.</b> Density(v) = (1 + number of distinct consuming instructions) / inclusive instruction span. Greedy does not use frequency-aware ECU. Search shares its scheduling and eviction eligibility but may choose any free assignment, an eligible eviction transaction, or a voluntary whole-range spill.')
    table(['Search parameter','Recorded diagnostic setting'],[
        ('Trigger','all_decisions searches on every attempt including retries; conflict_triggered first uses a free register when available.'),
        ('Depth / retained width / quiescence','2 / 3 / 2. One ply is a complete assignment, spill or eviction-and-assignment transaction.'),
        ('Budgets','100,000 speculative AWU globally; 10,000 per decision. Mandatory setup, trigger/entry checks, commit/fallback work remain charged outside the abortable budget.'),
        ('Beam and ordering','Deterministic single-agent beam; protection versus displacement cost ordering. Only globally unused physical registers are merged by symmetry.'),
        ('Quiescence','Extends an unresolved eviction/reassignment chain only when the next scheduled value is a victim; cannot skip ordinary scheduled values.'),
        ('Fallback','Budget exhaustion abandons that speculative decision and applies a legal deterministic Greedy-style move to the committed state.')],[115,401])
    para('Independent copies contain assignments, pending queue, attempt/eviction history and victim obligations. Private interrupted children are discarded, never evaluated as partial transactions. Only the selected first transaction is committed; later lookahead must be searched again at the next allocation attempt. This is neither adversarial minimax nor a full-allocation rollout evaluator.')
    source('diagnostic/experiment.json; ../search_allocator.py; ../allocator.py')

    title('Evaluation and analytical units')
    para('<b>Execution penalty.</b> C(v) = store_cost * frequency(definition(v)) + reload_cost * sum(frequency(i) for distinct consuming instruction i). Finally spilled definitions each incur one modeled store; every distinct consuming instruction incurs one reload for that value. Repeated operands are deduplicated. Temporary evictions/retries have no direct ECU, and original MOV instructions are not added again as allocation moves.')
    para('<b>Static evaluation.</b> For each pending value, risk is zero if it has a free legal location; otherwise it is the minimum eligible displacement estimate capped by its own C(v). Displacement sums penalties of victims lacking an immediate free alternative after the tentative action. No eligible action gives risk C(v). E_sum = committed spill cost + sum(pending risks); E_max substitutes max, with empty max zero. A displaced victim is not also an extra committed penalty. Terminal scores equal final modeled spill cost. Correlated risks are heuristic estimates, not probabilities or safe lower bounds.')
    table(['Quantity','Definition and interpretation'],[
        ('ECU','Execution cost units: final expected spill/reload/move overhead at the shared unit execution-cost table. Original instruction cost is separate and unspecified here.'),
        ('AWU','Allocator work units: charged primitive quantities, including failed inspections, state copying, ordering, evaluation, discarded branches and fallback.'),
        ('ATU','Analytical time units: operation counts rescored with the saved baseline profile. For this unit profile, allocation ATU = AWU and execution-overhead ATU = ECU; no empirical time calibration is implied.'),
        ('Search node / quiescence expansion','A completed speculative transaction / an expanded pending victim-chain position. Quiescence events are informational because the charged expansion/components already include their work.'),
        ('Optimality gap','Absolute = ECU - proven optimum. Relative = gap / optimum when optimum > 0. At zero optimum, a positive gap has undefined relative gap; zero/zero is reported as zero by convention.'),
        ('Budget fallback','A legal bounded-search outcome, not an allocation failure. Speculative work is retained in the monotonic ledger even if the branch or whole decision is discarded.')],[105,411])
    para('Heap operations use 1+ceil(log2(size)); sorts use n*ceil(log2(n)). Queue initialization is one linear heap-build item charge, not repeated pushes. All charged primitive coefficients are one except clone entries at two; informational composites are zero. Full coefficient inventory appears in the appendix. Trace formatting, Python counter bookkeeping, common parsing/liveness and oracle computation are excluded from policy AWU/ATU.')

    title('Allocation quality: exact-optimum attainment')
    fig('optimality','Figure 1. Saved diagnostic outcomes against the proven ECU optimum; each policy uses the same 87 cases.',210)
    table(['Policy','ECU total','Spills total','Mean spills','Mean gap','Median gap','Min gap','Max gap'],[
        (LABELS[i],num(a['sum_ecu']),num(a['sum_spill_count']),num(a['mean_spill_count']),num(a['gap_stats']['mean']),num(a['gap_stats']['median']),num(a['gap_stats']['minimum']),num(a['gap_stats']['maximum'])) for i,a in enumerate(ag)],[96,60,60,60,66,66,54,54])
    para('Totals sum one invocation of each case; they do not describe one combined program. Every mean weights workload/K/profile cases equally. Spill count alone is not the objective: All/sum has more spilled values in total than Greedy but lower total frequency-weighted penalty.')
    table(['Search policy','Mean paired ECU delta','Mean savings %','Cases with % defined','Total penalty saving %'],[
        (LABELS[i],num(a['delta_stats']['mean']),num(a['savings_percent_mean'])+'%',a['savings_percent_n'],num(100*(b['sum_ecu']-a['sum_ecu'])/b['sum_ecu'])+'%') for i,a in enumerate(ag) if i],[105,105,95,95,116])
    para('Percentage savings use (Greedy ECU - search ECU)/Greedy ECU only when Greedy ECU > 0. This includes ties and regressions. Mean percentages and percentage of summed ECU answer different weighting questions; both are descriptive, not population estimates.')
    source()

    title('Optimality gaps and paired differences')
    fig('gaps_differences','Figure 2. Gap ECDF and paired differences. Whiskers span observed extrema; no confidence interval is implied.',245)
    table(['Policy','0 gap','(0,5] ECU','(5,20] ECU','>20 ECU','Q1 / Q3'],[
        (LABELS[i],a['gap_zero'],a['gap_0_5'],a['gap_5_20'],a['gap_over20'],num(a['gap_stats']['q1'])+' / '+num(a['gap_stats']['q3'])) for i,a in enumerate(ag)],[110,70,85,85,70,96])
    table(['Policy','Mean relative gap','Defined / 87','Paired ECU delta min / median / max'],[
        (LABELS[i],num(100*a['relative_gap_mean'])+'%',a['relative_gap_defined'], '-' if i==0 else ' / '.join(num(a['delta_stats'][k]) for k in ('minimum','median','maximum'))) for i,a in enumerate(ag)],[110,110,90,206])
    para('The two undefined relative-gap cases for each policy have optimum zero and a positive spill penalty. Median absolute gaps are zero for all policies: central tendency alone hides the nonzero tail, whose maximum is 40 ECU. Quartiles use statistics.quantiles (exclusive convention); the companion JSON includes unrounded values.')
    source()

    title('Quality by workload family')
    fig('families','Figure 3. Means are computed within each family; regression has 3 cases and each synthetic family has 12.',245)
    families=list(dict.fromkeys(r['family'] for r in rows))
    table(['Family','Cases','Greedy gap','All/s gap','All/m gap','C/s gap','C/m gap'],[
        (family, next(g['n'] for g in data['groups'] if g['dimension']=='family' and g['value']==family),
         *[num(next(g['mean_gap'] for g in data['groups'] if g['dimension']=='family' and g['value']==family and g['algorithm']==a)) for a in ALGS]) for family in families],[112,44,72,72,72,72,72])
    para('All/sum eliminates mean gap on shared peaks and short-hot/long-cold families, while substantial gaps remain in staggered, nested and eviction-chain cases. Mixed programs show a small aggregate regression. Structural family names describe validated graph features, not guarantees of a specific decision opportunity or search benefit.')
    source('report/grouped_results.csv')

    title('Quality by size, K, frequency and penalty pattern')
    for dim,label in [('virtual_registers','Virtual registers'),('k','Physical registers K'),('frequency_category','Frequency category'),('distribution','Use-count distribution')]:
        sub(label)
        values=list(dict.fromkeys(g['value'] for g in data['groups'] if g['dimension']==dim))
        table(['Value','N cases','G ECU','All/s ECU','All/m ECU','C/s ECU','C/m ECU'],[
            (value,next(g['n'] for g in data['groups'] if g['dimension']==dim and g['value']==value),
             *[num(next(g['mean_ecu'] for g in data['groups'] if g['dimension']==dim and g['value']==value and g['algorithm']==a),2) for a in ALGS]) for value in values],[100,51,73,73,73,73,73])
    para('These are marginal descriptive summaries. Sizes, distributions and K are coupled by the fixed suite design; they are not independent controlled causal effects. All policies have identical ECU means on N=32/64 and K=4/8 in these recorded runs. Those ties do not prove optimality or sufficient search depth.',True)
    source('report/grouped_results.csv')

    title('Allocator overhead and quality-effort tradeoff')
    fig('effort','Figure 4. Each point is one policy/case; overlap is expected. Log scales expose the large work disparity.',245)
    table(['Policy','Mean AWU = alloc ATU','Ratio of mean AWU to G','Mean paired AWU ratio','Nodes / q expansions'],[
        (LABELS[i],num(a['mean_awu'],1),num(a['mean_awu']/b['mean_awu'],2)+'x','-' if i==0 else num(a['mean_paired_work_ratio'],2)+'x',f"{a['nodes']:,} / {a['qexp']:,}") for i,a in enumerate(ag)],[100,119,100,100,97])
    para('Ratio of means emphasizes cases with larger baseline work; mean paired ratio weights each case ratio equally. The difference between them is substantial and must not be hidden. Neither number measures Python speed or hardware latency. The reported work includes cost-aware penalty preparation for search, preordering neighbors and speculative copying, while common frontend preprocessing is excluded for all policies.')
    para('Conflict triggering reduces overhead by avoiding search at free decisions. It retains much of the execution-side benefit, but not every improvement achieved by all-decisions search. Fixed scheduling, density eligibility, finite beam width and bounded evaluation remain common constraints; this experiment does not isolate their individual causal contribution.')
    source()

    title('Amortized modeled totals and break-even')
    para('T_total(R) = allocation_ATU + R * execution_overhead_ATU. Original program cost is omitted because it is common and unspecified. ATU components can be combined only because this saved baseline profile explicitly prices both sides in the same analytical unit.')
    table(['Policy','R=1','R=100','R=1,000','R=10,000'],[
        (LABELS[i],*[num(a['totals'][str(n)],1) for n in RUNS]) for i,a in enumerate(ag)],[100,104,104,104,104])
    fig('amortization','Figure 5. Mean total ATU and strict paired wins. A count of wins is not a comparison of the magnitude of gains/losses.',210)
    table(['Policy','Strict wins at 1 / 100 / 1k / 10k','Finite break-even cases','No eventual advantage'],[
        (LABELS[i], ' / '.join(str(a['total_wins'][str(n)]) for n in RUNS),87-a['never_preferable'],a['never_preferable']) for i,a in enumerate(ag) if i],[105,185,113,113])
    para('For positive saving S = Greedy execution ATU - search execution ATU and added allocation cost D, first no-worse R is max(0,ceil(D/S)); first strictly better is max(0,floor(D/S)+1). Equality is not a strict win. All observed finite thresholds require positive R; no search result dominates at R=0. Runs with no execution saving and greater allocation cost never pay back under this profile.',True)

    title('Break-even detail and search-work drivers')
    table(['Policy','Break-even min / median / max','Mean threshold','Finite cases'],[
        (LABELS[i], ' / '.join(num(a['break_even_stats'][k]) for k in ('minimum','median','maximum')),num(a['break_even_stats']['mean'],1),a['better']) for i,a in enumerate(ag) if i],[110,206,100,100])
    para('Threshold distributions are conditional on execution savings; excluding nonpaying cases can make this table look more favorable than the full suite. At R=10,000 the mean totals still exceed Greedy for every search variant. The saved data support conditional benefits, not an unconditional overall advantage.')
    fig('work','Figure 6. Charged AWU summed across 348 diagnostic search evaluations; includes reused allocation primitives.',215)
    counters=Counter()
    for r in rows:
        if r['algorithm']!='greedy': counters.update(json.loads(r['work_awu']))
    para('The leading contributions are '+', '.join(f"{op}: {100*v/sum(counters.values()):.1f}%" for op,v in counters.most_common(3))+'. Neighbor inspection, copying and evaluation ordering are therefore the largest measured model-work targets for future diagnosis. No optimization was applied in this report.')
    para('Zero-priced counters (heap event totals, retries, eviction decisions, free-register probes and quiescence expansions) are informational composites; their component work is charged. They must not be added a second time. Speculative/committed event counters are separated, and work from unsuccessful/discarded speculation remains counted.')
    source('diagnostic/work_counters.csv; report/paired_comparisons.csv')

    title('Sum/max, triggers and budget limitations')
    sums=read_csv(ROOT/'benchmark_results/diagnostic/sum_max.csv')
    counts={key:sum(r[key]=='True' for r in sums) for key in ['decisions_differ','assignments_differ','spills_differ','execution_cost_differs','identical_allocations_different_work']}
    table(['174 sum/max pairs','Count'],[(k.replace('_',' '),v) for k,v in counts.items()],[400,116])
    fig('sum_budget','Figure 7. Diagonal points have identical ECU, potentially with different decisions or work; budget-limited outcomes remain valid.',220)
    table(['Policy','Budget-limited runs','Fallback events','Speculative nodes','Q expansions'],[
        (LABELS[i],a['budget_runs'],a['fallbacks'],num(a['nodes']),num(a['qexp'])) for i,a in enumerate(ag)],[108,102,102,102,102])
    para('Across trigger choices at fixed risk there are 174 paired cases; 13 have different ECU. Across sum/max at fixed trigger, nine have different ECU. The static evaluator unit test in tests/test_benchmark.py constructs risks (3,3) versus (0,5): sum scores 6 versus 5, max scores 3 versus 5. It is an intentional test fixture, not a benchmark chosen to favor a policy.')
    para('Budget limits apply to admitted speculative work, not all allocator setup/commit/fallback costs, so total AWU can exceed 100,000. Repeated later fallbacks after global exhaustion remain counted. Saved committed traces do not contain all beam scores or rejected alternatives; causal attribution of every outcome is unavailable.')

    title('Earlier controls and one-factor ablations')
    control=tables['default'];primary=[r for r in control if r['kind']=='synthetic' and r['setting'] in ('primary','reference')]
    para('The control evidence has 12 synthetic program/profile definitions and one sample regression, spanning 37 workload/K cases. Greedy runs once per case; each of four search policies runs six settings. The synthetic primary subset has 36 cases per policy. Its generators finish a clique group before starting the next, limiting graph-choice complexity.')
    table(['Policy','Synthetic mean ECU','Synthetic mean AWU'],[
        (LABELS[i],num(st.mean(f(r,'ecu') for r in primary if r['algorithm']==a)),num(st.mean(f(r,'awu') for r in primary if r['algorithm']==a),1)) for i,a in enumerate(ALGS)],[180,168,168])
    ab=read_csv(ROOT/'benchmark_results/default/ablations.csv')
    synthetic={w['name'] for w in manifests['default']['workloads'] if w['kind']=='synthetic'}
    table(['Factor / candidate','All/s AWU delta','All/m delta','C/s delta','C/m delta'],[
        (factor+'='+value,*[num(st.mean(f(r,'awu_delta') for r in ab if r['workload'] in synthetic and r['algorithm']==a and r['factor']==factor and r['value']==value),1) for a in ALGS[1:]])
        for factor,value in [('depth','1'),('depth','3'),('width','1'),('width','2'),('quiescence_depth','0')]],[132,96,96,96,96])
    para('Every synthetic ablation pair has ECU delta zero. Each factor has 36 matched cases per policy, all other settings held fixed. Depth/width/quiescence change modeled effort and budget behavior without improving spill cost on these controls. This is not a diagnostic-suite ablation: no such sweep was recorded for the newer families.')
    old_sums=read_csv(ROOT/'benchmark_results/default/sum_max.csv')
    pp=[r for r in old_sums if r['workload'] in synthetic and r['setting']=='primary']
    para(f"Among {len(pp)} primary synthetic sum/max pairs, {sum(r['decisions_differ']=='True' for r in pp)} have different decisions, {sum(r['spills_differ']=='True' for r in pp)} different spill sets and none different ECU. Example: medium_12_skewed_s8651_uniform, K=2, All/sum and All/max both cost 16 ECU but use 22,469 and 24,211 AWU. Across all 925 control runs, 174 are budget-limited and 2,102 fallbacks are recorded.")
    para('The saved controls have no exact-oracle output. Their simple structure and tied policy results are verified here; the report does not relabel old rows as certified optima or count them in diagnostic optimality rates. The sample regression remains Greedy 160 AWU / 3 ECU at K=2; search costs 2 ECU.')
    sub('Original repository regression program')
    code('\n'.join(line for line in (ROOT/'program.asm').read_text().splitlines() if line and not line.startswith('#')))
    para('Source: program.asm and both saved regression_five_registers.asm files. With uniform frequencies and K=2, Greedy spills v1; search spills v3. Diagnostic interval-flow proves 2 ECU optimum. The source revision and automated trace regression establish heuristic fidelity independently of optimality.',True)
    source('default/results.csv; default/ablations.csv; default/sum_max.csv')

    title('Independent optimality reference')
    para('The oracle solves a different question from heuristic fidelity: the minimum sum of final whole-range spill penalties over any legal allocation using K homogeneous physical registers. It is allowed to find allocations outside Greedy/search scheduling and density restrictions. It is a diagnostic bound and witness provider, not a sixth practical competitor.')
    sub('Time-expanded interval flow')
    para('After validating exact graph/interval equivalence, the solver compresses read/write endpoints into a timeline. Backbone edges carry capacity K at zero cost. Each value adds a unit-capacity shortcut from interval start to end with negative retained-value penalty. Sending K units of minimum-cost flow selects maximum-value intervals coverable by K nonoverlapping tracks. Unselected values spill. An independent start-order sweep colors the retained intervals and produces a legal witness.')
    para('Bellman-Ford successive shortest augmentations handle negative shortcut costs and residual reassignment edges. Fraction arithmetic exactly optimizes the supplied numeric values, including a float\'s binary representation; it does not make assumed execution prices empirically accurate. Generic exhaustive search independently enumerates color/spill assignments with unused-color symmetry and nonnegative accumulated-cost pruning.')
    table(['Diagnostic evidence','Count / status'],[
        ('Interval-flow policy-case solves','87 / 87 completed with certified optima and legal witnesses'),
        ('Independent exhaustive reference','73 / 87 completed and exactly agree with flow; 14 incomplete at the 50,000-work cap'),
        ('Calibration','12 / 12 completed with legal interval-flow witnesses; no exhaustive calibration run'),
        ('Unsupported / inconsistent oracle rows','None in recorded evidence'),
        ('Flow limits','1,000,000 diagnostic work; 20,000 timeline nodes; 100,000 residual edges; frontier 20,000')],[210,306])
    para('Unsupported geometry would not be certified by the interval solver. Incomplete solves retain only a completed legal incumbent and no optimum. Tests include manually supplied noninterval-compatible graphs, resource exhaustion, zero/fractional penalties, original sample across K and seeded small-instance flow/reference comparisons. A witness alone proves feasibility; optimality additionally depends on solver completion and implementation correctness.')
    source('diagnostic/oracles.csv; diagnostic/experiment.json; ../optimality_oracle.py; report/test_provenance.csv')

    title('Oracle calibration and empirical limits')
    fig('calibration','Figure 8. These are diagnostic operation counts, neither allocator AWU nor Python wall-clock time.',230)
    table(['Family / N','K=2 work','K=8 work','Network nodes','Residual edges'],[
        (family+' / '+str(n),*[num(int(next(r['work_total'] for r in tables['calibration'] if family in r['workload'] and '_n'+str(n)+'_' in r['workload'] and r['k']==str(k)))) for k in (2,8)],
         next(r['network_nodes'] for r in tables['calibration'] if family in r['workload'] and '_n'+str(n)+'_' in r['workload']),
         next(r['network_edges'] for r in tables['calibration'] if family in r['workload'] and '_n'+str(n)+'_' in r['workload'])) for family in ('staggered','nested') for n in (32,128,512)],[132,96,96,96,96])
    para('All six calibration definitions use moderate use-count distributions, uniform frequencies, seeds 1950000+N and K=2/8. Their saved .asm and manifest definitions are inventoried separately; no practical allocator was benchmarked on N=128/512 calibration inputs. Policy-case flow work peaks at '+num(max(int(r['work_total']) for r in tables['oracles'] if r['method']=='interval_flow'))+' diagnostic operations.')
    para('Nested cases consume much more solver work than staggered cases at the same N. Completing these N=512 inputs under the cap is an empirical scope observation, not a universal size guarantee. Bellman-Ford, validation, witness work and exact rational arithmetic can scale differently on other structures; the diagnostic meter excludes integer bit complexity and cannot be directly compared with policy AWU.')
    source('diagnostic/oracle_calibration.csv')

    case_titles={'A':'Greedy optimal; different equal-cost spill sets','B':'Search reaches the optimum on a hot/cold tradeoff',
                 'C':'Suboptimal despite a legal spill-free witness','D':'A search regression and sum/max disagreement'}
    for case in data['cases']:
        letter,wname,k=case['letter'],case['workload'],case['k'];rr=case['rows']
        w,program,live,graph,intervals,penalties=problems['diagnostic',wname]
        title('Case '+letter+': '+case_titles[letter])
        para('<b>'+wname+'</b>; K='+str(k)+'. Source: diagnostic_workloads.py:make_workload / _region; seed '+str(w['seed'])+'.',True)
        para('Actual program: benchmark_results/diagnostic/workloads/'+wname+'.asm; also diagnostic/experiment.json workloads[].assembly. '+str(len(program))+' instructions, '+str(len(graph))+' values, '+str(sum(map(len,graph.values()))//2)+' edges, peak pressure '+str(peak_register_pressure(live))+'.',True)
        lines=[l for l in w['assembly'].splitlines() if l and not l.startswith('#')]
        indices=list(range(len(lines))) if len(lines)<=20 else list(range(8))+list(range(len(lines)-4,len(lines)))
        split=(len(indices)+1)//2 if len(lines)<=20 else 8
        excerpt='\n'.join(f'{i:02d}  {lines[i]}' for i in indices[:split])
        right='\n'.join(f'{i:02d}  {lines[i]}' for i in indices[split:])
        if len(lines)>20: right='[excerpt; omitted middle]\n'+right
        t=Table([[Preformatted(excerpt,styles['CodeReport']),Preformatted(right,styles['CodeReport'])]],colWidths=[258,258])
        t.setStyle(TableStyle([('VALIGN',(0,0),(-1,-1),'TOP')]));story.append(t)
        fig('case_'+letter,'Figure '+str(8+ord(letter)-64)+'. Actual refined live-range geometry from the saved program; interval intersections define interference.',230 if letter=='C' else 160)
        table(['Policy','Spilled values','ECU','AWU = alloc ATU','Fallbacks'],[
            (LABELS[i],', '.join(json.loads(r['spilled_registers'])) or 'none',num(f(r,'ecu')),num(f(r,'awu')),r['fallback_decisions']) for i,r in enumerate(rr)],[95,190,45,105,81])
        para('Proven optimum: '+num(f(rr[0],'optimal_ecu'))+' ECU. Frequencies: '+(', '.join(str(x) for x in w['frequencies']) if len(program)<=20 else w['frequency_category']+'; full vector in the frozen manifest')+'.',True)
        if letter=='A':
            para('Each clique has three values and all penalties are 2 ECU, so at K=2 at least one value per clique spills. All policies attain 4 ECU with different equal-cost spill sets. Search uses extra effort with no execution saving. The traces show different committed choices; no deeper causal inference is needed.',True)
        elif letter=='B':
            para('This is the same instruction sequence as Case A with nonuniform annotations. Penalties: '+', '.join(v+'='+num(penalties[v]) for v in sorted(penalties))+'. Greedy has identical spills/work in both cases because its density is frequency-blind. Search preserves the expensive value and reaches 4 ECU, saving 7 ECU. First no-worse R: '+', '.join(LABELS[i]+'='+str(next(p['break_even_no_worse'] for p in data['pairs'] if p['workload']==wname and p['k']==k and p['algorithm']==r['algorithm'])) for i,r in enumerate(rr) if i)+'.',True)
        elif letter=='C':
            para('The flow witness retains all values at K=4, proving that register pressure alone does not require these spills. All policies nevertheless spill the same five values for 20 ECU. All-decisions variants record 24 budget fallbacks; conflict variants record none and still tie Greedy. Budgets therefore cannot be the sole explanation. Fixed schedule, restricted evictions, shallow horizon and static evaluation remain plausible interacting causes; saved traces do not isolate them.',True)
        else:
            para('Greedy and three search variants reach 6 ECU, the proven optimum. Conflict/sum spills three different values and costs 9 ECU without budget exhaustion; Conflict/max reaches 6 ECU. The failure is a committed bounded-search choice, not a fallback or an illegal coloring. Saved traces establish different actions but omit speculative scores, so they do not prove which beam/evaluation detail caused the regression.',True)

    title('Case evidence: decisions, eligibility and limits')
    for letter in ('B','C','D'):
        case=next(c for c in data['cases'] if c['letter']==letter)
        w,program,live,graph,intervals,penalties=problems['diagnostic',case['workload']]
        sub('Case '+letter+' committed trace evidence')
        chosen=case['rows'][0] if letter=='C' else case['rows'][3]
        trace=json.loads(chosen['decision_trace'])
        baseline_trace=json.loads(case['rows'][0]['decision_trace'])
        if letter!='C':
            diff=next((i for i,(x,y) in enumerate(zip(baseline_trace,trace)) if x!=y),0)
            snippets=[]
            for label,tr in [('Greedy',baseline_trace),('Conflict/sum',trace)]:
                snippets.append(label+': '+'; '.join(f"{s['action']} {s['register']} -> {s['physical_register']} victims={s['evicted']}" for s in tr[max(0,diff-1):diff+2]))
            for text in snippets: para(escape(text),True)
        else:
            state={};evictions=Counter();weights={r:(1+len(set(v.uses)))/(v.end-v.start+1) for r,v in live.intervals.items()}
            for step in trace:
                if step['action']=='retry': continue
                reg=step['register']
                if step['action']=='spill':
                    para('At Greedy\'s first spill, '+reg+' has density '+num(weights[reg],5)+'. All physical registers conflict. Eligible eviction requires its density to exceed the combined victim density and all victims to remain below the cap.',True)
                    records=[]
                    for physical in [f'R{i}' for i in range(case['k'])]:
                        victims=sorted(v for v in graph[reg] if state.get(v)==physical)
                        records.append((physical,','.join(victims),num(sum(weights[v] for v in victims),5),str(all(evictions[v]<2 for v in victims))))
                    table(['Register','Conflicting occupants','Combined density','Victims below cap'],records,[70,190,126,130])
                    break
                for victim in step['evicted']: del state[victim];evictions[victim]+=1
                state[reg]=step['physical_register']
    para('Trace excerpts above come from the saved results.csv decision_trace field, not newly rerun allocations. Search provides a future-cost-sensitive action choice within a Greedy-restricted action space; it cannot freely recolor retained values or change virtual-register order. A legal spill-free oracle witness does not imply it is reachable under those restrictions.')
    source()

    title('Threats to validity and missing evidence')
    table(['Issue','Interpretation / limit'],[
        ('Workload representativeness','Generated single-block sequences are coverage cases, not SPEC, LLVM test-suite, RL4ReAl, application traces or a distribution of real compiler workloads.'),
        ('Frequency semantics','Expected frequencies are arbitrary nonnegative annotations. They do not arise from a CFG or measured loop trip counts and need not describe a single executable straight-line invocation.'),
        ('Whole-range model','No splitting, coalescing, rematerialization, instruction scheduling, aliasing/subregisters, classes, precoloring, ABI, call clobbers, scratch allocation or generated spill code.'),
        ('Algorithm comparison','Frequency-aware search versus static-density Greedy combines lookahead and objective-awareness. The experiment does not attribute gains solely to depth or chess inspiration.'),
        ('Hypothetical timing','Only the baseline unit profile was evaluated in these saved suites. No calibrated CPU costs, memory hierarchy, bandwidth/cache effects, instruction parallelism or sensitivity sweep are available.'),
        ('Bounded behavior','Budget-limited runs and repeated fallbacks can mask search-quality differences. No diagnostic-family depth/width ablation or unlimited-budget comparison is recorded.'),
        ('Static risk and traces','Pending risks can overlap/correlate and ignore joint contention. They are neither optimality bounds nor probabilities. Saved traces lack internal beam-score histories.'),
        ('Oracle evidence','Exactness is relative to validated interval geometry and supplied costs. Exhaustive verification is incomplete in 14 cases; certificates are solver outputs, not machine-checked formal proof artifacts.'),
        ('Statistics','Coverage is deterministic, nonfactorial and correlated across frequencies/K. No sampling uncertainty estimate, significance test or generalized performance claim is warranted.'),
        ('Runtime / old revision','No per-run Python timing is recorded. The older benchmark driver hash differs, limiting exact historical replay claims despite matching policy/model hashes.')],[112,404])

    title('Evidence-based conclusions')
    para('<b>Observed:</b> All recorded allocations are legal; the Greedy regression is preserved. New diagnostic structures expose both improvements and failures. All/sum has the highest exact-optimum rate in this suite; max aggregation is neither uniformly better nor uniformly worse. Search sometimes regresses even without budget exhaustion.')
    para('<b>Calculated:</b> Search decreases total weighted spill penalty across the diagnostic cases, yet increases allocation effort enough that all search variants have higher mean total ATU at every recorded R. On individual cases, positive execution savings produce finite modeled break-even thresholds. Conflict-triggered variants recover fewer quality gains but often break even sooner because their extra work is smaller.')
    para('<b>Interpretation:</b> The evidence supports the research question as a tradeoff, not a blanket search victory or failure. Workload structure, cost awareness, constrained action space and bounded search interact. The oracle establishes where residual quality gaps exist; it does not identify which single search mechanism should change.')
    para('Before tuning, the next evidence gap is diagnostic-family controlled ablations and carefully scoped trace instrumentation for selected residual-gap cases. Those would distinguish action-space limitations from horizon, budget and evaluation limitations. They are recommendations only; this task did not implement or run them.')
    sub('What this report does not establish')
    para('No claim about actual CPU speed, LLVM production quality, real application suitability, empirical energy, hardware cycles or RL4ReAl performance is supported by these saved data. A lower ECU is a lower modeled spill penalty, not a measured generated-program speedup.')

    title('Reproducibility and artifact map')
    para('Run from the repository root. Source revision: '+evidence['git_head']+'. Frozen per-file SHA-256 values are in report/source_hashes.csv and experiment.json. Input hashes, Python version and verification results are saved in report/report_manifest.json. No dependencies were installed for this report.')
    sub('Regenerate the report from saved evidence')
    code('python -B generate_evaluation_report.py --run-tests\n# If reportlab / pypdf are not in this Python:\n# add --bundled-site <existing runtime site-packages>')
    para('The companion README includes the exact local bundled-package path used. The generator parses saved programs and rescans evidence; it does not call allocators or oracle solvers. --run-tests runs the automated tests, whose small fixtures may execute those routines and create temporary outputs; no full benchmark is rerun.')
    sub('Optional exact-input benchmark replay (not run here)')
    code('python -B diagnostic_benchmark.py --replay\n  benchmark_results/diagnostic/experiment.json\n  --output benchmark_results/diagnostic_replay\npython -B benchmark.py --replay\n  benchmark_results/default/experiment.json\n  --output benchmark_results/default_replay')
    para('Commands above wrap for print; join each command onto one line. Use a new output directory to preserve saved results. Replay freezes inputs/settings, but code and Python must match the manifest for a strict reproducibility claim. The old benchmark.py mismatch should be resolved by recovering its recorded revision before claiming byte-identical historical regeneration.')
    table(['Deliverable','Location relative to repository'],[
        ('Primary PDF','benchmark_results/report/Register_Allocation_Evaluation_Report.pdf'),
        ('Generation source','generate_evaluation_report.py'),
        ('Figures (PNG and vector PDF)','benchmark_results/report/figures/'),
        ('Full workload / test provenance','benchmark_results/report/workload_inventory.csv; test_provenance.csv'),
        ('Derived calculations','benchmark_results/report/analysis.json; paired_comparisons.csv; grouped_results.csv'),
        ('Verification and replay record','benchmark_results/report/verification.json; test_results.txt; source_hashes.csv; report_manifest.json; README.md')],[130,386])

    title('Appendix: evidence references and unit coefficients')
    table(['Evidence','Contents'],[
        ('diagnostic/results.csv','435 rows: assignments, spills, committed traces, ECU/AWU/ATU, totals at R=1/100/1000/10000, gaps, search counters.'),
        ('diagnostic/oracles.csv','174 rows: method/status, exact optimum, incumbent, legal witness, diagnostic operation counts.'),
        ('diagnostic/oracle_calibration.csv','12 completed interval-flow runs; saved calibration definitions and limits in experiment.json.'),
        ('diagnostic/experiment.json','43 policy workload definitions, six calibration definitions, exact assembly/frequencies, settings, costs, source hashes and Python version.'),
        ('diagnostic/sum_max.csv; work_counters.csv','174 evaluator pairs and per-run primitive ledgers. summary.md is an interpretive export checked against these records.'),
        ('default/ outputs','925 runs; 444 sum/max pairs; 740 ablation rows including regression; frozen inputs and primitive ledgers.'),
        ('program.asm; tests/test_*.py','Manual regression and exact automated fixture definitions, including intentional manual graphs unrelated to real parsed program geometry.')],[160,356])
    coefficients=manifests['diagnostic']['timing_configuration']['profiles']['baseline']['allocator_costs']
    for value in (0,1,2):
        para('<b>'+str(value)+' AWU and ATU per quantity:</b> '+escape(', '.join(op for op,c in sorted(coefficients.items()) if c==value))+'.',True)
    para('Store/reload/register-move execution coefficients are each 1 ATU per expected operation in the saved baseline. ECU uses unit store/reload/move prices. Allocation-inserted register moves are zero in the unsplit implementation; original opcode costs are null. Formula proxies and excluded costs are explained in section 7. Coefficients are assumptions rather than fitted measurements.',True)

    title('Appendix: complete diagnostic definition index')
    para('Each row below is one instruction/frequency definition; multiple K values are separate evaluation cases. Names locate actual .asm files under benchmark_results/diagnostic/workloads/. Full metadata and vectors are in the companion inventory. P = destination-aware peak pressure.',True)
    records=[r for r in inventory if r['suite']=='diagnostic' and r['role']=='policy benchmark']
    table(['Workload identifier','Seed','I / V','K','P','Penalty range'],[
        (r['workload'],r['seed'] if r['seed'] is not None else 'manual',str(r['instructions'])+' / '+str(r['virtual_registers']),r['tested_k'],r['peak_pressure'],num(r['penalty_min'])+'-'+num(r['penalty_max'])) for r in records],[256,62,51,50,25,72])

    title('Appendix: control and calibration definition index')
    for suite,role in [('default','policy benchmark'),('diagnostic','oracle calibration')]:
        sub('Earlier controls' if suite=='default' else 'Oracle-only calibration')
        records=[r for r in inventory if r['suite']==suite and r['role']==role]
        table(['Identifier','Seed','I / V','K','P'],[
            (r['workload'],r['seed'] if r['seed'] is not None else 'manual',str(r['instructions'])+' / '+str(r['virtual_registers']),r['tested_k'],r['peak_pressure']) for r in records],[298,72,64,52,30])

    title('Appendix: automated-test provenance')
    table(['Source','Tests','Input provenance / coverage'],[
        (p.name,sum(t['path']=='tests/'+p.name for t in tests),
         {'test_allocator.py':'Hand-authored interference graphs/LiveIntervals and sample program; density/order/eviction/caps.',
          'test_benchmark.py':'Generated workloads, frozen replay/CSV, error fixtures, independent hand-defined evaluator graph.',
          'test_cost_model.py':'Inline Instruction sequences; repeated operands, MOV, frequencies, zeros/fractions and coefficient validation.',
          'test_diagnostic_benchmark.py':'Diagnostic generators, temporary saved experiments, replay/proofs/gaps and explicit failure cases.',
          'test_interference.py':'Inline program strings for dying-source reuse and dead writes.',
          'test_interval_oracle.py':'Inline parsed strings; sample; seeded Random(0..11) valid programs of size 2+seed%7, K1/2/3; manual C4 unsupported geometry.',
          'test_liveness.py':'Manual temporary .asm strings including invalid use/duplicate definition cases.',
          'test_performance_integration.py':'Sample regression plus manual graph fixtures, hand-counted work and tracing/runtime diagnostic invariance.',
          'test_search_allocator.py':'Manual SearchState/graph/penalty fixtures and sample integration; transactions, isolation, budgets, risk, quiescence, symmetry.',
          'test_timing_model.py':'Synthetic TimingEstimate objects, profile JSON fixtures and sample CLI comparisons; clocks/units/break-even validation.'}[p.name]) for p in sorted((ROOT/'tests').glob('test_*.py'))],[138,38,340])
    para(f"Automated verification was rerun to establish current implementation status: {evidence['tests_run']} tests, {evidence['failures']} failures, {evidence['errors']} errors; exit code {evidence['exit_code']}. The test runner's elapsed seconds, if printed in test_results.txt, are diagnostic host runtime only and are excluded from every performance plot and ATU total.")
    para('The test inventory includes every test method with its repository path, line, complete source definition, file hash, explicit random-seed expressions and referenced file strings. Helpers/setUp and imported generators remain defined in the linked source modules. Unit fixtures may intentionally provide arbitrary graphs or artificial costs; they are not additional benchmark applications and are not counted as policy evaluations.')
    para('Evidence and report generation were performed entirely in Python, using matplotlib for scientific plots and ReportLab for PDF layout. Poppler rasterization and pypdf text checks verify deliverable readability. The report-generation package versions and all consumed input hashes accompany the PDF.')

    class ReportDoc(SimpleDocTemplate):
        def afterFlowable(self,flowable):
            if isinstance(flowable,Paragraph) and flowable.style.name=='Heading1':
                label=flowable.getPlainText(); key='section_'+str(self.page)
                self.canv.bookmarkPage(key)
                self.canv.addOutlineEntry(label,key,0,False)
    def page(canvas,doc):
        canvas.saveState();canvas.setFillColor(colors.HexColor('#526579'));canvas.setFont('Helvetica',7.5)
        if doc.page>1:
            canvas.drawString(48,765,'REGISTER ALLOCATION / REPRODUCIBLE EVALUATION')
            canvas.setStrokeColor(colors.HexColor('#c6d3df'));canvas.line(48,756,564,756)
        canvas.drawString(48,26,'Hypothetical analytical costs | Saved local experiment evidence')
        canvas.drawRightString(564,26,str(doc.page));canvas.restoreState()
    doc=ReportDoc(str(OUT/'Register_Allocation_Evaluation_Report.pdf'),pagesize=(612,792),
        leftMargin=48,rightMargin=48,topMargin=52,bottomMargin=46,
        title='Register Allocation Evaluation Report',author='HPC Register Allocation Research',
        subject='Evidence-based analytical evaluation of Greedy and bounded-lookahead allocation', invariant=1)
    doc.build(story,onFirstPage=page,onLaterPages=page)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bundled-site',type=Path)
    parser.add_argument('--run-tests',action='store_true')
    args=parser.parse_args()
    if args.bundled_site: sys.path.append(str(args.bundled_site))
    OUT.mkdir(parents=True,exist_ok=True)
    inputs=[p for suite in ('diagnostic','default') for p in (ROOT/'benchmark_results'/suite).rglob('*') if p.is_file()]
    inputs += list(ROOT.glob('*.py')) + list((ROOT/'tests').glob('*.py')) + [ROOT/'program.asm',ROOT/'timing_profiles.json']
    # The reporting source is a deliverable, not an input to either experiment.
    input_hashes={p.relative_to(ROOT).as_posix():sha(p) for p in inputs}
    evidence_path=OUT/'test_evidence.json'
    if args.run_tests:
        run=subprocess.run([sys.executable,'-B','-m','unittest','discover','-s','tests','-v'],cwd=ROOT,capture_output=True,text=True)
        log=run.stdout+run.stderr
        (OUT/'test_results.txt').write_text(log,encoding='utf-8')
        import re
        count=int(re.search(r'Ran (\d+) tests',log).group(1))
        assert run.returncode==0 and count==102,log
        evidence=dict(tests_run=count,failures=0,errors=0,exit_code=run.returncode,
            command='python -B -m unittest discover -s tests -v',
            implementation_sha256={p.name:sha(p) for p in ROOT.glob('*.py') if p.name!='generate_evaluation_report.py'},
            test_source_sha256={p.name:sha(p) for p in (ROOT/'tests').glob('*.py')})
        evidence_path.write_text(json.dumps(evidence,indent=2)+'\n')
    else:
        evidence=json.loads(evidence_path.read_text())
        assert evidence['test_source_sha256']=={p.name:sha(p) for p in (ROOT/'tests').glob('*.py')}
        assert evidence['implementation_sha256']=={p.name:sha(p) for p in ROOT.glob('*.py') if p.name!='generate_evaluation_report.py'}
    evidence['git_head']=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    manifests,tables,inventory,problems,tests,verification=audit()
    data=analyze(tables)
    figures(tables,data,problems)
    pdf_report(manifests,tables,inventory,problems,tests,verification,data,evidence)
    from pypdf import PdfReader
    reader=PdfReader(OUT/'Register_Allocation_Evaluation_Report.pdf')
    page_text=[p.extract_text() for p in reader.pages]
    assert all(text and len(text)>80 for text in page_text)
    assert all('\ufffd' not in text for text in page_text)
    for path,digest in input_hashes.items(): assert sha(ROOT/path)==digest, path
    packages={name:__import__(name).__version__ for name in ('matplotlib','reportlab','pypdf')}
    record=dict(git_head=evidence['git_head'],python=platform.python_version(),packages=packages,
        command='python -B generate_evaluation_report.py'+(' --bundled-site "'+str(args.bundled_site)+'"' if args.bundled_site else '')+(' --run-tests' if args.run_tests else ''),
        input_sha256=input_hashes,verification=verification,test_evidence=evidence,
        pages=len(reader.pages),policy_evaluations=1360,diagnostic_cases=87,
        no_full_benchmark_rerun=True,report_pdf_sha256=sha(OUT/'Register_Allocation_Evaluation_Report.pdf'))
    (OUT/'report_manifest.json').write_text(json.dumps(record,indent=2)+'\n')
    (OUT/'extracted_report.txt').write_text('\n\n'.join(f'PAGE {i+1}\n'+t for i,t in enumerate(page_text)),encoding='utf-8')
    readme=f'''# Reproduce the evaluation report

Run from the repository root at revision `{evidence['git_head']}`.

```powershell
python -B generate_evaluation_report.py --run-tests
```

Command for fresh tests with the existing local bundled PDF packages (no installation):

```powershell
python -B generate_evaluation_report.py --bundled-site "{args.bundled_site or ''}" --run-tests
```

Python {platform.python_version()}; package versions: {json.dumps(packages)}.
Exact command of this generation: `{record['command']}`.
The report uses saved diagnostic and default result CSV/JSON/ASM files, not new policy runs.
Tests are captured separately in test_results.txt; their host elapsed time is not an HPC metric.
Use --run-tests after any implementation change; without it the saved test source hashes must match.

Inputs, revision and SHA-256 hashes: report_manifest.json. Historical source comparisons: source_hashes.csv.
All diagnostic source hashes match; default benchmark.py has a documented historical mismatch.
No allocator, oracle, workload or cost-model source was modified. No benchmark output was overwritten.
The generator verifies all input files are unchanged at completion.

## Saved evidence consumed

- benchmark_results/diagnostic/: results.csv, oracles.csv, oracle_calibration.csv,
  sum_max.csv, work_counters.csv, experiment.json, timing_profiles.json, summary.md,
  and workloads/*.asm.
- benchmark_results/default/: results.csv, ablations.csv, sum_max.csv,
  work_counters.csv, experiment.json, timing_profiles.json, summary.md,
  and workloads/*.asm.
- Current Python sources, tests/test_*.py, program.asm and timing_profiles.json
  establish implementation semantics and verify evidence consistency.

## Artifacts

- Register_Allocation_Evaluation_Report.pdf: self-contained report.
- figures/: PNG and vector PDF charts directly calculated from saved rows/programs.
- workload_inventory.csv: every policy/control/calibration definition and complete metadata.
- test_provenance.csv: every test method, source location, full definition, seeds and file references.
- analysis.json, paired_comparisons.csv, grouped_results.csv: unrounded derived calculations.
- verification.json: evidence checks and historical mismatches.
- report_manifest.json: exact consumed input hashes, versions, commands and PDF digest.

Regenerate benchmark results only into NEW directories if wanted (not necessary for the report):

```powershell
python -B diagnostic_benchmark.py --replay benchmark_results/diagnostic/experiment.json --output benchmark_results/diagnostic_replay
python -B benchmark.py --replay benchmark_results/default/experiment.json --output benchmark_results/default_replay
```

For the earlier control driver, recover the recorded benchmark.py hash before claiming byte-identical historical replay.
The companion hashes identify the exact evidence. Frozen manifests do not include run timestamps.
Analytical ECU/AWU/ATU quantities are hypothetical; no hardware or per-policy Python timing was recorded.

Visual verification uses Poppler, e.g. `pdftoppm -scale-to 1100 -png <report.pdf> <render-prefix>`.
The PDF contains section bookmarks. Full-size vector figures are available for reuse.
'''
    (OUT/'README.md').write_text(readme,encoding='utf-8')
    print(json.dumps(dict(pages=len(reader.pages),verification=verification,
        pdf=str(OUT/'Register_Allocation_Evaluation_Report.pdf')),indent=2))


if __name__=='__main__':
    main()
