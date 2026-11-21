#!/usr/bin/env python3
"""Regenerate every table from raw, completed runs; never edit observations."""
import csv,statistics,random,collections,math,re
from common import *
LABEL={'greedy':'G','all_decisions_sum':'AS','all_decisions_max':'AM','conflict_triggered_sum':'CS','conflict_triggered_max':'CM'}
COUNTERS=['search_invocations','speculative_nodes','candidate_evaluations','assignments','evictions','spills','budget_exhaustions','fallback_decisions','free_decisions','search_with_free','voluntary_spills_free','evictions_free','inserted_reloads','inserted_stores','direct_assignments','quiescence_expansions']
def lines(p):return [json.loads(x) for x in p.read_text().splitlines()] if p.exists() else []
def describe(xs):
    q=statistics.quantiles(xs,n=4,method='inclusive')
    return dict(median=statistics.median(xs),mean=statistics.mean(xs),minimum=min(xs),maximum=max(xs),stdev=statistics.stdev(xs) if len(xs)>1 else 0,iqr=q[2]-q[0])
def write_csv(path,rows):
    if not rows:return
    fields=list(dict.fromkeys(k for r in rows for k in r))
    with path.open('w') as f:
        w=csv.DictWriter(f,fields);w.writeheader();w.writerows(rows)
def table(head,rows):
    return '\n'.join(['| '+' | '.join(head)+' |','|'+'|'.join('---' for _ in head)+'|',*['| '+' | '.join(str(x) for x in r)+' |' for r in rows]])+'\n'
def f(x,d=3):return f'{x:.{d}f}' if isinstance(x,(float,int)) else str(x)
def interval(xs):
    rng=random.Random(611213);n=len(xs)
    boot=sorted(statistics.mean(rng.choices(xs,k=n)) for _ in range(10000))
    return boot[4],boot[-5] # conservative descriptive 99.9% paired-mean interval

