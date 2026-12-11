#!/usr/bin/env python3
"""Archive and register the supplied official-publication PDF for Tver Law No. 75-ZO."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]

PDF = {
    "act_id": "tver-referendum-amendment-75-zo-2026",
    "citation": "Закон Тверской области от 07.12.2026 № 75-ЗО",
    "title": "О внесении изменений в закон Тверской области «О референдуме Тверской области»",
    "original_filename": "Закон Тверской области от 07.12.2026 № 75-ЗО.pdf",
    "archive_path": "sources/tver/2026-75-ZO.pdf",
    "manifest_path": "sources/tver/2026-75-ZO.manifest.json",
    "byte_length": 1893383,
    "sha256": "f6a3d76f751f36292cf413acdf79bba0db1096ed0e8c78ecf56b0502f216bab8",
    "adopted_on": "2026-12-07",
    "passed_by_legislative_assembly_on": "2026-11-27",
    "published_on": "2026-12-10",
    "publication_number": "6900202612100005",
    "official_publication_url": "https://publication.pravo.gov.ru/Document/View/6900202612100005",
    "file_url": "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202612100005",
    "portal_document_id": "c0572e4a-3159-492d-bf87-3c7c47b6f393",
    "effective_from": "2026-12-10",
    "parent_act_id": "tver-referendum-law-26-zo-2007",
    "delayed_application": (
        "По статье 2 части 2 положения статей 10 и 11 базового закона в части "
        "открытия специальных счетов фонда референдума без личного присутствия "
        "применяются к правоотношениям по референдумам, назначенным после 01.01.2028."
    ),
}

def write_json(path: Path, value: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def source_text_status(retrieval_transport: str) -> str:
    return {
        "user_supplied": "user_supplied_official_publication_pdf_archived",
        "https": "official_portal_https_pdf_archived",
        "http": "official_portal_http_pdf_archived",
    }[retrieval_transport]


def archive_pdf(
    source_path: Path,
    root: Path = ROOT,
    retrieval_url: str | None = None,
    retrieval_transport: str = "user_supplied",
) -> dict:
    raw = source_path.read_bytes()
    if len(raw) != PDF["byte_length"]:
        raise ValueError("75-ZO PDF byte length does not match the supplied copy")
    digest = hashlib.sha256(raw).hexdigest()
    if digest != PDF["sha256"]:
        raise ValueError("75-ZO PDF SHA-256 does not match the supplied copy")
    if not raw.startswith(b"%PDF-"):
        raise ValueError("75-ZO source is not a PDF")

    if retrieval_transport not in {"user_supplied", "https", "http"}:
        raise ValueError("unsupported source retrieval transport")
    if retrieval_transport == "user_supplied":
        if retrieval_url is not None:
            raise ValueError("user-supplied copies must not claim a retrieval URL")
    else:
        if not retrieval_url:
            raise ValueError("portal retrieval requires the actual retrieval URL")
        parsed_url = urlparse(retrieval_url)
        if parsed_url.scheme != retrieval_transport or parsed_url.hostname != "publication.pravo.gov.ru":
            raise ValueError("retrieval URL does not match the declared official-portal transport")

    target = root / PDF["archive_path"]
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(raw)

    imported_at = datetime.now(timezone.utc).isoformat(timespec="seconds")
    record = {
        "schema_version": 1,
        "act_id": PDF["act_id"],
        "citation": PDF["citation"],
        "title": PDF["title"],
        "source_kind": (
            "user_supplied_copy_of_official_publication"
            if retrieval_transport == "user_supplied"
            else "official_portal_pdf_download"
        ),
        "retrieval_transport": retrieval_transport,
        "retrieval_url": retrieval_url,
        "transport_security": (
            "not_applicable_user_supplied"
            if retrieval_transport == "user_supplied"
            else "tls_authenticated"
            if retrieval_transport == "https"
            else "unencrypted_http"
        ),
        "server_authentication": (
            "not_performed_user_supplied"
            if retrieval_transport == "user_supplied"
            else "authenticated_by_tls"
            if retrieval_transport == "https"
            else "not_authenticated_by_tls"
        ),
        "original_filename": PDF["original_filename"],
        "archive_path": PDF["archive_path"],
        "byte_length": len(raw),
        "sha256": digest,
        "adopted_on": PDF["adopted_on"],
        "passed_by_legislative_assembly_on": PDF["passed_by_legislative_assembly_on"],
        "published_on": PDF["published_on"],
        "official_publication_number": PDF["publication_number"],
        "official_publication_url": PDF["official_publication_url"],
        "effective_from": PDF["effective_from"],
        "parent_act_id": PDF["parent_act_id"],
        "page_count": 14,
        "delayed_application": PDF["delayed_application"],
        "provenance_note": (
            "This user-supplied copy matches the pinned size and SHA-256."
            if retrieval_transport == "user_supplied"
            else (
                f"Downloaded from the official publication portal over {retrieval_transport.upper()}; "
                "the PDF bytes match the copy supplied for this project and the metadata API record. "
                "HTTP transport does not authenticate the server by TLS."
                if retrieval_transport == "http"
                else "Downloaded from the official publication portal over TLS; the PDF bytes match the supplied copy and metadata API record."
            )
        ),
        "coverage_effect": "none; an amendment PDF does not constitute a consolidated base-act text",
        "archived_at_utc": imported_at,
    }
    write_json(root / PDF["manifest_path"], record)

    combined_path = root / "data/user-source-archive-manifest.json"
    combined = json.loads(combined_path.read_text(encoding="utf-8"))
    combined["schema_version"] = 2
    amendments = combined.setdefault("amendments", [])
    amendments[:] = [item for item in amendments if item.get("act_id") != PDF["act_id"]]
    amendments.append(record)
    combined["generated_at_utc"] = imported_at
    write_json(combined_path, combined)

    inventory_path = root / "data/inventory.json"
    inventory = json.loads(inventory_path.read_text(encoding="utf-8"))
    amendment = {
        "id": PDF["act_id"],
        "parent_act_id": PDF["parent_act_id"],
        "citation": PDF["citation"],
        "adopted_on": PDF["adopted_on"],
        "publication_number": PDF["publication_number"],
        "publication_date": PDF["published_on"],
        "url": PDF["official_publication_url"],
        "role": "latest_known_amendment",
        "effective_from": PDF["effective_from"],
        "text_status": source_text_status(retrieval_transport),
        "source_artifact": {
            "path": PDF["archive_path"],
            "sha256": digest,
            "byte_length": len(raw),
        },
        "delayed_application": PDF["delayed_application"],
    }
    revisions = inventory.setdefault("revision_publications", [])
    revisions[:] = [item for item in revisions if item.get("id") != amendment["id"]]
    revisions.append(amendment)

    parent = next(
        item for item in inventory["acts"] if item.get("id") == PDF["parent_act_id"]
    )
    parent["latest_known_official_amendment"] = {
        "citation": PDF["citation"],
        "publication_number": PDF["publication_number"],
        "publication_date": PDF["published_on"],
        "url": PDF["official_publication_url"],
        "effective_from": PDF["effective_from"],
        "text_status": source_text_status(retrieval_transport),
    }
    write_json(inventory_path, inventory)

    print(f"OK: archived {PDF['citation']} ({len(raw)} bytes, SHA-256 {digest})")
    print("NOTE: source copy is preserved; consolidated-text coverage remains unchanged.")
    return record


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path, help="path to the supplied 75-ZO PDF")
    parser.add_argument("--root", type=Path, default=ROOT, help="repository working tree")
    parser.add_argument("--retrieval-url", help="exact URL used to obtain this PDF")
    parser.add_argument(
        "--retrieval-transport",
        choices=("user_supplied", "https", "http"),
        default="user_supplied",
        help="how the PDF bytes entered the archive",
    )
    args = parser.parse_args()
    try:
        archive_pdf(args.pdf, args.root, args.retrieval_url, args.retrieval_transport)
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as error:
        print(f"75-ZO PDF archive failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
