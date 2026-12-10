import hashlib
import io
import sys
import unittest
from email.message import Message
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from capture_official_text import (
    OfficialPortalRedirectHandler,
    capture_document,
    is_official_portal_url,
)


class FakeResponse:
    def __init__(self, content, final_url, content_type="application/pdf"):
        self.content = content
        self.final_url = final_url
        self.headers = Message()
        self.headers["Content-Type"] = content_type

    def __enter__(self):
        return self

    def __exit__(self, *_args):
        return False

    def geturl(self):
        return self.final_url

    def read(self):
        return self.content


class FakeOpener:
    def __init__(self, response):
        self.response = response
        self.request = None
        self.timeout = None

    def open(self, request, timeout):
        self.request = request
        self.timeout = timeout
        return self.response


class OfficialSourceCaptureTests(unittest.TestCase):
    def test_only_exact_https_portal_hosts_are_allowed(self):
        self.assertTrue(is_official_portal_url("https://pravo.gov.ru/law"))
        self.assertTrue(is_official_portal_url("https://publication.pravo.gov.ru/document/123"))
        self.assertFalse(is_official_portal_url("http://pravo.gov.ru/law"))
        self.assertFalse(is_official_portal_url("https://evil.example/pravo.gov.ru"))
        self.assertFalse(is_official_portal_url("https://sub.pravo.gov.ru/law"))
        self.assertFalse(is_official_portal_url("https://user@pravo.gov.ru/law"))
        self.assertFalse(is_official_portal_url("https://pravo.gov.ru:8443/law"))

    def test_capture_records_hash_and_final_url(self):
        source = b"%PDF-1.7 official source bytes"
        url = "https://publication.pravo.gov.ru/document/0001202607260020"
        opener = FakeOpener(FakeResponse(source, url))
        content, manifest = capture_document(url, opener=opener)

        self.assertEqual(content, source)
        self.assertEqual(manifest["requested_url"], url)
        self.assertEqual(manifest["final_url"], url)
        self.assertEqual(manifest["content_type"], "application/pdf")
        self.assertEqual(manifest["byte_length"], len(source))
        self.assertEqual(manifest["sha256"], hashlib.sha256(source).hexdigest())
        self.assertTrue(manifest["captured_at_utc"].endswith("+00:00"))
        self.assertEqual(opener.timeout, 30)
        self.assertEqual(opener.request.get_header("User-agent"), "RF-Election-Law-Lean-source-capture/1.0")

    def test_capture_rejects_non_portal_input_before_network_access(self):
        opener = FakeOpener(FakeResponse(b"x", "https://evil.example/law"))
        with self.assertRaises(ValueError):
            capture_document("https://evil.example/law", opener=opener)
        self.assertIsNone(opener.request)

    def test_capture_rejects_untrusted_final_url(self):
        opener = FakeOpener(FakeResponse(b"not legal source", "https://evil.example/law"))
        with self.assertRaisesRegex(ValueError, "final URL"):
            capture_document("https://pravo.gov.ru/law", opener=opener)

    def test_capture_rejects_empty_response(self):
        opener = FakeOpener(FakeResponse(b"", "https://pravo.gov.ru/law"))
        with self.assertRaisesRegex(ValueError, "empty document"):
            capture_document("https://pravo.gov.ru/law", opener=opener)

    def test_redirect_handler_blocks_external_redirect(self):
        handler = OfficialPortalRedirectHandler()
        request = Request("https://pravo.gov.ru/law")
        with self.assertRaises(HTTPError):
            handler.redirect_request(
                request,
                io.BytesIO(b""),
                302,
                "Found",
                {},
                "https://example.com/copied-law",
            )

    def test_redirect_handler_allows_official_portal_redirect(self):
        handler = OfficialPortalRedirectHandler()
        request = Request("https://pravo.gov.ru/old")
        redirected = handler.redirect_request(
            request,
            object(),
            302,
            "Found",
            {},
            "https://publication.pravo.gov.ru/document/123",
        )
        self.assertEqual(
            redirected.full_url,
            "https://publication.pravo.gov.ru/document/123",
        )


if __name__ == "__main__":
    unittest.main()
