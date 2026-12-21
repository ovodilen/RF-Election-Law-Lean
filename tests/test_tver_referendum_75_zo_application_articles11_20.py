from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BATCH_PATH = ROOT / "data/tver_referendum_75_zo_application_articles11_20.json"
BASE_PATH = ROOT / "data/tver_referendum_articles11_20_metadata.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOArticles11_20.lean"


class TverReferendum75ZOArticles11To20ApplicationTests(unittest.TestCase):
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
            row["item"]: row for row in cls.ledger["operations"] if 7 <= row["item"] <= 15
        }
        cls.mapped_operations = {
            row["item"]: row for row in cls.mapping["operations"] if 7 <= row["item"] <= 15
        }

    def test_batch_scope_provenance_and_coverage_limits(self):
        scope = self.batch["scope"]
        self.assertEqual(scope["articles"], ["11", "12", "13", "14", "14¹", "15", "16", "17", "18", "19", "20"])
        self.assertEqual(scope["applied_instruction_items"], list(range(7, 17)))
        self.assertEqual(scope["held_instruction_items"], [])
        self.assertTrue(scope["derived_layer_only"])
        self.assertFalse(scope["historical_package_modified"])
        self.assertFalse(scope["current_edition_claimed"])
        self.assertFalse(scope["legal_interpretation_claimed"])
        self.assertEqual(scope["repository_coverage_stage"], "locator_pending")
        self.assertFalse(self.batch["base_snapshot"]["authenticated"])
        self.assertFalse(self.batch["base_snapshot"]["consolidated_current_edition_proven"])
        self.assertEqual(self.batch["amendment_source"]["viewed_copy_byte_identity_to_archived_pdf"], "not_verified")

    def test_nine_source_operations_are_verbatim_and_ordered(self):
        self.assertEqual([row["item"] for row in self.batch["operations"]], list(range(7, 17)))
        for row in self.batch["operations"]:
            source = self.source_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], "manually_transcribed_from_viewed_page_images")
            self.assertEqual(row["application_status"], "applied_to_derived_revision_layer")

    def test_every_revision_is_linked_to_a_verified_mapping_target(self):
        self.assertEqual(len(self.batch["revisions"]), 36)
        for revision in self.batch["revisions"]:
            item = revision["operation_item"]
            mapping = self.mapped_operations[item]
            if revision["status"] == "inserted_text":
                anchor = revision["insertion_anchor"]
                self.assertIsNone(revision["before_text"])
                self.assertNotIn(revision["provision_id"], self.base_provisions)
                self.assertTrue(any(row["provision_id"] == anchor for row in mapping["insertion_anchors"]))
                self.assertEqual(revision["locator_roles"], ["insertion_anchor"])
                self.assertEqual(revision["article_label"], "20")
            else:
                target = next(
                    row for row in mapping["target_provisions"]
                    if row["provision_id"] == revision["provision_id"]
                )
                base = self.base_provisions[revision["provision_id"]]
                self.assertEqual(revision["source_pages"], mapping["source_pages"])
                self.assertEqual(revision["locator_roles"], target["roles"])
                self.assertEqual(revision["before_text"], base["text"])
                self.assertNotEqual(revision["before_text"], revision["after_text"])

    def test_reference_replacements_preserve_grammatical_case_and_exact_counts(self):
        for revision in self.batch["revisions"]:
            if revision["status"] != "replaced_references":
                continue
            before, after = revision["before_text"], revision["after_text"]
            full_suffix = " от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации»"
            self.assertEqual(after.count(full_suffix), revision["occurrence_count"])
            for old_form in set(revision["matched_occurrences"]):
                self.assertEqual(after.count(old_form + " от 12.06.2002 № 67-ФЗ"), before.count(old_form))
            self.assertEqual(revision["occurrence_count"], len(revision["matched_occurrences"]))

    def test_article11_plural_reference_is_not_changed(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-11/paragraph-11")
        self.assertEqual(row["before_text"].count("федеральных законов"), 1)
        self.assertEqual(row["after_text"].count("федеральных законов"), 1)
        self.assertEqual(row["plural_references_left_unchanged"], 1)

    def test_article14_capitalization_and_article14_1_distinct_law_are_preserved(self):
        lower = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-14/paragraph-7/subitem-б")
        self.assertTrue(lower["lowercase_initial_preserved"])
        self.assertIn("федеральным законом от 12.06.2002 № 67-ФЗ", lower["after_text"])
        self.assertNotIn("Федеральным законом от 12.06.2002 № 67-ФЗ", lower["after_text"])
        art14_1 = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-14-1/body-1")
        self.assertEqual(art14_1["occurrence_count"], 2)
        self.assertIn("Федеральным законом от 21.12.1994 № 68-ФЗ", art14_1["after_text"])
        self.assertEqual(art14_1["after_text"].count("Федеральным законом от 21.12.1994 № 68-ФЗ"), 1)

    def test_article17_part5_text_substitution_is_exact(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-17/paragraph-5")
        self.assertEqual(row["status"], "replaced_text")
        self.assertIn("для составления списков участников референдума формируются с использованием государственной системы регистрации (учета) избирателей, участников референдума", row["after_text"])
        self.assertNotIn("формирует и уточняет глава местной администрации муниципального района, городского округа, муниципального округа", row["after_text"])
        self.assertIn("Сведения об участниках референдума - военнослужащих", row["after_text"])

    def test_article20_parts10_and11_are_inserted_with_distinct_law168_reference(self):
        inserted = {
            row["statutory_number"]: row
            for row in self.batch["revisions"]
            if row["operation_item"] == 16 and row["status"] == "inserted_text"
        }
        self.assertEqual(set(inserted), {"10", "11"})
        part10 = inserted["10"]
        part11 = inserted["11"]
        self.assertEqual(part10["insertion_anchor"], "article-20/paragraph-9")
        self.assertEqual(part11["insertion_anchor"], "article-20/paragraph-9")
        self.assertIn("Федеральным законом от 12.06.2002 № 67-ФЗ", part10["after_text"])
        self.assertIn("Федеральным законом от 08.06.2020 № 168-ФЗ", part11["after_text"])
        self.assertNotIn("№ 67-ФЗ", part11["after_text"])
        self.assertNotIn("article-20/paragraph-10", self.base_provisions)
        self.assertNotIn("article-20/paragraph-11", self.base_provisions)

    def test_lean_registry_counts_and_operation_order(self):
        self.assertEqual(self.batch["counts"], {
            "selected_operations": 10,
            "applied_operations": 10,
            "held_operations": 0,
            "revision_records": 36,
            "reference_occurrences_replaced": 41,
            "full_text_rewrites": 1,
            "inserted_provisions": 2,
            "provisions_revised": 36,
        })
        for theorem in (
            "tverReferendum75ZOArticles11_20_revision_count",
            "tverReferendum75ZOArticles11_20_reference_occurrence_count",
            "tverReferendum75ZOArticles11_20_text_rewrite_count",
            "tverReferendum75ZOArticles11_20_inserted_provision_count",
            "tverReferendum75ZOArticles11_20_applied_operations",
            "tverReferendum75ZOArticles11_20_not_authenticated",
            "tverReferendum75ZOArticles11_20_not_current_proven",
        ):
            self.assertIn(theorem, self.lean)


if __name__ == "__main__":
    unittest.main()
