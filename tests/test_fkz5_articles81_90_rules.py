from __future__ import annotations

import shutil
import tempfile
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import export_fkz5_articles81_90_rules as exporter


class FKZ5Articles81To90Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(article, unit) for article in exporter.ARTICLES
                    for unit in cls.data["articles"][article]["units"]]

    def children(self, article, parent_id):
        return [u for u in self.data["articles"][article]["units"]
                if u["node_type"] == "list_item" and u["parent_provision_id"] == parent_id]

    def paragraph_children(self, article, paragraph):
        return self.children(article, f"article-{article}/paragraph-{paragraph}")

    def test_exact_article_inventory(self):
        actual = {article: len(self.data["articles"][article]["units"])
                  for article in exporter.ARTICLES}
        expected = {"81":4,"82":6,"83":5,"84":7,"85":11,
                    "86":3,"87":1,"88":2,"89":10,"90":1}
        self.assertEqual(actual, expected)
        self.assertEqual(actual, self.data["metadata"]["expected_article_counts"])
        self.assertEqual(sum(actual.values()), 50)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 50)
        self.assertEqual(sum(u["status"] == "repealed" for _, u in self.rows), 0)

    def test_articles81_to84_keep_contiguous_numbered_paragraphs(self):
        expected = {"81":4,"82":6,"83":5,"84":7}
        for article, count in expected.items():
            units = self.data["articles"][article]["units"]
            self.assertEqual(len(units), count, article)
            self.assertTrue(all(u["node_type"] == "paragraph" for u in units), article)
            self.assertEqual([u["part"] for u in units],
                             [str(n) for n in range(1, count + 1)], article)

    def test_article85_preserves_three_decision_outcomes(self):
        units = self.data["articles"]["85"]["units"]
        self.assertEqual([u["part"] for u in self.paragraph_children("85", "5")],
                         ["1", "2", "3"])
        self.assertEqual(sum(u["node_type"] == "paragraph" for u in units), 8)
        self.assertEqual(len(units), 11)

    def test_article89_preserves_seven_termination_grounds(self):
        units = self.data["articles"]["89"]["units"]
        self.assertEqual([u["part"] for u in self.paragraph_children("89", "1")],
                         [str(n) for n in range(1, 8)])
        self.assertEqual(sum(u["node_type"] == "paragraph" for u in units), 3)
        self.assertEqual(len(units), 10)

    def test_articles87_and90_remain_unmarked_article_bodies(self):
        for article in ("87", "90"):
            units = self.data["articles"][article]["units"]
            self.assertEqual(len(units), 1, article)
            self.assertEqual(units[0]["node_type"], "article_body", article)
            self.assertIsNone(units[0]["part"], article)
            self.assertEqual(units[0]["provision_id"], f"article-{article}/body")

    def test_articles86_and88_preserve_numbered_paragraphs(self):
        for article, count in (("86", 3), ("88", 2)):
            units = self.data["articles"][article]["units"]
            self.assertEqual([u["part"] for u in units], [str(n) for n in range(1, count + 1)])
            self.assertTrue(all(u["node_type"] == "paragraph" for u in units))

    def test_every_list_node_has_an_existing_parent(self):
        for article in exporter.ARTICLES:
            units = self.data["articles"][article]["units"]
            by_id = {u["provision_id"]: u for u in units}
            self.assertEqual(len(by_id), len(units), article)
            for unit in units:
                parent = unit["parent_provision_id"]
                if parent is not None:
                    self.assertIn(parent, by_id, unit["provision_id"])
                    self.assertEqual(by_id[parent]["node_type"], "paragraph")

    def test_all_text_is_taken_from_the_archived_source(self):
        for article, unit in self.rows:
            self.assertTrue(unit["what"].strip(), article)
            self.assertEqual(unit["quote"], unit["what"][:160])
            self.assertEqual(unit["status"], "active")

    def test_source_provenance_is_not_overstated(self):
        source = self.data["metadata"]["source"]
        self.assertEqual(source["sha256"],
                         "0b934387caf7fab0a8a77d43ed654340d76c3d09b0d7b8267ae685fb841eb87f")
        self.assertEqual(source["html_payload_sha256"],
                         "4fea3176dab0d2e0cef64c5b8e74078e48780b60cd492b929802a9b24c71b59b")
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
            self.assertTrue(cross["url"].startswith(
                "https://www.consultant.ru/document/cons_doc_LAW_48221/"))

    def test_export_is_reproducible(self):
        exporter.export(ROOT)
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (exporter.META, exporter.SOURCE, exporter.MANIFEST,
                             "tools/parse_official_export.py"):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, target)
            summary = exporter.export(root)
            self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                              summary["active_provision_count"], summary["repealed_provision_count"]),
                             (10, 50, 50, 0))
            for relative in (
                "RFElectionLaw/FKZ5Referendum/Articles81_90.lean",
                "results/fkz5-articles81-90-rules.jsonl",
                "results/fkz5-articles81-90-rules.csv",
                "results/fkz5-articles81-90-summary.json"
            ):
                self.assertEqual((root / relative).read_bytes(),
                                 (ROOT / relative).read_bytes(), relative)

    def test_act_level_coverage_is_not_advanced(self):
        summary = exporter.export(ROOT)
        self.assertEqual(summary["structural_provision_count"], 50)
        self.assertEqual(summary["active_provision_count"], 50)
        self.assertEqual(summary["repealed_provision_count"], 0)
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
