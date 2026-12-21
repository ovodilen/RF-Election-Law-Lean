from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BATCH_PATH = ROOT / "data/tver_referendum_75_zo_application_articles41_50.json"
BASE_PATH = ROOT / "data/tver_referendum_articles41_50_metadata.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
MAP_PATH = ROOT / "data/tver_referendum_75_zo_application_audit.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZOArticles41_50.lean"


class TverReferendum75ZOArticles41To50ApplicationTests(unittest.TestCase):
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
            row["item"]: row for row in cls.ledger["operations"] if 33 <= row["item"] <= 40
        }
        cls.mapped_operations = {
            row["item"]: row for row in cls.mapping["operations"] if 33 <= row["item"] <= 40
        }

    def test_batch_scope_provenance_and_coverage_limits(self):
        scope = self.batch["scope"]
        self.assertEqual(scope["articles"], ["41", "42", "42.1", "43", "44", "45", "46", "47", "48", "49", "50"])
        self.assertEqual(scope["applied_instruction_items"], list(range(33, 41)))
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
        self.assertEqual([row["item"] for row in self.batch["operations"]], list(range(33, 41)))
        for row in self.batch["operations"]:
            source = self.source_operations[row["item"]]
            self.assertEqual(row["verbatim_instruction"], source["verbatim_instruction"])
            self.assertEqual(row["source_pages"], source["source_pages"])
            self.assertEqual(row["transcription_status"], "manually_transcribed_from_viewed_page_images")
            self.assertEqual(row["application_status"], "applied_to_derived_revision_layer")

    def test_every_revision_is_linked_to_a_provision_or_verified_insertion_anchor(self):
        self.assertEqual(len(self.batch["revisions"]), 34)
        for revision in self.batch["revisions"]:
            item = revision["operation_item"]
            mapping = self.mapped_operations[item]
            if revision["status"] == "inserted_text":
                self.assertIsNone(revision["before_text"])
                self.assertNotIn(revision["provision_id"], self.base_provisions)
                self.assertTrue(any(
                    row["provision_id"] == revision["insertion_anchor"]
                    for row in mapping["insertion_anchors"]
                ))
                self.assertEqual(revision["locator_roles"], ["insertion_anchor"])
            else:
                target = next(
                    row for row in mapping["target_provisions"]
                    if row["provision_id"] == revision["provision_id"]
                )
                base = self.base_provisions[revision["provision_id"]]
                self.assertEqual(revision["locator_roles"], target["roles"])
                self.assertEqual(revision["before_text"], base["text"])
            self.assertEqual(revision["source_pages"], mapping["source_pages"])

    def test_reference_replacements_match_each_source_case_and_count(self):
        title = " от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации»"
        for revision in self.batch["revisions"]:
            forms = revision["matched_occurrences"]
            if not forms:
                continue
            before, after = revision["before_text"], revision["after_text"]
            for form in set(forms):
                n = forms.count(form)
                self.assertEqual(before.count(form), n)
                inserted = sum(
                    edit.get("text", "").count(form + title)
                    for edit in revision.get("edits", [])
                    if edit["kind"] in ("insert_before", "insert_after", "append_sentence")
                )
                self.assertEqual(after.count(form + title), n + inserted)
            self.assertEqual(revision["reference_occurrence_count"], len(forms))

    def test_article41_part10_deadline_and_new_third_sentence(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-41/paragraph-10")
        self.assertNotIn("чем за один день до дня (первого дня)", row["after_text"])
        self.assertIn("не позднее дня, предшествующего дню (первому дню) голосования", row["after_text"])
        self.assertIn("На участке референдума, на котором ожидается большое число участников", row["after_text"])
        self.assertIn("При передаче бюллетеней участковым комиссиям", row["after_text"])
        self.assertEqual(row["insertion_sentence_count"], 1)

    def test_article41_part14_rewrite_and_part15_insert(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        self.assertIn("в соответствии с требованиями пункта 3 статьи 68 Федерального закона от 12.06.2002 № 67-ФЗ", by_id["article-41/paragraph-14"]["after_text"])
        self.assertIn("вместе с другой документацией комиссии референдума", by_id["article-41/paragraph-14"]["after_text"])
        new_part = by_id["article-41/paragraph-15"]
        self.assertEqual(new_part["status"], "inserted_text")
        self.assertIn("используется электронный бюллетень", new_part["after_text"])

    def test_article42_electronic_voting_part_and_ballot_procedure(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        self.assertIn("в соответствии с требованиями пункта 3 статьи 68 Федерального закона от 12.06.2002 № 67-ФЗ", by_id["article-42/paragraph-9"]["after_text"])
        self.assertIn("повторно обращается с просьбой выдать новый бюллетень", by_id["article-42/paragraph-9"]["after_text"])
        new_part = by_id["article-42/paragraph-11-4"]
        self.assertIn("При проведении электронного голосования может", new_part["after_text"]) if "При проведении электронного голосования может" in new_part["after_text"] else self.assertIn("может проводиться электронное голосование", new_part["after_text"])
        self.assertIn("бумажном носителе", new_part["after_text"])
        self.assertIn("и удаляется из помещения для голосования", by_id["article-42/paragraph-12"]["after_text"])

    def test_article44_and_article46_reference_case_is_preserved(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        self.assertEqual(by_id["article-44/paragraph-8-1/subitem-в"]["reference_occurrence_count"], 2)
        p21 = by_id["article-46/paragraph-21"]["after_text"]
        self.assertIn("к Федеральному закону от 12.06.2002 № 67-ФЗ", p21)
        self.assertIn("статьи 68 Федерального закона от 12.06.2002 № 67-ФЗ", p21)
        p27 = by_id["article-46/paragraph-27"]["after_text"]
        self.assertIn("пункте 3 статьи 30 Федерального закона от 12.06.2002 № 67-ФЗ", p27)
        self.assertIn("установленном Федеральным законом.", p27)
        p29 = by_id["article-46/paragraph-29"]["after_text"]
        self.assertIn("предусмотренной Федеральным законом документацией", p29)
        self.assertEqual(by_id["article-46/paragraph-29"]["reference_occurrence_count"], 2)

    def test_article47_fifth_sentence_and_new_part31(self):
        by_id = {r["provision_id"]: r for r in self.batch["revisions"]}
        p3 = by_id["article-47/paragraph-3"]["after_text"]
        new_sentence = "Если протокол составлен в электронном виде, его копия изготавливается путем распечатки протокола на бумажном носителе"
        self.assertIn(new_sentence, p3)
        self.assertIn(new_sentence + " и заверяется", p3)
        self.assertEqual(p3.index(new_sentence) < p3.index("Протокол об итогах голосования составляется"), True)
        new_part = by_id["article-47/paragraph-3-1"]
        self.assertEqual(new_part["status"], "inserted_text")
        self.assertIn("могут быть составлены в электронном виде", new_part["after_text"])

    def test_article50_foreign_observer_phrase_is_removed(self):
        row = next(r for r in self.batch["revisions"] if r["provision_id"] == "article-50/paragraph-1")
        self.assertNotIn("иностранным (международным) наблюдателям", row["after_text"])
        self.assertIn("наблюдателям, представителям средств массовой информации", row["after_text"])

    def test_counts_and_lean_registry_match(self):
        self.assertEqual(self.batch["counts"], {
            "selected_operations": 8,
            "applied_operations": 8,
            "held_operations": 0,
            "revision_records": 34,
            "reference_occurrences_replaced": 29,
            "inserted_sentences": 12,
            "inserted_provisions": 3,
            "removed_phrases": 1,
            "full_text_rewrites": 3,
            "partial_text_replacements": 4,
            "reference_revision_records": 23,
            "replaced_text_records": 7,
            "inserted_text_records": 3,
            "removed_text_records": 1,
        })
        for theorem in (
            "tverReferendum75ZOArticles41_50_revision_count",
            "tverReferendum75ZOArticles41_50_reference_occurrence_count",
            "tverReferendum75ZOArticles41_50_inserted_sentence_count",
            "tverReferendum75ZOArticles41_50_inserted_provision_count",
            "tverReferendum75ZOArticles41_50_removed_phrase_count",
            "tverReferendum75ZOArticles41_50_applied_operations",
            "tverReferendum75ZOArticles41_50_not_authenticated",
            "tverReferendum75ZOArticles41_50_not_current_proven",
        ):
            self.assertIn(theorem, self.lean)


if __name__ == "__main__":
    unittest.main()
