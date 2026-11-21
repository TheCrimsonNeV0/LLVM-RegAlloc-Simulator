#!/usr/bin/env python3
"""Python is the oracle only; the executable runner never imports/calls Python."""
import argparse
from copy import deepcopy
from contextlib import ExitStack
import builtins
from dataclasses import asdict, replace
import hashlib
import json
from pathlib import Path
import platform
import random
import subprocess
import sys
from unittest.mock import patch
from provenance import PYTHON_REVISION, verify_policy_source

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from cost_model import ExecutionCostTable, ExecutionProfile
from instruction import Instruction
from interference import build_interference_graph
from liveness import LiveInterval, analyze_liveness
from parser import parse_assembly
import search_allocator as policy_module
from search_allocator import SearchConfig, SearchEnvironment, SearchState, Move, search_allocate, BudgetExhausted


def vector(values):
    return ' '.join(map(str, [len(values), *values]))


def encode(graph, intervals, k, config, program=(), frequencies=None, costs=None,
           weights=None, penalties=None, state=None, op='run', move=None, active=False, cap=2):
    names = list(graph)
    ix = {name: i for i, name in enumerate(names)}
    frequencies = frequencies or [1.] * len(program)
    costs = costs or ExecutionCostTable()
    lines = ['CHESSRA1 ' + op,
             f'{len(names)} {k} {cap} {config.trigger} {config.risk} {config.depth} {config.width} '
             f'{config.quiescence_depth} {config.global_work_budget} {config.decision_work_budget} {int(config.symmetry_reduction)}']
    for r in names:
        v = intervals[r]
        lines.append(f'{json.dumps(r, ensure_ascii=False)} {v.start} {v.end} {vector(v.uses)} '
                     f'{vector([ix[n] for n in graph[r]])} '
                     f'{(weights or {}).get(r, 0)!r} {(penalties or {}).get(r, 0)!r}')
    lines.append(f'{costs.spill_store!r} {costs.spill_reload!r} {len(program)}')
    for ins, freq in zip(program, frequencies):
        lines.append(f'{ix[ins.dest] if ins.dest else -1} {freq!r} {vector([ix[s] for s in ins.sources])}')
    if state is not None:
        for values in ([(-1 if state.assignments[r] is None else int(state.assignments[r][1:]))
                         if r in state.assignments else -2 for r in names],
                       [ix[r] for r in state.assignments],
                       [ix[r] for _, _, r in sorted(state.queue)],
                       [state.eviction_counts[r] for r in names],
                       sorted(ix[r] for r in state.attempted), sorted(ix[r] for r in state.unresolved)):
            lines.append(vector(values))
        m = state.metrics
        lines.append(f'{m.allocation_attempts} {m.evictions} {m.retries}')
    if move is not None:
        lines.append(f'{int(move.physical[1:]) if move.physical else -1} '
                     f'{vector([ix[r] for r in move.victims])} 1 {int(active)}')
    return '\n'.join(lines) + '\n'


def native(runner, text):
    proc = subprocess.run([str(runner)], input=text, text=True, capture_output=True, check=True)
    return json.loads(proc.stdout)


def move_json(move, names):
    return dict(physical=int(move.physical[1:]) if move.physical else -1,
                victims=[names.index(r) for r in move.victims])


def state_json(state, names):
    return dict(assignments=[(-1 if state.assignments[r] is None else int(state.assignments[r][1:]))
                             if r in state.assignments else -2 for r in names],
                insertion_order=[names.index(r) for r in state.assignments],
                queue=[names.index(r) for _, _, r in sorted(state.queue)],
                eviction_counts=[state.eviction_counts[r] for r in names],
                attempted=sorted(names.index(r) for r in state.attempted),
                unresolved=sorted(names.index(r) for r in state.unresolved),
                allocation_attempts=state.metrics.allocation_attempts,
                evictions=state.metrics.evictions, retries=state.metrics.retries)


