import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
COVERAGE = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))


class StructurePreviewTests(unittest.TestCase):
    def load(self, name):
        return json.loads((ROOT / "data" / "structure-preview" / name).read_text(encoding="utf-8"))

    def test_previews_are_not_misrepresented_as_archived_sources(self):
        for name in ("fz-67-2002.json", "tver-code-20-zo-2003.json"):
            preview = self.load(name)
            self.assertEqual(
                preview["source_status"],
                "analysis_preview_from_user_attachment_not_repository_archive",
            )
            record = next(item for item in COVERAGE["acts"] if item["act_id"] == preview["act_id"])
            self.assertEqual(record["stage"], "locator_recorded")
            self.assertIsNone(record["official_text_artifact"])
            self.assertIsNone(record["structure_artifact"])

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
        intake = json.loads((ROOT / "data" / "source_intake.json").read_text(encoding="utf-8"))
        records = {record["act_id"]: record for record in intake["records"]}
        for name in ("fz-67-2002.json", "tver-code-20-zo-2003.json"):
            preview = self.load(name)
            self.assertEqual(preview["source_sha256"], records[preview["act_id"]]["original_file_sha256"])


if __name__ == "__main__":
    unittest.main()
