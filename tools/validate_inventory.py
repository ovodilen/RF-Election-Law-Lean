#!/usr/bin/env python3
"""Validate a current-only election-law register with official-portal sources."""

import json
import sys
from datetime import date
from pathlib import Path
from urllib.parse import urlparse

from legal_sources import is_permitted_legal_source_url, legal_source_provider

ROOT = Path(__file__).resolve().parents[1]
INVENTORY = ROOT / "data" / "inventory.json"
ALLOWED_HOSTS = {"pravo.gov.ru", "publication.pravo.gov.ru"}


def valid_portal_url(value: str) -> bool:
    if not isinstance(value, str):
        return False
    try:
        parsed = urlparse(value)
        port = parsed.port
    except ValueError:
        return False

    return (
        parsed.scheme == "https"
        and parsed.hostname in ALLOWED_HOSTS
        and port in (None, 443)
        and parsed.username is None
        and parsed.password is None
    )


def valid_iso_date(value: str) -> bool:
    try:
        date.fromisoformat(value)
        return True
    except (TypeError, ValueError):
        return False


def validate(data: dict) -> list[str]:
    errors: list[str] = []
    if data.get("schema_version") != 3:
        errors.append("schema_version must be 3")
    if data.get("scope") != "current_electoral_laws_only":
        errors.append("scope must be current_electoral_laws_only")
    if data.get("inventory_is_complete") is not False:
        errors.append("inventory_is_complete must remain false until full portal verification")

    acts = data.get("acts", [])
    act_ids = [act.get("id") for act in acts]
    if len(act_ids) != len(set(act_ids)):
        errors.append("act ids must be unique")

    required = (
        "id", "jurisdiction", "instrument_type", "citation", "title",
        "adopted_on", "current_status", "scope", "official_portal_locator"
    )
    direct_locator_urls: dict[str, str] = {}
    for index, act in enumerate(acts):
        prefix = f"acts[{index}]"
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

        if locator.get("status") == "direct_locator":
            locator_url = locator.get("url")
            previous_act = direct_locator_urls.get(locator_url)
            if previous_act is not None:
                errors.append(
                    f"{prefix} duplicates the direct official locator already used by {previous_act}"
                )
            elif isinstance(locator_url, str):
                direct_locator_urls[locator_url] = act.get("id", prefix)

        reference = act.get("permitted_reference_locator")
        if reference is not None:
            reference_url = reference.get("url", "")
            if not is_permitted_legal_source_url(reference_url):
                errors.append(f"{prefix}.permitted_reference_locator URL must use pravo.gov.ru, consultant.ru or garant.ru")
            expected_provider = legal_source_provider(reference_url)
            if reference.get("provider") != expected_provider:
                errors.append(f"{prefix}.permitted_reference_locator provider must match its URL host")
            if reference.get("status") not in {
                "reference_found",
                "reference_found_current_body_not_consolidated",
            }:
                errors.append(f"{prefix}.permitted_reference_locator status is invalid")

        latest = act.get("latest_known_official_amendment")
        if latest is not None:
            if not latest.get("publication_number"):
                errors.append(f"{prefix}.latest_known_official_amendment needs publication_number")
            if not valid_portal_url(latest.get("url", "")):
                errors.append(f"{prefix}.latest_known_official_amendment URL must use the official portal")
            if not valid_iso_date(latest.get("publication_date")):
                errors.append(f"{prefix}.latest_known_official_amendment publication_date must be an ISO date")

    revisions = data.get("revision_publications", [])
    revision_ids = [revision.get("id") for revision in revisions]
    if len(revision_ids) != len(set(revision_ids)):
        errors.append("revision publication ids must be unique")

    revision_numbers = [revision.get("publication_number") for revision in revisions]
    if len(revision_numbers) != len(set(revision_numbers)):
        errors.append("revision publication numbers must be unique")

    known_act_ids = set(act_ids)
    for index, revision in enumerate(revisions):
        prefix = f"revision_publications[{index}]"
        for field in ("id", "parent_act_id", "citation", "publication_number",
                      "publication_date", "url", "role"):
            if revision.get(field) in (None, ""):
                errors.append(f"{prefix} missing {field}")
        if revision.get("parent_act_id") not in known_act_ids:
            errors.append(f"{prefix} references an unknown current act")
        url = revision.get("url", "")
        if not valid_portal_url(url):
            errors.append(f"{prefix} URL must use the official portal")
        if not valid_iso_date(revision.get("publication_date")):
            errors.append(f"{prefix} publication_date must be an ISO date")
        reference_url = revision.get("permitted_reference_url")
        if reference_url is not None:
            if not is_permitted_legal_source_url(reference_url):
                errors.append(f"{prefix}.permitted_reference_url must use an approved legal source")
            if revision.get("permitted_reference_provider") != legal_source_provider(reference_url):
                errors.append(f"{prefix}.permitted_reference_provider must match its URL host")
        number = revision.get("publication_number", "")
        if not isinstance(number, str) or not number.isdigit():
            errors.append(f"{prefix} publication_number must contain only digits")
        elif urlparse(url).path.rstrip("/").rsplit("/", 1)[-1] != number:
            errors.append(f"{prefix} publication_number must match the official URL")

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
    unarchived_revisions = sum(
        1 for revision in data["revision_publications"]
        if revision.get("text_status") == "not_archived"
    )
    print(f"OK: {len(data['acts'])} current-law records")
    print(f"OK: {len(data['revision_publications'])} official amendment publication records")
    print(f"NOTE: {pending} current-law records still need an exact official portal locator")
    print(f"NOTE: {unarchived_revisions} amendment texts are not yet archived")
    print("NOTE: inventory completeness is intentionally not claimed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
