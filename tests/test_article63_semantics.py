import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article63SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported_and_inventory_matches(self):
        self.assertIn("import RFElectionLaw.Article63Semantics", self.read("RFElectionLaw.lean"))
        structural = self.read("RFElectionLaw/Article63.lean")
        semantics = self.read("RFElectionLaw/Article63Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article63SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))
        for repealed_id in (
            "article-63/paragraph-5.z",
            "article-63/paragraph-5.legacy-1",
            "article-63/paragraph-5.legacy-2",
            "article-63/paragraph-5.2",
        ):
            self.assertIn(f'"{repealed_id}"', a.group(1))

    def test_ballot_production_and_transfer_boundaries_are_executable(self):
        source = self.read("RFElectionLaw/Article63Semantics.lean")
        for marker in (
            "article63BallotEntitlementAssessment",
            "article63ManufacturingAssessment",
            "article63AccessibleTemplateAssessment",
            "article63Paragraph3Assessment",
            "article63MunicipalSecurityPaperAssessment",
            "article63BallotFormAssessment",
            "article63CandidateEntryAssessment",
            "article63DirectCandidateAffiliationAssessment",
            "article63CandidateInfoSheetPermitted",
            "article63CandidateListEntryAssessment",
            "article63ListInfoSheetPermitted",
            "article63ConvictionDisclosureAssessment",
            "article63ForeignAgentBallotMarkingAssessment",
            "article63ResponseSquaresAssessment",
            "article63SingleCandidateBallotAssessment",
            "article63ReferendumBallotAssessment",
            "article63BallotLanguageAssessment",
            "article63PrintingOrganisationTransferAssessment",
            "article63PersonMaySignPrintingTransferAct",
            "article63InterCommissionTransferAssessment",
            "article63PrecinctTransferAssessment",
            "article63TransferAttendanceAssessment",
            "article63PrecinctBallotAuthenticationAssessment",
            "article63PostPrintCorrectionAssessment",
            "article63LateRegistrationAmendmentPermitted",
            "article63ExceptionalPrecinctPrintingAssessment",
            "article63UnusedBallotCancellationAssessment",
            "article63ElectronicBallotAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
