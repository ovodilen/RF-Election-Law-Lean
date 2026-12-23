import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class SemanticReferenceTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_reference_modules_are_part_of_the_default_lean_library(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Semantics.References", root)
        self.assertIn("import RFElectionLaw.Semantics.ReferenceExamples", root)

    def test_resolver_distinguishes_all_relevant_target_states(self):
        source = self.read("RFElectionLaw/Semantics/References.lean")
        for state in (
            "resolved",
            "missingSource",
            "repealedSource",
            "excludedSource",
            "missingTarget",
            "repealedTarget",
            "excludedTarget",
        ):
            with self.subTest(state=state):
                self.assertIn(f"| .{state}", source)

    def test_reference_examples_are_proved_in_lean(self):
        source = self.read("RFElectionLaw/Semantics/ReferenceExamples.lean")
        for theorem in (
            "example_registry_has_unique_ids",
            "active_reference_resolves",
            "repealed_target_is_not_treated_as_resolved",
            "excluded_target_is_distinguished",
            "missing_target_is_reported",
            "missing_source_is_reported",
            "audit_keeps_exact_failed_references",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_new_reference_modules_have_no_placeholders(self):
        for path in (
            "RFElectionLaw/Semantics/References.lean",
            "RFElectionLaw/Semantics/ReferenceExamples.lean",
        ):
            with self.subTest(path=path):
                source = self.read(path)
                self.assertNotIn("sorry", source)
                self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
