from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BATCH_PATH = ROOT / "data/tver_referendum_75_zo_application_articles1_10.json"
BASE_PATH = ROOT / "data/tver_referendum_articles1_10_metadata.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOArticles1_10.lean"


class TverReferendum75ZOArticles1To10ApplicationTests(unittest.TestCase):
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
            row["item"]: row for row in cls.ledger["operations"] if row["item"] <= 6
        }
        cls.mapped_operations = {
            row["item"]: row for row in cls.mapping["operations"] if row["item"] <= 6
        }

    def test_batch_scope_and_evidence_limits_are_explicit(self):
        scope = self.batch["scope"]
        self.assertEqual(scope["articles"], [str(n) for n in range(1, 11)])
        self.assertEqual(scope["applied_instruction_items"], [2, 3, 4, 5, 6])
        self.assertEqual(scope["held_instruction_items"], [1])
        self.assertTrue(scope["derived_layer_only"])
        self.assertFalse(scope["historical_package_modified"])
        self.assertFalse(scope["current_edition_claimed"])
        self.assertFalse(scope["legal_interpretation_claimed"])
        self.assertEqual(scope["repository_coverage_stage"], "locator_pending")
        self.assertFalse(self.batch["base_snapshot"]["authenticated"])
        self.assertFalse(self.batch["base_snapshot"]["consolidated_current_edition_proven"])
        self.assertEqual(
            self.batch["amendment_source"]["viewed_copy_byte_identity_to_archived_pdf"],
            "not_verified",
        )

    def test_six_source_operations_are_present_verbatim_and_ordered(self):
        rows = self.batch["operations"]
        self.assertEqual([row["item"] for row in rows], list(range(1, 7)))
        for row in rows:
            source = self.source_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], "manually_transcribed_from_viewed_page_images")
            expected = "held_source_mismatch" if row["item"] == 1 else "applied_to_derived_revision_layer"
            self.assertEqual(row["application_status"], expected)

    def test_every_revision_is_linked_to_a_verified_provision_or_anchor(self):
        self.assertEqual(self.batch["counts"]["revision_records"], 15)
        self.assertEqual(len(self.batch["revisions"]), 15)
        for revision in self.batch["revisions"]:
            item = revision["operation_item"]
            self.assertIn(item, self.mapped_operations)
            mapping = self.mapped_operations[item]
            self.assertEqual(revision["source_pages"], mapping["source_pages"])
            if revision["status"] == "inserted":
                self.assertEqual(revision["insertion_anchor"], "article-2/paragraph-2")
                self.assertTrue(any(
                    row["provision_id"] == revision["insertion_anchor"]
                    for row in mapping["insertion_anchors"]
                ))
            elif revision["status"] != "source_mismatch":
                target = next(
                    row for row in mapping["target_provisions"]
                    if row["provision_id"] == revision["provision_id"]
                )
                self.assertEqual(revision["locator_roles"], target["roles"])
                self.assertEqual(revision["before_text"], self.base_provisions[revision["provision_id"]]["text"])

    def test_article1_instruction_is_held_without_reconstructing_source_text(self):
        row = next(r for r in self.batch["revisions"] if r["operation_item"] == 1)
        self.assertEqual(row["status"], "source_mismatch")
        self.assertEqual(row["before_text"], self.base_provisions["article-1/body-1"]["text"])
        self.assertIsNone(row["after_text"])
        self.assertNotIn(row["required_old_phrase"], row["before_text"])
        self.assertIn("(далее Федеральный закон)", row["before_text"])
        self.assertIn("(далее - Федеральный закон)", row["required_old_phrase"])

    def test_article2_replacements_repeal_and_new_definition_are_exact(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        for provision_id in (
            "article-2/paragraph-2/definition-16",
            "article-2/paragraph-2/definition-21",
        ):
            row = by_id[provision_id]
            self.assertEqual(row["status"], "replaced")
            self.assertIn("Федеральным законом от 12.06.2002 № 67-ФЗ", row["after_text"])
            self.assertNotIn("настоящим Федеральным законом,", row["after_text"]) if provision_id.endswith("definition-16") else None
        self.assertEqual(by_id["article-2/paragraph-2/definition-20"]["status"], "repealed")
        self.assertIsNone(by_id["article-2/paragraph-2/definition-20"]["after_text"])
        self.assertIn(
            "программно-техническое средство, которое предоставляется участникам референдума",
            by_id["article-2/paragraph-2/definition-17"]["after_text"],
        )
        self.assertIn(
            "с использованием комплекса для электронного голосования;",
            by_id["article-2/paragraph-2/definition-23"]["after_text"],
        )
        self.assertIn(
            "на специальном портале",
            by_id["article-2/paragraph-2/definition-24"]["after_text"],
        )
        inserted = by_id["article-2/paragraph-2/definition-25"]
        self.assertEqual(inserted["status"], "inserted")
        self.assertEqual(inserted["statutory_ordinal_in_amended_act"], 26)
        self.assertIn("электронный бюллетень - бюллетень", inserted["after_text"])

    def test_reference_replacements_cover_articles4_7_8_and9(self):
        expected_ids = {
            3: ["article-4/paragraph-1-1", "article-4/paragraph-5"],
            4: ["article-7/paragraph-2", "article-7/paragraph-7"],
            5: ["article-8/paragraph-1", "article-8/paragraph-4"],
            6: ["article-9/paragraph-1"],
        }
        by_item = {}
        for row in self.batch["revisions"]:
            if row["operation_item"] in expected_ids:
                by_item.setdefault(row["operation_item"], []).append(row)
        for item, ids in expected_ids.items():
            self.assertEqual(
                sorted(row["provision_id"] for row in by_item[item]),
                sorted(ids),
            )
            for row in by_item[item]:
                self.assertIn("№ 67-ФЗ", row["after_text"])
                self.assertEqual(
                    row["after_text"].count(row["matched_phrase"] + " от 12.06.2002 № 67-ФЗ"),
                    row["before_text"].count(row["matched_phrase"]),
                )

    def test_counts_and_lean_registry_match(self):
        self.assertEqual(self.batch["counts"], {
            "selected_operations": 6,
            "applied_operations": 5,
            "held_operations": 1,
            "revision_records": 15,
            "applied_revision_records": 14,
            "replaced": 12,
            "repealed": 1,
            "inserted": 1,
            "source_mismatches": 1,
        })
        for theorem in (
            "tverReferendum75ZOArticles1_10_revision_count",
            "tverReferendum75ZOArticles1_10_applied_revision_count",
            "tverReferendum75ZOArticles1_10_source_mismatch_count",
            "tverReferendum75ZOArticles1_10_applied_operations",
            "tverReferendum75ZOArticles1_10_held_operations",
            "tverReferendum75ZOArticles1_10_not_authenticated",
            "tverReferendum75ZOArticles1_10_not_current_proven",
        ):
            self.assertIn(theorem, self.lean)


if __name__ == "__main__":
    unittest.main()
