import hashlib
import sys
import unittest
from email.message import EmailMessage
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from import_user_sources import validate_user_export


class UserSourceImportTests(unittest.TestCase):
    def make_export(self, html):
        outer = EmailMessage()
        outer.set_type("multipart/related")
        part = EmailMessage()
        part.set_content(html, subtype="html", charset="windows-1251", cte="quoted-printable")
        outer.attach(part)
        return outer.as_bytes()

    def test_validates_exact_file_hash_payload_and_document_markers(self):
        html = (
            "<html><h3>Тестовый закон</h3>"
            "<p>Федеральный закон от 12.06.2002 № 67-ФЗ</p>"
            "<p>Редакция: 26.07.2026 № 261-ФЗ</p>"
            "<p>Статья 1. Общие положения</p></html>"
        )
        raw = self.make_export(html)
        message = EmailMessage()
        message.set_type("multipart/related")
        part = EmailMessage()
        part.set_content(html, subtype="html", charset="windows-1251", cte="quoted-printable")
        message.attach(part)
        html_bytes = next(
            item.get_payload(decode=True)
            for item in message.walk()
            if item.get_content_type() == "text/html"
        )
        record = {
            "original_file_size_bytes": len(raw),
            "original_file_sha256": hashlib.sha256(raw).hexdigest(),
            "decoded_html_payload_size_bytes": len(html_bytes),
            "decoded_html_payload_sha256": hashlib.sha256(html_bytes).hexdigest(),
            "embedded_document": {
                "last_amendment_listed_in_text": "Редакция: 26.07.2026 № 261-ФЗ"
            },
        }
        act = {
            "act_id": "fz-67-2002",
            "expected_title": "Тестовый закон",
            "expected_requisites": "Федеральный закон от 12.06.2002 № 67-ФЗ",
        }
        charset, decoded = validate_user_export(raw, record, act)
        self.assertEqual(charset, "windows-1251")
        self.assertEqual(decoded, html_bytes)

    def test_rejects_modified_user_file_before_parsing(self):
        record = {
            "original_file_size_bytes": 100,
            "original_file_sha256": "0" * 64,
            "decoded_html_payload_size_bytes": 10,
            "decoded_html_payload_sha256": "0" * 64,
            "embedded_document": {"last_amendment_listed_in_text": "unused"},
        }
        with self.assertRaisesRegex(ValueError, "size does not match"):
            validate_user_export(
                b"not the recorded source",
                record,
                {"act_id": "fz-67-2002"},
            )

    def test_rejects_html_payload_that_does_not_match_intake_fingerprint(self):
        html = (
            "<html><h3>Тестовый закон</h3>"
            "<p>Федеральный закон от 12.06.2002 № 67-ФЗ</p>"
            "<p>Редакция: 26.07.2026 № 261-ФЗ</p>"
            "<p>Статья 1. Общие положения</p></html>"
        )
        raw = self.make_export(html)
        record = {
            "original_file_size_bytes": len(raw),
            "original_file_sha256": hashlib.sha256(raw).hexdigest(),
            "decoded_html_payload_size_bytes": 999,
            "decoded_html_payload_sha256": "0" * 64,
            "embedded_document": {
                "last_amendment_listed_in_text": "Редакция: 26.07.2026 № 261-ФЗ"
            },
        }
        act = {
            "act_id": "fz-67-2002",
            "expected_title": "Тестовый закон",
            "expected_requisites": "Федеральный закон от 12.06.2002 № 67-ФЗ",
        }
        with self.assertRaisesRegex(ValueError, "HTML payload size"):
            validate_user_export(raw, record, act)


if __name__ == "__main__":
    unittest.main()
