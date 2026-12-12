from __future__ import annotations
import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles21_30_rules as exporter

EXPECTED = {"21":20,"22":13,"23":47,"24":11,"25":9,"26":16,"27":14,"28":4,"29":2,"30":1}


class PresidentialArticles21To30Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_nodes(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 137)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 129)
        repealed = {u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}
        self.assertEqual(repealed, {
            "article-21/paragraph-1/item-10",
            "article-22/paragraph-1/item-6",
            "article-22/paragraph-2",
            "article-23/paragraph-14/item-1",
            "article-23/paragraph-14/item-5",
            "article-27/paragraph-5",
            "article-27/paragraph-6¹",
            "article-30/body",
        })

    def test_nested_lists_preserve_parent_ids(self):
        for article, parent, count in (
            ("21","1",18),("22","1",11),("23","12",10),
            ("23","13",8),("23","14",5),("25","3",3),
        ):
            children = [u for u in self.data["articles"][article]
                        if u["node_type"] == "list_item" and
                        u["parent_provision_id"] == f"article-{article}/paragraph-{parent}"]
            self.assertEqual(len(children), count, (article,parent))
            self.assertEqual([u["part"] for u in children], [str(i) for i in range(1,count+1)])

    def test_superscripted_inserted_paragraphs_are_preserved(self):
        expected = {
            "23":["1","1¹","1²","2","3","4","5","6","7","8","9","10","11","11¹","12","13","14","14¹","14²","14³","15","16","17","18"],
            "26":["1","2","3","4","5","5¹","5²","6","7","8","9","10","11","12","13","14"],
            "27":["1","2","3","4","4¹","5","6","6¹","7","8","9","10","11","12"],
        }
        for article, numbers in expected.items():
            self.assertEqual([u["part"] for u in self.data["articles"][article] if u["node_type"]=="paragraph"], numbers)

    def test_article30_whole_article_repeal_is_not_dropped(self):
        unit = self.data["articles"]["30"][0]
        self.assertEqual(unit["provision_id"], "article-30/body")
        self.assertEqual(unit["status"], "repealed")
        self.assertIn("Статья утратила силу", unit["what"])

    def test_editorial_and_heading_notes_are_separate(self):
        self.assertTrue(any("Статья в редакции" in n for n in self.data["article_editorial_notes"]["21"]))
        self.assertTrue(any("Наименование в редакции" in n for n in self.data["article_heading_notes"]["28"]))

    def test_numeric_models_are_literal(self):
        n = self.data["numeric_models"]
        self.assertEqual(n["23"]["media_contract_minimum_months_before_appointment_decision"], 2)
        self.assertEqual(n["25"]["special_polling_station_regular_deadline_days_before_vote"], 60)
        self.assertEqual(n["25"]["foreign_polling_station_regular_deadline_days_before_vote"], 50)
        self.assertEqual(n["25"]["polling_station_list_publication_deadline_days_before_vote"], 45)
        self.assertEqual(n["26"]["voter_list_compilation_deadline_days_before_vote"], 11)
        self.assertEqual(n["26"]["voter_list_delivery_deadline_days_before_vote"], 10)
        self.assertEqual(n["28"]["commission_initial_application_response_deadline_hours"], 24)
        self.assertEqual(n["28"]["election_day_application_response_deadline_hours"], 2)

    def test_source_hash_transport_and_secondary_edition_are_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["sha256"], "5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"], "d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(self.data["latest_consolidation_context"]["edition_date_reported"], "2024-08-08")
        self.assertFalse(self.data["latest_consolidation_context"]["affects_this_batch"])

    def test_all_active_units_have_lean_declarations(self):
        lean = (ROOT / "RFElectionLaw/PresidentialElection/Articles21_30.lean").read_text(encoding="utf-8")
        for article, unit in self.rows:
            name = exporter.declaration(article, unit)
            if unit["status"] == "active":
                self.assertIn(f"def {name} : Norm", lean, unit["provision_id"])
            else:
                self.assertNotIn(f"def {name} : Norm", lean, unit["provision_id"])

    def test_exports_are_reproducible(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (
                "data/presidential_articles21_30_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
            ):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            (root / "RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root / "results").mkdir()
            summary = exporter.export(root)
            self.assertEqual(summary["rule_count"], 129)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles21_30.lean",
                "results/presidential-articles21-30-rules.jsonl",
                "results/presidential-articles21-30-rules.csv",
                "results/presidential-articles21-30-summary.json",
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)
            with (root / "results/presidential-articles21-30-rules.csv").open(encoding="utf-8-sig", newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))), 137)

    def test_combined_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/presidential-articles21-30-summary.json").read_text(encoding="utf-8"))
        self.assertEqual(
            (summary["article_count"], summary["structural_provision_count"],
             summary["active_provision_count"], summary["repealed_provision_count"]),
            (10,137,129,8),
        )
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
