from __future__ import annotations

import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from tools import export_fz20_gas_vybory_articles21_25_rules as exporter  # noqa: E402


class GASVyboryArticles21To25Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.units = {article: cls.data["articles"][article] for article in exporter.ARTICLES}

    def test_exact_article_inventory_and_totals(self):
        self.assertEqual(
            {article: len(rows) for article, rows in self.units.items()},
            {"21": 13, "22": 2, "23": 15, "24": 3, "25": 5},
        )
        rows = [row for article in exporter.ARTICLES for row in self.units[article]]
        self.assertEqual(len(rows), 38)
        self.assertEqual(sum(row["status"] == "active" for row in rows), 38)
        self.assertEqual(sum(row["status"] == "repealed" for row in rows), 0)

    def test_article_21_ten_security_measures_remain_children_of_paragraph_2(self):
        rows = self.units["21"]
        parent_id = "article-21/paragraph-2"
        parent = next(row for row in rows if row["provision_id"] == parent_id)
        self.assertEqual(parent["node_type"], "paragraph")
        children = [row for row in rows if row["parent_provision_id"] == parent_id]
        self.assertEqual([row["item"] for row in children], [str(i) for i in range(1, 11)])
        self.assertEqual(len(children), 10)

    def test_article_23_nine_control_powers_remain_children_of_paragraph_3(self):
        rows = self.units["23"]
        parent_id = "article-23/paragraph-3"
        parent = next(row for row in rows if row["provision_id"] == parent_id)
        self.assertEqual(parent["what"], "3. Группа контроля имеет право:")
        children = [row for row in rows if row["parent_provision_id"] == parent_id]
        self.assertEqual([row["item"] for row in children], [str(i) for i in range(1, 10)])
        self.assertTrue(all(row["rule_kind"] == "right" for row in children))

    def test_article_25_inserted_paragraph_3_1_is_preserved(self):
        rows = self.units["25"]
        inserted = next(row for row in rows if row["provision_id"] == "article-25/paragraph-3.1")
        self.assertEqual(inserted["part"], "3.1")
        self.assertEqual(inserted["node_type"], "paragraph")
        self.assertIsNone(inserted["parent_provision_id"])
        self.assertTrue(inserted["what"].startswith("3 1. Расходы на содержание системных администраторов"))
        self.assertIn("Дополнение пунктом", inserted["what"])

    def test_article_24_has_three_separate_liability_and_review_paragraphs(self):
        rows = self.units["24"]
        self.assertEqual([row["part"] for row in rows], ["1", "2", "3"])
        self.assertEqual(rows[0]["rule_kind"], "responsibility")
        self.assertEqual(rows[1]["rule_kind"], "responsibility")
        self.assertEqual(rows[2]["rule_kind"], "right")

    def test_chapter_seven_heading_is_editorial_not_a_provision(self):
        notes = self.data["article_editorial_notes"]["24"]
        self.assertEqual(notes, ['ГЛАВА VII. ФИНАНСИРОВАНИЕ ГАС "ВЫБОРЫ"'])
        texts = [row["what"] for article in exporter.ARTICLES for row in self.units[article]]
        self.assertFalse(any(value.startswith("ГЛАВА ") for value in texts))
        self.assertFalse(any(value.startswith("Президент Российской Федерации") for value in texts))

    def test_all_list_nodes_have_existing_parents(self):
        ids = {row["provision_id"] for article in exporter.ARTICLES for row in self.units[article]}
        for article in exporter.ARTICLES:
            for row in self.units[article]:
                if row["node_type"] == "list_item":
                    self.assertIn(row["parent_provision_id"], ids)

    def test_source_provenance_and_current_edition_are_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["reported_provenance"], "origin_not_embedded_in_upload")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["sha256"], "6d563687741e91c20e6939e61da8a48bcc4c619348eddc2d22f2c498bec17405")
        self.assertEqual(self.data["current_text_cross_check"]["edition_date_reported"], "2025-05-23")
        self.assertEqual(self.data["current_text_cross_check"]["status"], "secondary_reference_cross_check_only")

    def test_lean_and_exports_are_reproducible(self):
        lean_path = ROOT / "RFElectionLaw/FZ20GASVybory/Articles21_25.lean"
        self.assertEqual(lean_path.read_text(encoding="utf-8"), exporter.render_lean(self.data))
        with tempfile.TemporaryDirectory() as directory:
            temp = Path(directory)
            for relative in (
                self.data["source"]["source_path"],
                self.data["source"]["manifest_path"],
                exporter.META,
            ):
                target = temp / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(ROOT / relative, target)
            exporter.export(temp)
            generated = (
                "RFElectionLaw/FZ20GASVybory/Articles21_25.lean",
                "results/fz20-gas-vybory-articles21-25-rules.jsonl",
                "results/fz20-gas-vybory-articles21-25-rules.csv",
                "results/fz20-gas-vybory-articles21-25-summary.json",
            )
            first = {relative: (temp / relative).read_bytes() for relative in generated}
            exporter.export(temp)
            for relative in generated:
                self.assertEqual(first[relative], (temp / relative).read_bytes(), relative)
            self.assertEqual(first[generated[0]], lean_path.read_bytes())

    def test_user_supplied_copy_does_not_promote_act_level_coverage(self):
        coverage = json.loads((ROOT / "data/coverage.json").read_text(encoding="utf-8"))
        record = next(item for item in coverage["acts"] if item["act_id"] == "fz-20-2003-gas-vybory")
        self.assertEqual(record["stage"], "locator_recorded")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])
        self.assertIsNone(record["lean_module"])


if __name__ == "__main__":
    unittest.main()
