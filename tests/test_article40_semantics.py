import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article40SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article40Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_active_inventory_and_repealed_paragraph(self):
        structural = self.read("RFElectionLaw/Article40.lean")
        semantics = self.read("RFElectionLaw/Article40Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article40SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 15)
        self.assertEqual(len(semantic_ids), 14)
        self.assertEqual(
            semantic_ids,
            [item for item in structural_ids if item != "article-40/paragraph-3"],
        )
        self.assertIn('status := .repealed, rules := []', structural)
        self.assertIn("article40_paragraph_3_is_history_only", semantics)

    def test_five_day_rule_and_narrow_five_thousand_elector_exception(self):
        source = self.read("RFElectionLaw/Article40Semantics.lean")
        self.assertIn("article40EmploymentReleaseAssessment", source)
        self.assertIn("article40_paragraph_2_five_day_release_and_narrow_municipal_exception", source)
        self.assertIn("5000", source)
        self.assertIn("5001", source)

    def test_all_eight_closed_list_cases_are_separately_modeled(self):
        source = self.read("RFElectionLaw/Article40Semantics.lean")
        for evaluator in (
            "article40Subparagraph5aAssessment",
            "article40Subparagraph5bAssessment",
            "article40Subparagraph5vAssessment",
            "article40Subparagraph5gAssessment",
            "article40Subparagraph5dAssessment",
            "article40Subparagraph5eAssessment",
            "article40Subparagraph5zhAssessment",
            "article40Subparagraph5zAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)
        self.assertIn("article40_paragraph_5_closed_list_and_its_eight_distinct_cases", source)
        self.assertIn("servicesBelongToPoliticalParty", source)
        self.assertIn("useAuthorizedUnderStateProtectionLaw", source)
        self.assertIn("equalAccessGuaranteedToOtherParticipants", source)

    def test_non_candidate_purpose_public_duty_and_media_restrictions(self):
        source = self.read("RFElectionLaw/Article40Semantics.lean")
        for evaluator in (
            "article40CandidateOfficialAdvantageAssessment",
            "article40NonCandidatePurposeAssessment",
            "article40PublicDutyProtectionAssessment",
            "article40MediaCoverageAssessment",
        ):
            self.assertIn("def " + evaluator, source)
        self.assertIn("article40_paragraph_6_protects_performance_of_public_duties", source)
        self.assertIn("article40_paragraph_7_media_worker_incompatibility_is_role_specific", source)

    def test_source_limits_unknowns_and_no_unproved_escape_hatches(self):
        source = self.read("RFElectionLaw/Article40Semantics.lean")
        docs = self.read("docs/ARTICLE40_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn("unresolved", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
