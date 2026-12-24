import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article35SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article35Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article35.lean")
        semantics = self.read("RFElectionLaw/Article35Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article35SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 42)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article35_semantic_inventory_matches_structural_coverage", semantics)

    def test_repealed_paragraphs_are_history_only(self):
        source = self.read("RFElectionLaw/Article35Semantics.lean")
        structural = self.read("RFElectionLaw/Article35.lean")
        self.assertEqual(structural.count("status := .repealed"), 9)
        self.assertIn("article35ProvisionIsRepealed", source)
        self.assertIn("article35ProvisionHasNoRules", source)
        self.assertIn("article35_repealed_paragraphs_and_subparagraph_have_no_current_rules", source)

    def test_major_paragraphs_have_executable_assessments(self):
        source = self.read("RFElectionLaw/Article35Semantics.lean")
        evaluators = (
            "article35NominationQuotaAssessment",
            "article35DistrictListRouteAssessment",
            "article35NominationProcedureAssessment",
            "article35NonPartyCandidateProposalAssessment",
            "article35Paragraph9Assessment",
            "article35AssociationNameAssessment",
            "article35EmblemSubmissionAssessment",
            "article35NameOrEmblemChangeAfterSubmissionAssessment",
            "article35RepresentativeLocalRuleAssessment",
            "article35AuthorizedRepresentativeEligibilityAssessment",
            "article35UnifiedListSubmissionAssessment",
            "article35UnifiedListCertificationAssessment",
            "article35DistrictListDocumentsAssessment",
            "article35DistrictListCertificationAssessment",
            "article35RefusalReconsiderationAssessment",
            "article35DecisionDeliveryAssessment",
            "article35DistrictCandidateNominatedAssessment",
            "article35PaperListAssessment",
            "article35UncertifiedDistrictListAssessment",
            "article35SharedAssociationDocumentsAssessment",
            "article35PostSubmissionListChangeAssessment",
            "article35ProportionalThresholdAssessment",
            "article35SmallMunicipalBodyAssessment",
            "article35MunicipalProportionalMandatesAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_transition_dates_and_new_reconsideration_rule_are_strict(self):
        source = self.read("RFElectionLaw/Article35Semantics.lean")
        self.assertIn("article35_transitional_dates_are_strict", source)
        self.assertIn("article35FZ261Paragraph14_2_1AppliesToAppointment", source)
        self.assertIn("article35_new_reconsideration_rule_applies_only_after_261fz_date", source)
        self.assertIn("article35_reconsideration_deadline_is_one_day", source)

    def test_candidate_removals_and_refusal_are_separate(self):
        source = self.read("RFElectionLaw/Article35Semantics.lean")
        self.assertIn("article35RefusalLawfulnessAssessment", source)
        self.assertIn("article35_absence_of_candidate_documents_is_candidate_removal_route", source)
        self.assertIn("article35_overrepresented_district_removes_all_candidates_of_that_district", source)

    def test_numeric_and_proportional_rules_are_explicit(self):
        source = self.read("RFElectionLaw/Article35Semantics.lean")
        expected = (
            "article35_nomination_quotas_are_separate",
            "article35_candidate_occurs_only_once_in_unified_list",
            "article35_unified_list_ordinary_certification_period_is_three_days",
            "article35_decision_delivery_deadline_is_24_hours",
            "article35_proportional_threshold_cannot_exceed_five_percent",
            "article35_at_least_two_admitted_lists_must_exceed_half_together",
            "article35_small_settlement_population_trigger_is_strict",
            "article35_small_municipal_body_seat_trigger_is_strict",
            "article35_municipal_proportional_distribution_requires_ten_mandates",
        )
        for theorem in expected:
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article35Semantics.lean")
        docs = self.read("docs/ARTICLE35_SEMANTICS.md")
        self.assertIn("КонсультантПлюс", source)
        self.assertIn("HTTP-копия", docs)
        self.assertIn("не удостоверяет", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
