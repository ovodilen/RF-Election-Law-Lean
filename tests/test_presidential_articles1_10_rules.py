from __future__ import annotations
import csv
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles1_10_rules as exporter

EXPECTED = {"1": 2, "2": 2, "3": 24, "4": 1, "5": 8, "6": 3, "7": 4, "8": 4, "9": 2, "10": 2}


class PresidentialArticles1To10Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]]

    def test_inventory_has_52_nodes_in_source_order(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count)
        self.assertEqual(len(self.rows), 52)

    def test_source_archive_fingerprint_and_unknown_origin_are_explicit(self):
        source = self.data["source"]
        self.assertEqual(source["source_path"], "sources/user-provided/2026-12-11/fz-19-2003.mht")
        self.assertEqual(source["sha256"], "5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"], "d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["reported_provenance"], "origin_not_embedded_in_upload")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])

    def test_article3_keeps_hyphenated_inserted_paragraphs_and_nested_children(self):
        units = self.data["articles"]["3"]
        parts = [unit["part"] for unit in units if not unit["parent_provision_id"]]
        self.assertEqual(parts, ["1", "2", "3", "4", "5", "5¹", "5²", "5²-¹", "5²-²", "5²-³", "5²-⁴", "5³", "5⁴", "5⁵", "6", "7", "8"])
        nested = [unit for unit in units if unit["parent_provision_id"]]
        self.assertEqual([unit["part"] for unit in nested], ["1", "1¹", "1²", "2", "2¹", "3", "4"])
        parent = next(unit for unit in units if unit["part"] == "5²" and unit["node_type"] == "chapeau")
        self.assertEqual({unit["parent_provision_id"] for unit in nested}, {parent["provision_id"]})
        self.assertIn("до истечения 15 лет", next(unit for unit in nested if unit["part"] == "1²")["what"])

    def test_article4_is_not_given_an_artificial_paragraph_number(self):
        units = self.data["articles"]["4"]
        self.assertEqual(len(units), 1)
        self.assertEqual(units[0]["node_type"], "article_body")
        self.assertIsNone(units[0]["part"])
        self.assertTrue(units[0]["what"].startswith("Выборы Президента Российской Федерации проводятся по единому федеральному избирательному округу"))

    def test_other_article_part_numbers_are_preserved(self):
        self.assertEqual([u["part"] for u in self.data["articles"]["1"]], ["1", "2"])
        self.assertEqual([u["part"] for u in self.data["articles"]["2"]], ["1", "2"])
        self.assertEqual([u["part"] for u in self.data["articles"]["5"]], ["1", "2", "3", "4", "5", "6", "7", "8"])
        self.assertEqual([u["part"] for u in self.data["articles"]["6"]], ["1", "2", "3"])
        self.assertEqual([u["part"] for u in self.data["articles"]["7"]], ["1", "2", "3", "4"])
        self.assertEqual([u["part"] for u in self.data["articles"]["8"]], ["1", "2", "3", "4"])
        self.assertEqual([u["part"] for u in self.data["articles"]["9"]], ["1", "2"])
        self.assertEqual([u["part"] for u in self.data["articles"]["10"]], ["1", "2"])

    def test_numeric_models_are_literal(self):
        self.assertEqual(self.data["numeric_models"]["3"]["general_voting_age_years"], 18)
        self.assertEqual(self.data["numeric_models"]["3"]["minimum_presidential_candidate_age_years"], 35)
        self.assertEqual(self.data["numeric_models"]["3"]["minimum_residence_years"], 25)
        self.assertEqual(self.data["numeric_models"]["5"]["ordinary_appointment_earliest_days_before_vote"], 100)
        self.assertEqual(self.data["numeric_models"]["5"]["ordinary_appointment_latest_days_before_vote"], 90)

    def test_every_active_provision_has_a_lean_declaration(self):
        lean = (ROOT / "RFElectionLaw" / "PresidentialElection" / "Articles1_10.lean").read_text(encoding="utf-8")
        for article, unit in self.rows:
            self.assertIn(exporter.declaration(article, unit), lean, unit["provision_id"])

    def test_quotes_are_prefixes_and_no_technical_statutory_numbers_are_inserted(self):
        for article, unit in self.rows:
            self.assertEqual(unit["quote"], unit["what"][:160], unit["provision_id"])
            self.assertFalse(unit["technical_id"], unit["provision_id"])

    def test_secondary_edition_cross_check_is_not_claimed_as_official_archive(self):
        check = self.data["current_text_cross_checks"]["1"]
        self.assertEqual(check["status"], "secondary_reference_only")
        self.assertEqual(check["edition_date_reported"], "2024-08-08")
        self.assertEqual(self.data["source"]["edition_date_reported"], "2024-08-08")

    def test_derived_csv_and_summary_match_the_canonical_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "RFElectionLaw" / "PresidentialElection").mkdir(parents=True)
            for relative in (
                "data/presidential_articles1_10_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
            ):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            summary = exporter.export(root)
            with (root / "results" / "presidential-articles1-10-rules.csv").open(encoding="utf-8-sig", newline="") as stream:
                rows = list(csv.DictReader(stream))
            self.assertEqual(len(rows), 52)
            self.assertEqual(summary["rule_count"], 52)
            self.assertEqual(summary["active_provision_count"], 52)
            self.assertFalse(summary["official_raw_response_archived"])


if __name__ == "__main__":
    unittest.main()
