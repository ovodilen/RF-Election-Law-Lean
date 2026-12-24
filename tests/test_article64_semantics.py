import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article64SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported_and_inventory_matches(self):
        self.assertIn("import RFElectionLaw.Article64Semantics", self.read("RFElectionLaw.lean"))
        structural = self.read("RFElectionLaw/Article64.lean")
        semantics = self.read("RFElectionLaw/Article64Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article64SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_all_article64_clause_groups_have_executable_entry_points(self):
        source = self.read("RFElectionLaw/Article64Semantics.lean")
        for marker in (
            "article64VotingHoursAssessment",
            "article64VoterNoticeAssessment",
            "article64EarlyClosureAssessment",
            "article64BoxOpeningAssessment",
            "article64PersonalVotingAssessment",
            "article64BallotIssuanceAssessment",
            "article64VoterListReceiptAssessment",
            "article64BallotMarkingAssessment",
            "article64SecretVotingPlaceAssessment",
            "article64SpoiledBallotReplacementAssessment",
            "article64VoterAssistanceAssessment",
            "article64BallotDepositAssessment",
            "article64ChairOrderAssessment",
            "article64ObservationAssessment",
            "article64RemovalAssessment",
            "article64VoterTransportProhibitionAssessment",
            "article64PostalVotingPermissionAssessment",
            "article64ElectronicVotingAssessment",
            "article64OutOfPlaceVotingAssessment",
            "article64PreTrialDetentionVotingAssessment",
        ):
            self.assertIn(marker, source)
        self.assertIn("article64Version99Applies", source)
        self.assertIn("article64Version115Applies", source)
        self.assertIn("article64Version130Applies", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
