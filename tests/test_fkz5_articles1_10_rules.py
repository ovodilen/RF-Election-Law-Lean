from __future__ import annotations

import json
import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles1_10_rules as exporter


class FKZ5Articles1To10Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES for unit in cls.data["articles"][article]]

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]) for article in exporter.ARTICLES}
        self.assertEqual(actual, exporter.EXPECTED_COUNTS)
        self.assertEqual(sum(actual.values()), 62)
        self.assertEqual(sum(unit["status"] == "active" for _, unit in self.rows), 58)
        self.assertEqual(sum(unit["status"] == "repealed" for _, unit in self.rows), 4)

    def test_article_1_remains_an_unnumbered_article_body(self):
        unit = self.data["articles"]["1"][0]
        self.assertEqual(unit["provision_id"], "article-1/body")
        self.assertIsNone(unit["part"])
        self.assertEqual(unit["node_type"], "article_body")
        self.assertEqual(unit["numbering_origin"], "source_unmarked")

    def test_article_4_definitions_remain_children_of_paragraph_2(self):
        units = self.data["articles"]["4"]
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], ["1", "2"])
        items = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in items], [str(n) for n in range(1, 13)])
        self.assertTrue(all(u["parent_provision_id"] == "article-4/paragraph-2" for u in items))
        self.assertTrue(all(u["status"] == "active" for u in items))

    def test_article_6_prohibited_question_list_and_repeals_are_preserved(self):
        units = self.data["articles"]["6"]
        self.assertEqual([u["part"] for u in units if u["node_type"] == "paragraph"], [str(n) for n in range(1, 12)])
        items = [u for u in units if u["node_type"] == "list_item"]
        self.assertEqual([u["part"] for u in items], [str(n) for n in range(1, 11)])
        self.assertTrue(all(u["parent_provision_id"] == "article-6/paragraph-5" for u in items))
        repealed = {u["provision_id"] for u in units if u["status"] == "repealed"}
        self.assertEqual(repealed, exporter.EXPECTED_REPEALED)
        self.assertIn("Часть утратила силу", next(u["what"] for u in units if u["provision_id"] == "article-6/paragraph-6"))

    def test_no_repealed_provision_has_an_active_norm(self):
        for article, unit in self.rows:
            rule = exporter.make_rule(article, unit, self.data)
            if unit["status"] == "repealed":
                self.assertEqual(rule["status"], "repealed_provision_retained_for_history")
                self.assertEqual(rule["lean"]["declarations"], [])
            else:
                self.assertEqual(rule["status"], "provisional_formalization")
                self.assertEqual(len(rule["lean"]["declarations"]), 1)

    def test_numeric_models_are_literal(self):
        self.assertEqual(self.data["numeric_models"], exporter.NUMERIC_MODELS)
        self.assertEqual(exporter.NUMERIC_MODELS["5"]["minimum_age_for_participation_years"], 18)
        self.assertEqual(exporter.NUMERIC_MODELS["7"]["military_or_emergency_rule_wait_after_cancellation_months"], 3)
        self.assertEqual(exporter.NUMERIC_MODELS["7"]["repeat_referendum_wait_on_same_meaning_or_content_years"], 2)

    def test_source_provenance_is_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["sha256"], "0b934387caf7fab0a8a77d43ed654340d76c3d09b0d7b8267ae685fb841eb87f")
        self.assertEqual(source["html_payload_sha256"], "4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["reported_provenance"], "origin_not_embedded_in_upload")

    def test_secondary_cross_check_is_never_labeled_official(self):
        for article in exporter.ARTICLES:
            cross = self.data["current_text_cross_checks"][article]
            self.assertEqual(cross["provider"], "ConsultantPlus")
            self.assertEqual(cross["status"], "secondary_reference_cross_check_only")
            self.assertEqual(cross["edition_date_reported"], "2021-12-30")
            self.assertEqual(cross["checked_on"], "2026-12-12")

    def test_all_lean_and_machine_exports_exist(self):
        exporter.export(ROOT)
        lean = ROOT / "RFElectionLaw/FKZ5Referendum/Articles1_10.lean"
        self.assertTrue(lean.exists())
        lean_text = lean.read_text(encoding="utf-8")
        for article, unit in self.rows:
            decl = exporter.declaration(article, unit)
            if unit["status"] == "repealed":
                self.assertNotIn(f"def {decl} : Norm", lean_text)
            else:
                self.assertIn(f"def {decl} : Norm", lean_text)
        for name in ("fkz5-articles1-10-rules.jsonl", "fkz5-articles1-10-rules.csv", "fkz5-articles1-10-summary.json"):
            self.assertTrue((ROOT / "results" / name).exists())

    def test_export_is_reproducible(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (exporter.META, exporter.SOURCE, exporter.MANIFEST, "tools/parse_official_export.py"):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, target)
            summary = exporter.export(root)
            self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                              summary["active_provision_count"], summary["repealed_provision_count"]), (10, 62, 58, 4))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles1_10.lean",
                "results/fkz5-articles1-10-rules.jsonl",
                "results/fkz5-articles1-10-rules.csv",
                "results/fkz5-articles1-10-summary.json"
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_act_level_coverage_is_not_advanced(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/fkz5-articles1-10-summary.json").read_text(encoding="utf-8"))
        self.assertEqual(summary["structural_provision_count"], 62)
        self.assertEqual(summary["active_provision_count"], 58)
        self.assertEqual(summary["repealed_provision_count"], 4)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
