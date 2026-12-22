from __future__ import annotations

import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles41_50_rules as exporter


class FKZ5Articles41To50Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]["units"]]

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]["units"]) for article in exporter.ARTICLES}
        self.assertEqual(actual, self.data["metadata"]["expected_article_counts"])
        self.assertEqual(sum(actual.values()), 130)
        self.assertEqual(sum(unit["status"] == "active" for _, unit in self.rows), 130)
        self.assertEqual(sum(unit["status"] == "repealed" for _, unit in self.rows), 0)

    def test_articles_41_45_and_49_50_keep_numbered_paragraphs(self):
        expected = {"41":4,"42":17,"43":13,"44":5,"45":8,"49":6,"50":8}
        for article, count in expected.items():
            units = self.data["articles"][article]["units"]
            self.assertEqual(len(units), count, article)
            self.assertTrue(all(u["node_type"] == "paragraph" for u in units), article)
            self.assertEqual([u["part"] for u in units], [str(n) for n in range(1, count + 1)], article)

    def test_article46_seven_expense_categories_are_nested(self):
        units = self.data["articles"]["46"]["units"]
        items = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in items], [str(n) for n in range(1, 8)])
        self.assertTrue(all(u["parent_provision_id"] == "article-46/paragraph-2" for u in items))
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], [str(n) for n in range(1, 8)])

    def test_article47_seven_audit_service_powers_are_nested(self):
        units = self.data["articles"]["47"]["units"]
        items = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in items], [str(n) for n in range(1, 8)])
        self.assertTrue(all(u["parent_provision_id"] == "article-47/paragraph-5" for u in items))
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], ["1","2","3","4","5","6"])

    def test_article48_all_four_numeric_lists_and_inserted_numbers(self):
        units = self.data["articles"]["48"]["units"]
        paragraphs = [u["part"] for u in units if u["node_type"] == "paragraph"]
        self.assertEqual(paragraphs, ["1","2","3","4","5","6","7","8","9","9¹","10"])
        expected = {"2":3,"3":2,"5":3,"9":17}
        for parent, count in expected.items():
            items = [u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == f"article-48/paragraph-{parent}"]
            self.assertEqual(len(items), count, parent)
        self.assertEqual([u["part"] for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == "article-48/paragraph-9"], [str(n) for n in range(1,16)]+["15¹","16"])

    def test_article48_six_lettered_subitems_are_children_of_item_15_1(self):
        units = self.data["articles"]["48"]["units"]
        inserted = next(u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == "article-48/paragraph-9" and u["part"] == "15¹")
        children = [u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == inserted["provision_id"]]
        self.assertEqual([u["part"] for u in children], ["а","б","в","г","д","е"])
        self.assertIn("а) иностранных государств", children[0]["what"])
        self.assertIn("е) организаций", children[-1]["what"])
        sibling16 = next(u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == "article-48/paragraph-9" and u["part"] == "16")
        self.assertEqual(sibling16["parent_provision_id"], "article-48/paragraph-9")

    def test_nested_lettered_items_have_unique_lean_declarations_and_rule_ids(self):
        units = self.data["articles"]["48"]["units"]
        children = [u for u in units if u["node_type"] == "list_item" and "/item-15¹/" in u["provision_id"]]
        declarations = [exporter.declaration("48",u) for u in children]
        ids = [exporter.rule_id("48",u) for u in children]
        self.assertEqual(len(declarations),6)
        self.assertEqual(len(declarations),len(set(declarations)))
        self.assertEqual(len(ids),len(set(ids)))
        self.assertTrue(all("Subitem" in name for name in declarations))
        self.assertEqual(
            declarations[0],
            "fkz5Article48NormP9Item15_u00B9Subitem_u0430",
        )
        self.assertTrue(all(name.isascii() for name in declarations))

    def test_source_text_for_48_subparagraph_15_1_is_not_flattened_into_its_parent(self):
        units = self.data["articles"]["48"]["units"]
        parent9 = next(u for u in units if u["node_type"] == "paragraph" and u["part"] == "9")
        item151 = next(u for u in units if u["node_type"] == "list_item" and u["part"] == "15¹")
        self.assertNotIn("а) иностранных государств", parent9["what"])
        self.assertTrue(item151["what"].endswith(":"))
        self.assertTrue(item151["what"].startswith("15¹)"))

    def test_all_text_is_taken_from_the_archived_source(self):
        for article, unit in self.rows:
            self.assertTrue(unit["what"].strip(), article)
            self.assertEqual(unit["quote"], unit["what"][:160])
            self.assertEqual(unit["status"], "active")

    def test_source_provenance_is_not_overstated(self):
        source = self.data["metadata"]["source"]
        self.assertEqual(source["sha256"], "0b934387caf7fab0a8a77d43ed654340d76c3d09b0d7b8267ae685fb841eb87f")
        self.assertEqual(source["html_payload_sha256"], "4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["reported_provenance"], "origin_not_embedded_in_upload")

    def test_secondary_cross_check_is_never_labeled_official(self):
        for article in exporter.ARTICLES:
            cross = self.data["metadata"]["current_text_cross_checks"][article]
            self.assertEqual(cross["provider"], "ConsultantPlus")
            self.assertEqual(cross["status"], "secondary_reference_cross_check_only")
            self.assertEqual(cross["edition_date_reported"], "2021-12-30")
            self.assertEqual(cross["checked_on"], "2026-12-12")
            self.assertTrue(cross["url"].startswith("https://www.consultant.ru/document/cons_doc_LAW_48221/"))

    def test_export_is_reproducible(self):
        exporter.export(ROOT)
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (exporter.META, exporter.SOURCE, exporter.MANIFEST, "tools/parse_official_export.py"):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, target)
            summary = exporter.export(root)
            self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                              summary["active_provision_count"], summary["repealed_provision_count"]), (10, 130, 130, 0))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles41_50.lean",
                "results/fkz5-articles41-50-rules.jsonl",
                "results/fkz5-articles41-50-rules.csv",
                "results/fkz5-articles41-50-summary.json"
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_act_level_coverage_is_not_advanced(self):
        summary = exporter.export(ROOT)
        self.assertEqual(summary["structural_provision_count"], 130)
        self.assertEqual(summary["active_provision_count"], 130)
        self.assertEqual(summary["repealed_provision_count"], 0)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
