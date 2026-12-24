import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article41SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article41Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_seven_paragraph_inventory(self):
        structural = self.read("RFElectionLaw/Article41.lean")
        semantics = self.read("RFElectionLaw/Article41Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article41SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 7)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article41_semantic_inventory_matches_structural_coverage", semantics)

    def test_release_and_employer_protection_rules(self):
        source = self.read("RFElectionLaw/Article41Semantics.lean")
        self.assertIn("article41ReleaseOnRequestAssessment", source)
        self.assertIn("article41_paragraph_1_release_is_on_request_and_within_status_period", source)
        self.assertIn("article41EmployerActionAssessment", source)
        self.assertIn("candidateConsentedToTransfer", source)
        self.assertIn("article41_paragraph_2_protected_actions_and_transfer_consent", source)

    def test_seniority_and_procedural_consents_are_distinct(self):
        source = self.read("RFElectionLaw/Article41Semantics.lean")
        self.assertIn("article41ElectionParticipationSeniorityAssessment", source)
        self.assertIn("article41ProceedingConsentAssessment", source)
        self.assertIn("article41CommissionNotificationAfterConsentAssessment", source)
        self.assertIn("article41_paragraph_4_procedural_consents_are_proceeding_specific", source)

    def test_foreign_agent_transition_is_explicit(self):
        source = self.read("RFElectionLaw/Article41Semantics.lean")
        self.assertIn("article41ForeignAgentRegisterEntryAssessment", source)
        self.assertIn("15May2024", source)
        self.assertIn("article41_paragraph_4_1_foreign_agent_register_prohibition_and_transition", source)

    def test_status_termination_and_reacquisition_are_modeled(self):
        source = self.read("RFElectionLaw/Article41Semantics.lean")
        for marker in (
            "article41CandidateStatusLossAssessment",
            "commissionDecidedListCandidatesLostStatus",
            "commissionDecidedDirectCandidateLostStatus",
            "article41Article59Paragraph9DutySurvivalAssessment",
            "article41ReplacementCandidateReacquiresStatusAssessment",
            "article41_paragraph_5_status_ends_on_results_or_early_departure_but_art59_duty_survives",
            "article41_paragraph_6_replacement_candidate_reacquires_status",
        ):
            self.assertIn(marker, source)

    def test_source_limits_unknowns_and_no_unproved_escape_hatches(self):
        source = self.read("RFElectionLaw/Article41Semantics.lean")
        docs = self.read("docs/ARTICLE41_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn("unresolved", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
