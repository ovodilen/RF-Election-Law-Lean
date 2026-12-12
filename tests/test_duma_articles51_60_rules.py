from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles51_60_rules as exporter
EXPECTED={"51":15,"52":3,"53":6,"54":4,"55":8,"56":9,"57":1,"58":7,"59":3,"60":3}

class DumaArticles51To60Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_active_statuses(self):
        for article,count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]),count,article)
        self.assertEqual(len(self.rows),59)
        self.assertEqual(sum(u["status"]=="active" for _,u in self.rows),59)
        self.assertFalse(any(u["status"]=="repealed" for _,u in self.rows))

    def test_article57_is_preserved_as_an_unnumbered_body(self):
        article=self.data["articles"]["57"]
        self.assertEqual(len(article),1)
        self.assertEqual(article[0]["provision_id"],"article-57/body")
        self.assertEqual(article[0]["part"],"body")
        self.assertEqual(article[0]["node_type"],"body")
        self.assertTrue(article[0]["technical_id"])
        self.assertNotIn("/paragraph-",article[0]["provision_id"])

    def test_inserted_part_4_1_is_preserved(self):
        ids={u["provision_id"] for _,u in self.rows}
        self.assertIn("article-58/paragraph-4.1",ids)
        unit=next(u for u in self.data["articles"]["58"] if u["part"]=="4.1")
        self.assertTrue(unit["technical_id"])
        self.assertIn("498-ФЗ",unit["what"])

    def test_nested_lists_are_not_promoted_to_top_level_parts(self):
        notes=self.data["article_structure_notes"]
        self.assertIn("вложенным",notes["51"])
        self.assertIn("вложенным",notes["53"])
        self.assertIn("вложенными",notes["55"])
        self.assertIn("ненумерованного",notes["57"])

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
        expectations={"51":["15.05.2024","29.05.2023","30.04.2021","23.05.2020"],"52":["15.05.2024"],"55":["15.05.2024","29.05.2023"],"56":["31.07.2020"],"58":["20.04.2021","05.12.2022"],"60":["15.05.2024","31.07.2020"]}
        for article,dates in expectations.items():
            note=self.data["current_text_cross_checks"][article]["transitional_applicability"]
            for date in dates:
                self.assertIn(date,note)

    def test_lean_coverage_and_numeric_theorems(self):
        checks={"51":"duma_article51_registration_deadlines","55":"duma_article55_trustee_limits","56":"duma_article56_withdrawal_thresholds","58":"duma_article58_media_worker_protection","59":"duma_article59_free_airtime","60":"duma_article60_opinion_poll_prohibition_period"}
        for article in exporter.ARTICLES:
            lean=(ROOT/"RFElectionLaw"/"Duma"/f"Article{article}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem dumaArticle{article}Coverage_complete",lean)
            self.assertIn(f"theorem dumaArticle{article}Coverage_valid",lean)
        for article,theorem in checks.items():
            lean=(ROOT/"RFElectionLaw"/"Duma"/f"Article{article}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem {theorem}",lean)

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
            self.assertEqual(summary["repealed_provision_count"],0)
            self.assertFalse(summary["official_raw_response_archived"])

    def test_combined_summary_scope_and_no_coverage_promotion(self):
        exporter.export(ROOT)
        summary=json.loads((ROOT/"results/duma-articles51-60-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(10,59,59,0))
        self.assertEqual(summary["coverage_effect"],"none; act-level coverage remains text_archived until full-act structure and provenance are completed")

if __name__=="__main__":
    unittest.main()
