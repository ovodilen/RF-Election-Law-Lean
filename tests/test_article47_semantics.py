import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article47SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article47Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_23_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article47.lean")
        semantics = self.read("RFElectionLaw/Article47Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article47SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 23)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article47_semantic_inventory_matches_structural_coverage", semantics)

    def test_state_and_municipal_classification_is_disjunctive(self):
        source = self.read("RFElectionLaw/Article47Semantics.lean")
        self.assertIn("article47PublicMediaCriteriaAssessment", source)
        self.assertIn("article47MediaOwnershipClassification", source)
        self.assertIn("publicAuthorityIsFounderOrCoFounder", source)
        self.assertIn("budgetFundingInPrecedingYear", source)
        self.assertIn("publicOwnershipShareOnAppointmentDate", source)

    def test_half_subject_boundary_and_media_forms(self):
        source = self.read("RFElectionLaw/Article47Semantics.lean")
        self.assertIn("article47AtLeastHalfSubjects", source)
        self.assertIn("article47LessThanHalfSubjects", source)
        self.assertIn("contractualDistributionSubjects", source)
        self.assertIn("subdivisionOfAllRussianBroadcaster", source)
        self.assertIn("periodicity", source.lower())
        self.assertIn("mediaForm == .periodicPrintEdition", source)

    def test_deadlines_and_conditional_metadata(self):
        source = self.read("RFElectionLaw/Article47Semantics.lean")
        for marker in (
            "article47ConditionalMetadata",
            "article47MediaListEntryAssessment",
            "article47CommissionListPublicationAssessment",
            "article47Paragraph9FederalAgencyDutyAssessment",
            "article47Paragraph10RegionalExecutiveDutyAssessment",
            "article47Paragraph11MunicipalAuthorityDutyAssessment",
        ):
            self.assertIn(marker, source)
        self.assertIn("days ≤ 15", source)
        self.assertIn("days ≤ 10", source)
        self.assertIn("days ≤ 5", source)

    def test_source_limits_unknowns_and_no_escape_hatches(self):
        source = self.read("RFElectionLaw/Article47Semantics.lean")
        docs = self.read("docs/ARTICLE47_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn(".unresolved", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
