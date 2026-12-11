import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_article13_rules import export_rules, load_rules


class Article13RulesTests(unittest.TestCase):
    def test_all_four_paragraphs_are_recorded_in_order(self):
        rules = load_rules()
        self.assertEqual(len(rules), 4)
        self.assertEqual(
            [rule["provision_id"] for rule in rules],
            [f"article-13/paragraph-{number}" for number in range(1, 5)],
        )
        self.assertTrue(all(rule["quote"].strip() for rule in rules))

    def test_quotes_cover_the_four_distinct_statutory_rules(self):
        rules = load_rules()
        quotes = [rule["quote"] for rule in rules]
        self.assertIn("статьи 10.1", quotes[0])
        self.assertIn("только в случае нарушения", quotes[1])
        self.assertIn("не может превышать два года", quotes[2])
        self.assertIn("Установление иных обстоятельств", quotes[3])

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
        self.assertEqual(
            rules[0]["source"]["quote_normalization"].split(";")[0],
            "В пункте 1 надстрочный элемент 1 в HTML-разметке после номера статьи 10 нормализован как 10.1",
        )

    def test_all_recorded_lean_declarations_exist(self):
        lean = (ROOT / "RFElectionLaw" / "Article13.lean").read_text(
            encoding="utf-8"
        )
        for rule in load_rules():
            for declaration in rule["lean"]["declarations"]:
                self.assertIn(declaration, lean)

    def test_article13_rule_model_keeps_discretion_and_external_inputs_explicit(self):
        rules = load_rules()
        self.assertIn(
            "не обязанность отказать",
            rules[1]["formal_rule"]["interpretation"],
        )
        self.assertIn(
            "входным юридическим фактом",
            rules[2]["limitations"][0],
        )
        self.assertIn(
            "не являются автоматическими запретами",
            rules[3]["formal_rule"]["interpretation"],
        )

    def test_derived_csv_and_summary_match_the_canonical_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "results" / "article13-rules.jsonl").write_text(
                (ROOT / "results" / "article13-rules.jsonl").read_text(
                    encoding="utf-8"
                ),
                encoding="utf-8",
            )
            summary = export_rules(root)
            with (root / "results" / "article13-rules.csv").open(
                encoding="utf-8-sig", newline=""
            ) as handle:
                rows = list(csv.DictReader(handle))
            self.assertEqual(len(rows), 4)
            self.assertEqual(summary["rule_count"], 4)
            self.assertEqual(
                summary["status_counts"]["provisional_formalization"], 4
            )
            self.assertEqual(summary["lean_declaration_references"], 22)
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
