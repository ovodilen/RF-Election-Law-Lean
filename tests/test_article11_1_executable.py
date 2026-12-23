import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article11_1ExecutableTests(unittest.TestCase):
    def test_executable_module_is_imported_by_the_root(self):
        root = (ROOT / "RFElectionLaw.lean").read_text(encoding="utf-8")
        self.assertIn("import RFElectionLaw.Article11_1Executable", root)

    def test_four_paragraph_rules_are_connected_to_the_shared_law_engine(self):
        source = (ROOT / "RFElectionLaw" / "Article11_1Executable.lean").read_text(encoding="utf-8")
        self.assertIn("def article11_1Law : Law DeadlineCase DeadlineOutcome", source)
        core = (ROOT / "RFElectionLaw" / "Semantics" / "Core.lean").read_text(encoding="utf-8")
        self.assertIn("theorem conflictPairs_false", core)
        self.assertIn("Nat.blt query.eventDay query.actionDay", source)
        self.assertEqual(source.count("covers := fun query => match query.kind with"), 4)
        self.assertIn("Nat.ble query.eventDay (query.actionDay + query.requiredDays + 1)", source)
        self.assertNotIn("decide (article11_1Paragraph", source)
        for paragraph in range(1, 5):
            self.assertIn(f'provisionId := "67-FZ:11.1({paragraph})"', source)
            self.assertIn(f"theorem p{paragraph}", source)

    def test_boundary_examples_cover_all_four_paragraphs(self):
        source = (ROOT / "RFElectionLaw" / "Article11_1Executable.lean").read_text(encoding="utf-8")
        expected = (
            "p1_action_at_event_moment_is_permitted",
            "p1_action_one_minute_before_event_is_rejected",
            "p2_last_permitted_day_is_included",
            "p2_action_after_last_day_is_rejected",
            "p3_first_permitted_day_is_included",
            "p3_day_before_first_permitted_day_is_rejected",
            "p4_first_day_is_included",
            "p4_last_day_is_included",
            "p4_event_day_is_excluded",
            "p4_day_after_last_day_is_excluded",
        )
        for theorem in expected:
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_semantic_module_does_not_claim_source_archive_authentication(self):
        source = (ROOT / "RFElectionLaw" / "Article11_1Executable.lean").read_text(encoding="utf-8")
        self.assertIn("does not claim", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
