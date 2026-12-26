import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article22SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article22Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_fourteen_structural_addresses_are_preserved(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        provision_ids = (
            "article-22/paragraph-1",
            "article-22/paragraph-2",
            "article-22/paragraph-3",
            "article-22/paragraph-3.1",
            "article-22/paragraph-3.2",
            "article-22/paragraph-3.3",
            "article-22/paragraph-4",
            "article-22/paragraph-5",
            "article-22/paragraph-6",
            "article-22/paragraph-6.1",
            "article-22/paragraph-6.2",
            "article-22/paragraph-7",
            "article-22/paragraph-8",
            "article-22/paragraph-9",
        )
        self.assertEqual(len(provision_ids), 14)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article22_semantic_inventory_matches_structural_coverage", source
        )

    def test_every_active_paragraph_has_a_clause_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        evaluators = (
            "article22Paragraph1Assessment",
            "article22Paragraph2Assessment",
            "article22Paragraph3Assessment",
            "article22Paragraph3_1Assessment",
            "article22Paragraph3_3Assessment",
            "article22Paragraph4Assessment",
            "article22Paragraph5Assessment",
            "article22Paragraph6Assessment",
            "article22Paragraph6_1Assessment",
            "article22Paragraph6_2Assessment",
            "article22Paragraph7Assessment",
            "article22Paragraph8Assessment",
            "article22Paragraph9Assessment",
            "article22TransitionAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_exact_legal_boundaries_have_lean_proofs(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        theorems = (
            "article22_p5_exactly_half_public_servants_is_allowed",
            "article22_p5_more_than_half_public_servants_is_prohibited",
            "article22_p5_exception_is_limited_to_precinct_commissions",
            "article22_p5_precinct_exception_does_not_change_other_commission_rules",
            "article22_p5_unknown_precinct_exception_remains_unresolved",
            "article22_p3_1_three_day_replacement_boundary_is_inclusive",
            "article22_p3_3_replacement_candidate_is_mandatory_with_party_request",
            "article22_p3_3_blackout_period_blocks_submission",
            "article22_p4_duplicate_nominating_organization_is_prohibited",
            "article22_p4_multiple_candidates_need_article27_exception",
            "article22_p6_written_consent_is_required_for_appointment",
            "article22_p7_subject_commission_fallback_belongs_to_cec",
            "article22_p7_other_commission_fallback_belongs_to_higher_commission",
            "article22_p8_district_and_other_commission_windows_are_distinct",
            "article22_p9_campaign_holdback_and_deadlines_are_all_required",
            "article22_transition_cutoff_is_strict",
            "article22_transition_rejects_invalid_calendar_date",
            "article22_unknown_facts_remain_unresolved",
            "article22_repealed_paragraph_3_2_has_no_active_legal_force",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_repealed_paragraph_is_not_given_current_semantics(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        self.assertIn("| .p3_2 => []", source)
        self.assertIn("activeSemanticProvisionInventory", source)
        article22 = self.read("RFElectionLaw/Article22.lean")
        self.assertIn("status := .repealed", article22)
        self.assertIn("precinctCommission specialException", article22)
        self.assertIn("article22PublicServantShareAllowed 5 10 false true = true", article22)

    def test_source_and_transition_authentication_limits_are_explicit(self):
        source = self.read("RFElectionLaw/Article22Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("15 May 2024", source)
        self.assertIn("does not authenticate it", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
