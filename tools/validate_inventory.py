#!/usr/bin/env python3
"""Dependency-free structural validation for the legal-source inventory."""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_PATH = ROOT / "data" / "inventory.json"
ALLOWED_STAGES = {
    "discovered", "metadata_checked", "official_text_located",
    "text_archived", "structurally_parsed", "norms_formalized",
    "proofs_checked",
}


def is_url(value: str) -> bool:
    return isinstance(value, str) and value.startswith(("https://", "http://"))


def validate(document: dict, watchlist: dict | None = None) -> list[str]:
    errors: list[str] = []
    if document.get("schema_version") != 2:
        errors.append("schema_version must be 2")
    if document.get("inventory_is_complete") is not False:
        errors.append("inventory_is_complete must remain false until a full audit is complete")

    catalogs = document.get("catalogs")
    if not isinstance(catalogs, list) or not catalogs:
        errors.append("catalogs must be a non-empty list")
    else:
        catalog_ids: set[str] = set()
        for index, catalog in enumerate(catalogs):
            for field in ("id", "jurisdiction", "url", "role", "checked_on", "status"):
                if not catalog.get(field):
                    errors.append(f"catalogs[{index}] missing {field}")
            if catalog.get("id") in catalog_ids:
                errors.append(f"duplicate catalog id: {catalog.get('id')}")
            catalog_ids.add(catalog.get("id"))
            if not is_url(catalog.get("url")):
                errors.append(f"catalogs[{index}].url must be an HTTP(S) URL")

    acts = document.get("acts")
    if not isinstance(acts, list) or not acts:
        errors.append("acts must be a non-empty list")
        return errors

    seen: set[str] = set()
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
        if act.get("coverage_stage") not in ALLOWED_STAGES:
            errors.append(f"{prefix}.coverage_stage is invalid")
        if act.get("coverage_stage") in {"text_archived", "structurally_parsed", "norms_formalized", "proofs_checked"}:
            if not act.get("text_artifacts"):
                errors.append(f"{prefix} advanced coverage stage requires text_artifacts")
        for source_index, source in enumerate(act.get("sources", [])):
            if not is_url(source.get("url", "")):
                errors.append(f"{prefix}.sources[{source_index}] has invalid URL")
            if not source.get("authority") or not source.get("kind"):
                errors.append(f"{prefix}.sources[{source_index}] needs kind and authority")
        for event_index, event in enumerate(act.get("revision_events", [])):
            event_prefix = f"{prefix}.revision_events[{event_index}]"
            for field in ("citation", "adopted_on", "metadata_status", "source_url"):
                if not event.get(field):
                    errors.append(f"{event_prefix} missing {field}")
            if event.get("source_url") and not is_url(event["source_url"]):
                errors.append(f"{event_prefix}.source_url must be an HTTP(S) URL")
        for relation in act.get("amends", []):
            if relation not in {item.get("id") for item in acts}:
                errors.append(f"{prefix} references unknown amended act: {relation}")

    for index, rule in enumerate(document.get("legal_scope_rules", [])):
        prefix = f"legal_scope_rules[{index}]"
        if rule.get("source_act_id") not in seen:
            errors.append(f"{prefix} references unknown source_act_id")
        if not rule.get("provision") or not rule.get("source_classes"):
            errors.append(f"{prefix} must identify provision and source_classes")
        if not is_url(rule.get("source_url", "")):
            errors.append(f"{prefix}.source_url must be an HTTP(S) URL")

    for index, rule in enumerate(document.get("temporal_rules", [])):
        prefix = f"temporal_rules[{index}]"
        for act_id in rule.get("source_act_ids", []):
            if act_id not in seen:
                errors.append(f"{prefix} references unknown act id: {act_id}")
        if not rule.get("effective_from") or not rule.get("rule"):
            errors.append(f"{prefix} must identify effective_from and rule text")
        if not is_url(rule.get("source_url", "")):
            errors.append(f"{prefix}.source_url must be an HTTP(S) URL")

    if watchlist is not None:
        bill_ids: set[str] = set()
        for index, bill in enumerate(watchlist.get("bills", [])):
            prefix = f"watchlist.bills[{index}]"
            if not bill.get("id") or not bill.get("title") or not bill.get("status"):
                errors.append(f"{prefix} missing id, title or status")
            if bill.get("id") in seen:
                errors.append(f"{prefix} bill must not also be registered as an enacted act")
            if bill.get("id") in bill_ids:
                errors.append(f"duplicate bill id: {bill.get('id')}")
            bill_ids.add(bill.get("id"))
            for source_index, source in enumerate(bill.get("sources", [])):
                if not is_url(source.get("url", "")):
                    errors.append(f"{prefix}.sources[{source_index}] has invalid URL")

    return errors


def main() -> int:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_PATH
    try:
        document = json.loads(path.read_text(encoding="utf-8"))
        watchlist_path = ROOT / "data" / "legislative_watchlist.json"
        watchlist = json.loads(watchlist_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        print(f"inventory load failed: {error}", file=sys.stderr)
        return 2

    errors = validate(document, watchlist)
    if errors:
        print("\\n".join(f"ERROR: {error}" for error in errors), file=sys.stderr)
        return 1

    print(f"OK: {len(document['acts'])} acts; {len(document['catalogs'])} catalogs")
    print(f"OK: {len(document.get('legal_scope_rules', []))} scope rules; {len(document.get('temporal_rules', []))} temporal rules")
    print(f"OK: {len(watchlist.get('bills', []))} legislative proposals kept separate from enacted acts")
    print("NOTE: inventory completeness is intentionally not claimed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
