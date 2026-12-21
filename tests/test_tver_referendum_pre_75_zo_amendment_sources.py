from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OPERATIONS_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_operations.json"
SOURCES_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_sources.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
OPERATIONS_LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/PriorAmendmentOperations.lean"
EVIDENCE_LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/PriorAmendmentEvidence.lean"
EXPECTED = [
    ("6900202207130015", 11, ["3", "14¹", "17", "22", "29", "35", "42", "44", "46", "47", "48"], 5),
    ("6900202312260001", 10, ["8", "14¹", "17", "22", "35", "37", "40", "41", "44", "46"], 3),
]


class TverReferendumPriorAmendmentEvidenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.operations = json.loads(OPERATIONS_PATH.read_text(encoding="utf-8"))
        cls.sources = json.loads(SOURCES_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.lean = OPERATIONS_LEAN_PATH.read_text(encoding="utf-8")
        cls.evidence_lean = EVIDENCE_LEAN_PATH.read_text(encoding="utf-8")

    def test_all_21_numbered_instructions_are_present_and_ordered(self):
        rows = self.operations["amendments"]
        self.assertEqual(len(rows), 2)
        for row, expected in zip(rows, EXPECTED, strict=True):
            pub, count, articles, pages = expected
            self.assertEqual(row["official_publication_number"], pub)
            self.assertEqual(row["operation_count"], count)
            operations = row["operations"]
            self.assertEqual([x["item"] for x in operations], list(range(1, count + 1)))
            self.assertEqual([x["target_article"] for x in operations], articles)
            self.assertTrue(all(x["verbatim_instruction"].startswith(f"{i})") for i, x in enumerate(operations, 1)))
            self.assertTrue(all(x["verbatim_instruction"].strip() for x in operations))
            self.assertTrue(all(1 <= p <= pages for x in operations for p in x["source_pages"]))

    def test_json_verbatim_text_is_identical_to_lean_strings(self):
        for row in self.operations["amendments"]:
            for operation in row["operations"]:
                self.assertIn(json.dumps(operation["verbatim_instruction"], ensure_ascii=False), self.lean)

    def test_source_hashes_and_user_scan_provenance_are_recorded(self):
        for row in self.operations["amendments"]:
            source = row["source"]
            self.assertEqual(len(source["sha256"]), 64)
            self.assertEqual(source["source_kind"], "user_supplied_scanned_publication_copy")
            self.assertFalse(source["pdf_binary_committed_to_repository"])
            self.assertEqual(len(source["manually_reviewed_pages"]), source["page_count"])

    def test_source_inventory_distinguishes_transcription_from_pdf_archival(self):
        policy = self.sources["evidence_policy"]
        self.assertTrue(policy["amendment_operations_extracted"])
        self.assertTrue(policy["verbatim_amendment_text_transcribed"])
        self.assertFalse(policy["source_pdf_binaries_archived_in_repository"])
        self.assertEqual(policy["coverage_stage"], "locator_pending")
        for row in self.sources["amendments"]:
            status = row["exact_text_status"]
            self.assertTrue(status["verbatim_amendment_text_transcribed"])
            self.assertTrue(status["article_level_operations_extracted"])
            self.assertFalse(status["source_pdf_binary_archived_in_repository"])

    def test_lean_evidence_registry_records_transcription(self):
        self.assertIn("priorAmendmentOperationTextTranscribed_true", self.evidence_lean)
        self.assertIn("priorAmendmentSourcePdfsUnarchived_true", self.evidence_lean)
        self.assertEqual(self.evidence_lean.count("verbatimOperationTextTranscribed := true"), 2)

    def test_2026_amendment_article_impact_notes_are_not_false_negatives(self):
        expected = {
            "RFElectionLaw/TverReferendum/Articles21_30.lean": "identifies Articles 22 and 24–30 as affected",
            "RFElectionLaw/TverReferendum/Articles31_40.lean": "identifies Articles 31, 32, 34, 35 and 37–40 as affected",
            "RFElectionLaw/TverReferendum/Articles41_50.lean": "identifies Articles 41, 42, 42.1, 44–47 and 50 as affected",
        }
        for relative, phrase in expected.items():
            content = (ROOT / relative).read_text(encoding="utf-8")
            self.assertIn(phrase, content)
            self.assertNotIn("secondary transcription lists no Articles", content)

    def test_parent_law_is_not_misrepresented_as_current_consolidated_text(self):
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")
        self.assertNotEqual(self.chain["act"]["current_consolidated_text_capture_status"], "archived")
        self.assertEqual(self.chain["scope_history"]["prior_amendment_operation_count"], 21)
        self.assertIn("Archive the original user-supplied PDF binaries", self.chain["open_evidence_gaps"][0])
        self.assertEqual(self.chain["scope_history"]["act_snapshot_contains_amendment_notes_through"], "2023-12-25")
        self.assertEqual(len(self.chain["scope_history"]["prior_amendment_layers_identified_in_75_zo_preamble"]), 2)
        reconciliation = self.chain["scope_history"]["law_83_zo_item_1_mhtml_placement_reconciliation"]
        self.assertEqual(reconciliation["mhtml_observed_article"], "7")
        self.assertEqual(reconciliation["legal_target_article"], "8")
        self.assertEqual(reconciliation["source_pdf_page"], 1)


if __name__ == "__main__":
    unittest.main()
