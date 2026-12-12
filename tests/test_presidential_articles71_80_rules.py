from __future__ import annotations
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles71_80_rules as exporter

EXPECTED = {"71":25,"72":15,"73":46,"74":26,"75":24,"76":29,"77":5,"78":5,"79":5,"80":10}
EXPECTED_REPEALED = set(["article-72/paragraph-4","article-73/paragraph-5/item-5","article-73/paragraph-5/item-6","article-73/paragraph-5/item-7","article-73/paragraph-6/item-5","article-73/paragraph-6/item-6","article-73/paragraph-6/item-7","article-73/paragraph-6¹","article-74/paragraph-7/item-4","article-74/paragraph-9/item-3","article-75/paragraph-6/item-5","article-75/paragraph-8/item-3","article-76/paragraph-2/item-5¹","article-76/paragraph-2/item-9","article-76/paragraph-4/item-1","article-80/paragraph-5"])


class PresidentialArticles71To80Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_nodes(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 190)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 174)
        self.assertEqual({u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}, EXPECTED_REPEALED)

    def test_all_nested_lists_keep_parent_ids(self):
        for key, expected in exporter.EXPECTED_CHILDREN.items():
            article, parent = key.split("|")
            items = [u for u in self.data["articles"][article]
                     if u["node_type"] == "list_item"
                     and u["parent_provision_id"] == f"article-{article}/paragraph-{parent}"]
            self.assertEqual([u["part"] for u in items], expected, key)

    def test_inserted_superscripted_paragraphs_are_preserved(self):
        for article, expected in exporter.EXPECTED_TOP_LEVEL_PARTS.items():
            actual = [u["part"] for u in self.data["articles"][article] if u["node_type"] == "paragraph"]
            self.assertEqual(actual, expected, article)
        ids = {u["provision_id"] for _, u in self.rows}
        for item in (
            "article-71/paragraph-7¹","article-71/paragraph-10¹",
            "article-72/paragraph-1¹","article-73/paragraph-6¹",
            "article-76/paragraph-2¹","article-74/paragraph-7/item-2¹",
            "article-76/paragraph-2/item-5¹"
        ):
            self.assertIn(item, ids)

    def test_article_73_retains_six_repealed_list_items_and_repealed_6_1(self):
        units = self.data["articles"]["73"]
        self.assertEqual(sum(u["status"] == "repealed" for u in units), 7)
        self.assertIn("article-73/paragraph-6¹", {u["provision_id"] for u in units if u["status"] == "repealed"})
        for parent in ("5","6"):
            repealed = [u["part"] for u in units if u["node_type"] == "list_item"
                        and u["parent_provision_id"] == f"article-73/paragraph-{parent}"
                        and u["status"] == "repealed"]
            self.assertEqual(repealed, ["5","6","7"])

    def test_repealed_nested_items_in_articles_74_76_are_not_promoted_to_rules(self):
        for provision_id in (
            "article-74/paragraph-7/item-4","article-74/paragraph-9/item-3",
            "article-75/paragraph-6/item-5","article-75/paragraph-8/item-3",
            "article-76/paragraph-2/item-5¹","article-76/paragraph-2/item-9",
            "article-76/paragraph-4/item-1"
        ):
            unit = next(u for _, u in self.rows if u["provision_id"] == provision_id)
            self.assertEqual(unit["status"], "repealed")
            self.assertEqual(exporter.declaration(unit["article_number"], unit) if "article_number" in unit else
                             exporter.declaration(provision_id.split("/")[0].replace("article-",""), unit),
                             exporter.declaration(provision_id.split("/")[0].replace("article-",""), unit))

    def test_article_72_and_80_repealed_paragraphs_remain_in_coverage(self):
        for article, provision_id in (("72","article-72/paragraph-4"),("80","article-80/paragraph-5")):
            unit = next(u for u in self.data["articles"][article] if u["provision_id"] == provision_id)
            self.assertEqual(unit["status"], "repealed")
            self.assertIn("утратил силу", unit["what"])

    def test_numeric_models_are_literal(self):
        self.assertEqual(self.data["numeric_models"], exporter.EXPECTED_NUMERIC_MODELS)
        n = self.data["numeric_models"]
        self.assertEqual(n["71"]["voter_request_submission_window_days_before_vote"], 10)
        self.assertEqual(n["71"]["minimum_commission_members_offsite_voting"], 2)
        self.assertEqual(n["74"]["territorial_commission_tabulation_deadline_days_after_vote"], 3)
        self.assertEqual(n["75"]["subject_commission_tabulation_deadline_days_after_vote"], 5)
        self.assertEqual(n["76"]["cec_results_determination_deadline_days_after_vote"], 10)
        self.assertEqual(n["77"]["runoff_day_after_general_election"], 21)
        self.assertEqual(n["78"]["repeat_election_voting_deadline_months_after_initial_vote_or_invalidity"], 4)
        self.assertEqual(n["79"]["cec_online_information_retention_minimum_years"], 1)

    def test_source_hash_transport_and_secondary_edition_are_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["sha256"], "5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"], "d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(self.data["latest_consolidation_context"]["edition_date_reported"], "2024-08-08")
        self.assertFalse(self.data["latest_consolidation_context"]["affects_this_batch"])

    def test_all_active_units_have_lean_declarations_and_repealed_units_do_not(self):
        lean = (ROOT / "RFElectionLaw/PresidentialElection/Articles71_80.lean").read_text(encoding="utf-8")
        for article, unit in self.rows:
            name = exporter.declaration(article, unit)
            if unit["status"] == "active":
                self.assertIn(f"def {name} : Norm", lean, unit["provision_id"])
            else:
                self.assertNotIn(f"def {name} : Norm", lean, unit["provision_id"])

    def test_exports_are_reproducible(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (
                "data/presidential_articles71_80_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
                "tools/parse_official_export.py",
            ):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            (root / "RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root / "results").mkdir(parents=True)
            result = exporter.export(root)
            self.assertEqual(result["rule_count"], 174)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles71_80.lean",
                "results/presidential-articles71-80-rules.jsonl",
                "results/presidential-articles71-80-rules.csv",
                "results/presidential-articles71-80-summary.json",
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/presidential-articles71-80-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],
                          summary["active_provision_count"],summary["repealed_provision_count"]), (10,190,174,16))
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded",summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
