import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_article14_rules import export_rules, load_rules


class Article14RulesTests(unittest.TestCase):
    def test_all_four_paragraphs_are_recorded_in_order(self):
        rules = load_rules()
        self.assertEqual(len(rules), 4)
        self.assertEqual(
            [rule["provision_id"] for rule in rules],
            [f"article-14/paragraph-{number}" for number in range(1, 5)],
        )
        self.assertTrue(all(rule["quote"].strip() for rule in rules))

    def test_paragraph_3_preserves_all_association_conditions_and_delegation(self):
        rule = load_rules()[2]
        formal = rule["formal_rule"]
        self.assertEqual(
            formal["groupCompositionAuthority"],
            {
                "federal": "federalConstitutionalLaw",
                "subject": "subjectLaw in accordance with Article 36(1)",
                "local": "subjectLaw in accordance with Article 36(1)",
            },
        )
        self.assertIn(
            "registeredAtLeastOneYearBeforeGroupFormation",
            formal["associationInitiative"]["commonRequirements"],
        )
        self.assertIn(
            "registeredAtSameOrHigherLevel",
            formal["associationInitiative"]["commonRequirements"],
        )
        self.assertIn(
            "regardless of its numerical composition",
            formal["governingUnit"],
        )
        self.assertIn("75f367ee7e19a9b282b6610b17d892f7f855650f", rule["current_text_cross_check"]["article36_reference_url"])

    def test_source_and_secondary_cross_check_are_not_misrepresented(self):
        for rule in load_rules():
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
        self.assertIn(
            "21.07.2005 № 93-ФЗ",
            load_rules()[2]["source"]["article_specific_revision_note"],
        )

    def test_all_recorded_lean_declarations_exist(self):
        lean = (ROOT / "RFElectionLaw" / "Article14.lean").read_text(
            encoding="utf-8"
        )
        for rule in load_rules():
            for declaration in rule["lean"]["declarations"]:
                self.assertIn(declaration, lean)

    def test_article14_model_keeps_the_scope_and_signature_limits_explicit(self):
        rules = load_rules()
        self.assertEqual(
            rules[2]["formal_rule"]["associationInitiative"]["allowedLevels"],
            ["subject", "local"],
        )
        self.assertIn(
            "численные минимумы",
            rules[2]["limitations"][2].lower(),
        )
        self.assertIn(
            "не задаёт в этом пункте количество",
            rules[3]["formal_rule"]["interpretation"],
        )

    def test_derived_csv_and_summary_match_the_canonical_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "results" / "article14-rules.jsonl").write_text(
                (ROOT / "results" / "article14-rules.jsonl").read_text(
                    encoding="utf-8"
                ),
                encoding="utf-8",
            )
            summary = export_rules(root)
            with (root / "results" / "article14-rules.csv").open(
                encoding="utf-8-sig", newline=""
            ) as handle:
                rows = list(csv.DictReader(handle))
            self.assertEqual(len(rows), 4)
            self.assertEqual(summary["rule_count"], 4)
            self.assertEqual(
                summary["status_counts"]["provisional_formalization"], 4
            )
            self.assertEqual(summary["lean_declaration_references"], 31)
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
