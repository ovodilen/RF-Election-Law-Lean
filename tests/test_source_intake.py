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
        self.assertEqual(set(records), {"fz-67-2002", "tver-code-20-zo-2003"})

    def test_each_export_url_is_exact_official_http_endpoint(self):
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

    def test_checksums_and_sizes_are_well_formed(self):
        for record in self.data["records"]:
            self.assertEqual(len(record["original_file_sha256"]), 64)
            self.assertRegex(record["original_file_sha256"], r"^[0-9a-f]{64}$")
            self.assertEqual(len(record["decoded_html_payload_sha256"]), 64)
            self.assertRegex(record["decoded_html_payload_sha256"], r"^[0-9a-f]{64}$")
            self.assertGreater(record["original_file_size_bytes"], record["decoded_html_payload_size_bytes"])

    def test_http_provenance_is_preserved_before_and_after_local_import(self):
        for record in self.data["records"]:
            self.assertEqual(record["transport_security"], "unencrypted_http")
            self.assertEqual(record["server_authentication"], "not_authenticated_by_tls")
            self.assertIn(
                record["repository_status"],
                {"not_committed_to_repository", "user_supplied_http_copy_archived"},
            )
            self.assertEqual(record["outer_container"], "MIME multipart/related (single-file web archive)")
            if record["repository_status"] == "user_supplied_http_copy_archived":
                artifact = record["repository_artifact"]
                self.assertEqual(artifact["transport_security"], "unencrypted_http")
                self.assertEqual(artifact["server_authentication"], "not_authenticated_by_tls")
                self.assertEqual(artifact["sha256"], record["original_file_sha256"])
                self.assertEqual(artifact["byte_length"], record["original_file_size_bytes"])
                self.assertTrue((ROOT / artifact["path"]).is_file())
                self.assertTrue((ROOT / artifact["manifest_path"]).is_file())


if __name__ == "__main__":
    unittest.main()
