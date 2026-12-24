from __future__ import annotations

import csv
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_articles62_71_rules as exporter


EXPECTED_COUNTS = {
    "62": 1, "63": 39, "63.1": 11, "64": 20, "64.1": 21,
    "65": 17, "66": 29, "67": 20, "68": 63, "69": 11, "70": 25, "71": 29,
}


class Articles62To71InventoryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.rows = [row for article in exporter.ARTICLES for row in cls.data["articles"][article]]

    def test_twelve_articles_include_inserted_articles_and_exact_inventory(self):
        actual = {article: len(self.data["articles"][article]) for article in exporter.ARTICLES}
        self.assertEqual(actual, EXPECTED_COUNTS)
        self.assertEqual(sum(actual.values()), 286)
        self.assertEqual(sum(row["status"] == "active" for row in self.rows), 257)
        self.assertEqual(sum(row["status"] == "repealed" for row in self.rows), 29)

    def test_ids_are_unique_and_retain_nested_numbering(self):
        ids = [row["provision_id"] for row in self.rows]
        self.assertEqual(len(ids), len(set(ids)))
        expected = {
            "article-63/paragraph-2.1",
            "article-63.1/paragraph-4.a",
            "article-64/paragraph-11.2",
            "article-64.1/paragraph-13.1",
            "article-66/paragraph-8.1.g",
            "article-68/paragraph-5.d.1",
            "article-71/paragraph-18.i",
        }
        self.assertTrue(expected.issubset(set(ids)))

    def test_exactly_twenty_nine_repealed_fragments_are_history_only(self):
        actual = {row["provision_id"] for row in self.rows if row["status"] == "repealed"}
        self.assertEqual(actual, exporter.REPEALED)
        self.assertEqual(len(actual), 29)
        for row in self.rows:
            article = row["provision_id"].split("/")[0].removeprefix("article-")
            rule = exporter.build_rule(article, row, self.data)
            if row["status"] == "repealed":
                self.assertEqual(rule["status"], "repealed_provision_retained_for_history")
                self.assertEqual(rule["lean"]["declarations"], [])
            else:
                self.assertEqual(rule["status"], "provisional_formalization")
                self.assertEqual(len(rule["lean"]["declarations"]), 1)

    def test_all_quotes_are_present_in_the_archived_user_copy(self):
        # load_metadata checks every quote after removing whitespace-only
        # presentation differences such as superscript digits in HTML spans.
        self.assertTrue(all(row["quote"].strip() for row in self.rows))

    def test_superscript_spacing_is_a_presentation_difference(self):
        paragraph = next(row for row in self.rows if row["provision_id"] == "article-63/paragraph-8")
        self.assertIn("5 1", paragraph["quote"])
        self.assertEqual("".join(paragraph["quote"].split()), "".join(paragraph["quote"].replace("5 1", "51").split()))

    def test_secondary_cross_checks_are_not_mislabeled_as_official(self):
        for article in exporter.ARTICLES:
            cross_check = self.data["current_text_cross_checks"][article]
            self.assertEqual(cross_check["provider"], "ConsultantPlus")
            self.assertEqual(cross_check["status"], "secondary_reference_cross_check_only")
            self.assertEqual(cross_check["edition_date_reported"], "2026-07-26")

    def test_transition_notes_remain_external_inputs(self):
        ids = {note["provision_id"] for note in self.data["transitional_notes"]}
        self.assertTrue({
            "article-63/paragraph-1", "article-63/paragraph-13",
            "article-63.1/paragraph-7", "article-64/paragraph-1",
            "article-64/paragraph-9", "article-64/paragraph-15",
            "article-65/paragraph-1", "article-66/paragraph-1",
            "article-66/paragraph-19", "article-67/paragraph-1.1",
            "article-68/paragraph-1", "article-69/paragraph-1",
            "article-70/paragraph-1", "article-71/paragraph-1",
        }.issubset(ids))

    def test_portable_box_overlap_is_documented_not_resolved(self):
        notes = [n for n in self.data["interpretive_notes"] if n["provision_id"] == "article-66/paragraph-8"]
        self.assertEqual(len(notes), 1)
        self.assertIn("501", notes[0]["note"])
        self.assertIn("1001", notes[0]["note"])

    def test_all_modules_and_exports_match_metadata(self):
        for article in exporter.ARTICLES:
            rows = self.data["articles"][article]
            stem = f"article{article.replace('.', '_')}"
            module = ROOT / "RFElectionLaw" / f"Article{exporter.module_name(article)}.lean"
            jsonl = ROOT / "results" / f"{stem}-rules.jsonl"
            csv_path = ROOT / "results" / f"{stem}-rules.csv"
            summary_path = ROOT / "results" / f"{stem}-summary.json"
            self.assertTrue(module.exists(), str(module))
            self.assertTrue(jsonl.exists(), str(jsonl))
            self.assertTrue(csv_path.exists(), str(csv_path))
            self.assertTrue(summary_path.exists(), str(summary_path))
            lean = module.read_text(encoding="utf-8")
            self.assertIn(f"theorem article{exporter.module_name(article)}Coverage_complete", lean)
            self.assertIn(f"theorem article{exporter.module_name(article)}Coverage_valid", lean)
            for row in rows:
                suffix = row["provision_id"].split("/paragraph-")[-1]
                declaration = exporter.declaration_name(article, suffix)
                if row["status"] == "repealed":
                    self.assertNotIn(f"def {declaration} : Norm", lean)
                else:
                    self.assertIn(f"def {declaration} : Norm", lean)
            records = [json.loads(line) for line in jsonl.read_text(encoding="utf-8").splitlines()]
            self.assertEqual([r["provision_id"] for r in records], [r["provision_id"] for r in rows])
            with csv_path.open(encoding="utf-8-sig", newline="") as handle:
                self.assertEqual(len(list(csv.DictReader(handle))), len(rows))
            summary = json.loads(summary_path.read_text(encoding="utf-8"))
            self.assertEqual(summary["structural_provision_count"], len(rows))
            self.assertEqual(summary["repealed_provision_count"], sum(r["status"] == "repealed" for r in rows))
            self.assertEqual(summary["archived_official_source_file_count"], 0)

    def test_lean_arithmetic_models_are_present(self):
        checks = {
            "63": "article63_ballot_manufacture_limit_is_one_and_half_percent",
            "63.1": "article63_1_voting_period_maximum_is_three_days",
            "64": "article64_minimum_voting_duration_is_ten_hours",
            "65": "article65_general_early_voting_boundary_is_twenty_days",
            "66": "article66_outside_voting_request_boundaries",
            "70": "article70_referendum_participation_must_exceed_half",
            "71": "article71_candidate_proposal_deadline_is_fourteen_days",
        }
        for article, theorem in checks.items():
            path = ROOT / "RFElectionLaw" / f"Article{exporter.module_name(article)}.lean"
            self.assertIn(f"theorem {theorem}", path.read_text(encoding="utf-8"))

    def test_combined_summary_records_scope_and_counts(self):
        path = ROOT / "results" / "articles62-71-summary.json"
        self.assertTrue(path.exists())
        summary = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(summary["article_count"], 12)
        self.assertEqual(summary["structural_provision_count"], 286)
        self.assertEqual(summary["provisional_rule_count"], 257)
        self.assertEqual(summary["repealed_provision_count"], 29)
        self.assertEqual(summary["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
