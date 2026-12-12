from __future__ import annotations

import json
import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles21_30_rules as exporter


class FKZ5Articles21To30Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]["units"]]

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]["units"]) for article in exporter.ARTICLES}
        self.assertEqual(actual, self.data["metadata"]["expected_article_counts"])
        self.assertEqual(sum(actual.values()), 80)
        self.assertEqual(sum(unit["status"] == "active" for _, unit in self.rows), 80)
        self.assertEqual(sum(unit["status"] == "repealed" for _, unit in self.rows), 0)

    def test_unnumbered_article_bodies_are_not_fabricated_as_part_one(self):
        for article in ("21", "29"):
            units = self.data["articles"][article]["units"]
            self.assertEqual(len(units), 1)
            self.assertEqual(units[0]["node_type"], "article_body")
            self.assertIsNone(units[0]["part"])
            self.assertEqual(units[0]["numbering_origin"], "source_unmarked")

    def test_article23_inserted_part_number_is_preserved(self):
        parts = [u["part"] for u in self.data["articles"]["23"]["units"] if u["node_type"] == "paragraph"]
        self.assertEqual(parts, ["1", "1¹", "2", "3", "4", "5", "6"])

    def test_article24_commission_list_is_nested(self):
        units = self.data["articles"]["24"]["units"]
        children = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in children], ["1", "2", "3", "4"])
        self.assertTrue(all(u["parent_provision_id"] == "article-24/paragraph-2" for u in children))

    def test_article26_nested_lists_are_preserved(self):
        units = self.data["articles"]["26"]["units"]
        expected = {"1": 3, "6": 2}
        for parent, count in expected.items():
            children = [u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == f"article-26/paragraph-{parent}"]
            self.assertEqual(len(children), count, parent)
            self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, count + 1)])

    def test_article28_twelve_commission_decisions_are_nested(self):
        children = [u for u in self.data["articles"]["28"]["units"] if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, 13)])
        self.assertTrue(all(u["parent_provision_id"] == "article-28/paragraph-2" for u in children))

    def test_article30_twenty_cec_powers_are_nested_under_body_chapeau(self):
        units = self.data["articles"]["30"]["units"]
        self.assertEqual(units[0]["provision_id"], "article-30/body")
        self.assertEqual(units[0]["node_type"], "article_body")
        children = units[1:]
        self.assertEqual(len(children), 20)
        self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, 21)])
        self.assertTrue(all(u["node_type"] == "list_item" for u in children))
        self.assertTrue(all(u["parent_provision_id"] == "article-30/body" for u in children))
        self.assertIn("20) осуществляет иные полномочия", children[-1]["what"])

    def test_all_text_is_taken_from_the_archived_source(self):
        for article, unit in self.rows:
            self.assertTrue(unit["what"].strip())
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
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (exporter.META, exporter.SOURCE, exporter.MANIFEST, "tools/parse_official_export.py"):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, target)
            summary = exporter.export(root)
            self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                              summary["active_provision_count"], summary["repealed_provision_count"]), (10, 80, 80, 0))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles21_30.lean",
                "results/fkz5-articles21-30-rules.jsonl",
                "results/fkz5-articles21-30-rules.csv",
                "results/fkz5-articles21-30-summary.json"
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_act_level_coverage_is_not_advanced(self):
        summary = exporter.export(ROOT)
        self.assertEqual(summary["structural_provision_count"], 80)
        self.assertEqual(summary["active_provision_count"], 80)
        self.assertEqual(summary["repealed_provision_count"], 0)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
