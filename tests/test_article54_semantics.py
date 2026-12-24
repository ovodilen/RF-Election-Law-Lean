import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article54SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article54Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory_including_repealed_paragraph(self):
        structural = self.read("RFElectionLaw/Article54.lean")
        semantics = self.read("RFElectionLaw/Article54Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article54SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))
        self.assertIn('"article-54/paragraph-4"', a.group(1))

    def test_clause_semantics_cover_all_materially_distinct_rules(self):
        source = self.read("RFElectionLaw/Article54Semantics.lean")
        for marker in (
            "article54CampaignMaterialAssessment",
            "article54PrintManufacturerAssessment",
            "article54MarkingAssessment",
            "article54PreDistributionFilingAssessment",
            "article54ManufacturingAssessment",
            "article54DisseminationAssessment",
            "article54SpecialPlacesAssessment",
            "article54ObjectPlacementAssessment",
            "article54PlacementServiceProviderAssessment",
            "article54ProhibitedLocationAssessment",
            "article54ScopeAssessment",
            "article54DistanceAtLeastFiftyMeters",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
