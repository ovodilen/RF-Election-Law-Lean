import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article45SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article45Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_eight_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article45.lean")
        semantics = self.read("RFElectionLaw/Article45Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article45SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 8)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article45_semantic_inventory_matches_structural_coverage", semantics)

    def test_public_actor_restrictions_and_objective_information(self):
        source = self.read("RFElectionLaw/Article45Semantics.lean")
        for marker in (
            "article45PublicAuthorityCandidateInformationAssessment",
            "article45InformationMaterialAssessment",
            "article45CommissionInformationAssessment",
            "article45_paragraph_1_public_authorities_are_not_candidate_information_sources",
            "article45_paragraph_2_objectivity_reliability_and_equality",
            "article45_paragraph_3_commissions_have_information_and_accessibility_duties",
        ):
            self.assertIn(marker, source)

    def test_media_freedom_event_notices_and_status_labels(self):
        source = self.read("RFElectionLaw/Article45Semantics.lean")
        for marker in (
            "article45MediaPublicationAssessment",
            "article45CampaignEventNoticeAssessment",
            "article45ForeignAgentCandidateLabelAssessment",
            "article45_paragraph_4_media_freedom_is_subject_to_federal_law_and_quality",
            "article45_paragraph_5_event_notices_are_separate_uncommented_and_equal",
            "article45_paragraph_5_1_foreign_agent_status_must_be_named",
        ):
            self.assertIn(marker, source)

    def test_media_worker_employment_and_result_publication_cutoff(self):
        source = self.read("RFElectionLaw/Article45Semantics.lean")
        self.assertIn("article45MediaWorkerEmploymentAssessment", source)
        self.assertIn("article45_paragraph_6_media_worker_employment_guarantee_and_exception", source)
        self.assertIn("withinCampaignOrFollowingOneYear", source)
        self.assertIn("article45ResultPublicationAssessment", source)
        self.assertIn("article45_paragraph_7_result_publication_blackout_ends_with_local_voting", source)

    def test_source_limits_unknowns_and_no_unproved_escape_hatches(self):
        source = self.read("RFElectionLaw/Article45Semantics.lean")
        docs = self.read("docs/ARTICLE45_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("15-P", source)
        self.assertIn("Resolution No. 17", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn("unresolved", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
