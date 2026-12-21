from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BATCH_PATH = ROOT / "data/tver_referendum_75_zo_application_articles51_55_appendices1_2.json"
BASE_PATH = ROOT / "data/tver_referendum_articles51_55_appendices1_2_metadata.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOArticles51_55_Appendices1_2.lean"


class TverReferendum75ZOArticles51To55ApplicationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.batch = json.loads(BATCH_PATH.read_text(encoding="utf-8"))
        cls.base = json.loads(BASE_PATH.read_text(encoding="utf-8"))
        cls.ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        cls.mapping = json.loads(MAP_PATH.read_text(encoding="utf-8"))
        cls.lean = LEAN_PATH.read_text(encoding="utf-8")
        cls.base_provisions = {
            row["provision_id"]: row
            for article in cls.base["articles"]
            for row in article["provisions"]
        }
        cls.source_operations = {
            row["item"]: row for row in cls.ledger["operations"] if 41 <= row["item"] <= 43
        }
        cls.mapped_operations = {
            row["item"]: row for row in cls.mapping["operations"] if 41 <= row["item"] <= 43
        }

    def test_scope_and_currentness_limits_are_explicit(self):
        scope = self.batch["scope"]
        self.assertEqual(scope["articles"], ["51", "52", "53", "54", "55"])
        self.assertEqual(scope["appendices"], ["1", "2"])
        self.assertEqual(scope["applied_instruction_items"], [41, 42, 43])
        self.assertEqual(scope["held_instruction_items"], [])
        self.assertTrue(scope["derived_layer_only"])
        self.assertFalse(scope["historical_package_modified"])
        self.assertFalse(scope["current_edition_claimed"])
        self.assertEqual(scope["repository_coverage_stage"], "locator_pending")
        self.assertFalse(self.batch["base_snapshot"]["authenticated"])
        self.assertFalse(self.batch["base_snapshot"]["consolidated_current_edition_proven"])
        self.assertEqual(self.batch["amendment_source"]["viewed_copy_byte_identity_to_archived_pdf"], "not_verified")

    def test_three_source_operations_are_verbatim_and_ordered(self):
        self.assertEqual([row["item"] for row in self.batch["operations"]], [41, 42, 43])
        for row in self.batch["operations"]:
            source = self.source_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], "manually_transcribed_from_viewed_page_images")
            self.assertEqual(row["application_status"], "applied_to_derived_revision_layer")

    def test_each_revision_matches_exact_source_provision_and_locator(self):
        self.assertEqual(len(self.batch["revisions"]), 3)
        for revision in self.batch["revisions"]:
            mapping = self.mapped_operations[revision["operation_item"]]
            target = next(
                row for row in mapping["target_provisions"]
                if row["provision_id"] == revision["provision_id"]
            )
            base = self.base_provisions[revision["provision_id"]]
            self.assertEqual(revision["locator_roles"], target["roles"])
            self.assertEqual(revision["before_text"], base["text"])
            self.assertEqual(revision["source_pages"], mapping["source_pages"])
            self.assertNotEqual(revision["before_text"], revision["after_text"])

    def test_each_reference_replacement_preserves_its_grammatical_form(self):
        suffix = " от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации»"
        for revision in self.batch["revisions"]:
            form = revision["matched_occurrences"][0]
            self.assertEqual(revision["before_text"].count(form), 1)
            self.assertEqual(revision["after_text"].count(form + suffix), 1)
            self.assertEqual(revision["reference_occurrence_count"], 1)

    def test_appendix_statuses_remain_the_base_snapshot_values(self):
        self.assertEqual(self.batch["appendix_status_snapshot"]["active_appendices"], 1)
        self.assertEqual(self.batch["appendix_status_snapshot"]["repealed_appendices"], 1)
        records = {
            row["appendix_label"]: row["status"]
            for row in self.batch["appendix_status_snapshot"]["records"]
        }
        self.assertEqual(records, {
            appendix["appendix_label"]: appendix["status"]
            for appendix in self.base["appendices"]
        })
        self.assertEqual(records, {
            "Приложение № 1": "repealed",
            "Приложение № 2": "active_or_unspecified",
        })
        for theorem in (
            "tverReferendum75ZOArticles51_55_active_appendix_count",
            "tverReferendum75ZOArticles51_55_repealed_appendix_count",
        ):
            self.assertIn(theorem, self.lean)

    def test_counts_and_lean_registry_match(self):
        self.assertEqual(self.batch["counts"], {
            "selected_operations": 3,
            "applied_operations": 3,
            "held_operations": 0,
            "revision_records": 3,
            "reference_occurrences_replaced": 3,
            "reference_revision_records": 3,
            "full_text_rewrites": 0,
            "partial_text_replacements": 0,
            "inserted_provisions": 0,
            "repealed_provisions": 0,
        })
        for theorem in (
            "tverReferendum75ZOArticles51_55_revision_count",
            "tverReferendum75ZOArticles51_55_reference_occurrence_count",
            "tverReferendum75ZOArticles51_55_applied_operations",
            "tverReferendum75ZOArticles51_55_not_authenticated",
            "tverReferendum75ZOArticles51_55_not_current_proven",
        ):
            self.assertIn(theorem, self.lean)


if __name__ == "__main__":
    unittest.main()
