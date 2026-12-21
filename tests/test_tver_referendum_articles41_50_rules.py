#!/usr/bin/env python3
from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_referendum_articles41_50_metadata.json"
STATUS = ROOT / "results/tver-referendum-26-zo-articles41-50-article-status.jsonl"
EXPECTED_LABELS = ["41", "42", "42.1", "43", "44", "45", "46", "47", "48", "49", "50"]


class TverReferendumArticles41To50Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles41_50_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.status = [
            json.loads(line)
            for line in STATUS.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]

    def test_exact_article_labels_and_inventory_counts(self):
        self.assertEqual([a["article_label"] for a in self.data["articles"]], EXPECTED_LABELS)
        self.assertEqual(self.data["counts"]["article_count"], 11)
        self.assertEqual(self.data["counts"]["source_block_count"], 181)
        self.assertEqual(self.data["counts"]["provision_count"], 173)
        self.assertEqual(self.data["counts"]["active_provisions"], 168)
        self.assertEqual(self.data["counts"]["repealed_provisions"], 5)
        self.assertEqual(self.data["counts"]["repealed_articles"], 1)
        self.assertEqual(self.data["counts"]["editorial_note_count"], 8)
        self.assertEqual(self.data["counts"]["structural_heading_count"], 0)
        self.assertFalse(self.data["current_edition_proven"])

    def test_every_source_body_block_has_exactly_one_owner(self):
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

    def test_inserted_article_paragraph_numbers_and_cyrillic_subitems(self):
        by_label = {a["article_label"]: a for a in self.data["articles"]}
        ids = {
            label: {p["provision_id"] for p in article["provisions"]}
            for label, article in by_label.items()
        }
        self.assertEqual(by_label["42.1"]["article_number"], 42)
        self.assertEqual(by_label["42.1"]["article_title"], "Дни голосования на референдуме")
        self.assertIn("article-42.1/paragraph-1", ids["42.1"])
        self.assertIn("article-41/paragraph-2-1", ids["41"])
        self.assertIn("article-42/paragraph-11-1", ids["42"])
        self.assertIn("article-44/paragraph-8/subitem-а", ids["44"])
        self.assertIn("article-45/paragraph-2/subitem-д", ids["45"])
        self.assertIn("article-48/paragraph-4/subitem-в", ids["48"])
        self.assertIn("article-46/paragraph-22-1", ids["46"])

    def test_whole_article_and_provision_repeals_are_separate(self):
        by_label = {a["article_label"]: a for a in self.data["articles"]}
        self.assertEqual(by_label["43"]["article_status"], "repealed")
        self.assertIn("Утратила силу", by_label["43"]["article_repeal_evidence"])
        self.assertEqual(len(by_label["43"]["provisions"]), 0)
        provision_by_id = {
            p["provision_id"]: p
            for article in self.data["articles"]
            for p in article["provisions"]
        }
        repealed_ids = {
            provision_id for provision_id, provision in provision_by_id.items()
            if provision["status"] == "repealed"
        }
        self.assertEqual(repealed_ids, {
            "article-46/paragraph-5/subitem-д",
            "article-46/paragraph-5/subitem-е",
            "article-46/paragraph-15",
            "article-47/paragraph-4/item-3",
            "article-49/paragraph-6",
        })
        for provision_id in repealed_ids:
            self.assertIsNone(provision_by_id[provision_id]["norm_kind"])
            self.assertIsNone(provision_by_id[provision_id]["who"])

    def test_editorial_notes_are_separate_and_linked_conservatively(self):
        by_label = {a["article_label"]: a for a in self.data["articles"]}
        notes = [n for a in self.data["articles"] for n in a["editorial_notes"]]
        self.assertEqual(len(notes), 8)

        def note(article, prefix):
            return next(
                n for n in by_label[article]["editorial_notes"]
                if n["text"].startswith(prefix)
            )

        self.assertEqual(note("41", "(Часть 4")["parent_id"], "article-41/paragraph-4")
        self.assertEqual(note("42.1", "(Статья 42.1")["parent_id"], "article-42.1/paragraph-3")
        self.assertEqual(note("44", "(Часть 8 ")["parent_id"], "article-44/paragraph-8")
        self.assertEqual(note("44", "(Часть 8-1")["parent_id"], "article-44/paragraph-8-1")
        self.assertIsNone(note("45", "(Абзацы 11-16")["parent_id"])
        self.assertEqual(note("45", "(Подпункт")["parent_id"], "article-45/paragraph-2")
        self.assertIsNone(note("46", "(Абзацы 6-11")["parent_id"])
        self.assertEqual(note("47", "(Часть 4")["parent_id"], "article-47/paragraph-4")

    def test_article_status_inventory_is_complete_and_source_linked(self):
        self.assertEqual(len(self.status), 11)
        self.assertEqual([x["article_label"] for x in self.status], EXPECTED_LABELS)
        self.assertEqual(
            [x["article_label"] for x in self.status if x["status"] == "repealed"],
            ["43"],
        )
        self.assertTrue(all(
            x["source_sha256"] == self.data["source"]["source_sha256"]
            for x in self.status
        ))

    def test_law26_zo_item11_article48_retention_reconciliation(self):
        article48 = next(a for a in self.data["articles"] if a["article_label"] == "48")
        provision = next(p for p in article48["provisions"] if p["provision_id"] == "article-48/paragraph-5")
        date_phrase = "со дня опубликования официальных результатов референдума"
        self.assertEqual(provision["text"].count(date_phrase), 1)
        self.assertEqual(provision["source_text"].count(date_phrase), 2)
        self.assertIn("не менее пяти лет", provision["text"])
        self.assertIn("13.07.2022 г. № 26-ЗО", provision["text"])
        audit = self.data["amendment_reconciliation"]["law_26_zo_article_1_item_11"]
        self.assertEqual(audit["source_pdf_sha256"], "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0")
        self.assertEqual(audit["source_pdf_page"], 4)
        self.assertEqual(audit["article_1_item"], 11)
        self.assertEqual(audit["target_article"], "48")
        self.assertEqual(audit["target_part"], "5")
        self.assertEqual(audit["mhtml_source_block_index"], provision["source_block_index"])
        self.assertEqual(audit["resolved_text"], provision["text"])
        unresolved = audit["unresolved_replacement"]
        self.assertFalse(unresolved["source_phrase_found_in_mhtml"])
        self.assertEqual(unresolved["source_phrase_source_block_indices"], [])
        self.assertIn("all parsed paragraph and heading text blocks", unresolved["search_scope"])
        self.assertIn("not reconstructed", unresolved["resolution"])

    def test_amendment_and_currentness_are_not_overclaimed(self):
        context = self.data["amendment_context"]
        self.assertEqual(
            context["amended_articles_visible_in_secondary_transcription"],
            [1, 2, 4, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35, 37, 38, 39, 40, 41, 42, 44, 45, 46, 47, 50, 51, 53, 54],
        )
        self.assertEqual(context["this_package_amended_article_labels_visible_in_secondary_transcription"], ["41", "42", "42.1", "44", "45", "46", "47", "50"])
        self.assertTrue(context["this_package_affected_by_amendment"])
        self.assertIn("41", context["this_package_amended_article_labels_visible_in_secondary_transcription"])
        self.assertIn("42.1", context["this_package_amended_article_labels_visible_in_secondary_transcription"])
        self.assertIn("абзацы", self.data["parser"]["editorial_note_policy"].lower())
        self.assertIn("подпункт", self.data["parser"]["editorial_note_policy"].lower())
        self.assertEqual(
            self.data["source"]["coverage_effect"],
            "none; act coverage remains locator_pending",
        )

    def test_export_is_reproducible(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles41_50_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )


if __name__ == "__main__":
    unittest.main()
