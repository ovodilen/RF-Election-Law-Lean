import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article43SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article43Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_exact_four_provision_inventory(self):
        structural = self.read("RFElectionLaw/Article43.lean")
        semantics = self.read("RFElectionLaw/Article43Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article43SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 4)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article43_semantic_inventory_matches_structural_coverage", semantics)

    def test_appointment_and_five_day_registration(self):
        source = self.read("RFElectionLaw/Article43Semantics.lean")
        self.assertIn("article43TrustedPersonAppointmentAssessment", source)
        self.assertIn("days ≤ 5", source)
        self.assertIn("article43_paragraph_1_appointment_and_five_day_registration", source)

    def test_disqualifications_and_service_release_condition(self):
        source = self.read("RFElectionLaw/Article43Semantics.lean")
        for marker in (
            "Article43DisqualifyingCategory",
            "article43CategoryDisqualificationApplies",
            "article43TrustedPersonEligibilityAssessment",
            "foreignAgent",
            "extremistOrTerroristRegisterPerson",
            "releasedFromServiceDuties",
            "orderOfReleaseSubmittedToCommission",
        ):
            self.assertIn(marker, source)
        self.assertIn("article43_paragraph_2_disqualification_categories_and_service_exception", source)

    def test_amendment_transitions_and_trusted_person_rights(self):
        source = self.read("RFElectionLaw/Article43Semantics.lean")
        self.assertIn("15May2024", source)
        self.assertIn("29May2023", source)
        for marker in (
            "article43TrustedPersonActivityAssessment",
            "article43TrustedPersonRevocationAssessment",
            "article43TrustedPersonPowersTerminationAssessment",
            "campaignActivityOccurs",
            "observerPowersNotConferred",
            "unpaidLeaveProvidedWhenRequested",
        ):
            self.assertIn(marker, source)

    def test_source_limits_unknowns_and_no_escape_hatches(self):
        source = self.read("RFElectionLaw/Article43Semantics.lean")
        docs = self.read("docs/ARTICLE43_SEMANTICS.md")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP copy", docs)
        self.assertIn("unresolved", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
