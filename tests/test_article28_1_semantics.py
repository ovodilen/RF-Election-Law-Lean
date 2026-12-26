import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article28_1ExecutableSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_reachable_from_default_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article28_1", root)
        self.assertIn("import RFElectionLaw.Article28_1Semantics", root)

    def test_all_nine_structural_paragraphs_have_semantic_addresses(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for paragraph in range(1, 10):
            self.assertIn(f'"article-28.1/paragraph-{paragraph}"', source)
        self.assertIn(
            "article28_1_semantic_inventory_matches_structural_coverage", source
        )
        self.assertIn("article28_1_structural_coverage_is_valid", source)

    def test_paragraph_1_checks_competence_and_statutory_handling(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        self.assertIn("article28_1Paragraph1Assessment", source)
        self.assertIn("handlingWithinCompetenceOrProperlyReferred", source)
        self.assertNotIn("matterWithinCommissionCompetence", source)
        self.assertIn("handlingFollowsThisFederalLaw", source)
        self.assertIn("article28_1_p1_unknown_competence_stays_unresolved", source)

    def test_paragraph_2_models_all_electronic_routes_and_transition_note(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for declaration in (
            "article28_1Paragraph2Assessment",
            "identityAuthenticationCapabilityAvailable",
            "identityAndAuthenticationCompletedThroughPermittedSystem",
            "commissionDesignatedByCecForElectronicAppeals",
            "electronicMethodAndProcessingFollowCecProcedure",
            "article28_1_p2_transitional_no_capability_does_not_require_authentication",
            "article28_1_p2_other_commission_needs_cec_designation_and_procedure",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_3_distinguishes_persons_forms_and_optional_patronymic(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for declaration in (
            "article28_1Paragraph3Assessment",
            "applicantHasPatronymic",
            "organizationNameProvided",
            "replyPostalAddressProvided",
            "signedByApplicantOrAuthorizedRepresentative",
            "replyEmailAddressProvided",
            "article28_1_p3_patronymic_is_optional_when_absent",
            "article28_1_p3_patronymic_is_required_when_present",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_4_has_distinct_five_and_seven_day_routes(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for declaration in (
            "article28_1Paragraph4Assessment",
            "article28_1ForwardingAssessment",
            "article28_1_p4_campaign_pre_result_referral_uses_five_days",
            "article28_1_p4_sixth_day_campaign_referral_is_late",
            "article28_1_p4_other_period_referral_uses_seven_days",
            "article28_1_p4_unrelated_appeal_uses_seven_days",
            "article28_1_p4_no_referral_due_while_deadline_is_open",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_5_scope_and_extension_are_separate(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for declaration in (
            "article28_1Paragraph5Trigger",
            "article28_1Paragraph5DeadlineAssessment",
            "article28_1Paragraph5ExtensionAssessment",
            "considerationCompleted",
            "article28_1Paragraph5Assessment",
            "article28_1_p5_rights_appeal_during_campaign_is_outside_this_deadline",
            "article28_1_p5_outside_campaign_appeal_has_thirty_day_term",
            "article28_1_p5_after_results_appeal_has_thirty_day_term",
            "article28_1_p5_extension_requires_exceptional_ground_and_authority",
            "article28_1_p5_extension_cannot_exceed_thirty_days",
            "article28_1_p5_pending_review_before_deadline_is_unresolved",
            "article28_1_p5_pending_review_after_deadline_is_violated",
            "article28_1_p5_lawful_ten_day_extension_allows_completion_by_day_forty",
            "article28_1_p5_unlawful_extension_is_violated_even_if_review_is_timely",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_6_distinguishes_missing_requisites_and_unreadable_text(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for declaration in (
            "article28_1Paragraph6NoAnswerTrigger",
            "article28_1Paragraph6NoticeRequirement",
            "article28_1Paragraph6Assessment",
            "article28_1_p6_missing_name_means_no_answer",
            "article28_1_p6_unreadable_text_requires_notice_when_addressable",
            "article28_1_p6_late_notice_is_violated",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_7_discretionary_powers_are_not_treated_as_duties(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        self.assertIn("conditionalPermission", source)
        for declaration in (
            "article28_1Paragraph7AbuseAssessment",
            "article28_1Paragraph7TerminationAssessment",
            "article28_1_p7_abusive_nonresponse_requires_notice",
            "article28_1_p7_repeated_answers_without_new_arguments_allow_termination",
            "article28_1_p7_termination_with_new_arguments_is_violated",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_8_is_limited_to_state_body_commissions(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        for declaration in (
            "article28_1Paragraph8ReceptionAssessment",
            "article28_1Paragraph8OralResponseAssessment",
            "article28_1Paragraph8WrittenSubmissionAssessment",
            "article28_1_p8_non_state_commission_has_no_personal_reception_duty",
            "article28_1_p8_verification_uses_applicable_written_deadline",
        ):
            self.assertIn(declaration, source)

    def test_fz115_cec_electronic_submission_transition_deadline(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        docs = self.read("docs/ARTICLE28_1_SEMANTICS.md")
        for declaration in (
            "CECParagraph2TransitionCase",
            "article28_1EntryIntoForceAssessment",
            "article28_1_pre_publication_relationship_is_not_applicable",
            "article28_1_publication_day_is_in_scope",
            "article28_1CecTransitionAssessment",
            "article28_1_fz115_cec_definition_on_deadline_is_satisfied",
            "article28_1_fz115_cec_definition_after_deadline_is_violated",
            "article28_1_fz115_cec_deadline_not_yet_expired_stays_unresolved",
        ):
            self.assertIn(declaration, source)
        self.assertIn("115-ФЗ", docs)
        self.assertIn("1 июля 2025", docs)

    def test_paragraph_9_is_an_explicit_scope_exclusion(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        self.assertIn("article28_1Paragraph9Assessment", source)
        self.assertIn("article28_1_p9_specific_67fz_procedure_excludes_article28_1", source)
        self.assertIn("article28_1_p9_unknown_alternative_procedure_stays_unresolved", source)

    def test_source_limits_are_preserved_and_no_placeholders_are_added(self):
        source = self.read("RFElectionLaw/Article28_1Semantics.lean")
        docs = self.read("docs/ARTICLE28_1_SEMANTICS.md")
        coverage = self.read("data/coverage.json")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("не удостоверяет", docs)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
