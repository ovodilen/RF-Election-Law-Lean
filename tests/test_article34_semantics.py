import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article34SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article34Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article34.lean")
        semantics = self.read("RFElectionLaw/Article34Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article34SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 2)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article34_semantic_inventory_matches_structural_coverage", semantics)

    def test_paragraphs_have_executable_assessments(self):
        source = self.read("RFElectionLaw/Article34Semantics.lean")
        self.assertIn("def article34SelfNominationAssessment", source)
        self.assertIn("def article34VoterGroupAssessment", source)

    def test_signature_collection_exception_is_narrow(self):
        source = self.read("RFElectionLaw/Article34Semantics.lean")
        self.assertIn("Article38Paragraph17ExceptionApplies", source)
        self.assertIn("article34_article38_paragraph17_is_a_signature_collection_exception", source)
        self.assertIn("article34_self_nomination_requires_prior_commission_notice", source)

    def test_voter_group_is_not_universal_and_minimum_is_inclusive(self):
        source = self.read("RFElectionLaw/Article34Semantics.lean")
        self.assertIn("article34_voter_group_is_not_universal", source)
        self.assertIn("article34_federal_group_membership_threshold_is_inclusive", source)
        self.assertIn("article34_missing_required_voter_group_prevents_support_route", source)

    def test_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article34Semantics.lean")
        docs = self.read("docs/ARTICLE34_SEMANTICS.md")
        self.assertIn("ГАРАНТ", source)
        self.assertIn("HTTP-копия", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
