#!/usr/bin/env python3
"""Archive official source material for Federal Law No. 20-FZ over validated HTTPS."""
from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from tools.capture_official_text import capture_document  # noqa: E402

REGISTRY = Path("data/fz20_official_source_chain.json")
CAPTURE_DIR = Path("sources/official/2026-12-13")
DOCUMENTS = (
    {
        "key": "official_current_text",
        "url": "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=9&nd=102079678&intelsearch=",
        "artifact": "fz20-current-consolidated.html",
        "manifest": "fz20-current-consolidated.manifest.json",
        "expected_markers": (
            "государственной автоматизированной системы российской федерации",
            "20-фз",
            "учреждений и организаций, созданных для обеспечения деятельности центральной избирательной комиссии российской федерации",
            "23.05.2025",
        ),
    },
    {
        "key": "amendment_115_fz",
        "url": "https://publication.pravo.gov.ru/document/0001202505230024",
        "artifact": "fz115-2025-05-23-original-publication.html",
        "manifest": "fz115-2025-05-23-original-publication.manifest.json",
        "expected_markers": (
            "115-фз",
            "внести в федеральный закон от 10 января 2003 года",
            "государственной автоматизированной системы российской федерации",
        ),
    },
)


def decode_source_text(raw: bytes) -> str:
    candidates = []
    for encoding in ("utf-8-sig", "windows-1251"):
        try:
            candidates.append(raw.decode(encoding))
        except UnicodeDecodeError:
            continue
    candidates.append(raw.decode("utf-8", errors="replace"))
    for candidate in candidates:
        visible = html.unescape(re.sub(r"<[^>]*>", " ", candidate))
        visible = re.sub(r"\s+", " ", visible).casefold()
        if "государственной автоматизированной" in visible or "115-фз" in visible:
            return visible
    return re.sub(r"\s+", " ", html.unescape(candidates[0] if candidates else raw.decode("latin-1"))).casefold()


def validate_document(raw: bytes, manifest: dict, spec: dict) -> None:
    if not raw:
        raise ValueError(f"{spec['key']}: empty official response")
    if manifest.get("transport_security") != "tls":
        raise ValueError(f"{spec['key']}: response was not captured over TLS")
    if manifest.get("server_authentication") != "tls_certificate_validation":
        raise ValueError(f"{spec['key']}: TLS certificate validation was not recorded")
    if manifest.get("final_url", "").split("/", 3)[2] not in {"pravo.gov.ru", "publication.pravo.gov.ru"}:
        raise ValueError(f"{spec['key']}: final URL is not an approved official portal")
    if manifest.get("sha256") != hashlib.sha256(raw).hexdigest():
        raise ValueError(f"{spec['key']}: manifest SHA-256 does not match raw bytes")
    if manifest.get("byte_length") != len(raw):
        raise ValueError(f"{spec['key']}: manifest byte length does not match raw bytes")
    visible = decode_source_text(raw)
    missing = [marker for marker in spec["expected_markers"] if marker not in visible]
    if missing:
        raise ValueError(
            f"{spec['key']}: response did not contain expected legal text markers: {missing}; "
            f"content-type={manifest.get('content_type')!r}, bytes={len(raw)}"
        )


def capture_all(root: Path = ROOT) -> dict:
    registry_path = root / REGISTRY
    registry = json.loads(registry_path.read_text(encoding="utf-8"))
    capture_dir = root / CAPTURE_DIR
    capture_dir.mkdir(parents=True, exist_ok=True)

    for spec in DOCUMENTS:
        raw, manifest = capture_document(spec["url"])
        validate_document(raw, manifest, spec)
        artifact_path = capture_dir / spec["artifact"]
        manifest_path = capture_dir / spec["manifest"]
        artifact_path.write_bytes(raw)
        manifest.update({
            "act_id": "fz-20-2003-gas-vybory",
            "document_role": spec["key"],
            "artifact_path": artifact_path.relative_to(root).as_posix(),
            "official_portal_response": True,
            "server_authenticated_by_tls": True,
        })
        manifest_path.write_text(
            json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        record = registry[spec["key"]]
        record["capture_status"] = "tls_capture_verified"
        record["artifact_path"] = artifact_path.relative_to(root).as_posix()
        record["manifest_path"] = manifest_path.relative_to(root).as_posix()
        record["sha256"] = manifest["sha256"]
        record["byte_length"] = manifest["byte_length"]
        record["final_url"] = manifest["final_url"]
        record["content_type"] = manifest["content_type"]
        record["captured_at_utc"] = manifest["captured_at_utc"]

    registry["capture_policy"]["last_successful_capture_at_utc"] = max(
        registry[key]["captured_at_utc"] for key in ("official_current_text", "amendment_115_fz")
    )
    registry_path.write_text(
        json.dumps(registry, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return registry


def check_all(root: Path = ROOT) -> None:
    registry = json.loads((root / REGISTRY).read_text(encoding="utf-8"))
    for spec in DOCUMENTS:
        record = registry[spec["key"]]
        if record.get("capture_status") != "tls_capture_verified":
            raise ValueError(f"{spec['key']}: official source capture is not verified")
        artifact = root / record["artifact_path"]
        manifest_path = root / record["manifest_path"]
        raw = artifact.read_bytes()
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        validate_document(raw, manifest, spec)
        if record.get("sha256") != manifest["sha256"] or record.get("sha256") != hashlib.sha256(raw).hexdigest():
            raise ValueError(f"{spec['key']}: registry, manifest and raw bytes disagree")
        if record.get("byte_length") != len(raw):
            raise ValueError(f"{spec['key']}: registry byte length mismatch")
        if record.get("final_url") != manifest.get("final_url"):
            raise ValueError(f"{spec['key']}: registry final URL mismatch")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify previously archived official responses")
    args = parser.parse_args()
    if args.check:
        check_all()
        print("FZ 20-FZ official source captures and manifests are valid.")
    else:
        registry = capture_all()
        check_all()
        print(json.dumps({
            "official_current_text": registry["official_current_text"],
            "amendment_115_fz": registry["amendment_115_fz"],
        }, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
