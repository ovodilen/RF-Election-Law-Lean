#!/usr/bin/env python3
"""Archive the exact user-provided MHTML exports without overstating provenance."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from parse_official_export import parse_export, summarize_preview


ACTS = (
    {
        "act_id": "fz-67-2002",
        "argument": "fz67",
        "source_path": "sources/user-provided/fz-67-2002.mht",
        "manifest_path": "sources/user-provided/fz-67-2002.manifest.json",
        "preview_path": "data/structure-preview/fz-67-2002.json",
        "expected_title": (
            "Об основных гарантиях избирательных прав и права на участие "
            "в референдуме граждан Российской Федерации"
        ),
        "expected_requisites": "Федеральный закон от 12.06.2002 № 67-ФЗ",
        "edition_note": (
            "Пользовательский экспорт содержит перечень редакций, заканчивающийся "
            "Федеральным законом от 26.07.2026 № 261-ФЗ."
        ),
    },
    {
        "act_id": "tver-code-20-zo-2003",
        "argument": "tver_code",
        "source_path": "sources/user-provided/tver-code-20-zo-2003.mht",
        "manifest_path": "sources/user-provided/tver-code-20-zo-2003.manifest.json",
        "preview_path": "data/structure-preview/tver-code-20-zo-2003.json",
        "expected_title": "Избирательный кодекс Тверской области",
        "expected_requisites": "Закон Тверской области от 07.04.2003 № 20-ЗО",
        "edition_note": (
            "Пользовательский экспорт содержит перечень изменений, заканчивающийся "
            "Законом Тверской области от 09.11.2026 № 58-ЗО."
        ),
    },
)


def validate_user_export(raw: bytes, intake_record: dict, act: dict) -> tuple[str, bytes]:
    if len(raw) != intake_record["original_file_size_bytes"]:
        raise ValueError(f"{act['act_id']}: uploaded file size does not match intake evidence")
    source_sha = hashlib.sha256(raw).hexdigest()
    if source_sha != intake_record["original_file_sha256"]:
        raise ValueError(f"{act['act_id']}: uploaded file SHA-256 does not match intake evidence")

    message = BytesParser(policy=policy.default).parsebytes(raw)
    if message.get_content_type() != "multipart/related":
        raise ValueError(f"{act['act_id']}: expected multipart/related source container")

    html_parts = [
        part for part in message.walk()
        if part.get_content_type() == "text/html"
    ]
    if len(html_parts) != 1:
        raise ValueError(f"{act['act_id']}: expected exactly one HTML payload")

    part = html_parts[0]
    charset = part.get_content_charset() or "windows-1251"
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError(f"{act['act_id']}: HTML payload cannot be decoded")
    html = html_bytes.decode(charset, errors="strict")

    expected = (
        act["expected_title"],
        act["expected_requisites"],
        intake_record["embedded_document"]["last_amendment_listed_in_text"],
    )
    for marker in expected:
        if marker not in html:
            raise ValueError(f"{act['act_id']}: expected source marker not found: {marker}")

    if len(html_bytes) != intake_record["decoded_html_payload_size_bytes"]:
        raise ValueError(f"{act['act_id']}: HTML payload size does not match intake evidence")
    if hashlib.sha256(html_bytes).hexdigest() != intake_record["decoded_html_payload_sha256"]:
        raise ValueError(f"{act['act_id']}: HTML payload SHA-256 does not match intake evidence")

    return charset, html_bytes


def write_json(path: Path, value: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(value, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def archive_one(
    source_file: Path,
    root: Path,
    act: dict,
    intake_record: dict,
    imported_at_utc: str,
) -> dict:
    raw = source_file.read_bytes()
    charset, html_bytes = validate_user_export(raw, intake_record, act)

    target = root / act["source_path"]
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(raw)

    parsed = parse_export(
        target,
        act_id=act["act_id"],
        reported_url=intake_record["reported_download_url"],
        expected_title=act["expected_title"],
        expected_requisites=act["expected_requisites"],
        edition_note=act["edition_note"],
    )
    parsed["source_status"] = "archived_user_supplied_http_copy"
    parsed["transport_security"] = "unencrypted_http"
    parsed["server_authentication"] = "not_authenticated_by_tls"
    parsed["parser_semantics"]["coverage_effect"] = (
        "none; these exact user-provided bytes are preserved, but HTTP does not "
        "authenticate the portal server, so official text coverage is not advanced"
    )

    preview = summarize_preview(parsed)
    preview_path = root / act["preview_path"]
    write_json(preview_path, preview)

    manifest = {
        "schema_version": 1,
        "act_id": act["act_id"],
        "source_kind": "user_supplied_official_portal_export",
        "original_filename": intake_record["provided_filename"],
        "reported_download_url": intake_record["reported_download_url"],
        "retrieval_transport": "http",
        "transport_security": "unencrypted_http",
        "server_authentication": "not_authenticated_by_tls",
        "imported_at_utc": imported_at_utc,
        "archive_path": act["source_path"],
        "archive_byte_length": len(raw),
        "archive_sha256": hashlib.sha256(raw).hexdigest(),
        "html_charset": charset,
        "html_payload_byte_length": len(html_bytes),
        "html_payload_sha256": hashlib.sha256(html_bytes).hexdigest(),
        "document_title": act["expected_title"],
        "document_requisites": act["expected_requisites"],
        "latest_amendment_listed_in_export": (
            intake_record["embedded_document"]["last_amendment_listed_in_text"]
        ),
        "structure_preview_path": act["preview_path"],
        "structure_preview_sha256": hashlib.sha256(
            preview_path.read_bytes()
        ).hexdigest(),
        "coverage_effect": "none; remain at locator_recorded",
        "limitations": [
            "The original user upload was received over unencrypted HTTP.",
            "The digest proves byte identity, not server origin or legal force.",
            "Edition and current legal effect require separate amendment and commencement review.",
        ],
    }
    write_json(root / act["manifest_path"], manifest)

    return {
        "act_id": act["act_id"],
        "source_path": act["source_path"],
        "manifest_path": act["manifest_path"],
        "source_sha256": manifest["archive_sha256"],
        "source_byte_length": len(raw),
        "structure_preview_path": act["preview_path"],
        "structure_preview_sha256": manifest["structure_preview_sha256"],
        "latest_amendment_listed_in_export": manifest["latest_amendment_listed_in_export"],
        "counts": parsed["counts"],
    }


def update_source_intake(
    root: Path,
    results: list[dict],
    imported_at_utc: str,
) -> None:
    path = root / "data" / "source_intake.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    results_by_id = {item["act_id"]: item for item in results}

    for record in data["records"]:
        result = results_by_id[record["act_id"]]
        record["repository_status"] = "user_supplied_http_copy_archived"
        record["repository_artifact"] = {
            "status": "archived_user_supplied_http_copy",
            "path": result["source_path"],
            "manifest_path": result["manifest_path"],
            "sha256": result["source_sha256"],
            "byte_length": result["source_byte_length"],
            "retrieval_transport": "http",
            "transport_security": "unencrypted_http",
            "server_authentication": "not_authenticated_by_tls",
            "imported_at_utc": imported_at_utc,
        }
        record["structure_preview"] = {
            "path": result["structure_preview_path"],
            "status": "derived_from_archived_user_supplied_http_copy",
            "source_sha256": result["source_sha256"],
            "structure_sha256": result["structure_preview_sha256"],
            "note": (
                "Preview was regenerated from the exact archived user upload. "
                "It does not authenticate the official portal origin or advance coverage."
            ),
        }

    write_json(path, data)


def write_results(root: Path, results: list[dict], imported_at_utc: str) -> None:
    payload = {
        "schema_version": 1,
        "generated_at_utc": imported_at_utc,
        "result_type": "structural_inventory_only",
        "source_provenance": "user_supplied_http_export_unverified_by_tls",
        "purpose": (
            "Parser-produced structural counts for two user-provided exports. "
            "These are not legal fault counts and do not establish legal correctness."
        ),
        "acts": [
            {
                "act_id": item["act_id"],
                "source_path": item["source_path"],
                "source_sha256": item["source_sha256"],
                "source_byte_length": item["source_byte_length"],
                "structure_preview_path": item["structure_preview_path"],
                "structure_preview_sha256": item["structure_preview_sha256"],
                "latest_amendment_listed_in_export": item["latest_amendment_listed_in_export"],
                "article_heading_occurrences": item["counts"]["article_heading_occurrences"],
                "section_headings": item["counts"]["section_headings"],
                "article_dispositions": item["counts"]["article_dispositions"],
            }
            for item in results
        ],
    }
    write_json(root / "results" / "initial-structure.json", payload)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Preserve and verify the exact user-provided official-portal exports."
    )
    parser.add_argument("--fz67", type=Path, required=True, help="Path to the supplied 67-FZ MHTML export")
    parser.add_argument("--tver-code", type=Path, required=True, help="Path to the supplied Tver Electoral Code MHTML export")
    args = parser.parse_args()

    try:
        intake = json.loads(
            (ROOT / "data" / "source_intake.json").read_text(encoding="utf-8")
        )
        records = {record["act_id"]: record for record in intake["records"]}
        sources = {"fz67": args.fz67, "tver_code": args.tver_code}
        imported_at_utc = datetime.now(timezone.utc).isoformat(timespec="seconds")
        results = [
            archive_one(
                sources[act["argument"]],
                ROOT,
                act,
                records[act["act_id"]],
                imported_at_utc,
            )
            for act in ACTS
        ]
        update_source_intake(ROOT, results, imported_at_utc)
        write_results(ROOT, results, imported_at_utc)
    except (OSError, ValueError, KeyError) as error:
        print(f"user source import failed: {error}", file=sys.stderr)
        return 1

    print(json.dumps(results, ensure_ascii=False, indent=2))
    print("Coverage intentionally remains at locator_recorded: source transport was HTTP.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
