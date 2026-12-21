from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_75_zo_draft_vs_enacted_audit.json"
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"


class TverReferendum75ZODraftVsEnactedAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))

    def test_draft_has_44_targets_and_enacted_law_has_43(self):
        draft = self.audit["draft"]
        enacted = self.audit["enacted"]
        self.assertEqual(draft["numbered_instruction_count"], 44)
        self.assertEqual(len(draft["article_targets"]), 44)
        self.assertEqual(enacted["numbered_instruction_count"], 43)
        self.assertEqual(len(enacted["article_targets"]), 43)
        self.assertEqual(len(self.ledger["operations"]), 43)

    def test_all_enacted_article_targets_align_after_draft_article48_item(self):
        draft = self.audit["draft"]["article_targets"]
        enacted = [row["article_label"] for row in self.audit["enacted"]["article_targets"]]
        expected = draft[:39] + draft[40:]
        self.assertEqual(enacted, expected)
        self.assertEqual(
            self.audit["comparison"]["aligned_item_count"],
            43,
        )
        self.assertTrue(
            self.audit["comparison"]["target_sequence_alignment_after_draft_item_40_exclusion"]
        )

    def test_article48_part7_was_in_the_draft_but_not_in_the_enacted_operations(self):
        proposal = self.audit["draft"]["article48_proposal"]
        self.assertEqual(proposal["draft_item"], 40)
        self.assertEqual(proposal["target_article"], "48")
        self.assertIn("дополнить частью 7", proposal["instruction"])
        self.assertFalse(self.audit["enacted"]["article48_amended_by_75_zo"])
        self.assertFalse(any(row["article_label"] == "48" for row in self.audit["enacted"]["article_targets"]))

    def test_final_article47_electronic_protocol_provision_remains(self):
        provision = self.audit["enacted"]["article47_part_3_1"]
        self.assertTrue(provision["present"])
        self.assertEqual(provision["enacted_item"], 39)
        final_operation = self.ledger["operations"][38]["verbatim_instruction"]
        self.assertIn("дополнить частью 3¹", final_operation)
        self.assertIn("сводная таблица и протокол об итогах голосования", final_operation)
        self.assertIn("not identical in its stated decision-maker and target provision", self.audit["comparison"]["omitted_draft_item"]["consequence"])

    def test_transition_clause_changes_from_punkty_to_chasti(self):
        draft = self.audit["draft"]["transition_clause"]["wording"]
        enacted = self.audit["enacted"]["transition_clause"]["wording"]
        self.assertIn("Положения пунктов 10 и 11 статьи 37", draft)
        self.assertIn("Положения частей 10 и 11 статьи 37", enacted)
        self.assertEqual(
            self.audit["comparison"]["transition_wording_change"]["draft"],
            "пунктов 10 и 11 статьи 37",
        )
        self.assertEqual(
            self.audit["comparison"]["transition_wording_change"]["enacted"],
            "частей 10 и 11 статьи 37",
        )

    def test_scope_and_currentness_are_not_overclaimed(self):
        comparison = self.audit["comparison"]
        self.assertEqual(
            comparison["scope"],
            "numbered-item article-target inventory and two visually verified textual differences; not a full lexical diff of every instruction",
        )
        self.assertEqual(comparison["remaining_items_text_identity"], "not_asserted_by_this_target-inventory audit")
        self.assertFalse(comparison["current_consolidated_parent_text_proven"])
        self.assertFalse(comparison["coverage_stage_change"])
        self.assertEqual(comparison["coverage_stage"], "locator_pending")
        self.assertEqual(
            self.chain["draft_vs_enacted_75_zo_audit"]["path"],
            "data/tver_referendum_75_zo_draft_vs_enacted_audit.json",
        )


if __name__ == "__main__":
    unittest.main()
