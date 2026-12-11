import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class StructurePreviewTests(unittest.TestCase):
    def load(self, name):
        return json.loads(
            (ROOT / "data" / "structure-preview" / name).read_text(encoding="utf-8")
        )

    def test_previews_remain_explicit_about_http_provenance(self):
        intake = json.loads(
            (ROOT / "data" / "source_intake.json").read_text(encoding="utf-8")
        )
        records = {record["act_id"]: record for record in intake["records"]}
        coverage = json.loads(
            (ROOT / "data" / "coverage.json").read_text(encoding="utf-8")
        )
        coverage_by_id = {record["act_id"]: record for record in coverage["acts"]}

        for name in ("fz-67-2002.json", "tver-code-20-zo-2003.json"):
            preview = self.load(name)
            intake_record = records[preview["act_id"]]
            coverage_record = coverage_by_id[preview["act_id"]]
            self.assertIn(
                preview["source_status"],
                {
                    "analysis_preview_from_user_attachment_not_repository_archive",
                    "archived_user_supplied_http_copy",
                },
            )
            self.assertEqual(preview["transport_security"], "unencrypted_http")
            self.assertEqual(preview["server_authentication"], "not_authenticated_by_tls")
            self.assertEqual(coverage_record["stage"], "locator_recorded")
            self.assertIsNone(coverage_record["official_text_artifact"])
            self.assertIsNone(coverage_record["structure_artifact"])
            self.assertIsNone(coverage_record["lean_module"])
            self.assertEqual(preview["source_sha256"], intake_record["original_file_sha256"])

            if intake_record["repository_status"] == "user_supplied_http_copy_archived":
                artifact = intake_record["repository_artifact"]
                self.assertEqual(preview["source_status"], "archived_user_supplied_http_copy")
                self.assertEqual(preview["source_sha256"], intake_record["original_file_sha256"])
                self.assertEqual(preview["source_archive_path"], artifact["path"])
                self.assertEqual(preview["source_archive_sha256"], artifact["sha256"])
                self.assertEqual(preview["source_archive_byte_length"], artifact["byte_length"])
                self.assertEqual(
                    intake_record["structure_preview"]["structure_sha256"],
                    __import__("hashlib").sha256(
                        (ROOT / intake_record["structure_preview"]["path"]).read_bytes()
                    ).hexdigest(),
                )

    def test_67fz_structure_preserves_superscript_numbers_and_repeal_notes(self):
        preview = self.load("fz-67-2002.json")
        numbers = {item["number"] for item in preview["articles"]}
        self.assertIn("10¹", numbers)
        self.assertIn("81¹", numbers)
        self.assertEqual(preview["counts"]["article_heading_occurrences"], 92)
        self.assertEqual(preview["counts"]["section_headings"], 11)
        self.assertEqual(preview["counts"]["article_dispositions"]["repealed"], 3)

    def test_tver_code_structure_preserves_compound_numbers_and_status_notes(self):
        preview = self.load("tver-code-20-zo-2003.json")
        numbers = {item["number"] for item in preview["articles"]}
        self.assertIn("75-4", numbers)
        self.assertIn("106.1", numbers)
        self.assertEqual(preview["counts"]["article_heading_occurrences"], 117)
        self.assertEqual(preview["counts"]["section_headings"], 14)
        self.assertEqual(preview["counts"]["article_dispositions"]["repealed"], 11)
        self.assertEqual(preview["latest_amendment_mention_count"], 3)

    def test_preview_source_hashes_match_intake_records(self):
        intake = json.loads(
            (ROOT / "data" / "source_intake.json").read_text(encoding="utf-8")
        )
        records = {record["act_id"]: record for record in intake["records"]}
        for name in ("fz-67-2002.json", "tver-code-20-zo-2003.json"):
            preview = self.load(name)
            self.assertEqual(
                preview["source_sha256"],
                records[preview["act_id"]]["original_file_sha256"],
            )


if __name__ == "__main__":
    unittest.main()
