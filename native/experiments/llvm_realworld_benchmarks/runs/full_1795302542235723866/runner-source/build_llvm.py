"""Reuse the checked sequential LLVM stock/patch builder, read-only.

Only its historical-file guard is replaced with this experiment's stricter base
comparison; build commands, archive/patch checks, and compiler sources are intact.
The shared ignored build/depth-width-llvm workspace is intentionally reused.
"""
from common import *
def build(jobs=2):
    protected()
    spec=importlib.util.spec_from_file_location('e4_checked_llvm_builder',E3/'tools/build.py')
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
    module.preserved=protected
    result=module.build(jobs)
    protected()
    return result
