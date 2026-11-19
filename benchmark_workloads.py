"""Fixed-seed synthetic single-block workloads, independent of allocation outcomes."""

from pathlib import Path
import random

from parser import parse_assembly


GENERATOR_VERSION = 1


def synthetic_program(registers: int, density: str, distribution: str, seed: int) -> str:
    """INPUT/OUTPUT groups yield cliques with controlled live-value overlap.

    Cost distributions are produced by distinct consuming instructions, rather
    than by altering allocator weights or inventing arbitrary interference graphs.
    """
    if registers < 2 or density not in ("low", "medium", "high"):
        raise ValueError("Invalid synthetic program size or density")
    if distribution not in ("uniform", "moderate", "skewed"):
        raise ValueError("Invalid spill-cost distribution")
    rng = random.Random(seed)
    names = [f"v{i}" for i in range(registers)]
    rng.shuffle(names)
    counts = [1] * registers
    if distribution == "moderate":
        counts = [1 + i % 3 for i in range(registers)]
        rng.shuffle(counts)
    elif distribution == "skewed":
        counts[rng.randrange(registers)] = 12
    uses = dict(zip(names, counts))
    group_size = {"low": 2, "medium": max(3, registers // 2), "high": registers}[density]
    lines = [f"# Synthetic generator v{GENERATOR_VERSION}; seed={seed}; not a real compiler workload"]
    for start in range(0, registers, group_size):
        group = names[start:start + group_size]
        lines.extend(f"INPUT {reg}" for reg in group)
        outputs = [reg for reg in group for _ in range(uses[reg])]
        rng.shuffle(outputs)
        lines.extend(f"OUTPUT {reg}" for reg in outputs)
    return "\n".join(lines) + "\n"


def generate_suite(root: Path, suite: str = "default") -> list[dict]:
    if suite not in ("default", "large"):
        raise ValueError("Unknown suite")
    workloads = [{
        "name": "regression_five_registers", "kind": "regression", "seed": None,
        "density_category": "regression", "distribution": "regression",
        "frequency_category": "uniform", "register_counts": [2],
        "assembly": (root / "program.asm").read_text(encoding="utf-8"),
        "frequencies": [1.0] * len(parse_assembly(root / "program.asm")),
    }]
    densities = ("low", "medium", "high")
    distributions = ("uniform", "moderate", "skewed")
    for di, density in enumerate(densities):
        for si, size in enumerate((6, 12) if suite == "default" else (6, 12, 24)):
            patterns = [distributions[(di + si) % 3]] if suite == "default" else distributions
            for distribution in patterns:
                for replicate in range(1 if suite == "default" else 2):
                    seed = 7331 + di * 1000 + size * 10 + distributions.index(distribution) * 100 + replicate
                    assembly = synthetic_program(size, density, distribution, seed)
                    instructions = [line for line in assembly.splitlines() if not line.startswith("#")]
                    for frequency in ("uniform", "nonuniform"):
                        # Definition frequency 1, consuming frequency 10 models
                        # synthetic hot-use annotations, not actual CFG execution.
                        frequencies = [10.0 if frequency == "nonuniform" and line.startswith("OUTPUT")
                                       else 1.0 for line in instructions]
                        workloads.append({
                            "name": f"{density}_{size}_{distribution}_s{seed}_{frequency}",
                            "kind": "synthetic", "seed": seed, "density_category": density,
                            "distribution": distribution, "frequency_category": frequency,
                            "register_counts": {"low": [2, 4], "medium": [2, 3, 4],
                                                "high": [2, 3, 4, 8]}[density],
                            "assembly": assembly, "frequencies": frequencies,
                        })
    return workloads
