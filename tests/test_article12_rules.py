import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_article12_rules import export_rules, load_rules


class Article12RulesTests(unittest.TestCase):
    def test_all_nine_paragraphs_are_recorded_in_order(self):
        rules = load_rules()
        self.assertEqual(len(rules), 9)
        self.assertEqual(
            [rule["provision_id"] for rule in rules],
            [f"article-12/paragraph-{number}" for number in range(1, 10)],
        )
        self.assertTrue(all(rule["quote"].strip() for rule in rules))

    def test_source_provenance_distinguishes_archived_user_copy_from_official_text(self):
        rules = load_rules()
        self.assertEqual(
            {rule["source"]["sha256"] for rule in rules},
            {"47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"},
        )
        self.assertTrue(all(rule["source"]["transport_security"] == "unencrypted_http" for rule in rules))
        self.assertTrue(all(rule["source"]["server_authenticated_by_tls"] is False for rule in rules))
        self.assertTrue(all(rule["source"]["source_path"] == "sources/user-provided/2026-12-11/fz-67-2002.mht" for rule in rules))
        self.assertTrue(all(rule["source"]["repository_copy_status"] == "user_supplied_http_copy_archived" for rule in rules))

    def test_all_recorded_lean_declarations_exist(self):
        lean = (ROOT / "RFElectionLaw" / "Article12.lean").read_text(encoding="utf-8")
        for rule in load_rules():
            for declaration in rule["lean"]["declarations"]:
                self.assertIn(declaration, lean)

    def test_paragraph_8_contains_the_five_statutory_categories(self):
        rule = load_rules()[7]
        self.assertEqual(
            rule["formal_rule"]["prohibitedTopicKinds"],
            [
                "termOfOfficeOrEarlyElection",
                "personalCompositionOfBodies",
                "electionOrAppointmentOfOfficials",
                "budgetOrFinancialObligations",
                "emergencyOrUrgentSafetyMeasures",
            ],
        )

    def test_derived_csv_and_summary_match_the_canonical_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "results" / "article12-rules.jsonl").write_text(
                (ROOT / "results" / "article12-rules.jsonl").read_text(encoding="utf-8"),
                encoding="utf-8",
            )
            archive = root / "sources" / "user-provided" / "2026-12-11"
            archive.mkdir(parents=True)
            (archive / "fz-67-2002.mht").write_bytes(
                (ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht").read_bytes()
            )
            summary = export_rules(root)
            with (root / "results" / "article12-rules.csv").open(
                encoding="utf-8-sig", newline=""
            ) as handle:
                rows = list(csv.DictReader(handle))
            self.assertEqual(len(rows), 9)
            self.assertEqual(summary["rule_count"], 9)
            self.assertEqual(summary["status_counts"]["provisional_formalization"], 9)
            self.assertEqual(summary["lean_declaration_references"], 34)
            self.assertFalse(summary["source_authenticated_by_tls"])
            self.assertEqual(summary["archived_official_text_file_count"], 0)
            self.assertEqual(summary["repository_copy_file_count"], 1)
            self.assertEqual(summary["repository_copy"]["path"], "sources/user-provided/2026-12-11/fz-67-2002.mht")
            self.assertEqual(summary["repository_copy"]["sha256"], "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba")
            self.assertFalse(summary["repository_copy"]["server_authenticated_by_tls"])
            self.assertEqual(summary["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
