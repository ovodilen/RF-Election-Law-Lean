from __future__ import annotations
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_presidential_articles81_88_rules as exporter

EXPECTED = {"81":6,"82":1,"83":1,"84":19,"85":23,"86":1,"87":6,"88":2}
EXPECTED_TOP = {"81":["1","2","3","4","5","6"],"82":[],"83":[],"84":["1","2","3","4","5","6","7"],"85":["1","1¹","1²","1³","1⁴","2","3","4","5","6","7"],"86":[],"87":["1","2","3","4"],"88":["1","2"]}
EXPECTED_CHILDREN = {"84|5":["1","2","3","4","5","6","7","8","9","10","11","12"],"85|1²":["1","2","3","4","5"],"85|2":["1","1¹","2","3","4","5","6"],"87|2":[None,None]}


class PresidentialArticles81To88Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.validate(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_active_statuses(self):
        for article,count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]),count,article)
        self.assertEqual(len(self.rows),59)
        self.assertTrue(all(u["status"]=="active" for _,u in self.rows))

    def test_all_top_level_paragraph_numbers_are_preserved(self):
        for article,expected in EXPECTED_TOP.items():
            actual=[u["part"] for u in self.data["articles"][article] if u["node_type"]=="paragraph"]
            self.assertEqual(actual,expected,article)

    def test_nested_lists_preserve_parent_and_source_order(self):
        for key,expected in EXPECTED_CHILDREN.items():
            article,parent=key.split("|")
            actual=[u["part"] for u in self.data["articles"][article]
                    if u["node_type"]=="list_item"
                    and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
            self.assertEqual(actual,expected,key)

    def test_article_84_twelve_subparagraphs_are_not_flattened(self):
        items=[u for u in self.data["articles"]["84"] if u["node_type"]=="list_item"]
        self.assertEqual([u["part"] for u in items],[str(x) for x in range(1,13)])
        self.assertTrue(all(u["parent_provision_id"]=="article-84/paragraph-5" for u in items))

    def test_article_85_inserted_paragraphs_and_nested_subparagraphs(self):
        units=self.data["articles"]["85"]
        self.assertEqual([u["part"] for u in units if u["node_type"]=="paragraph"],
                         ["1","1¹","1²","1³","1⁴","2","3","4","5","6","7"])
        self.assertEqual([u["part"] for u in units if u["node_type"]=="list_item"
                          and u["parent_provision_id"]=="article-85/paragraph-2"],
                         ["1","1¹","2","3","4","5","6"])

    def test_article_87_unmarked_repeal_clauses_are_not_given_statutory_numbers(self):
        items=[u for u in self.data["articles"]["87"] if u["node_type"]=="list_item"]
        self.assertEqual(len(items),2)
        self.assertEqual([u["part"] for u in items],[None,None])
        self.assertEqual([u["numbering_origin"] for u in items],["source_unmarked_order"]*2)
        self.assertEqual([u["provision_id"] for u in items],[
            "article-87/paragraph-2/unmarked-item-1","article-87/paragraph-2/unmarked-item-2"])

    def test_article_88_closing_material_is_retained_outside_norms(self):
        self.assertEqual(self.data["article_closing_material"]["88"],exporter.EXPECTED_CLOSING["88"])
        self.assertEqual(len(self.data["articles"]["88"]),2)
        self.assertFalse(any("В.Путин" in u["what"] for u in self.data["articles"]["88"]))

    def test_article_82_body_is_not_mistaken_for_signature(self):
        body=self.data["articles"]["82"]
        self.assertEqual(len(body),1)
        self.assertIn("вступает в должность по истечении шести лет",body[0]["what"])
        self.assertNotIn("82",self.data["article_closing_material"])

    def test_numeric_models_are_literal(self):
        n=self.data["numeric_models"]
        self.assertEqual(n,exporter.EXPECTED_NUMERIC_MODELS)
        self.assertEqual(n["81"]["ballots_voter_lists_and_signature_sheets_minimum_retention_years"],1)
        self.assertEqual(n["81"]["first_protocols_summary_tables_and_financial_reports_minimum_retention_years"],5)
        self.assertEqual(n["82"]["regular_inauguration_interval_years"],6)
        self.assertEqual(n["82"]["early_or_repeat_election_inauguration_day_after_official_results"],30)
        self.assertEqual(n["84"]["candidate_registration_cancellation_lawsuit_latest_days_before_vote"],8)
        self.assertEqual(n["85"]["non_fund_campaign_spending_invalidation_threshold_percent"],10)
        self.assertEqual(n["88"]["first_election_political_associations_condition_years_after_political_parties_law"],2)

    def test_source_provenance_is_not_overstated(self):
        source=self.data["source"]
        self.assertEqual(source["sha256"],"5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"],"d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["transport_security"],"unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertFalse(self.data["latest_consolidation_context"]["affects_this_batch"])

    def test_all_active_rules_have_lean_declarations(self):
        lean=(ROOT/"RFElectionLaw/PresidentialElection/Articles81_88.lean").read_text(encoding="utf-8")
        for article,unit in self.rows:
            self.assertIn(f"def {exporter.declaration(article,unit)} : Norm",lean,unit["provision_id"])

    def test_export_is_reproducible(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root=Path(temp_dir)
            for relative in (
                "data/presidential_articles81_88_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
                "tools/parse_official_export.py"
            ):
                target=root/relative;target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes((ROOT/relative).read_bytes())
            (root/"RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root/"results").mkdir(parents=True)
            result=exporter.export(root)
            self.assertEqual(result["rule_count"],59)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles81_88.lean",
                "results/presidential-articles81-88-rules.jsonl",
                "results/presidential-articles81-88-rules.csv",
                "results/presidential-articles81-88-summary.json"
            ):
                self.assertEqual((root/relative).read_bytes(),(ROOT/relative).read_bytes(),relative)

    def test_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary=json.loads((ROOT/"results/presidential-articles81-88-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],
                          summary["active_provision_count"],summary["repealed_provision_count"]),(8,59,59,0))
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded",summary["coverage_effect"])


if __name__=="__main__":
    unittest.main()
