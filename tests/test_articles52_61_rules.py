from __future__ import annotations

import csv
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_articles52_61_rules as exporter


EXPECTED_COUNTS = {
    "52": 8, "53": 9, "54": 12, "55": 1, "56": 17,
    "57": 15, "58": 48, "59": 19, "60": 14, "61": 20,
}


class Articles52To61InventoryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.rows = [
            row
            for article in exporter.ARTICLES
            for row in cls.data["articles"][article]
        ]

    def test_ten_articles_have_exact_structural_inventory(self):
        actual = {
            article: len(self.data["articles"][article])
            for article in exporter.ARTICLES
        }
        self.assertEqual(actual, EXPECTED_COUNTS)
        self.assertEqual(sum(actual.values()), 163)

    def test_ids_are_unique_and_keep_inserted_and_nested_numbering(self):
        ids = [row["provision_id"] for row in self.rows]
        self.assertEqual(len(ids), len(set(ids)))
        expected = {
            "article-53/paragraph-4.1",
            "article-58/paragraph-5.a",
            "article-58/paragraph-6.p.1",
            "article-58/paragraph-6.p.6",
            "article-58/paragraph-13.d",
            "article-60/paragraph-5.zh",
            "article-61/paragraph-7.1",
        }
        self.assertTrue(expected.issubset(set(ids)))

    def test_all_quotes_are_present_in_the_archived_user_copy(self):
        # load_metadata checks every normalized quote against the decoded MHTML.
        self.assertTrue(all(row["quote"].strip() for row in self.rows))

    def test_exactly_nine_repealed_provisions_are_history_only(self):
        actual = {
            row["provision_id"]
            for row in self.rows
            if row.get("status") == "repealed"
        }
        self.assertEqual(actual, exporter.REPEALED)
        self.assertEqual(len(actual), 9)
        for row in self.rows:
            rule = exporter.build_rule(
                row["provision_id"].split("/")[0].split("-")[-1],
                row,
                self.data,
            )
            if row["provision_id"] in actual:
                self.assertEqual(rule["status"], "repealed_provision_retained_for_history")
                self.assertEqual(rule["lean"]["declarations"], [])
            else:
                self.assertEqual(rule["status"], "provisional_formalization")
                self.assertEqual(len(rule["lean"]["declarations"]), 1)

    def test_article_58_donor_bans_are_separate_and_complete(self):
        ids = {
            row["provision_id"]
            for row in self.data["articles"]["58"]
        }
        expected = {
            f"article-58/paragraph-6.{suffix}"
            for suffix in ["a", "b", "v", "g", "d", "e", "zh", "z", "i", "k", "l", "m", "n", "o", "p"]
        }
        expected |= {
            f"article-58/paragraph-6.p.{n}"
            for n in range(1, 7)
        }
        self.assertTrue(expected.issubset(ids))
        self.assertEqual(len(expected), 21)

    def test_amendment_locators_do_not_overstate_archival_status(self):
        amendments = {
            item["citation"]: item
            for item in self.data["official_amendment_references"]
        }
        law99 = amendments["Федеральный закон от 15.05.2024 № 99-ФЗ"]
        self.assertEqual(law99["publication_number"], "0001202405150026")
        self.assertEqual(
            law99["archive_status"],
            "official_locator_recorded_text_not_archived",
        )
        law115 = amendments["Федеральный закон от 23.05.2025 № 115-ФЗ"]
        self.assertIsNone(law115["official_publication_url"])
        self.assertIsNone(law115["publication_number"])
        self.assertEqual(
            law115["archive_status"],
            "official_locator_not_verified_text_not_archived",
        )
        law130 = amendments["Федеральный закон от 02.05.2026 № 130-ФЗ"]
        self.assertEqual(law130["publication_number"], "0001202605020015")
        self.assertEqual(
            law130["archive_status"],
            "official_locator_recorded_text_not_archived",
        )

    def test_article_58_transition_dates_remain_distinct(self):
        notes = [
            note for note in self.data["transitional_notes"]
            if note["provision_id"] in {
                "article-58/paragraph-11",
                "article-58/paragraph-12",
            }
        ]
        self.assertEqual(len(notes), 3)
        dual_transition_notes = [
            note for note in notes
            if "after 1 January 2026" in note["note"]
            and "after 1 January 2028" in note["note"]
        ]
        self.assertEqual(len(dual_transition_notes), 2)
        self.assertTrue(any(
            note["provision_id"] == "article-58/paragraph-11"
            and "after 2 May 2026" in note["note"]
            for note in notes
        ))

    def test_interpretive_notes_are_separate_from_statutory_rules(self):
        notes = self.data["interpretive_notes"]
        self.assertEqual(len(notes), 2)
        provision_ids = {row["provision_id"] for row in self.rows}
        self.assertTrue(all(note["provision_id"] in provision_ids for note in notes))
        self.assertTrue(any("10-P" in note["note"] for note in notes))
        self.assertTrue(any("paragraph 96" in note["note"] for note in notes))

    def test_secondary_cross_checks_are_not_mislabeled_as_official(self):
        for article in exporter.ARTICLES:
            cross_check = self.data["current_text_cross_checks"][article]
            self.assertEqual(cross_check["provider"], "ConsultantPlus")
            self.assertEqual(
                cross_check["status"],
                "secondary_reference_cross_check_only",
            )
            self.assertEqual(cross_check["edition_date_reported"], "2026-07-26")

    def test_every_article_has_lean_jsonl_csv_and_summary_outputs(self):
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
                if row["provision_id"] in exporter.REPEALED:
                    self.assertNotIn(f"def {declaration} : Norm", lean)
                else:
                    self.assertIn(f"def {declaration} : Norm", lean)

            records = [
                json.loads(line)
                for line in jsonl.read_text(encoding="utf-8").splitlines()
            ]
            self.assertEqual(
                [record["provision_id"] for record in records],
                [row["provision_id"] for row in rows],
            )
            statuses = {record["provision_id"]: record["status"] for record in records}
            for row in rows:
                expected = (
                    "repealed_provision_retained_for_history"
                    if row["provision_id"] in exporter.REPEALED
                    else "provisional_formalization"
                )
                self.assertEqual(statuses[row["provision_id"]], expected)

            with csv_path.open(encoding="utf-8-sig", newline="") as handle:
                csv_rows = list(csv.DictReader(handle))
            self.assertEqual(len(csv_rows), len(rows))
            summary = json.loads(summary_path.read_text(encoding="utf-8"))
            self.assertEqual(summary["structural_provision_count"], len(rows))
            self.assertEqual(summary["repealed_provision_count"], sum(
                row["provision_id"] in exporter.REPEALED for row in rows
            ))
            self.assertEqual(summary["archived_official_source_file_count"], 0)

    def test_combined_summary_records_historical_and_active_counts(self):
        path = ROOT / "results" / "articles52-61-summary.json"
        self.assertTrue(path.exists())
        summary = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(summary["article_count"], 10)
        self.assertEqual(summary["structural_provision_count"], 163)
        self.assertEqual(summary["provisional_rule_count"], 154)
        self.assertEqual(summary["repealed_provision_count"], 9)
        self.assertEqual(
            summary["coverage_effect"],
            "none; 67-FZ remains locator_recorded",
        )


if __name__ == "__main__":
    unittest.main()
