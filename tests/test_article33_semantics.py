import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article33SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article33Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article33.lean")
        semantics = self.read("RFElectionLaw/Article33Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article33SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 29)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article33_semantic_inventory_matches_structural_coverage", semantics)

    def test_all_paragraphs_have_executable_assessments(self):
        source = self.read("RFElectionLaw/Article33Semantics.lean")
        evaluators = (
            "article33NominationNoticeAssessment",
            "article33AffiliationDisclosureAssessment",
            "article33CandidateStatementAssessment",
            "article33NominationStatusAssessment",
            "article33AdditionalDisclosureAssessment",
            "article33SupportingDocumentsAssessment",
            "article33IncomePropertyAssessment",
            "article33IncomeDisclosureWithMunicipalException",
            "article33Paragraph3_2VerificationProcedureAssessment",
            "article33OverseasPropertyDisclosureAssessment",
            "article33ThreeYearExpenseDisclosureAssessment",
            "article33ForeignAssetComplianceAssessment",
            "article33ForeignAgentStatusComplianceAssessment",
            "article33PersonalSubmissionAssessment",
            "article33HomeArrestSubmissionAssessment",
            "article33DisabilityAssistanceAssessment",
            "article33VerificationAssessment",
            "article33ForeignAssetCheckGroundsAssessment",
            "article33FinancialRequestAssessment",
            "article33FinancialRequestIdentityAssessment",
            "article33ForeignAgentVerificationAssessment",
            "article33CandidatePublicationAssessment",
            "article33FalseInformationMediaNoticeAssessment",
            "article33NominationPeriodMinimum",
            "article33NominationPeriodEndTimeAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_transition_date_and_candidate_status_are_strict(self):
        source = self.read("RFElectionLaw/Article33Semantics.lean")
        self.assertIn("article33_99fz_transition_date_is_strict", source)
        self.assertIn("article33_candidate_acquires_nominated_status_after_written_consent", source)
        self.assertIn("article33_candidate_does_not_acquire_status_without_written_statement", source)
        self.assertIn("article33_unknown_statement_fact_stays_unresolved", source)

    def test_disclosures_and_document_exceptions_are_conditional(self):
        source = self.read("RFElectionLaw/Article33Semantics.lean")
        self.assertIn("article33_name_change_documents_are_conditional", source)
        self.assertIn("article33_municipal_disclosure_exception_threshold_is_five_thousand", source)
        self.assertIn("article33_three_year_expense_threshold_is_strictly_greater", source)
        self.assertIn("article33_statement_allows_party_or_one_other_association_but_not_both", source)
        self.assertIn("numberOfOtherPublicAssociationsDisclosed = 0", source)

    def test_home_arrest_constitutional_procedure_is_explicit(self):
        source = self.read("RFElectionLaw/Article33Semantics.lean")
        self.assertIn("34-P", source)
        self.assertIn("article33AffiliationDisclosureAssessment", source)
        self.assertIn("article33_home_arrest_attorney_may_submit_with_proven_defense_status", source)
        self.assertIn("article33_home_arrest_other_representative_requires_notarized_power", source)
        self.assertIn("article33_home_arrest_requires_copy_of_court_order", source)
        self.assertIn("notarialOpportunityProvidedDespiteHomeArrestRestrictions", source)

    def test_verification_deadlines_and_periods_are_explicit(self):
        source = self.read("RFElectionLaw/Article33Semantics.lean")
        expected = (
            "article33_verification_periods_are_ten_and_twenty_days",
            "article33_late_request_uses_commission_set_deadline",
            "article33_interagency_check_requires_qualified_signature",
            "article33_nomination_period_minima_are_40_30_20_days",
            "article33_subject_and_municipal_periods_end_at_six_pm_local",
        )
        for theorem in expected:
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article33Semantics.lean")
        docs = self.read("docs/ARTICLE33_SEMANTICS.md")
        self.assertIn("КонсультантПлюс", source)
        self.assertIn("HTTP-копия", docs)
        self.assertIn("не удостоверяет", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
