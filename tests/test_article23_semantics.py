import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article23SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article23Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_thirty_four_structural_addresses_are_preserved(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        provision_ids = (
            "article-23/paragraph-1",
            "article-23/paragraph-1.1",
            "article-23/paragraph-2",
            "article-23/paragraph-3",
            "article-23/paragraph-4",
            "article-23/paragraph-5",
            "article-23/paragraph-6",
            "article-23/paragraph-7",
            "article-23/paragraph-7.a",
            "article-23/paragraph-7.b",
            "article-23/paragraph-8",
            "article-23/paragraph-9",
            "article-23/paragraph-9.1",
            "article-23/paragraph-10",
            "article-23/paragraph-10.a",
            "article-23/paragraph-10.b",
            "article-23/paragraph-10.v",
            "article-23/paragraph-10.g",
            "article-23/paragraph-10.d",
            "article-23/paragraph-10.d1",
            "article-23/paragraph-10.e",
            "article-23/paragraph-10.e1",
            "article-23/paragraph-10.zh",
            "article-23/paragraph-10.z",
            "article-23/paragraph-10.i",
            "article-23/paragraph-10.k",
            "article-23/paragraph-10.l",
            "article-23/paragraph-10.l1",
            "article-23/paragraph-10.l2",
            "article-23/paragraph-10.m",
            "article-23/paragraph-10.1",
            "article-23/paragraph-11",
            "article-23/paragraph-11.1",
            "article-23/paragraph-12",
        )
        self.assertEqual(len(provision_ids), 34)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article23_semantic_inventory_matches_structural_coverage", source
        )

    def test_every_active_node_has_a_subject_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        evaluators = (
            "article23Paragraph1Assessment",
            "article23Paragraph1_1Assessment",
            "article23Paragraph2Assessment",
            "article23Paragraph3Assessment",
            "article23Paragraph4Assessment",
            "article23Paragraph5Assessment",
            "article23Paragraph6Assessment",
            "article23Paragraph7Assessment",
            "article23Paragraph7aAssessment",
            "article23Paragraph7bAssessment",
            "article23Paragraph9Assessment",
            "article23Paragraph9_1Assessment",
            "article23Paragraph10Assessment",
            "article23Paragraph10aAssessment",
            "article23Paragraph10bAssessment",
            "article23Paragraph10vAssessment",
            "article23Paragraph10gAssessment",
            "article23Paragraph10dAssessment",
            "article23Paragraph10d1Assessment",
            "article23Paragraph10eAssessment",
            "article23Paragraph10e1Assessment",
            "article23Paragraph10zhAssessment",
            "article23Paragraph10zAssessment",
            "article23Paragraph10iAssessment",
            "article23Paragraph10kAssessment",
            "article23Paragraph10lAssessment",
            "article23Paragraph10l1Assessment",
            "article23Paragraph10l2Assessment",
            "article23Paragraph10mAssessment",
            "article23Paragraph10_1Assessment",
            "article23Paragraph11Assessment",
            "article23Paragraph11_1Assessment",
            "article23Paragraph12Assessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_legal_boundaries_and_conditional_powers_are_proved(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        theorems = (
            "article23_p3_five_year_term_and_campaign_extension",
            "article23_p3_repeated_and_additional_regional_elections_are_excluded",
            "article23_p4_member_count_has_inclusive_ten_and_fourteen_bounds",
            "article23_p6_requires_equal_appointing_quotas",
            "article23_p7_each_appointing_authority_must_reach_half",
            "article23_p9_requires_a_cec_proposed_member_from_each_authority",
            "article23_p9_1_requires_a_replacement_candidate_and_respects_one_year",
            "article23_p10d1_is_conditional_on_allocated_special_commission_funds",
            "article23_p10z_qualifying_report_must_be_heard",
            "article23_p10z_no_report_is_not_applicable",
            "article23_p10z_unrelated_report_does_not_trigger_hearing_duty",
            "article23_p10z_unknown_trigger_or_hearing_stays_unresolved",
            "article23_p10i_requires_a_cec_assignment",
            "article23_p10l2_data_is_only_due_after_a_local_commission_request",
            "article23_p11_1_local_referral_requires_materials_from_local_organizer",
            "article23_p12_official_printed_publication_is_optional",
            "article23_transition_cutoff_is_strict",
            "article23_transition_note_does_not_infer_referendum_rule",
            "article23_unknown_facts_remain_unresolved",
            "article23_repealed_paragraph_8_has_no_active_legal_force",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_repealed_paragraph_is_not_given_current_force(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        self.assertIn("| .p8 => []", source)
        self.assertIn("activeSemanticProvisionInventory", source)
        self.assertIn("status := .repealed", self.read("RFElectionLaw/Article23.lean"))

    def test_source_and_transition_limits_are_explicit(self):
        source = self.read("RFElectionLaw/Article23Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("29 May 2023", source)
        self.assertIn("does not specify a\nreferendum transition rule", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
