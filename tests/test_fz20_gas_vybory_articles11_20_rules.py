from __future__ import annotations

import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from tools import export_fz20_gas_vybory_articles11_20_rules as exporter  # noqa: E402


class GASVyboryArticles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.units = {article: cls.data["articles"][article] for article in exporter.ARTICLES}

    def test_exact_article_inventory_and_totals(self):
        self.assertEqual(
            {article: len(rows) for article, rows in self.units.items()},
            {"11": 5, "12": 3, "13": 5, "14": 5, "15": 1, "16": 7, "17": 8, "18": 6, "19": 2, "20": 6},
        )
        rows = [row for article in exporter.ARTICLES for row in self.units[article]]
        self.assertEqual(len(rows), 48)
        self.assertEqual(sum(row["status"] == "active" for row in rows), 47)
        self.assertEqual(sum(row["status"] == "repealed" for row in rows), 1)

    def test_repealed_article_13_paragraph_3_is_isolated(self):
        rows = self.units["13"]
        self.assertEqual(
            [row["provision_id"] for row in rows],
            [f"article-13/paragraph-{n}" for n in range(1, 6)],
        )
        self.assertEqual(rows[2]["status"], "repealed")
        self.assertEqual(rows[2]["rule_kind"], "repeal")
        self.assertEqual(rows[2]["what"], "3. (Пункт утратил силу - Федеральный закон от 12.03.2014 № 33-ФЗ)")
        self.assertTrue(all(rows[i]["status"] == "active" for i in (0, 1, 3, 4)))
        self.assertEqual(rows[4]["rule_kind"], "power")

    def test_inserted_decimal_paragraphs_are_preserved(self):
        ids = {row["provision_id"] for article in exporter.ARTICLES for row in self.units[article]}
        self.assertIn("article-11/paragraph-2.1", ids)
        self.assertIn("article-17/paragraph-5.1", ids)

    def test_article_15_is_an_unnumbered_body(self):
        row = self.units["15"][0]
        self.assertEqual(row["provision_id"], "article-15/body")
        self.assertEqual(row["node_type"], "body")
        self.assertIsNone(row["part"])
        self.assertTrue(row["what"].startswith("Федеральные органы исполнительной власти"))

    def test_article_16_unmarked_intro_and_six_list_items(self):
        rows = self.units["16"]
        self.assertEqual(rows[0]["provision_id"], "article-16/body")
        self.assertEqual(rows[0]["node_type"], "body")
        children = [row for row in rows if row["parent_provision_id"] == "article-16/body"]
        self.assertEqual([row["item"] for row in children], [str(i) for i in range(1, 7)])
        self.assertEqual(len(children), 6)

    def test_article_18_access_categories_remain_children_of_paragraph_1(self):
        rows = self.units["18"]
        children = [row for row in rows if row["parent_provision_id"] == "article-18/paragraph-1"]
        self.assertEqual([row["item"] for row in children], ["1", "2", "3"])
        self.assertTrue(all(row["rule_kind"] == "right" for row in children))
        self.assertEqual(rows[-1]["provision_id"], "article-18/paragraph-3")
        self.assertEqual(rows[-1]["rule_kind"], "power")

    def test_article_20_paragraph_3_retains_three_conditions(self):
        rows = self.units["20"]
        parent = next(row for row in rows if row["provision_id"] == "article-20/paragraph-3")
        self.assertEqual(parent["node_type"], "paragraph")
        children = [row for row in rows if row["parent_provision_id"] == parent["provision_id"]]
        self.assertEqual([row["item"] for row in children], ["1", "2", "3"])
        self.assertTrue(children[0]["what"].startswith("1) обеспечение сохранности"))
        self.assertTrue(children[1]["what"].startswith("2) сохранение целостности"))
        self.assertTrue(children[2]["what"].startswith("3) поддержание комплексов"))

    def test_chapter_headings_are_editorial_not_provisions(self):
        notes = [
            note
            for values in self.data["article_editorial_notes"].values()
            for note in values
        ]
        self.assertEqual(len(notes), 4)
        self.assertTrue(all(note.startswith("ГЛАВА ") for note in notes))
        texts = [row["what"] for article in exporter.ARTICLES for row in self.units[article]]
        self.assertFalse(any(text.startswith("ГЛАВА ") for text in texts))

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

    def test_lean_and_exports_are_reproducible(self):
        lean_path = ROOT / "RFElectionLaw/FZ20GASVybory/Articles11_20.lean"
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
                "RFElectionLaw/FZ20GASVybory/Articles11_20.lean",
                "results/fz20-gas-vybory-articles11-20-rules.jsonl",
                "results/fz20-gas-vybory-articles11-20-rules.csv",
                "results/fz20-gas-vybory-articles11-20-summary.json",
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
