import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article58SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article58Semantics", root)

    def test_exact_inventory_including_repealed_entries(self):
        structural = self.read("RFElectionLaw/Article58.lean")
        semantics = self.read("RFElectionLaw/Article58Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article58SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))
        self.assertIn('"article-58/paragraph-5.d"', a.group(1))
        self.assertIn('"article-58/paragraph-7.repealed"', a.group(1))

    def test_donor_account_threshold_and_transition_rules_are_executable(self):
        source = self.read("RFElectionLaw/Article58Semantics.lean")
        for marker in (
            "article58CandidateFundAssessment",
            "article58InitiativeGroupFundAssessment",
            "article58FinancialRepresentativeAssessment",
            "article58ElectionFundSourcePermitted",
            "article58DonationEligibilityAssessment",
            "article58NpoPriorYearRestrictedSourceExists",
            "article58DonationDispositionAssessment",
            "article58PreRegistrationSpendingWithinThirtyPercent",
            "article58MinimumDonationWithinThreePercent",
            "article58SpecialAccountAssessment",
            "article58RemoteAccountTransitionApplies",
            "article58ExpenseDisclosureThresholdExceeded",
            "article58LegalEntityDonationDisclosureThresholdExceeded",
            "article58CitizenDonationDisclosureThresholdExceeded",
            "article58BankOpeningAndServiceAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
