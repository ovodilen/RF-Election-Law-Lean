from __future__ import annotations

import csv
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_articles42_51_rules as exporter


EXPECTED_COUNTS = {
    "42": 2, "43": 4, "44": 1, "45": 8, "46": 3,
    "47": 23, "48": 47, "49": 5, "50": 23, "51": 12,
}


class Articles42To51InventoryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)

    def test_all_ten_articles_have_exact_structural_inventory(self):
        actual = {
            article: len(self.data["articles"][article])
            for article in exporter.ARTICLES
        }
        self.assertEqual(actual, EXPECTED_COUNTS)
        self.assertEqual(sum(actual.values()), 128)

    def test_provision_ids_are_unique_and_in_source_order(self):
        for article in exporter.ARTICLES:
            rows = self.data["articles"][article]
            ids = [row["provision_id"] for row in rows]
            self.assertEqual(len(ids), len(set(ids)))
            self.assertTrue(all(
                value.startswith(f"article-{article}/paragraph-")
                for value in ids
            ))
        self.assertEqual(
            [row["provision_id"] for row in self.data["articles"]["44"]],
            ["article-44/paragraph-1"],
        )

    def test_every_quote_is_present_in_the_archived_user_copy(self):
        # load_metadata validates every quote against the decoded MHTML corpus.
        for article in exporter.ARTICLES:
            self.assertTrue(all(
                row["quote"].strip()
                for row in self.data["articles"][article]
            ))

    def test_inserted_and_nested_numbering_is_kept_separate(self):
        expected = {
            "article-45/paragraph-5.1",
            "article-47/paragraph-5.a",
            "article-47/paragraph-8.a.1",
            "article-48/paragraph-2.1",
            "article-48/paragraph-9.1-1",
            "article-48/paragraph-9.2-2",
            "article-50/paragraph-1.3.a",
            "article-50/paragraph-11.1",
            "article-51/paragraph-4.1",
            "article-51/paragraph-5.1",
        }
        actual = {
            row["provision_id"]
            for article in exporter.ARTICLES
            for row in self.data["articles"][article]
        }
        self.assertTrue(expected.issubset(actual))

    def test_all_provisions_are_active_and_formalized(self):
        for article in exporter.ARTICLES:
            for row in self.data["articles"][article]:
                self.assertEqual(row.get("status", "active"), "active")
                self.assertIn(row["rule_kind"], exporter.ALLOWED_KINDS)
                rule = exporter.build_rule(article, row, self.data)
                self.assertEqual(rule["status"], "provisional_formalization")
                self.assertEqual(len(rule["lean"]["declarations"]), 1)

    def test_secondary_cross_checks_are_not_mislabeled_as_official(self):
        for article in exporter.ARTICLES:
            cross_check = self.data["current_text_cross_checks"][article]
            self.assertEqual(cross_check["provider"], "ConsultantPlus")
            self.assertEqual(cross_check["status"], "secondary_reference_cross_check_only")
            self.assertEqual(cross_check["edition_date_reported"], "2026-07-26")

    def test_amendment_locators_and_archival_limits_are_explicit(self):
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
        law130 = amendments["Федеральный закон от 02.05.2026 № 130-ФЗ"]
        self.assertIsNone(law130["official_publication_url"])
        self.assertEqual(
            law130["archive_status"],
            "official_locator_not_verified_text_not_archived",
        )
        self.assertEqual(
            self.data["source"]["transport_security"],
            "unencrypted_http",
        )
        self.assertFalse(self.data["source"]["server_authenticated_by_tls"])

    def test_transitional_notes_are_scoped_by_appointment_date(self):
        notes = self.data["transitional_notes"]
        self.assertEqual(len(notes), 5)
        self.assertTrue(any(
            note["provision_id"] == "article-43/paragraph-2"
            and "after 15 May 2024" in note["note"]
            for note in notes
        ))
        self.assertTrue(any(
            note["provision_id"] == "article-48/paragraph-9.1-1"
            and "after 2 May 2026" in note["note"]
            for note in notes
        ))
        self.assertTrue(any(
            note["provision_id"] == "article-51/paragraph-4.1"
            and "after 15 May 2024" in note["note"]
            for note in notes
        ))

    def test_interpretive_notes_are_not_counted_as_statutory_rules(self):
        notes = self.data["interpretive_notes"]
        self.assertEqual(len(notes), 5)
        rule_ids = {
            row["provision_id"]
            for article in exporter.ARTICLES
            for row in self.data["articles"][article]
        }
        self.assertTrue(all(note["provision_id"] in rule_ids for note in notes))
        self.assertEqual(sum(EXPECTED_COUNTS.values()), 128)

    def test_generated_lean_modules_and_jsonl_match_metadata(self):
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

            source = module.read_text(encoding="utf-8")
            self.assertIn(f"theorem article{article}Coverage_complete", source)
            self.assertIn(f"theorem article{article}Coverage_valid", source)
            for row in rows:
                suffix = row["provision_id"].split("/paragraph-")[-1]
                declaration = exporter.declaration_name(article, suffix)
                self.assertIn(f"def {declaration} : Norm", source)

            records = [
                json.loads(line)
                for line in jsonl.read_text(encoding="utf-8").splitlines()
            ]
            self.assertEqual(
                [record["provision_id"] for record in records],
                [row["provision_id"] for row in rows],
            )
            with csv_path.open(encoding="utf-8-sig", newline="") as handle:
                csv_rows = list(csv.DictReader(handle))
            self.assertEqual(len(csv_rows), len(rows))
            summary = json.loads(summary_path.read_text(encoding="utf-8"))
            self.assertEqual(summary["rule_count"], len(rows))
            self.assertEqual(summary["archived_official_source_file_count"], 0)

    def test_combined_summary_records_batch_scope(self):
        path = ROOT / "results" / "articles42-51-summary.json"
        self.assertTrue(path.exists())
        summary = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(summary["article_count"], 10)
        self.assertEqual(summary["structural_provision_count"], 128)
        self.assertEqual(summary["rule_count"], 128)
        self.assertEqual(summary["repealed_provision_count"], 0)
        self.assertEqual(summary["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
