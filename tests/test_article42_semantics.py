import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article42SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article42Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_two_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article42.lean")
        semantics = self.read("RFElectionLaw/Article42Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article42SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 2)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article42_semantic_inventory_matches_structural_coverage", semantics)

    def test_initiative_group_advantage_prohibition(self):
        source = self.read("RFElectionLaw/Article42Semantics.lean")
        self.assertIn("article42InitiativeGroupAdvantageAssessment", source)
        self.assertIn("article42_paragraph_1_bans_official_advantage_for_referendum_purposes", source)

    def test_other_group_creation_and_source_eligibility(self):
        source = self.read("RFElectionLaw/Article42Semantics.lean")
        for marker in (
            "article42OtherGroupCreationAssessment",
            "article42OtherGroupSourceEligibilityAssessment",
            "registeredAtLeastSixMonthsBeforeInitiativeApplication",
            "applicableLawAllowsPartyGoverningBodies",
            "partyGoverningBodyCorrespondsToReferendumLevel",
            "article42InitiativeGroupRulesExtensionAssessment",
        ):
            self.assertIn(marker, source)
        self.assertIn("article42_paragraph_2_public_association_six_month_rule_and_party_guarantee", source)

    def test_unknowns_provenance_and_no_escape_hatches(self):
        source = self.read("RFElectionLaw/Article42Semantics.lean")
        docs = self.read("docs/ARTICLE42_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn("unresolved", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
