"""Immutable Python policy identity, independently of later native commits."""
from pathlib import Path
import hashlib
import subprocess
ROOT=Path(__file__).resolve().parents[2]
PYTHON_REVISION='516862d9f9610f2ea648452bdf049eb41c75ff68'
POLICY_FILES=('search_allocator.py','allocator.py','cost_model.py','timing_model.py','timing_profiles.json',
              'instruction.py','parser.py','liveness.py','interference.py','interval_model.py')
def verify_policy_source():
    for name in POLICY_FILES:
        expected=subprocess.check_output(['git','show',PYTHON_REVISION+':'+name],cwd=ROOT)
        assert (ROOT/name).read_bytes()==expected, 'Python policy differs from pinned revision: '+name
