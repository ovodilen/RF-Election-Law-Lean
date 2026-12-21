from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOApplicationAudit.lean"
PACKAGE_PATHS = [
    ROOT / "data/tver_referendum_articles1_10_metadata.json",
    ROOT / "data/tver_referendum_articles11_20_metadata.json",
    ROOT / "data/tver_referendum_articles21_30_metadata.json",
    ROOT / "data/tver_referendum_articles31_40_metadata.json",
    ROOT / "data/tver_referendum_articles41_50_metadata.json",
    ROOT / "data/tver_referendum_articles51_55_appendices1_2_metadata.json",
]


class TverReferendum75ZOApplicationAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        cls.lean = LEAN_PATH.read_text(encoding="utf-8")
        cls.provisions = {}
        for path in PACKAGE_PATHS:
            package = json.loads(path.read_text(encoding="utf-8"))
            for article in package["articles"]:
                cls.provisions[article["article_label"]] = {
                    (row.get("provision_id") or row.get("id")): row
                    for row in article["provisions"]
                }

    def test_all_43_operations_have_provision_locators(self):
        rows = self.audit["operations"]
        self.assertEqual(len(rows), 43)
        self.assertEqual([row["item"] for row in rows], list(range(1, 44)))
        self.assertEqual([row["item"] for row in rows], [row["item"] for row in self.ledger["operations"]])
        for row, source_row in zip(rows, self.ledger["operations"], strict=True):
            self.assertEqual(row["article_label"], source_row["article_label"])
            self.assertEqual(row["source_pages"], source_row["source_pages"])
            self.assertEqual(row["actions"], source_row["actions"])
            self.assertEqual(row["application_status"], "not_applied_to_pre_75_zo_snapshot")
            self.assertEqual(row["mapping_status"], "provision_locators_verified")
            self.assertTrue(row["target_provisions"])

    def test_target_provision_ids_and_source_excerpt_prefixes_match_packages(self):
        target_links = 0
        anchor_links = 0
        reference_links = 0
        for row in self.audit["operations"]:
            article = self.provisions[row["article_label"]]
            target_ids = [target["provision_id"] for target in row["target_provisions"]]
            self.assertEqual(len(target_ids), len(set(target_ids)))
            for target in row["target_provisions"]:
                provision_id = target["provision_id"]
                self.assertIn(provision_id, article, f'item {row["item"]}: {provision_id}')
                source_text = article[provision_id]["text"]
                self.assertTrue(source_text.startswith(target["source_excerpt_prefix"]))
                self.assertTrue(target["roles"])
                if "reference_replacement" in target["roles"]:
                    self.assertRegex(source_text, r"[Фф]едеральн[а-яА-ЯёЁ]*")
                    reference_links += 1
                target_links += 1
            anchor_ids = [anchor["provision_id"] for anchor in row["insertion_anchors"]]
            self.assertEqual(len(anchor_ids), len(set(anchor_ids)))
            for anchor in row["insertion_anchors"]:
                self.assertIn(anchor["provision_id"], article)
                source_text = article[anchor["provision_id"]]["text"]
                self.assertTrue(source_text.startswith(anchor["source_excerpt_prefix"]))
                anchor_links += 1
        self.assertEqual(target_links, self.audit["counts"]["target_provision_links"])
        self.assertEqual(anchor_links, self.audit["counts"]["insertion_anchor_links"])
        self.assertEqual(reference_links, self.audit["counts"]["reference_replacement_links"])

    def test_mapping_is_not_misrepresented_as_application_or_current_law(self):
        self.assertEqual(self.audit["audit_scope"]["type"], "provision_locator_mapping")
        self.assertTrue(self.audit["audit_scope"]["not_an_application"])
        self.assertTrue(self.audit["audit_scope"]["not_a_current_law_conclusion"])
        self.assertEqual(self.audit["base_act"]["snapshot_amendment_notes_through"], "2023-12-25")
        self.assertFalse(self.audit["base_act"]["snapshot_authenticated"])
        self.assertFalse(self.audit["base_act"]["consolidated_current_text_proven"])
        self.assertEqual(self.audit["audit_scope"]["coverage_stage"], "locator_pending")

    def test_lean_application_map_matches_43_items_and_mapping_counts(self):
        self.assertIn("amendment75ZOApplicationCount_exact", self.lean)
        self.assertIn("amendment75ZOApplicationsItemNumbers_exact", self.lean)
        self.assertIn("amendment75ZOApplicationsMapped_true", self.lean)
        self.assertIn("amendment75ZOApplicationsNotApplied_true", self.lean)
        self.assertIn(f'amendment75ZOTargetProvisionLinkCount_exact', self.lean)
        self.assertIn(f'amendment75ZOInsertionAnchorLinkCount_exact', self.lean)
        lean_rows = [line for line in self.lean.splitlines() if "item := " in line and "articleLabel := " in line]
        self.assertEqual(len(lean_rows), 43)


if __name__ == "__main__":
    unittest.main()
