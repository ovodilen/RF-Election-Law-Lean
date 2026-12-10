import hashlib
import json
import unittest
from email import policy
from email.parser import BytesParser
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
ACTS = {
    "fz-67-2002": "sources/federal/fz-67-2002.mht",
    "tver-code-20-zo-2003": "sources/tver/tver-code-20-zo-2003.mht",
}


class OfficialSourceArchiveTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.intake = json.loads(
            (ROOT / "data" / "source_intake.json").read_text(encoding="utf-8")
        )
        cls.coverage = json.loads(
            (ROOT / "data" / "coverage.json").read_text(encoding="utf-8")
        )
        cls.intake_by_id = {item["act_id"]: item for item in cls.intake["records"]}
        cls.coverage_by_id = {item["act_id"]: item for item in cls.coverage["acts"]}

    def test_archived_files_match_tls_manifests_and_coverage(self):
        for act_id, relative_path in ACTS.items():
            with self.subTest(act_id=act_id):
                intake = self.intake_by_id[act_id]
                capture = intake["official_https_capture"]
                manifest_path = ROOT / capture["manifest_path"]
                manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
                source_path = ROOT / relative_path
                raw = source_path.read_bytes()
                sha256 = hashlib.sha256(raw).hexdigest()

                self.assertEqual(capture["path"], relative_path)
                self.assertEqual(sha256, capture["sha256"])
                self.assertEqual(len(raw), capture["byte_length"])
                self.assertEqual(manifest["sha256"], sha256)
                self.assertEqual(manifest["byte_length"], len(raw))
                self.assertEqual(manifest["transport_security"], "tls")
                self.assertEqual(
                    manifest["server_authentication"],
                    "tls_certificate_validation",
                )
                self.assertEqual(
                    urlparse(manifest["final_url"]).scheme,
                    "https",
                )

                coverage = self.coverage_by_id[act_id]
                self.assertEqual(coverage["stage"], "structure_parsed")
                self.assertEqual(
                    coverage["official_text_artifact"]["path"],
                    relative_path,
                )
                self.assertEqual(
                    coverage["official_text_artifact"]["sha256"],
                    sha256,
                )
                self.assertEqual(
                    coverage["official_text_artifact"]["source_url"],
                    manifest["final_url"],
                )
                self.assertEqual(
                    coverage["structure_artifact"]["source_sha256"],
                    sha256,
                )

    def test_archived_source_is_original_multipart_html_not_a_preview(self):
        for relative_path in ACTS.values():
            with self.subTest(path=relative_path):
                message = BytesParser(policy=policy.default).parsebytes(
                    (ROOT / relative_path).read_bytes()
                )
                html_parts = [
                    part for part in message.walk()
                    if part.get_content_type() == "text/html"
                ]
                self.assertEqual(message.get_content_type(), "multipart/related")
                self.assertEqual(len(html_parts), 1)
                self.assertIsNotNone(html_parts[0].get_payload(decode=True))

    def test_initial_results_are_explicitly_structural_not_fault_findings(self):
        results = json.loads(
            (ROOT / "results" / "initial-structure.json").read_text(encoding="utf-8")
        )
        self.assertEqual(len(results["acts"]), 2)
        self.assertIn("not legal correctness", results["purpose"])
        self.assertTrue(
            all(item["source_sha256"] for item in results["acts"])
        )


if __name__ == "__main__":
    unittest.main()
