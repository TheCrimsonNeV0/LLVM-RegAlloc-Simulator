"""Predetermined live-range families. Never inspect allocator outcomes to select inputs."""

import random


FAMILIES = ("independent_cliques", "staggered", "nested", "shared_peaks",
            "skewed_short_long", "eviction_chains", "mixed")


def _region(family, names, lines, hot):
    def define(reg):
        lines.append(f"INPUT {reg}")
    def consume(reg):
        lines.append(f"OUTPUT {reg}")
    if not names:
        return
    if family == "independent_cliques":
        for start in range(0, len(names), 3):
            group = names[start:start + 3]
            for reg in group:
                define(reg)
            for reg in reversed(group):
                consume(reg)
    elif family == "staggered":
        active = []
        window = 3 if len(names) < 16 else 6
        for reg in names:
            define(reg)
            active.append(reg)
            if len(active) == window:
                consume(active.pop(0))
        for reg in active:
            consume(reg)
    elif family in ("nested", "skewed_short_long"):
        count = max(1, len(names) // 2) if family == "nested" else min(2, max(1, len(names) // 3))
        anchors, leaves = names[:count], names[count:]
        for reg in anchors:
            define(reg)
        for reg in leaves:
            define(reg)
            for _ in range(4 if family == "skewed_short_long" else 1):
                consume(reg)
            if family == "skewed_short_long":
                hot.add(reg)
        for reg in reversed(anchors):
            consume(reg)
    elif family == "shared_peaks":
        count = max(1, len(names) // 8)
        anchors, rest = names[:count], names[count:]
        for reg in anchors:
            define(reg)
        for start in range(0, len(rest), 3):
            group = rest[start:start + 3]
            for reg in group:
                define(reg)
            for reg in group:
                consume(reg)
        for reg in anchors:
            consume(reg)
    elif family == "eviction_chains":
        active = names[:3]
        for reg in active:
            define(reg)
        for i, reg in enumerate(names[3:]):
            if i % 3 == 0:
                lines.append(f"MOV {reg}, {active[0]}")
            else:
                opcode = ("ADD", "SUB", "MUL")[i % 3]
                lines.append(f"{opcode} {reg}, {active[0]}, {active[-1]}")
            consume(active.pop(0))
            active.append(reg)
        for reg in active:
            consume(reg)
    else:
        raise ValueError("Unknown diagnostic family")


def make_workload(family, n, seed, distribution, frequency_category):
    if family not in FAMILIES or n < 6:
        raise ValueError("Unknown family or too few values for its structural contract")
    if distribution not in ("uniform", "moderate", "skewed") or frequency_category not in ("uniform", "nonuniform"):
        raise ValueError("Unknown distribution or frequency pattern")
    rng = random.Random(seed)
    names = [f"v{i}" for i in range(n)]
    rng.shuffle(names)
    lines, hot = [], set()
    if family == "mixed":
        anchors, remaining = names[:2], names[2:]
        lines.extend(f"INPUT {reg}" for reg in anchors)
        for i, component in enumerate(("staggered", "nested", "shared_peaks", "eviction_chains")):
            group = remaining[i * len(remaining) // 4:(i + 1) * len(remaining) // 4]
            _region(component, group, lines, hot)
        lines.extend(f"OUTPUT {reg}" for reg in anchors)
    else:
        _region(family, names, lines, hot)
    extra = dict.fromkeys(names, 0)
    if distribution == "moderate":
        extra = {reg: i % 3 for i, reg in enumerate(names)}
    elif distribution == "skewed":
        choices = sorted(hot) if hot else names
        extra[rng.choice(choices)] = 8
    expanded = []
    for line in lines:
        expanded.append(line)
        if not line.startswith("OUTPUT"):
            dest = line.split(maxsplit=1)[1].split(",")[0]
            expanded.extend(f"OUTPUT {dest}" for _ in range(extra[dest]))
    frequencies = []
    for i, line in enumerate(expanded):
        frequency = 1
        if frequency_category == "nonuniform":
            if line.startswith("OUTPUT"):
                reg = line.split()[1]
                frequency = 12 if reg in hot else (8 if names.index(reg) % 4 == 0 else 1)
            elif not line.startswith("INPUT") and i % 5 == 0:
                frequency = 3
        frequencies.append(frequency)
    return {
        "name": f"{family}_n{n}_s{seed}_{distribution}_{frequency_category}",
        "family": family, "size_category": "small" if n <= 8 else "medium" if n <= 16 else "large",
        "kind": "diagnostic", "seed": seed, "distribution": distribution,
        "frequency_category": frequency_category, "intended_registers": n,
        "register_counts": [2, 3] if n <= 8 else [2, 4] if n <= 16 else [4, 8],
        "assembly": f"# Hypothetical {family}; fixed seed {seed}\n" + "\n".join(expanded) + "\n",
        "frequencies": frequencies, "short_hot_values": sorted(hot),
    }


def generate_diagnostics(root):
    from parser import parse_assembly
    result = [{"name": "regression_five_registers", "family": "regression", "kind": "regression",
               "size_category": "small", "seed": None, "distribution": "regression",
               "frequency_category": "uniform", "intended_registers": 5, "register_counts": [1, 2, 3],
               "assembly": (root / "program.asm").read_text(encoding="utf-8"),
               "frequencies": [1] * len(parse_assembly(root / "program.asm"))}]
    for fi, family in enumerate(FAMILIES):
        for si, n in enumerate((12, 32, 64) if family == "mixed" else (6, 12, 32)):
            distribution = ("uniform", "moderate", "skewed")[(fi + si) % 3]
            for frequency in ("uniform", "nonuniform"):
                result.append(make_workload(family, n, 1907331 + 1000 * fi + n, distribution, frequency))
    return result


def verify_family(workload, features, intervals, penalties):
    family = workload["family"]
    checks = {
        "regression": True,
        "independent_cliques": features["cluster_graph"],
        "staggered": features["partial_overlap"] and not features["cluster_graph"],
        "nested": features["nested"] and not features["cluster_graph"],
        "shared_peaks": features["shared_clique_peaks"] and not features["cluster_graph"],
        "skewed_short_long": features["nested"] and bool(workload.get("short_hot_values")),
        "eviction_chains": features["partial_overlap"] and features["shared_clique_peaks"],
        "mixed": features["components"] == 1 and features["nested"] and not features["cluster_graph"],
    }
    if not checks[family] or len(intervals) != workload["intended_registers"]:
        raise ValueError(f"Workload does not satisfy structural contract: {family}")
    if family == "skewed_short_long":
        hot = set(workload["short_hot_values"])
        cold = set(intervals) - hot
        if min(penalties[r] for r in hot) <= min(penalties[r] for r in cold):
            raise ValueError("Short values do not have the intended higher spill penalty")
