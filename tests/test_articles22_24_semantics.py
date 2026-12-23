import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Articles22To24ExecutableSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_modules_are_imported_by_the_root(self):
        root = self.read("RFElectionLaw.lean")
        for module in (
            "Article20Semantics",
            "Article22Semantics",
            "Article23Semantics",
            "Article24Semantics",
        ):
            with self.subTest(module=module):
                self.assertIn(f"import RFElectionLaw.{module}", root)

    def test_article22_inventory_and_assessors_are_complete(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        ids = (
            "article-22/paragraph-1", "article-22/paragraph-2",
            "article-22/paragraph-3", "article-22/paragraph-3.1",
            "article-22/paragraph-3.2", "article-22/paragraph-3.3",
            "article-22/paragraph-4", "article-22/paragraph-5",
            "article-22/paragraph-6", "article-22/paragraph-6.1",
            "article-22/paragraph-6.2", "article-22/paragraph-7",
            "article-22/paragraph-8", "article-22/paragraph-9",
        )
        self.assertEqual(len(ids), 14)
        for provision_id in ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        evaluators = (
            "article22Paragraph1Assessment", "article22Paragraph2Assessment",
            "article22Paragraph3Assessment", "article22Paragraph31Assessment",
            "article22Paragraph33Assessment", "article22Paragraph4Assessment",
            "article22Paragraph5Assessment", "article22Paragraph6Assessment",
            "article22Paragraph61Assessment", "article22Paragraph62Assessment",
            "article22Paragraph7Assessment", "article22Paragraph8Assessment",
            "article22Paragraph9Assessment", "article22TransitionAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)
        self.assertIn("article22_semantic_inventory_matches_structural_coverage", source)
        self.assertIn("article22_p32_is_historical_not_a_current_rule", source)

    def test_article22_boundary_proofs_exist(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        for theorem in (
            "article22_p31_replacement_requires_same_party_and_three_day_cutoff",
            "article22_p33_party_request_is_blocked_in_first_year",
            "article22_p4_one_member_per_proposer",
            "article22_p5_exact_half_is_allowed",
            "article22_p5_more_than_half_is_prohibited",
            "article22_p61_request_without_prior_timing_is_invalid",
            "article22_p7_default_for_subject_commission_is_ceb",
            "article22_p8_district_and_other_deadlines_differ",
            "article22_p9_delays_new_composition_and_caps_proposal_window",
            "article22_p9_proposal_window_must_be_contiguous_and_thirty_days",
            "article22_transition_cutoff_is_strict",
            "article22_unknown_trigger_is_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_article23_inventory_and_assessors_are_complete(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        ids = (
            "article-23/paragraph-1", "article-23/paragraph-1.1",
            "article-23/paragraph-2", "article-23/paragraph-3",
            "article-23/paragraph-4", "article-23/paragraph-5",
            "article-23/paragraph-6", "article-23/paragraph-7",
            "article-23/paragraph-7.a", "article-23/paragraph-7.b",
            "article-23/paragraph-8", "article-23/paragraph-9",
            "article-23/paragraph-9.1", "article-23/paragraph-10",
            "article-23/paragraph-10.a", "article-23/paragraph-10.b",
            "article-23/paragraph-10.v", "article-23/paragraph-10.g",
            "article-23/paragraph-10.d", "article-23/paragraph-10.d1",
            "article-23/paragraph-10.e", "article-23/paragraph-10.e1",
            "article-23/paragraph-10.zh", "article-23/paragraph-10.z",
            "article-23/paragraph-10.i", "article-23/paragraph-10.k",
            "article-23/paragraph-10.l", "article-23/paragraph-10.l1",
            "article-23/paragraph-10.l2", "article-23/paragraph-10.m",
            "article-23/paragraph-10.1", "article-23/paragraph-11",
            "article-23/paragraph-11.1", "article-23/paragraph-12",
        )
        self.assertEqual(len(ids), 34)
        for provision_id in ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        evaluators = (
            "article23Paragraph1Assessment", "article23Paragraph1_1Assessment", "article23Paragraph11Assessment",
            "article23Paragraph2Assessment", "article23Paragraph3Assessment",
            "article23Paragraph4Assessment", "article23Paragraph5Assessment",
            "article23Paragraph6Assessment", "article23Paragraph7Assessment",
            "article23Paragraph7aAssessment", "article23Paragraph7bAssessment",
            "article23Paragraph9Assessment", "article23Paragraph91Assessment",
            "article23Paragraph10Assessment", "article23Paragraph10aAssessment",
            "article23Paragraph10bAssessment", "article23Paragraph10vAssessment",
            "article23Paragraph10gAssessment", "article23Paragraph10dAssessment",
            "article23Paragraph10d1Assessment", "article23Paragraph10eAssessment",
            "article23Paragraph10e1Assessment", "article23Paragraph10zhAssessment",
            "article23Paragraph10zAssessment", "article23Paragraph10iAssessment",
            "article23Paragraph10kAssessment", "article23Paragraph10lAssessment",
            "article23Paragraph10l1Assessment", "article23Paragraph10l2Assessment",
            "article23Paragraph10mAssessment", "article23Paragraph101Assessment",
            "article23Paragraph11Assessment", "article23Paragraph111Assessment",
            "article23Paragraph12Assessment", "article23TransitionAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)
        self.assertIn("article23_semantic_inventory_matches_structural_coverage", source)
        self.assertIn("article23_p8_is_historical_not_a_current_rule", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_article23_boundary_proofs_exist(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        for theorem in (
            "article23_p3_five_year_term_and_exception",
            "article23_p4_member_count_closed_interval",
            "article23_p6_appointments_must_be_equal",
            "article23_p7_each_authority_has_its_own_half_quota",
            "article23_p9_cec_proposals_required_for_both_appointing_authorities",
            "article23_p10d1_funding_is_conditional_on_special_commission",
            "article23_p10i_document_standards_require_cec_assignment",
            "article23_p10l2_data_is_request_driven",
            "article23_p11_unrelated_complaint_does_not_trigger_special_jurisdiction",
            "article23_p111_referral_is_optional_and_information_grounds_are_alternative",
            "article23_p111_local_referral_requires_organizer_material",
            "article23_transition_cutoff_is_strict",
            "article23_unknown_facts_remain_unresolved",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_article24_remains_repealed_without_current_rules(self):
        source = self.read("RFElectionLaw/Article24Semantics.lean")
        coverage = self.read("RFElectionLaw/Article24.lean")
        self.assertIn("article24CurrentStatus : ProvisionStatus := .repealed", source)
        self.assertIn("article24_current_coverage_is_repealed", source)
        self.assertIn("status := .repealed, rules := []", coverage)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_source_and_coverage_limits_are_preserved(self):
        for path in (
            "RFElectionLaw/Article22Semantics.lean",
            "RFElectionLaw/Article23Semantics.lean",
        ):
            source = self.read(path)
            self.assertIn("26 July 2026", source)
            self.assertIn("does not authenticate that export", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
