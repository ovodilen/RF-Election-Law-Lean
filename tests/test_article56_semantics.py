import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article56SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article56Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory(self):
        structural = self.read("RFElectionLaw/Article56.lean")
        semantics = self.read("RFElectionLaw/Article56Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article56SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_right_of_reply_is_not_misdescribed_as_equal_media_conditions(self):
        structural = self.read("RFElectionLaw/Article56.lean")
        paragraph_six = re.search(r"def article56NormP6 : Norm := \{(.*?)\n\}", structural, re.S)
        self.assertIsNotNone(paragraph_six)
        self.assertIn("опровержение", paragraph_six.group(1))
        self.assertIn("двух минут", paragraph_six.group(1))

    def test_clause_semantics_cover_restrictions_and_reply(self):
        source = self.read("RFElectionLaw/Article56Semantics.lean")
        for marker in (
            "article56CampaignContentAssessment",
            "article56MediaAndIntellectualPropertyAssessment",
            "article56RestrictedResourceAssessment",
            "article56BriberyAssessment",
            "article56LotteryAssessment",
            "article56CommercialAdvertisingAssessment",
            "article56CharityAssessment",
            "article56TelevisionAirtimeAssessment",
            "article56RightOfReplyAssessment",
            "article56CommissionControlAssessment",
            "article56CommissionReferralAssessment",
            "article56CompetentAuthorityResponseAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
