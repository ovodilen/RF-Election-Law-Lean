#!/usr/bin/env python3
"""Capture, identify, archive and structurally parse the two supplied official acts."""

from __future__ import annotations

import hashlib
import json
import sys
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from capture_official_text import capture_document
from parse_official_export import parse_export, summarize_preview


ACTS = (
    {
        "act_id": "fz-67-2002",
        "citation": "Федеральный закон от 12.06.2002 № 67-ФЗ",
        "url": "https://pravo.gov.ru/proxy/ips/?savertf=&nd=102076507&page=all",
        "source_path": "sources/federal/fz-67-2002.mht",
        "manifest_path": "sources/federal/fz-67-2002.manifest.json",
        "preview_path": "data/structure-preview/fz-67-2002.json",
        "expected_title": (
            "Об основных гарантиях избирательных прав и права на участие "
            "в референдуме граждан Российской Федерации"
        ),
        "expected_requisites": "Федеральный закон от 12.06.2002 № 67-ФЗ",
        "edition_as_of": "2026-07-26",
        "last_amendment_markers": ("26.07.2026", "261-ФЗ"),
        "edition_note": "Перечень редакций в официальном экспорте заканчивается Федеральным законом от 26.07.2026 № 261-ФЗ.",
    },
    {
        "act_id": "tver-code-20-zo-2003",
        "citation": "Закон Тверской области от 07.04.2003 № 20-ЗО",
        "url": "https://pravo.gov.ru/proxy/ips/?savertf=&nd=117032849&page=all",
        "source_path": "sources/tver/tver-code-20-zo-2003.mht",
        "manifest_path": "sources/tver/tver-code-20-zo-2003.manifest.json",
        "preview_path": "data/structure-preview/tver-code-20-zo-2003.json",
        "expected_title": "Избирательный кодекс Тверской области",
        "expected_requisites": "Закон Тверской области от 07.04.2003 № 20-ЗО",
        "edition_as_of": "2026-11-10",
        "last_amendment_markers": ("09.11.2026", "58-ЗО"),
        "edition_note": "Перечень изменений в официальном экспорте заканчивается Законом Тверской области от 09.11.2026 № 58-ЗО.",
    },
)


def extract_document_text(raw: bytes) -> tuple[str, str, str]:
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [
        part for part in message.walk()
        if part.get_content_type() == "text/html"
    ]
    if message.get_content_type() != "multipart/related" or len(html_parts) != 1:
        raise ValueError(
            "expected one HTML part in a multipart/related official export"
        )
    part = html_parts[0]
    charset = part.get_content_charset() or "windows-1251"
    payload = part.get_payload(decode=True)
    if payload is None:
        raise ValueError("official export contains an undecodable HTML part")
    html = payload.decode(charset, errors="strict")
    return html, charset, hashlib.sha256(payload).hexdigest()


def capture_act(act: dict) -> dict:
    raw, transport_manifest = capture_document(act["url"])
    if transport_manifest["transport_security"] != "tls":
        raise ValueError(f"{act['act_id']}: HTTPS/TLS capture is required")
    if transport_manifest["server_authentication"] != "tls_certificate_validation":
        raise ValueError(f"{act['act_id']}: TLS certificate validation is required")

    html, charset, html_sha256 = extract_document_text(raw)
    for expected in (act["expected_title"], act["expected_requisites"], *act["last_amendment_markers"]):
        if expected not in html:
            raise ValueError(f"{act['act_id']}: expected source marker not found: {expected}")

    source_path = ROOT / act["source_path"]
    source_path.parent.mkdir(parents=True, exist_ok=True)
    source_path.write_bytes(raw)

    parsed = parse_export(
        source_path,
        act_id=act["act_id"],
        reported_url=transport_manifest["final_url"],
        expected_title=act["expected_title"],
        expected_requisites=act["expected_requisites"],
        edition_note=act["edition_note"],
    )
    parsed["source_status"] = "archived_official_https_source"
    parsed["transport_security"] = transport_manifest["transport_security"]
    parsed["server_authentication"] = transport_manifest["server_authentication"]
    parsed["parser_semantics"]["coverage_effect"] = (
        "raw official source bytes are archived in the repository; this preview "
        "is the parser output for those exact bytes"
    )
    preview = summarize_preview(parsed)
    preview_path = ROOT / act["preview_path"]
    preview_path.parent.mkdir(parents=True, exist_ok=True)
    preview_bytes = (
        json.dumps(preview, ensure_ascii=False, separators=(",", ":")) + "\n"
    ).encode("utf-8")
    preview_path.write_bytes(preview_bytes)

    manifest = {
        **transport_manifest,
        "act_id": act["act_id"],
        "citation": act["citation"],
        "document_title": act["expected_title"],
        "document_requisites": act["expected_requisites"],
        "edition_as_of": act["edition_as_of"],
        "html_charset": charset,
        "html_payload_sha256": html_sha256,
        "artifact_path": act["source_path"],
        "structure_artifact_path": act["preview_path"],
        "structure_artifact_sha256": hashlib.sha256(preview_bytes).hexdigest(),
        "article_heading_occurrences": parsed["counts"]["article_heading_occurrences"],
        "section_headings": parsed["counts"]["section_headings"],
        "article_dispositions": parsed["counts"]["article_dispositions"],
    }
    manifest_path = ROOT / act["manifest_path"]
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    return {
        "act_id": act["act_id"],
        "captured_on": transport_manifest["captured_at_utc"][:10],
        "source_path": act["source_path"],
        "source_sha256": transport_manifest["sha256"],
        "source_bytes": transport_manifest["byte_length"],
        "source_url": transport_manifest["final_url"],
        "manifest_path": act["manifest_path"],
        "structure_path": act["preview_path"],
        "structure_sha256": hashlib.sha256(preview_bytes).hexdigest(),
        "edition_as_of": act["edition_as_of"],
        "counts": parsed["counts"],
    }


