#!/usr/bin/env python3
"""Import the seven user-supplied election-law MHTML exports without changing their bytes."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from html.parser import HTMLParser
from datetime import datetime, timezone
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AS_OF = "2026-12-11"
OUTPUT_DIR = Path("sources/user-provided") / AS_OF

SOURCES = (
    {
        "act_id": "fz-67-2002",
        "original_filename": "ФЗ-67-ФЗ-12_06_2002.rtf",
        "archive_name": "fz-67-2002.mht",
        "citation": "Федеральный закон от 12.06.2002 № 67-ФЗ",
        "title": "Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации",
        "source_sha256": "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba",
        "source_byte_length": 1147641,
        "html_sha256": "eef2c087b38d34a2c924053ebb91f17d010d88a24145c5881cd1a8376b5197f6",
        "html_byte_length": 1136953,
        "last_amendment_date": "26.07.2026",
        "last_amendment_number": "261-ФЗ",
        "official_portal_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507",
        "provenance": "reported_http_in_existing_source_intake",
    },
    {
        "act_id": "tver-local-referendum-law-70-zo-2018",
        "original_filename": "З-70-ЗО-10_12_2018.rtf",
        "archive_name": "tver-local-referendum-law-70-zo-2018.mht",
        "citation": "Закон Тверской области от 10.12.2018 № 70-ЗО",
        "title": "О местном референдуме в Тверской области",
        "source_sha256": "7146502fb7adf52e6e054607af5b3c4e814f6b512d03c3d4a1fc5d7a020cf9e7",
        "source_byte_length": 456740,
        "html_sha256": "0ddfaf8e748689cfe0a2f5d9650d8b8c5dfd6cad29c0599e1dcd2c253c93b819",
        "html_byte_length": 449834,
        "last_amendment_date": "25.12.2023",
        "last_amendment_number": "84-ЗО",
        "official_portal_locator": "https://publication.pravo.gov.ru/Document/View/6900201812110004",
        "provenance": "origin_not_embedded_in_upload",
    },
    {
        "act_id": "tver-referendum-law-26-zo-2007",
        "original_filename": "З-26-ЗО-12_04_2007.rtf",
        "archive_name": "tver-referendum-law-26-zo-2007.mht",
        "citation": "Закон Тверской области от 12.04.2007 № 26-ЗО",
        "title": "О референдуме Тверской области",
        "source_sha256": "d45821274c72c524c86e27597afa5f79c996fca248ef8c0f4121ad0551688b90",
        "source_byte_length": 398264,
        "html_sha256": "1844ee3b2b0b4ac1931c40effa98744f37de307970a3e75e3bcf57a4b90365fa",
        "html_byte_length": 393592,
        "last_amendment_date": "25.12.2023",
        "last_amendment_number": "83-ЗО",
        "official_portal_locator": None,
        "provenance": "origin_not_embedded_in_upload",
    },
    {
        "act_id": "fkz-5-2004-referendum",
        "original_filename": "ФКЗ-5-ФКЗ-28_06_2004.rtf",
        "archive_name": "fkz-5-2004-referendum.mht",
        "citation": "Федеральный конституционный закон от 28.06.2004 № 5-ФКЗ",
        "title": "О референдуме Российской Федерации",
        "source_sha256": "0b934387caf7fab0a8a77d43ed654340d76c3d09b0d7b8267ae685fb841eb87f",
        "source_byte_length": 423034,
        "html_sha256": "4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b",
        "html_byte_length": 421974,
        "last_amendment_date": "30.12.2021",
        "last_amendment_number": "4-ФКЗ",
        "official_portal_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=0&nd=102087594",
        "provenance": "origin_not_embedded_in_upload",
    },
    {
        "act_id": "fz-20-2003-gas-vybory",
        "original_filename": "ФЗ-20-ФЗ-10_01_2003.rtf",
        "archive_name": "fz-20-2003-gas-vybory.mht",
        "citation": "Федеральный закон от 10.01.2003 № 20-ФЗ",
        "title": "О Государственной автоматизированной системе Российской Федерации «Выборы»",
        "source_sha256": "6d563687741e91c20e6939e61da8a48bcc4c619348eddc2d22f2c498bec17405",
        "source_byte_length": 77640,
        "html_sha256": "ca49145d971409a1652e021b5cc318b785d7a09effe9f4a14838d927bf5cd813",
        "html_byte_length": 76632,
        "last_amendment_date": "23.05.2025",
        "last_amendment_number": "115-ФЗ",
        "official_portal_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=9&nd=102079678&intelsearch=",
        "provenance": "origin_not_embedded_in_upload",
    },
    {
        "act_id": "fz-19-2003",
        "original_filename": "ФЗ-19-ФЗ-10_01_2003.rtf",
        "archive_name": "fz-19-2003.mht",
        "citation": "Федеральный закон от 10.01.2003 № 19-ФЗ",
        "title": "О выборах Президента Российской Федерации",
        "source_sha256": "5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e",
        "source_byte_length": 684590,
        "html_sha256": "d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d",
        "html_byte_length": 678682,
        "last_amendment_date": "08.08.2024",
        "last_amendment_number": "232-ФЗ",
        "official_portal_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=0&nd=102079674",
        "provenance": "origin_not_embedded_in_upload",
    },
    {
        "act_id": "tver-code-20-zo-2003",
        "original_filename": "З-20-ЗО-07_04_2003.rtf",
        "archive_name": "tver-code-20-zo-2003.mht",
        "citation": "Закон Тверской области от 07.04.2003 № 20-ЗО",
        "title": "Избирательный кодекс Тверской области",
        "source_sha256": "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747",
        "source_byte_length": 1316092,
        "html_sha256": "0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b",
        "html_byte_length": 1303598,
        "last_amendment_date": "09.11.2026",
        "last_amendment_number": "58-ЗО",
        "official_portal_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849",
        "provenance": "reported_http_in_existing_source_intake",
    },
)


class VisibleTextParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.parts: list[str] = []

    def handle_data(self, data: str) -> None:
        self.parts.append(data)


def normalize_text(value: str) -> str:
    quotes = str.maketrans({"«": '"', "»": '"', "„": '"', "“": '"', "”": '"'})
    return " ".join(value.translate(quotes).replace("\\xa0", " ").split())


def visible_text(html: str) -> str:
    parser = VisibleTextParser()
    parser.feed(html)
    parser.close()
    return normalize_text(" ".join(parser.parts))


def validate_members(names: list[str], expected: tuple[dict, ...] = SOURCES) -> list[str]:
    if len(names) != len(set(names)):
        raise ValueError("ZIP contains duplicate member names")
    expected_names = {item["original_filename"] for item in expected}
    actual_names = set(names)
    missing = sorted(expected_names - actual_names)
    extra = sorted(actual_names - expected_names)
    if missing or extra:
        raise ValueError(f"ZIP member set mismatch; missing={missing}; extra={extra}")
    return names


def inspect_document(raw: bytes, source: dict) -> dict:
    if len(raw) != source["source_byte_length"]:
        raise ValueError(f"{source['act_id']}: original file byte length mismatch")
    if hashlib.sha256(raw).hexdigest() != source["source_sha256"]:
        raise ValueError(f"{source['act_id']}: original file SHA-256 mismatch")

    message = BytesParser(policy=policy.default).parsebytes(raw)
    if message.get_content_type() != "multipart/related":
        raise ValueError(f"{source['act_id']}: expected multipart/related")
    parts = [
        part for part in message.walk()
        if part.get_content_type() == "text/html"
    ]
    if len(parts) != 1:
        raise ValueError(f"{source['act_id']}: expected exactly one text/html MIME part")

    part = parts[0]
    charset = (part.get_content_charset() or "windows-1251").lower()
    if charset != "windows-1251":
        raise ValueError(f"{source['act_id']}: unexpected HTML charset {charset}")
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError(f"{source['act_id']}: HTML payload cannot be decoded")
    if len(html_bytes) != source["html_byte_length"]:
        raise ValueError(f"{source['act_id']}: HTML payload byte length mismatch")
    if hashlib.sha256(html_bytes).hexdigest() != source["html_sha256"]:
        raise ValueError(f"{source['act_id']}: HTML payload SHA-256 mismatch")

    html = html_bytes.decode(charset, errors="strict")
    text = visible_text(html)
    for marker in (source["title"], source["last_amendment_date"], source["last_amendment_number"]):
        if normalize_text(marker) not in text:
            raise ValueError(f"{source['act_id']}: expected document marker not found: {marker}")

    return {
        "act_id": source["act_id"],
        "citation": source["citation"],
        "title": source["title"],
        "original_filename": source["original_filename"],
        "archive_path": (OUTPUT_DIR / source["archive_name"]).as_posix(),
        "source_byte_length": len(raw),
        "source_sha256": hashlib.sha256(raw).hexdigest(),
        "container_media_type": message.get_content_type(),
        "html_part_count": len(parts),
        "html_charset": charset,
        "html_payload_byte_length": len(html_bytes),
        "html_payload_sha256": hashlib.sha256(html_bytes).hexdigest(),
        "latest_amendment_listed": f"{source['last_amendment_date']} {source['last_amendment_number']}",
        "official_portal_locator": source["official_portal_locator"],
        "provenance": source["provenance"],
        "coverage_effect": "none; user-supplied copy is not an authenticated official HTTPS capture",
    }


def validate_existing_intake(intake: dict, expected: tuple[dict, ...] = SOURCES) -> None:
    records = {item["act_id"]: item for item in intake.get("records", [])}
    for source in expected:
        if source["provenance"] != "reported_http_in_existing_source_intake":
            continue
        record = records.get(source["act_id"])
        if record is None:
            raise ValueError(f"{source['act_id']}: expected prior source-intake record")
        if record.get("original_file_sha256") != source["source_sha256"]:
            raise ValueError(f"{source['act_id']}: source-intake SHA-256 does not match")
        if record.get("retrieval_transport") != "http":
            raise ValueError(f"{source['act_id']}: prior HTTP transport evidence does not match")


def write_json(path: Path, value: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def import_archive(zip_path: Path, root: Path = ROOT) -> dict:
    intake_path = root / "data/source_intake.json"
    intake = json.loads(intake_path.read_text(encoding="utf-8"))
    validate_existing_intake(intake)
    zip_bytes = zip_path.read_bytes()
    zip_sha256 = hashlib.sha256(zip_bytes).hexdigest()
    with zipfile.ZipFile(zip_path) as archive:
        files = [item for item in archive.infolist() if not item.is_dir()]
        validate_members([item.filename for item in files])
        by_name = {item.filename: item for item in files}
        raw_by_id = {}
        records = []
        for source in SOURCES:
            raw = archive.read(by_name[source["original_filename"]])
            records.append(inspect_document(raw, source))
            raw_by_id[source["act_id"]] = (source, raw)

    imported_at = datetime.now(timezone.utc).isoformat(timespec="seconds")
    records_by_id = {item["act_id"]: item for item in records}
    for source, raw in raw_by_id.values():
        record = records_by_id[source["act_id"]]
        target = root / record["archive_path"]
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(raw)
        record["manifest_path"] = (OUTPUT_DIR / f"{source['act_id']}.manifest.json").as_posix()
        record["archived_at_utc"] = imported_at
        write_json(root / record["manifest_path"], {
            "schema_version": 1,
            "act_id": source["act_id"],
            "citation": source["citation"],
            "source_kind": "user_supplied_mhtml_export",
            "original_filename": source["original_filename"],
            "archive_path": record["archive_path"],
            "source_byte_length": record["source_byte_length"],
            "source_sha256": record["source_sha256"],
            "html_part_count": record["html_part_count"],
            "html_charset": record["html_charset"],
            "html_payload_byte_length": record["html_payload_byte_length"],
            "html_payload_sha256": record["html_payload_sha256"],
            "reported_provenance": source["provenance"],
            "official_portal_locator": source["official_portal_locator"],
            "coverage_effect": "none; user-supplied bytes are not an authenticated HTTPS capture",
        })

    for record in intake["records"]:
        imported = records_by_id[record["act_id"]]
        record["repository_status"] = "user_supplied_http_copy_archived"
        record["repository_artifact"] = {
            "status": "archived_user_supplied_http_copy",
            "path": imported["archive_path"],
            "manifest_path": imported["manifest_path"],
            "sha256": imported["source_sha256"],
            "byte_length": imported["source_byte_length"],
            "retrieval_transport": "http",
            "transport_security": "unencrypted_http",
            "server_authentication": "not_authenticated_by_tls",
            "imported_at_utc": imported_at,
        }
    for act_id in ("fz-67-2002", "tver-code-20-zo-2003"):
        intake_record = next(item for item in intake["records"] if item["act_id"] == act_id)
        imported = records_by_id[act_id]
        preview_info = intake_record.get("structure_preview")
        if not preview_info:
            continue

        preview_path = root / preview_info["path"]
        preview = json.loads(preview_path.read_text(encoding="utf-8"))
        preview["source_status"] = "archived_user_supplied_http_copy"
        preview["source_archive_path"] = imported["archive_path"]
        preview["source_archive_sha256"] = imported["source_sha256"]
        preview["source_archive_byte_length"] = imported["source_byte_length"]
        preview["parser_semantics"]["coverage_effect"] = (
            "none; raw MHTML is archived, but this derived structure preview is not an authenticated official text artifact"
        )
        preview_bytes = json.dumps(
            preview, ensure_ascii=False, separators=(",", ":")
        ).encode("utf-8")
        preview_path.write_bytes(preview_bytes)

        preview_info["status"] = "derived_preview_only_not_coverage_artifact"
        preview_info["note"] = (
            "The original MHTML is archived byte-for-byte; this structure preview remains derived "
            "data and does not advance official text coverage."
        )
        preview_info["structure_sha256"] = hashlib.sha256(preview_bytes).hexdigest()
        git_blob_header = f"blob {len(preview_bytes)}\0".encode("ascii")
        preview_info["git_blob_sha"] = hashlib.sha1(git_blob_header + preview_bytes).hexdigest()

    write_json(intake_path, intake)

    manifest = {
        "schema_version": 1,
        "received_on": AS_OF,
        "generated_at_utc": imported_at,
        "original_upload_filename": zip_path.name,
        "original_upload_byte_length": len(zip_bytes),
        "original_upload_sha256": zip_sha256,
        "purpose": "Byte-preserving archive of seven user-supplied MHTML election-law exports.",
        "provenance_policy": (
            "For 67-FZ and the Tver Electoral Code, existing source_intake records report HTTP retrieval, "
            "which is not TLS-authenticated. For the other five files, the supplied ZIP contains no reliable "
            "retrieval URL or transport evidence. Do not infer official HTTPS provenance from titles or hashes."
        ),
        "coverage_effect": (
            "none; user-supplied files may be used for review and parsing, but official text coverage "
            "requires independently authenticated HTTPS capture and edition review"
        ),
        "records": records,
    }
    write_json(root / "data/user-source-archive-manifest.json", manifest)
    return manifest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="path to the supplied zakony.zip")
    parser.add_argument("--root", type=Path, default=ROOT, help="repository working tree")
    args = parser.parse_args()
    try:
        manifest = import_archive(args.archive, args.root)
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as error:
        print(f"source import failed: {error}", file=sys.stderr)
        return 1

    print(f"OK: imported {len(manifest['records'])} legal source files")
    for item in manifest["records"]:
        print(f"OK: {item['act_id']} {item['source_sha256']}")
    print("NOTE: source byte integrity verified; official origin and legal effect are not established.")
    print("NOTE: official text coverage is intentionally unchanged.")
    print(f"MANIFEST: {args.root / 'data/user-source-archive-manifest.json'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
