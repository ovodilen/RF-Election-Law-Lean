import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from audit_lean_proofs import audit, classify_body, declaration_records


class LeanProofAuditTests(unittest.TestCase):
    def test_comments_and_strings_do_not_create_declarations(self):
        source = '''
/- theorem fake_comment : True := by sorry
   /- lemma fake_nested : True := by trivial -/
-/
-- theorem fake_line : True := by decide
def text : String := "theorem fake_string : True := by rfl"
theorem real_proof : True := by trivial
'''
        records = declaration_records(Path("Example.lean"), source)
        self.assertEqual([row["name"] for row in records], ["real_proof"])

    def test_classifies_direct_evaluation_simplification_and_construction(self):
        source = '''
theorem by_decide : 2 + 2 = 4 := by decide

theorem by_simp : (True ∧ True) := by simp

theorem by_construct (h : True) : True := by
  exact h
'''
        records = declaration_records(Path("Example.lean"), source)
        self.assertEqual(
            [row["proof_form"] for row in records],
            ["direct_evaluation", "simplification", "construction"],
        )

    def test_tracks_explicit_hypothesis_use_and_structural_candidates(self):
        source = '''
theorem coverage_valid (items : List Nat) (hValid : items.length = 2) :
    items.length = 2 := by
  exact hValid

theorem assumption_not_referenced (hPremise : True) : True := by
  trivial
'''
        records = declaration_records(Path("Example.lean"), source)
        self.assertTrue(records[0]["structural_check_candidate"])
        self.assertEqual(records[0]["named_hypotheses"], ["hValid"])
        self.assertEqual(records[0]["referenced_hypotheses"], ["hValid"])
        self.assertEqual(records[1]["unreferenced_named_hypotheses"], ["hPremise"])

    def test_declaration_boundaries_do_not_leak_the_next_proof_body(self):
        source = '''
namespace Sample

theorem first : True := by
  trivial

def helper : Nat := 7

lemma second : True := by decide

end Sample
'''
        records = declaration_records(Path("Example.lean"), source)
        self.assertEqual([row["name"] for row in records], ["first", "second"])
        self.assertEqual(
            [row["proof_form"] for row in records],
            ["automation", "direct_evaluation"],
        )

    def test_reads_grouped_and_instance_binders_without_scanning_result_type(self):
        source = """
theorem grouped (person registered : Nat) {hEligible : True}
    [decidable : DecidableEq Nat] : {n : Nat // n = 0} := by
  rfl
"""
        record = declaration_records(Path("Example.lean"), source)[0]
        self.assertEqual(
            record["named_parameters"],
            ["person", "registered", "hEligible", "decidable"],
        )
        self.assertEqual(record["referenced_parameters"], [])
        self.assertEqual(record["unreferenced_parameters"], record["named_parameters"])
        self.assertNotIn("n", record["named_parameters"])

    def test_reads_result_implication_outside_binders_and_records(self):
        source = """
theorem arrow_result : True → True := by
  intro h
  exact h

theorem structure_result : {n : Nat // n = 0} := by
  exact ⟨0, rfl⟩
"""
        records = declaration_records(Path("Example.lean"), source)
        self.assertTrue(records[0]["result_has_implication"])
        self.assertFalse(records[1]["result_has_implication"])

    def test_tracks_hypotheses_introduced_inside_proofs(self):
        source = """
theorem body_intro : ∀ (P : Prop), P → P := by
  intro P hPremise
  exact hPremise
"""
        record = declaration_records(Path("Example.lean"), source)[0]
        self.assertTrue(record["result_has_implication"])
        self.assertEqual(record["introduced_hypotheses"], ["hPremise"])
        self.assertEqual(record["referenced_introduced_hypotheses"], ["hPremise"])
        self.assertEqual(record["unreferenced_introduced_hypotheses"], [])

    def test_trivial_is_not_misclassified_as_closed_computation(self):
        self.assertEqual(classify_body("by trivial"), "automation")
        self.assertEqual(classify_body("by decide"), "direct_evaluation")
        self.assertEqual(classify_body("by rfl"), "direct_evaluation")

    def test_reuses_of_existing_proofs_are_counted_as_term_proofs(self):
        self.assertEqual(classify_body("witness.not_consistent"), "term_proof_or_other")

    def test_context_sensitive_tactics_are_not_misreported_as_unused_hypotheses(self):
        source = """
theorem uses_local_context (hInstrument : True) : True := by
  simp_all

theorem uses_simp_at_star (hNotice : True) : True := by
  simp at *
"""
        records = declaration_records(Path("Example.lean"), source)
        self.assertEqual(records[0]["unreferenced_named_hypotheses"], ["hInstrument"])
        self.assertTrue(records[0]["context_sensitive_tactic_candidate"])
        self.assertEqual(
            records[0]["unreferenced_binders_with_context_sensitive_tactic"],
            ["hInstrument"],
        )
        self.assertTrue(records[1]["context_sensitive_tactic_candidate"])

    def test_scans_nested_lean_files_and_ignores_build_directories(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "RFElectionLaw").mkdir()
            (root / "RFElectionLaw" / "One.lean").write_text(
                "theorem one : True := by trivial\n", encoding="utf-8"
            )
            nested = root / "RFElectionLaw" / "Nested"
            nested.mkdir()
            (nested / "Two.lean").write_text(
                "lemma two : True := by decide\n", encoding="utf-8"
            )
            (root / ".lake").mkdir()
            (root / ".lake" / "Generated.lean").write_text(
                "theorem ignored : True := by sorry\n", encoding="utf-8"
            )
            report = audit(root)
            self.assertEqual(report["files_scanned"], 2)
            self.assertEqual(report["declarations"]["total"], 2)
            self.assertEqual(report["declarations"]["theorem"], 1)
            self.assertEqual(report["declarations"]["lemma"], 1)
            self.assertEqual(report["signals"]["sorry_or_admit_tokens_in_lean_code"], 0)


if __name__ == "__main__":
    unittest.main()
