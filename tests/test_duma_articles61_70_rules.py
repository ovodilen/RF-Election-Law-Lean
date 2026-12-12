from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles61_70_rules as exporter
EXPECTED={"61":12,"62":21,"63":4,"64":21,"65":29,"66":18,"67":9,"68":12,"69":10,"70":10}

class DumaArticles61To70Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_article65_part11(self):
        for article,count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]),count,article)
        self.assertEqual(len(self.rows),146)
        self.assertEqual(sum(u["status"]=="active" for _,u in self.rows),145)
        self.assertEqual({u["provision_id"] for _,u in self.rows if u["status"]=="repealed"},{"article-65/paragraph-11"})

    def test_article62_hyphen_suffixed_paragraphs_are_separate(self):
        ids={u["provision_id"] for _,u in self.rows}
        expected={"article-62/paragraph-9.1-1","article-62/paragraph-9.2-1","article-62/paragraph-9.2-2"}
        self.assertTrue(expected.issubset(ids))
        for provision_id in expected:
            unit=next(u for _,u in self.rows if u["provision_id"]==provision_id)
            self.assertTrue(unit["technical_id"])
        self.assertIn("130-ФЗ",next(u for _,u in self.rows if u["provision_id"]=="article-62/paragraph-9.2-2")["what"])

    def test_inserted_parts_in_articles64_and70(self):
        ids={u["provision_id"] for _,u in self.rows}
        for item in ("article-64/paragraph-18.1","article-64/paragraph-18.2",
                     "article-70/paragraph-1.1","article-70/paragraph-2.1","article-70/paragraph-3.1"):
            self.assertIn(item,ids)
        self.assertIn("115-ФЗ",next(u for _,u in self.rows if u["provision_id"]=="article-70/paragraph-1.1")["what"])

    def test_nested_lists_are_not_promoted_to_top_level_parts(self):
        notes=self.data["article_structure_notes"]
        self.assertIn("вложенными",notes["61"])
        self.assertIn("вложенными",notes["64"])
        self.assertIn("вложенными",notes["68"])
        self.assertIn("вложенными",notes["69"])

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
            self.assertEqual((check["provider"],check["status"],check["edition_date_reported"]),
                ("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"))
            self.assertTrue(check["locator"].startswith("https://www.consultant.ru/document/cons_doc_LAW_159349/"))
        expectations={
            "62":["09.03.2021","02.05.2026"],
            "63":["05.04.2021","30.04.2021"],
            "64":["02.05.2026"],
            "65":["15.05.2024","23.05.2025"],
            "66":["15.05.2024","23.05.2025"],
            "68":["09.03.2021","20.04.2021","02.05.2026"],
            "69":["09.03.2021","29.05.2023"],
            "70":["23.05.2025"],
        }
        for article,dates in expectations.items():
            note=self.data["current_text_cross_checks"][article]["transitional_applicability"]
            for date in dates:
                self.assertIn(date,note)

    def test_lean_coverage_and_numeric_theorems(self):
        checks={
            "62":"duma_article62_agitation_material_thresholds",
            "63":"duma_article63_media_agitation_period",
            "64":"duma_article64_media_disclosure_periods",
            "65":"duma_article65_broadcast_agitation_thresholds",
            "66":"duma_article66_print_agitation_thresholds",
            "67":"duma_article67_public_event_thresholds",
            "68":"duma_article68_material_distribution_thresholds",
            "69":"duma_article69_agitation_material_cost_cap",
            "70":"duma_article70_budget_distribution_deadlines",
        }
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
            self.assertEqual(summary["repealed_provision_count"],len(units)-len(active))
            self.assertFalse(summary["official_raw_response_archived"])

    def test_combined_summary_scope_and_no_coverage_promotion(self):
        exporter.export(ROOT)
        summary=json.loads((ROOT/"results/duma-articles61-70-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(10,146,145,1))
        self.assertEqual(summary["coverage_effect"],"none; act-level coverage remains text_archived until full-act structure and provenance are completed")

if __name__=="__main__":
    unittest.main()
