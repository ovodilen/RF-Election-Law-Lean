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
    def test_https_is_default_and_http_requires_explicit_opt_in(self):
        self.assertTrue(is_official_portal_url("https://pravo.gov.ru/law"))
        self.assertTrue(
            is_official_portal_url(
                "https://publication.pravo.gov.ru/document/123"
            )
        )
        self.assertFalse(is_official_portal_url("http://pravo.gov.ru/law"))
        self.assertTrue(
            is_official_portal_url(
                "http://pravo.gov.ru/law", allow_http=True
            )
        )
        self.assertFalse(
            is_official_portal_url(
                "http://pravo.gov.ru:8080/law", allow_http=True
            )
        )
        self.assertFalse(
            is_official_portal_url(
                "https://pravo.gov.ru:8443/law", allow_http=True
            )
        )
        self.assertFalse(
            is_official_portal_url(
                "https://evil.example/pravo.gov.ru", allow_http=True
            )
        )
        self.assertFalse(
            is_official_portal_url(
                "https://sub.pravo.gov.ru/law", allow_http=True
            )
        )
        self.assertFalse(
            is_official_portal_url(
                "https://user@pravo.gov.ru/law", allow_http=True
            )
        )

    def test_capture_records_hash_and_final_url(self):
        source = b"%PDF-1.7 official source bytes"
        url = "https://publication.pravo.gov.ru/document/0001202607260020"
        opener = FakeOpener(FakeResponse(source, url))
        content, manifest = capture_document(url, opener=opener)

        self.assertEqual(content, source)
        self.assertEqual(manifest["requested_url"], url)
        self.assertEqual(manifest["final_url"], url)
        self.assertEqual(manifest["transport"], "https")
        self.assertEqual(manifest["transport_security"], "tls")
        self.assertEqual(
            manifest["server_authentication"], "tls_certificate_validation"
        )
        self.assertEqual(manifest["content_type"], "application/pdf")
        self.assertEqual(manifest["byte_length"], len(source))
        self.assertEqual(manifest["sha256"], hashlib.sha256(source).hexdigest())
        self.assertTrue(manifest["captured_at_utc"].endswith("+00:00"))
        self.assertEqual(opener.timeout, 30)
        self.assertEqual(
            opener.request.get_header("User-agent"),
            "RF-Election-Law-Lean-source-capture/1.0",
        )

    def test_capture_timeout_can_be_overridden(self):
        url = "https://publication.pravo.gov.ru/document/0001202607260020"
        opener = FakeOpener(FakeResponse(b"official source bytes", url))
        capture_document(url, opener=opener, timeout_seconds=12)
        self.assertEqual(opener.timeout, 12)

    def test_http_capture_requires_opt_in(self):
        url = "http://pravo.gov.ru/proxy/ips/?docbody=&nd=102074279"
        opener = FakeOpener(FakeResponse(b"x", url))
        with self.assertRaisesRegex(ValueError, "allow-insecure-http"):
            capture_document(url, opener=opener)
        self.assertIsNone(opener.request)

    def test_http_capture_records_its_unverified_transport(self):
        source = b"official portal response"
        url = "http://pravo.gov.ru/proxy/ips/?docbody=&nd=102074279"
        opener = FakeOpener(FakeResponse(source, url, "text/html"))
        content, manifest = capture_document(
            url, opener=opener, allow_insecure_http=True
        )

        self.assertEqual(content, source)
        self.assertEqual(manifest["transport"], "http")
        self.assertEqual(manifest["transport_security"], "unencrypted_http")
        self.assertEqual(
            manifest["server_authentication"], "not_authenticated_by_tls"
        )

    def test_capture_rejects_non_portal_input_before_network_access(self):
        opener = FakeOpener(FakeResponse(b"x", "https://evil.example/law"))
        with self.assertRaises(ValueError):
            capture_document("https://evil.example/law", opener=opener)
        self.assertIsNone(opener.request)

    def test_capture_rejects_untrusted_final_url(self):
        opener = FakeOpener(FakeResponse(b"not legal source", "https://evil.example/law"))
        with self.assertRaisesRegex(ValueError, "final URL"):
            capture_document("https://pravo.gov.ru/law", opener=opener)

    def test_capture_rejects_https_final_url_downgrade(self):
        opener = FakeOpener(FakeResponse(b"x", "http://pravo.gov.ru/law"))
        with self.assertRaisesRegex(ValueError, "downgrades"):
            capture_document(
                "https://pravo.gov.ru/law",
                opener=opener,
                allow_insecure_http=True,
            )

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

    def test_http_mode_does_not_allow_redirect_outside_official_hosts(self):
        handler = OfficialPortalRedirectHandler(allow_http=True)
        request = Request("http://pravo.gov.ru/old")
        with self.assertRaises(HTTPError):
            handler.redirect_request(
                request,
                io.BytesIO(b""),
                302,
                "Found",
                {},
                "http://example.com/copied-law",
            )

    def test_https_redirect_cannot_downgrade_to_http(self):
        handler = OfficialPortalRedirectHandler(allow_http=True)
        request = Request("https://pravo.gov.ru/old")
        with self.assertRaisesRegex(HTTPError, "HTTPS downgrade"):
            handler.redirect_request(
                request,
                io.BytesIO(b""),
                302,
                "Found",
                {},
                "http://publication.pravo.gov.ru/document/123",
            )


if __name__ == "__main__":
    unittest.main()
