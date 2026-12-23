import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article24CurrentStatusTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article24Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_article24_is_repealed_and_has_no_current_rules(self):
        source = self.read("RFElectionLaw/Article24Semantics.lean")
        coverage = self.read("RFElectionLaw/Article24.lean")
        self.assertIn("article24CurrentStatus : ProvisionStatus := .repealed", source)
        self.assertIn("article24CurrentRuleAssessment : Assessment := .notApplicable", source)
        self.assertIn("article24_current_coverage_is_repealed", source)
        self.assertIn("status := .repealed, rules := []", coverage)
        self.assertIn("article24_has_no_current_executable_rule", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_historical_application_and_source_authentication_are_not_claimed(self):
        source = self.read("RFElectionLaw/Article24Semantics.lean")
        self.assertIn("does not decide which earlier wording governs", source)
        self.assertIn("does not authenticate those bytes", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
