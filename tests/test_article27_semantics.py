import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article27SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article27Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_thirty_four_structural_addresses_are_preserved(self):
        source = self.read("RFElectionLaw/Article27Semantics.lean")
        provision_ids = (
            "article-27/paragraph-1",
            "article-27/paragraph-1.1",
            "article-27/paragraph-1.2",
            "article-27/paragraph-1.2-1",
            "article-27/paragraph-1.3",
            "article-27/paragraph-2",
            "article-27/paragraph-3",
            "article-27/paragraph-3.a",
            "article-27/paragraph-3.b",
            "article-27/paragraph-3.v",
            "article-27/paragraph-3.1",
            "article-27/paragraph-3.2",
            "article-27/paragraph-4",
            "article-27/paragraph-5",
            "article-27/paragraph-5.a",
            "article-27/paragraph-5.b",
            "article-27/paragraph-5.v",
            "article-27/paragraph-5.1",
            "article-27/paragraph-5.2",
            "article-27/paragraph-6",
            "article-27/paragraph-6.a",
            "article-27/paragraph-6.b",
            "article-27/paragraph-6.v",
            "article-27/paragraph-6.g",
            "article-27/paragraph-6.d",
            "article-27/paragraph-6.e",
            "article-27/paragraph-6.zh",
            "article-27/paragraph-6.z",
            "article-27/paragraph-6.i",
            "article-27/paragraph-6.k",
            "article-27/paragraph-6.l",
            "article-27/paragraph-6.m",
            "article-27/paragraph-6.n",
            "article-27/paragraph-7",
        )
        self.assertEqual(len(provision_ids), 34)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article27_semantic_inventory_matches_structural_coverage", source
        )

    def test_each_active_clause_has_a_subject_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article27Semantics.lean")
        evaluators = (
            "article27Paragraph1Assessment",
            "article27Paragraph1_1Assessment",
            "article27Paragraph1_2Assessment",
            "article27Paragraph1_2_1Assessment",
            "article27Paragraph1_3Assessment",
            "article27Paragraph2Assessment",
            "article27Paragraph3Assessment",
            "article27Paragraph3_1Assessment",
            "article27Paragraph3_2Assessment",
            "article27Paragraph4Assessment",
            "article27Paragraph5Assessment",
            "article27Paragraph5aAssessment",
            "article27Paragraph5bAssessment",
            "article27Paragraph5vAssessment",
            "article27Paragraph5_1Assessment",
            "article27Paragraph5_2Assessment",
            "article27Paragraph6Assessment",
            "article27Paragraph6aAssessment",
            "article27Paragraph6bAssessment",
            "article27Paragraph6vAssessment",
            "article27Paragraph6gAssessment",
            "article27Paragraph6dAssessment",
            "article27Paragraph6zhAssessment",
            "article27Paragraph6zAssessment",
            "article27Paragraph6iAssessment",
            "article27Paragraph6kAssessment",
            "article27Paragraph6mAssessment",
            "article27Paragraph6nAssessment",
            "article27Paragraph7Assessment",
            "article27TransitionAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_special_precinct_routes_and_time_limits_are_distinct(self):
        source = self.read("RFElectionLaw/Article27Semantics.lean")
        self.assertIn("article27Paragraph1_1FormationRoute", source)
        self.assertIn("article27Paragraph1_2_1Ground", source)
        self.assertIn("article27Paragraph1_3Assessment", source)
        self.assertIn("article27SpecialTenDayTrigger", source)
        self.assertIn("article27Paragraph3_2Assessment", source)
        self.assertIn("article27_p1_1_normal_and_exceptional_deadlines_are_distinct", source)
        self.assertIn("1 ≤ caseData.daysBeforeVoting", source)
        self.assertIn("daysBeforeVoting := 0", source)
        self.assertIn("daysBeforeVoting := 2", source)

    def test_exact_boundaries_and_transition_notes_have_lean_proofs(self):
        source = self.read("RFElectionLaw/Article27Semantics.lean")
        theorems = (
            "article27_p3_under_1001_boundary",
            "article27_p3_2001_overlap_is_preserved",
            "article27_p3_1_overlap_at_1001_is_not_created",
            "article27_p2_term_range_is_one_to_five_years",
            "article27_p2_special_uik_requires_ten_day_minimum_when_triggered",
            "article27_p3_1_additional_members_are_capped_at_four",
            "article27_p3_2_overseas_large_precinct_exempts_maximum",
            "article27_p5_half_of_uik_members_is_inclusive",
            "article27_p6_requires_eleven_active_subpoint_assessments",
            "article27_p6_repealed_e_and_l_have_no_current_force",
            "article27_p7_municipal_tik_powers_are_conditional",
            "article27_transition_notes_are_independent",
            "article27_transition_rejects_invalid_date",
            "article27_unknown_special_site_deadline_remains_unresolved",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_repealed_subpoints_have_no_current_force(self):
        source = self.read("RFElectionLaw/Article27Semantics.lean")
        self.assertIn("| .p6e | .p6l => []", source)
        coverage = self.read("RFElectionLaw/Article27.lean")
        self.assertIn("status := .repealed", coverage)

    def test_source_and_both_transition_cutoffs_are_explicit(self):
        source = self.read("RFElectionLaw/Article27Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("29 May 2023", source)
        self.assertIn("2 May 2026", source)
        self.assertIn("does not authenticate", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
