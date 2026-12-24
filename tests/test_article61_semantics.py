import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article61SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported_and_inventory_matches(self):
        self.assertIn("import RFElectionLaw.Article61Semantics", self.read("RFElectionLaw.lean"))
        structural = self.read("RFElectionLaw/Article61.lean")
        semantics = self.read("RFElectionLaw/Article61Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article61SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))
        self.assertIn('"article-61/paragraph-3.g"', a.group(1))
        self.assertIn('"article-61/paragraph-5"', a.group(1))

    def test_corrected_structural_rules_are_in_source_metadata(self):
        metadata = json.loads(self.read("data/articles52_61_metadata.json"))
        by_id = {x["provision_id"]: x["what"] for x in metadata["articles"]["61"]}
        self.assertIn("кроме карандашей", by_id["article-61/paragraph-2"])
        self.assertIn("аффилированным с иностранным агентом", by_id["article-61/paragraph-4"])
        self.assertIn("шрифтом Брайля", by_id["article-61/paragraph-7.1"])
        self.assertIn("варианты заполнения", by_id["article-61/paragraph-8"])
        self.assertIn("до начала голосования", by_id["article-61/paragraph-9"])

    def test_semantics_cover_access_information_and_ballot_room(self):
        source = self.read("RFElectionLaw/Article61Semantics.lean")
        for marker in (
            "article61PollingRoomProvisionAssessment",
            "article61PollingRoomLayoutAssessment",
            "article61InformationStandAssessment",
            "article61SenatorCandidateInformationAssessment",
            "article61SenatorCandidateInformationDirectProvisionPermitted",
            "article61CandidateDisclosureAssessment",
            "article61ReferendumInformationAssessment",
            "article61StandCampaignNeutralityAssessment",
            "article61AccessibleMaterialsAssessment",
            "article61SampleBallotAssessment",
            "article61EnlargedProtocolAssessment",
            "article61BallotBoxAssessment",
            "article61VisualOversightAssessment",
            "article61DisabilityAccessAssessment",
        ):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
