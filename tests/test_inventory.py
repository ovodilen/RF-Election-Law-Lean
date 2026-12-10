import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INVENTORY = ROOT / "data" / "inventory.json"
WATCHLIST = ROOT / "data" / "legislative_watchlist.json"
VALIDATOR = ROOT / "tools" / "validate_inventory.py"


class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.document = json.loads(INVENTORY.read_text(encoding="utf-8"))
        self.watchlist = json.loads(WATCHLIST.read_text(encoding="utf-8"))
        self.acts = {act["id"]: act for act in self.document["acts"]}

    def test_inventory_is_explicitly_incomplete(self):
        self.assertIs(self.document["inventory_is_complete"], False)

    def test_record_ids_are_unique(self):
        ids = [act["id"] for act in self.document["acts"]]
        self.assertEqual(len(ids), len(set(ids)))

    def test_both_jurisdictions_are_present(self):
        jurisdictions = {act["jurisdiction"] for act in self.document["acts"]}
        self.assertEqual(jurisdictions, {"federal", "tver"})

    def test_regional_and_local_referendum_laws_are_distinct(self):
        regional = self.acts["tver-referendum-law-26-zo-2007"]
        local = self.acts["tver-local-referendum-law-1994"]
        self.assertIn("референдуме Тверской области", regional["title"])
        self.assertIn("местных референдумах", local["title"])

    def test_new_municipal_transition_acts_are_present(self):
        self.assertIn("fz-33-2025", self.acts)
        self.assertIn("fz-85-2026", self.acts)
        self.assertIn("fz-131-2003", self.acts)

    def test_transition_rule_keeps_131fz_articles_applicable_until_2028(self):
        rule = next(
            item for item in self.document["temporal_rules"]
            if item["id"] == "local-government-transition-33fz-131fz"
        )
        self.assertEqual(rule["transition_until"], "2028-01-01")
        self.assertIn("14–18", rule["rule"])
        f85 = self.acts["fz-85-2026"]
        self.assertNotIn("effective_from", f85)
        self.assertEqual(f85["effective_provisions"][0]["effective_from"], "2026-04-09")
        self.assertEqual(f85["effective_provisions"][1]["effective_from"], "2028-01-01")

    def test_charter_adoption_and_effective_dates_are_distinct(self):
        charter = self.acts["tver-charter-1996"]
        self.assertEqual(charter["adopted_on"], "1996-11-05")
        self.assertEqual(charter["effective_from"], "1998-12-04")

    def test_unenacted_bill_is_not_in_act_inventory(self):
        bill = self.watchlist["bills"][0]
        self.assertNotIn(bill["id"], self.acts)
        self.assertEqual(
            bill["status"],
            "committee_recommended_for_adoption_in_two_readings",
        )

    def test_scope_is_derived_from_article_11(self):
        rules = {rule["id"]: rule for rule in self.document["legal_scope_rules"]}
        self.assertIn("federal_constitutional_law", rules["fz-67-2002-art-11-referenda"]["source_classes"])
        self.assertNotIn("federal_constitutional_law", rules["fz-67-2002-art-11-elections"]["source_classes"])

    def test_validator_accepts_repository_inventory(self):
        result = subprocess.run(
            [sys.executable, str(VALIDATOR)],
            cwd=ROOT,
            check=False,
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
