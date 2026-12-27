#!/usr/bin/env python3
"""Safely restore capped verbatim quotes when the complete text is already recorded."""

from __future__ import annotations

import argparse
import csv
import html
import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
LEGACY_LIMITS = {125, 160}


def duma_quote_text(value: str) -> str:
    """Match the Duma exporters' strip_markup() representation exactly."""
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())


def is_duma_record(record: dict[str, Any]) -> bool:
    lean = record.get("lean")
    module = lean.get("module", "") if isinstance(lean, dict) else ""
    return record.get("act_id") == "fz-20-2014-gd" or (
        isinstance(module, str) and module.startswith("RFElectionLaw.Duma.")
    )


def complete_text(record: dict[str, Any]) -> str | None:
    # Match the parser used for this record; never normalize other corpora.
    normalize = duma_quote_text if is_duma_record(record) else (lambda value: value)
    for key in ("source_text", "full_text", "what"):
        value = record.get(key)
        if isinstance(value, str) and value:
            return normalize(value)
    formal = record.get("formal_rule")
    if isinstance(formal, dict):
        value = formal.get("rule")
        if isinstance(value, str) and value:
            return normalize(value)
    return None


def quote_declaration_block(source: str, declaration: str) -> tuple[int, int] | None:
    match = re.search(
        rf"(?m)^[ \t]*(?:private[ \t]+)?def[ \t]+{re.escape(declaration)}\b",
        source,
    )
    if match is None:
        return None
    following = re.search(r"(?m)^[ \t]*(?:private[ \t]+)?(?:def|theorem|lemma)\b", source[match.end():])
    end = match.end() + following.start() if following else len(source)
    return match.start(), end


def replace_lean_quote(source: str, declaration: str, old_quote: str, new_quote: str) -> tuple[str, bool]:
    block = quote_declaration_block(source, declaration)
    if block is None:
        return source, False
    start, end = block
    section = source[start:end]
    quote_line = re.search(
        r'(?m)^([ \t]*quote[ \t]*:=[ \t]*)("(?:\\.|[^"\\])*")',
        section,
    )
    if quote_line is None:
        return source, False
    try:
        recorded_quote = json.loads(quote_line.group(2))
    except json.JSONDecodeError:
        return source, False
    if recorded_quote != old_quote:
        return source, False
    replacement = quote_line.group(1) + json.dumps(new_quote, ensure_ascii=False)
    updated = section[:quote_line.start()] + replacement + section[quote_line.end():]
    return source[:start] + updated + source[end:], True


