from dataclasses import dataclass
from instruction import Instruction


@dataclass
class LiveInterval:
    register: str
    start: int
    end: int
    uses: list[int]

    @property
    def use_count(self) -> int:
        return len(self.uses)


@dataclass
class LivenessResult:
    intervals: dict[str, LiveInterval]
    use: list[set[str]]
    defs: list[set[str]]
    live_in: list[set[str]]
    live_out: list[set[str]]


def analyze_liveness(program: list[Instruction]) -> LivenessResult:
    n = len(program)

    use = [set(instruction.sources) for instruction in program]
    defs = [
        {instruction.dest} if instruction.dest is not None else set()
        for instruction in program
    ]

    # Validate definitions and collect register lifetimes.
    intervals = {}
    for i, instruction in enumerate(program):
        for source in instruction.sources:
            if source not in intervals:
                raise ValueError(
                    f"Register {source} used before definition at instruction {i}"
                )
            intervals[source].uses.append(i)
            intervals[source].end = i

        if instruction.dest is not None:
            if instruction.dest in intervals:
                raise ValueError(
                    f"Register {instruction.dest} defined more than once"
                )
            intervals[instruction.dest] = LiveInterval(
                register=instruction.dest,
                start=i,
                end=i,
                uses=[]
            )

    # Standard backward liveness analysis for a single basic block.
    live_in = [set() for _ in range(n)]
    live_out = [set() for _ in range(n)]

    for i in range(n - 1, -1, -1):
        if i + 1 < n:
            live_out[i] = live_in[i + 1].copy()

        live_in[i] = use[i] | (live_out[i] - defs[i])

    return LivenessResult(
        intervals=intervals,
        use=use,
        defs=defs,
        live_in=live_in,
        live_out=live_out
    )