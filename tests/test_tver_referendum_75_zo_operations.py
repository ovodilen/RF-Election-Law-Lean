from __future__ import annotations

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
IMPACT_PATH = ROOT / "data/tver_referendum_75_zo_amendment_impact.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/Amendment75ZO.lean"

EXPECTED_LABELS = [
    "1",
    "2",
    "4",
    "7",
    "8",
    "9",
    "11",
    "12",
    "13",
    "14",
    "14¹",
    "15",
    "16",
    "17",
    "19",
    "20",
    "22",
    "24",
    "25",
    "26",
    "27",
    "28",
    "29",
    "30",
    "31",
    "32",
    "34",
    "35",
    "37",
    "38",
    "39",
    "40",
    "41",
    "42",
    "42.1",
    "44",
    "45",
    "46",
    "47",
    "50",
    "51",
    "53",
    "54"
]


class TverReferendum75ZOOperationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        cls.impact = json.loads(IMPACT_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.lean = LEAN_PATH.read_text(encoding="utf-8")

    def test_exact_43_items_and_article_labels_match_impact_map(self):
        operations = self.ledger["operations"]
        self.assertEqual(len(operations), 43)
        self.assertEqual([row["item"] for row in operations], list(range(1, 44)))
        self.assertEqual([row["article_label"] for row in operations], EXPECTED_LABELS)
        self.assertEqual([row["article_label"] for row in operations], self.impact["scope"]["article_labels"])
        self.assertEqual(len({row["article_label"] for row in operations}), 43)

    def test_page_references_and_action_types_are_bounded(self):
        allowed = {"replaceReference", "replaceText", "insertText", "removeText", "repeal"}
        for row in self.ledger["operations"]:
            self.assertTrue(row["source_pages"])
            self.assertTrue(all(1 <= page <= 14 for page in row["source_pages"]))
            self.assertTrue(row["actions"])
            self.assertTrue(set(row["actions"]) <= allowed)
            self.assertTrue(row["summary"])
            self.assertTrue(row["targets"])

    def test_lean_ledger_matches_json_items_and_action_count(self):
        lean_rows = re.findall(r'item := (\d+), articleLabel := "([^"]+)"', self.lean)
        expected = [(str(row["item"]), row["article_label"]) for row in self.ledger["operations"]]
        self.assertEqual(lean_rows, expected)
        action_rows = re.findall(r"actions := \[(.*?)\], summary :=", self.lean)
        self.assertEqual(len(action_rows), 43)
        lean_count = sum(len(re.findall(r"\.(?:replaceReference|replaceText|insertText|removeText|repeal)\b", row)) for row in action_rows)
        json_count = sum(len(row["actions"]) for row in self.ledger["operations"])
        self.assertEqual(lean_count, json_count)
        self.assertIn(f"amendment75ZOActionCount = {json_count}", self.lean)

    def test_effective_date_and_review_provenance(self):
        review = self.ledger["primary_page_review"]
        self.assertEqual(review["reviewed_pages"], list(range(1, 15)))
        self.assertEqual(review["byte_identity_to_archived_pdf"], "not_verified")
        self.assertEqual(self.ledger["effective_on"], "2026-12-10")
        self.assertIn("day of its official publication", review["findings"][0])

    def test_primary_page_operation_map_is_complete_and_matches_ledger(self):
        review = self.ledger["primary_page_review"]
        expected = [
            {"source_page": page, "operation_items": [
                row["item"] for row in self.ledger["operations"]
                if page in row["source_pages"]
            ]}
            for page in range(1, 15)
        ]
        self.assertEqual(review["reviewed_pages"], list(range(1, 15)))
        self.assertEqual(review["page_operation_map"], expected)
        mapped = [item for page in review["page_operation_map"] for item in page["operation_items"]]
        self.assertEqual(sorted(set(mapped)), list(range(1, 44)))
        self.assertGreater(len(mapped), len(set(mapped)))
        self.assertTrue(review["page_map_covers_all_operations"])
        self.assertIn("not verbatim", review["operation_text_status"])

    def test_prior_amendment_archive_metadata_matches_git_archive_state(self):
        prior = self.chain["source_artifacts"]["prior_amendment_user_supplied_pdfs"]
        self.assertIn("archived in Git", prior["evidence_role"])
        self.assertNotIn("not stored in Git", prior["evidence_role"])
        for key, path in (
            ("law_26_zo_2022", "sources/tver/2022-26-ZO.pdf"),
            ("law_83_zo_2023", "sources/tver/2023-83-ZO.pdf"),
        ):
            record = prior[key]
            self.assertTrue(record["pdf_binary_committed_to_repository"])
            self.assertEqual(record["archive_path"], path)

    def test_delayed_application_targets_article_37_parts_10_and_11(self):
        transition = self.ledger["transition"]
        self.assertEqual(transition["base_act_article"], "37")
        self.assertEqual(transition["base_act_parts"], ["10", "11"])
        self.assertEqual(transition["application_after"], "2028-01-01")
        self.assertIn("after 2028-01-01", transition["rule"])


    def test_transition_clause_is_transcribed_from_page_14_with_archive_limitation(self):
        transition = self.ledger["transition"]
        transcription = transition["reviewed_copy_transcription"]
        expected = "Положения частей 10 и 11 статьи 37 закона Тверской области от 12.04.2007 № 26-ЗО «О референдуме Тверской области» (в редакции настоящего закона) в части открытия специальных счетов референдума без личного присутствия (дистанционно) применяются к правоотношениям, возникшим в связи с проведением референдумов, назначенных после 1 января 2028 года."
        self.assertEqual(transcription["source_page"], 14)
        self.assertEqual(transcription["viewed_copy_url"], "https://infocodex.ru/pdfpub/6900202612100005.pdf")
        self.assertEqual(transcription["verbatim_text"], expected)
        self.assertEqual(
            transcription["byte_identity_to_archived_repository_pdf"],
            "not_verified",
        )
        self.assertTrue(
            self.ledger["evidence_policy"]["exact_transition_clause_quoted_from_viewed_copy"]
        )
        self.assertFalse(self.ledger["evidence_policy"]["exact_quoted_legal_text"])
        self.assertIn(json.dumps(expected, ensure_ascii=False), self.lean)
        self.assertIn("amendment75ZOTransitionArchivedPdfIdentity_false", self.lean)
        self.assertEqual(
            self.impact["transition"]["reviewed_copy_transcription"],
            transcription,
        )
        self.assertEqual(
            self.impact["primary_pdf_visual_review"]["reviewed_transition_clause"]["page"],
            14,
        )

    def test_ledger_keeps_base_law_currentness_unproven(self):
        status = self.impact["project_status"]
        self.assertTrue(status["amendment_operations_merged_into_lean"])
        self.assertFalse(status["operations_applied_to_historical_base_act_modules"])
        self.assertFalse(status["base_law_current_edition_proven"])
        self.assertEqual(status["coverage_stage"], "locator_pending")
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")

    def test_verbatim_transcription_is_complete_for_first_four_batches(self):
        policy = self.ledger["evidence_policy"]["verbatim_instruction_transcription"]
        self.assertEqual(policy["status"], "partial")
        self.assertEqual(policy["completed_items"], list(range(1, 41)))
        self.assertEqual(policy["pending_items"], [41, 42, 43])
        self.assertEqual(policy["reviewed_source_pages"], list(range(1, 14)))
        self.assertEqual(policy["byte_identity_to_archived_repository_pdf"], "not_verified")
        self.assertEqual(policy["latest_batch"]["completed_items"], list(range(31, 41)))
        self.assertEqual(policy["latest_batch"]["reviewed_source_pages"], [8, 9, 10, 11, 12, 13])
        operations = self.ledger["operations"]
        self.assertEqual([row["item"] for row in operations if row["verbatim_instruction"]], list(range(1, 41)))
        self.assertTrue(all(row["verbatim_transcription_status"] == "manually_transcribed_from_viewed_page_images" for row in operations[:40]))
        self.assertTrue(all(row["verbatim_transcription_status"] == "summary_only" for row in operations[40:]))
        for row in operations[:40]:
            self.assertTrue(row["verbatim_instruction"].startswith(f'{row["item"]})'))
            self.assertIn(json.dumps(row["verbatim_instruction"], ensure_ascii=False), self.lean)
        self.assertIn("amendment75ZOVerbatimInstructionCount_exact", self.lean)
        self.assertIn("amendment75ZOVerbatimInstructionItems_exact", self.lean)
        self.assertIn("amendment75ZOVerbatimInstructionEntries.length = 40", self.lean)

    def test_lean_page_and_item_theorems_are_present(self):
        self.assertIn("theorem amendment75ZOAllSourcePagesValid_true", self.lean)
        self.assertIn("theorem amendment75ZOReviewedPages_complete", self.lean)
        self.assertIn("theorem amendment75ZOItemNumbers_nodup", self.lean)


if __name__ == "__main__":
    unittest.main()
