"""Versioned trusted-workspace application descriptions (never shell strings)."""
from common import *
import re,math

def string_list(value,name):
    if not isinstance(value,list) or any(not isinstance(x,str) or '\0' in x for x in value):raise StudyError(name+' must be an array of strings, not a shell command.')
    return value

def contained(path,roots):
    p=Path(path).resolve()
    return any(p==r or r in p.parents for r in roots)

def load(path,trust_roots=(),suite=None,preset=None):
    path=Path(path).resolve();d=read(path)
    if d.get('schema_version')!=1:raise StudyError('Supported application manifest schema_version is 1.')
    roots=[(EXP/'examples').resolve(),*[Path(p).resolve() for p in trust_roots]]
    if any(r==Path('/') for r in roots):raise StudyError('--trust-root / is too broad; approve a designated application directory.')
    if suite:roots.append(Path(suite).resolve())
    if not d.get('workloads'):raise StudyError('At least one workload entry is required.')
    seen=set()
    for w in d['workloads']:
        name=w.get('id','')
        if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_-]*',name) or name in seen:raise StudyError('Workload IDs must be unique portable names.')
        seen.add(name)
        if not w.get('enabled',True) or (preset and preset not in w.get('presets',[])):continue
        if w.get('kind') not in ('sources','cmake','llvm-test-suite'):raise StudyError('Enabled workload kind must be sources, cmake or llvm-test-suite; external templates remain disabled.')
        if w['kind']=='llvm-test-suite':
            if not suite:raise StudyError('Public suite missing. Run --fetch-suite first.')
            w['resolved_root']=str((Path(suite)/w['suite_subdir']).resolve())
        else:w['resolved_root']=str((path.parent/w.get('root','.')).resolve())
        root=Path(w['resolved_root'])
        if not root.is_dir():raise StudyError('Missing application directory: '+str(root))
        if not contained(root,roots):raise StudyError('Application code is outside approved execution roots. Pass --trust-root '+str(root)+' after reviewing its code/build scripts. This is not an OS sandbox.')
        for key in ('executable','test_file'):
            if key in w and (Path(w[key]).is_absolute() or '..' in Path(w[key]).parts):raise StudyError(key+' must stay within the isolated build directory.')
        if 'target' in w and not re.fullmatch('[A-Za-z0-9_][A-Za-z0-9_.+-]*',w['target']):raise StudyError('Invalid CMake target name.')
        for key in ('sources','include_dirs','libraries','compiler_flags','linker_flags','cmake_args'):string_list(w.get(key,[]),key)
        if any('chess-hybrid' in s or 'regalloc=' in s for s in [*w.get('compiler_flags',[]),*w.get('linker_flags',[]),*w.get('cmake_args',[])]):raise StudyError('Allocator flags belong to the experiment configurations, not workload flags.')
        forbidden=('CMAKE_C_COMPILER','CMAKE_CXX_COMPILER','CMAKE_C_FLAGS','CMAKE_CXX_FLAGS','CMAKE_BUILD_TYPE','CMAKE_C_LINKER_LAUNCHER','CMAKE_CXX_LINKER_LAUNCHER')
        if any(any(s.startswith('-D'+x) for x in forbidden) for s in w.get('cmake_args',[])):raise StudyError('CMake compiler/flags/launcher settings are controlled by the runner.')
        if w['kind']=='sources' and (w.get('language') not in ('c','c++') or not w.get('sources')):raise StudyError('Source applications require language c/c++ and source files.')
        for s in w.get('sources',[]):
            p=(root/s).resolve()
            if not p.is_file() or not contained(p,roots):raise StudyError('Missing or unapproved source file: '+str(p))
        rt=w.setdefault('runtime',{});string_list(rt.get('args',[]),'runtime.args')
        env=rt.get('env',{})
        if not isinstance(env,dict) or any(not isinstance(k,str) or not isinstance(v,str) or '\0' in k+v or '=' in k for k,v in env.items()):raise StudyError('runtime.env must map valid names to string values.')
        if w['kind']!='llvm-test-suite' and not rt.get('verification'):raise StudyError('Expected output/checksum/reference verification is mandatory.')
        if w['kind']!='llvm-test-suite':
            v=rt['verification']
            if v.get('kind') not in ('stdout_file','stdout_sha256','reference_executable'):raise StudyError('Unsupported output verification kind.')
            if v['kind'] in ('stdout_file','reference_executable'):
                p=(root/v.get('path','')).resolve()
                if not p.is_file() or not contained(p,roots):raise StudyError('Missing or unapproved verification file: '+str(p))
            elif not re.fullmatch('[0-9a-f]{64}',v.get('sha256','')):raise StudyError('stdout_sha256 requires a SHA-256 digest.')
        for s in [*w.get('include_dirs',[]),rt.get('cwd','.')]:
            if not (root/s).is_dir() or not contained(root/s,roots):raise StudyError('Missing or unapproved directory: '+str(root/s))
        if rt.get('stdin') and (not (root/rt['stdin']).is_file() or not contained(root/rt['stdin'],roots)):raise StudyError('Missing or unapproved stdin file.')
        for item in rt.get('inputs',[]):
            p=(root/item['path']).resolve()
            if not p.is_file() or not contained(p,roots):raise StudyError('Missing or unapproved input data: '+str(p))
            if not item.get('sha256') or sha(p)!=item['sha256']:raise StudyError('Input SHA-256 missing or different: '+item['path'])
        for key in ('timeout','correctness_timeout'):
            v=rt.get(key,60)
            if not isinstance(v,(int,float)) or not math.isfinite(v) or v<=0:raise StudyError('Runtime timeouts must be finite and positive.')
        for mode in ('smoke','pilot','full'):
            n=d.get('presets',{}).get(mode,{})
            if any(type(n.get(k))!=int or n[k]<minimum for k,minimum in [('compile_samples',1),('runtime_samples',1),('warmups',2)]):raise StudyError('Each preset needs positive compile/runtime samples and at least two warmups.')
    d['manifest_path']=str(path);return d

def choose(d,preset):
    return [w for w in d['workloads'] if preset in w.get('presets',[]) ]
