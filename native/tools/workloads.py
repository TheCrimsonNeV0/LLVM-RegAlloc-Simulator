"""Fixed straight-line pilot programs. No policy parameters are tuned per input."""
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
WORKLOADS={
    'linear':dict(source=ROOT/'native/tests/programs/kernel.c',scale=5,offset=9),
    'chain':dict(source=ROOT/'native/tests/programs/chain.c',scale=8,offset=12),
    'repeated':dict(source=ROOT/'native/tests/programs/repeated.c',scale=9,offset=7),
}
