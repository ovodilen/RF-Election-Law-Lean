import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_75_zo_draft_vs_enacted_audit.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"


class TverReferendum75ZOLegacyDraftAuditTests(unittest.TestCase):
    def test_draft_comparison_is_quarantined(self):
        audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        self.assertEqual(
            audit["source_policy_status"],
            "legacy_excluded_from_current_normative_evidence",
        )
        self.assertIn("не подтверждает текст Закона № 75-ЗО", audit["source_policy_note"])

    def test_quarantined_comparison_is_not_in_active_source_chain(self):
        chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        self.assertNotIn("draft_vs_enacted_75_zo_audit", chain)
        self.assertEqual(chain["coverage_policy"]["current_stage"], "locator_pending")


if __name__ == "__main__":
    unittest.main()
