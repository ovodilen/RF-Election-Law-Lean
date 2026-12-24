import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article53SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article53Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory(self):
        structural = self.read("RFElectionLaw/Article53.lean")
        semantics = self.read("RFElectionLaw/Article53Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article53SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_notice_venue_refusal_and_schedule(self):
        source = self.read("RFElectionLaw/Article53Semantics.lean")
        for marker in ("article53PublicEventNoticeAssessment", "article53VenueProvisionAssessment", "article53VenueRefusalAssessment", "article53PublicEventScheduleAssessment"):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
