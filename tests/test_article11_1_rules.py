import csv
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_rules import export_rules, load_rules


class Article11_1RulesTests(unittest.TestCase):
    def test_four_paragraphs_are_separately_recorded_with_exact_source_identity(self):
        rules = load_rules()
        self.assertEqual(len(rules), 4)
        self.assertEqual(
            [rule["provision_id"] for rule in rules],
            [f"article-11.1/paragraph-{number}" for number in range(1, 5)],
        )
        self.assertEqual(
            {rule["source"]["sha256"] for rule in rules},
            {"47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"},
        )
        self.assertTrue(all(rule["quote"].endswith(".") for rule in rules))

    def test_source_is_not_mislabeled_as_tls_authenticated_or_archived(self):
        rules = load_rules()
        self.assertTrue(all(rule["source"]["transport_security"] == "unencrypted_http" for rule in rules))
        self.assertTrue(all(rule["source"]["server_authenticated_by_tls"] is False for rule in rules))
        self.assertTrue(all(rule["source"]["source_path"] is None for rule in rules))

    def test_lean_declarations_exist(self):
        source = (ROOT / "RFElectionLaw" / "Article11_1.lean").read_text(encoding="utf-8")
        for rule in load_rules():
            for declaration in rule["lean"]["declarations"]:
                self.assertIn(declaration, source)

    def test_csv_and_summary_are_derived_from_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "RFElectionLaw").mkdir()
            (root / "tools").mkdir()
            (root / "tests").mkdir()
            (root / "results" / "rules.jsonl").write_text(
                (ROOT / "results" / "rules.jsonl").read_text(encoding="utf-8"),
                encoding="utf-8",
            )
            summary = export_rules(root)
            with (root / "results" / "rules.csv").open(encoding="utf-8-sig", newline="") as handle:
                csv_rows = list(csv.DictReader(handle))
            self.assertEqual(len(csv_rows), 4)
            self.assertEqual(summary["rule_count"], 4)
            self.assertEqual(summary["rule_kind_counts"]["within_days_after_event"], 1)
            self.assertFalse(summary["source_authenticated_by_tls"])
            self.assertEqual(summary["repository_copy_file_count"], 1)
            self.assertEqual(summary["repository_copy"]["path"], "sources/user-provided/2026-12-11/fz-67-2002.mht")
            self.assertEqual(summary["repository_copy"]["sha256"], "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba")
            self.assertFalse(summary["repository_copy"]["server_authenticated_by_tls"])
            self.assertEqual(summary["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
