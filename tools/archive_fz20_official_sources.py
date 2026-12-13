#!/usr/bin/env python3
"""Archive official source material for Federal Law No. 20-FZ over validated HTTPS."""
from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import HTTPError, URLError

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from tools.capture_official_text import capture_document  # noqa: E402

REGISTRY = Path("data/fz20_official_source_chain.json")
CAPTURE_DIR = Path("sources/official/2026-12-13")
DOCUMENTS = (
    {
        "key": "amendment_115_fz",
        "url": "https://publication.pravo.gov.ru/document/0001202505230024",
        "artifact": "fz115-2025-05-23-original-publication.html",
        "manifest": "fz115-2025-05-23-original-publication.manifest.json",
        "expected_markers": (
            "115-фз",
            "внести в федеральный закон от 10 января 2003 года",
            "государственной автоматизированной системы российской федерации",
            "подпункт 10 пункта 1 статьи 2",
            "подпункт 2 пункта 2 статьи 6",
            "пункт 2 статьи 14",
            "статье 15",
            "пункт 1 статьи 18",
            "пункт 2 статьи 18",
        ),
    },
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
    captured_now = 0
    failures: list[str] = []

    for spec in DOCUMENTS:
        record = registry[spec["key"]]
        if record.get("capture_status") == "tls_capture_verified":
            existing = root / record["artifact_path"]
            existing_manifest = root / record["manifest_path"]
            if existing.is_file() and existing_manifest.is_file():
                validate_document(
                    existing.read_bytes(),
                    json.loads(existing_manifest.read_text(encoding="utf-8")),
                    spec,
                )
                continue

        raw = None
        manifest = None
        last_error = None
        attempt_count = 0
        attempt_started_at = datetime.now(timezone.utc).isoformat(timespec="seconds")
        for attempt in range(2):
            attempt_count += 1
            try:
                raw, manifest = capture_document(spec["url"], timeout_seconds=12)
                validate_document(raw, manifest, spec)
                break
            except (HTTPError, URLError, TimeoutError, OSError, ValueError) as error:
                last_error = error
                raw = None
                manifest = None
                if attempt == 0:
                    time.sleep(2)

        if raw is None or manifest is None:
            record["capture_status"] = "capture_failed"
            record["last_capture_error"] = f"{type(last_error).__name__}: {last_error}"
            if spec["key"] == "amendment_115_fz":
                amendment = next(
                    item for item in registry["amendment_history"]["acts"]
                    if item["number"] == "115-ФЗ"
                )
                amendment["publication_status"] = "official_publication_tls_capture_failed"
                amendment["last_capture_error"] = record["last_capture_error"]
            record.setdefault("capture_attempts", []).append({
                "attempted_at_utc": attempt_started_at,
                "requested_url": spec["url"],
                "attempt_count": attempt_count,
                "result": "capture_failed",
                "error": record["last_capture_error"],
            })
            failures.append(f"{spec['key']}: {record['last_capture_error']}")
            registry_path.write_text(
                json.dumps(registry, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            continue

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
        record["capture_status"] = "tls_capture_verified"
        record.pop("last_capture_error", None)
        record["artifact_path"] = artifact_path.relative_to(root).as_posix()
        record["manifest_path"] = manifest_path.relative_to(root).as_posix()
        record["sha256"] = manifest["sha256"]
        record["byte_length"] = manifest["byte_length"]
        record["final_url"] = manifest["final_url"]
        record["content_type"] = manifest["content_type"]
        record["captured_at_utc"] = manifest["captured_at_utc"]
        record.setdefault("capture_attempts", []).append({
            "attempted_at_utc": attempt_started_at,
            "requested_url": spec["url"],
            "attempt_count": attempt_count,
            "result": "tls_capture_verified",
            "sha256": manifest["sha256"],
        })
        if spec["key"] == "amendment_115_fz":
            for amendment in registry["amendment_history"]["acts"]:
                if amendment["number"] == "115-ФЗ":
                    amendment["publication_status"] = "official_tls_copy_archived"
                    amendment["artifact_path"] = record["artifact_path"]
                    amendment["manifest_path"] = record["manifest_path"]
                    amendment["sha256"] = record["sha256"]
                    amendment["byte_length"] = record["byte_length"]
                    amendment.pop("last_capture_error", None)
                    break
        captured_now += 1
        registry_path.write_text(
            json.dumps(registry, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    if captured_now == 0 and not any(
        registry[spec["key"]].get("capture_status") == "tls_capture_verified"
        for spec in DOCUMENTS
    ):
        registry["_capture_failures"] = failures

    successful_times = [
        registry[spec["key"]]["captured_at_utc"]
        for spec in DOCUMENTS
        if registry[spec["key"]].get("capture_status") == "tls_capture_verified"
    ]
    if successful_times:
        registry["capture_policy"]["last_successful_capture_at_utc"] = max(successful_times)
    registry_path.write_text(
        json.dumps(registry, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    registry["_capture_failures"] = failures
    return registry

def check_all(root: Path = ROOT, *, require_any: bool = True) -> None:
    registry = json.loads((root / REGISTRY).read_text(encoding="utf-8"))
    verified = 0
    for spec in DOCUMENTS:
        record = registry[spec["key"]]
        if record.get("capture_status") != "tls_capture_verified":
            if record.get("artifact_path") is not None or record.get("sha256") is not None:
                raise ValueError(f"{spec['key']}: non-verified source must not advertise an artifact or SHA-256")
            continue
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
        verified += 1
    if require_any and verified == 0:
        raise ValueError("No TLS-authenticated official FZ 20-FZ source artifact is present")

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify previously archived official responses")
    args = parser.parse_args()
    if args.check:
        check_all(require_any=False)
        print("FZ 20-FZ official source registry and any captured manifests are valid.")
    else:
        registry = capture_all()
        check_all(require_any=False)
        print(json.dumps({
            "official_current_text": registry["official_current_text"],
            "amendment_115_fz": registry["amendment_115_fz"],
            "capture_failures": registry.get("_capture_failures", []),
        }, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
