from __future__ import annotations

import csv
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_articles72_80_rules as exporter


EXPECTED_COUNTS = {
    "72": 4, "73": 13, "74": 6, "75": 17, "76": 35,
    "77": 31, "78": 6, "79": 1, "80": 10,
}


class Articles72To80InventoryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.rows = [row for article in exporter.ARTICLES for row in cls.data["articles"][article]]

    def test_nine_articles_have_exact_structural_inventory(self):
        actual = {article: len(self.data["articles"][article]) for article in exporter.ARTICLES}
        self.assertEqual(actual, EXPECTED_COUNTS)
        self.assertEqual(sum(actual.values()), 123)
        self.assertEqual(sum(row["status"] == "active" for row in self.rows), 122)
        self.assertEqual(sum(row["status"] == "repealed" for row in self.rows), 1)

    def test_nested_and_unnumbered_provisions_keep_distinct_ids(self):
        ids = {row["provision_id"] for row in self.rows}
        expected = {
            "article-73/paragraph-7.ground-1", "article-73/paragraph-7.ground-2",
            "article-73/paragraph-7.ground-3", "article-75/paragraph-7.1",
            "article-75/paragraph-9.1", "article-76/paragraph-7.zh",
            "article-77/paragraph-2.a.1", "article-78/paragraph-2.1",
            "article-80/paragraph-3.item-1", "article-80/paragraph-3.item-2",
            "article-80/paragraph-3.item-3",
        }
        self.assertTrue(expected.issubset(ids))

    def test_only_article_80_paragraph_6_is_repealed(self):
        actual = {row["provision_id"] for row in self.rows if row["status"] == "repealed"}
        self.assertEqual(actual, exporter.REPEALED)
        self.assertEqual(actual, {"article-80/paragraph-6"})
        for row in self.rows:
            article = row["provision_id"].split("/")[0].removeprefix("article-")
            rule = exporter.build_rule(article, row, self.data)
            if row["status"] == "repealed":
                self.assertEqual(rule["status"], "repealed_provision_retained_for_history")
                self.assertEqual(rule["lean"]["declarations"], [])
            else:
                self.assertEqual(rule["status"], "provisional_formalization")
                self.assertEqual(len(rule["lean"]["declarations"]), 1)

    def test_all_quotes_are_present_in_archived_source(self):
        self.assertTrue(all(row["quote"].strip() for row in self.rows))

    def test_secondary_cross_checks_are_not_mislabeled_as_official(self):
        for article in exporter.ARTICLES:
            cross_check = self.data["current_text_cross_checks"][article]
            self.assertEqual(cross_check["provider"], "ConsultantPlus")
            self.assertEqual(cross_check["status"], "secondary_reference_cross_check_only")
            self.assertEqual(cross_check["edition_date_reported"], "2026-07-26")
            self.assertEqual(cross_check["checked_on"], "2026-12-12")

    def test_transition_notes_remain_external_inputs(self):
        by_article = {note["article"] for note in self.data["transitional_notes"]}
        self.assertTrue({"72", "76"}.issubset(by_article))
        for note in self.data["transitional_notes"]:
            self.assertIn("appointment date", note["note"].lower())

    def test_article_261_fz_is_not_mislabeled_as_an_amendment_to_articles_72_80(self):
        note = self.data["related_amendment_context"][0]
        self.assertIn("not Articles 72–80", note["note"])
        self.assertIn("Article 75(6) and (7)", note["note"])

    def test_article_80_transitional_paragraphs_are_not_marked_repealed(self):
        by_id = {row["provision_id"]: row for row in self.rows}
        for suffix in ("1", "2", "3", "3.item-1", "3.item-2", "3.item-3", "4", "5", "7"):
            self.assertEqual(by_id[f"article-80/paragraph-{suffix}"]["status"], "active")

    def test_all_modules_and_exports_match_metadata(self):
        for article in exporter.ARTICLES:
            rows = self.data["articles"][article]
            module = ROOT / "RFElectionLaw" / f"Article{article}.lean"
            jsonl = ROOT / "results" / f"article{article}-rules.jsonl"
            csv_path = ROOT / "results" / f"article{article}-rules.csv"
            summary_path = ROOT / "results" / f"article{article}-summary.json"
            self.assertTrue(module.exists(), str(module))
            self.assertTrue(jsonl.exists(), str(jsonl))
            self.assertTrue(csv_path.exists(), str(csv_path))
            self.assertTrue(summary_path.exists(), str(summary_path))
            lean = module.read_text(encoding="utf-8")
            self.assertIn(f"theorem article{article}Coverage_complete", lean)
            self.assertIn(f"theorem article{article}Coverage_valid", lean)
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
            "72": "article72_media_summary_deadline_is_one_day",
            "73": "article73_decision_change_wait_is_two_years",
            "76": "article76_federal_list_removal_threshold_is_strictly_over_twenty_five_percent",
            "77": "article77_extra_campaign_funds_threshold_is_strictly_over_ten_percent",
            "78": "article78_court_complaint_deadline_is_ten_days",
            "80": "article80_entry_into_force_wait_is_ten_days",
        }
        for article, theorem in checks.items():
            path = ROOT / "RFElectionLaw" / f"Article{article}.lean"
            self.assertIn(f"theorem {theorem}", path.read_text(encoding="utf-8"))

    def test_combined_summary_records_scope_and_counts(self):
        path = ROOT / "results" / "articles72-80-summary.json"
        self.assertTrue(path.exists())
        summary = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(summary["article_count"], 9)
        self.assertEqual(summary["structural_provision_count"], 123)
        self.assertEqual(summary["provisional_rule_count"], 122)
        self.assertEqual(summary["repealed_provision_count"], 1)
        self.assertEqual(summary["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
