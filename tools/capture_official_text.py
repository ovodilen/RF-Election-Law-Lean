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


def is_official_portal_url(value: str, *, allow_http: bool = False) -> bool:
    if not isinstance(value, str):
        return False
    parsed = urlparse(value)
    try:
        port = parsed.port
    except ValueError:
        return False

    if parsed.scheme == "https":
        allowed_ports = (None, 443)
    elif parsed.scheme == "http" and allow_http:
        allowed_ports = (None, 80)
    else:
        return False

    return (
        parsed.hostname in ALLOWED_HOSTS
        and port in allowed_ports
        and parsed.username is None
        and parsed.password is None
    )


class OfficialPortalRedirectHandler(HTTPRedirectHandler):
    def __init__(self, *, allow_http: bool = False):
        super().__init__()
        self.allow_http = allow_http

    def redirect_request(self, request, response, code, message, headers, new_url):
        target = urljoin(request.full_url, new_url)
        if urlparse(request.full_url).scheme == "https" and urlparse(target).scheme != "https":
            raise HTTPError(
                request.full_url,
                code,
                "refusing HTTPS downgrade",
                headers,
                response,
            )
        if not is_official_portal_url(target, allow_http=self.allow_http):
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


def capture_document(
    url: str, opener=None, *, allow_insecure_http: bool = False, timeout_seconds: int = 30
) -> tuple[bytes, dict]:
    if not is_official_portal_url(url, allow_http=allow_insecure_http):
        raise ValueError(
            "source URL must use HTTPS on an approved official portal; "
            "HTTP requires --allow-insecure-http"
        )

    if opener is None:
        opener = build_opener(
            OfficialPortalRedirectHandler(allow_http=allow_insecure_http)
        )

    request = Request(url, headers={"User-Agent": USER_AGENT})
    with opener.open(request, timeout=timeout_seconds) as response:
        final_url = response.geturl()
        if not is_official_portal_url(
            final_url, allow_http=allow_insecure_http
        ):
            raise ValueError("final URL is outside the approved official portals")
        if urlparse(url).scheme == "https" and urlparse(final_url).scheme != "https":
            raise ValueError("final URL downgrades an HTTPS request to HTTP")

        content = response.read()
        if not content:
            raise ValueError("official portal returned an empty document")

        headers = getattr(response, "headers", Message())
        content_type = headers.get_content_type()
        transport = urlparse(final_url).scheme
        manifest = {
            "requested_url": url,
            "final_url": final_url,
            "transport": transport,
            "transport_security": (
                "tls" if transport == "https" else "unencrypted_http"
            ),
            "server_authentication": (
                "tls_certificate_validation"
                if transport == "https"
                else "not_authenticated_by_tls"
            ),
            "captured_at_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "content_type": content_type,
            "byte_length": len(content),
            "sha256": hashlib.sha256(content).hexdigest(),
        }
        return content, manifest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "url",
        help="official portal URL (HTTPS by default; HTTP requires explicit opt-in)",
    )
    parser.add_argument(
        "--output",
        required=True,
        type=Path,
        help="path for the raw downloaded bytes",
    )
    parser.add_argument(
        "--manifest",
        type=Path,
        help="manifest path (default: OUTPUT.manifest.json)",
    )
    parser.add_argument(
        "--allow-insecure-http",
        action="store_true",
        help="allow unencrypted HTTP to the two exact official portal hosts",
    )
    args = parser.parse_args()

    manifest_path = args.manifest or Path(str(args.output) + ".manifest.json")
    try:
        content, manifest = capture_document(
            args.url, allow_insecure_http=args.allow_insecure_http
        )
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

    if manifest["transport_security"] == "unencrypted_http":
        print(
            "WARNING: captured over unencrypted HTTP; SHA-256 does not authenticate "
            "the source. Verify the document independently before treating it as "
            "an archived official text.",
            file=sys.stderr,
        )
    print(json.dumps(manifest, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
