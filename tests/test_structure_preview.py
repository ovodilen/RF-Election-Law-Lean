import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class StructurePreviewTests(unittest.TestCase):
    def load(self, name):
        return json.loads(
            (ROOT / "data" / "structure-preview" / name).read_text(encoding="utf-8")
        )

    def coverage_record(self, act_id):
        coverage = json.loads(
            (ROOT / "data" / "coverage.json").read_text(encoding="utf-8")
        )
        return next(item for item in coverage["acts"] if item["act_id"] == act_id)

    def test_previews_are_derived_from_archived_https_sources(self):
        for name in ("fz-67-2002.json", "tver-code-20-zo-2003.json"):
            preview = self.load(name)
            record = self.coverage_record(preview["act_id"])
            self.assertEqual(preview["source_status"], "archived_official_https_source")
            self.assertEqual(record["stage"], "structure_parsed")
            self.assertEqual(
                preview["source_sha256"],
                record["official_text_artifact"]["sha256"],
            )
            self.assertEqual(
                record["structure_artifact"]["source_sha256"],
                record["official_text_artifact"]["sha256"],
            )
            self.assertEqual(
                record["structure_artifact"]["path"],
                f"data/structure-preview/{name}",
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


if __name__ == "__main__":
    unittest.main()
