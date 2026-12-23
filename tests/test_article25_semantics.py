import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article25SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article25Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_twenty_five_structural_addresses_are_preserved(self):
        source = self.read("RFElectionLaw/Article25Semantics.lean")
        provision_ids = (
            "article-25/paragraph-1",
            "article-25/paragraph-2",
            "article-25/paragraph-3",
            "article-25/paragraph-4",
            "article-25/paragraph-5",
            "article-25/paragraph-6",
            "article-25/paragraph-7",
            "article-25/paragraph-7.a",
            "article-25/paragraph-7.b",
            "article-25/paragraph-7.1",
            "article-25/paragraph-7.1.a",
            "article-25/paragraph-7.1.b",
            "article-25/paragraph-7.1.v",
            "article-25/paragraph-8",
            "article-25/paragraph-8.a",
            "article-25/paragraph-8.b",
            "article-25/paragraph-8.v",
            "article-25/paragraph-8.g",
            "article-25/paragraph-8.d",
            "article-25/paragraph-8.e",
            "article-25/paragraph-8.zh",
            "article-25/paragraph-8.z",
            "article-25/paragraph-8.i",
            "article-25/paragraph-8.k",
            "article-25/paragraph-9",
        )
        self.assertEqual(len(provision_ids), 25)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article25_semantic_inventory_matches_structural_coverage", source
        )

    def test_each_active_clause_has_a_subject_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article25Semantics.lean")
        evaluators = (
            "article25Paragraph1Assessment",
            "article25Paragraph2Assessment",
            "article25Paragraph3Assessment",
            "article25Paragraph6Assessment",
            "article25Paragraph7Assessment",
            "article25Paragraph7aAssessment",
            "article25Paragraph7bAssessment",
            "article25Paragraph7_1Assessment",
            "article25Paragraph7_1aAssessment",
            "article25Paragraph7_1bAssessment",
            "article25Paragraph7_1vAssessment",
            "article25Paragraph8Assessment",
            "article25Paragraph8aAssessment",
            "article25Paragraph8bAssessment",
            "article25Paragraph8vAssessment",
            "article25Paragraph8gAssessment",
            "article25Paragraph8dAssessment",
            "article25Paragraph8eAssessment",
            "article25Paragraph8zhAssessment",
            "article25Paragraph8zAssessment",
            "article25Paragraph8iAssessment",
            "article25Paragraph8kAssessment",
            "article25Paragraph9Assessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_expiry_and_appointment_quota_boundaries_have_lean_proofs(self):
        source = self.read("RFElectionLaw/Article25Semantics.lean")
        theorems = (
            "article25_p2_two_month_expiry_boundary_is_inclusive",
            "article25_p2_counting_complaint_or_court_case_blocks_ordinary_expiry",
            "article25_p2_appeal_route_ends_after_decision_execution",
            "article25_p7_subject_election_half_quota_is_inclusive",
            "article25_p7_1_municipal_half_quota_includes_municipal_lists",
            "article25_p7_1_v_municipal_association_source_is_separate",
            "article25_p8_requires_all_ten_competence_assessments",
            "article25_repealed_paragraphs_four_and_five_have_no_active_force",
            "article25_unknown_appeal_facts_remain_unresolved",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_repealed_paragraphs_have_no_current_force(self):
        source = self.read("RFElectionLaw/Article25Semantics.lean")
        self.assertIn("| .p4 | .p5 => []", source)
        self.assertIn("activeSemanticProvisionInventory", source)
        coverage = self.read("RFElectionLaw/Article25.lean")
        self.assertIn("status := .repealed", coverage)

    def test_current_source_and_authentication_limits_are_explicit(self):
        source = self.read("RFElectionLaw/Article25Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("does not\nauthenticate that export", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
