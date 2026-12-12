from __future__ import annotations
import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles11_20_rules as exporter

EXPECTED = {"11": 2, "12": 11, "13": 1, "14": 5, "15": 6, "16": 5, "17": 3, "18": 1, "19": 30, "20": 20}


class PresidentialArticles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]]

    def test_exact_inventory_and_repealed_provisions(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 84)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 79)
        repealed = {u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}
        self.assertEqual(repealed, {
            "article-12/paragraph-9",
            "article-16/paragraph-5",
            "article-19/body/item-6",
            "article-19/body/item-16",
            "article-20/body/item-10",
        })

    def test_unnumbered_articles_and_nested_lists_keep_their_parents(self):
        ids = {u["provision_id"] for _, u in self.rows}
        self.assertIn("article-13/body", ids)
        self.assertIn("article-18/body", ids)
        art15 = [u for u in self.data["articles"]["15"] if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in art15], ["1", "2"])
        self.assertEqual({u["parent_provision_id"] for u in art15}, {"article-15/paragraph-4"})
        for article, count in (("19", 29), ("20", 19)):
            children = [u for u in self.data["articles"][article] if u["node_type"] == "list_item"]
            self.assertEqual(len(children), count)
            self.assertEqual([u["part"] for u in children], [str(i) for i in range(1, count + 1)])
            self.assertEqual({u["parent_provision_id"] for u in children}, {f"article-{article}/body"})

    def test_article12_list_and_article11_heading_note_are_preserved(self):
        self.assertTrue(self.data["article_heading_notes"]["11"].startswith("(Наименование в редакции"))
        self.assertTrue(any("Статья в редакции" in n for n in self.data["article_editorial_notes"]["11"]))
        p1 = next(u for u in self.data["articles"]["12"] if u["part"] == "1")
        self.assertIn("Центральная избирательная комиссия Российской Федерации", p1["what"])
        self.assertIn("участковые избирательные комиссии", p1["what"])

    def test_numeric_models_are_literal(self):
        numbers = self.data["numeric_models"]
        self.assertEqual(numbers["12"]["written_response_days"], 5)
        self.assertEqual(numbers["12"]["additional_verification_decision_days"], 10)
        self.assertEqual(numbers["14"]["territorial_commission_formation_deadline_days"], 35)
        self.assertEqual(numbers["14"]["minimum_proposal_period_months"], 1)
        self.assertEqual(numbers["14"]["overseas_territorial_commission_minimum_members"], 5)
        self.assertEqual(numbers["14"]["overseas_territorial_commission_maximum_members"], 9)
        self.assertEqual(numbers["15"]["large_polling_station_exception_registered_voter_threshold"], 3000)
        self.assertEqual(numbers["16"]["minimum_age_for_advisory_commission_member_years"], 18)
        self.assertEqual(numbers["17"]["national_broadcast_minutes_per_week"], 15)
        self.assertEqual(numbers["17"]["weekly_print_space_fraction_denominator"], 100)

    def test_source_hash_transport_and_secondary_edition_are_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["sha256"], "5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"], "d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(self.data["latest_consolidation_context"]["edition_date_reported"], "2024-08-08")
        self.assertFalse(self.data["latest_consolidation_context"]["affects_this_batch"])

    def test_every_active_node_has_a_lean_declaration_and_repealed_nodes_have_none(self):
        lean = (ROOT / "RFElectionLaw/PresidentialElection/Articles11_20.lean").read_text(encoding="utf-8")
        for article, unit in self.rows:
            rule_name = exporter.declaration(article, unit)
            if unit["status"] == "active":
                self.assertIn(f"def {rule_name} : Norm", lean, unit["provision_id"])
            else:
                self.assertNotIn(f"def {rule_name} : Norm", lean, unit["provision_id"])

    def test_quotes_are_prefixes_and_no_technical_part_numbers_are_invented(self):
        for article, unit in self.rows:
            self.assertEqual(unit["quote"], unit["what"][:160], unit["provision_id"])
            self.assertFalse(unit["technical_id"], unit["provision_id"])

    def test_exports_are_reproducible_from_source_and_metadata(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (
                "data/presidential_articles11_20_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
            ):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            (root / "RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root / "results").mkdir()
            summary = exporter.export(root)
            self.assertEqual(summary["rule_count"], 79)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles11_20.lean",
                "results/presidential-articles11-20-rules.jsonl",
                "results/presidential-articles11-20-rules.csv",
                "results/presidential-articles11-20-summary.json",
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)
            with (root / "results/presidential-articles11-20-rules.csv").open(encoding="utf-8-sig", newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))), 84)

    def test_combined_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/presidential-articles11-20-summary.json").read_text(encoding="utf-8"))
        self.assertEqual(
            (summary["article_count"], summary["structural_provision_count"],
             summary["active_provision_count"], summary["repealed_provision_count"]),
            (10, 84, 79, 5),
        )
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
