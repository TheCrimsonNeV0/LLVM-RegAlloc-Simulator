#!/usr/bin/env python3
"""Publication views of saved observations; no compiler or benchmark is invoked."""
from pathlib import Path
import argparse,collections,hashlib,json,math,os,random,statistics
from support import ROOT,EXP,sha,StudyError
from analyze import summarize,write_csv
from publication_data import DATASET,verify

DEPTH={1:'o',2:'s',3:'^'}
WIDTH={1:'#0072B2',2:'#E69F00',3:'#009E73',5:'#CC79A7'}  # Okabe–Ito palette
WORKLOADS=('pressure_6','pressure_14','pressure_28')
POLICIES=('conflict_sum_forced','conflict_max_forced')
SEED=611213

def supports_publication(cfg,rows):
    expected={(w,p,d,b,2) for w in WORKLOADS for p in POLICIES for d in DEPTH for b in WIDTH}
    actual={(r['workload'],r['policy'],r['depth'],r['width'],r['quiescence']) for r in rows if r['trigger']}
    baselines=[r['workload'] for r in rows if not r['trigger']]
    return cfg.get('preset')=='full' and len(rows)==75 and actual==expected and sorted(baselines)==sorted(WORKLOADS)

def mean_ci(values,iterations=10000):
    if not values:return None,None
    if len(values)==1:return None,None
    rng=random.Random(SEED);n=len(values)
    boot=sorted(sum(rng.choices(values,k=n))/n for _ in range(iterations))
    return boot[int(iterations*.025)],boot[int(iterations*.975)-1]

def pareto(rows):
    """Empirical non-dominance: minimize both compilation and execution means."""
    good=[r for r in rows if r['completion_status']=='complete' and r['compile_seconds_mean'] and r['runtime_seconds_mean']]
    return {r['id'] for r in good if not any(
        a['compile_seconds_mean']<=r['compile_seconds_mean'] and
        a['runtime_seconds_mean']<=r['runtime_seconds_mean'] and
        (a['compile_seconds_mean']<r['compile_seconds_mean'] or a['runtime_seconds_mean']<r['runtime_seconds_mean'])
        for a in good)}

def selections(rows):
    selected=collections.OrderedDict()
    def add(r,role):
        selected.setdefault(r['id'],dict(row=r,roles=[]))['roles'].append(role)
    for r in rows:
        if r['policy']=='greedy':add(r,'Stock Greedy')
    for policy in POLICIES:
        ds=[r for r in rows if r['policy']==policy]
        for r in ds:
            if r['control']:add(r,'Original control')
    for policy in POLICIES:
        ds=[r for r in rows if r['policy']==policy]
        good=[r for r in ds if r['completion_status']=='complete' and r['runtime_seconds_mean']]
        if good:add(min(good,key=lambda r:(r['runtime_seconds_mean'],r['id'])),'Exploratory best observed')
    return list(selected.values())

