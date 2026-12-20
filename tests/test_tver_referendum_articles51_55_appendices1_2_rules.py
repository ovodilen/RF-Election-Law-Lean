#!/usr/bin/env python3
from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_referendum_articles51_55_appendices1_2_metadata.json"
STATUS = ROOT / "results/tver-referendum-26-zo-articles51-55-appendices1-2-article-status.jsonl"
APPENDICES = ROOT / "results/tver-referendum-26-zo-articles51-55-appendices1-2-appendices.jsonl"
EXPECTED_LABELS = ["51", "52", "53", "54", "55"]


class TverReferendumArticles51To55AndAppendicesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles51_55_appendices1_2_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.status = [
            json.loads(line) for line in STATUS.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
        cls.appendices = [
            json.loads(line) for line in APPENDICES.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]

    def test_exact_article_and_appendix_inventory(self):
        self.assertEqual([a["article_label"] for a in self.data["articles"]], EXPECTED_LABELS)
        self.assertEqual(self.data["counts"]["article_count"], 5)
        self.assertEqual(self.data["counts"]["article_body_source_block_count"], 26)
        self.assertEqual(self.data["counts"]["provision_count"], 26)
        self.assertEqual(self.data["counts"]["active_provisions"], 26)
        self.assertEqual(self.data["counts"]["repealed_provisions"], 0)
        self.assertEqual(self.data["counts"]["editorial_note_count"], 0)
        self.assertEqual(self.data["counts"]["structural_heading_count"], 0)
        self.assertEqual(self.data["counts"]["appendix_count"], 2)
        self.assertEqual(self.data["counts"]["appendix_source_block_count"], 10)
        self.assertEqual(self.data["counts"]["source_block_count"], 36)
        self.assertEqual(self.data["counts"]["active_appendices"], 1)
        self.assertEqual(self.data["counts"]["repealed_appendices"], 1)
        self.assertEqual(self.data["numbered_articles_after_55_found"], [])
        self.assertFalse(self.data["current_edition_proven"])

    def test_article_body_blocks_have_exact_ownership(self):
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
            self.assertEqual(sorted(assigned), expected, article["article_label"])
            self.assertEqual(len(assigned), len(set(assigned)), article["article_label"])

    def test_all_article_and_appendix_source_blocks_are_owned_once(self):
        article_indices = [
            p["source_block_index"]
            for article in self.data["articles"] for p in article["provisions"]
        ]
        appendix_indices = [
            index for appendix in self.data["appendices"]
            for index in appendix["source_block_indices"]
        ]
        heading_indices = {a["heading_source_block_index"] for a in self.data["articles"]}
        expected = [i for i in range(729, 769) if i not in heading_indices]
        self.assertEqual(sorted(article_indices + appendix_indices), expected)
        self.assertEqual(len(article_indices + appendix_indices), len(set(article_indices + appendix_indices)))

    def test_article_54_lettered_grounds_remain_children_of_leadin(self):
        article54 = next(a for a in self.data["articles"] if a["article_label"] == "54")
        provisions = {p["provision_id"]: p for p in article54["provisions"]}
        leadin = provisions["article-54/body-1"]
        self.assertIn("в случаях:", leadin["text"])
        for letter in ["а", "б", "в", "г", "д"]:
            item = provisions[f"article-54/body-1/subitem-{letter}"]
            self.assertEqual(item["parent_id"], leadin["provision_id"])

    def test_article_55_repeal_list_is_not_article_repeal(self):
        article55 = next(a for a in self.data["articles"] if a["article_label"] == "55")
        self.assertEqual(article55["article_status"], "active_or_unspecified")
        provisions = {p["provision_id"]: p for p in article55["provisions"]}
        self.assertIn("article-55/paragraph-1", provisions)
        self.assertIn("article-55/paragraph-2", provisions)
        self.assertIn("article-55/paragraph-2/block-1", provisions)
        self.assertIn("article-55/paragraph-2/item-1", provisions)
        self.assertIn("article-55/paragraph-2/item-2", provisions)
        self.assertTrue("признать утратившими" in provisions["article-55/paragraph-2"]["text"])

    def test_appendix_repeal_and_appendix_two_title_are_preserved(self):
        by_number = {a["appendix_number"]: a for a in self.data["appendices"]}
        self.assertEqual(by_number[1]["status"], "repealed")
        self.assertIn("Утратил силу", by_number[1]["repeal_evidence"])
        self.assertEqual(by_number[1]["title"], "ПОДПИСНОЙ ЛИСТ РЕФЕРЕНДУМА")
        self.assertEqual(by_number[1]["source_block_indices"], [759, 760, 761, 762, 763])
        self.assertEqual(by_number[2]["status"], "active_or_unspecified")
        self.assertTrue(by_number[2]["title"].startswith("Контрольные соотношения"))
        self.assertIn("Голосования", by_number[2]["title"])
        self.assertEqual(by_number[2]["source_block_indices"], [764, 765, 766, 767, 768])
        self.assertEqual(len(self.appendices), 2)
        self.assertTrue(all(
            a["source_sha256"] == self.data["source"]["source_sha256"]
            for a in self.appendices
        ))

    def test_article_status_register_and_source_provenance(self):
        self.assertEqual(len(self.status), 5)
        self.assertEqual([x["article_label"] for x in self.status], EXPECTED_LABELS)
        self.assertTrue(all(x["status"] == "active_or_unspecified" for x in self.status))
        self.assertTrue(all(
            x["source_sha256"] == self.data["source"]["source_sha256"]
            for x in self.status
        ))
        self.assertEqual(
            self.data["source"]["coverage_effect"],
            "none; act coverage remains locator_pending",
        )

    def test_amendment_and_currentness_are_not_overclaimed(self):
        context = self.data["amendment_context"]
        self.assertEqual(
            context["amended_articles_visible_in_secondary_transcription"],
            [1, 2, 4, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35, 37, 38, 39, 40, 41, 42, 44, 45, 46, 47, 50, 51, 53, 54],
        )
        self.assertEqual(context["this_package_amended_article_labels_visible_in_secondary_transcription"], ["51", "53", "54"])
        self.assertTrue(context["this_package_affected_by_amendment"])
        self.assertEqual(context["package_articles"], EXPECTED_LABELS)
        self.assertEqual(context["package_appendices"], [1, 2])
        self.assertEqual(context["this_package_amended_article_labels_visible_in_secondary_transcription"], ["51", "53", "54"])
        self.assertFalse(self.data["legal_interpretation_proven"])
        self.assertFalse(self.data["current_edition_proven"])

    def test_export_is_reproducible(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles51_55_appendices1_2_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )


if __name__ == "__main__":
    unittest.main()
