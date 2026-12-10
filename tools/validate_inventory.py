#!/usr/bin/env python3
"""Dependency-free structural validation for the source inventory."""

import json
import sys
from pathlib import Path

DEFAULT_PATH = Path(__file__).resolve().parents[1] / "data" / "inventory.json"


def validate(document: dict) -> list[str]:
    errors: list[str] = []
    if document.get("schema_version") != 1:
        errors.append("schema_version must be 1")
    if document.get("inventory_is_complete") is not False:
        errors.append("inventory_is_complete must remain false until a full audit is complete")

    catalogs = document.get("catalogs")
    if not isinstance(catalogs, list) or not catalogs:
        errors.append("catalogs must be a non-empty list")
    else:
        for index, catalog in enumerate(catalogs):
            for field in ("id", "jurisdiction", "url", "role", "checked_on", "status"):
                if not catalog.get(field):
                    errors.append(f"catalogs[{index}] missing {field}")
            if catalog.get("url") and not catalog["url"].startswith(("https://", "http://")):
                errors.append(f"catalogs[{index}].url must be an HTTP(S) URL")

    acts = document.get("acts")
    if not isinstance(acts, list) or not acts:
        errors.append("acts must be a non-empty list")
        return errors

    seen: set[str] = set()
    allowed_stages = {
        "discovered",
        "metadata_checked",
        "official_text_located",
        "text_archived",
        "structurally_parsed",
        "norms_formalized",
        "proofs_checked",
    }
    for index, act in enumerate(acts):
        prefix = f"acts[{index}]"
        for field in (
            "id", "jurisdiction", "instrument_type", "citation",
            "title", "adopted_on", "scope", "coverage_stage", "sources",
        ):
            if field not in act or act[field] in (None, "", []):
                errors.append(f"{prefix} missing {field}")
        act_id = act.get("id")
        if act_id:
            if act_id in seen:
                errors.append(f"duplicate act id: {act_id}")
            seen.add(act_id)
        if act.get("jurisdiction") not in {"federal", "tver"}:
            errors.append(f"{prefix}.jurisdiction is invalid")
        if act.get("coverage_stage") not in allowed_stages:
            errors.append(f"{prefix}.coverage_stage is invalid")
        if act.get("coverage_stage") in {"text_archived", "structurally_parsed", "norms_formalized", "proofs_checked"}:
            if not act.get("text_artifacts"):
                errors.append(f"{prefix} advanced coverage stage requires text_artifacts")
        for source_index, source in enumerate(act.get("sources", [])):
            url = source.get("url", "")
            if not url.startswith(("https://", "http://")):
                errors.append(f"{prefix}.sources[{source_index}] has invalid URL")
            if not source.get("authority") or not source.get("kind"):
                errors.append(f"{prefix}.sources[{source_index}] needs kind and authority")
    return errors


def main() -> int:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_PATH
    try:
        document = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        print(f"inventory load failed: {error}", file=sys.stderr)
        return 2

    errors = validate(document)
    if errors:
        print("\n".join(f"ERROR: {error}" for error in errors), file=sys.stderr)
        return 1

    print(f"OK: {len(document['acts'])} act records; {len(document['catalogs'])} source catalogs")
    print("NOTE: inventory completeness is intentionally not claimed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
