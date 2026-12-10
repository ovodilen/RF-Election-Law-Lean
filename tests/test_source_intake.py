import json
import unittest
from pathlib import Path
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parents[1]
INTAKE = ROOT / "data" / "source_intake.json"


class SourceIntakeTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(INTAKE.read_text(encoding="utf-8"))

    def test_intake_records_only_the_two_received_exports(self):
        records = {record["act_id"]: record for record in self.data["records"]}
        self.assertEqual(
            set(records),
            {"fz-67-2002", "tver-code-20-zo-2003"},
        )

    def test_each_user_export_url_is_preserved_as_intake_evidence(self):
        records = {record["act_id"]: record for record in self.data["records"]}
        expected = {
            "fz-67-2002": ("102076507", "Федеральный закон от 12.06.2002 № 67-ФЗ"),
            "tver-code-20-zo-2003": ("117032849", "Закон Тверской области от 07.04.2003 № 20-ЗО"),
        }
        for act_id, record in records.items():
            parsed = urlparse(record["reported_download_url"])
            query = parse_qs(parsed.query, keep_blank_values=True)
            nd, requisites = expected[act_id]
            self.assertEqual(parsed.scheme, "http")
            self.assertEqual(parsed.hostname, "pravo.gov.ru")
            self.assertEqual(parsed.path, "/proxy/ips/")
            self.assertEqual(query, {"savertf": [""], "nd": [nd], "page": ["all"]})
            self.assertEqual(record["embedded_document"]["document_requisites"], requisites)

    def test_original_upload_fingerprints_are_preserved(self):
        for record in self.data["records"]:
            self.assertEqual(len(record["original_file_sha256"]), 64)
            self.assertRegex(record["original_file_sha256"], r"^[0-9a-f]{64}$")
            self.assertEqual(len(record["decoded_html_payload_sha256"]), 64)
            self.assertRegex(record["decoded_html_payload_sha256"], r"^[0-9a-f]{64}$")
            self.assertGreater(
                record["original_file_size_bytes"],
                record["decoded_html_payload_size_bytes"],
            )
            self.assertEqual(record["transport_security"], "unencrypted_http")
            self.assertEqual(record["server_authentication"], "not_authenticated_by_tls")

    def test_official_https_capture_is_separate_and_authenticated_by_tls(self):
        for record in self.data["records"]:
            self.assertEqual(record["repository_status"], "official_https_capture_archived")
            capture = record["official_https_capture"]
            parsed = urlparse(capture["source_url"])
            self.assertEqual(parsed.scheme, "https")
            self.assertIn(parsed.hostname, {"pravo.gov.ru", "publication.pravo.gov.ru"})
            self.assertEqual(capture["transport_security"], "tls")
            self.assertEqual(capture["server_authentication"], "tls_certificate_validation")
            self.assertRegex(capture["sha256"], r"^[0-9a-f]{64}$")
            self.assertGreater(capture["byte_length"], 0)
            self.assertTrue((ROOT / capture["path"]).is_file())
            self.assertTrue((ROOT / capture["manifest_path"]).is_file())

    def test_original_container_format_is_preserved(self):
        for record in self.data["records"]:
            self.assertEqual(
                record["outer_container"],
                "MIME multipart/related (single-file web archive)",
            )


if __name__ == "__main__":
    unittest.main()
