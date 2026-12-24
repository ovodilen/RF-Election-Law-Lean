import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article52SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported(self):
        self.assertIn("import RFElectionLaw.Article52Semantics", self.read("RFElectionLaw.lean"))

    def test_exact_inventory(self):
        structural = self.read("RFElectionLaw/Article52.lean")
        semantics = self.read("RFElectionLaw/Article52Semantics.lean")
        a = re.search(r"expectedProvisionIds := \[(.*?)\],\s*provisions :=", structural, re.S)
        b = re.search(r"def article52SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]", semantics, re.S)
        self.assertIsNotNone(a)
        self.assertIsNotNone(b)
        self.assertEqual(re.findall(r'"([^"]+)"', a.group(1)), re.findall(r'"([^"]+)"', b.group(1)))

    def test_free_paid_and_print_equal_access(self):
        source = self.read("RFElectionLaw/Article52Semantics.lean")
        for marker in ("article52PrintAccessAssessment", "article52PrintEqualConditionsAssessment", "article52FreeSpaceAssessment"):
            self.assertIn(marker, source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
