import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article50SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported(self):
        self.assertIn("import RFElectionLaw.Article50Semantics", self.read("RFElectionLaw.lean"))

    def test_inventory_matches_structure(self):
        s = self.read("RFElectionLaw/Article50.lean")
        m = self.read("RFElectionLaw/Article50Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", s, re.S)
        b = re.search(r"def article50SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", m, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_free_paid_and_equal_access_rules_are_distinct(self):
        s = self.read("RFElectionLaw/Article50Semantics.lean")
        for marker in ("article50MediaAccessAssessment", "article50EqualAccessConditionsAssessment", "article50FreeAllocationAssessment"):
            self.assertIn(marker, s)
        self.assertIn("paymentMadeFromRelevantElectionFund", s)
        self.assertNotIn("sorry", s)
        self.assertNotIn("axiom ", s)


if __name__ == "__main__":
    unittest.main()
