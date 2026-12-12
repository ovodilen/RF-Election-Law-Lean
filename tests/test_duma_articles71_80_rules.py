from __future__ import annotations
import csv,json,sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles71_80_rules as exporter
EXPECTED={"71":20,"72":12,"73":8,"74":12,"75":2,"76":9,"77":1,"78":17,"79":24,"80":1,"80.1":6}

class DumaArticles71To80Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_inventory_and_repeal_status(self):
        for article,count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]),count)
        self.assertEqual((len(self.rows),sum(u["status"]=="active" for _,u in self.rows)),(112,111))
        self.assertEqual({u["provision_id"] for _,u in self.rows if u["status"]=="repealed"},{"article-80/body"})

    def test_article77_is_unnumbered_and_80_1_is_separate(self):
        body=self.data["articles"]["77"][0]
        self.assertEqual((body["provision_id"],body["part"]),("article-77/body",None))
        self.assertEqual(len(self.data["articles"]["80.1"]),6)
        self.assertTrue(all(u["status"]=="active" for u in self.data["articles"]["80.1"]))

    def test_nested_repeal_in_article78_does_not_repeal_parent(self):
        part=next(u for u in self.data["articles"]["78"] if u["provision_id"]=="article-78/paragraph-3")
        self.assertEqual(part["status"],"active")
        self.assertRegex(part["what"],r"утратил[аи]? силу")

    def test_inserted_paragraph_ids(self):
        ids={u["provision_id"] for _,u in self.rows}
        required={"article-71/paragraph-10.1","article-74/paragraph-10.1",
            "article-76/paragraph-3.1","article-76/paragraph-4.1",
            "article-78/paragraph-3.1","article-79/paragraph-7.1",
            "article-79/paragraph-9.1","article-80.1/paragraph-4.1"}
        self.assertTrue(required.issubset(ids))
        inserted={
            "article-71/paragraph-10.1":"10.1.",
            "article-74/paragraph-10.1":"10.1.",
            "article-76/paragraph-3.1":"3.1.",
            "article-76/paragraph-4.1":"4.1.",
            "article-78/paragraph-3.1":"3.1.",
            "article-79/paragraph-7.1":"7.1.",
            "article-79/paragraph-9.1":"9.1.",
            "article-80.1/paragraph-4.1":"4.1.",
        }
        for provision_id,prefix in inserted.items():
            unit=next(u for _,u in self.rows if u["provision_id"]==provision_id)
            self.assertTrue(unit["what"].startswith(prefix),provision_id)

    def test_source_pinning_and_no_false_official_archive_claim(self):
        source=self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"],"9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"],"baa28df216fee02db3d4354144b52a96210e4494")
        self.assertFalse(source["official_raw_response_archived"])

    def test_secondary_cross_checks_are_marked_as_secondary(self):
        for article in exporter.ARTICLES:
            check=self.data["current_text_cross_checks"][article]
            self.assertEqual(check["status"],"secondary_reference_cross_check_only")

    def test_lean_coverage_and_numeric_theorems(self):
        proof_names={"71":"duma_article71_explicit_fund_limits","72":"duma_article72_special_account_limits",
            "73":"duma_article73_donation_deadlines","74":"duma_article74_final_report_deadline",
            "75":"duma_article75_remaining_funds_transfer_deadline","76":"duma_article76_commission_reporting_deadlines",
            "79":"duma_article79_ballot_preparation_deadlines","80.1":"duma_article80_1_multi_day_voting_limits"}
        for article in exporter.ARTICLES:
            code=article.replace(".","_")
            text=(ROOT/"RFElectionLaw"/"Duma"/f"Article{code}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem dumaArticle{code}Coverage_complete",text)
            self.assertIn(f"theorem dumaArticle{code}Coverage_valid",text)
        for article,name in proof_names.items():
            text=(ROOT/"RFElectionLaw"/"Duma"/f"Article{article.replace('.','_')}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem {name}",text)

    def test_exports_are_deterministic(self):
        exporter.export(ROOT)
        rules=[json.loads(line) for line in (ROOT/"results/duma-articles71-80_1-rules.jsonl").read_text(encoding="utf-8").splitlines()]
        self.assertEqual(len(rules),111)
        with (ROOT/"results/duma-articles71-80_1-rules.csv").open(encoding="utf-8-sig",newline="") as stream:
            self.assertEqual(len(list(csv.DictReader(stream))),111)
        summary=json.loads((ROOT/"results/duma-articles71-80_1-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(11,112,111,1))
        self.assertEqual(summary["coverage_effect"],"none; act-level coverage remains text_archived until full-act structure and provenance are completed")

if __name__=="__main__":unittest.main()
