import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article31SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article31Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article31.lean")
        semantics = self.read("RFElectionLaw/Article31Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article31SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 15)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article31_semantic_inventory_matches_structural_coverage", semantics)

    def test_repealed_paragraph_9_has_no_current_rules(self):
        source = self.read("RFElectionLaw/Article31Semantics.lean")
        structural = self.read("RFElectionLaw/Article31.lean")
        self.assertEqual(structural.count("status := .repealed"), 1)
        self.assertIn("article31ProvisionIsRepealed", source)
        self.assertIn("article31ProvisionHasNoRules", source)
        self.assertIn("article31_repealed_paragraph_9_has_no_current_rules", source)

    def test_major_paragraphs_have_executable_assessments(self):
        source = self.read("RFElectionLaw/Article31Semantics.lean")
        evaluators = (
            "article31DissolutionGroundsAssessment",
            "article31ApplicantAssessment",
            "article31PetitionWindowAssessment",
            "article31CourtProceedingAssessment",
            "article31ReplacementRouteAssessment",
            "article31FormationDeadlineAssessment",
            "article31ConsultativeVoteMembersRemainAuthorized",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_thresholds_and_procedural_windows_are_explicit(self):
        source = self.read("RFElectionLaw/Article31Semantics.lean")
        expected = (
            "article31_one_third_threshold_rounds_up_mathematically",
            "article31_campaign_petition_window_is_three_months",
            "article31_other_commission_may_apply_thirty_days_before_vote",
            "article31_repeat_vote_petition_requires_results_and_seven_days",
            "article31_court_decision_period_is_three_days_during_campaign",
            "article31_court_decision_period_is_fourteen_days_outside_campaign",
            "article31_temporary_formation_limit_is_three_days",
            "article31_regular_formation_limit_is_one_month",
            "article31_regular_commission_is_not_subject_to_temporary_powers_rule",
        )
        for theorem in expected:
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_unknown_evidence_is_not_silently_resolved(self):
        source = self.read("RFElectionLaw/Article31Semantics.lean")
        self.assertIn("article31_unknown_ground_does_not_create_authority_to_dissolve", source)
        self.assertIn("| none => .unresolved", self.read("RFElectionLaw/Article19Semantics.lean"))

    def test_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article31Semantics.lean")
        docs = self.read("docs/ARTICLE31_SEMANTICS.md")
        self.assertIn("КонсультантПлюс", source)
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP-копия", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
