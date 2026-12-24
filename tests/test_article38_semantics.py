import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article38SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article38Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_135_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article38.lean")
        semantics = self.read("RFElectionLaw/Article38Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article38SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 135)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn(
            "article38_semantic_inventory_matches_structural_coverage",
            semantics,
        )

    def test_all_repealed_nodes_are_explicit_and_rule_free(self):
        structural = self.read("RFElectionLaw/Article38.lean")
        semantics = self.read("RFElectionLaw/Article38Semantics.lean")
        repealed_match = re.search(
            r"def article38RepealedProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(repealed_match)
        repealed_ids = re.findall(r'"([^"]+)"', repealed_match.group(1))
        self.assertEqual(len(repealed_ids), 15)
        self.assertEqual(structural.count("status := .repealed"), 15)
        self.assertIn("article38ProvisionHasNoRules", semantics)
        self.assertIn("article38_all_repealed_nodes_are_history_only", semantics)

    def test_registration_and_candidate_correction_are_conditional(self):
        source = self.read("RFElectionLaw/Article38Semantics.lean")
        for evaluator in (
            "article38CandidateRegistrationAssessment",
            "article38RegistrationFilingDeadlineAssessment",
            "article38CommissionNoticeAssessment",
            "article38CorrectionAssessment",
            "article38SenatorCandidateListAssessment",
            "article38SenatorConsentAssessment",
            "article38ForeignAgentRegistrationEvidenceAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)
        self.assertIn("article38_constitutional_court_30p_prevents_refusal_after_timely_deputy_status_cure", source)

    def test_signature_quotas_sampling_and_invalidity_grounds(self):
        source = self.read("RFElectionLaw/Article38Semantics.lean")
        for evaluator in (
            "article38SignatureSubmissionWithinLimit",
            "article38SignatureVerificationAssessment",
            "article38GasRegisterAssessment",
            "article38DuplicateSignatureStatus",
            "article38ForgedSignatureStatus",
            "article38InvalidSignatureGroundAssessment",
            "article38SignatureValidityAssessment",
            "article38InvalidityScopeAssessment",
            "article38FinalProtocolAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)
        self.assertIn("article38_paragraph_2_excess_signature_caps", source)
        self.assertIn("article38_paragraphs_3_and_3_1_signature_checking_and_gas_register", source)
        self.assertIn("article38_paragraph_6_4_known_ground_invalidates_but_unknown_evidence_does_not", source)

    def test_261_fz_transition_is_not_applied_to_earlier_elections(self):
        source = self.read("RFElectionLaw/Article38Semantics.lean")
        self.assertIn("article38Post261LateFilingAssessment", source)
        self.assertIn("article38_paragraphs_16_to_18_1_registration_routes_and_deadlines", source)
        self.assertIn("electionAppointedAfter26July2026", source)

    def test_refusal_exclusion_and_withdrawal_rules_are_separate(self):
        source = self.read("RFElectionLaw/Article38Semantics.lean")
        for evaluator in (
            "article38CandidateRefusalGroundsAssessment",
            "article38ListOrReferendumRefusalGroundsAssessment",
            "article38ListCandidateRemovalGroundsAssessment",
            "article38RefusalGroundIsInStatutoryList",
            "article38CandidateWithdrawalAssessment",
            "article38PartyWithdrawalAssessment",
            "article38ListMutationAssessment",
            "article38AdditionalNominationAssessment",
            "article38SingleCandidateVoteApplicabilityAssessment",
            "article38PostRegistrationConvictionDisclosureAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_unknowns_and_source_provenance_are_explicit(self):
        source = self.read("RFElectionLaw/Article38Semantics.lean")
        docs = self.read("docs/ARTICLE38_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("GARANT", source)
        self.assertIn("30-P", source)
        self.assertIn("261-FZ", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn("135", docs)
        self.assertIn("unknown", docs.lower())
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
