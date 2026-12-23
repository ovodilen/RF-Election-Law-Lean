import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article28SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        self.assertIn(
            "import RFElectionLaw.Article28Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_twenty_structural_addresses_are_preserved(self):
        source = self.read("RFElectionLaw/Article28Semantics.lean")
        provision_ids = tuple(
            f"article-28/paragraph-{number}"
            for number in (
                "1", "2", "3", "4", "5", "5.1", "6", "7", "8", "9",
                "10", "11", "12", "13", "14", "15", "16", "17", "18", "19",
            )
        )
        self.assertEqual(len(provision_ids), 20)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article28_semantic_inventory_matches_structural_coverage", source
        )

    def test_each_active_paragraph_has_a_subject_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article28Semantics.lean")
        evaluators = (
            "article28Paragraph1Assessment",
            "article28Paragraph2Assessment",
            "article28Paragraph3Assessment",
            "article28Paragraph4Assessment",
            "article28Paragraph7Assessment",
            "article28Paragraph8Assessment",
            "article28Paragraph9Assessment",
            "article28Paragraph10Assessment",
            "article28Paragraph11Assessment",
            "article28Paragraph12Assessment",
            "article28Paragraph13Assessment",
            "article28Paragraph14Assessment",
            "article28Paragraph15Assessment",
            "article28Paragraph16Assessment",
            "article28Paragraph17Assessment",
            "article28Paragraph18Assessment",
            "article28Paragraph19Assessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn(f"def {evaluator}", source)

    def test_quorum_voting_and_procedure_boundaries_are_proved(self):
        source = self.read("RFElectionLaw/Article28Semantics.lean")
        theorems = (
            "article28_two_thirds_composition_is_sufficient",
            "article28_less_than_two_thirds_is_insufficient",
            "article28_one_third_request_requires_meeting",
            "article28_cec_meeting_requires_ten_members",
            "article28_other_commission_meeting_requires_strict_majority",
            "article28_special_uik_chair_appointed_by_subject_commission",
            "article28_p13_majority_is_from_established_membership",
            "article28_p13_officer_dismissal_secret_ballot_has_personal_request_exception",
            "article28_p14_majority_is_from_present_members",
            "article28_p15_tie_is_decided_by_chair",
            "article28_p17_publication_requirement_is_conditional",
            "article28_transition_cutoff_is_strict",
            "article28_transition_note_does_not_infer_referendum_rule",
            "article28_unknown_first_meeting_date_remains_unresolved",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_repealed_paragraphs_have_no_current_force(self):
        source = self.read("RFElectionLaw/Article28Semantics.lean")
        self.assertIn("| .p5 | .p5_1 | .p6 => []", source)
        coverage = self.read("RFElectionLaw/Article28.lean")
        self.assertIn("status := .repealed", coverage)

    def test_current_source_and_authentication_limits_are_explicit(self):
        source = self.read("RFElectionLaw/Article28Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("29 May 2023", source)
        self.assertIn("does not authenticate", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
