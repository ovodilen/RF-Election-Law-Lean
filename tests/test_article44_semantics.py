import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article44SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article44Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_single_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article44.lean")
        semantics = self.read("RFElectionLaw/Article44Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article44SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        self.assertEqual(
            re.findall(r'"([^"]+)"', semantic_match.group(1)),
            re.findall(r'"([^"]+)"', structural_match.group(1)),
        )
        self.assertEqual(len(re.findall(r'"([^"]+)"', structural_match.group(1))), 1)

    def test_concept_components_and_purposes(self):
        source = self.read("RFElectionLaw/Article44Semantics.lean")
        for marker in (
            "voterAndReferendumParticipantInformation",
            "electionCampaigning",
            "referendumCampaigning",
            "purposeSupportsConsciousWillExpression",
            "purposeSupportsPublicity",
            "article44_paragraph_1_defines_three_components_and_two_purposes",
        ):
            self.assertIn(marker, source)
        self.assertIn("classification", self.read("docs/ARTICLE44_SEMANTICS.md"))

    def test_unknowns_and_no_unproved_escape_hatches(self):
        source = self.read("RFElectionLaw/Article44Semantics.lean")
        docs = self.read("docs/ARTICLE44_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn(".unresolved", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
