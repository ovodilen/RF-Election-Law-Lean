from __future__ import annotations

import json
import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles11_20_rules as exporter


class FKZ5Articles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]["units"]]

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]["units"]) for article in exporter.ARTICLES}
        self.assertEqual(actual, exporter.validate(ROOT)["metadata"]["expected_article_counts"])
        self.assertEqual(sum(actual.values()), 112)
        self.assertEqual(sum(unit["status"] == "active" for _, unit in self.rows), 112)
        self.assertEqual(sum(unit["status"] == "repealed" for _, unit in self.rows), 0)

    def test_article14_initiative_holders_are_nested_under_part_1(self):
        units = self.data["articles"]["14"]["units"]
        children = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in children], ["1", "2", "3"])
        self.assertTrue(all(u["parent_provision_id"] == "article-14/paragraph-1" for u in children))

    def test_article15_parts_and_all_nested_lists_are_preserved(self):
        units = self.data["articles"]["15"]["units"]
        paragraphs = [u for u in units if u["node_type"] == "paragraph"]
        self.assertEqual([u["part"] for u in paragraphs], [str(n) for n in range(1, 28)])
        expected = {"7": 3, "11": 4, "14": 2, "20": 2, "21": 5}
        for parent, count in expected.items():
            children = [u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == f"article-15/paragraph-{parent}"]
            self.assertEqual(len(children), count, parent)
            self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, count + 1)])

    def test_article16_signature_sheet_fields_are_nested(self):
        units = self.data["articles"]["16"]["units"]
        children = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in children], ["1", "2", "3"])
        self.assertTrue(all(u["parent_provision_id"] == "article-16/paragraph-1" for u in children))

    def test_article19_invalid_signature_grounds_are_nested_under_part_9(self):
        units = self.data["articles"]["19"]["units"]
        paragraphs = [u for u in units if u["node_type"] == "paragraph"]
        children = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in paragraphs], [str(n) for n in range(1, 17)])
        self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, 13)])
        self.assertTrue(all(u["parent_provision_id"] == "article-19/paragraph-9" for u in children))

    def test_all_text_is_taken_from_the_archived_source(self):
        for article, unit in self.rows:
            self.assertTrue(unit["what"].strip())
            self.assertEqual(unit["quote"], unit["what"][:160])
            self.assertEqual(unit["numbering_origin"], "statutory")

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
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (exporter.META, exporter.SOURCE, exporter.MANIFEST, "tools/parse_official_export.py"):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, target)
            summary = exporter.export(root)
            self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                              summary["active_provision_count"], summary["repealed_provision_count"]), (10, 112, 112, 0))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles11_20.lean",
                "results/fkz5-articles11-20-rules.jsonl",
                "results/fkz5-articles11-20-rules.csv",
                "results/fkz5-articles11-20-summary.json"
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_act_level_coverage_is_not_advanced(self):
        summary = exporter.export(ROOT)
        self.assertEqual(summary["structural_provision_count"], 112)
        self.assertEqual(summary["active_provision_count"], 112)
        self.assertEqual(summary["repealed_provision_count"], 0)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
