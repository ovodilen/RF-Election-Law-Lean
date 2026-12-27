import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article29SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article29Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article29.lean")
        semantics = self.read("RFElectionLaw/Article29Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article29SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 83)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article29_semantic_inventory_matches_structural_coverage", semantics)

    def test_repealed_paragraphs_remain_historical_only(self):
        semantics = self.read("RFElectionLaw/Article29Semantics.lean")
        structure = self.read("RFElectionLaw/Article29.lean")
        self.assertEqual(structure.count("status := .repealed"), 2)
        self.assertIn('def article29Paragraph9Status : String := "repealed"', semantics)
        self.assertIn('def article29Paragraph27Status : String := "repealed"', semantics)
        self.assertIn("article29_repealed_paragraphs_have_no_current_rules", semantics)

    def test_major_clause_groups_have_executable_evaluators(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        evaluators = (
            "article29Paragraph1Assessment",
            "article29Paragraph2Assessment",
            "article29Paragraph3Assessment",
            "article29Paragraph4Assessment",
            "article29Paragraph4_1Assessment",
            "article29Paragraph5Assessment",
            "article29Paragraph6aAssessment",
            "article29Paragraph6bAssessment",
            "article29Paragraph6_1Assessment",
            "article29Paragraph6_2Assessment",
            "article29Paragraph6_3Assessment",
            "article29Paragraph7Assessment",
            "article29Paragraph8Assessment",
            "article29Paragraph10Assessment",
            "article29Paragraph11Assessment",
            "article29Paragraph11_1Assessment",
            "article29Paragraph12Assessment",
            "article29Paragraph13Assessment",
            "article29Paragraph14Assessment",
            "article29Paragraph15Assessment",
            "article29Paragraph15_1Assessment",
            "article29Paragraph15_2Assessment",
            "article29Paragraph15_3Assessment",
            "article29Paragraph15_4Assessment",
            "article29Paragraph15_5Assessment",
            "article29Paragraph16Assessment",
            "article29Paragraph16_1Assessment",
            "article29Paragraph17Assessment",
            "article29Paragraph17_1Assessment",
            "article29Paragraph17_2Assessment",
            "article29Paragraph18Assessment",
            "article29Paragraph18_1Assessment",
            "article29Paragraph19Assessment",
            "article29Paragraph20Assessment",
            "article29Paragraph21Assessment",
            "article29Paragraph21_1Assessment",
            "article29Paragraph21_2Assessment",
            "article29Paragraph21_3Assessment",
            "article29Paragraph22Assessment",
            "article29Paragraph23RightsAssessment",
            "article29Paragraph23_1Assessment",
            "article29Paragraph24Assessment",
            "article29Paragraph25Assessment",
            "article29Paragraph26Assessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_constitutional_court_exception_is_narrow_and_proved(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        self.assertIn("Judgment No. 14-P", source)
        self.assertIn("https://www.consultant.ru/document/cons_doc_LAW_101794/", source)
        self.assertIn(
            "article29_p1_foreign_residence_permit_alone_does_not_exclude_territorial_member",
            source,
        )
        self.assertIn(
            "article29_p1_foreign_citizenship_remains_disqualifying_for_territorial_member",
            source,
        )
        self.assertIn(
            "article29_p8_residence_permit_only_does_not_end_territorial_member_powers",
            source,
        )

    def test_permissions_are_not_misclassified_as_mandatory_appointments_or_payments(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        for theorem in (
            "article29_p17_1_optional_reimbursement_is_not_a_duty",
            "article29_p17_2_optional_deg_reimbursement_is_not_a_duty",
            "article29_p20_not_appointing_an_advisory_member_is_not_a_breach",
            "article29_p21_not_appointing_a_referendum_member_is_not_a_breach",
            "article29_p26_not_replacing_an_advisory_member_is_not_a_breach",
            "article29_p26_unknown_replacement_action_stays_unresolved",
            "article29_p6_2_unknown_early_release_attempt_with_all_conditions_met_is_satisfied",
            "article29_p26_unknown_replacement_attempt_with_all_conditions_met_is_satisfied",
            "article29_p26_candidate_replacement_exceeds_limit",
            "article29_p26_fifth_replacement_is_allowed",
            "article29_p26_sixth_replacement_is_not_allowed",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_p18_and_p18_1_keep_competent_authorities_separate(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        self.assertIn("article29Paragraph18_1AuthorityApplies", source)
        self.assertIn("article29Paragraph18_1Assessment", source)
        self.assertIn(
            "article29_p18_and_p18_1_use_distinct_investigative_authorities",
            source,
        )

    def test_boundaries_and_transitions_are_proved(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        theorems = (
            "article29_p2_different_district_exception_is_limited_to_three_commission_types",
            "article29_p3_any_managerial_power_establishes_direct_subordination",
            "article29_p6_resignation_lockout_has_severe_illness_exception",
            "article29_p6_2_nonexercise_of_early_release_power_is_not_a_breach",
            "article29_p6_2_unknown_early_release_action_stays_unresolved",
            "article29_p6_2_attempted_release_requires_a_motivated_representation",
            "article29_p6_2_valid_representation_and_decision_are_satisfied",
            "article29_p7_lawful_composition_requires_suspension_not_termination",
            "article29_p10_campaign_authority_period_is_shorter_than_ordinary_period",
            "article29_p10_no_decision_during_three_day_window_stays_unresolved",
            "article29_p10_no_decision_after_three_day_window_is_violated",
            "article29_p10_decision_on_third_day_is_satisfied",
            "article29_p10_late_decision_is_violated",
            "article29_p10_unknown_decision_record_stays_unresolved",
            "article29_p10_primary_authority_timely_decision_disables_fallback",
            "article29_p10_unknown_primary_decision_keeps_fallback_unresolved",
            "article29_p11_campaign_and_non_campaign_replacement_routes_are_distinct",
            "article29_p11_fallback_requires_the_competent_authority",
            "article29_p12_subject_commission_chair_requires_higher_education",
            "article29_p14_region_may_leave_additional_fulltime_work_unauthorized",
            "article29_p14_authorized_fulltime_work_requires_payment_rules",
            "article29_p14_unknown_regional_authorization_stays_unresolved",
            "article29_p16_other_permanent_commission_has_no_unstated_comparator",
            "article29_p16_1_other_permanent_commission_guarantees_are_regional",
            "article29_p19_protects_decisive_member_until_term_end",
            "article29_p21_3_one_commission_and_one_appointer_are_both_required",
            "article29_p22_prohibited_acts_do_not_remove_observation_right",
            "article29_99fz_transition_cutoff_is_strict",
            "article29_184fz_p23_transition_cutoff_is_strict",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_unknown_event_evidence_is_not_treated_as_non_occurrence(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        theorems = (
            "article29_p4_1_unknown_court_representation_stays_unresolved",
            "article29_p6a_unknown_resignation_submission_stays_unresolved",
            "article29_p6a_unknown_results_status_stays_unresolved",
            "article29_p6a_severe_illness_exception_overrides_unknown_results_status",
            "article29_p13_unknown_fulltime_choice_stays_unresolved",
            "article29_p15_1b_unknown_gift_receipt_stays_unresolved",
            "article29_p15_1b_unknown_buyback_request_stays_unresolved",
            "article29_p15_1b_buyback_requires_prior_transfer_to_commission",
            "article29_p15_1b_unknown_transfer_for_requested_buyback_stays_unresolved",
            "article29_p15_1b_no_buyback_request_does_not_require_transfer_record",
            "article29_p15_1b_completed_transfer_satisfies_unknown_exemption_status",
            "article29_required_when_unknown_trigger_with_compliance_is_satisfied",
            "article29_required_when_unknown_trigger_with_failure_stays_unresolved",
            "article29_required_when_unknown_trigger_with_unknown_requirement_stays_unresolved",
            "article29_p17_unknown_additional_payment_stays_unresolved",
            "article29_p17_unknown_main_job_release_stays_unresolved",
            "article29_p18_unknown_detention_request_stays_unresolved",
            "article29_p18_unknown_judicial_penalty_stays_unresolved",
            "article29_p15_1b_unknown_gift_receipt_with_all_conditions_met_is_satisfied",
            "article29_p17_unknown_additional_payment_with_compliant_conditions_is_satisfied",
            "article29_p18_unknown_detention_request_with_consent_is_satisfied",
            "article29_p18_unknown_judicial_penalty_with_consent_is_satisfied",
            "article29_p20_unknown_appointment_attempt_stays_unresolved",
            "article29_p21_unknown_appointment_attempt_stays_unresolved",
            "article29_p21_2_unknown_protocol_drafting_stays_unresolved",
            "article29_p24_unknown_refusal_appeal_stays_unresolved",
            "article29_p24_unknown_early_withdrawal_stays_unresolved",
            "article29_p4_1_unknown_representation_with_known_authority_is_satisfied",
            "article29_p6a_unknown_resignation_submission_outside_blackout_is_satisfied",
            "article29_p6a_unknown_submission_with_known_severe_illness_is_satisfied",
            "article29_p14_unknown_regional_authorization_with_payment_rules_is_satisfied",
            "article29_p20_unknown_appointment_attempt_with_all_conditions_met_is_satisfied",
            "article29_p21_unknown_appointment_attempt_with_all_conditions_met_is_satisfied",
            "article29_p21_2_unknown_protocol_drafting_with_authorization_is_satisfied",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_external_source_and_authentication_limits_are_explicit(self):
        source = self.read("RFElectionLaw/Article29Semantics.lean")
        docs = self.read("docs/ARTICLE29_SEMANTICS.md")
        self.assertIn("edition dated", source)
        self.assertIn("does not authenticate", source)
        self.assertIn("не удостоверяет криптографически", docs)
        self.assertIn("КонсультантПлюс", docs)
        self.assertIn("ГАРАНТ", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
