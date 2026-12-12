from __future__ import annotations

import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles31_40_rules as exporter


class FKZ5Articles31To40Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]["units"]]

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]["units"]) for article in exporter.ARTICLES}
        self.assertEqual(actual, self.data["metadata"]["expected_article_counts"])
        self.assertEqual(sum(actual.values()), 118)
        self.assertEqual(sum(unit["status"] == "active" for _, unit in self.rows), 118)
        self.assertEqual(sum(unit["status"] == "repealed" for _, unit in self.rows), 0)

    def test_article31_unnumbered_chapeau_has_21_child_powers(self):
        units = self.data["articles"]["31"]["units"]
        self.assertEqual(units[0]["node_type"], "article_body")
        self.assertIsNone(units[0]["part"])
        self.assertEqual(units[0]["provision_id"], "article-31/body")
        children = units[1:]
        self.assertEqual(len(children), 21)
        self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, 22)])
        self.assertTrue(all(u["parent_provision_id"] == "article-31/body" for u in children))
        self.assertTrue(children[-1]["what"].startswith("21)"))

    def test_article32_and_33_nested_commission_powers(self):
        for article, expected in (("32", 16), ("33", 14)):
            units = self.data["articles"][article]["units"]
            children = [u for u in units if u["node_type"] == "list_item"]
            self.assertEqual(len(children), expected, article)
            self.assertTrue(all(u["parent_provision_id"] == f"article-{article}/paragraph-1" for u in children))
            self.assertEqual([u["part"] for u in children], [str(n) for n in range(1, expected + 1)])
            self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], ["1", "2"])

    def test_article34_and_35_keep_five_numbered_paragraphs_each(self):
        for article in ("34", "35"):
            units = self.data["articles"][article]["units"]
            self.assertEqual([u["part"] for u in units], ["1", "2", "3", "4", "5"])
            self.assertTrue(all(u["node_type"] == "paragraph" for u in units))

    def test_article36_rights_and_prohibitions_are_distinct_lists(self):
        units = self.data["articles"]["36"]["units"]
        rights = [u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == "article-36/paragraph-6"]
        bans = [u for u in units if u["node_type"] == "list_item" and u["parent_provision_id"] == "article-36/paragraph-7"]
        self.assertEqual([u["part"] for u in rights], [str(n) for n in range(1, 12)])
        self.assertEqual([u["part"] for u in bans], [str(n) for n in range(1, 9)])
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], ["1", "2", "3", "4", "5", "6", "7"])

    def test_article37_has_eleven_paragraphs(self):
        units = self.data["articles"]["37"]["units"]
        self.assertEqual([u["part"] for u in units], [str(n) for n in range(1, 12)])
        self.assertTrue(all(u["node_type"] == "paragraph" for u in units))

    def test_article38_five_media_rights_are_nested(self):
        units = self.data["articles"]["38"]["units"]
        children = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in children], ["1", "2", "3", "4", "5"])
        self.assertTrue(all(u["parent_provision_id"] == "article-38/paragraph-1" for u in children))
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], ["1", "2"])

    def test_article39_is_unmarked_article_body_not_part_one(self):
        units = self.data["articles"]["39"]["units"]
        self.assertEqual(len(units), 1)
        self.assertEqual(units[0]["node_type"], "article_body")
        self.assertIsNone(units[0]["part"])
        self.assertEqual(units[0]["numbering_origin"], "source_unmarked")

    def test_article40_has_seven_numbered_paragraphs(self):
        units = self.data["articles"]["40"]["units"]
        self.assertEqual([u["part"] for u in units], [str(n) for n in range(1, 8)])
        self.assertTrue(all(u["node_type"] == "paragraph" for u in units))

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
                              summary["active_provision_count"], summary["repealed_provision_count"]), (10, 118, 118, 0))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles31_40.lean",
                "results/fkz5-articles31-40-rules.jsonl",
                "results/fkz5-articles31-40-rules.csv",
                "results/fkz5-articles31-40-summary.json"
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_act_level_coverage_is_not_advanced(self):
        summary = exporter.export(ROOT)
        self.assertEqual(summary["structural_provision_count"], 118)
        self.assertEqual(summary["active_provision_count"], 118)
        self.assertEqual(summary["repealed_provision_count"], 0)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
