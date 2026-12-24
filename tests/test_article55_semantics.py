import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article55SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article55Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory(self):
        structural = self.read("RFElectionLaw/Article55.lean")
        semantics = self.read("RFElectionLaw/Article55Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article55SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_access_production_and_funding_are_separate(self):
        source = self.read("RFElectionLaw/Article55Semantics.lean")
        for marker in (
            "article55TextAccessAssessment",
            "article55ProductionDutyAssessment",
            "article55FundingAssessment",
            "article55TextAccessDeadlineMet",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
