import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles31_40_rules import parse_source, render_outputs


class TverCodeArticles31To40Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/tver_code_articles31_40_metadata.json").read_text(encoding="utf-8"))
        cls.source_path = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"

    def test_source_bytes_match_manifest_and_metadata(self):
        raw = self.source_path.read_bytes()
        manifest = json.loads((ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json").read_text(encoding="utf-8"))
        digest = hashlib.sha256(raw).hexdigest()
        self.assertEqual(len(raw), manifest["source_byte_length"])
        self.assertEqual(digest, manifest["source_sha256"])
        self.assertEqual(digest, self.data["source"]["source_sha256"])
        self.assertEqual(self.data["source"]["transport_security"], "unencrypted_http")
        self.assertEqual(self.data["source"]["server_authentication"], "not_authenticated_by_tls")
        self.assertEqual(self.data["source"]["coverage_effect"], "none; coverage remains locator_recorded")

    def test_complete_article_labels_and_counts(self):
        self.assertEqual([a["article_label"] for a in self.data["articles"]],
                         ["31","32","32-1","33","34","35","36","37","38","39","40"])
        self.assertEqual(self.data["counts"], {
            "article_count":11,"source_block_count":333,"provision_count":310,"active":304,
            "repealed":5,"excluded":1,"editorial_note_count":21,
            "status_reference_count":4,"structural_heading_count":2})

    def test_each_source_block_has_exactly_one_classification(self):
        for article in self.data["articles"]:
            assigned = ([p["source_block"] for p in article["provisions"]]
                        + [n["source_block"] for n in article["article_editorial_notes"]]
                        + [h["source_block"] for h in article["structural_headings"]])
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))

    def test_2026_law_58_zo_amendments_are_in_the_correct_articles(self):
        expected = {("32","7-1"):"не позднее чем через один день",
                    ("34","7"):"не позднее чем через пять дней",
                    ("36","1-1"):"не позднее чем за восемь дней"}
        for (label, number), phrase in expected.items():
            article = next(a for a in self.data["articles"] if a["article_label"] == label)
            p = next(p for p in article["provisions"] if p["number"] == number and p["provision_kind"] == "paragraph")
            self.assertEqual(p["status"], "active")
            self.assertIn(phrase, p["text"])
            self.assertIn("58-ЗО", p["text"])

    def test_inserted_article_32_1_and_non_decimal_reference_are_preserved(self):
        inserted = next(a for a in self.data["articles"] if a["article_label"] == "32-1")
        self.assertIn("Поддержка выдвижения", inserted["article_title"])
        p34 = next(p for p in next(a for a in self.data["articles"] if a["article_label"] == "34")["provisions"]
                   if p["provision_id"] == "article-34/paragraph-7")
        self.assertIn("14-2-1 статьи 35 Федерального закона", p34["text"])

    def test_statuses_and_parent_links(self):
        nonactive = {(p["provision_id"],p["status"]) for a in self.data["articles"] for p in a["provisions"] if p["status"] != "active"}
        self.assertEqual(len(nonactive), 6)
        for article in self.data["articles"]:
            ids = {p["provision_id"] for p in article["provisions"]}
            for p in article["provisions"]:
                if p["parent_id"] is not None: self.assertIn(p["parent_id"], ids)
                if p["status"] == "active":
                    self.assertTrue(p.get("norm_kind"))
                    self.assertTrue(p.get("who"))
                else: self.assertNotIn("norm_kind", p)

    def test_references_and_structural_headings_are_separate(self):
        refs = [r for a in self.data["articles"] for r in a["status_references"]]
        headings = [h for a in self.data["articles"] for h in a["structural_headings"]]
        self.assertEqual(len(refs), 4)
        self.assertEqual(len(headings), 2)
        self.assertTrue(all(r["quote"] for r in refs))
        self.assertTrue(all(h["text"].startswith("ГЛАВА") for h in headings))

    def test_generated_outputs_are_reproducible(self):
        for relative, expected in render_outputs(parse_source()).items():
            self.assertEqual((ROOT / relative).read_text(encoding="utf-8"), expected, relative)


if __name__ == "__main__":
    unittest.main()
