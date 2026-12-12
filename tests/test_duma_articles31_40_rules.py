from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles31_40_rules as exporter
EXPECTED={"31":14,"32":12,"33":8,"34":11,"35":4,"36":2,"37":5,"38":11,"39":11,"40":8}

class DumaArticles31To40Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_provision(self):
        for article,count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]),count,article)
        self.assertEqual(len(self.rows),86)
        self.assertEqual(sum(u["status"]=="active" for _,u in self.rows),85)
        self.assertEqual({u["provision_id"] for _,u in self.rows if u["status"]=="repealed"},{"article-31/item-4"})

    def test_direct_and_inserted_structure_is_preserved(self):
        ids={u["provision_id"] for _,u in self.rows}
        for item in ("article-31/chapeau","article-31/item-13","article-32/paragraph-1.1","article-32/paragraph-1.2","article-33/paragraph-3.1"):
            self.assertIn(item,ids)
        self.assertTrue(next(u for _,u in self.rows if u["provision_id"]=="article-32/paragraph-1.1")["technical_id"])

    def test_nested_lists_are_not_promoted_to_top_level_parts(self):
        notes=self.data["article_structure_notes"]
        self.assertIn("вложенным перечнем прав",notes["35"])
        self.assertIn("родительской части",notes["33"])
        self.assertEqual(len(self.data["articles"]["35"]),4)
        self.assertEqual(len(self.data["articles"]["39"]),11)

    def test_source_is_pinned_and_official_response_is_not_claimed(self):
        source=self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"],"9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"],"baa28df216fee02db3d4354144b52a96210e4494")
        self.assertEqual(source["edition_as_of"],"2026-05-02")
        self.assertEqual(source["checked_on"],"2026-12-12")
        self.assertFalse(source["official_raw_response_archived"])

    def test_current_secondary_cross_checks_and_transitions(self):
        for article in exporter.ARTICLES:
            check=self.data["current_text_cross_checks"][article]
            self.assertEqual((check["provider"],check["status"],check["edition_date_reported"]),("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"))
        self.assertIn("после 29.05.2023",self.data["current_text_cross_checks"]["32"]["transitional_applicability"])
        self.assertIn("после 15.05.2024",self.data["current_text_cross_checks"]["33"]["transitional_applicability"])
        self.assertIn("после 15.05.2024",self.data["current_text_cross_checks"]["35"]["transitional_applicability"])
        self.assertIn("после 02.05.2026",self.data["current_text_cross_checks"]["37"]["transitional_applicability"])
        self.assertIn("после 20.04.2021",self.data["current_text_cross_checks"]["39"]["transitional_applicability"])

    def test_constitutional_court_note_is_limited_not_a_repeal(self):
        note=self.data["interpretive_notes"]["40"][0]["note"]
        self.assertIn("неконституционной не вообще",note)
        paragraph2=next(u for u in self.data["articles"]["40"] if u["part"]=="2")
        self.assertEqual(paragraph2["status"],"active")
        self.assertIn("О несоответствии Конституции",paragraph2["what"])

    def test_lean_coverage_and_numeric_theorems(self):
        checks={"32":"duma_article32_media_employment_lead_months","33":"duma_article33_observer_constraints","35":"duma_article35_accreditation_deadline","36":"duma_article36_party_list_publication_deadline","38":"duma_article38_numeric_limits","39":"duma_article39_numeric_constraints","40":"duma_article40_numeric_deadlines"}
        for article in exporter.ARTICLES:
            lean=(ROOT/"RFElectionLaw"/"Duma"/f"Article{article}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem dumaArticle{article}Coverage_complete",lean)
            self.assertIn(f"theorem dumaArticle{article}Coverage_valid",lean)
        for article,theorem in checks.items():
            self.assertIn(f"theorem {theorem}",(ROOT/"RFElectionLaw"/"Duma"/f"Article{article}.lean").read_text(encoding="utf-8"))
        self.assertIn("dumaArticle33ObserversPerAppointingSubjectCommissionPerVotingDayMaximum",(ROOT/"RFElectionLaw"/"Duma"/"Article33.lean").read_text(encoding="utf-8"))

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

    def test_combined_summary_and_scope(self):
        exporter.export(ROOT)
        summary=json.loads((ROOT/"results/duma-articles31-40-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(10,86,85,1))
        self.assertEqual(summary["coverage_effect"],"none; act-level coverage remains text_archived until full-act structure and provenance are completed")
        self.assertFalse(summary["official_raw_response_archived"])

if __name__=="__main__":
    unittest.main()
