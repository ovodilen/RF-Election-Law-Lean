import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles51_60_rules import parse_source, render_outputs


class TverCodeArticles51To60Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/tver_code_articles51_60_metadata.json").read_text(encoding="utf-8"))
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

    def test_all_ten_article_headings_are_extracted(self):
        self.assertEqual([a["article_label"] for a in self.data["articles"]], [str(n) for n in range(51, 61)])

    def test_wholly_repealed_articles_are_preserved_without_invented_paragraphs(self):
        for label in ("55", "59"):
            article = next(a for a in self.data["articles"] if a["article_label"] == label)
            self.assertEqual(article["source_block_count"], 0)
            self.assertEqual(len(article["provisions"]), 1)
            p = article["provisions"][0]
            self.assertEqual(p["provision_kind"], "article_status")
            self.assertEqual(p["status"], "repealed")
            self.assertEqual(p["source_block"], 0)
            self.assertIn("Утратила силу", p["text"])

    def test_combined_repealed_subitem_ranges_are_not_misclassified_as_active(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "54")
        ranges = [p for p in article["provisions"] if p["provision_kind"] == "subitem_range"]
        self.assertEqual(
            {(p["number"], p["status"], tuple(p["covered_numbers"])) for p in ranges},
            {("б-в", "repealed", ("б", "в")), ("д-е", "repealed", ("д", "е"))},
        )

    def test_unavailable_and_unnumbered_repeal_references_are_separate(self):
        refs = [r for a in self.data["articles"] for r in a["status_references"]]
        self.assertEqual(len(refs), 5)
        ids = {r["target_id"] for r in refs}
        self.assertIn("article-53/paragraph-2/unnumbered-unspecified-3", ids)
        self.assertIn("article-54/paragraph-6/unnumbered-unspecified-33", ids)
        self.assertIn("article-54/paragraph-10/unnumbered-unspecified-55", ids)
        self.assertIn("article-54/paragraph-10/unnumbered-9", ids)
        self.assertIn("article-54/paragraph-10/unnumbered-10", ids)

    def test_complete_source_block_inventory_and_counts(self):
        self.assertEqual(self.data["counts"], {
            "article_count": 10, "source_block_count": 246, "provision_count": 231,
            "active": 213, "repealed": 14, "excluded": 4, "article_status_count": 2,
            "editorial_note_count": 15, "status_reference_count": 5, "structural_heading_count": 2,
        })
        for article in self.data["articles"]:
            assigned = (
                [p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                + [n["source_block"] for n in article["article_editorial_notes"]]
                + [h["source_block"] for h in article["structural_headings"]]
            )
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))

    def test_statuses_parent_links_and_typed_active_norms(self):
        provisions = [p for a in self.data["articles"] for p in a["provisions"]]
        self.assertEqual(len([p for p in provisions if p["status"] != "active"]), 18)
        for article in self.data["articles"]:
            ids = {p["provision_id"] for p in article["provisions"]}
            for p in article["provisions"]:
                if p["parent_id"] is not None:
                    self.assertIn(p["parent_id"], ids)
                if p["status"] == "active":
                    self.assertTrue(p.get("norm_kind"))
                    self.assertTrue(p.get("who"))
                else:
                    self.assertNotIn("norm_kind", p)

    def test_structural_headings_and_2026_law_34_locator(self):
        headings = [h for a in self.data["articles"] for h in a["structural_headings"]]
        self.assertEqual(len(headings), 2)
        refs = self.data["official_amendment_references"]
        self.assertEqual(len(refs), 1)
        self.assertEqual(refs[0]["publication_number"], "6900202606160002")
        self.assertFalse(refs[0]["official_binary_archived"])
        self.assertIn("34-ЗО", refs[0]["citation"])

    def test_generated_outputs_are_reproducible(self):
        for relative, expected in render_outputs(parse_source()).items():
            self.assertEqual((ROOT / relative).read_text(encoding="utf-8"), expected, relative)


if __name__ == "__main__":
    unittest.main()
