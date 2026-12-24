import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article51SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported(self):
        self.assertIn("import RFElectionLaw.Article51Semantics", self.read("RFElectionLaw.lean"))

    def test_inventory_matches_structure(self):
        s = self.read("RFElectionLaw/Article51.lean")
        m = self.read("RFElectionLaw/Article51Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", s, re.S)
        b = re.search(r"def article51SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", m, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_free_airtime_schedule_joint_event_and_payment(self):
        s = self.read("RFElectionLaw/Article51Semantics.lean")
        for marker in ("article51FreeAirtimeAssessment", "article51BroadcastScheduleAssessment", "article51JointEventAssessment", "article51PaidAirtimeAssessment"):
            self.assertIn(marker, s)
        self.assertNotIn("sorry", s)
        self.assertNotIn("axiom ", s)


if __name__ == "__main__":
    unittest.main()