def tradeoff_text(rows,prefix='publication/figures'):
    """Report prose takes values from generated point data, never copied numbers."""
    lookup={r['id']:r for r in rows}
    a=lookup['pressure_14_conflict_max_forced_d1_w2_q2'];g=lookup['pressure_14_greedy'];control=lookup['pressure_14_conflict_max_forced_d2_w3_q2'];h=lookup['pressure_28_conflict_sum_forced_d3_w5_q2']
    return f'''## Compilation–Execution Tradeoff

![Compilation cost versus runtime improvement]({prefix}/A_compilation_runtime_tradeoff.png)

Positive Y values mean reductions in execution time: `100 × (1 − chess mean / Greedy mean)`.
The log X axis is the whole-TU compilation cost factor over same-session Greedy.
Shapes identify depth, colors width, diamonds the original controls, and black
outlines empirical Pareto points including Greedy. Whiskers are descriptive paired
95% mean-improvement intervals. The six panels retain all 72 hybrid configurations,
including regressions; code-identical control comparisons are annotated.

The observed pressure_14 Max d1/w2 result is {a['runtime_seconds_mean']*1e9:.3f} ns/call versus
Greedy {g['runtime_seconds_mean']*1e9:.3f}: {a['improvement_percent']:.3f}% mean time reduction,
at {a['compile_seconds_mean']*1000:.3f} ms compilation versus {g['compile_seconds_mean']*1000:.3f} ms
({a['compile_ratio']:.3f}×). Its d2/w3 control takes {control['runtime_seconds_mean']*1e9:.3f} ns/call and
{control['compile_seconds_mean']*1000:.3f} ms compilation. Thus shallower search can be competitive;
larger depth/width does not monotonically improve runtime. Max's selected minimum
is stronger here than Sum's selected minimum, but neither policy uniformly dominates
the other across the matrix. The pressure_6 plots retain observed regressions and
many code-identical cells; those timing differences are not allocator effects.

At pressure_28, Sum d3/w5 costs {h['compile_seconds_mean']:.3f} seconds to compile
({h['compile_ratio']:.1f}× Greedy) for a {h['improvement_percent']:.3f}% mean execution-time reduction.
This very large additional search cost does not establish a benefit over its
d2/w3 control in this session; the existing paired control interval includes zero.
The moderate-pressure cells show larger observed gains; more search is not a
general route to better machine code. Sum/Max and depth/width can alter register
selection, splitting and spills, while instruction counts alone do not rank runtime.

Compilation is a one-time translation-unit cost in milliseconds/seconds. Runtime
here is nanoseconds per **amortized kernel call**, not per compiler invocation or
executable launch. Amortization therefore needs additional compilation seconds
divided by supported per-call saving seconds; the existing conservative break-even
screen and numerical tables remain unchanged. A large percent increase in compile
cost cannot be cancelled by subtracting a runtime percentage.

These are exploratory selections on one session with many comparisons, not
independently confirmed best settings. Mean-based intervals are not multiplicity
corrected; empirical Pareto membership is point-estimate dominance rather than
statistical dominance. New independent sessions are needed for confirmation.

[Vector PDF]({prefix}/A_compilation_runtime_tradeoff.pdf) ·
[Figure captions, B–D and methods](publication/README.md) ·
[Immutable paired observations](datasets/exp3-full-v1/README.md).

'''

def prepare(source,summary=None):
    cfg,rows,cs,rs=summary or summarize(source)
    runtime=collections.defaultdict(list);compile_=collections.defaultdict(list)
    for r in rs:
        if r.get('status')=='passed' and r['returncode']==0 and r['sample']>=0:runtime[r['id']].append(r['runtime_seconds']/r['repetitions'])
    for r in cs:
        if r.get('status')=='passed' and r['returncode']==0:compile_[r['id']].append(r['compile_seconds'])
    for r in rows:
        r['runtime_ci95_low'],r['runtime_ci95_high']=mean_ci(runtime[r['id']])
        r['compile_ci95_low'],r['compile_ci95_high']=mean_ci(compile_[r['id']])
        r['compile_ratio']=1+r['greedy_compile_overhead_percent']/100 if r.get('greedy_compile_overhead_percent') is not None else None
        r['improvement_percent']=-r['greedy_mean_delta_percent'] if r.get('greedy_mean_delta_percent') is not None else None
        r['improvement_ci95_low']=-r['greedy_ci95_high_percent'] if r.get('greedy_ci95_high_percent') is not None else None
        r['improvement_ci95_high']=-r['greedy_ci95_low_percent'] if r.get('greedy_ci95_low_percent') is not None else None
    return cfg,rows

