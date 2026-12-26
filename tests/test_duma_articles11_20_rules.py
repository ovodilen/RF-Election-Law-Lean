from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_duma_articles11_20_rules as exporter

EXPECTED = {"11": 2, "12": 12, "13": 1, "14": 5, "15": 4,
            "16": 19, "17": 15, "18": 4, "19": 3, "20": 1}

class DumaArticles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_units(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 66)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 62)
        repealed = {u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}
        self.assertEqual(repealed, {
            "article-12/paragraph-9",
            "article-17/paragraph-5",
            "article-17/paragraph-7",
            "article-17/paragraph-11",
        })

    def test_inserted_parts_and_unnumbered_articles(self):
        ids = {u["provision_id"] for _, u in self.rows}
        self.assertTrue({
            "article-14/paragraph-3.1",
            "article-16/paragraph-6.1",
            "article-16/paragraph-6.2",
            "article-16/paragraph-15.1",
            "article-17/paragraph-4.1",
            "article-17/paragraph-6.1",
        }.issubset(ids))
        self.assertIn("article-13/body", ids)
        self.assertIn("article-20/body", ids)
        self.assertTrue(next(u for _, u in self.rows if u["provision_id"] == "article-16/paragraph-6.1")["technical_id"])

    def test_editorial_and_heading_notes_are_separate(self):
        self.assertIn("Наименование в редакции", self.data["article_heading_notes"]["11"])
        for article in ("11", "12", "14", "15", "16", "17"):
            self.assertIn("Особенности применения статьи", self.data["article_editorial_notes"][article])
        self.assertNotIn("Особенности применения статьи", self.data["articles"]["16"][0]["what"])

    def test_source_is_pinned_and_not_mislabeled(self):
        source = self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"], "9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"], "baa28df216fee02db3d4354144b52a96210e4494")
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["edition_as_of"], "2026-05-02")

    def test_article13_quote_is_complete_and_matches_the_checked_reference(self):
        expected = (
            "Федеральный избирательный округ включает в себя всю территорию "
            "Российской Федерации. Избиратели, проживающие за пределами "
            "территории Российской Федерации, считаются приписанными к "
            "федеральному избирательному округу."
        )
        unit = self.data["articles"]["13"][0]
        self.assertEqual(unit["quote"], expected)
        self.assertIn(expected, unit["what"])
        self.assertIn(expected, exporter.render_lean("13", self.data))
        check = self.data["current_text_cross_checks"]["13"]
        self.assertEqual(check["url"], "https://www.consultant.ru/document/cons_doc_LAW_159349/f47e2721ec8e6441716b6b601f0155f4f979d7ac/")

    def test_article16_transition_is_explicit_and_scoped(self):
        context = self.data["latest_consolidation_context"]
        self.assertTrue(context["affects_this_batch"])
        self.assertEqual(context["affected_batch_articles"], ["16"])
        self.assertIn("16", context["amended_20_fz_articles"])
        check = self.data["current_text_cross_checks"]["16"]
        self.assertIn("appointed after 2026-05-02", check["transitional_applicability"])
        self.assertNotIn("transitional_applicability", self.data["current_text_cross_checks"]["15"])
        body = next(u for u in self.data["articles"]["16"] if u["part"] == "2")["what"]
        self.assertIn("не позднее чем за 21 день", body)
        self.assertIn("02.05.2026 № 130-ФЗ", body)

    def test_cross_checks_use_current_secondary_reference(self):
        for article in exporter.ARTICLES:
            check = self.data["current_text_cross_checks"][article]
            self.assertEqual(
                (check["provider"], check["status"], check["edition_date_reported"]),
                ("ConsultantPlus", "secondary_reference_cross_check_only", "2026-05-02"),
            )

    def test_lean_coverage_and_proofs(self):
        for article in exporter.ARTICLES:
            path = ROOT / "RFElectionLaw" / "Duma" / f"Article{article}.lean"
            lean = path.read_text(encoding="utf-8")
            self.assertIn(f"theorem dumaArticle{article}Coverage_complete", lean)
            self.assertIn(f"theorem dumaArticle{article}Coverage_valid", lean)
        checks = {
            "12": "duma_article12_numeric_constraints",
            "14": "duma_article14_numeric_deadlines",
            "15": "duma_article15_publication_deadlines",
            "16": "duma_article16_numeric_deadlines",
            "18": "duma_article18_numeric_deadlines",
        }
        for article, theorem in checks.items():
            self.assertIn(f"theorem {theorem}", (ROOT / "RFElectionLaw" / "Duma" / f"Article{article}.lean").read_text(encoding="utf-8"))
        self.assertIn("duma_article16_130_fz_transition_condition", (ROOT / "RFElectionLaw/Duma/Article16.lean").read_text(encoding="utf-8"))

    def test_exports_match_metadata(self):
        exporter.export(ROOT)
        for article in exporter.ARTICLES:
            units = self.data["articles"][article]
            active = [u for u in units if u["status"] == "active"]
            stem = f"duma-article{article}"
            rules = [json.loads(line) for line in (ROOT / "results" / f"{stem}-rules.jsonl").read_text(encoding="utf-8").splitlines()]
            self.assertEqual([x["provision_id"] for x in rules], [u["provision_id"] for u in active])
            with (ROOT / "results" / f"{stem}-rules.csv").open(encoding="utf-8-sig", newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))), len(active))
            summary = json.loads((ROOT / "results" / f"{stem}-summary.json").read_text(encoding="utf-8"))
            self.assertEqual(summary["structural_provision_count"], len(units))
            self.assertEqual(summary["active_provision_count"], len(active))
            self.assertEqual(summary["repealed_provision_count"], len(units) - len(active))
            self.assertFalse(summary["official_raw_response_archived"])

    def test_combined_summary_keeps_act_level_coverage_unchanged(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/duma-articles11-20-summary.json").read_text(encoding="utf-8"))
        self.assertEqual(
            (summary["article_count"], summary["structural_provision_count"],
             summary["active_provision_count"], summary["repealed_provision_count"]),
            (10, 66, 62, 4),
        )
        self.assertEqual(summary["coverage_effect"], "none; act-level coverage remains text_archived until full-act structure and provenance are completed")
        self.assertFalse(summary["official_raw_response_archived"])

if __name__ == "__main__":
    unittest.main()
