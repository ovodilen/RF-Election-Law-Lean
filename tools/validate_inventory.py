#!/usr/bin/env python3
"""Validate a current-only election-law register with official-portal sources."""

import json
import sys
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
INVENTORY = ROOT / "data" / "inventory.json"
ALLOWED_HOSTS = {"pravo.gov.ru", "publication.pravo.gov.ru"}


def valid_portal_url(value: str) -> bool:
    if not isinstance(value, str):
        return False
    parsed = urlparse(value)
    return parsed.scheme == "https" and parsed.hostname in ALLOWED_HOSTS


def validate(data: dict) -> list[str]:
    errors: list[str] = []
    if data.get("schema_version") != 3:
        errors.append("schema_version must be 3")
    if data.get("scope") != "current_electoral_laws_only":
        errors.append("scope must be current_electoral_laws_only")
    if data.get("inventory_is_complete") is not False:
        errors.append("inventory_is_complete must remain false until full portal verification")
    acts = data.get("acts", [])
    ids = [act.get("id") for act in acts]
    if len(ids) != len(set(ids)):
        errors.append("act ids must be unique")
    required = ("id", "jurisdiction", "instrument_type", "citation", "title",
                "adopted_on", "current_status", "scope", "official_portal_locator")
    for i, act in enumerate(acts):
        prefix = f"acts[{i}]"
        for field in required:
            if act.get(field) in (None, "", []):
                errors.append(f"{prefix} missing {field}")
        if act.get("jurisdiction") not in {"federal", "tver"}:
            errors.append(f"{prefix}.jurisdiction is invalid")
        locator = act.get("official_portal_locator", {})
        if not valid_portal_url(locator.get("url", "")):
            errors.append(f"{prefix} locator must use HTTPS on an official portal host")
        if locator.get("status") not in {
            "direct_locator", "exact_document_locator_pending",
            "latest_amendment_locator"
        }:
            errors.append(f"{prefix} locator status is invalid")
    for i, doc in enumerate(data.get("revision_publications", [])):
        prefix = f"revision_publications[{i}]"
        if doc.get("parent_act_id") not in set(ids):
            errors.append(f"{prefix} references an unknown current act")
        if not valid_portal_url(doc.get("url", "")):
            errors.append(f"{prefix} URL must use the official portal")
        if not doc.get("publication_number"):
            errors.append(f"{prefix} needs publication_number")
    if not acts:
        errors.append("current act register must not be empty")
    return errors


def main() -> int:
    try:
        data = json.loads(INVENTORY.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        print(f"inventory load failed: {error}", file=sys.stderr)
        return 2
    errors = validate(data)
    if errors:
        print("\n".join(f"ERROR: {error}" for error in errors), file=sys.stderr)
        return 1
    pending = sum(
        1 for act in data["acts"]
        if act["official_portal_locator"]["status"] == "exact_document_locator_pending"
    )
    print(f"OK: {len(data['acts'])} current-law records")
    print(f"OK: {len(data['revision_publications'])} official amendment publications")
    print(f"NOTE: {pending} current-law records still need an exact official portal locator")
    print("NOTE: inventory completeness is intentionally not claimed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
