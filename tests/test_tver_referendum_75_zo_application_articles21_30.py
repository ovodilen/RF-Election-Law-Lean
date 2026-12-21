from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BATCH_PATH = ROOT / "data/tver_referendum_75_zo_application_articles21_30.json"
BASE_PATH = ROOT / "data/tver_referendum_articles21_30_metadata.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOArticles21_30.lean"


class TverReferendum75ZOArticles21To30ApplicationTests(unittest.TestCase):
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
            row["item"]: row for row in cls.ledger["operations"] if 17 <= row["item"] <= 24
        }
        cls.mapped_operations = {
            row["item"]: row for row in cls.mapping["operations"] if 17 <= row["item"] <= 24
        }

    def test_batch_scope_provenance_and_coverage_limits(self):
        scope = self.batch["scope"]
        self.assertEqual(scope["articles"], [str(n) for n in range(21, 31)])
        self.assertEqual(scope["applied_instruction_items"], list(range(17, 25)))
        self.assertEqual(scope["held_instruction_items"], [])
        self.assertTrue(scope["derived_layer_only"])
        self.assertFalse(scope["historical_package_modified"])
        self.assertFalse(scope["current_edition_claimed"])
        self.assertFalse(scope["legal_interpretation_claimed"])
        self.assertEqual(scope["repository_coverage_stage"], "locator_pending")
        self.assertFalse(self.batch["base_snapshot"]["authenticated"])
        self.assertFalse(self.batch["base_snapshot"]["consolidated_current_edition_proven"])
        self.assertEqual(self.batch["amendment_source"]["viewed_copy_byte_identity_to_archived_pdf"], "not_verified")

    def test_eight_source_operations_are_verbatim_and_ordered(self):
        self.assertEqual([row["item"] for row in self.batch["operations"]], list(range(17, 25)))
        for row in self.batch["operations"]:
            source = self.source_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], "manually_transcribed_from_viewed_page_images")
            self.assertEqual(row["application_status"], "applied_to_derived_revision_layer")

    def test_each_revision_is_linked_to_a_verified_provision_or_structured_child(self):
        self.assertEqual(len(self.batch["revisions"]), 24)
        for revision in self.batch["revisions"]:
            item = revision["operation_item"]
            mapping = self.mapped_operations[item]
            if revision.get("supplemental_locator"):
                extra = revision["supplemental_locator"]
                base = self.base_provisions[revision["provision_id"]]
                self.assertEqual(base["parent_id"], extra["parent_provision_id"])
                self.assertEqual(revision["locator_parent_id"], base["parent_id"])
                parent_target = next(
                    row for row in mapping["target_provisions"]
                    if row["provision_id"] == base["parent_id"]
                )
                self.assertEqual(revision["locator_roles"], parent_target["roles"])
                self.assertTrue(base["text"].startswith(extra["child_source_excerpt_prefix"]))
            else:
                target = next(
                    row for row in mapping["target_provisions"]
                    if row["provision_id"] == revision["provision_id"]
                )
                base = self.base_provisions[revision["provision_id"]]
                self.assertEqual(revision["locator_roles"], target["roles"])
                self.assertEqual(revision["before_text"], base["text"])
            self.assertEqual(revision["source_pages"], mapping["source_pages"])

    def test_reference_replacements_have_exact_occurrence_counts(self):
        title = " от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации»"
        for revision in self.batch["revisions"]:
            matched = revision["matched_occurrences"]
            if not matched:
                continue
            before, after = revision["before_text"], revision["after_text"]
            for form in set(matched):
                self.assertEqual(before.count(form), matched.count(form))
                self.assertEqual(after.count(form + title), matched.count(form))
            self.assertEqual(revision["reference_occurrence_count"], len(matched))

    def test_article22_part2_1_preserves_distinct_20_fz_citation(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-22/paragraph-2-1")
        self.assertIn("в соответствии с Федеральным законом от 12.06.2002 № 67-ФЗ", row["after_text"])
        self.assertIn("Федеральным законом от 10.01.2003 № 20-ФЗ", row["after_text"])
        self.assertEqual(row["after_text"].count("Федеральным законом от 10.01.2003 № 20-ФЗ"), 1)

    def test_article22_part4_child_block_has_both_observer_restriction_additions(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-22/paragraph-4/block-1")
        text = row["after_text"]
        self.assertIn("выборные должностные лица, сенаторы Российской Федерации, депутаты", text)
        self.assertIn("члены комиссий референдума с правом решающего голоса, лица, включенные в реестр иностранных агентов", text)
        self.assertIn("организации, за исключением членов комиссий референдума", text)
        self.assertIn("Федерального закона от 12.06.2002 № 67-ФЗ", text)
        self.assertEqual(row["insertion_phrase_count"], 2)
        self.assertEqual(row["locator_parent_id"], "article-22/paragraph-4")

    def test_article22_part14_lowercase_reference_remains_unchanged(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-22/paragraph-14")
        self.assertIn("Федеральным законом от 12.06.2002 № 67-ФЗ", row["after_text"])
        self.assertEqual(row["after_text"].count("федеральным законом"), 1)

    def test_article26_part6_replaces_only_the_nominative_phrase(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-26/paragraph-6")
        self.assertIn("соответствующий исполнительный орган Тверской области", row["after_text"])
        self.assertIn("территориальный орган федерального органа исполнительной власти", row["after_text"])
        self.assertNotIn("соответствующий орган исполнительной власти Тверской области", row["after_text"])

    def test_article22_removals_rewrite_repeal_and_timing_change(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        for provision_id in ("article-22/paragraph-3", "article-22/paragraph-6"):
            self.assertNotIn(", иностранные (международные) наблюдатели", by_id[provision_id]["after_text"])
        self.assertIn("представляет на бумажном носителе и в машиночитаемом виде", by_id["article-22/paragraph-7-1"]["after_text"])
        self.assertIn("паспорт", by_id["article-22/paragraph-7-1"]["after_text"])
        self.assertEqual(by_id["article-22/paragraph-11-2"]["after_text"].count("семь дней"), 1)
        self.assertEqual(by_id["article-22/paragraph-13"]["status"], "repealed")
        self.assertIsNone(by_id["article-22/paragraph-13"]["after_text"])

    def test_article25_timing_and_article27_wording_changes_are_exact(self):
        art25 = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-25/paragraph-3")
        self.assertIn("и до момента окончания голосования на территории округа референдума в день голосования", art25["after_text"])
        self.assertNotIn(", а также в день голосования", art25["after_text"])
        art27 = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-27/paragraph-5")
        self.assertIn("а также использовать изображения", art27["after_text"])
        self.assertNotIn("в том числе использовать изображения", art27["after_text"])

    def test_counts_and_lean_registry_match(self):
        self.assertEqual(self.batch["counts"], {
            "selected_operations": 8,
            "applied_operations": 8,
            "held_operations": 0,
            "revision_records": 24,
            "reference_occurrences_replaced": 18,
            "removed_phrases": 2,
            "inserted_phrases": 2,
            "repealed_provisions": 1,
            "full_text_rewrites": 1,
            "partial_text_replacements": 4,
            "reference_revision_records": 15,
            "replaced_text_records": 6,
            "removed_text_records": 2,
            "repealed_records": 1,
        })
        for theorem in (
            "tverReferendum75ZOArticles21_30_revision_count",
            "tverReferendum75ZOArticles21_30_reference_occurrence_count",
            "tverReferendum75ZOArticles21_30_removed_text_count",
            "tverReferendum75ZOArticles21_30_repealed_provision_count",
            "tverReferendum75ZOArticles21_30_inserted_phrase_count",
            "tverReferendum75ZOArticles21_30_applied_operations",
            "tverReferendum75ZOArticles21_30_not_authenticated",
            "tverReferendum75ZOArticles21_30_not_current_proven",
        ):
            self.assertIn(theorem, self.lean)


if __name__ == "__main__":
    unittest.main()
