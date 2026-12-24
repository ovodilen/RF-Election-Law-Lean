import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article62SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_imported_and_history_preserved(self):
        self.assertIn("import RFElectionLaw.Article62Semantics", self.read("RFElectionLaw.lean"))
        structural = self.read("RFElectionLaw/Article62.lean")
        semantics = self.read("RFElectionLaw/Article62Semantics.lean")
        self.assertIn('status := .repealed', structural)
        self.assertIn('"article-62/paragraph-1"', semantics)
        self.assertNotRegex(semantics, r"(?m)^def article62Norm")

    def test_repealed_coverage_is_valid(self):
        self.assertIn("article62_repealed_provision_has_no_active_rule", self.read("RFElectionLaw/Article62Semantics.lean"))


if __name__ == "__main__":
    unittest.main()