def expand_metadata_quotes(root: Path, *, write: bool) -> tuple[int, list[str]]:
    """Expand capped prefixes using the exact text representation of each parser."""
    changed = []
    expanded = 0

    def visit(value: Any) -> None:
        nonlocal expanded
        if isinstance(value, dict):
            quote = value.get("quote")
            source_text = value.get("what")
            if (
                isinstance(quote, str)
                and len(quote) in LEGACY_LIMITS
                and isinstance(source_text, str)
            ):
                full_text = source_text
                if len(full_text) > len(quote) and full_text.startswith(quote):
                    value["quote"] = full_text
                    expanded += 1
            for child in value.values():
                visit(child)
        elif isinstance(value, list):
            for child in value:
                visit(child)

    for path in sorted((root / "data").glob("*_metadata.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        before = expanded

        def visit_metadata(value: Any) -> None:
            nonlocal expanded
            if isinstance(value, dict):
                quote = value.get("quote")
                source_text = value.get("what")
                if (
                    isinstance(quote, str)
                    and len(quote) in LEGACY_LIMITS
                    and isinstance(source_text, str)
                ):
                    full_text = duma_quote_text(source_text) if path.name.startswith("duma_") else source_text
                    if len(full_text) > len(quote) and full_text.startswith(quote):
                        value["quote"] = full_text
                        expanded += 1
                for child in value.values():
                    visit_metadata(child)
            elif isinstance(value, list):
                for child in value:
                    visit_metadata(child)

        visit_metadata(data)
        if expanded > before:
            changed.append(path.relative_to(root).as_posix())
            if write:
                path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return expanded, changed


def migrate(root: Path, *, write: bool) -> dict[str, Any]:
    metadata_expansions, metadata_files = expand_metadata_quotes(root, write=write)
    jsonl_files = sorted((root / "results").glob("*-rules.jsonl"))
    changed_files: set[str] = set(metadata_files)
    changed_csv_updates: dict[Path, dict[str, str]] = {}
    changed_modules: dict[Path, str] = {}
    total_records = 0
    capped_candidates = 0
    expandable = 0
    unresolved = 0

    for jsonl_path in jsonl_files:
        records = [
            json.loads(line)
            for line in jsonl_path.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
        file_changed = False
        for record in records:
            total_records += 1
            quote = record.get("quote")
            if not isinstance(quote, str) or len(quote) not in LEGACY_LIMITS:
                continue
            capped_candidates += 1
            full = complete_text(record)
            if not isinstance(full, str) or len(full) <= len(quote) or not full.startswith(quote):
                unresolved += 1
                continue

            rule_id = record.get("rule_id")
            if not isinstance(rule_id, str) or not rule_id:
                unresolved += 1
                continue

            lean = record.get("lean")
            module_path = None
            if isinstance(lean, dict):
                module = lean.get("module")
                declarations = lean.get("declarations", [])
                if isinstance(module, str) and isinstance(declarations, list) and declarations:
                    module_path = root / (module.replace(".", "/") + ".lean")
                    if not module_path.is_file():
                        unresolved += 1
                        continue
                    current = changed_modules.get(module_path)
                    if current is None:
                        current = module_path.read_text(encoding="utf-8")
                    updated = False
                    for declaration in declarations:
                        if isinstance(declaration, str):
                            current, did_update = replace_lean_quote(current, declaration, quote, full)
                            updated = updated or did_update
                    if not updated:
                        unresolved += 1
                        continue
                    changed_modules[module_path] = current

            expandable += 1
            record["quote"] = full
            changed_csv_updates.setdefault(jsonl_path.with_suffix(".csv"), {})[rule_id] = full
            file_changed = True

        if file_changed and write:
            jsonl_path.write_text(
                "".join(json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n" for record in records),
                encoding="utf-8",
            )
            changed_files.add(jsonl_path.relative_to(root).as_posix())

    # Keep the flat CSV projections aligned with the canonical JSONL records.
    for csv_path, updates in changed_csv_updates.items():
        if not csv_path.is_file():
            continue
        with csv_path.open("r", encoding="utf-8-sig", newline="") as stream:
            reader = csv.DictReader(stream)
            fieldnames = reader.fieldnames
            rows = list(reader)
        if not fieldnames or "rule_id" not in fieldnames or "quote" not in fieldnames:
            continue
        touched = False
        for row in rows:
            replacement = updates.get(row.get("rule_id", ""))
            if replacement is not None and row.get("quote") != replacement:
                row["quote"] = replacement
                touched = True
        if touched and write:
            with csv_path.open("w", encoding="utf-8-sig", newline="") as stream:
                writer = csv.DictWriter(stream, fieldnames=fieldnames, lineterminator="\r\n")
                writer.writeheader()
                writer.writerows(rows)
            changed_files.add(csv_path.relative_to(root).as_posix())

    for module_path, updated in changed_modules.items():
        original = module_path.read_text(encoding="utf-8")
        if updated != original and write:
            module_path.write_text(updated, encoding="utf-8")
            changed_files.add(module_path.relative_to(root).as_posix())

    return {
        "jsonl_files_scanned": len(jsonl_files),
        "records_scanned": total_records,
        "metadata_quotes_expanded": metadata_expansions,
        "capped_quote_candidates": capped_candidates,
        "safely_expandable_quotes": expandable,
        "unresolved_capped_quotes": unresolved,
        "files_changed": sorted(changed_files),
        "write_mode": write,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--write", action="store_true", help="rewrite JSONL, CSV and matching Lean quote fields")
    parser.add_argument("--check", action="store_true", help="fail if any safely expandable capped quote remains")
    parser.add_argument("--manifest-file", type=Path, help="write the changed relative paths to this file")
    args = parser.parse_args()

    report = migrate(args.root, write=args.write)
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if args.manifest_file:
        args.manifest_file.write_text("\n".join(report["files_changed"]) + ("\n" if report["files_changed"] else ""), encoding="utf-8")
    if args.check and (report["metadata_quotes_expanded"] or report["safely_expandable_quotes"]):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