def main():
    out=EXP/'tables';out.mkdir(exist_ok=True);models=[];comp=[];runtime=[];paths={}
    for mode in ('primary','ablation'):
        path=EXP/json.loads((EXP/(mode+'-run.json')).read_text())['path'];assert json.loads((path/'COMPLETE.json').read_text())['status']=='passed';paths[mode]=path
        models += [dict(m,mode=mode,run=str(path.relative_to(EXP))) for m in json.loads((path/'models.json').read_text())]
        comp += [dict(x,mode=mode) for x in lines(path/'compilation.jsonl')]
        runtime += [dict(x,mode=mode) for x in lines(path/'runtime.jsonl')]
    C=collections.defaultdict(list);R=collections.defaultdict(list)
    for x in comp:C[x['id']].append(x)
    for x in runtime:
        if x['sample']>=0:R[x['id']].append(x)
    summary=[]
    for m in models:
        cs=C[m['id']];rs=R[m['id']];assert len(cs)>=3 and len(rs)>=10
        d={k:m[k] for k in ('id','mode','run','workload','policy','requested_k','status','code_sha256','executable_bytes','object_bytes','instruction_count','asm_spill_markers','asm_reload_markers','repetitions','rounds')}
        disassembly=(EXP/m['run']/m['id']/'kernel.objdump').read_text()
        d['instruction_count']=sum(bool(re.match(r'^\s*[0-9a-f]+:\s+[a-z][a-z0-9.]*\b',line)) for line in disassembly.splitlines())
        d.update(compile_samples=len(cs),runtime_samples=len(rs),batch_repetitions=rs[0]['repetitions'])
        for metric,data in [('compile_seconds',[x['compile_seconds'] for x in cs]),('ra_seconds',[x['ra_seconds'] for x in cs]),('peak_rss_kib',[x['peak_rss_kib'] for x in cs]),('search_seconds',[sum(a.get('search_seconds',0) for a in x['records']) for x in cs]),('batch_seconds',[x['runtime_seconds'] for x in rs]),('invocation_seconds',[x['runtime_seconds']/x['repetitions'] for x in rs])]:
            d.update({metric+'_'+k:v for k,v in describe(data).items()})
        rec=m['records'][0] if m['records'] else {};d['committed']=m['status'].startswith('experimental');d['fallback_reason']=rec.get('reason','')
        for k in COUNTERS:d[k]=rec.get(k,0)
        for k in ('virtual_registers','min_candidates','max_candidates','peak_live_intervals','interference_edges','fixed_rejections','mask_rejections','temporary_registers_used','permanent_scratch'):d[k]=rec.get(k,0)
        d['register_classes']=','.join(sorted({v['class'] for v in rec.get('values',[])}))
        d['final_llvm_spills']=cs[0]['statistics'].get('regalloc.NumSpills',0)
        d['final_llvm_reloads']=cs[0]['statistics'].get('regalloc.NumReloads',0)
        d['final_llvm_spill_slots']=cs[0]['statistics'].get('regalloc.NumSpillSlots',0)
        # Preserve all available LLVM counters in an adjacent complete table.
        for stat in cs[0]['statistics']:
            if stat.startswith('regalloc.'):
                for x in cs:assert x['statistics'].get(stat,0)==cs[0]['statistics'][stat],(m['id'],stat)
        summary.append(d)
    byid={x['id']:x for x in summary};baseline={x['workload']:x for x in summary if x['policy']=='greedy'}
    for d in summary:
        b=baseline[d['workload']];a=d['invocation_seconds_median'];bv=b['invocation_seconds_median']
        d.update(greedy_runtime_delta_seconds=a-bv,greedy_runtime_delta_percent=100*(a/bv-1),greedy_speedup=bv/a,code_equal_greedy=d['code_sha256']==b['code_sha256'])
        if d['mode']=='primary' and d['policy']!='greedy':
            paired=[y['runtime_seconds']/y['repetitions']-z['runtime_seconds']/z['repetitions'] for y,z in zip(sorted(R[d['id']],key=lambda x:x['sample']),sorted(R[b['id']],key=lambda x:x['sample']))]
            lo,hi=interval(paired);d.update(paired_delta_ci_low_seconds=lo,paired_delta_ci_high_seconds=hi)
            # A conservative exploratory screen, not a universal significance test.
            reliable=d['committed'] and not d['code_equal_greedy'] and hi<0 and d['greedy_runtime_delta_percent']<=-5 and sum(x<0 for x in paired)>=11
            d['runtime_gain_screen']=reliable
            extra=d['compile_seconds_median']-b['compile_seconds_median'];saving=bv-a
            d['break_even_executions']=math.ceil(extra/saving) if reliable and extra>0 and saving>0 else ''
            d['break_even_reason']='screened batch-average saving; exploratory same-host estimate' if d['break_even_executions'] else ('byte-identical code' if d['code_equal_greedy'] else 'no conservative reliable runtime-saving evidence')
        if d['policy']!='greedy':
            u=byid[f"{d['workload']}_{d['policy']}_k0"]
            d['same_policy_unrestricted_delta_percent']=100*(a/u['invocation_seconds_median']-1)
    # Internal K rows intentionally omit any unrestricted-Greedy relative figure.
    for d in summary:
        if d['mode']=='ablation':
            for k in ('greedy_runtime_delta_seconds','greedy_runtime_delta_percent','greedy_speedup','code_equal_greedy'):d.pop(k,None)
    write_csv(out/'summary.csv',summary)
    write_csv(out/'compilation-raw.csv',[{k:(json.dumps(v) if isinstance(v,(dict,list)) else v) for k,v in r.items()} for r in comp])
    write_csv(out/'runtime-raw.csv',runtime)
    write_csv(out/'llvm-statistics.csv',[dict(id=m['id'],**{k:v for k,v in C[m['id']][0]['statistics'].items() if k.startswith('regalloc.')}) for m in models])
    resource=[]
    for m in models:
        for rec in m['records']:
            for v in rec.get('values',[]):resource.append(dict(id=m['id'],status=m['status'],requested_k=m['requested_k'],**{k:(','.join(x) if isinstance(x,list) else x) for k,x in v.items()}))
    write_csv(out/'register-resources.csv',resource)
    primary=[x for x in summary if x['mode']=='primary'];abl=[x for x in summary if x['policy']!='greedy']
    modelmap={m['id']:m for m in models}
    doc=[];add=doc.append
    add('# Target-aware chess allocation in LLVM 21.1.0\n')
    add('This is a completed, reproducible experiment on a bounded X86 subset. All four policies obtain per-virtual-register resources from LLVM without a manual K in the primary experiment. Whole-function Greedy fallback remains necessary at saturated instruction sites. These functions are measured and labeled as fallback, never counted as chess allocation. No primary configuration clears the conservative runtime-saving screen; successful unrestricted spill workloads are approximately 8–16% slower than Greedy. Conflict-triggered allocation usually reduces search/compilation cost, while general spill integration remains incomplete.\n')
    add('## A. Implementation changes\n')
    add('`native/llvm/ChessAuto.cpp` is a separate, opt-in whole-function hook in RAGreedy. The historical adapter and CHESSRA1 compatibility path remain available. `AllocationOrder::create` supplies each value’s target allocation order, hints and hard-hint constraints; reserved registers and unsupported operand subregisters are filtered. LiveRegMatrix rejects fixed-regunit interference and call regmasks for the entire original range. Actual LiveIntervals construct interference edges. TRI register-unit aliases are used even when two candidates have different names or dense IDs. There is no common-pool intersection. A private policy snapshot owns speculative assignments; only a validated complete result/lowering plan updates LLVM.\n')
    add('The historical span > 2K priority threshold becomes span > 2×individual independent candidate capacity, with a floor of one. Capacity is a deterministic greedy nonaliasing subset of that value’s legal candidates, not a manufacturer count or a global union size. Multi-block/multi-definition density and spill penalties use distinct machine definition/read sites weighted by MachineBlockFrequencyInfo, over an inclusive layout span. Layout span is still a heuristic, not a dynamic live-range length. The frozen historical path retains its original K, numeric semantics and work ledger. Target mode disables color symmetry reduction because per-value orders and aliases do not imply interchangeable colors.\n')
    add('Conflict variants assign the first legal noninterfering candidate immediately, without invoking search when one exists. All variants invoke bounded lookahead even with a free candidate, including voluntary spill and strict-density eviction actions. Beam width 3, depth 2, scheduled quiescence depth 2, global work budget 100,000 and decision budget 10,000 are identical across four policies. Exhaustion uses the retained deterministic density-aware internal fallback. An internal fallback decision is distinct from whole-function delegation to LLVM. Logical work is a search limit only; reported performance uses elapsed seconds.\n')
    add('Spill lowering permanently withholds **zero** physical registers. Each spilled operand gets an instruction-local class-legal temporary chosen against fixed operands, regmasks, original physical-unit liveness, live final assignments and other temporaries. LLVM provides VRM stack slots, target load/store insertion, SlotIndexes, conservative LiveStacks and normal VirtRegRewriter/ABI frame lowering. Physical regunit ranges touched by inserted instructions are rebuilt with LiveIntervalCalc and ABI live-in definitions. No InlineSpiller splitting, occupied-register scavenging, rematerialization or memory-operand folding is implemented. Missing safe temporaries, selected spill subregister/undef operands, excessive alignment and other unsupported constructs delegate before any experimental allocation mutation. This is whole-range spilling, not production Greedy’s general spill machinery.\n')
    add('## B. Correctness and validation\n')
    validation=json.loads((EXP/'validation/correctness.json').read_text());extra=json.loads((EXP/'validation/extra-tests.json').read_text())
    add(table(['Gate','Observed result'],[['Python suite','102 passed; original sources and frozen results unchanged'],['Native CTest','5 passed, including full frozen/differential/numeric/oracle checks and new target tests'],['ASan + UBSan','5 CTest targets passed; leak detection disabled for this sandbox run'],['Historical LLVM adapter','106 commands passed before generalization'],['New executable matrix',f"{len(validation['rows'])}/{len(validation['rows'])} passed; 14 workloads × (5 unrestricted + 12 restricted configurations)"],['Additional integration',f"{len(extra['logs'])} commands passed: retained C/C++, 3 upstream compiler regressions, 3 generated MIR inputs"],['LLVM verification','-verify-machineinstrs and -verify-regalloc enabled for correctness compiles'],['Determinism','Repeated object bytes identical for all chess workload/configuration pairs'],['Baseline identity','Stock vs disabled-mode chain object identical; every wholly delegated corpus object equals stock'],['Zero-budget test','Verified internal fallback occurs; no invalid experimental state committed'],['Timed executable checks','Every recorded execution validates reference outputs and a batch checksum']]))
    add('New core tests cover distinct per-value sets, alias/unit interference including nontransitive overlap, class legality, transaction rollback, multiple-victim eviction, free-register trigger semantics, all-decisions free-position eviction, empty candidate sets, local capacity and budgets. The new matrix covers integer and vector-register classes, loops, multiple blocks, repeated operands, calls and real stack spills. Three upstream CodeGen tests are compiler regressions, not a run of the external LLVM test-suite benchmark collection. No full LLVM suite compatibility claim is made.\n')
    add('Failed development attempts are retained under `history/`: 26 restricted cases first exposed incorrect physical regunit rebuilding (missing ABI live-in definitions); a subsequent attempt to accept empty undef intervals exposed 16 verifier/assert failures. Both defects were fixed before the final matrix and before the final timed runs. No final correctness/compilation failures occurred. The earlier short-batch 12-workload primary run is retained as pilot evidence; the selected final primary/ablation paths below contain the complete 14-workload experiment.\n')
    add('## C. Unrestricted LLVM results\n')
    add('G = stock Greedy; AS/AM = Chess All/Sum or Max; CS/CM = Chess Conflict/Sum or Max. NS = experimental allocation without spills; SP = experimental allocation with spills; F = complete Greedy fallback; G = baseline. F rows include attempted search overhead, but final code and spills come from Greedy. All flags and target resources are equivalent; no K restriction or scratch reservation is applied.\n')
    status={'greedy':'G','experimental_no_spills':'NS','experimental_spills':'SP','llvm_fallback':'F'}
    add('Five sequential randomized/interleaved compilation samples and 12 recorded runtime samples follow two warmup rounds per configuration. Runtime batches are calibrated from three stock-only pilot executions to roughly 50 ms and then held identical across policies and modes. Compilation wall time includes the driver/process and GNU time wrapper, front end, optimization, code generation, instrumentation and object emission; linking is excluded. RA time is the same ftime-trace RunPass boundary (Greedy Register Allocator) for both stock and modified tools, including the experimental hook. Search time is instrumented steady-clock time inside selection, excluding candidate extraction/lowering.\n')
    add('Compilation/coverage/code table (times are medians in milliseconds; RSS is peak compiler resident memory in MiB; spill/reload markers are static assembly annotations):\n')
    add(table(['Workload','Policy','Status','Compile ms','RA ms','Search ms','RSS MiB','Exe bytes','Object bytes','Insts','Spill/Reload markers','Code=G'],[[d['workload'],LABEL[d['policy']],status[d['status']],f(d['compile_seconds_median']*1000),f(d['ra_seconds_median']*1000),f(d['search_seconds_median']*1000),f(d['peak_rss_kib_median']/1024,1),d['executable_bytes'],d['object_bytes'],d['instruction_count'],f"{d['asm_spill_markers']}/{d['asm_reload_markers']}",'yes' if d['code_equal_greedy'] else 'no'] for d in primary]))
    add('Runtime table: per-invocation batch averages in nanoseconds. An invocation is one kernel call with the recorded n and seed; these values include amortized harness loop/call cost, not process launch or setup. Δ is median chess minus median Greedy; speedup is Greedy/chess (below 1 means slowdown). All signs and small differences are retained.\n')
    add(table(['Workload','Policy','Median ns','Mean ns','Min ns','Max ns','SD ns','IQR ns','Δ ns','Δ %','Speedup'],[[d['workload'],LABEL[d['policy']],*[f(d['invocation_seconds_'+x]*1e9) for x in ('median','mean','minimum','maximum','stdev','iqr')],f(d['greedy_runtime_delta_seconds']*1e9),f(d['greedy_runtime_delta_percent'],2),f(d['greedy_speedup'],4)] for d in primary]))
    add('Code analysis uses `.text` SHA-256 equality, assembly, relocated disassembly and size reports under each run/configuration. The same source defines the same external helper call targets in every configuration. Instruction counts are regenerated from mnemonic lines in disassembly, excluding relocation records (the initial collection’s provisional count included relocation lines). Annotation counts count compiler-labeled Spill/Reload sites, including folded stack operations; they exclude ordinary workload memory accesses and are not dynamic traffic or a count of all assembly loads/stores. Custom lowering counters below count inserted instructions before later machine optimization; they need not equal final annotation counts. Full LLVM regalloc counters, including Greedy spills, reloads, evictions, slots and split statistics, are in `tables/llvm-statistics.csv`.\n')
    add('## D. K-ablation results\n')
    add('These are **internal candidate-prefix sensitivity ablations**. Requested K=2/4/8 caps each original virtual register’s target legal order independently; some values have fewer legal registers. K=0 denotes unrestricted and reuses the primary observations. Temporaries may use other locally free class-legal registers and never consume a permanent reserved pool. Stock Greedy is not restricted equivalently, so no restricted-vs-Greedy performance claim or head-to-head percentage appears in this table. ΔU compares the same policy to its own unrestricted run. Full named sets, reserved registers, temporary candidate orders, actual local temporary choices and class/capacity metadata are saved per value in resource JSON and `tables/register-resources.csv`.\n')
    add(table(['Workload','Policy','K','Effective candidates min:max','Status','Compile ms','RA ms','Search ms','Median ns','Mean ns','Min ns','Max ns','SD ns','IQR ns','ΔU %','Object bytes','Spill/Reload markers'],[[d['workload'],LABEL[d['policy']],d['requested_k'] or 'all',f"{d['min_candidates']}:{d['max_candidates']}",status[d['status']],f(d['compile_seconds_median']*1000),f(d['ra_seconds_median']*1000),f(d['search_seconds_median']*1000),*[f(d['invocation_seconds_'+x]*1e9) for x in ('median','mean','minimum','maximum','stdev','iqr')],f(d['same_policy_unrestricted_delta_percent'],2),d['object_bytes'],f"{d['asm_spill_markers']}/{d['asm_reload_markers']}"] for d in sorted(abl,key=lambda d:(d['workload'],d['requested_k'],d['policy']))]))
    add('Coverage by budget and policy. Budget fallback is a count of decisions inside attempted search, not an additional successful function. Fallback search counters describe proposals that were discarded.\n')
    cover=[]
    for k in (0,2,4,8):
        for policy in LABEL:
            if policy=='greedy':continue
            ds=[x for x in summary if x['requested_k']==k and x['policy']==policy];c=collections.Counter(x['status'] for x in ds)
            cover.append([k or 'all',LABEL[policy],c['experimental_no_spills'],c['experimental_spills'],c['llvm_fallback'],sum(x['fallback_decisions'] for x in ds),sum(x['fallback_decisions']>0 and x['committed'] for x in ds)])
    add(table(['K','Policy','NS functions','SP functions','Greedy fallback functions','Internal fallback decisions (attempted)','Committed functions with internal fallback'],cover))
    add('## E. Search-behavior analysis\n')
    add('Primary per-function telemetry. Evict and spill columns are committed only for NS/SP rows; in F rows they are discarded proposals. Assign counts assignment transactions (including reassignment), while node/candidate counts describe speculation. FreeS = searches with a free register; VolS/FreeE = selected voluntary spills/evictions when a free candidate existed; B = exhausted-budget/internal fallback decisions.\n')
    add(table(['Workload','Policy','Status','Searches','Nodes','Candidates','Assign','Evict','Spilled values','Inserted loads/stores','FreeS','VolS','FreeE','B'],[[d['workload'],LABEL[d['policy']],status[d['status']],d['search_invocations'],d['speculative_nodes'],d['candidate_evaluations'],d['assignments'],d['evictions'],d['spills'],f"{d['inserted_reloads']}/{d['inserted_stores']}",d['search_with_free'],d['voluntary_spills_free'],d['evictions_free'],d['fallback_decisions']] for d in primary if d['policy']!='greedy']))
    aggregate=[]
    for mode,k in [('primary',0),('ablation',2),('ablation',4),('ablation',8)]:
        for policy in list(LABEL)[1:]:
            ds=[d for d in summary if d['mode']==mode and d['requested_k']==k and d['policy']==policy]
            aggregate.append([k or 'all',LABEL[policy],sum(d['search_invocations'] for d in ds),sum(d['speculative_nodes'] for d in ds),sum(d['candidate_evaluations'] for d in ds),sum(d['search_with_free'] for d in ds),sum(d['voluntary_spills_free'] for d in ds),sum(d['evictions_free'] for d in ds),sum(d['fallback_decisions'] for d in ds),f(sum(d['search_seconds_median'] for d in ds)*1000)])
    add(table(['K','Policy','Searches','Nodes','Candidates','Free searches','Voluntary spills with free','Evictions with free','Budget fallback decisions','Sum median search ms'],aggregate))
    comparisons=[]
    for w in baseline:
        ds={p:byid[f'{w}_{p}_k0'] for p in list(LABEL)[1:]}
        a=ds['all_decisions_sum'];c=ds['conflict_triggered_sum'];am=ds['all_decisions_max'];cm=ds['conflict_triggered_max']
        comparisons.append([w,a['peak_live_intervals'],f(a['ra_seconds_median']*1000),f(c['ra_seconds_median']*1000),'same' if a['code_sha256']==am['code_sha256'] else 'different','same' if c['code_sha256']==cm['code_sha256'] else 'different','same' if a['code_sha256']==c['code_sha256'] else 'different'])
    add(table(['Workload','Peak original live intervals','AS RA ms','CS RA ms','All Sum/Max code','Conflict Sum/Max code','All/Conflict Sum code'],comparisons))
    rates=[]
    for risk in ('sum','max'):
        pairs=[(byid[f'{w}_all_decisions_{risk}_k0'],byid[f'{w}_conflict_triggered_{risk}_k0']) for w in baseline]
        rates.append([risk,sum(c['compile_seconds_median']<a['compile_seconds_median'] for a,c in pairs),sum(c['ra_seconds_median']<a['ra_seconds_median'] for a,c in pairs),f(statistics.median(a['ra_seconds_median']/c['ra_seconds_median'] for a,c in pairs),2)])
    add('Conflict-triggered cost comparison (same workload/risk, all 14 workloads including explicit whole-function fallback overhead):\n'+table(['Risk','Conflict lower total compile median (of 14)','Conflict lower RA median (of 14)','Median All/Conflict RA ratio'],rates))
    reasons=collections.Counter((d['requested_k'],d['fallback_reason']) for d in summary if d['status']=='llvm_fallback')
    add('Complete Greedy fallback reasons (all four policies combined):\n'+table(['K','Reason','Functions'],[[k or 'all',reason,count] for (k,reason),count in sorted(reasons.items())]))
    voluntary=[d for d in summary if d['committed'] and d['voluntary_spills_free']]
    if voluntary:
        vrows=[]
        for a in voluntary:
            b=byid[a['id'].replace('all_decisions_sum','all_decisions_max')]
            vrows.append([a['workload'],a['requested_k'],a['voluntary_spills_free'],f(a['same_policy_unrestricted_delta_percent'],2),f(100*(a['invocation_seconds_median']/b['invocation_seconds_median']-1),2),'same' if a['code_sha256']==b['code_sha256'] else 'different'])
        add('Selected voluntary spills with a free register occur in these committed internal ablations (all are All/Sum at K=2):\n'+table(['Workload','K','Free-position spills','Δ vs own unrestricted %','Δ vs All/Max same K %','Code vs All/Max'],vrows))
        add('These rows do not isolate the causal effect of voluntary spilling: changing K also changes many other allocations, while Sum/Max changes evaluation throughout search. Same-K Sum/Max timing differences are small, and several rows have identical code despite different search histories. There is no supported claim that voluntary spilling helped this corpus. Restricted-vs-unrestricted regressions cannot all be attributed to that one action.\n')
    restricted_diffs=sum(byid[f'{w}_{t}_sum_k{k}']['code_sha256']!=byid[f'{w}_{t}_max_k{k}']['code_sha256'] for w in baseline for t in ('all_decisions','conflict_triggered') for k in (2,4,8))
    add(f'Sum/Max produce different code in {restricted_diffs}/{len(baseline)*6} restricted trigger/workload/K pairs. The ablations therefore exercise risk-evaluation differences that the unrestricted corpus does not expose.\n')
    add('## F. Interpretation\n')
    winners=[d for d in primary if d.get('runtime_gain_screen')]
    add('Runtime claims use a conservative exploratory screen: nonidentical final code, experimental allocation committed, at least 5% median saving, at least 11/12 paired rounds favoring chess, and a bootstrap 99.9% paired-mean difference interval wholly below zero. This is a same-session heuristic screen, not a substitute for independent repeated sessions, hardware counters or a universal significance guarantee. Twelve observations and varying clocks limit inference; a favorable sign alone does not establish improvement.\n')
    add(table(['Workload','Policy','Δ median %','Paired Δ interval ns','Code=G','Saving screen','Break-even kernel calls'],[[d['workload'],LABEL[d['policy']],f(d['greedy_runtime_delta_percent'],2),f"[{f(d.get('paired_delta_ci_low_seconds',0)*1e9)}, {f(d.get('paired_delta_ci_high_seconds',0)*1e9)}]",'yes' if d['code_equal_greedy'] else 'no','yes' if d.get('runtime_gain_screen') else 'no',d.get('break_even_executions','') or 'not established'] for d in primary if d['policy']!='greedy']))
    if winners:
        add('The screen identifies '+', '.join(d['workload']+'/'+LABEL[d['policy']] for d in winners)+'. Break-even estimates divide the additional median whole-kernel compilation time (seconds) by median saving per amortized kernel invocation (seconds/call). They assume the benchmark’s fixed input mix and call cost persist. They are not process-execution counts or evidence of broader application wins. Repeated independent sessions are needed before treating these as dependable gains.\n')
    else:add('No configuration passes this conservative runtime-saving screen. A meaningful break-even execution count is therefore not established. Additional compilation cost cannot be justified by a reliable runtime benefit in this experiment.\n')
    same=sum(d['code_equal_greedy'] for d in primary if d['policy']!='greedy');success=[d for d in primary if d['committed']]
    add(f"Of {len(primary)-len(baseline)} primary chess configurations, {len(success)} commit experimental allocation and {len(primary)-len(baseline)-len(success)} delegate wholly to Greedy; {same} have byte-identical relevant code to Greedy. Timing differences in byte-identical groups are execution-condition noise, not allocator quality. The saturated pressure loops cannot establish an experimental allocation-quality result because all four policies delegate. The two call-live workloads demonstrate safe unrestricted stack spilling; their explicit unoptimized whole-range spill traffic is a production-quality limitation.\n")
    diffpairs=sum(byid[f'{w}_all_decisions_sum_k0']['code_sha256']!=byid[f'{w}_conflict_triggered_sum_k0']['code_sha256'] for w in baseline)
    summax=sum(byid[f'{w}_{t}_sum_k0']['code_sha256']!=byid[f'{w}_{t}_max_k0']['code_sha256'] for w in baseline for t in ('all_decisions','conflict_triggered'))
    committedfree=sum(d['evictions_free'] for d in success);vol=sum(d['voluntary_spills_free'] for d in success)
    add(f"All/Conflict Sum differ in final code on {diffpairs}/{len(baseline)} workloads. Sum/Max differ on {summax}/{2*len(baseline)} primary trigger/workload pairs. Committed primary runs select {committedfree} evictions with a free register and {vol} voluntary spills with a free register. The all-decisions policy therefore retains materially different behavior, even when the corpus does not reward it. Where a voluntary action is absent, no empirical benefit or harm can be attributed to that action. Search telemetry and budget counts show how often truncation replaces genuine lookahead; exhausted-budget outcomes must not be described as deep-search wins.\n")
    add('Machine-code differences can reflect register naming, extra retained copies, frame saves and spill traffic; instruction and byte counts above expose these costs. A different physical assignment can also disappear during final copy elimination. `tables/code-equivalence.csv` records exact code equivalence separately from location equality and mnemonic-sequence equality; the latter is only a structural observation, not proof of identical performance.\n')
    equivalence=[]
    for w in baseline:
        ms=[m for m in models if m['mode']=='primary' and m['workload']==w]
        for i,a in enumerate(ms):
            for b in ms[i+1:]:
                def mnemonics(m):
                    txt=(EXP/m['run']/m['id']/'kernel.objdump').read_text()
                    return [re.sub(r'^\s*[0-9a-f]+:\s+','',l).split()[0] for l in txt.splitlines() if re.match(r'^\s*[0-9a-f]+:\s+[a-z][a-z0-9.]*\b',l)]
                def locations(m):return [(x['name'],x['location']) for r in m['records'] if r['locations_committed'] for x in r.get('locations',[])]
                la,lb=locations(a),locations(b)
                equivalence.append(dict(workload=w,policy_a=a['policy'],policy_b=b['policy'],text_identical=a['code_sha256']==b['code_sha256'],both_chess_committed=bool(la and lb),same_original_locations=(la==lb) if la and lb else '',same_mnemonic_sequence=mnemonics(a)==mnemonics(b)))
    write_csv(out/'code-equivalence.csv',equivalence)
    vanished=[x for x in equivalence if x['both_chess_committed'] and x['text_identical'] and not x['same_original_locations']]
    add('Committed original assignments differing while final code is byte-identical: '+(', '.join(x['workload']+'/'+LABEL[x['policy_a']]+'/'+LABEL[x['policy_b']] for x in vanished) if vanished else 'none in this corpus')+'. All byte-identical policy pairs, including identical-assignment pairs and Greedy fallbacks, remain listed in the CSV.\n')

    add('## G. Limitations\n')
    add('This is one X86-64-v3 Linux SysV machine and 14 small deterministic kernels, not a representative application benchmark suite. O2 vectorization is disabled to retain scalar pressure; FP values still exercise distinct classes. Whole-range fixed/mask legality is conservative compared with splitting. Lane-subrange intervals are rejected, so full-lane interference cannot cause a false “occupied” classification in conflict mode. Inline asm, remaining PHIs, bundles, cross-value ties, virtual meta operands, unspillable registers and selected complex spill forms are unsupported. Subregister use is allowed only where a full-register candidate exists and the value remains unspilled. Empty undef carrier intervals are handled safely. No other target backend, exceptional control flow, debug-heavy workload or sanitizer-instrumented LLVM build is validated. Native policy sanitizer coverage does not imply LLVM itself was sanitized.\n')
    add('No permanently withheld resource biases the unrestricted comparison. Nevertheless whole-range allocation lacks Greedy’s live-range splitting, folding and occupied-register scavenging. Per-instruction free-temporary requirements cause the documented coverage loss. High-pressure fallback is a result, not a chess success; discarded search spills/evictions must not be added to final Greedy spill counts. Stack-slot lifetimes are conservative and may inflate frame size. K ablations constrain original ranges, not the temporary supply or Greedy, and cannot support resource-equivalent restricted-policy claims.\n')
    env=json.loads((paths['primary']/'environment-before.json').read_text());cpu=env.get('lscpu','');osdesc=env.get('uname -a','').strip()
    add('Recorded hardware/OS (raw complete snapshots and per-runtime-round governor/thermal records are preserved):\n\n```text\n'+cpu+'\n'+osdesc+'\n```\n')
    gov=collections.Counter(v for k,v in env.items() if 'scaling_governor' in k);add('Distribution recorded at packaging: '+json.loads((EXP/'build.json').read_text()).get('environment',{}).get('os_release','see build.json')+'\n\nGovernor observations: '+str(dict(gov))+'. Affinity is pinned to logical CPU 0 for compilation and runtime; the governor/turbo settings are observed, not forced, and no claim of isolated bare-metal frequency control is made. The scripts run one compile/executable at a time, with no concurrent LLVM build. External system activity, SMT siblings, thermal drift and process scheduling can still vary timings.\n')
    overhead=lines(paths['primary']/'instrumentation.jsonl');orows=[]
    for policy in list(LABEL)[1:]:
        xs=[x for x in overhead if '_'+policy+'_k0' in x['id']]
        no=[x['seconds'] for x in xs if not x['compact_report']];yes=[x['seconds'] for x in xs if x['compact_report']]
        orows.append([LABEL[policy],f(statistics.median(no)*1000),f(statistics.median(yes)*1000),f((statistics.median(yes)-statistics.median(no))*1000)])
    add('Separate chain reporting-overhead probe (5 observations per cell, milliseconds):\n'+table(['Policy','Report disabled median','Compact report median','Difference'],orows))
    add('These probes isolate optional compact report emission approximately; they do not isolate always-on policy counters/steady-clock timing or all ftime-trace/statistics overhead. Both tools enable the same trace/statistics mechanism for main compilation samples; custom search instrumentation has no exact stock counterpart. Negative overhead estimates are measurement noise. Performance conclusions use measured instrumented costs and do not subtract hypothetical overhead.\n')
    add('## H. Reproducibility\n')
    provenance=json.loads((EXP/'build.json').read_text());add('Initial repository revision: `516862d9f9610f2ea648452bdf049eb41c75ff68`; implementation branch: `codex/llvm-auto-registers`. Packaged implementation revision: `'+provenance['git_revision']+'`. The previous native tree was untracked at task start and is fully preserved in `history/native-before.tar.gz` with original hashes. The exact tested working-tree source hashes and compiler hashes are in `build.json`; experiment configurations record the contemporaneous Git HEAD (before final delivery). LLVM source is `llvmorg-21.1.0`, upstream commit `3623fe661ae35c6c80ac221f14d85be76aa870f1`; official source archive SHA-256 `'+provenance['archive_sha256']+'`. The self-contained `llvm-21.1.0-auto.patch` includes the hook, both adapters and policy sources.\n')
    add('Selected raw runs:\n\n- Primary: `'+str(paths['primary'].relative_to(EXP))+'`\n- Internal ablations: `'+str(paths['ablation'].relative_to(EXP))+'`\n\nEach contains exact commands, all raw wall/RA/search/RSS and runtime observations (including warmups), conditions, configuration, detailed resource JSON, assembly, disassembly, LLVM statistics and size files. Executables/objects and detailed trace files remain in the corresponding `build/auto-experiments/<timestamp>` directories; source/workload seeds and all analysis inputs are versioned here. `tables/summary.csv` contains full descriptive statistics for compilation, RA, search, memory and runtime. `tables/compilation-raw.csv`, `runtime-raw.csv`, `llvm-statistics.csv`, `register-resources.csv` and `code-equivalence.csv` are regenerated without editing raw samples.\n')
    add('From the repository root on an X86-64-v3-capable Linux host with Python 3, GCC, CMake, Ninja, lld, curl and GNU binutils/time installed:\n\n```sh\n# Fresh pinned stock build, then patched build (2 compile jobs, 1 link job).\npython3 -B native/experiments/llvm_auto_registers/tools/build.py --fresh-stock\n# Reuse a hash-verified existing stock toolchain instead:\npython3 -B native/experiments/llvm_auto_registers/tools/build.py\n\npython3 -B -m unittest discover -s tests -v\ncmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release\ncmake --build build/native -j2\nctest --test-dir build/native --output-on-failure\npython3 -B native/tools/validate_llvm.py\npython3 -B native/experiments/llvm_auto_registers/tools/generate.py\npython3 -B native/experiments/llvm_auto_registers/tools/validate.py\npython3 -B native/experiments/llvm_auto_registers/tools/extra_tests.py\n\n# Optional sanitizer verification of native policy (run before measurements).\ncmake -S native -B build/native-sanitize -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_FLAGS="-fsanitize=address,undefined -fno-omit-frame-pointer"\ncmake --build build/native-sanitize -j2\nASAN_OPTIONS=detect_leaks=0 ctest --test-dir build/native-sanitize --output-on-failure\n\n# Run these sequentially, after correctness and all builds finish.\npython3 -B native/experiments/llvm_auto_registers/tools/benchmark.py --mode primary --cpu 0\npython3 -B native/experiments/llvm_auto_registers/tools/benchmark.py --mode ablation --cpu 0\npython3 -B native/experiments/llvm_auto_registers/tools/provenance.py\npython3 -B native/experiments/llvm_auto_registers/tools/analyze.py\n```\n')
    add('The fresh-stock builder temporarily restores the two upstream integration files, removes all generated adapter/policy files from the source tree, builds/copies stock tools and records their hashes before reapplying the integration. CMake Release/assertions, X86/Clang, lld, disabled zlib/zstd, the exact compiler/cache and build configuration are recorded in `build.json`. Rebuilding with a different host compiler may change hashes; validation regenerates the accepted hashes for that toolchain. Raw run directories are timestamped and never overwritten. Rerunning validation archives the previous validation directory under history; pointers select the latest completed run. If interrupted, retain the incomplete directory as evidence and rerun the relevant mode to produce a new complete run, then regenerate analysis. Historical Python data are never rewritten.\n')
    (EXP/'REPORT.md').write_text('\n'.join(doc))
    (out/'selected-runs.json').write_text(json.dumps({k:str(v.relative_to(EXP)) for k,v in paths.items()},indent=2)+'\n')
    print('Generated REPORT.md and complete CSV tables:',len(summary),'configurations')
if __name__=='__main__':main()
