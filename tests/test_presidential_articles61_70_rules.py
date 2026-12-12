from __future__ import annotations
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles61_70_rules as exporter

EXPECTED = {"61":8,"62":20,"63":13,"64":19,"65":1,"66":22,"67":34,"68":1,"69":18,"70":14,"68.1":8}
EXPECTED_REPEALED = set(["article-62/paragraph-2/item-2","article-62/paragraph-10","article-62/paragraph-11","article-62/paragraph-12","article-63/paragraph-3","article-63/paragraph-4","article-63/paragraph-5","article-63/paragraph-6","article-63/paragraph-7","article-63/paragraph-8","article-63/paragraph-9","article-63/paragraph-10","article-63/paragraph-11","article-63/paragraph-12","article-64/paragraph-2/item-1","article-64/paragraph-5","article-64/paragraph-6","article-66/paragraph-3/item-4","article-66/paragraph-3/item-7","article-66/paragraph-5","article-67/paragraph-4/item-7","article-68/body"])


class PresidentialArticles61To70Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_nodes(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 158)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 136)
        self.assertEqual({u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}, EXPECTED_REPEALED)

    def test_article_68_whole_repeal_is_not_dropped(self):
        units = self.data["articles"]["68"]
        self.assertEqual(len(units), 1)
        self.assertEqual(units[0]["provision_id"], "article-68/body")
        self.assertEqual(units[0]["status"], "repealed")
        self.assertIn("Статья утратила силу", units[0]["what"])

    def test_inserted_article_68_1_keeps_source_number_and_canonical_key(self):
        self.assertEqual(self.data["article_source_numbers"]["68.1"], "68¹")
        units = self.data["articles"]["68.1"]
        self.assertEqual(len(units), 8)
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], ["1","2","3","4","5","6"])
        self.assertEqual([u["part"] for u in units if u["node_type"] == "list_item"], ["1","2"])
        self.assertTrue(all(u["parent_provision_id"] == "article-68.1/paragraph-3" for u in units if u["node_type"] == "list_item"))

    def test_nested_lists_preserve_parent_ids(self):
        for key, expected in exporter.EXPECTED_CHILDREN.items():
            article, parent = key.split("|")
            children = [u for u in self.data["articles"][article]
                        if u["node_type"] == "list_item"
                        and u["parent_provision_id"] == f"article-{article}/paragraph-{parent}"]
            self.assertEqual([u["part"] for u in children], expected, key)

    def test_inserted_superscripted_paragraph_numbers_are_preserved(self):
        for article, expected in exporter.EXPECTED_TOP_LEVEL_PARTS.items():
            actual = [u["part"] for u in self.data["articles"][article] if u["node_type"] == "paragraph"]
            self.assertEqual(actual, expected, article)
        ids = {u["provision_id"] for _, u in self.rows}
        for item in (
            "article-63/paragraph-3¹", "article-64/paragraph-3¹", "article-64/paragraph-4¹",
            "article-66/paragraph-9¹", "article-67/paragraph-2¹", "article-67/paragraph-4¹",
            "article-67/paragraph-5¹", "article-67/paragraph-6¹",
            "article-69/paragraph-1¹", "article-70/paragraph-2¹",
        ):
            self.assertIn(item, ids)

    def test_article_65_unnumbered_body_is_preserved(self):
        units = self.data["articles"]["65"]
        self.assertEqual(len(units), 1)
        self.assertEqual(units[0]["node_type"], "article_body")
        self.assertEqual(units[0]["status"], "active")

    def test_numeric_models_are_literal(self):
        self.assertEqual(self.data["numeric_models"], exporter.EXPECTED_NUMERIC_MODELS)
        n = self.data["numeric_models"]
        self.assertEqual(n["61"]["bank_transfer_maximum_working_days"], 3)
        self.assertEqual(n["62"]["published_expense_transaction_threshold_rubles"], 100000)
        self.assertEqual(n["63"]["remaining_funds_transfer_deadline_days_after_vote"], 60)
        self.assertEqual(n["64"]["territorial_commission_budget_report_deadline_days_after_vote"], 20)
        self.assertEqual(n["67"]["precinct_ballot_minimum_quantity_percent_of_voter_list"], 70)
        self.assertEqual(n["68.1"]["maximum_consecutive_voting_days"], 3)
        self.assertEqual(n["69"]["voting_start_hour_local"], 8)
        self.assertEqual(n["70"]["general_early_voting_minimum_days_before_vote"], 10)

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
        lean = (ROOT / "RFElectionLaw/PresidentialElection/Articles61_70.lean").read_text(encoding="utf-8")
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
                "data/presidential_articles61_70_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
            ):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            (root / "RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root / "results").mkdir(parents=True)
            result = exporter.export(root)
            self.assertEqual(result["rule_count"], 136)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles61_70.lean",
                "results/presidential-articles61-70-rules.jsonl",
                "results/presidential-articles61-70-rules.csv",
                "results/presidential-articles61-70-summary.json",
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/presidential-articles61-70-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                          summary["active_provision_count"], summary["repealed_provision_count"]), (11,158,136,22))
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
