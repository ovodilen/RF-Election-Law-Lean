from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BATCH_PATH = ROOT / "data/tver_referendum_75_zo_application_articles31_40.json"
BASE_PATH = ROOT / "data/tver_referendum_articles31_40_metadata.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOArticles31_40.lean"


class TverReferendum75ZOArticles31To40ApplicationTests(unittest.TestCase):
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
            row["item"]: row for row in cls.ledger["operations"] if 25 <= row["item"] <= 32
        }
        cls.mapped_operations = {
            row["item"]: row for row in cls.mapping["operations"] if 25 <= row["item"] <= 32
        }

    def test_batch_scope_provenance_and_coverage_limits(self):
        scope = self.batch["scope"]
        self.assertEqual(scope["articles"], [str(n) for n in range(31, 41)])
        self.assertEqual(scope["applied_instruction_items"], list(range(25, 32)))
        self.assertEqual(scope["partially_applied_instruction_items"], [32])
        self.assertEqual(scope["held_subclauses"][0]["provision_id"], "article-40/paragraph-9")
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
        self.assertEqual([row["item"] for row in self.batch["operations"]], list(range(25, 33)))
        for row in self.batch["operations"]:
            source = self.source_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], "manually_transcribed_from_viewed_page_images")
            self.assertEqual(row["application_status"], "partially_applied_source_mismatch" if row["item"] == 32 else "applied_to_derived_revision_layer")

    def test_every_revision_is_linked_to_the_exact_mapped_provision(self):
        self.assertEqual(len(self.batch["revisions"]), 19)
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
            if revision["status"] in ("repealed", "source_mismatch"):
                self.assertIsNone(revision["after_text"])
            else:
                self.assertNotEqual(revision["before_text"], revision["after_text"])

    def test_federal_law_references_match_exact_source_forms(self):
        suffix = " от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации»"
        for revision in self.batch["revisions"]:
            forms = revision["matched_occurrences"]
            if not forms:
                continue
            for form in set(forms):
                n = forms.count(form)
                self.assertEqual(revision["before_text"].count(form), n)
                self.assertEqual(revision["after_text"].count(form + suffix), n)
            self.assertEqual(revision["reference_occurrence_count"], len(forms))

    def test_article35_part5_uses_the_complete_rewritten_provision(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-35/paragraph-5")
        self.assertIn("другим комиссиям референдума", row["after_text"])
        self.assertIn("публичным акционерным обществом «Сбербанк России»", row["after_text"])
        self.assertIn("условие о согласии указанных комиссий", row["after_text"])

    def test_article37_limit_repeal_remote_account_and_new_procedure_sentence(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        self.assertIn("50 миллионов рублей", by_id["article-37/paragraph-9"]["after_text"])
        self.assertNotIn("6 миллионов рублей", by_id["article-37/paragraph-9"]["after_text"])
        self.assertEqual(by_id["article-37/paragraph-9/block-1"]["status"], "repealed")
        self.assertIsNone(by_id["article-37/paragraph-9/block-1"]["after_text"])
        self.assertIn("может быть открыт без личного присутствия (дистанционно)", by_id["article-37/paragraph-10"]["after_text"])
        before = by_id["article-37/paragraph-11"]["before_text"]
        after = by_id["article-37/paragraph-11"]["after_text"]
        new_sentence = "Порядок открытия, ведения и закрытия специальных счетов фонда референдума без личного присутствия (дистанционно)"
        self.assertEqual(after.count(new_sentence), 1)
        self.assertLess(after.index(new_sentence), after.index("Порядок и формы учета и отчетности"))
        self.assertIn("Порядок и формы учета и отчетности", before)
        self.assertIn("Порядок и формы учета и отчетности", after)

    def test_article38_website_disclosure_report_publication_and_sentence_removal(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        self.assertIn("на своем официальном сайте", by_id["article-38/paragraph-8"]["after_text"])
        self.assertNotIn("направляет в средства массовой информации", by_id["article-38/paragraph-8"]["after_text"])
        self.assertIn("Копии финансовых отчетов, указанных в настоящей части", by_id["article-38/paragraph-9/block-1"]["after_text"])
        self.assertIn("на своем официальном сайте", by_id["article-38/paragraph-9/block-1"]["after_text"])
        before = by_id["article-38/paragraph-10"]["before_text"]
        after = by_id["article-38/paragraph-10"]["after_text"]
        self.assertIn("После дня голосования инициативная группа", after)
        self.assertIn("Кредитная организация обязана", before)
        self.assertNotIn("Кредитная организация обязана", after)

    def test_article39_reference_is_updated(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-39/body-1")
        self.assertIn("статьей 60 Федерального закона от 12.06.2002 № 67-ФЗ", row["after_text"])
        self.assertEqual(row["reference_occurrence_count"], 1)

    def test_article40_reference_replacements_in_parts1_2_and7(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        for provision_id, form in (
            ("article-40/paragraph-1", "Федеральным законом"),
            ("article-40/paragraph-2", "Федерального закона"),
            ("article-40/paragraph-7", "Федерального закона"),
        ):
            row = by_id[provision_id]
            self.assertIn(form + " от 12.06.2002 № 67-ФЗ", row["after_text"])
            self.assertEqual(row["reference_occurrence_count"], 1)

    def test_article40_part7_adds_both_voting_technology_sentences(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-40/paragraph-7")
        self.assertIn("В качестве стационарных ящиков могут использоваться также технические средства подсчета голосов", row["after_text"])
        self.assertIn("в том числе программно-технические комплексы обработки бюллетеней.", row["after_text"])
        self.assertIn("При проведении электронного голосования используются комплексы для электронного голосования.", row["after_text"])
        self.assertEqual(row["insertion_sentence_count"], 2)
        self.assertEqual(row["reference_occurrence_count"], 1)
        self.assertEqual(row["status"], "replaced_text")

    def test_article40_part9_is_held_due_to_grammatical_source_mismatch(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-40/paragraph-9")
        self.assertEqual(row["status"], "source_mismatch")
        self.assertIsNone(row["after_text"])
        self.assertEqual(row["required_source_phrase"], "Федерального закона")
        self.assertEqual(row["observed_source_phrase"], "Федеральным законом")
        self.assertNotIn("Федерального закона", row["before_text"])
        self.assertIn("Федеральным законом", row["before_text"])

    def test_counts_and_lean_registry_match(self):
        self.assertEqual(self.batch["counts"], {
            "selected_operations": 8,
            "applied_operations": 7,
            "partially_applied_operations": 1,
            "held_operations": 0,
            "revision_records": 19,
            "reference_occurrences_replaced": 9,
            "removed_sentences": 1,
            "inserted_sentences": 3,
            "repealed_provisions": 1,
            "full_text_rewrites": 4,
            "partial_text_replacements": 3,
            "reference_revision_records": 8,
            "replaced_text_records": 7,
            "inserted_text_records": 1,
            "removed_text_records": 1,
            "repealed_records": 1,
            "source_mismatch_records": 1,
            "combined_reference_and_insertion_records": 1,
            "provisions_revised": 19,
        })
        for theorem in (
            "tverReferendum75ZOArticles31_40_revision_count",
            "tverReferendum75ZOArticles31_40_reference_occurrence_count",
            "tverReferendum75ZOArticles31_40_inserted_sentence_count",
            "tverReferendum75ZOArticles31_40_removed_sentence_count",
            "tverReferendum75ZOArticles31_40_repealed_provision_count",
            "tverReferendum75ZOArticles31_40_source_mismatch_count",
            "tverReferendum75ZOArticles31_40_partially_applied_operations",
            "tverReferendum75ZOArticles31_40_applied_operations",
            "tverReferendum75ZOArticles31_40_not_authenticated",
            "tverReferendum75ZOArticles31_40_not_current_proven",
        ):
            self.assertIn(theorem, self.lean)


if __name__ == "__main__":
    unittest.main()
