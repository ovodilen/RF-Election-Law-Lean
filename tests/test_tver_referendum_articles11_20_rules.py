from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_referendum_articles11_20_metadata.json"


class TverReferendumArticles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles11_20_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))

    def test_exact_article_labels_include_inserted_article_14_1(self):
        self.assertEqual(
            [a["article_label"] for a in self.data["articles"]],
            ["11", "12", "13", "14", "14¹", "15", "16", "17", "18", "19", "20"],
        )

    def test_all_source_blocks_have_exactly_one_owner(self):
        self.assertEqual(self.data["counts"]["source_block_count"], 138)
        for article in self.data["articles"]:
            assigned = (
                [p["source_block_index"] for p in article["provisions"]]
                + [p["source_block_index"] for p in article["editorial_notes"]]
                + [p["source_block_index"] for p in article["structural_headings"]]
            )
            expected = list(range(
                article["heading_source_block_index"] + 1,
                article["heading_source_block_index"] + 1 + article["source_block_count"],
            ))
            self.assertEqual(sorted(assigned), expected)
            self.assertEqual(len(assigned), len(set(assigned)))

    def test_inserted_article_and_nested_item_numbering_are_preserved(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "14¹")
        self.assertTrue(article["article_title"].startswith("Проведение референдума при введении"))
        article17 = next(a for a in self.data["articles"] if a["article_label"] == "17")
        self.assertIn("article-17/paragraph-2-1", [p["provision_id"] for p in article17["provisions"]])
        self.assertIn("article-17/paragraph-12.1", [p["provision_id"] for p in article17["provisions"]])

    def test_explicit_repeals_are_not_active_norms(self):
        article17 = next(a for a in self.data["articles"] if a["article_label"] == "17")
        repealed17 = next(p for p in article17["provisions"] if p["provision_id"] == "article-17/paragraph-2-1")
        self.assertEqual(repealed17["status"], "repealed")
        self.assertIsNone(repealed17["norm_kind"])
        article20 = next(a for a in self.data["articles"] if a["article_label"] == "20")
        repealed20 = next(p for p in article20["provisions"] if p["provision_id"] == "article-20/paragraph-5")
        self.assertEqual(repealed20["status"], "repealed")
        self.assertIsNone(repealed20["norm_kind"])

    def test_amendment_and_currentness_are_not_overclaimed(self):
        self.assertEqual(self.data["amendment_context"]["articles_11_13_affected_in_secondary_transcription"], [11, 12, 13])
        self.assertFalse(self.data["current_edition_proven"])
        self.assertEqual(self.data["source"]["coverage_effect"], "none; act coverage remains locator_pending")

    def test_export_is_reproducible(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles11_20_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )


if __name__ == "__main__":
    unittest.main()
