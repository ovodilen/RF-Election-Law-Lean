import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEDGER_PATH = ROOT / "data/tver_referendum_75_zo_amendment_operations.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"


class TverReferendum75ZOLegacyOperationsTests(unittest.TestCase):
    def test_previous_operation_ledger_is_explicitly_quarantined(self):
        ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        self.assertEqual(
            ledger["source_policy_status"],
            "legacy_excluded_from_current_normative_evidence",
        )
        self.assertIn("не подтверждает текст Закона № 75-ЗО", ledger["source_policy_note"])
        self.assertFalse(ledger["evidence_policy"]["exact_quoted_legal_text"])

    def test_legacy_ledger_is_not_the_current_parent_law_consolidation(self):
        ledger = json.loads(LEDGER_PATH.read_text(encoding="utf-8"))
        self.assertFalse(ledger["evidence_policy"]["base_law_consolidation_claimed"])
        self.assertEqual(ledger["operation_count"], 43)
        chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        self.assertEqual(
            chain["latest_amendment"]["legacy_transcription_provenance"]["status"],
            "excluded_from_new_normative_evidence",
        )
        self.assertFalse(chain["latest_amendment"]["legacy_transcription_provenance"]["operation_ledger"]["operations_applied_to_historical_base_act_modules"])


if __name__ == "__main__":
    unittest.main()
