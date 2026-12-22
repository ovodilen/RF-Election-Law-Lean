#!/usr/bin/env python3
"""Check that every project Lean module is imported by the default root module."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODULE_PREFIX = "RFElectionLaw"


def module_name(path: Path) -> str:
    return ".".join(path.relative_to(ROOT).with_suffix("").parts)


def imports(path: Path) -> list[str]:
    result = []
    comment_depth = 0
    for line in path.read_text(encoding="utf-8").splitlines():
        visible = []
        index = 0
        while index < len(line):
            if line.startswith("/-", index):
                comment_depth += 1
                index += 2
            elif line.startswith("-/", index) and comment_depth:
                comment_depth -= 1
                index += 2
            elif comment_depth:
                index += 1
            elif line.startswith("--", index):
                break
            else:
                visible.append(line[index])
                index += 1
        stripped = "".join(visible).strip()
        if not stripped.startswith("import "):
            continue
        declaration = stripped.removeprefix("import ")
        result.extend(
            name for name in declaration.split()
            if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_']*(?:\.[A-Za-z_][A-Za-z0-9_']*)*", name)
        )
    return result

def main() -> int:
    source_files = [ROOT / "RFElectionLaw.lean", *sorted((ROOT / MODULE_PREFIX).rglob("*.lean"))]
    modules = {module_name(path): path for path in source_files}
    missing_imports: list[tuple[str, str]] = []

    for module, path in modules.items():
        for imported in imports(path):
            if imported.startswith(MODULE_PREFIX) and imported not in modules:
                missing_imports.append((module, imported))

    reachable: set[str] = set()
    pending = [MODULE_PREFIX]
    while pending:
        module = pending.pop()
        if module in reachable or module not in modules:
            continue
        reachable.add(module)
        pending.extend(
            imported for imported in imports(modules[module])
            if imported in modules and imported not in reachable
        )

    if missing_imports:
        for source, target in missing_imports:
            print(f"Missing imported module: {source} -> {target}", file=sys.stderr)
        return 1

    unreachable = sorted(set(modules) - reachable)
    if unreachable:
        print("Lean modules not reachable from RFElectionLaw:", file=sys.stderr)
        for module in unreachable:
            print(f"  {module}", file=sys.stderr)
        return 1

    print(f"Lean module coverage: {len(reachable)}/{len(modules)} modules reachable.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
