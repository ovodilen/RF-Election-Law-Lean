from __future__ import annotations

import hashlib
import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_code_articles101_110_metadata.json"


class TverCodeArticles101To110Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_code_articles101_110_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))

    def test_only_actual_source_headings_are_formalized(self):
        self.assertEqual(
            self.data["scope"]["actual_article_labels"],
            ["101", "101-1", "102", "103", "104", "104-1", "105", "106", "106-1", "107", "108", "109", "110"],
        )
        self.assertEqual(self.data["scope"]["labels_without_article_heading"], [])
        self.assertEqual(self.data["scope"]["inserted_article_labels"], ["101-1", "104-1", "106-1"])

    def test_duplicate_article_106_heading_is_not_silently_merged(self):
        notes = self.data["historical_heading_notes"]
        self.assertEqual(len(notes), 1)
        self.assertEqual(notes[0]["article_label"], "106")
        self.assertEqual(notes[0]["status"], "excluded")
        article = next(a for a in self.data["articles"] if a["article_label"] == "106")
        self.assertIn("Особенности проведения выборов главы муниципального образования", article["article_title"])
        self.assertGreater(article["source_block_count"], 0)

    def test_whole_article_statuses_are_preserved(self):
        articles = {a["article_label"]: a for a in self.data["articles"]}
        for label, status in {
            "103": "repealed", "104-1": "repealed", "105": "repealed",
            "107": "excluded", "110": "excluded",
        }.items():
            self.assertEqual(len(articles[label]["provisions"]), 1)
            self.assertEqual(articles[label]["provisions"][0]["status"], status)
            self.assertEqual(articles[label]["provisions"][0]["provision_kind"], "article_status")
            self.assertEqual(articles[label]["source_block_count"], 1 if label == "107" else 0)

    def test_repealed_paragraphs_and_internal_status_notes_are_not_norms(self):
        articles = {a["article_label"]: a for a in self.data["articles"]}
        a1011 = articles["101-1"]
        for number in ["2", "3", "3-1"]:
            item = next(p for p in a1011["provisions"] if p["number"] == number and p["provision_kind"] == "paragraph")
            self.assertEqual(item["status"], "repealed")
            self.assertNotIn("norm_kind", item)
        a108 = articles["108"]
        for number in ["3", "4", "5"]:
            item = next(p for p in a108["provisions"] if p["number"] == number)
            self.assertEqual(item["status"], "repealed")
            self.assertNotIn("norm_kind", item)
        a106 = articles["106"]
        item = next(p for p in a106["provisions"] if p["provision_id"] == "article-106/paragraph-6/subitem-в")
        self.assertEqual(item["status"], "repealed")
        self.assertNotIn("norm_kind", item)

    def test_article_106_1_clause_containing_the_word_exception_remains_active(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "106-1")
        item = next(p for p in article["provisions"] if p["provision_id"] == "article-106-1/paragraph-4-3")
        self.assertEqual(item["status"], "active")
        self.assertIn("не более двух раз", item["text"])

    def test_article_101_preserves_repeal_notes_and_live_commission_text(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "101")
        refs = [r["text"] for r in article["status_references"]]
        self.assertTrue(any("Абзацы второй – третий утратили силу" in x for x in refs))
        self.assertTrue(any("Абзац второй утратил силу" in x for x in refs))
        self.assertTrue(any("территориальные избирательные комиссии" in p["text"] for p in article["provisions"]))

    def test_article_101_1_numbering_conflict_is_explicit(self):
        conflicts = self.data["unresolved_structural_conflicts"]
        self.assertEqual(len(conflicts), 1)
        self.assertEqual(conflicts[0]["status"], "unresolved")
        self.assertIn("Пункт 3 в редакции", conflicts[0]["following_editorial_note"])
        self.assertIn("пунктом 3", conflicts[0]["cross_reference_in_source"])
        article = next(a for a in self.data["articles"] if a["article_label"] == "101-1")
        self.assertTrue(any(p["provision_kind"] == "article_body" for p in article["provisions"]))

    def test_article_106_1_added_and_keeps_vacancy_deadlines(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "106-1")
        texts = [p["text"] for p in article["provisions"]]
        self.assertTrue(any("14 дней" in x for x in texts))
        self.assertTrue(any("семи рабочих дней" in x for x in texts))
        self.assertTrue(any("пятидневный срок" in x for x in texts))

    def test_article_108_keeps_entry_into_force_and_historical_list(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "108")
        self.assertTrue(any("через десять дней после его официального опубликования" in p["text"] for p in article["provisions"]))
        self.assertTrue(any("Со дня вступления в силу настоящего Кодекса" in p["text"] for p in article["provisions"]))

    def test_malformed_final_headings_retain_raw_strings(self):
        articles = {a["article_label"]: a for a in self.data["articles"]}
        self.assertEqual(articles["109"]["source_heading"], "Статья 10 9. Применение настоящего Кодекса")
        self.assertEqual(articles["110"]["source_heading"], "Статья 1 10. (Исключена - Закон Тверской области от 21.06.2005 г. N 91-ЗО)")

    def test_source_hash_provenance_and_coverage_stage(self):
        source = self.data["source"]
        raw = (ROOT / source["path"]).read_bytes()
        self.assertEqual(hashlib.sha256(raw).hexdigest(), source["source_sha256"])
        self.assertEqual(source["source_sha256"], "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747")
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertEqual(source["coverage_effect"], "none; coverage remains locator_recorded")

    def test_each_body_block_has_exactly_one_owner(self):
        for article in self.data["articles"]:
            assigned = (
                [p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                + [n["source_block"] for n in article["article_editorial_notes"]]
                + [r["source_block"] for r in article["status_references"]]
                + [h["source_block"] for h in article["structural_headings"]]
            )
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))

    def test_article_107_boundary_heading_is_preserved(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "107")
        self.assertEqual(len(article["structural_headings"]), 1)
        self.assertTrue(article["structural_headings"][0]["text"].startswith("РАЗДЕЛ 6."))

    def test_all_amendment_references_are_separately_identified(self):
        refs = {r["citation"]: r for r in self.data["official_amendment_references"]}
        self.assertIn("article-103/article-status", refs["Закон Тверской области от 21.12.2024 № 54-ЗО"]["affected_provisions"])
        self.assertIn("article-108/paragraph-4", refs["Закон Тверской области от 25.12.2023 № 82-ЗО"]["affected_provisions"])
        self.assertEqual(refs["Закон Тверской области от 20.02.2026 № 1-ЗО"]["affected_articles_in_this_package"], [])
        self.assertEqual(refs["Закон Тверской области от 09.11.2026 № 58-ЗО"]["affected_articles_in_this_package"], [])

    def test_exports_are_complete_and_reproducible(self):
        result = subprocess.run(
            [sys.executable, "tools/export_tver_code_articles101_110_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        self.assertIn("reproducible", result.stdout)
        lean = (ROOT / "RFElectionLaw/TverElectionCode/Articles101_110.lean").read_text(encoding="utf-8")
        self.assertIn("tverCodeArticles101_110_complete", lean)
        self.assertIn("tverCodeArticles101_110StructuralConflicts", lean)
        for path in [
            ROOT / "results/tver-code-articles101-110-rules.jsonl",
            ROOT / "results/tver-code-articles101-110-rules.csv",
            ROOT / "results/tver-code-articles101-110-status-references.jsonl",
            ROOT / "results/tver-code-articles101-110-amendment-evidence.jsonl",
            ROOT / "results/tver-code-articles101-110-structural-headings.jsonl",
        ]:
            self.assertTrue(path.exists())


if __name__ == "__main__":
    unittest.main()
