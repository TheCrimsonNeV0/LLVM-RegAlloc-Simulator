"""ELF64/x86 static code metrics; exact symbols only, no invented pressure proxy."""
from common import *
import struct,re,hashlib,collections

def executable_sections(path):
    data=Path(path).read_bytes()
    if data[:6]!=b'\x7fELF\x02\x01':raise StudyError('Static analysis currently supports little-endian ELF64.')
    off=struct.unpack_from('<Q',data,40)[0];size,count=struct.unpack_from('<HH',data,58)
    out=[]
    for i in range(count):
        a=struct.unpack_from('<IIQQQQIIQQ',data,off+i*size)
        if a[2]&4:out.append(dict(address=a[3],size=a[5],bytes=data[a[4]:a[4]+a[5]]))
    return out

def inspect(exe,tc,dest):
    dest.mkdir(parents=True,exist_ok=True);secs=executable_sections(exe)
    binary_hash=hashlib.sha256(b''.join(s['bytes'] for s in secs)).hexdigest()
    n=run(['nm','-S','--defined-only','--format=posix',exe]);dis=run([tc['objdump'],'-d','--no-show-raw-insn',exe]);(dest/'disassembly.txt').write_text(relative(dis.stdout))
    counts=collections.Counter();name=None
    for line in dis.stdout.splitlines():
        m=re.match(r'^[0-9a-f]+ <(.+)>:',line)
        if m:name=m[1]
        elif name and re.match(r'^\s*[0-9a-f]+:\s+[a-z][a-z0-9.]*\b',line):counts[name]+=1
    funcs=[]
    for line in n.stdout.splitlines():
        a=line.split()
        if len(a)<4 or a[1] not in ('t','T','w','W'):continue
        try:address=int(a[2],16);size=int(a[3],16)
        except ValueError:continue
        code=None
        for s in secs:
            if s['address']<=address and address+size<=s['address']+s['size']:
                code=s['bytes'][address-s['address']:address-s['address']+size];break
        loc=run(['addr2line','-e',exe,hex(address)]).stdout.strip()
        funcs.append(dict(symbol=a[0],address=address,bytes=size,instructions=counts[a[0]],code_sha256=hashlib.sha256(code).hexdigest() if code else None,source_location=relative(loc)))
    return dict(executable_bytes=Path(exe).stat().st_size,executable_sha256=sha(exe),executable_code_sha256=binary_hash,executable_code_bytes=sum(s['size'] for s in secs),machine_instructions=sum(counts.values()),symbols=funcs)

def function_table(jobs,code):
    own=[(j,r) for j in jobs if j.get('benchmark_source') for r in j['records']]
    by=collections.defaultdict(list)
    for s in code['symbols']:by[s['symbol']].append(s)
    duplicates=collections.Counter(r['function'] for _,r in own);out=[]
    for j,r in own:
        matches=by[r['function']];state='exact_unique_symbol' if len(matches)==1 and duplicates[r['function']]==1 else 'ambiguous_symbol_or_translation_unit' if matches else 'not_in_final_executable'
        out.append(dict(translation_unit=j.get('source'),object=j.get('object'),llvm_function=r['function'],association=state,machine=matches[0] if state=='exact_unique_symbol' else None,allocator=r,llvm_live_interval_count=None,llvm_interference_edges=None,llvm_register_pressure=None,unavailable_reason='Unchanged allocator exposes MRI virtual-register IDs and processed allocation ranges, not LLVM pressure/interference measurements.'))
    return out
