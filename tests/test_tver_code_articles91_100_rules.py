from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_code_articles91_100_metadata.json"


class TverCodeArticles91To100Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_code_articles91_100_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))

    def test_only_actual_article_headings_are_formalized(self):
        self.assertEqual(self.data["scope"]["actual_article_labels"], ["98", "99", "100"])
        self.assertEqual(self.data["scope"]["labels_without_article_heading"], ["91", "92", "93", "94", "95", "96", "97"])

    def test_excluded_articles_are_not_synthesized(self):
        self.assertEqual(self.data["cross_package_exclusion"]["target_range"], "88–97")
        self.assertEqual(self.data["cross_package_exclusion"]["status"], "excluded")

    def test_article_98_is_status_only_and_repealed(self):
        article = self.data["articles"][0]
        self.assertEqual(article["article_label"], "98")
        self.assertEqual(article["provisions"][0]["status"], "repealed")
        self.assertEqual(article["source_block_count"], 0)

    def test_article_99_has_two_paragraphs_and_editorial_note(self):
        article = self.data["articles"][1]
        self.assertEqual(len(article["provisions"]), 2)
        self.assertEqual(len(article["article_editorial_notes"]), 1)
        provision = article["provisions"][0]
        self.assertIn("федеральным законом", provision["quote"])
        self.assertEqual(provision["text"], provision["quote"])

    def test_article_100_keeps_unumbered_blocks_unumbered(self):
        article = self.data["articles"][2]
        self.assertEqual([p["number"] for p in article["provisions"]], [None, None, "2", "3"])
        self.assertEqual([p["provision_kind"] for p in article["provisions"][:2]], ["article_body", "article_body"])

    def test_article_100_source_quote_is_preserved_and_term_conflict_is_explicit(self):
        provision = self.data["articles"][2]["provisions"][3]
        self.assertIn("через один год", provision["quote"])
        self.assertEqual(provision["text"], provision["quote"])
        conflicts = self.data["unresolved_text_conflicts"]
        self.assertEqual(len(conflicts), 1)
        self.assertEqual(conflicts[0]["provision_id"], "article-100/paragraph-3")
        self.assertIn("через шесть месяцев", conflicts[0]["historical_amendment_text"])
        self.assertIn("через шесть месяцев", conflicts[0]["secondary_consolidated_text"])
        self.assertIn("unresolved", conflicts[0]["resolution"])

    def test_every_source_body_block_is_accounted_for_once(self):
        for article in self.data["articles"][1:]:
            indexes = [p["source_block"] for p in article["provisions"]]
            indexes += [n["source_block"] for n in article["article_editorial_notes"]]
            self.assertEqual(sorted(indexes), list(range(1, article["source_block_count"] + 1)))

    def test_counts_are_consistent(self):
        self.assertEqual(self.data["counts"]["article_count"], 3)
        self.assertEqual(self.data["counts"]["source_block_count"], 8)
        self.assertEqual(self.data["counts"]["provision_count"], 7)
        self.assertEqual(self.data["counts"]["active"], 6)
        self.assertEqual(self.data["counts"]["repealed"], 1)

    def test_source_hash_is_pinned_but_transport_not_authenticated(self):
        source = self.data["source"]
        self.assertEqual(source["source_sha256"], "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747")
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertEqual(source["coverage_effect"], "none; coverage remains locator_recorded")

    def test_amendment_evidence_distinguishes_2009_2010_2015_and_2025_laws(self):
        refs = {r["citation"]: r for r in self.data["official_amendment_references"]}
        self.assertIn("article-100/paragraph-3", refs["Закон Тверской области от 28.05.2009 № 38-ЗО"]["affected_provisions"])
        self.assertIn("article-98/article-status", refs["Закон Тверской области от 06.07.2010 № 53-ЗО"]["affected_provisions"])
        self.assertIn("article-99/paragraph-1", refs["Закон Тверской области от 28.05.2015 № 39-ЗО"]["affected_provisions"])
        self.assertEqual(
            refs["Закон Тверской области от 01.07.2025 № 39-ЗО"]["affected_provisions"],
            ["article-99/paragraph-1", "article-99/paragraph-2", "article-100/paragraph-3"],
        )
        self.assertNotEqual(
            refs["Закон Тверской области от 28.05.2015 № 39-ЗО"]["citation"],
            refs["Закон Тверской области от 01.07.2025 № 39-ЗО"]["citation"],
        )

    def test_csv_has_union_of_fields_from_active_and_repealed_records(self):
        csv_text = (ROOT / "results/tver-code-articles91-100-rules.csv").read_text(encoding="utf-8")
        header = csv_text.splitlines()[0]
        self.assertIn("norm_kind", header)
        self.assertIn("who", header)
        self.assertIn("status_evidence", header)

    def test_lean_and_exports_are_generated(self):
        lean = (ROOT / "RFElectionLaw/TverElectionCode/Articles91_100.lean").read_text(encoding="utf-8")
        self.assertIn("tverArticle98Coverage_complete", lean)
        self.assertIn("tverCodeArticles91_100AmendmentReconciliations", lean)
        self.assertTrue((ROOT / "results/tver-code-articles91-100-rules.jsonl").exists())
        self.assertTrue((ROOT / "results/tver-code-articles91-100-rules.csv").exists())

    def test_check_mode_is_reproducible(self):
        result = subprocess.run(
            [sys.executable, "tools/export_tver_code_articles91_100_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        self.assertIn("reproducible", result.stdout)


if __name__ == "__main__":
    unittest.main()
