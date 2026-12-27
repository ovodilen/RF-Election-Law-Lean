import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class SharedAssessmentTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_shared_kernel_is_in_the_default_library(self):
        root = self.read("RFElectionLaw.lean")
        article19 = self.read("RFElectionLaw/Article19Semantics.lean")
        self.assertIn("import RFElectionLaw.Semantics.Assessment", root)
        self.assertIn("import RFElectionLaw.Semantics.Assessment", article19)
        self.assertIn("abbrev Assessment := RFElectionLaw.Semantics.Assessment", article19)

    def test_unknowns_and_conditional_rules_have_explicit_theorems(self):
        source = self.read("RFElectionLaw/Semantics/Assessment.lean")
        for theorem in (
            "assessment_of_unknown_stays_unresolved",
            "all_required_known_breach_dominates_unknown",
            "all_required_unknown_without_breach_stays_unresolved",
            "any_ground_known_ground_dominates_unknown",
            "any_ground_unknown_without_ground_stays_unresolved",
            "conditional_duty_absent_trigger_is_not_applicable",
            "conditional_duty_unknown_trigger_stays_unresolved",
            "conditional_permission_not_exercised_is_not_a_breach",
            "conditional_permission_exercised_without_trigger_is_violated",
            "conditional_permission_unknown_action_without_trigger_stays_unresolved",
            "prohibition_unknown_trigger_with_known_nonoccurrence_is_satisfied",
            "prohibition_unknown_trigger_with_known_occurrence_stays_unresolved",
            "prohibition_known_trigger_with_occurrence_is_violated",
            "prohibition_known_trigger_with_no_action_is_satisfied",
            "numeric_boundaries_keep_unknown_values",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_legacy_article19_assessment_api_is_preserved(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        for declaration in (
            "abbrev Assessment",
            "abbrev assessmentOf",
            "abbrev allRequired",
            "abbrev anyGround",
            "abbrev andFact",
            "abbrev orFact",
            "abbrev negateFact",
            "abbrev assessmentAsRequiredFact",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(declaration, source)

    def test_existing_consumers_use_the_shared_constructor_namespace(self):
        article19 = self.read("RFElectionLaw/Article19Semantics.lean")
        article43 = self.read("RFElectionLaw/Article43Semantics.lean")
        self.assertIn("abbrev Assessment := RFElectionLaw.Semantics.Assessment", article19)
        self.assertIn("RFElectionLaw.Semantics.Assessment.satisfied", article43)
        self.assertIn("RFElectionLaw.Semantics.Assessment.unresolved", article43)
        self.assertNotIn("namespace Assessment", article19)

    def test_shared_semantic_kernel_has_no_placeholders(self):
        source = self.read("RFElectionLaw/Semantics/Assessment.lean")
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
