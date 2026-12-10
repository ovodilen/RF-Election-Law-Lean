#!/usr/bin/env python3
"""Capture a source file only from the two approved official legal portals."""

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from email.message import Message
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urljoin, urlparse
from urllib.request import (
    HTTPRedirectHandler,
    Request,
    build_opener,
)

ALLOWED_HOSTS = {"pravo.gov.ru", "publication.pravo.gov.ru"}
USER_AGENT = "RF-Election-Law-Lean-source-capture/1.0"


def is_official_portal_url(value: str) -> bool:
    if not isinstance(value, str):
        return False
    parsed = urlparse(value)
    try:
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


class OfficialPortalRedirectHandler(HTTPRedirectHandler):
    def redirect_request(self, request, response, code, message, headers, new_url):
        target = urljoin(request.full_url, new_url)
        if not is_official_portal_url(target):
            raise HTTPError(
                request.full_url,
                code,
                "refusing redirect outside the official legal portals",
                headers,
                response,
            )
        return super().redirect_request(
            request, response, code, message, headers, target
        )


def capture_document(url: str, opener=None) -> tuple[bytes, dict]:
    if not is_official_portal_url(url):
        raise ValueError("source URL must use HTTPS on an approved official portal")

    if opener is None:
        opener = build_opener(OfficialPortalRedirectHandler())

    request = Request(url, headers={"User-Agent": USER_AGENT})
    with opener.open(request, timeout=30) as response:
        final_url = response.geturl()
        if not is_official_portal_url(final_url):
            raise ValueError("final URL is outside the approved official portals")

        content = response.read()
        if not content:
            raise ValueError("official portal returned an empty document")

        headers = getattr(response, "headers", Message())
        content_type = headers.get_content_type()
        manifest = {
            "requested_url": url,
            "final_url": final_url,
            "captured_at_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "content_type": content_type,
            "byte_length": len(content),
            "sha256": hashlib.sha256(content).hexdigest(),
        }
        return content, manifest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("url", help="exact URL on pravo.gov.ru or publication.pravo.gov.ru")
    parser.add_argument("--output", required=True, type=Path, help="path for the raw downloaded bytes")
    parser.add_argument(
        "--manifest",
        type=Path,
        help="manifest path (default: OUTPUT.manifest.json)",
    )
    args = parser.parse_args()

    manifest_path = args.manifest or Path(str(args.output) + ".manifest.json")
    try:
        content, manifest = capture_document(args.url)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_bytes(content)
        manifest["artifact_path"] = args.output.as_posix()
        manifest_path.parent.mkdir(parents=True, exist_ok=True)
        manifest_path.write_text(
            json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
    except (OSError, ValueError, HTTPError) as error:
        print(f"capture failed: {error}", file=sys.stderr)
        return 1

    print(json.dumps(manifest, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
