from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MASTER_PATH = ROOT / "data/tver_referendum_75_zo_application_master_register.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
BATCH_PATHS = (
    ROOT / "data/tver_referendum_75_zo_application_articles1_10.json",
    ROOT / "data/tver_referendum_75_zo_application_articles11_20.json",
    ROOT / "data/tver_referendum_75_zo_application_articles21_30.json",
    ROOT / "data/tver_referendum_75_zo_application_articles31_40.json",
    ROOT / "data/tver_referendum_75_zo_application_articles41_50.json",
    ROOT / "data/tver_referendum_75_zo_application_articles51_55_appendices1_2.json",
)
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOMasterApplicationRegister.lean"


def reference_count(revision):
    if isinstance(revision.get("reference_occurrence_count"), int):
        return revision["reference_occurrence_count"]
    if revision.get("status") == "replaced_references" and isinstance(revision.get("occurrence_count"), int):
        return revision["occurrence_count"]
    if revision.get("matched_phrase"):
        return revision["before_text"].count(revision["matched_phrase"])
    return 0


class TverReferendum75ZOMasterApplicationRegisterTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.master = json.loads(MASTER_PATH.read_text(encoding="utf-8"))
        cls.ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        cls.mapping = json.loads(MAP_PATH.read_text(encoding="utf-8"))
        cls.batches = [json.loads(path.read_text(encoding="utf-8")) for path in BATCH_PATHS]
        cls.lean = LEAN_PATH.read_text(encoding="utf-8")
        cls.source_operations = {row["item"]: row for row in cls.ledger["operations"]}
        cls.mapped_operations = {row["item"]: row for row in cls.mapping["operations"]}
        cls.batch_operations = {
            row["item"]: row
            for batch in cls.batches
            for row in batch["operations"]
        }
        cls.revisions = [
            revision for batch in cls.batches for revision in batch["revisions"]
        ]

    def test_all_43_operations_are_accounted_once_and_in_order(self):
        rows = self.master["operations"]
        self.assertEqual([row["item"] for row in rows], list(range(1, 44)))
        self.assertEqual(len({row["item"] for row in rows}), 43)
        self.assertTrue(self.master["scope"]["complete_operation_list_covered"])
        self.assertEqual(self.master["scope"]["missing_operation_items"], [])
        self.assertEqual(self.master["scope"]["duplicate_operation_items"], [])

    def test_each_operation_matches_the_source_ledger_and_one_batch(self):
        self.assertEqual(len(self.master["operations"]), 43)
        for row in self.master["operations"]:
            source = self.source_operations[row["item"]]
            batch_operation = self.batch_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], source["verbatim_transcription_status"])
            self.assertEqual(row["application_status"], batch_operation["application_status"])
            self.assertIn(row["item"], [
                operation["item"]
                for operation in next(
                    batch for batch in self.batches if batch["batch_id"] == row["batch_id"]
                )["operations"]
            ])
            self.assertIn(row["item"], [r["item"] for r in self.mapping["operations"]])

    def test_revision_counts_and_reference_counts_reconcile_to_batch_files(self):
        rows = self.master["operations"]
        for row in rows:
            revisions = [
                revision for revision in self.revisions
                if revision["operation_item"] == row["item"]
            ]
            self.assertEqual(row["revision_records"], len(revisions))
            self.assertEqual(
                row["reference_occurrences_replaced"],
                sum(reference_count(revision) for revision in revisions),
            )
            self.assertEqual(
                set(row["provision_ids"]),
                {revision["provision_id"] for revision in revisions},
            )
        self.assertEqual(sum(row["revision_records"] for row in rows), 131)
        self.assertEqual(sum(row["reference_occurrences_replaced"] for row in rows), 109)

    def test_application_status_totals_and_exact_unresolved_mismatches(self):
        rows = self.master["operations"]
        self.assertEqual(sum(row["application_status"] == "applied_to_derived_revision_layer" for row in rows), 41)
        self.assertEqual(sum(row["application_status"] == "partially_applied_source_mismatch" for row in rows), 1)
        self.assertEqual(sum(row["application_status"] == "held_source_mismatch" for row in rows), 1)
        self.assertEqual(
            [row["item"] for row in rows if row["application_status"] == "held_source_mismatch"],
            [1],
        )
        self.assertEqual(
            [row["item"] for row in rows if row["application_status"] == "partially_applied_source_mismatch"],
            [32],
        )
        mismatches = self.master["unresolved_source_mismatches"]
        self.assertEqual([row["operation_item"] for row in mismatches], [1, 32])
        self.assertEqual(mismatches[0]["provision_id"], "article-1/body-1")
        self.assertIn("(далее - Федеральный закон)", mismatches[0]["required_source_phrase"])
        self.assertIn("(далее Федеральный закон)", mismatches[0]["observed_difference"])
        self.assertEqual(mismatches[1]["provision_id"], "article-40/paragraph-9")
        self.assertEqual(mismatches[1]["required_source_phrase"], "Федерального закона")
        self.assertEqual(mismatches[1]["observed_source_phrase"], "Федеральным законом")

    def test_external_corroboration_is_recorded_without_clearing_source_mismatch(self):
        mismatches = self.master["unresolved_source_mismatches"]
        self.assertEqual([row["operation_item"] for row in mismatches], [1, 32])
        for row in mismatches:
            self.assertTrue(row["secondary_corroboration"]["held_status_retained"])
            self.assertEqual(
                row["secondary_corroboration"]["audit_path"],
                "data/tver_referendum_26_zo_external_corroboration_audit.json",
            )
        self.assertEqual(self.master["scope"]["repository_coverage_stage"], "locator_pending")


    def test_source_mismatch_rows_include_secondary_page_checks_without_promoting_status(self):
        rows = self.master["operations"]
        self.assertEqual(
            next(row for row in rows if row["item"] == 1)["application_status"],
            "held_source_mismatch",
        )
        self.assertEqual(
            next(row for row in rows if row["item"] == 32)["application_status"],
            "partially_applied_source_mismatch",
        )
        mismatches = self.master["unresolved_source_mismatches"]
        self.assertEqual(mismatches[0]["secondary_source_corroboration"]["pdf_page_number"], 1)
        self.assertIn("(далее - Федеральный закон)", mismatches[0]["secondary_source_corroboration"]["visually_observed_quote"])
        self.assertEqual(mismatches[1]["secondary_source_corroboration"]["pdf_page_number"], 55)
        self.assertEqual(
            mismatches[1]["secondary_source_corroboration"]["observed_source_phrase"],
            "Федеральным законом",
        )
        for mismatch in mismatches:
            self.assertIn("does not authenticate", mismatch["secondary_source_corroboration"]["evidentiary_limit"])

    def test_batch_summary_matches_six_application_packages(self):
        self.assertEqual(len(self.master["batches"]), 6)
        for summary, batch in zip(self.master["batches"], self.batches):
            self.assertEqual(summary["batch_id"], batch["batch_id"])
            self.assertEqual(summary["operation_items"], [row["item"] for row in batch["operations"]])
            self.assertEqual(summary["revision_records"], batch["counts"]["revision_records"])
            self.assertEqual(summary["coverage_stage"], "locator_pending")
        self.assertEqual(sum(row["operation_count"] for row in self.master["batches"]), 43)

    def test_scope_and_currentness_are_not_overclaimed(self):
        scope = self.master["scope"]
        self.assertTrue(scope["derived_layers_only"])
        self.assertFalse(scope["historical_article_snapshots_modified"])
        self.assertFalse(scope["current_edition_claimed"])
        self.assertFalse(scope["legal_interpretation_claimed"])
        self.assertEqual(scope["repository_coverage_stage"], "locator_pending")
        self.assertFalse(self.master["base_snapshot"]["authenticated"])
        self.assertFalse(self.master["base_snapshot"]["consolidated_current_edition_proven"])
        self.assertFalse(self.master["amendment_source"]["tls_authenticated"])
        self.assertEqual(
            self.master["amendment_source"]["viewed_copy_byte_identity_to_archived_pdf"],
            "not_verified",
        )

    def test_lean_master_register_proves_the_reconciled_totals(self):
        self.assertEqual(len(self.master["operations"]), 43)
        for theorem in (
            "tverReferendum75ZOMaster_operation_count",
            "tverReferendum75ZOMaster_operation_items",
            "tverReferendum75ZOMaster_fully_applied_count",
            "tverReferendum75ZOMaster_partially_applied_count",
            "tverReferendum75ZOMaster_held_count",
            "tverReferendum75ZOMaster_revision_record_count",
            "tverReferendum75ZOMaster_reference_occurrence_count",
            "tverReferendum75ZOMaster_source_mismatch_count",
            "tverReferendum75ZOMaster_secondary_source_page_check_count",
            "tverReferendum75ZOMaster_not_authenticated",
            "tverReferendum75ZOMaster_not_current_proven",
        ):
            self.assertIn(f"theorem {theorem}", self.lean)


if __name__ == "__main__":
    unittest.main()
