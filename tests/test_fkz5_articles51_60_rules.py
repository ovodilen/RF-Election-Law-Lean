from __future__ import annotations

import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles51_60_rules as exporter


class FKZ5Articles51To60Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]["units"]]

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]["units"]) for article in exporter.ARTICLES}
        self.assertEqual(actual, self.data["metadata"]["expected_article_counts"])
        self.assertEqual(sum(actual.values()), 86)
        self.assertEqual(sum(unit["status"] == "active" for _, unit in self.rows), 86)
        self.assertEqual(sum(unit["status"] == "repealed" for _, unit in self.rows), 0)

    def test_articles_51_53_and_55_58_keep_numbered_paragraphs(self):
        expected = {"51":10,"53":2,"55":6,"56":3,"57":2,"58":3}
        for article,count in expected.items():
            units=self.data["articles"][article]["units"]
            self.assertEqual(len(units),count,article)
            self.assertTrue(all(u["node_type"]=="paragraph" for u in units),article)
            self.assertEqual([u["part"] for u in units],[str(n) for n in range(1,count+1)],article)

    def test_article52_three_financial_report_lists_are_nested(self):
        units=self.data["articles"]["52"]["units"]
        expected={"2":3,"3":2,"9":5}
        for paragraph,count in expected.items():
            items=[u for u in units if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-52/paragraph-{paragraph}"]
            self.assertEqual(len(items),count,paragraph)
            self.assertEqual([u["part"] for u in items],[str(n) for n in range(1,count+1)],paragraph)
        self.assertEqual([u["part"] for u in units if u["node_type"]=="paragraph"],["1","2","3","4","5","6","7","8","9","10"])

    def test_article54_is_an_unmarked_article_body(self):
        units=self.data["articles"]["54"]["units"]
        self.assertEqual(len(units),1)
        self.assertEqual(units[0]["node_type"],"article_body")
        self.assertIsNone(units[0]["part"])
        self.assertEqual(units[0]["numbering_origin"],"source_unmarked")

    def test_article59_media_and_reporting_lists_have_separate_parents(self):
        units=self.data["articles"]["59"]["units"]
        p5=[u for u in units if u["node_type"]=="list_item" and u["parent_provision_id"]=="article-59/paragraph-5"]
        p10=[u for u in units if u["node_type"]=="list_item" and u["parent_provision_id"]=="article-59/paragraph-10"]
        self.assertEqual([u["part"] for u in p5],["1","2","3","4"])
        self.assertEqual([u["part"] for u in p10],["1","2"])
        self.assertEqual([u["part"] for u in units if u["node_type"]=="paragraph"],["1","2","3","4","5","6","7","8","9","10"])

    def test_article60_methods_prohibitions_and_consent_exceptions_are_separate(self):
        units=self.data["articles"]["60"]["units"]
        expected={"1":4,"5":7,"9":3}
        for paragraph,count in expected.items():
            items=[u for u in units if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-60/paragraph-{paragraph}"]
            self.assertEqual([u["part"] for u in items],[str(n) for n in range(1,count+1)],paragraph)
        self.assertEqual([u["part"] for u in units if u["node_type"]=="paragraph"],["1","2","3","4","5","6","7","8","9"])

    def test_all_text_is_taken_from_the_archived_source(self):
        for article,unit in self.rows:
            self.assertTrue(unit["what"].strip(),article)
            self.assertEqual(unit["quote"],unit["what"][:160])
            self.assertEqual(unit["status"],"active")

    def test_source_provenance_is_not_overstated(self):
        source=self.data["metadata"]["source"]
        self.assertEqual(source["sha256"],"0b934387caf7fab0a8a77d43ed654340d76c3d09b0d7b8267ae685fb841eb87f")
        self.assertEqual(source["html_payload_sha256"],"4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b")
        self.assertEqual(source["transport_security"],"unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["reported_provenance"],"origin_not_embedded_in_upload")

    def test_secondary_cross_check_is_never_labeled_official(self):
        for article in exporter.ARTICLES:
            cross=self.data["metadata"]["current_text_cross_checks"][article]
            self.assertEqual(cross["provider"],"ConsultantPlus")
            self.assertEqual(cross["status"],"secondary_reference_cross_check_only")
            self.assertEqual(cross["edition_date_reported"],"2021-12-30")
            self.assertEqual(cross["checked_on"],"2026-12-12")
            self.assertTrue(cross["url"].startswith("https://www.consultant.ru/document/cons_doc_LAW_48221/"))

    def test_export_is_reproducible(self):
        exporter.export(ROOT)
        with tempfile.TemporaryDirectory() as temp_dir:
            root=Path(temp_dir)
            for relative in (exporter.META,exporter.SOURCE,exporter.MANIFEST,"tools/parse_official_export.py"):
                target=root/relative
                target.parent.mkdir(parents=True,exist_ok=True)
                shutil.copyfile(ROOT/relative,target)
            summary=exporter.export(root)
            self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(10,86,86,0))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles51_60.lean",
                "results/fkz5-articles51-60-rules.jsonl",
                "results/fkz5-articles51-60-rules.csv",
                "results/fkz5-articles51-60-summary.json"
            ):
                self.assertEqual((root/relative).read_bytes(),(ROOT/relative).read_bytes(),relative)

    def test_act_level_coverage_is_not_advanced(self):
        summary=exporter.export(ROOT)
        self.assertEqual(summary["structural_provision_count"],86)
        self.assertEqual(summary["active_provision_count"],86)
        self.assertEqual(summary["repealed_provision_count"],0)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded",summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