def ledger(expected, actual, label):
    for key, val in [('work', expected.work.counts), ('stats', asdict(expected.stats)),
                     ('search_spent', expected.work.search_spent), ('decision_spent', expected.work.decision_spent)]:
        assert val == actual[key], (label, key, val, actual[key])


def full(runner, program, k, config, frequencies=None, costs=None, audit=False, freeze=False, frozen_problem=None, cap=2):
    live = analyze_liveness(program)
    graph = build_interference_graph(live)
    intervals=live.intervals
    if frozen_problem is not None:
        graph,intervals=frozen_problem
    names = list(graph)
    events = []
    def record(kind, state=None, moves=(), scores=(), serials=()):
        blank = dict(assignments=[], insertion_order=[], queue=[], eviction_counts=[],
                     attempted=[], unresolved=[], allocation_attempts=0, evictions=0, retries=0)
        events.append(dict(kind=kind, state=state_json(state,names) if state is not None else blank,
                           moves=[move_json(m,names) for m in moves], scores=list(scores), serials=list(serials)))
    def wrapping(name, original):
        def wrapped(env, state, *args, **kwargs):
            result=original(env,state,*args,**kwargs)
            if name in ('actions','ordered_moves'):
                record('ordered' if name=='ordered_moves' else 'actions',state,result)
            elif name=='evaluate': record('evaluate',state,scores=[result])
            elif name=='transaction': record('transaction',result,[args[0]])
            elif name=='select': record('select',result[0],[result[1]])
            return result
        return wrapped
    def sorted_capture(values, *args, **kwargs):
        result=builtins.sorted(values,*args,**kwargs)
        if result and isinstance(result[0],tuple) and len(result[0])==5:
            kept=result[:config.width]
            record('retain',moves=[e[4] for e in kept],scores=[e[0] for e in kept],serials=[e[1] for e in kept])
        return result
    with ExitStack() as stack:
        if audit:
            for name in ('actions','ordered_moves','evaluate','transaction','select'):
                stack.enter_context(patch.object(SearchEnvironment,name,wrapping(name,getattr(SearchEnvironment,name))))
            stack.enter_context(patch.object(policy_module,'sorted',sorted_capture,create=True))
        reference = search_allocate(graph, k, intervals, program=program, config=config,
                                    execution_profile=ExecutionProfile(frequencies) if frequencies else None,
                                    execution_costs=costs, max_evictions_per_register=cap)
    frozen = encode(graph, intervals, k, config, program, frequencies, costs, op='audit' if audit else 'run',cap=cap)
    actual = native(runner, frozen)
    trace = [dict(action=d.action, reg=names.index(d.register),
                  move=move_json(Move(d.physical_register, d.evicted), names)) for d in reference.trace]
    assert actual['trace'] == trace, ('trace', config, trace, actual['trace'])
    assert actual['state']['assignments'] == [int(reference.assignments[r][1:])
                    if reference.assignments[r] else -1 for r in names], ('assignment', config)
    for key in ('allocation_attempts', 'evictions', 'retries'):
        assert actual['state'][key] == getattr(reference.metrics, key), (key, config)
    assert actual['work'] == reference.work.counts, ('work', config, reference.work.counts, actual['work'])
    assert actual['stats'] == asdict(reference.search), ('stats', config, asdict(reference.search), actual['stats'])
    assert actual['search_spent'] == reference.work.search_spent
    assert actual['decision_spent'] == reference.work.decision_spent
    if audit:
        assert actual['events'] == events, ('audit', config, next(((i,a,b) for i,(a,b) in enumerate(zip(actual['events'],events)) if a!=b), ('length',len(actual['events']),len(events))))
        # Small checked-in artifacts can be replayed by C++ with no Python process.
    if audit and freeze:
        out=ROOT/'native/tests/fixtures'
        out.mkdir(parents=True,exist_ok=True)
        name=f'{config.trigger}_{config.risk}_d{config.depth}_g{config.global_work_budget}'
        (out/(name+'.input')).write_text(frozen)
        (out/(name+'.expected.json')).write_text(json.dumps(actual,sort_keys=True,indent=2)+'\n')
    return actual


