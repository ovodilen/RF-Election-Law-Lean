from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_referendum_articles21_30_metadata.json"
STATUS = ROOT / "results/tver-referendum-26-zo-articles21-30-article-status.jsonl"


class TverReferendumArticles21To30Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles21_30_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.status = [
            json.loads(line)
            for line in STATUS.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]

    def test_exact_article_range_and_repeal_status(self):
        self.assertEqual([a["article_label"] for a in self.data["articles"]], [str(n) for n in range(21, 31)])
        article21 = self.data["articles"][0]
        self.assertEqual(article21["article_status"], "repealed")
        self.assertIn("Утратил силу", article21["article_repeal_evidence"])
        self.assertEqual(article21["provisions"], [])
        self.assertEqual(self.data["counts"]["repealed_articles"], 1)

    def test_all_140_body_blocks_have_exactly_one_owner(self):
        self.assertEqual(self.data["counts"]["source_block_count"], 140)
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

    def test_article22_numbering_and_repealed_subitems_are_preserved(self):
        article22 = next(a for a in self.data["articles"] if a["article_label"] == "22")
        provisions = {p["provision_id"]: p for p in article22["provisions"]}
        for provision_id in ("article-22/paragraph-1-1", "article-22/paragraph-2-1",
                             "article-22/paragraph-11-2", "article-22/paragraph-11-3"):
            self.assertIn(provision_id, provisions)
        self.assertEqual(provisions["article-22/paragraph-11/subitem-а"]["status"], "repealed")
        self.assertEqual(provisions["article-22/paragraph-11/subitem-г"]["status"], "repealed")
        self.assertIsNone(provisions["article-22/paragraph-11/subitem-а"]["norm_kind"])
        self.assertIsNone(provisions["article-22/paragraph-11/subitem-г"]["norm_kind"])

    def test_article_status_inventory_is_complete_and_source_linked(self):
        self.assertEqual(len(self.status), 10)
        self.assertEqual([x["article_label"] for x in self.status], [str(n) for n in range(21, 31)])
        revoked = [x for x in self.status if x["status"] == "repealed"]
        self.assertEqual([x["article_label"] for x in revoked], ["21"])
        self.assertTrue(revoked[0]["repeal_evidence"])
        self.assertTrue(all(x["source_sha256"] == self.data["source"]["source_sha256"] for x in self.status))

    def test_amendment_and_currentness_are_not_overclaimed(self):
        self.assertEqual(self.data["amendment_context"]["amended_articles_visible_in_secondary_transcription"],
                         [1, 2, 4, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35, 37, 38, 39, 40, 41, 42, 44, 45, 46, 47, 50, 51, 53, 54])
        self.assertEqual(self.data["amendment_context"]["this_package_amended_article_labels_visible_in_secondary_transcription"], ["22", "24", "25", "26", "27", "28", "29", "30"])
        self.assertTrue(self.data["amendment_context"]["this_package_affected_by_amendment"])
        self.assertFalse(self.data["current_edition_proven"])
        self.assertEqual(self.data["source"]["coverage_effect"], "none; act coverage remains locator_pending")

    def test_export_is_reproducible(self):
        subprocess.run([sys.executable, "tools/export_tver_referendum_articles21_30_rules.py", "--check"],
                       cwd=ROOT, check=True, capture_output=True, text=True)


if __name__ == "__main__":
    unittest.main()
