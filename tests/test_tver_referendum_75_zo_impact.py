import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MATRIX_PATH = ROOT / "data/tver_referendum_75_zo_amendment_impact.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"


class TverReferendum75ZOLegacyImpactTests(unittest.TestCase):
    def test_legacy_impact_matrix_is_quarantined(self):
        matrix = json.loads(MATRIX_PATH.read_text(encoding="utf-8"))
        self.assertEqual(
            matrix["source_policy_status"],
            "legacy_excluded_from_current_normative_evidence",
        )
        self.assertIn("не подтверждает текст Закона № 75-ЗО", matrix["source_policy_note"])

    def test_legacy_impact_has_not_changed_current_coverage(self):
        matrix = json.loads(MATRIX_PATH.read_text(encoding="utf-8"))
        self.assertFalse(matrix["project_status"]["base_law_current_edition_proven"])
        self.assertFalse(matrix["project_status"]["operations_applied_to_historical_base_act_modules"])
        self.assertEqual(matrix["project_status"]["coverage_stage"], "locator_pending")
        chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        self.assertEqual(chain["coverage_policy"]["current_stage"], "locator_pending")


if __name__ == "__main__":
    unittest.main()
