import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article19SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article19Semantics", root)

    def test_all_seventeen_provisions_have_stable_semantic_addresses(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        provision_ids = (
            "article-19/paragraph-1",
            "article-19/paragraph-2",
            "article-19/paragraph-2.1",
            "article-19/paragraph-2.1.a",
            "article-19/paragraph-2.1.b",
            "article-19/paragraph-2.1.c",
            "article-19/paragraph-2.1.d",
            "article-19/paragraph-2.1.e",
            "article-19/paragraph-2.2",
            "article-19/paragraph-2.3",
            "article-19/paragraph-2.4",
            "article-19/paragraph-3",
            "article-19/paragraph-4",
            "article-19/paragraph-5",
            "article-19/paragraph-5.1",
            "article-19/paragraph-6",
            "article-19/paragraph-7",
        )
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article19_semantic_inventory_matches_structural_coverage", source
        )

    def test_each_norm_has_a_clause_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        declarations = (
            "article19Paragraph1Assessment",
            "article19Paragraph2Assessment",
            "article19Paragraph2AssessmentWithParagraph24",
            "article19Paragraph2_1Assessment",
            "article19Paragraph2_1aAssessment",
            "article19Paragraph2_1bAssessment",
            "article19Paragraph2_1cAssessment",
            "article19Paragraph2_1dAssessment",
            "article19Paragraph2_1dAssessmentWithParagraph24",
            "article19Paragraph2_1AssessmentWithParagraph24",
            "article19Paragraph2_1eAssessment",
            "article19Paragraph2_2Assessment",
            "article19Paragraph2_3Assessment",
            "article19Paragraph2_3AssessmentWithParagraph24",
            "article19Paragraph2_4Assessment",
            "article19Paragraph3Assessment",
            "article19Paragraph4Assessment",
            "article19Paragraph5Assessment",
            "article19Paragraph5_1Assessment",
            "article19Paragraph6VotingAssessment",
            "article19Paragraph6UnitFormationAssessment",
            "article19Paragraph6Assessment",
            "article19Paragraph7Assessment",
            "paragraph23TerritoryQualified",
            "article19TransitionAssessment",
        )
        for declaration in declarations:
            with self.subTest(declaration=declaration):
                self.assertIn(f"def {declaration}", source)

    def test_every_provision_has_a_force_and_source_anchor(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        self.assertIn("def provisionForces", source)
        self.assertIn("def provisionQuoteAnchor", source)
        self.assertIn("every_article19_provision_has_a_legal_force", source)
        self.assertIn("every_article19_provision_has_a_source_anchor", source)

    def test_article19_unknown_triggers_and_deadlines_are_explicit(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        p1_start = source.index("structure Paragraph1Case where")
        p1_end = source.index("def article19Paragraph1Assessment", p1_start)
        self.assertIn("subjectOrLocalReferendumAppointed : Option Bool", source[p1_start:p1_end])
        p6_start = source.index("structure Paragraph6UnitFormationCase where")
        p6_end = source.index("def article19Paragraph6UnitFormationAssessment", p6_start)
        self.assertIn("unitPrecinctFormationAttempted : Option Bool", source[p6_start:p6_end])
        p22_start = source.index("structure Paragraph22Case where")
        p22_end = source.index("def article19Paragraph2_2Assessment", p22_start)
        self.assertIn("daysBeforeVoting : Option Nat", source[p22_start:p22_end])
        for theorem in (
            "article19_p1_unknown_referendum_appointment_with_compliance_is_satisfied",
            "article19_p1_unknown_referendum_appointment_with_missing_common_network_is_unresolved",
            "article19_p6_unknown_unit_formation_attempt_with_compliance_is_satisfied",
            "article19_p6_unknown_unit_formation_attempt_with_failure_is_unresolved",
            "article19_p6_confirmed_absence_of_unit_formation_is_not_applicable",
            "article19_p22_unknown_days_before_voting_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_numeric_and_procedural_boundaries_have_lean_proofs(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        theorems = (
            "article19_p2_ordinary_limit_includes_exactly_three_thousand",
            "article19_p21d_includes_the_express_paragraph24_case",
            "article19_p23_paragraph24_case_can_establish_the_21d_ground",
            "article19_p2_p24_composition_accepts_a_lawful_large_precinct",
            "article19_p2_p24_exception_requires_the_same_precinct_identifier",
            "article19_p2_p24_exception_is_bound_to_the_same_precinct_population",
            "article19_p2_federal_city_local_head_loses_competence_when_regional_law_assigns_it_elsewhere",
            "article19_p5_formation_requires_a_commission_determined_term",
            "article19_p5_mismatched_site_facts_remain_unresolved",
            "article19_p5_facts_must_share_the_precinct_identifier",
            "article19_p51_requires_each_delegated_procedure_to_be_settled",
            "article19_p2_more_than_three_thousand_needs_exception",
            "article19_p2_inapplicable_paragraph24_does_not_authorize_oversized_precinct",
            "article19_p21b_thresholds_are_exact",
            "article19_p21c_requires_reduction_to_exactly_fifteen_hundred",
            "article19_p22_exceptional_boundary_is_seventy_days",
            "article19_p23_federal_campaign_prohibits_triggered_decision",
            "article19_p23_requires_the_selected_21c_ground",
            "article19_p23_outside_territory_does_not_trigger_sequential_approvals",
            "article19_p7_respects_federal_city_publication_authority_transfer",
            "article19_p24_urban_district_threshold_is_strict",
            "article19_p5_normal_route_requires_thirty_days",
            "article19_p5_exceptional_route_requires_three_days_and_agreement",
            "article19_p1_unknown_referendum_appointment_with_compliance_is_satisfied",
            "article19_p1_unknown_referendum_appointment_with_missing_common_network_is_unresolved",
            "article19_p6_unknown_unit_formation_attempt_with_compliance_is_satisfied",
            "article19_p6_unknown_unit_formation_attempt_with_failure_is_unresolved",
            "article19_p6_confirmed_absence_of_unit_formation_is_not_applicable",
            "article19_p22_unknown_days_before_voting_is_unresolved",
            "article19_p51_out_of_subject_precinct_requires_active_right",
            "article19_p51_is_not_applicable_outside_its_subject_election_scope",
            "article19_p51_unknown_scope_remains_unresolved",
            "article19_p21d_unrelated_paragraph24_does_not_suppress_independent_increase_ground",
            "article19_p7_deadline_is_exactly_forty_days",
            "article19_transition_cutoff_is_strict",
            "article19_transition_rejects_invalid_calendar_date",
            "article19_transition_note_does_not_infer_referendum_rule",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_unknown_and_not_applicable_are_not_collapsed(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        shared = self.read("RFElectionLaw/Semantics/Assessment.lean")
        self.assertIn("abbrev Assessment := RFElectionLaw.Semantics.Assessment", source)
        self.assertIn("| unresolved", shared)
        self.assertIn("| notApplicable", shared)
        self.assertIn("registeredEligibleParticipantsOnPrecinct", source)
        self.assertNotIn("registeredElectorsOnPrecinct", source)
        self.assertNotIn("specialProceduresNeedCecRegulation", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_source_authentication_limit_is_preserved(self):
        source = self.read("RFElectionLaw/Article19Semantics.lean")
        coverage = self.read("data/coverage.json")
        self.assertIn("does not advance data/coverage.json", source)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
