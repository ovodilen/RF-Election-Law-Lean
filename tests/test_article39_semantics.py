import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article39SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article39Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_two_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article39.lean")
        semantics = self.read("RFElectionLaw/Article39Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article39SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        self.assertEqual(
            re.findall(r'"([^"]+)"', semantic_match.group(1)),
            re.findall(r'"([^"]+)"', structural_match.group(1)),
        )
        self.assertEqual(len(re.findall(r'"([^"]+)"', structural_match.group(1))), 2)
        self.assertIn("article39_semantic_inventory_matches_structural_coverage", semantics)

    def test_candidate_equality_requires_express_federal_exception(self):
        source = self.read("RFElectionLaw/Article39Semantics.lean")
        self.assertIn("article39CandidateEqualityAssessment", source)
        self.assertIn("article39_equality_rule_and_express_exception", source)
        self.assertIn("= .unresolved", source)

    def test_representation_roles_are_restricted_by_nomination_mode(self):
        source = self.read("RFElectionLaw/Article39Semantics.lean")
        for marker in (
            "article39RepresentativeRolePermitted",
            "article39RepresentationAssessment",
            "article39_only_the_statutorily_listed_representatives_may_act",
            "article39_representation_assessment_respects_nomination_mode",
            "nominatingAssociationAuthorizedRepresentative",
            "nominatingAssociationTrustedPerson",
        ):
            self.assertIn(marker, source)

    def test_sources_and_no_unproved_escape_hatches(self):
        source = self.read("RFElectionLaw/Article39Semantics.lean")
        docs = self.read("docs/ARTICLE39_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
