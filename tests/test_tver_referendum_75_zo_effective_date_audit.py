import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_75_zo_effective_date_audit.json"


class TverReferendum75ZOLegacyEffectiveDateTests(unittest.TestCase):
    def test_previous_effective_date_audit_is_quarantined(self):
        audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        self.assertEqual(
            audit["source_policy_status"],
            "legacy_excluded_from_current_normative_evidence",
        )
        self.assertIn("не подтверждает текст Закона № 75-ЗО", audit["source_policy_note"])


if __name__ == "__main__":
    unittest.main()