def update_json(path: Path, transform) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    transform(data)
    path.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def update_coverage(results: list[dict]) -> None:
    result_by_id = {result["act_id"]: result for result in results}

    def update(data: dict) -> None:
        for record in data["acts"]:
            result = result_by_id.get(record["act_id"])
            if result is None:
                continue
            record["stage"] = "structure_parsed"
            record["official_text_artifact"] = {
                "path": result["source_path"],
                "sha256": result["source_sha256"],
                "source_url": result["source_url"],
                "captured_on": result["captured_on"],
                "edition_as_of": result["edition_as_of"],
            }
            record["structure_artifact"] = {
                "path": result["structure_path"],
                "sha256": result["structure_sha256"],
                "source_sha256": result["source_sha256"],
            }
            record["lean_module"] = None

    update_json(ROOT / "data" / "coverage.json", update)


def update_source_intake(results: list[dict]) -> None:
    result_by_id = {result["act_id"]: result for result in results}

    def update(data: dict) -> None:
        data["purpose"] = (
            "Record the original user-provided export fingerprints and the "
            "separate TLS-authenticated official captures archived in Git."
        )
        data["transport_policy"] = (
            "The original user-provided exports were received over HTTP and are "
            "retained as intake evidence only. The repository archive is captured "
            "separately from the exact official HTTPS endpoints with TLS certificate "
            "validation; each capture has a byte-level SHA-256 manifest."
        )
        for record in data["records"]:
            result = result_by_id[record["act_id"]]
            record["repository_status"] = "official_https_capture_archived"
            record["official_https_capture"] = {
                "status": "archived",
                "path": result["source_path"],
                "manifest_path": result["manifest_path"],
                "source_url": result["source_url"],
                "captured_on": result["captured_on"],
                "edition_as_of": result["edition_as_of"],
                "transport_security": "tls",
                "server_authentication": "tls_certificate_validation",
                "sha256": result["source_sha256"],
                "byte_length": result["source_bytes"],
            }
            record["structure_preview"] = {
                "path": result["structure_path"],
                "status": "parsed_from_archived_https_capture",
                "source_sha256": result["source_sha256"],
                "structure_sha256": result["structure_sha256"],
                "note": (
                    "The preview is derived from the exact archived HTTPS capture; "
                    "its source_sha256 must match coverage.official_text_artifact.sha256."
                ),
            }

    update_json(ROOT / "data" / "source_intake.json", update)


def write_initial_results(results: list[dict]) -> None:
    payload = {
        "schema_version": 1,
        "purpose": (
            "Reproducible structural inventory of the two first archived official "
            "sources. These counts describe parser output, not legal correctness "
            "or discovered legal faults."
        ),
        "acts": [
            {
                "act_id": item["act_id"],
                "captured_on": item["captured_on"],
                "edition_as_of": item["edition_as_of"],
                "source_sha256": item["source_sha256"],
                "source_bytes": item["source_bytes"],
                "article_heading_occurrences": item["counts"]["article_heading_occurrences"],
                "section_headings": item["counts"]["section_headings"],
                "article_dispositions": item["counts"]["article_dispositions"],
            }
            for item in results
        ],
    }
    path = ROOT / "results" / "initial-structure.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def main() -> int:
    try:
        results = [capture_act(act) for act in ACTS]
        update_coverage(results)
        update_source_intake(results)
        write_initial_results(results)
    except Exception as error:
        print(f"official source archive failed: {error}", file=sys.stderr)
        return 1

    print(json.dumps(results, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
