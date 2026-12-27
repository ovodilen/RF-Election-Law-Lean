from __future__ import annotations
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_articles1_10_1_rules as exporter

EXPECTED = {"1": 6, "2": 70, "3": 7, "4": 19, "5": 2, "6": 1, "7": 1, "8": 3, "9": 1, "10": 10, "10¹": 17}


class Articles1To10_1Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.article_metadata(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_inventory_and_statuses(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count)
        self.assertEqual((len(self.rows), sum(u["status"] == "active" for _, u in self.rows),
                          sum(u["status"] == "repealed" for _, u in self.rows)), (137, 133, 4))

    def test_source_archive_hash_and_transport_are_explicit(self):
        source = self.data["source"]
        self.assertEqual(source["source_path"], "sources/user-provided/2026-12-11/fz-67-2002.mht")
        self.assertEqual(source["sha256"], "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba")
        self.assertEqual(source["html_payload_sha256"], "eef2c087b38d34a2c924053ebb91f17d010d88a24145c5881cd1a8376b5197f6")
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertFalse(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])

    def test_article2_keeps_69_definitions_and_four_repealed_items(self):
        units = self.data["articles"]["2"]
        self.assertEqual(units[0]["provision_id"], "article-2/chapeau")
        self.assertEqual(sum(u["node_type"] == "list_item" for u in units), 69)
        self.assertEqual([u["provision_id"] for u in units if u["status"] == "repealed"],
                         ["article-2/item-29", "article-2/item-44", "article-2/item-45", "article-2/item-50"])
        numbers = {u["part"] for u in units if u["part"]}
        self.assertTrue({"12¹", "35¹", "35²", "41¹", "52¹", "62¹"}.issubset(numbers))
        item16 = next(u for u in units if u["part"] == "16")
        self.assertIn("военный билет", item16["what"])
        self.assertIn("справка установленной формы", item16["what"])
        self.assertIn("утратил силу", item16["what"].lower())

    def test_article4_inserted_paragraphs_are_separate(self):
        self.assertEqual([u["part"] for u in self.data["articles"]["4"]],
                         ["1", "2", "3", "3¹", "3²", "3³", "3⁴", "3⁵", "3⁶", "4", "4¹", "5", "6", "7", "8", "9", "10", "11", "12"])

    def test_articles_without_numbered_parts_use_body_nodes(self):
        for article in ("6", "7", "9"):
            self.assertEqual(len(self.data["articles"][article]), 1)
            self.assertEqual(self.data["articles"][article][0]["provision_id"], f"article-{article}/body")
            self.assertIsNone(self.data["articles"][article][0]["part"])

    def test_article10_and_article10_1_keep_inserted_parts(self):
        self.assertEqual([u["part"] for u in self.data["articles"]["10"]],
                         ["1", "2", "3", "4", "5", "5¹", "6", "7", "8", "9"])
        self.assertEqual([u["part"] for u in self.data["articles"]["10¹"]],
                         ["1", "2", "3", "4", "5", "5¹", "5²", "6", "6¹", "7", "8", "9", "10", "10¹", "10²", "11", "12"])
        self.assertIn("1) на территории муниципального образования", self.data["articles"]["10¹"][1]["what"])
        self.assertIn("3) на территории Российской Федерации", self.data["articles"]["10¹"][1]["what"])

    def test_numeric_models_are_literal(self):
        self.assertIn("110", exporter.PROOFS["10"][-2])
        self.assertIn("105", exporter.PROOFS["10¹"][-1])
        self.assertIn("18", exporter.PROOFS["4"][-1])

    def test_quotes_store_complete_provisions_and_no_technical_ids_are_inserted(self):
        for article, unit in self.rows:
            self.assertEqual(unit["quote"], unit["what"], unit["provision_id"])
            self.assertFalse(unit["technical_id"], unit["provision_id"])

    def test_secondary_edition_check_does_not_claim_official_authentication(self):
        for check in self.data["current_text_cross_checks"].values():
            self.assertEqual(check["status"], "secondary_edition_level_reference_only")
        self.assertEqual(self.data["source"]["edition_date_reported"], "2026-07-26")
        self.assertEqual(self.data["source"]["latest_amendment_listed"], "Федеральный закон от 26.07.2026 № 261-ФЗ")


if __name__ == "__main__":
    unittest.main()
