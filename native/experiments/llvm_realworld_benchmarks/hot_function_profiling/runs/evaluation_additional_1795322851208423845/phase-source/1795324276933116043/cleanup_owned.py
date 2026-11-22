"""Remove only explicitly identified leaked jobs from this extension's cohort."""
from preflight import *
from processes import session_members,kill_session
p=argparse.ArgumentParser(description=__doc__);p.add_argument('--sid',type=int,action='append',default=[]);p.add_argument('--all-matching',action='store_true');p.add_argument('--cohort',required=True);a=p.parse_args();marker=str(ROOT/'build/hot-function-evaluation'/a.cohort);result=[]
if a.all_matching:
    for q in Path('/proc').iterdir():
        try:
            if q.name.isdigit() and q.stat().st_uid==os.getuid() and marker in (q/'cmdline').read_bytes().decode(errors='replace'):a.sid.append(os.getsid(int(q.name)))
        except OSError:pass
for sid in sorted(set(a.sid)):
    members=session_members(sid);commands=[]
    for pid in members:
        try:commands.append(Path('/proc',str(pid),'cmdline').read_bytes().decode(errors='replace'))
        except OSError:pass
    if not any(marker in c for c in commands):raise StudyError('Refusing to kill session without the exact cohort marker: '+str(sid))
    result.append(dict(sid=sid,owned_members=members,killed=kill_session(sid)))
print(json.dumps(result,indent=2))
