import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article32SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article32Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article32.lean")
        semantics = self.read("RFElectionLaw/Article32Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article32SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 15)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article32_semantic_inventory_matches_structural_coverage", semantics)

    def test_repealed_paragraph_5_has_no_current_rules(self):
        source = self.read("RFElectionLaw/Article32Semantics.lean")
        structural = self.read("RFElectionLaw/Article32.lean")
        self.assertEqual(structural.count("status := .repealed"), 1)
        self.assertIn("article32ProvisionIsRepealed", source)
        self.assertIn("article32ProvisionHasNoRules", source)
        self.assertIn("article32_repealed_paragraph_5_has_no_current_rules", source)

    def test_major_paragraphs_have_executable_assessments(self):
        source = self.read("RFElectionLaw/Article32Semantics.lean")
        evaluators = (
            "article32DirectNominationAssessment",
            "article32ListNominationAssessment",
            "article32ProportionalMandateGuaranteeAssessment",
            "article32FormerPresidentDisqualification",
            "article32FormerSubjectHeadDismissalDisqualification",
            "article32FormerSubjectHeadEarlyTerminationAssessment",
            "article32FormerMunicipalHeadDisqualification",
            "article32DissolvedMunicipalBodyDeputyDisqualification",
            "article32IncumbentDeputyDisqualification",
            "article32MultipleConstituencyAssessment",
            "article32MultipleInitiatorsAssessment",
            "article32CandidateEligibilityAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_narrow_exceptions_and_prohibitions_are_explicit(self):
        source = self.read("RFElectionLaw/Article32Semantics.lean")
        expected = (
            "article32_self_nomination_for_subject_head_depends_on_subject_law",
            "article32_proportional_system_requires_nonparty_guarantee",
            "article32_five_year_bar_must_expire_before_election_appointment",
            "article32_exception_to_subject_head_bar_is_cumulative",
            "article32_dissolved_body_deputy_has_judicial_no_fault_exception",
            "article32_incumbent_member_bar_is_limited_to_repeat_or_additional_vacancy_election",
            "article32_more_than_one_initiator_is_prohibited",
        )
        for theorem in expected:
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_existing_one_year_helper_is_reused_and_proven(self):
        source = self.read("RFElectionLaw/Article32Semantics.lean")
        self.assertIn("RFElectionLaw.article32PriorServicePeriodSatisfied", source)
        self.assertIn("article32_one_year_service_threshold_for_exception", source)

    def test_unknown_evidence_is_not_silently_resolved(self):
        source = self.read("RFElectionLaw/Article32Semantics.lean")
        self.assertIn("| none => .unresolved", source)
        self.assertIn("assessmentOf facts.fiveYearPeriodExpiredBeforeElectionAppointment", source)

    def test_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article32Semantics.lean")
        docs = self.read("docs/ARTICLE32_SEMANTICS.md")
        self.assertIn("КонсультантПлюс", source)
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP-копия", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