def state_case(runner, graph, weights, penalties, k, assignments, pending, config, attempts=(), unresolved=(), starts=None, counts=None):
    names = list(graph)
    intervals = {r: LiveInterval(r, (starts or {}).get(r,i), (starts or {}).get(r,i), []) for i, r in enumerate(graph)}
    state = SearchState(assignments, [(1, intervals[r].start, r) for r in pending],
                        dict.fromkeys(graph, 0) | (counts or {}), set(attempts), set(unresolved))
    state.queue.sort()
    def env():
        return SearchEnvironment(graph, intervals, tuple(f'R{i}' for i in range(k)), weights, penalties, config, 2)
    def encoded(op, **kw):
        return encode(graph, intervals, k, config, weights=weights, penalties=penalties,
                      state=state, op=op, **kw)
    for op in (('evaluate', 'actions', 'ordered', 'select') if state.queue else ('evaluate',)):
        e = env()
        actual = native(runner, encoded(op))
        before = deepcopy(state)
        if op == 'evaluate':
            assert actual['score'] == e.evaluate(state), (op, actual)
        elif op in ('actions', 'ordered'):
            moves = e.actions(state, state.queue[0][2]) if op == 'actions' else e.ordered_moves(state)
            assert actual['moves'] == [move_json(m, names) for m in moves], (op, actual)
        else:
            child, move = e.select(state)
            assert actual['state'] == state_json(child, names), (op, actual, state_json(child, names))
            assert actual['move'] == move_json(move, names)
        assert state == before
        ledger(e, actual, op)
    if not state.queue:
        return
    # Valid siblings, illegal stale/unknown/spill moves, interrupted private children.
    for move in env().actions(state, state.queue[0][2]) + [Move('R99'), Move(None, (names[0],)), Move('R0',(names[0],))]:
        for active in (False, True):
            e = env(); before = deepcopy(state)
            actual = native(runner, encoded('transaction', move=move, active=active))
            if active:
                try:
                    e.work.begin(config)
                except BudgetExhausted:
                    continue
            try:
                child = e.transaction(state, move, speculative=True)
                assert actual['state'] == state_json(child, names)
            except BudgetExhausted:
                assert actual['budget_exhausted']
            except ValueError:
                assert actual['illegal']
            finally:
                e.work.active = False
            assert state == before
            assert actual['parent'] == state_json(before, names)
            ledger(e, actual, 'transaction')