def render(source=DATASET,dest=None,prepared=None):
    os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'build/depth-width-matplotlib'))
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    import matplotlib.colors as colors
    from matplotlib.lines import Line2D
    from matplotlib.patches import Rectangle
    from matplotlib.ticker import FuncFormatter,LogLocator
    from matplotlib.backends.backend_pdf import PdfPages
    import numpy as np
    plt.rcParams.update({'font.family':'DejaVu Sans','font.size':11,'axes.titlesize':12,
        'axes.labelsize':11,'legend.fontsize':10,'svg.fonttype':'none','svg.hashsalt':'chess-exp3-publication-v1',
        'pdf.fonttype':42,'ps.fonttype':42,'axes.spines.top':False,'axes.spines.right':False})
    source=Path(source).resolve();dest=Path(dest or source/'figures/publication').resolve();dest.mkdir(parents=True,exist_ok=True)
    if (source/'MANIFEST.json').exists():verify(source)
    cfg,rows=prepare(source,prepared)
    if not supports_publication(cfg,rows):raise StudyError('Publication A-D views require the predefined 75-case full study. Use run.py --analyze-only for smoke, pilot or custom matrices.')
    files=[];decisions=[]
    book=PdfPages(dest/'ALL_FIGURES.pdf',metadata={'Title':'LLVM depth-width ablation: publication figures','Creator':'Experiment 3 publication_figures.py','CreationDate':None,'ModDate':None})
    def save(fig,name):
        for ext in ('png','pdf','svg'):
            metadata={'Creator':'Experiment 3 publication_figures.py'}
            if ext=='pdf':metadata.update(CreationDate=None,ModDate=None)
            if ext=='svg':metadata={'Date':None,'Creator':'Experiment 3 publication_figures.py'}
            target=dest/(name+'.'+ext);fig.savefig(target,dpi=300,metadata=metadata);files.append(target.name)
        book.savefig(fig)
        plt.close(fig)
    def fmt(ax):
        ax.set_xscale('log');ax.grid(axis='both',alpha=.16,zorder=0)
        ax.xaxis.set_major_formatter(FuncFormatter(lambda v,_:f'{v:g}'))
        ax.xaxis.set_minor_formatter(plt.NullFormatter())
    def cost_ticks(ax):
        lo,hi=ax.get_xlim()
        candidates=[a*10**e for e in range(-3,8) for a in (1,2,5)] if hi/lo<10 else [10**e for e in range(-3,8)]
        ax.set_xticks([v for v in candidates if lo<=v<=hi]);ax.xaxis.set_major_formatter(FuncFormatter(lambda v,_:f'{v:g}'));ax.xaxis.set_minor_formatter(plt.NullFormatter())
    def legend(fig,policies=False):
        handles=[Line2D([],[],marker=m,color='0.35',ls='none',label=f'Depth {d}') for d,m in DEPTH.items()]
        handles += [Line2D([],[],marker='o',color=c,ls='none',label=f'Width {w}') for w,c in WIDTH.items()]
        handles += [Line2D([],[],marker='*',color='black',ls='none',markersize=10,label='Stock Greedy'),
                    Line2D([],[],marker='D',mfc='none',mec='black',ls='none',markersize=9,label='d2/w3 control')]
        if policies:handles += [Line2D([],[],marker='o',mfc='0.4',mec='0.4',ls='none',label='Sum (filled)'),Line2D([],[],marker='o',mfc='white',mec='0.4',ls='none',label='Max (open)')]
        else:handles += [Line2D([],[],marker='o',mfc='white',mec='black',mew=2,ls='none',label='Empirical Pareto')]
        if policies:fig.legend(handles=handles,loc='lower center',ncol=6,frameon=False,bbox_to_anchor=(.5,.015),fontsize=9)
        else:
            for group,y in [(handles[:3],.082),(handles[3:7],.047),(handles[7:],.012)]:fig.legend(handles=group,loc='lower center',ncol=len(group),frameon=False,bbox_to_anchor=(.5,y),fontsize=10)
    def mark(ax,r,x,y,front=False,open_=False):
        if not r['trigger']:ax.scatter(x,y,marker='*',s=130,color='black',zorder=7);return
        c=WIDTH[r['width']]
        ax.scatter(x,y,marker=DEPTH[r['depth']],s=65,facecolor='white' if open_ else c,
                   edgecolor=c if open_ else ('black' if front else 'white'),linewidth=2 if front else 1.2,zorder=5)
        if front and open_:ax.scatter(x,y,marker=DEPTH[r['depth']],s=110,facecolor='none',edgecolor='black',lw=1,zorder=4)
        if r['control']:ax.scatter(x,y,marker='D',s=190,facecolor='none',edgecolor='black',lw=1.5,zorder=6)
    def err(ax,r,x,y,relative=False):
        lo=r['improvement_ci95_low'] if relative else r['runtime_ci95_low']*1e9 if r['runtime_ci95_low'] is not None else None
        hi=r['improvement_ci95_high'] if relative else r['runtime_ci95_high']*1e9 if r['runtime_ci95_high'] is not None else None
        if lo is not None:ax.errorbar(x,y,yerr=[[max(0,y-lo)],[max(0,hi-y)]],fmt='none',ecolor='0.45',elinewidth=.8,capsize=2,alpha=.55,zorder=2)
    def label(ax,r,x,y,offset):
        txt='Greedy' if not r['trigger'] else f'd{r["depth"]}/w{r["width"]}'
        if r.get('control_code_equal') and not r['control']:txt+=' =control code'
        ax.annotate(txt,(x,y),xytext=offset,textcoords='offset points',fontsize=10,
                    arrowprops={'arrowstyle':'-','color':'0.5','lw':.6},zorder=8)
    bywork={w:[r for r in rows if r['workload']==w] for w in WORKLOADS}
    good=[r for r in rows if r['completion_status']=='complete']
    low=min([r['improvement_ci95_low'] for r in good if r['improvement_ci95_low'] is not None]+[-1])-1.5
    high=max([r['improvement_ci95_high'] for r in good if r['improvement_ci95_high'] is not None]+[1])+2
    # A: within-workload axes match across policies; improvement scale matches all panels.
    fig,axes=plt.subplots(3,2,figsize=(8,10.4),sharey=True)
    for i,w in enumerate(WORKLOADS):
        group=bywork[w];g=next(r for r in group if not r['trigger'])
        xmax=max(r['compile_ratio'] or 1 for r in group)*1.65
        for j,p in enumerate(POLICIES):
            ax=axes[i,j];ds=[r for r in group if r['policy']==p];front=pareto([g,*ds]);fmt(ax)
            ax.set_xlim(.83,xmax);ax.set_ylim(low,high);ax.axhspan(0,high,color='#009E73',alpha=.035);ax.axhspan(low,0,color='#D55E00',alpha=.04);ax.axhline(0,c='0.4',lw=.7)
            ax.set_xticks([v for v in (1,2,5) if v<xmax] if xmax<10 else [v for v in (1,10,100,1000,10000) if v<xmax])
            for r in [g,*ds]:
                if r['completion_status']!='complete':continue
                x,y=r['compile_ratio'],r['improvement_percent'];err(ax,r,x,y,True);mark(ax,r,x,y,r['id'] in front)
                decisions.append(dict(id=r['id'],panel_policy=p,pareto=r['id'] in front))
            visible=[r for r in ds if r['completion_status']=='complete']
            for r,off in [(g,(7,7))]+[(r,(-35,-22)) for r in visible if r['control']]:label(ax,r,r['compile_ratio'],r['improvement_percent'],off)
            if visible:
                best=min(visible,key=lambda r:(r['runtime_seconds_mean'],r['id']));expensive=max(visible,key=lambda r:r['compile_seconds_mean'])
                for role,r,off in [('runtime',best,(5,8)),('cost',expensive,(-34,-18))]:
                    if role=='cost' and (w!='pressure_28' or p!=POLICIES[0]):continue
                    if not r['control'] and (r is expensive or not r.get('control_code_equal')):label(ax,r,r['compile_ratio'],r['improvement_percent'],off)
            n=sum(bool(r.get('control_code_equal')) and not r['control'] for r in visible)
            ax.text(.02,.035,f'{n}/{max(0,len(visible)-1)} non-control cells = control code' if len(ds)==12 and len(visible)==len(ds) else f'{len(visible)}/{len(ds)} complete; {n} = control code',transform=ax.transAxes,fontsize=9,color='0.35')
            ax.set_title(f'{w} · {"Sum" if j==0 else "Max"}');ax.set_xlabel('Mean compilation cost\n(× same-session Greedy)')
            if j==0:ax.set_ylabel('Mean runtime improvement (%)\npositive = faster execution')
    fig.suptitle('Compilation–execution tradeoff\nConflict-triggered, forced search · q=2',y=.99,fontsize=13)
    fig.subplots_adjust(left=.13,right=.98,top=.92,bottom=.20,hspace=.48,wspace=.24);legend(fig);save(fig,'A_compilation_runtime_tradeoff')
    # B: absolute means; all 24 hybrid points and stock are retained.
    for w,group in bywork.items():
        fig,ax=plt.subplots(figsize=(8,5.6));fmt(ax)
        for r in group:
            if r['completion_status']!='complete':continue
            x,y=r['compile_seconds_mean']*1000,r['runtime_seconds_mean']*1e9;err(ax,r,x,y);mark(ax,r,x,y,open_=r['risk']=='max')
            if not r['trigger'] or r['control']:label(ax,r,x,y,(8,10 if r['risk']!='max' else -18))
        ax.set_xlabel('Mean compilation wall time (ms; log scale)');ax.set_ylabel('Mean execution time (ns / amortized kernel call)')
        values=[r['compile_seconds_mean']*1000 for r in group if r['completion_status']=='complete']
        if values:ax.set_xlim(min(values)*.7,max(values)*1.4);cost_ticks(ax)
        else:ax.text(.5,.5,'No completed cases',transform=ax.transAxes,ha='center')
        ax.set_title(f'{w} · lower is better on both axes');ax.margins(x=.16,y=.18)
        fig.subplots_adjust(bottom=.24,left=.11,right=.97,top=.9);legend(fig,True);save(fig,'B_absolute_'+w)
    # C: common zero-centred runtime scale and common logarithmic cost scale.
    runtime_limit=max([abs(r['improvement_percent']) for r in good if r['improvement_percent'] is not None]+[1]);cost_max=max([r['compile_ratio'] for r in good if r['compile_ratio'] is not None]+[1.000001])
    for w,group in bywork.items():
        for p in POLICIES:
            ds=[r for r in group if r['policy']==p];lookup={(r['depth'],r['width']):r for r in ds};depths=cfg['manifest']['depths'];widths=cfg['manifest']['widths']
            fig,axes=plt.subplots(1,2,figsize=(7.2,3.5))
            for ax,key,title,cmap,norm in [(axes[0],'improvement_percent','Runtime improvement (%)\npositive = faster','RdBu',colors.TwoSlopeNorm(vmin=-runtime_limit,vcenter=0,vmax=runtime_limit)),(axes[1],'compile_ratio','Compilation overhead\n× Greedy (logarithmic color)','cividis',colors.LogNorm(vmin=1,vmax=cost_max))]:
                a=np.array([[lookup.get((d,b),{}).get(key) if lookup.get((d,b),{}).get('completion_status')=='complete' else np.nan for b in widths] for d in depths],dtype=float)
                im=ax.imshow(np.ma.masked_invalid(a),cmap=cmap,norm=norm,aspect='auto');ax.set_xticks(range(len(widths)),widths);ax.set_yticks(range(len(depths)),depths);ax.set_xlabel('Beam width');ax.set_ylabel('Depth');ax.set_title(title)
                for ii,d in enumerate(depths):
                    for jj,b in enumerate(widths):
                        r=lookup.get((d,b),{});v=a[ii,jj];status=r.get('completion_status','missing');txt=(f'{v:+.2f}%' if key=='improvement_percent' else f'{v:.1f}×') if np.isfinite(v) else ('TO' if 'timeout' in status else 'missing' if status=='missing' else 'FAIL')
                        if r.get('control'):ax.add_patch(Rectangle((jj-.48,ii-.48),.96,.96,fill=False,ec='black',lw=2));txt+='\ncontrol'
                        rgba=im.cmap(im.norm(v)) if np.isfinite(v) else (1,1,1,1);lum=sum(x*y for x,y in zip(rgba,(.2126,.7152,.0722)))
                        ax.text(jj,ii,txt,ha='center',va='center',fontsize=9,color='black' if lum>.5 else 'white')
                fig.colorbar(im,ax=ax,shrink=.85)
            fig.suptitle(f'{w} · {"Sum" if p==POLICIES[0] else "Max"} · empirical means',fontsize=12);fig.tight_layout(rect=(0,0,1,.92));save(fig,'C_sensitivity_'+w+'_'+p)
    # D: deduplicated controls/best; absolute 95% bootstrap mean intervals.
    selected_rows=[]
    for w,group in bywork.items():
        selected=selections(group);n=len(selected);fig,axes=plt.subplots(1,2,figsize=(8.2,max(4.2,n*.75+1.6)),sharey=True)
        labels=[]
        code_names={}
        for item in selected:
            r=item['row'];role=' + '.join(item['roles']);name='Stock Greedy' if not r['trigger'] else f'{"Sum" if r["risk"]=="sum" else "Max"} d{r["depth"]}/w{r["width"]}'
            label_=name+('\n'+'\n'.join(item['roles']) if r['trigger'] else '')
            if r.get('code_sha256') and r['code_sha256'] in code_names:label_+='\n=same code as '+code_names[r['code_sha256']]
            if r.get('code_sha256'):code_names.setdefault(r['code_sha256'],name)
            labels.append(label_)
            selected_rows.append(dict(id=r['id'],roles=role,workload=w))
        for j,(metric,scale,xlabel) in enumerate([('runtime',1e9,'Execution time\n(ns / amortized kernel call)'),('compile',1000,'Compilation wall time\n(ms; log scale)')]):
            ax=axes[j];ax.grid(axis='x',alpha=.18)
            if metric=='compile':ax.set_xscale('log')
            for y,item in enumerate(selected):
                r=item['row'];value=r['runtime_seconds_mean'] if metric=='runtime' else r['compile_seconds_mean'];lo=r[metric+'_ci95_low'];hi=r[metric+'_ci95_high']
                if value is None:ax.text(.05,y,'incomplete',transform=ax.get_yaxis_transform());continue
                if lo is not None:ax.errorbar(value*scale,y,xerr=[[max(0,value-lo)*scale],[max(0,hi-value)*scale]],fmt='none',color='0.35',capsize=3,lw=1)
                mark(ax,r,value*scale,y);ax.annotate(f'{value*scale:.2f}',(value*scale,y),xytext=(0,9),textcoords='offset points',fontsize=10,ha='center')
            ax.set_xlabel(xlabel);ax.set_yticks(range(n));ax.set_ylim(n-.6,-.6);ax.margins(x=.23)
            if metric=='compile':
                xs=[item['row']['compile_seconds_mean']*1000 for item in selected if item['row']['compile_seconds_mean']]
                if xs:ax.set_xlim(min(xs)*.7,max(xs)*3)
                cost_ticks(ax)
        # Shared axes need labels set once, with labels hidden only on the right.
        axes[0].set_yticklabels(labels,fontsize=10.5);axes[1].tick_params(labelleft=False)
        fig.suptitle(f'{w} · selected comparisons (lower is better)',fontsize=13)
        fig.text(.5,.025,'Best selected on these data: exploratory, not independently confirmed.\nWhiskers: descriptive 95% mean intervals; no multiplicity correction.',ha='center',fontsize=9)
        fig.subplots_adjust(left=.34,right=.97,bottom=.28,top=.86,wspace=.3);save(fig,'D_selected_'+w)
    book.close();files.append('ALL_FIGURES.pdf')
    write_csv(dest/'points.csv',rows);write_csv(dest/'pareto.csv',decisions);write_csv(dest/'selected.csv',selected_rows)
    (dest/'points.json').write_text(json.dumps(rows,indent=2,sort_keys=True)+'\n')
    metadata=dict(schema_version=1,script_sha256=sha(Path(__file__)),input_sha256={n:sha(source/n) for n in ('configuration.json','models.json','compilation.jsonl','runtime.jsonl')},files=files,cases=len(rows),failed_or_incomplete=[dict(id=r['id'],status=r['completion_status']) for r in rows if r['completion_status']!='complete'],bootstrap_seed=SEED,bootstrap_resamples=10000,uncertainty='A: paired 95% bootstrap intervals of mean improvement; B/D: pointwise bootstrap intervals of absolute means. Descriptive; not multiplicity corrected.',pareto='Empirical point-estimate non-dominance; includes Greedy within each workload/policy, not a confidence frontier.',matplotlib=matplotlib.__version__)
    (dest/'MANIFEST.json').write_text(json.dumps(metadata,indent=2,sort_keys=True)+'\n')
    return metadata

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--input',type=Path,default=DATASET);p.add_argument('--output',type=Path,default=EXP/'publication/figures');a=p.parse_args()
    try:m=render(a.input,a.output)
    except StudyError as e:p.exit(2,str(e)+'\n')
    print(f'Generated {len(m["files"])} figure files from {m["cases"]} cases.')
