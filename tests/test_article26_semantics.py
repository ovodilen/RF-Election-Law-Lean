import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article26SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article26Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_thirty_six_structural_addresses_are_preserved(self):
        source = self.read("RFElectionLaw/Article26Semantics.lean")
        provision_ids = (
            "article-26/paragraph-1",
            "article-26/paragraph-2",
            "article-26/paragraph-3",
            "article-26/paragraph-4",
            "article-26/paragraph-5",
            "article-26/paragraph-6",
            "article-26/paragraph-7",
            "article-26/paragraph-7.a",
            "article-26/paragraph-7.b",
            "article-26/paragraph-7.v",
            "article-26/paragraph-8",
            "article-26/paragraph-8.1",
            "article-26/paragraph-9",
            "article-26/paragraph-9.a",
            "article-26/paragraph-9.b",
            "article-26/paragraph-9.v",
            "article-26/paragraph-9.g",
            "article-26/paragraph-9.d",
            "article-26/paragraph-9.e",
            "article-26/paragraph-9.zh",
            "article-26/paragraph-9.z",
            "article-26/paragraph-9.z1",
            "article-26/paragraph-9.i",
            "article-26/paragraph-9.1",
            "article-26/paragraph-9.1.a",
            "article-26/paragraph-9.1.b",
            "article-26/paragraph-9.1.v",
            "article-26/paragraph-9.1.g",
            "article-26/paragraph-9.1.d",
            "article-26/paragraph-9.1.e",
            "article-26/paragraph-9.1.zh",
            "article-26/paragraph-9.1.z",
            "article-26/paragraph-9.1.i",
            "article-26/paragraph-9.1.k",
            "article-26/paragraph-9.1.l",
            "article-26/paragraph-10",
        )
        self.assertEqual(len(provision_ids), 36)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article26_semantic_inventory_matches_structural_coverage", source
        )

    def test_every_active_node_has_a_subject_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article26Semantics.lean")
        evaluators = (
            "article26Paragraph1Assessment",
            "article26Paragraph2Assessment",
            "article26Paragraph3Assessment",
            "article26Paragraph3EarlyTerminationAssessment",
            "article26Paragraph4Assessment",
            "article26Paragraph5Assessment",
            "article26Paragraph6Assessment",
            "article26Paragraph7Assessment",
            "article26Paragraph7aAssessment",
            "article26Paragraph7bAssessment",
            "article26Paragraph7vAssessment",
            "article26Paragraph8Assessment",
            "article26Paragraph8_1Assessment",
            "article26Paragraph9Assessment",
            "article26Paragraph9aAssessment",
            "article26Paragraph9bAssessment",
            "article26Paragraph9vAssessment",
            "article26Paragraph9gAssessment",
            "article26Paragraph9dAssessment",
            "article26Paragraph9eAssessment",
            "article26Paragraph9zhAssessment",
            "article26Paragraph9zAssessment",
            "article26Paragraph9z1Assessment",
            "article26Paragraph9iAssessment",
            "article26Paragraph9_1Assessment",
            "article26Paragraph9_1aAssessment",
            "article26Paragraph9_1bAssessment",
            "article26Paragraph9_1vAssessment",
            "article26Paragraph9_1gAssessment",
            "article26Paragraph9_1dAssessment",
            "article26Paragraph9_1eAssessment",
            "article26Paragraph9_1zhAssessment",
            "article26Paragraph9_1zAssessment",
            "article26Paragraph9_1iAssessment",
            "article26Paragraph9_1kAssessment",
            "article26Paragraph9_1lAssessment",
            "article26Paragraph10Assessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_term_composition_territory_and_complaint_boundaries_are_proved(self):
        source = self.read("RFElectionLaw/Article26Semantics.lean")
        theorems = (
            "article26_p3_five_year_term_is_exact_and_campaign_extension_is_triggered",
            "article26_p3_early_termination_requires_change_and_cec_consent",
            "article26_p4_legal_person_status_is_subject_law_dependent",
            "article26_p5_member_count_is_between_five_and_fourteen",
            "article26_p7_at_least_half_party_proposals_is_inclusive",
            "article26_p8_multiple_tiks_require_cec_agreement",
            "article26_p8_ship_and_polar_tiks_may_be_formed_by_subject_commission",
            "article26_p8_overseas_tik_requires_federal_law_and_cec",
            "article26_p8_subject_commission_remote_voting_tik_needs_cec_agreement",
            "article26_p8_1_has_distinct_federal_territory_hierarchy_routes",
            "article26_p9_aggregate_requires_ten_separate_results",
            "article26_p9_z1_is_separate_municipal_complaint_jurisdiction",
            "article26_p9_1_local_powers_are_not_applicable_to_other_tiks",
            "article26_p9_1_parent_requires_eleven_separate_results",
            "article26_p10_is_optional_and_has_alternative_illegal_information_grounds",
            "article26_unknown_powers_remain_unresolved",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_external_source_and_transition_limits_are_explicit(self):
        source = self.read("RFElectionLaw/Article26Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("does not authenticate", source)
        self.assertIn("does not authenticate", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
