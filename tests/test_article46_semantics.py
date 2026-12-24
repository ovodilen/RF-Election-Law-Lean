import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article46SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article46Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_three_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article46.lean")
        semantics = self.read("RFElectionLaw/Article46Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article46SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 3)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article46_semantic_inventory_matches_structural_coverage", semantics)

    def test_all_nine_poll_disclosure_fields_are_explicit(self):
        source = self.read("RFElectionLaw/Article46Semantics.lean")
        for marker in (
            "pollOrganizationIdentified",
            "pollTimeOrPeriodIdentified",
            "sampleSizeIdentified",
            "informationCollectionMethodIdentified",
            "regionIdentified",
            "exactQuestionIdentified",
            "possibleStatisticalErrorIdentified",
            "pollOrdererIdentified",
            "publicationPayerIdentified",
        ):
            self.assertIn(marker, source)
        self.assertIn("article46_paragraph_2_all_nine_disclosure_fields_are_required", source)

    def test_transition_and_territorial_blackout_are_explicit(self):
        source = self.read("RFElectionLaw/Article46Semantics.lean")
        self.assertIn("15May2024", source)
        self.assertIn("withinFiveDaysBeforeVoting", source)
        self.assertIn("votingDayBeforeVotingEndsInDistrict", source)
        self.assertIn("votingDayAfterVotingEndsInDistrict", source)
        self.assertIn("article46_paragraph_3_five_day_and_local_voting_end_blackout", source)

    def test_provenance_unknowns_and_no_escape_hatches(self):
        source = self.read("RFElectionLaw/Article46Semantics.lean")
        docs = self.read("docs/ARTICLE46_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn(".unresolved", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
