from __future__ import annotations

import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from tools import export_fz20_gas_vybory_articles1_10_rules as exporter  # noqa: E402


class GASVyboryArticles1To10Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.units = {article: cls.data["articles"][article] for article in exporter.ARTICLES}

    def test_exact_article_inventory_and_totals(self):
        self.assertEqual(
            {article: len(rows) for article, rows in self.units.items()},
            {"1": 1, "2": 16, "3": 1, "4": 12, "5": 2, "6": 15, "7": 10, "8": 7, "9": 11, "10": 5},
        )
        rows = [row for article in exporter.ARTICLES for row in self.units[article]]
        self.assertEqual(len(rows), 80)
        self.assertEqual(sum(row["status"] == "active" for row in rows), 79)
        self.assertEqual(sum(row["status"] == "repealed" for row in rows), 1)

    def test_unnumbered_bodies_do_not_create_statutory_parts(self):
        for article in ("1", "3"):
            self.assertEqual(self.units[article][0]["provision_id"], f"article-{article}/body")
            self.assertEqual(self.units[article][0]["node_type"], "body")
            self.assertIsNone(self.units[article][0]["part"])
        self.assertEqual(self.units["4"][0]["provision_id"], "article-4/body")

    def test_article_2_definitions_and_repealed_subitem(self):
        rows = self.units["2"]
        self.assertEqual(rows[0]["provision_id"], "article-2/paragraph-1")
        children = [row for row in rows if row["parent_provision_id"] == "article-2/paragraph-1"]
        self.assertEqual([row["item"] for row in children], [str(i) for i in range(1, 15)])
        repealed = next(row for row in children if row["item"] == "13")
        self.assertEqual(repealed["status"], "repealed")
        self.assertEqual(repealed["rule_kind"], "repeal")
        self.assertEqual(repealed["what"], "13) (Подпункт утратил силу - Федеральный закон от 12.03.2014 № 33-ФЗ)")
        self.assertEqual(rows[-1]["provision_id"], "article-2/paragraph-2")

    def test_article_4_principles_are_children_of_unumbered_intro(self):
        rows = self.units["4"]
        self.assertEqual(rows[0]["node_type"], "body")
        self.assertEqual(rows[0]["what"], "Использование, эксплуатация и развитие ГАС \"Выборы\" осуществляются на основе следующих принципов:")
        items = [row for row in rows if row["node_type"] == "list_item"]
        self.assertEqual([row["item"] for row in items], [str(i) for i in range(1, 12)])
        self.assertTrue(all(row["parent_provision_id"] == "article-4/body" for row in items))
        self.assertNotIn("ГЛАВА II. СТАТУС ГАС", [row["what"] for row in rows])

    def test_inserted_decimal_paragraphs_and_subparagraphs_are_preserved(self):
        ids = {row["provision_id"] for article in exporter.ARTICLES for row in self.units[article]}
        self.assertIn("article-6/paragraph-2.1", ids)
        self.assertIn("article-8/paragraph-2/item-2.1", ids)
        self.assertIn("article-9/paragraph-2/item-6.1", ids)

    def test_list_items_have_existing_parents(self):
        ids = {row["provision_id"] for article in exporter.ARTICLES for row in self.units[article]}
        for article in exporter.ARTICLES:
            for row in self.units[article]:
                if row["node_type"] == "list_item":
                    self.assertIn(row["parent_provision_id"], ids)

    def test_editorial_heading_note_is_not_a_legal_provision(self):
        note = self.data["article_editorial_notes"]["7"][0]
        self.assertTrue(note.startswith("(Наименование в редакции"))
        self.assertNotIn(note, [row["what"] for row in self.units["7"]])

    def test_source_provenance_is_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["reported_provenance"], "origin_not_embedded_in_upload")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["sha256"], "6d563687741e91c20e6939e61da8a48bcc4c619348eddc2d22f2c498bec17405")
        self.assertEqual(self.data["current_text_cross_check"]["edition_date_reported"], "2025-05-23")

    def test_lean_and_exports_are_reproducible(self):
        lean_path = ROOT / "RFElectionLaw/FZ20GASVybory/Articles1_10.lean"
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
                "RFElectionLaw/FZ20GASVybory/Articles1_10.lean",
                "results/fz20-gas-vybory-articles1-10-rules.jsonl",
                "results/fz20-gas-vybory-articles1-10-rules.csv",
                "results/fz20-gas-vybory-articles1-10-summary.json",
            )
            first = {relative: (temp / relative).read_bytes() for relative in generated}
            exporter.export(temp)
            for relative in generated:
                self.assertEqual(first[relative], (temp / relative).read_bytes(), relative)
            self.assertEqual(first[generated[0]], lean_path.read_bytes())

    def test_coverage_is_not_promoted_by_a_user_supplied_copy(self):
        coverage = json.loads((ROOT / "data/coverage.json").read_text(encoding="utf-8"))
        record = next(item for item in coverage["acts"] if item["act_id"] == "fz-20-2003-gas-vybory")
        self.assertEqual(record["stage"], "locator_recorded")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])
        self.assertIsNone(record["lean_module"])


if __name__ == "__main__":
    unittest.main()
