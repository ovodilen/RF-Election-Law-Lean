from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles41_50_rules as exporter
EXPECTED={"41":12,"42":16,"43":7,"44":6,"45":17,"46":4,"47":5,"48":24,"49":22,"50":12}

class DumaArticles41To50Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_provision(self):
        for article,count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]),count,article)
        self.assertEqual(len(self.rows),125)
        self.assertEqual(sum(u["status"]=="active" for _,u in self.rows),124)
        self.assertEqual({u["provision_id"] for _,u in self.rows if u["status"]=="repealed"},{"article-45/paragraph-14"})

    def test_inserted_decimal_paragraphs_and_nested_lists(self):
        ids={u["provision_id"] for _,u in self.rows}
        for item in ("article-41/paragraph-5.1","article-42/paragraph-3.1","article-42/paragraph-5.1","article-45/paragraph-1.1"):
            self.assertIn(item,ids)
        self.assertTrue(next(u for _,u in self.rows if u["provision_id"]=="article-42/paragraph-3.1")["technical_id"])
        self.assertIn("вложенными",self.data["article_structure_notes"]["43"])
        self.assertIn("не меняет статус всей части",self.data["article_structure_notes"]["44"])

    def test_source_is_pinned_and_official_response_is_not_claimed(self):
        source=self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"],"9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"],"baa28df216fee02db3d4354144b52a96210e4494")
        self.assertEqual(source["edition_as_of"],"2026-05-02")
        self.assertEqual(source["checked_on"],"2026-12-12")
        self.assertFalse(source["official_raw_response_archived"])

    def test_secondary_cross_checks_and_transitions(self):
        for article in exporter.ARTICLES:
            check=self.data["current_text_cross_checks"][article]
            self.assertEqual((check["provider"],check["status"],check["edition_date_reported"]),("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"))
            self.assertTrue(check["locator"].startswith("https://www.consultant.ru/document/cons_doc_LAW_159349/"))
        for article,date in (("41","02.05.2026"),("42","02.05.2026"),("45","23.05.2020"),("46","15.05.2024"),("47","15.05.2024"),("48","15.05.2024"),("49","15.05.2024"),("50","15.05.2024")):
            self.assertIn(f"после {date}",self.data["current_text_cross_checks"][article]["transitional_applicability"])
        self.assertIn("назначенным после 29.05.2023",self.data["current_text_cross_checks"]["50"]["transitional_applicability"])

    def test_lean_coverage_and_numeric_theorems(self):
        checks={"41":"duma_article41_nomination_deadline","42":"duma_article42_submission_and_review_deadlines","43":"duma_article43_submission_deadline","44":"duma_article44_support_thresholds","48":"duma_article48_signature_check_thresholds","49":"duma_article49_signature_check_thresholds","50":"duma_article50_registration_periods"}
        for article in exporter.ARTICLES:
            lean=(ROOT/"RFElectionLaw"/"Duma"/f"Article{article}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem dumaArticle{article}Coverage_complete",lean)
            self.assertIn(f"theorem dumaArticle{article}Coverage_valid",lean)
        for article,theorem in checks.items():
            self.assertIn(f"theorem {theorem}",(ROOT/"RFElectionLaw"/"Duma"/f"Article{article}.lean").read_text(encoding="utf-8"))

    def test_exports_match_metadata(self):
        exporter.export(ROOT)
        for article in exporter.ARTICLES:
            units=self.data["articles"][article]
            active=[u for u in units if u["status"]=="active"]
            stem=f"duma-article{article}"
            rules=[json.loads(line) for line in (ROOT/"results"/f"{stem}-rules.jsonl").read_text(encoding="utf-8").splitlines()]
            self.assertEqual([x["provision_id"] for x in rules],[u["provision_id"] for u in active])
            with (ROOT/"results"/f"{stem}-rules.csv").open(encoding="utf-8-sig",newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))),len(active))
            summary=json.loads((ROOT/"results"/f"{stem}-summary.json").read_text(encoding="utf-8"))
            self.assertEqual(summary["structural_provision_count"],len(units))
            self.assertEqual(summary["active_provision_count"],len(active))
            self.assertEqual(summary["repealed_provision_count"],len(units)-len(active))
            self.assertFalse(summary["official_raw_response_archived"])

    def test_combined_summary_scope_and_no_coverage_promotion(self):
        exporter.export(ROOT)
        summary=json.loads((ROOT/"results/duma-articles41-50-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(10,125,124,1))
        self.assertEqual(summary["coverage_effect"],"none; act-level coverage remains text_archived until full-act structure and provenance are completed")

if __name__=="__main__":
    unittest.main()
