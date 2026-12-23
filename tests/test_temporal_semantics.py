import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class TemporalSemanticsTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_temporal_modules_are_imported_by_the_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Semantics.Temporal", root)
        self.assertIn("import RFElectionLaw.Semantics.TemporalExamples", root)

    def test_temporal_model_uses_half_open_intervals_and_reports_overlap(self):
        source = self.read("RFElectionLaw/Semantics/Temporal.lean")
        self.assertIn("def contains", source)
        self.assertIn("def overlaps", source)
        self.assertIn("def timelineWellFormed", source)
        self.assertIn("ambiguous", source)
        self.assertIn("resolveReferenceAt", source)

    def test_temporal_examples_prove_revision_and_repeal_behavior(self):
        source = self.read("RFElectionLaw/Semantics/TemporalExamples.lean")
        for theorem in (
            "timeline_is_well_formed",
            "first_edition_applies_before_amendment",
            "second_edition_applies_on_amendment_day",
            "reference_resolves_before_target_repeal",
            "reference_target_is_repealed_on_repeal_day",
            "overlapping_versions_are_not_well_formed",
            "lookup_reports_overlapping_versions",
            "interval_end_is_exclusive",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_temporal_modules_have_no_placeholders(self):
        for path in (
            "RFElectionLaw/Semantics/Temporal.lean",
            "RFElectionLaw/Semantics/TemporalExamples.lean",
        ):
            with self.subTest(path=path):
                source = self.read(path)
                self.assertNotIn("sorry", source)
                self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
