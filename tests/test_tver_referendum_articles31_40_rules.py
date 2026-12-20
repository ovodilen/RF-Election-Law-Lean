from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_referendum_articles31_40_metadata.json"
STATUS = ROOT / "results/tver-referendum-26-zo-articles31-40-article-status.jsonl"


class TverReferendumArticles31To40Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles31_40_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.status = [
            json.loads(line)
            for line in STATUS.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]

    def test_exact_article_range_and_inventory_counts(self):
        self.assertEqual([a["article_label"] for a in self.data["articles"]],
                         [str(n) for n in range(31, 41)])
        self.assertEqual(self.data["counts"]["article_count"], 10)
        self.assertEqual(self.data["counts"]["source_block_count"], 137)
        self.assertEqual(self.data["counts"]["provision_count"], 133)
        self.assertEqual(self.data["counts"]["active_provisions"], 133)
        self.assertEqual(self.data["counts"]["repealed_provisions"], 0)
        self.assertEqual(self.data["counts"]["repealed_articles"], 0)
        self.assertFalse(self.data["current_edition_proven"])

    def test_every_source_body_block_has_exactly_one_owner(self):
        for article in self.data["articles"]:
            assigned = (
                [p["source_block_index"] for p in article["provisions"]]
                + [p["source_block_index"] for p in article["editorial_notes"]]
                + [p["source_block_index"] for p in article["structural_headings"]]
            )
            expected = list(range(article["heading_source_block_index"] + 1,
                                  article["heading_source_block_index"] + 1 + article["source_block_count"]))
            self.assertEqual(sorted(assigned), expected)
            self.assertEqual(len(assigned), len(set(assigned)))

    def test_inserted_numbers_and_cyrillic_subitems_are_preserved(self):
        by_label = {a["article_label"]: {p["provision_id"] for p in a["provisions"]}
                    for a in self.data["articles"]}
        self.assertIn("article-32/paragraph-4-1", by_label["32"])
        self.assertIn("article-36/paragraph-2/subitem-ж", by_label["36"])
        self.assertIn("article-37/paragraph-3/subitem-г", by_label["37"])
        self.assertIn("article-37/paragraph-4/subitem-п", by_label["37"])
        self.assertIn("article-37/paragraph-12/subitem-д", by_label["37"])
        self.assertIn("article-38/paragraph-3/subitem-в", by_label["38"])
        self.assertIn("article-40/paragraph-4-1", by_label["40"])

    def test_chapter_heading_is_not_misclassified_as_a_legal_norm(self):
        article34 = next(a for a in self.data["articles"] if a["article_label"] == "34")
        self.assertEqual(len(article34["provisions"]), 1)
        self.assertEqual(len(article34["structural_headings"]), 1)
        self.assertEqual(article34["structural_headings"][0]["text"],
                         "Глава VII. ФИНАНСИРОВАНИЕ РЕФЕРЕНДУМА")

    def test_parenthetical_amendment_notes_are_separate_and_parent_linked(self):
        by_label = {a["article_label"]: a for a in self.data["articles"]}
        self.assertEqual(self.data["counts"]["editorial_note_count"], 3)
        self.assertEqual(by_label["35"]["editorial_notes"][0]["parent_id"], "article-35/paragraph-7")
        self.assertEqual(by_label["37"]["editorial_notes"][0]["parent_id"], "article-37/paragraph-12")
        self.assertIsNone(by_label["39"]["editorial_notes"][0]["parent_id"])
        self.assertTrue(by_label["35"]["editorial_notes"][0]["text"].startswith("(Пункт 7"))
        self.assertTrue(by_label["37"]["editorial_notes"][0]["text"].startswith("(Часть 12"))

    def test_article_status_inventory_is_complete_and_source_linked(self):
        self.assertEqual(len(self.status), 10)
        self.assertEqual([x["article_label"] for x in self.status], [str(n) for n in range(31, 41)])
        self.assertTrue(all(x["status"] == "active_or_unspecified" for x in self.status))
        self.assertTrue(all(x["source_sha256"] == self.data["source"]["source_sha256"] for x in self.status))

    def test_amendment_and_currentness_are_not_overclaimed(self):
        self.assertEqual(
            self.data["amendment_context"]["amended_articles_visible_in_secondary_transcription"],
            [1, 2, 4, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35, 37, 38, 39, 40, 41, 42, 44, 45, 46, 47, 50, 51, 53, 54],
        )
        self.assertEqual(self.data["amendment_context"]["this_package_amended_article_labels_visible_in_secondary_transcription"], ["31", "32", "34", "35", "37", "38", "39", "40"])
        self.assertTrue(self.data["amendment_context"]["this_package_affected_by_amendment"])
        self.assertIn("35", self.data["amendment_context"]["this_package_amended_article_labels_visible_in_secondary_transcription"])
        self.assertIn("editorial_note_policy", self.data["parser"])
        self.assertEqual(self.data["source"]["coverage_effect"], "none; act coverage remains locator_pending")

    def test_export_is_reproducible(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles31_40_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )


if __name__ == "__main__":
    unittest.main()
