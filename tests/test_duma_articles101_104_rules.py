from __future__ import annotations
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_duma_articles101_104_rules as exporter

EXPECTED = {"101": 1, "102": 4, "103": 30, "104": 3}


class DumaArticles101To104Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_inventory_and_all_active_text_nodes(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count)
        self.assertEqual((len(self.rows), sum(u["status"] == "active" for _, u in self.rows),
                          sum(u["status"] == "repealed" for _, u in self.rows)), (38, 38, 0))

    def test_article101_is_unnumbered_body(self):
        unit = self.data["articles"]["101"][0]
        self.assertEqual((unit["provision_id"], unit["part"], unit["node_type"]),
                         ("article-101/body", None, "article_body"))
        self.assertIn("устанавливается федеральными законами", unit["what"])

    def test_article102_keeps_historical_parts_separate(self):
        units = self.data["articles"]["102"]
        self.assertEqual([u["part"] for u in units], ["1", "2", "3", "4"])
        self.assertIn("5 сентября 2015 года", units[1]["what"])
        self.assertIn("5 декабря 2015 года", units[1]["what"])
        self.assertIn("седьмого созыва", units[2]["what"])
        self.assertIn("тридцатый день", units[3]["what"])

    def test_article103_preserves_chapeau_and_all_29_repeal_targets(self):
        units = self.data["articles"]["103"]
        self.assertEqual(units[0]["provision_id"], "article-103/chapeau")
        self.assertEqual(units[0]["node_type"], "chapeau")
        self.assertEqual(units[0]["what"], "Признать утратившими силу:")
        self.assertEqual([u["part"] for u in units[1:]], [str(i) for i in range(1, 30)])
        self.assertTrue(all(u["node_type"] == "list_item" for u in units[1:]))
        self.assertIn("51-ФЗ", units[1]["what"])
        self.assertIn("396-ФЗ", units[-1]["what"])

    def test_article104_keeps_three_commencement_rules_and_excludes_signature(self):
        units = self.data["articles"]["104"]
        self.assertEqual([u["part"] for u in units], ["1", "2", "3"])
        self.assertIn("за исключением статьи 103", units[0]["what"])
        self.assertIn("со дня прекращения полномочий", units[1]["what"])
        self.assertIn("созывов, избираемых после", units[2]["what"])
        self.assertNotIn("В.Путин", " ".join(u["what"] for u in units))

    def test_source_pinning_and_archive_limitation(self):
        source = self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"], "9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"], "baa28df216fee02db3d4354144b52a96210e4494")
        self.assertFalse(source["official_raw_response_archived"])
        self.assertTrue(all(x["status"] == "secondary_reference_pointer_only"
                            for x in self.data["current_text_cross_checks"].values()))

    def test_quotes_store_complete_provisions_and_rule_families_are_specific(self):
        for article, unit in self.rows:
            self.assertEqual(unit["quote"], unit["what"], unit["provision_id"])
        self.assertEqual(exporter.FAMILY["103"], "repeal_of_previous_election_legislation")

    def test_historical_numeric_models_are_literal(self):
        self.assertIn("2015", exporter.PROOFS["102"][0])
        self.assertIn("30", exporter.PROOFS["102"][-1])


if __name__ == "__main__":
    unittest.main()
