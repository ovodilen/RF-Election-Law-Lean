import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article60SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported_and_inventory_matches(self):
        self.assertIn("import RFElectionLaw.Article60Semantics", self.read("RFElectionLaw.lean"))
        structural = self.read("RFElectionLaw/Article60.lean")
        semantics = self.read("RFElectionLaw/Article60Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article60SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_request_deadlines_and_power_scope_are_modeled(self):
        source = self.read("RFElectionLaw/Article60Semantics.lean")
        for marker in (
            "article60SpecialistSecondmentAssessment",
            "article60SpecialistEmploymentGuaranteeAssessment",
            "article60CommissionGovernanceAssessment",
            "article60TaskWithinStatutoryPowers",
            "article60InformationResponseDeadlineMet",
            "article60InformationRequestAssessment",
            "article60ViolationDocumentationAssessment",
            "article60CommissionMeasuresAssessment",
            "article60ExpertEngagementAssessment",
            "article60GasVyboryUseIsPermitted",
        ):
            self.assertIn(marker, source)
        self.assertIn("≤ 10", source)
        self.assertIn("daysUntilVoting ≤ 5", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
