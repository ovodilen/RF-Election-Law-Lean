import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article631SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported_and_inventory_matches(self):
        self.assertIn("import RFElectionLaw.Article63_1Semantics", self.read("RFElectionLaw.lean"))
        structural = self.read("RFElectionLaw/Article63_1.lean")
        semantics = self.read("RFElectionLaw/Article63_1Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article63_1SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_multiday_deadline_overlap_and_counting_are_executable(self):
        source = self.read("RFElectionLaw/Article63_1Semantics.lean")
        for marker in (
            "article63_1MultiDayDecisionAssessment",
            "article63_1CombinedLevelDecisionAssessment",
            "article63_1DeadlineAnchorAssessment",
            "article63_1VotingDayActionAssessment",
            "article63_1AdditionalMethodsDecisionAssessment",
            "article63_1SuitableOffPremisesVotingAssessment",
            "article63_1GroupVotingInRemotePlaceAssessment",
            "article63_1LocalAdditionalMethodsAuthorityAssessment",
            "article63_1CombinedAdditionalMethodsAuthorityAssessment",
            "article63_1OverlappingVotingAssessment",
            "article63_1CountingStartsImmediatelyAfterLastDayAssessment",
            "article63_1OtherMultiDayProcedureAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
