import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article36SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article36Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article36.lean")
        semantics = self.read("RFElectionLaw/Article36Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article36SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 13)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article36_semantic_inventory_matches_structural_coverage", semantics)

    def test_each_paragraph_has_a_subject_matter_evaluator(self):
        source = self.read("RFElectionLaw/Article36Semantics.lean")
        for evaluator in (
            "article36InitiativeGroupAssessment",
            "article36PetitionAssessment",
            "article36CommissionReviewAssessment",
            "article36QuestionReviewAssessment",
            "article36FederalNoticeAssessment",
            "article36RegistrationAssessment",
            "article36CertificateTermAssessment",
            "article36ConciliationCommissionAssessment",
            "article36RefusalAssessment",
            "article36ReasonedDecisionAssessment",
            "article36RefusalGroundsAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_level_thresholds_and_deadline_boundaries_are_proved(self):
        source = self.read("RFElectionLaw/Article36Semantics.lean")
        for theorem in (
            "article36_initiative_group_thresholds_are_level_specific",
            "article36_commission_has_fifteen_days_and_must_choose_the_matching_action",
            "article36_question_review_is_limited_to_twenty_days",
            "article36_federal_notice_is_five_days_and_subject_level_only",
            "article36_registration_requires_favorable_question_finding_and_fifteen_day_decision",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_unknown_facts_are_not_silently_resolved(self):
        source = self.read("RFElectionLaw/Article36Semantics.lean")
        self.assertIn("= .unresolved", source)
        self.assertIn("article36PetitionAssessment", source)
        self.assertIn("article36RefusalGroundsAssessment", source)

    def test_source_limits_and_no_unproved_escape_hatches(self):
        source = self.read("RFElectionLaw/Article36Semantics.lean")
        docs = self.read("docs/ARTICLE36_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("GARANT", source)
        self.assertIn("HTTP copy", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
