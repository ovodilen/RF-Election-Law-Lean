#!/usr/bin/env python3
"""Archive and verify the 2022 and 2023 Tver referendum amendment PDFs."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OPERATIONS = "data/tver_referendum_pre_75_zo_amendment_operations.json"
SOURCES = "data/tver_referendum_pre_75_zo_amendment_sources.json"
CHAIN = "data/tver_referendum_26_zo_source_chain.json"
LEAN = "RFElectionLaw/TverReferendum/PriorAmendmentEvidence.lean"
DOC = "docs/TVER_REFERENDUM_26_ZO_SOURCE_CHAIN.md"
PARENT_ACT_ID = "tver-referendum-law-26-zo-2007"

PDFS = (
    {
        "publication": "6900202207130015",
        "act_id": "tver-referendum-amendment-26-zo-2022",
        "citation": "Закон Тверской области от 13.07.2022 № 26-ЗО",
        "title": "О внесении изменений в закон Тверской области «О референдуме Тверской области»",
        "filename": "6900202207130015.pdf",
        "archive_path": "sources/tver/2022-26-ZO.pdf",
        "manifest_path": "sources/tver/2022-26-ZO.manifest.json",
        "official_url": "https://publication.pravo.gov.ru/Document/View/6900202207130015",
        "download_url": "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202207130015",
        "adopted_on": "2022-06-30",
        "signed_on": "2022-07-13",
        "published_on": "2022-07-13",
        "effective_from": "2022-07-13",
        "byte_length": 277730,
        "sha256": "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
        "page_count": 5,
    },
    {
        "publication": "6900202312260001",
        "act_id": "tver-referendum-amendment-83-zo-2023",
        "citation": "Закон Тверской области от 25.12.2023 № 83-ЗО",
        "title": "О внесении изменений в закон Тверской области «О референдуме Тверской области»",
        "filename": "6900202312260001.pdf",
        "archive_path": "sources/tver/2023-83-ZO.pdf",
        "manifest_path": "sources/tver/2023-83-ZO.manifest.json",
        "official_url": "https://publication.pravo.gov.ru/Document/View/6900202312260001",
        "download_url": "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202312260001",
        "adopted_on": "2023-12-21",
        "signed_on": "2023-12-25",
        "published_on": "2023-12-26",
        "effective_from": "2023-12-26",
        "byte_length": 273679,
        "sha256": "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
        "page_count": 3,
    },
)

PROVENANCE_NOTE = (
    "The complete publication PDF was retrieved from publication.pravo.gov.ru over unencrypted HTTP, "
    "archived byte-for-byte, and is identical by byte length and SHA-256 to the user-provided copy. "
    "The approved provider is recorded as pravo.gov.ru and source_class is "
    "official_publication_unverified_transport. HTTP does not authenticate the server by TLS, "
    "and no document signature was verified."
)


def read_json(root: Path, relative: str) -> dict:
    return json.loads((root / relative).read_text(encoding="utf-8"))


def write_json(root: Path, relative: str, value: dict) -> None:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(value, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def replace_required(content: str, old: str, new: str, label: str) -> str:
    count = content.count(old)
    if count != 1:
        raise ValueError(f"{label}: expected one occurrence, found {count}")
    return content.replace(old, new)


def archive_one(root: Path, source: Path, spec: dict, archived_at: str) -> dict:
    raw = source.read_bytes()
    if len(raw) != spec["byte_length"]:
        raise ValueError(
            f'{spec["publication"]}: expected {spec["byte_length"]} bytes, got {len(raw)}'
        )
    digest = hashlib.sha256(raw).hexdigest()
    if digest != spec["sha256"]:
        raise ValueError(
            f'{spec["publication"]}: SHA-256 mismatch; expected {spec["sha256"]}, got {digest}'
        )
    if not raw.startswith(b"%PDF-"):
        raise ValueError(f'{spec["publication"]}: source does not have a PDF header')

    archive_path = root / spec["archive_path"]
    archive_path.parent.mkdir(parents=True, exist_ok=True)
    archive_path.write_bytes(raw)

    manifest = {
        "schema_version": 1,
        "act_id": spec["act_id"],
        "citation": spec["citation"],
        "title": spec["title"],
        "source_kind": "official_portal_pdf_download_byte_identical_to_user_supplied_scan",
        "source_provider": "pravo.gov.ru",
        "source_class": "official_publication_unverified_transport",
        "source_policy_status": "approved_provider_retrieval_over_http_transport_unverified",
        "source_transport_authenticated": False,
        "retrieval_transport": "http",
        "retrieval_url": spec["download_url"],
        "transport_security": "unencrypted_http",
        "server_authentication": "not_authenticated_by_tls",
        "original_filename": spec["filename"],
        "archive_path": spec["archive_path"],
        "manifest_path": spec["manifest_path"],
        "byte_length": len(raw),
        "sha256": digest,
        "adopted_on": spec["adopted_on"],
        "signed_on": spec["signed_on"],
        "published_on": spec["published_on"],
        "official_publication_number": spec["publication"],
        "official_publication_url": spec["official_url"],
        "effective_from": spec["effective_from"],
        "parent_act_id": PARENT_ACT_ID,
        "page_count": spec["page_count"],
        "user_supplied_copy": {
            "filename": spec["filename"],
            "byte_length": spec["byte_length"],
            "sha256": spec["sha256"],
            "byte_identical": True,
        },
        "provenance_note": PROVENANCE_NOTE,
        "coverage_effect": (
            "none; an amendment publication does not constitute a consolidated parent-act text"
        ),
        "archived_at_utc": archived_at,
    }
    write_json(root, spec["manifest_path"], manifest)
    return manifest


def update_metadata(root: Path, manifests: dict[str, dict]) -> None:
    specs = {spec["publication"]: spec for spec in PDFS}

    operations = read_json(root, OPERATIONS)
    operations["policy"]["source_pdf_binaries_in_repository"] = True
    operations["policy"]["full_primary_amendment_text_archived"] = True
    operations["policy"]["source_provider"] = "pravo.gov.ru"
    operations["policy"]["source_class"] = "official_publication_unverified_transport"
    operations["policy"]["source_transport_authenticated"] = False
    for amendment in operations["amendments"]:
        publication = amendment["official_publication_number"]
        spec = specs[publication]
        source = amendment["source"]
        source.update(
            {
                "source_kind": "official_portal_pdf_download_byte_identical_to_user_supplied_scan",
                "source_provider": "pravo.gov.ru",
                "source_class": "official_publication_unverified_transport",
                "source_policy_status": "approved_provider_retrieval_over_http_transport_unverified",
                "source_transport_authenticated": False,
                "pdf_binary_committed_to_repository": True,
                "archive_path": spec["archive_path"],
                "manifest_path": spec["manifest_path"],
                "archive_retrieval_transport": "http",
                "archive_retrieval_url": spec["download_url"],
                "byte_identity_with_user_supplied_copy_confirmed": True,
                "provenance_note": PROVENANCE_NOTE,
            }
        )
    write_json(root, OPERATIONS, operations)

    sources = read_json(root, SOURCES)
    sources["evidence_policy"]["source_pdf_binaries_archived_in_repository"] = True
    sources["evidence_policy"]["full_primary_amendment_text_archived"] = True
    sources["evidence_policy"]["official_publication_source_provider"] = "pravo.gov.ru"
    sources["evidence_policy"]["source_class"] = "official_publication_unverified_transport"
    sources["evidence_policy"]["source_retrieval_transport"] = "http"
    sources["evidence_policy"]["source_transport_authenticated"] = False
    for amendment in sources["amendments"]:
        publication = amendment["official_publication_number"]
        spec = specs[publication]
        status = amendment["exact_text_status"]
        status.update(
            {
                "full_primary_amendment_text_archived": True,
                "source_provider": "pravo.gov.ru",
                "source_class": "official_publication_unverified_transport",
                "source_transport_authenticated": False,
                "source_pdf_binary_archived_in_repository": True,
                "source_pdf_archive_path": spec["archive_path"],
                "source_pdf_manifest_path": spec["manifest_path"],
                "source_provenance_limitation": PROVENANCE_NOTE,
            }
        )
        amendment["verbatim_source"].update(
            {
                "source_kind": "official_portal_pdf_download_byte_identical_to_user_supplied_scan",
                "source_provider": "pravo.gov.ru",
                "source_class": "official_publication_unverified_transport",
                "source_transport_authenticated": False,
                "pdf_binary_committed_to_repository": True,
                "archive_path": spec["archive_path"],
                "manifest_path": spec["manifest_path"],
                "archive_retrieval_transport": "http",
                "archive_retrieval_url": spec["download_url"],
                "byte_identity_with_user_supplied_copy_confirmed": True,
                "provenance_note": PROVENANCE_NOTE,
            }
        )
    write_json(root, SOURCES, sources)

    chain = read_json(root, CHAIN)
    archived_scans = chain["source_artifacts"]["prior_amendment_user_supplied_pdfs"]
    archived_scans["source_policy_status"] = "user_supplied_copy_intake_only_excluded_from_normative_evidence"
    archived_scans["evidence_role"] = (
        "User-provided copies are retained as intake provenance only; normative transcription "
        "uses the byte-identical copies retrieved from the approved official portal pravo.gov.ru. "
        "The HTTP transfer was not TLS-authenticated."
    )
    for key, publication in (
        ("law_26_zo_2022", "6900202207130015"),
        ("law_83_zo_2023", "6900202312260001"),
    ):
        spec = specs[publication]
        archived_scans[key].update(
            {
                "official_portal_source_provider": "pravo.gov.ru",
                "official_portal_source_class": "official_publication_unverified_transport",
                "source_policy_status": "user_supplied_copy_intake_only_excluded_from_normative_evidence",
                "source_transport_authenticated": False,
                "official_publication_url": spec["official_url"],
                "pdf_binary_committed_to_repository": True,
                "archive_path": spec["archive_path"],
                "manifest_path": spec["manifest_path"],
                "archive_retrieval_transport": "http",
                "archive_retrieval_url": spec["download_url"],
                "byte_identity_with_user_supplied_copy_confirmed": True,
                "provenance_note": PROVENANCE_NOTE,
            }
        )
    chain["source_artifacts"]["prior_amendment_pdf_archive"] = {
        "law_26_zo_2022": manifests["6900202207130015"],
        "law_83_zo_2023": manifests["6900202312260001"],
        "evidence_role": (
            "Complete official publication PDFs retrieved from the approved portal pravo.gov.ru "
            "over HTTP, archived and SHA-256 verified, and byte-identical to user-provided copies. "
            "Transport was not TLS-authenticated and no document signature was verified."
        ),
    }
    chain["open_evidence_gaps"] = [
        gap for gap in chain["open_evidence_gaps"]
        if not gap.startswith("Archive the original user-supplied PDF binaries")
        and not gap.startswith("Revalidate the legacy 2022 and 2023 application ledgers")
    ]
    chain["scope_history"]["prior_amendment_evidence_status"] = (
        "All 21 numbered instructions are transcribed from complete official-publication PDFs "
        "retrieved from publication.pravo.gov.ru. Both PDFs are archived in Git with byte "
        "lengths, SHA-256 values, manifests, and an explicit unauthenticated-HTTP limitation."
    )
    write_json(root, CHAIN, chain)


def update_lean(root: Path) -> None:
    path = root / LEAN
    content = path.read_text(encoding="utf-8")
    required_comment = (
        "The normative operation ledger is transcribed from the complete publication "
        "PDFs retrieved from publication.pravo.gov.ru"
    )
    if required_comment not in content:
        raise ValueError("Lean official-publication evidence comment is missing")

    if "sourcePdfArchivePath : String" not in content:
        content = replace_required(
            content,
            "  sourcePdfPageCount : Nat\n",
            "  sourcePdfPageCount : Nat\n"
            "  sourcePdfArchivePath : String\n"
            "  sourcePdfManifestPath : String\n",
            "Lean source archive fields",
        )

    content = content.replace(
        "sourcePdfPageCount := 5, reportPage := 16",
        'sourcePdfPageCount := 5, sourcePdfArchivePath := "sources/tver/2022-26-ZO.pdf", '
        'sourcePdfManifestPath := "sources/tver/2022-26-ZO.manifest.json", reportPage := 16',
    )
    content = content.replace(
        "sourcePdfPageCount := 3, reportPage := 28",
        'sourcePdfPageCount := 3, sourcePdfArchivePath := "sources/tver/2023-83-ZO.pdf", '
        'sourcePdfManifestPath := "sources/tver/2023-83-ZO.manifest.json", reportPage := 28',
    )
    content = content.replace("sourcePdfBinaryArchived := false", "sourcePdfBinaryArchived := true")

    old_def = (
        "def priorAmendmentSourcePdfsUnarchived : Bool :=\n"
        "  priorAmendmentEvidence.all (fun entry => !entry.sourcePdfBinaryArchived)"
    )
    new_def = (
        "def priorAmendmentSourcePdfsArchived : Bool :=\n"
        "  priorAmendmentEvidence.all (fun entry => entry.sourcePdfBinaryArchived)"
    )
    if old_def in content:
        content = replace_required(content, old_def, new_def, "Lean archive predicate")
    elif "def priorAmendmentSourcePdfsArchived" not in content:
        raise ValueError("Lean archive predicate was not found")

    old_theorem = (
        "theorem priorAmendmentSourcePdfsUnarchived_true :\n"
        "    priorAmendmentSourcePdfsUnarchived = true := by\n"
        "  decide"
    )
    new_theorem = (
        "theorem priorAmendmentSourcePdfsArchived_true :\n"
        "    priorAmendmentSourcePdfsArchived = true := by\n"
        "  decide"
    )
    if old_theorem in content:
        content = replace_required(content, old_theorem, new_theorem, "Lean archive theorem")
    elif "priorAmendmentSourcePdfsArchived_true" not in content:
        raise ValueError("Lean archive theorem was not found")

    if 'sourcePdfArchivePath := "sources/tver/2022-26-ZO.pdf"' not in content:
        raise ValueError("Lean 2022 archive path is missing")
    if 'sourcePdfArchivePath := "sources/tver/2023-83-ZO.pdf"' not in content:
        raise ValueError("Lean 2023 archive path is missing")
    path.write_text(content, encoding="utf-8")


def update_documentation(root: Path) -> None:
    path = root / DOC
    content = path.read_text(encoding="utf-8")
    required_heading = "## Предшествующие поправки 2022 и 2023 годов: официальные публикации"
    if required_heading not in content:
        raise ValueError(
            "Official-publication source-chain section is missing; update the document explicitly"
        )
    required_text = "Полные тексты двух поправок к Закону Тверской области"
    if required_text not in content:
        raise ValueError("Official-publication source-chain section does not describe the archived texts")


def archive_prior_amendments(
    law_26_zo_pdf: Path,
    law_83_zo_pdf: Path,
    root: Path = ROOT,
) -> None:
    # Reuse the first archive timestamp on retries so the workflow is idempotent.
    existing_times = []
    for spec in PDFS:
        manifest_path = root / spec["manifest_path"]
        if manifest_path.is_file():
            existing = json.loads(manifest_path.read_text(encoding="utf-8"))
            if existing.get("sha256") == spec["sha256"]:
                existing_times.append(existing.get("archived_at_utc"))
    archived_at = (
        existing_times[0]
        if len(existing_times) == 2 and existing_times[0] == existing_times[1]
        else datetime.now(timezone.utc).isoformat(timespec="seconds")
    )

    manifests = {}
    for spec, source in zip(PDFS, (law_26_zo_pdf, law_83_zo_pdf), strict=True):
        manifests[spec["publication"]] = archive_one(root, source, spec, archived_at)

    update_metadata(root, manifests)
    update_lean(root)
    update_documentation(root)

    for publication, manifest in manifests.items():
        print(
            f'OK: archived {publication}: {manifest["byte_length"]} bytes, '
            f'SHA-256 {manifest["sha256"]}'
        )
    print("NOTE: source binaries are preserved; consolidated-edition coverage is unchanged.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--law-26-zo-pdf", required=True, type=Path)
    parser.add_argument("--law-83-zo-pdf", required=True, type=Path)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    try:
        archive_prior_amendments(args.law_26_zo_pdf, args.law_83_zo_pdf, args.root)
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as error:
        print(f"Prior Tver amendment archive failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
