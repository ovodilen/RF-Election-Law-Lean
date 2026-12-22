#!/usr/bin/env python3
"""Build a deterministic, size-balanced shard of the RFElectionLaw Lean library."""
from __future__ import annotations

import argparse
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AGGREGATE_FILES = {
    "RFElectionLaw/Duma.lean",
    "RFElectionLaw/FZ20GASVybory.lean",
    "RFElectionLaw/PresidentialElection.lean",
    "RFElectionLaw/TverElectionCode.lean",
    "RFElectionLaw/TverLocalReferendum.lean",
    "RFElectionLaw/TverReferendum.lean",
}


def plan_shards(root: Path, shard_count: int) -> list[list[str]]:
    if shard_count < 1:
        raise ValueError("shard_count must be positive")

    source_root = root / "RFElectionLaw"
    sources = []
    for path in sorted(source_root.rglob("*.lean")):
        relative = path.relative_to(root).as_posix()
        if relative in AGGREGATE_FILES:
            continue
        module = ".".join(path.relative_to(root).with_suffix("").parts)
        sources.append((module, path.stat().st_size))

    if not sources:
        raise ValueError("no Lean modules found under RFElectionLaw")

    shards: list[list[str]] = [[] for _ in range(shard_count)]
    loads = [0] * shard_count
    for module, size in sorted(sources, key=lambda item: (-item[1], item[0])):
        index = min(range(shard_count), key=lambda i: (loads[i], len(shards[i]), i))
        shards[index].append(module)
        loads[index] += size

    return [sorted(shard) for shard in shards]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--shards", type=int, default=16)
    action = parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--plan", action="store_true")
    action.add_argument("--shard", type=int)
    args = parser.parse_args()

    try:
        shards = plan_shards(ROOT, args.shards)
    except ValueError as exc:
        parser.error(str(exc))

    if args.plan:
        report = []
        for index, modules in enumerate(shards):
            size = sum((ROOT / (module.replace(".", "/") + ".lean")).stat().st_size for module in modules)
            report.append({"shard": index, "module_count": len(modules), "source_bytes": size})
        print(json.dumps({"module_count": sum(map(len, shards)), "shards": report}, indent=2))
        return 0

    if args.shard is None or not 0 <= args.shard < len(shards):
        parser.error(f"--shard must be between 0 and {args.shards - 1}")

    modules = shards[args.shard]
    print(f"Building shard {args.shard + 1}/{args.shards}: {len(modules)} modules")
    for module in modules:
        print(f"  {module}")
    subprocess.run(["lake", "build", *modules], cwd=ROOT, check=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
