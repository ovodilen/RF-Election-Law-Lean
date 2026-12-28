import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Articles13To16EvidenceSemanticsTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_all_four_modules_are_in_the_default_library(self):
        root = self.read("RFElectionLaw.lean")
        for module in (
            "RFElectionLaw.Semantics.Assessment",
            "RFElectionLaw.Article13Semantics",
            "RFElectionLaw.Article14Semantics",
            "RFElectionLaw.Article15Semantics",
            "RFElectionLaw.Article16Semantics",
        ):
            with self.subTest(module=module):
                self.assertIn(f"import {module}", root)

    def test_article13_covers_all_four_paragraphs_and_unknown_facts(self):
        source = self.read("RFElectionLaw/Article13Semantics.lean")
        for declaration in (
            "def paragraph1Assessment",
            "def paragraph2RefusalAssessment",
            "def paragraph3Assessment",
            "def paragraph4AdditionalExclusionAssessment",
            "article13_p1_unknown_trigger_is_not_assumed_absent",
            "article13_p2_no_refusal_is_not_a_duty_breach",
            "article13_p2_unknown_authority_stays_unresolved",
            "article13_p2_known_other_authority_remains_violated",
            "article13_p2_unknown_refusal_by_unauthorized_authority_stays_unresolved",
            "article13_p3_unknown_authority_stays_unresolved",
            "article13_p3_known_other_authority_does_not_establish_standstill",
            "article13_p3_unknown_same_meaning_fact_stays_unresolved",
            "article13_p4_unknown_use_of_additional_exclusion_stays_unresolved",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(declaration, source)

    def test_article14_preserves_distinct_initiative_routes(self):
        source = self.read("RFElectionLaw/Article14Semantics.lean")
        for declaration in (
            "def paragraph1Assessment",
            "def paragraph2Assessment",
            "def paragraph3CitizenGroupAssessment",
            "def membershipCountMeetsThreshold",
            "article14_p3_citizen_group_unknown_size_rule_is_unresolved",
            "article14_p3_citizen_group_below_minimum_is_violated",
            "article14_p3_citizen_group_exact_minimum_is_satisfied",
            "article14_p3_citizen_group_wrong_threshold_source_is_violated",
            "def paragraph3AssociationAssessment",
            "def paragraph3GoverningUnitAssessment",
            "def paragraph4Assessment",
            "article14_p3_missing_registration_date_is_unresolved",
            "article14_p3_unknown_association_kind_stays_unresolved",
            "article14_p3_known_other_association_is_violated",
            "article14_p3_unknown_federal_association_attempt_stays_unresolved",
            "article14_p3_citizen_group_unknown_size_rule_is_unresolved",
            "article14_p3_citizen_group_below_minimum_is_violated",
            "article14_p3_citizen_group_exact_minimum_is_satisfied",
            "article14_p3_citizen_group_wrong_threshold_source_is_violated",
            "article14_p4_wrong_receiving_authority_is_violated",
            "article14_p4_unknown_receiving_authority_stays_unresolved",
            "article14_p4_no_appointment_request_does_not_make_signatures_overdue",
            "article14_p4_unknown_appointment_request_stays_unresolved",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(declaration, source)

    def test_article14_unknown_categories_stay_unresolved(self):
        source = self.read("RFElectionLaw/Article14Semantics.lean")
        docs = self.read("docs/ARTICLE14_FORMALIZATION.md")
        self.assertIn("kind : Option Article14AssociationKind", source)
        self.assertIn(
            "receivingAuthority : Option Article14SignatureReceivingAuthority",
            source,
        )
        self.assertIn("kind := none", source)
        self.assertIn("receivingAuthority := none", source)
        self.assertIn("some .other", source)
        self.assertIn("unresolved", docs.lower())
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_article15_preserves_authority_and_calendar_boundaries(self):
        source = self.read("RFElectionLaw/Article15Semantics.lean")
        for declaration in (
            "def paragraph1Assessment",
            "def paragraph2MeritsDecisionAssessment",
            "def paragraph3FederalAppointmentAssessment",
            "def paragraph4SubjectAppointmentAssessment",
            "def paragraph5Assessment",
            "def paragraph6Assessment",
            "def paragraph7Assessment",
            "def paragraph8Assessment",
            "article15_p5_unknown_court_fallback_fact_stays_unresolved",
            "article15_p5_unknown_authority_stays_unresolved",
            "article15_p5_known_other_authority_remains_violated",
            "article15_p5_is_only_applicable_to_local_referenda",
            "article15_p6_local_exact_45_day_lead_time_is_satisfied",
            "article15_p7_delay_over_90_days_is_violated",
            "article15_p7_unknown_federal_postponement_action_stays_unresolved",
            "article15_p8_publication_on_fifth_day_is_satisfied",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(declaration, source)

    def test_article15_unknown_purpose_stays_unresolved_and_known_other_is_violated(self):
        source = self.read("RFElectionLaw/Article15Semantics.lean")
        self.assertIn("level : ReferendumLevel", source)
        self.assertIn("conditionalDuty (some (facts.level == .local))", source)
        self.assertIn("theorem article15_p5_is_only_applicable_to_local_referenda", source)
        self.assertIn("purpose : Option PostponementPurpose", source)
        self.assertIn(
            "facts.purpose.map (fun purpose => purpose != .other)", source
        )
        self.assertIn("theorem article15_p7_unknown_purpose_stays_unresolved", source)
        self.assertIn(
            "theorem article15_p7_known_unauthorized_purpose_is_violated", source
        )
        self.assertIn("theorem article15_p7_both_enumerated_purposes_are_allowed", source)

    def test_article16_keeps_report_triggers_and_unknown_personal_data_separate(self):
        source = self.read("RFElectionLaw/Article16Semantics.lean")
        for declaration in (
            "def paragraph1Assessment",
            "def paragraph2Assessment",
            "def paragraph3Assessment",
            "article16_p2_unknown_authority_stays_unresolved",
            "article16_p2_known_other_authority_is_violated",
            "def paragraph4Assessment",
            "def paragraph5Assessment",
            "def paragraph6Assessment",
            "def paragraph7Assessment",
            "def paragraph8Assessment",
            "def paragraph9Assessment",
            "def paragraph9_1Assessment",
            "def paragraph10Assessment",
            "def paragraph11Assessment",
            "def paragraph12Assessment",
            "article16_p5_no_reportable_event_is_not_applicable",
            "article16_p5_known_missing_document_number_is_violated",
            "article16_p5_city_recipient_without_subject_law_is_violated",
            "article16_p5_city_recipient_unknown_subject_law_stays_unresolved",
            "article16_p5_city_recipient_wrong_location_is_violated",
            "article16_p5_city_recipient_unknown_location_stays_unresolved",
            "article16_p5_city_recipient_with_law_and_matching_location_is_satisfied",
            "article16_p5_ordinary_local_authority_needs_no_city_conditions",
            "article16_p9_no_information_from_paragraphs5_to8_is_not_applicable",
            "article16_p12_unknown_person_status_is_not_assumed",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(declaration, source)

    def test_unknown_legal_authorities_stay_unresolved(self):
        article13 = self.read("RFElectionLaw/Article13Semantics.lean")
        article15 = self.read("RFElectionLaw/Article15Semantics.lean")
        article16 = self.read("RFElectionLaw/Article16Semantics.lean")
        self.assertIn("authority : Option AppointmentDecisionAuthority", article13)
        self.assertIn("authority : Option RepeatQuestionPeriodAuthority", article13)
        self.assertIn(
            "authority : Option Article15LocalAppointmentAuthority", article15
        )
        self.assertIn(
            "authority : Option Article16MunicipalRegistrationAuthority", article16
        )
        self.assertIn("| some .other => some false", article16)
        self.assertIn("authority := some .other", article16)
        for source in (article13, article15, article16):
            self.assertIn("| none => none", source)
            self.assertIn("authority := none", source)
            self.assertNotIn("sorry", source)
            self.assertNotIn("axiom ", source)

    def test_existing_bool_apis_remain_available(self):
        expected = {
            "RFElectionLaw/Article13.lean": (
                "def article13Paragraph1BarsReferendum",
                "def article13Paragraph2MayRefuse",
                "def article13Paragraph3BarsRepeatedQuestion",
            ),
            "RFElectionLaw/Article14.lean": (
                "def article14Paragraph1HasInitiativeRight",
                "def article14Paragraph3AssociationMayNominate",
                "def article14Paragraph4SubmissionAssessment",
            ),
            "RFElectionLaw/Article15.lean": (
                "def article15Paragraph1MustAppoint",
                "def article15Paragraph5AppointmentComplies",
                "def article15Paragraph7MayPostpone",
                "def article15Paragraph8PublicationComplies",
            ),
            "RFElectionLaw/Article16.lean": (
                "def article16Paragraph2RegistrationAssessment",
                "def article16Paragraph5ReportComplies",
                "def article16Paragraph9TransferComplies",
                "def article16Paragraph12RightsPreserved",
            ),
        }
        for path, declarations in expected.items():
            source = self.read(path)
            for declaration in declarations:
                with self.subTest(path=path, declaration=declaration):
                    self.assertIn(declaration, source)

    def test_new_assessment_modules_have_no_placeholders_or_new_axioms(self):
        for path in (
            "RFElectionLaw/Semantics/Assessment.lean",
            "RFElectionLaw/Article13Semantics.lean",
            "RFElectionLaw/Article14Semantics.lean",
            "RFElectionLaw/Article15Semantics.lean",
            "RFElectionLaw/Article16Semantics.lean",
        ):
            with self.subTest(path=path):
                source = self.read(path)
                self.assertNotIn("sorry", source)
                self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
