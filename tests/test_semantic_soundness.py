import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class SemanticSoundnessTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_soundness_layer_is_in_the_default_library(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Semantics.Soundness", root)
        self.assertIn("import RFElectionLaw.Semantics.SoundnessExamples", root)

    def test_proof_backed_fault_witnesses_are_present(self):
        source = self.read("RFElectionLaw/Semantics/Soundness.lean")
        for declaration in (
            "structure ContradictionWitness",
            "structure GapWitness",
            "structure DeadRuleWitness",
            "def auditOn",
            "structure UnmeetableDutyWitness",
            "structure AmbiguousDefinitionWitness",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(declaration, source)

    def test_examples_prove_all_four_fault_families(self):
        source = self.read("RFElectionLaw/Semantics/SoundnessExamples.lean")
        for theorem in (
            "contradiction_witness_proves_inconsistency",
            "gap_witness_proves_incompleteness",
            "dead_rule_witness_is_sample_relative",
            "unmeetable_duty_witness_proves_failure",
            "ambiguous_definitions_are_not_determined",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_audit_matches_order_independent_consistency_and_honors_domain(self):
        core = self.read("RFElectionLaw/Semantics/Core.lean")
        examples = self.read("RFElectionLaw/Semantics/SoundnessExamples.lean")
        self.assertIn("clashes (other.yields case) (first.yields case)", core)
        self.assertIn("let selfConflict :=", core)
        self.assertIn("if law.domain case then", core)
        for theorem in (
            "asymmetric_clash_relation_refutes_consistency",
            "finite_audit_reports_reverse_direction_conflict",
            "self_clash_refutes_consistency",
            "finite_audit_reports_self_clash",
            "out_of_domain_cases_do_not_evaluate_rules",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", examples)

    def test_determined_definition_system_requires_a_satisfying_model(self):
        source = self.read("RFElectionLaw/Semantics/Soundness.lean")
        examples = self.read("RFElectionLaw/Semantics/SoundnessExamples.lean")
        self.assertIn("def HasModel", source)
        self.assertIn("HasModel system ∧", source)
        self.assertIn("theorem inconsistent_definitions_have_no_model", examples)
        self.assertIn("theorem unsatisfiable_definitions_are_not_determined", examples)

    def test_new_semantic_soundness_modules_have_no_placeholders(self):
        for path in (
            "RFElectionLaw/Semantics/Soundness.lean",
            "RFElectionLaw/Semantics/SoundnessExamples.lean",
        ):
            with self.subTest(path=path):
                source = self.read(path)
                self.assertNotIn("sorry", source)
                self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
