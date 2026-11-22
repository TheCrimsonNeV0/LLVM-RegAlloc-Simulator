"""Bounded Linux child sessions, including Ninja-created process groups."""
import os,signal,subprocess
from pathlib import Path

def session_members(sid):
    members=[]
    for p in Path('/proc').iterdir():
        if not p.name.isdigit():continue
        pid=int(p.name)
        try:
            if p.stat().st_uid==os.getuid() and os.getsid(pid)==sid:members.append(pid)
        except (OSError,ProcessLookupError):pass
    return members

def kill_session(sid):
    killed=[]
    # A fresh Popen(start_new_session=True) owns this SID. Ninja can setpgid
    # each job, so killpg(leader) alone is insufficient. Never use killall/pkill.
    for pid in reversed(session_members(sid)):
        try:
            if os.getsid(pid)==sid:os.kill(pid,signal.SIGKILL);killed.append(pid)
        except (OSError,ProcessLookupError):pass
    return killed

def run(cmd,timeout=180,**kw):
    cmd=list(map(str,cmd));data=kw.pop('input',None)
    p=subprocess.Popen(cmd,text=True,stdin=subprocess.PIPE if data is not None else None,stdout=subprocess.PIPE,stderr=subprocess.PIPE,start_new_session=True,**kw)
    try:out,err=p.communicate(input=data,timeout=timeout);return subprocess.CompletedProcess(cmd,p.returncode,out,err)
    except subprocess.TimeoutExpired:
        killed=kill_session(p.pid);out,err=p.communicate()
        return subprocess.CompletedProcess(cmd,124,out,err+'\nEXTERNAL_PROCESS_WALL_LIMIT '+str(timeout)+' seconds; killed owned session members '+str(killed)+'\n')
