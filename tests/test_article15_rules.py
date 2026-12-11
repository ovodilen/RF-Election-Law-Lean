import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_article15_rules import export_rules, load_rules


class Article15RulesTests(unittest.TestCase):
    def test_all_eight_paragraphs_are_recorded_in_order(self):
        rules = load_rules()
        self.assertEqual(len(rules), 8)
        self.assertEqual(
            [rule["provision_id"] for rule in rules],
            [f"article-15/paragraph-{number}" for number in range(1, 9)],
        )
        self.assertTrue(all(rule["quote"].strip() for rule in rules))

    def test_distinct_appointment_and_publication_deadlines_are_preserved(self):
        rules = load_rules()
        self.assertIn("обязательно", rules[0]["quote"])
        self.assertIn("не менее чем за 60 дней", rules[5]["quote"])
        self.assertIn("не менее чем за 45 дней", rules[5]["quote"])
        self.assertIn("не позднее чем за 25 дней", rules[6]["quote"])
        self.assertIn("не более чем на 90 дней", rules[6]["quote"])
        self.assertIn("не позднее чем через пять дней", rules[7]["quote"])

    def test_local_court_fallback_is_not_unconditional(self):
        rule = load_rules()[4]
        self.assertIn(
            "отсутствии представительного органа",
            rule["formal_rule"]["interpretation"],
        )
        self.assertIn(
            "непринятии им решения",
            rule["formal_rule"]["interpretation"],
        )

    def test_postponement_is_only_subject_or_local_and_has_closed_purpose(self):
        rule = load_rules()[6]
        self.assertEqual(
            rule["formal_rule"]["applicableLevels"], ["subject", "local"]
        )
        self.assertEqual(
            rule["formal_rule"]["conditions"][-1],
            "purpose ∈ {coincideWithAppointedElection, coincideWithAnotherAppointedReferendum}",
        )

    def test_source_and_secondary_cross_check_are_not_misrepresented(self):
        rules = load_rules()
        for rule in rules:
            source = rule["source"]
            cross_check = rule["current_text_cross_check"]
            self.assertEqual(
                source["sha256"],
                "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba",
            )
            self.assertEqual(source["transport_security"], "unencrypted_http")
            self.assertIs(source["server_authenticated_by_tls"], False)
            self.assertIsNone(source["source_path"])
            self.assertEqual(
                cross_check["status"], "secondary_reference_cross_check_only"
            )
        notes = " ".join(load_rules()[3]["source"]["article_specific_revision_notes"])
        self.assertIn("14.03.2022 № 60-ФЗ", notes)
        self.assertIn("21.07.2005 № 93-ФЗ", " ".join(load_rules()[4]["source"]["article_specific_revision_notes"]))

    def test_all_recorded_lean_declarations_exist(self):
        lean = (ROOT / "RFElectionLaw" / "Article15.lean").read_text(
            encoding="utf-8"
        )
        for rule in load_rules():
            for declaration in rule["lean"]["declarations"]:
                self.assertIn(declaration, lean)

    def test_derived_csv_and_summary_match_the_canonical_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "results" / "article15-rules.jsonl").write_text(
                (ROOT / "results" / "article15-rules.jsonl").read_text(
                    encoding="utf-8"
                ),
                encoding="utf-8",
            )
            summary = export_rules(root)
            with (root / "results" / "article15-rules.csv").open(
                encoding="utf-8-sig", newline=""
            ) as handle:
                rows = list(csv.DictReader(handle))
            self.assertEqual(len(rows), 8)
            self.assertEqual(summary["rule_count"], 8)
            self.assertEqual(
                summary["status_counts"]["provisional_formalization"], 8
            )
            self.assertEqual(summary["lean_declaration_references"], 48)
            self.assertFalse(summary["source_authenticated_by_tls"])
            self.assertEqual(summary["repository_copy_file_count"], 1)
            self.assertEqual(summary["repository_copy"]["path"], "sources/user-provided/2026-12-11/fz-67-2002.mht")
            self.assertEqual(summary["repository_copy"]["sha256"], "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba")
            self.assertFalse(summary["repository_copy"]["server_authenticated_by_tls"])
            self.assertEqual(summary["archived_source_file_count"], 0)
            self.assertEqual(
                summary["coverage_effect"], "none; 67-FZ remains locator_recorded"
            )


if __name__ == "__main__":
    unittest.main()