def generated(seed):
    rng = random.Random(seed)
    p = []
    names = []
    for i in range(rng.randint(2, 12)):
        r = f'v{(i*7)%13}'
        if names and rng.random() < .75:
            src = tuple(rng.choice(names) for _ in range(2))
            p.append(Instruction('ADD', r, src))
        else:
            p.append(Instruction('INPUT', r, ()))
        names.append(r)
        if rng.random() < .3:
            p.append(Instruction('OUTPUT', None, (rng.choice(names),)))
    for r in rng.sample(names, rng.randint(1,len(names))):
        p.append(Instruction('OUTPUT', None, (r,)))
    return p


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--runner', type=Path, default=ROOT/'build/native/chessra_runner')
    ap.add_argument('--depth', type=int, default=2)
    ap.add_argument('--freeze-fixtures', action='store_true', help='Explicitly regenerate checked-in fixtures; use PYTHONHASHSEED=0')
    ap.add_argument('--generated', type=int, default=30)
    ap.add_argument('--output', type=Path, default=ROOT/'native/results/differential.json')
    args = ap.parse_args()
    verify_policy_source()
    checks = 0
    paths = [ROOT/'program.asm', *sorted((ROOT/'benchmark_results/default/workloads').glob('*.asm')),
             *sorted((ROOT/'benchmark_results/diagnostic/workloads').glob('*.asm'))]
    # Calibration n512 is a large oracle calibration, not a small allocation fixture.
    paths = [p for p in paths if 'calibration_' not in p.name]
    programs = [parse_assembly(p) for p in paths] + [generated(i) for i in range(args.generated)] + [[]]
    for trigger in ('all_decisions', 'conflict_triggered'):
        for risk in ('sum', 'max'):
            config = SearchConfig(trigger=trigger, risk=risk, depth=args.depth)
            for i, program in enumerate(programs):
                full(args.runner, program, 1+i%4, config, audit=i==0, freeze=args.freeze_fixtures); checks += 1
            for i in range(5):
                p = generated(100+i)
                freq = [(.1, .2, 1e-10, 2.5, 1e10)[j%5] for j in range(len(p))]
                full(args.runner, p, 2, config, freq, ExecutionCostTable(.3,1.7)); checks += 1
            for budget in (0, 1, 10, 40, 70, 100, 999, 1000, 9999, 10000):
                full(args.runner, programs[0], 2, replace(config, global_work_budget=budget, decision_work_budget=budget), audit=budget in (1,999), freeze=args.freeze_fixtures); checks += 1
                for g,w,c,k,a,q in [
                    ({'a':{'c'},'b':{'c'},'c':{'a','b'}}, {'a':.4,'b':.5,'c':1}, {'a':3.,'b':4.,'c':10.},1,{'a':'R0','b':'R0'},['c']),
                    ({'a':{'c'},'y':{'c'},'c':{'a','y'}}, {'a':.5,'y':2.,'c':1.}, {'a':3.,'y':8.,'c':5.},2,{'a':'R0','y':'R1'},['c']),
                    ({'v2':set(),'v10':set()}, {'v2':1.,'v10':1.},{'v2':2.,'v10':2.},3,{},['v2','v10']),
                ]:
                    state_case(args.runner,g,w,c,k,a,q,replace(config,global_work_budget=max(budget,1),decision_work_budget=max(budget,1)),attempts=a)
                    checks += 1
            for changed in (dict(symmetry_reduction=False),dict(width=1),dict(quiescence_depth=0),dict(depth=3)):
                full(args.runner,programs[0],2,replace(config,**changed)); checks+=1
            for incoming,capcount in ((.9,0),(1.,2),(1.,0)):
                state_case(args.runner,{'a':{'c'},'b':{'c'},'c':{'a','b'}},
                           {'a':.4,'b':.5,'c':incoming},{'a':3.,'b':4.,'c':10.},1,
                           {'a':'R0','b':'R0'},['c'],config,attempts=['a','b'],counts={'a':capcount})
                checks+=1
            state_case(args.runner,{'v2':set(),'v10':set()},{'v2':1.,'v10':1.},{'v2':2.,'v10':2.},
                       3,{},['v2','v10'],config,starts={'v2':0,'v10':0}); checks+=1
            # Quiescence must stop when an unrelated higher-priority value is scheduled.
            state_case(args.runner,{'a':{'c'},'y':{'c'},'c':{'a','y'},'p':set()},
                       {'a':.5,'y':2.,'c':1.,'p':1.},{'a':3.,'y':8.,'c':5.,'p':1.},2,
                       {'a':'R0','y':'R1'},['c','p'],replace(config,depth=1),attempts=['a','y'],
                       starts={'a':10,'y':1,'c':2,'p':5}); checks+=1
            state_case(args.runner,{'a':{'b','c'},'b':{'a'},'c':{'a'},'z':set()},
                       {'a':10.,'b':1.,'c':1.,'z':1.},{'a':20.,'b':2.,'c':3.,'z':7.},1,
                       {'a':'R0','z':None},['b','c'],config,unresolved=['b','c']); checks+=1
            state_case(args.runner,{'a':set(),'b':set(),'c':set()},
                       {'a':1.,'b':1.,'c':1.},{'a':.1,'b':.2,'c':.3},1,
                       {'a':None,'b':None,'c':None},[],config); checks+=1
            print(f'passed {trigger}/{risk}, depth={args.depth}', flush=True)
    report = dict(status='passed',depth=args.depth, top_level_cases=checks, program_fixtures=len(programs),
                  python=platform.python_version(), revision=PYTHON_REVISION)
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report))
if __name__ == '__main__':
    main()
