#!/usr/bin/env python3
"""Verify already archived MHTML exports when the original staging ZIP was removed."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from import_user_law_zip import SOURCES, inspect_document, validate_existing_intake


def verify_existing_archive(root: Path = ROOT) -> list[dict]:
    manifest_path = root / "data/user-source-archive-manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    records = manifest.get("records", [])
    by_id = {record["act_id"]: record for record in records}
    expected_ids = {source["act_id"] for source in SOURCES}
    if len(records) != len(SOURCES) or set(by_id) != expected_ids:
        raise ValueError("archived source manifest must contain exactly the seven expected MHTML files")

    verified = []
    for source in SOURCES:
        record = by_id[source["act_id"]]
        archive_path = root / record["archive_path"]
        raw = archive_path.read_bytes()
        parsed = inspect_document(raw, source)
        if record["source_sha256"] != parsed["source_sha256"]:
            raise ValueError(f"{source['act_id']}: common manifest SHA-256 mismatch")
        if record["source_byte_length"] != parsed["source_byte_length"]:
            raise ValueError(f"{source['act_id']}: common manifest byte length mismatch")

        file_manifest_path = root / record["manifest_path"]
        file_manifest = json.loads(file_manifest_path.read_text(encoding="utf-8"))
        if file_manifest["source_sha256"] != parsed["source_sha256"]:
            raise ValueError(f"{source['act_id']}: per-file manifest SHA-256 mismatch")
        if file_manifest["archive_path"] != record["archive_path"]:
            raise ValueError(f"{source['act_id']}: per-file manifest archive path mismatch")

        verified.append({
            "act_id": source["act_id"],
            "path": record["archive_path"],
            "byte_length": parsed["source_byte_length"],
            "sha256": parsed["source_sha256"],
        })

    intake = json.loads((root / "data/source_intake.json").read_text(encoding="utf-8"))
    validate_existing_intake(intake)
    intake_records = {item["act_id"]: item for item in intake["records"]}
    for act_id in ("fz-67-2002", "tver-code-20-zo-2003"):
        item = intake_records[act_id]
        archived = by_id[act_id]
        if item.get("repository_status") != "user_supplied_http_copy_archived":
            raise ValueError(f"{act_id}: source intake does not record archived user copy")
        artifact = item.get("repository_artifact", {})
        if artifact.get("sha256") != archived["source_sha256"]:
            raise ValueError(f"{act_id}: source intake archive hash mismatch")
        preview = item.get("structure_preview", {})
        preview_path = root / preview["path"]
        preview_bytes = preview_path.read_bytes()
        if hashlib.sha256(preview_bytes).hexdigest() != preview.get("structure_sha256"):
            raise ValueError(f"{act_id}: structure preview SHA-256 mismatch")
        git_blob_header = f"blob {len(preview_bytes)}\0".encode("ascii")
        if hashlib.sha1(git_blob_header + preview_bytes).hexdigest() != preview.get("git_blob_sha"):
            raise ValueError(f"{act_id}: structure preview Git blob SHA mismatch")

    return verified


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    try:
        verified = verify_existing_archive(args.root)
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as error:
        print(f"archived MHTML verification failed: {error}", file=sys.stderr)
        return 1

    print(f"OK: {len(verified)} archived MHTML files verified")
    for item in verified:
        print(f"OK: {item['act_id']} {item['sha256']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
