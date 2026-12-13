import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles1_10_rules import parse_source, render_outputs


class TverCodeArticles1To10Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(
            (ROOT / "data" / "tver_code_articles1_10_metadata.json").read_text(encoding="utf-8")
        )
        cls.source_path = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"

    def test_source_bytes_match_the_existing_manifest_and_metadata(self):
        raw = self.source_path.read_bytes()
        manifest = json.loads(
            (ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json").read_text(encoding="utf-8")
        )
        digest = hashlib.sha256(raw).hexdigest()
        self.assertEqual(len(raw), manifest["source_byte_length"])
        self.assertEqual(digest, manifest["source_sha256"])
        self.assertEqual(digest, self.data["source"]["source_sha256"])
        self.assertEqual(self.data["source"]["transport_security"], "unencrypted_http")
        self.assertEqual(self.data["source"]["server_authentication"], "not_authenticated_by_tls")

    def test_exact_article_range_and_structural_totals(self):
        self.assertEqual([a["article_number"] for a in self.data["articles"]], list(range(1, 11)))
        self.assertEqual(self.data["counts"], {
            "article_count": 10, "source_block_count": 118, "provision_count": 115,
            "active": 109, "repealed": 5, "excluded": 1, "editorial_note_count": 3,
        })

    def test_provision_ids_are_unique_and_parent_links_resolve(self):
        for article in self.data["articles"]:
            provisions = article["provisions"]
            ids = [p["provision_id"] for p in provisions]
            self.assertEqual(len(ids), len(set(ids)))
            provision_ids = set(ids)
            for provision in provisions:
                if provision["parent_id"] is not None:
                    self.assertIn(provision["parent_id"], provision_ids)
                self.assertTrue(provision["text"])
                if provision["status"] == "active":
                    self.assertTrue(provision["norm_kind"])
                    self.assertTrue(provision["who"])

    def test_inserted_numbers_and_gaps_are_preserved(self):
        article3 = self.data["articles"][2]
        labels3 = {p["number"] for p in article3["provisions"] if p["number"] is not None}
        self.assertTrue({"11-1", "25-1", "25-2", "25-3", "32-1", "32-2", "36-1", "36-2", "37-1", "46-1", "49-1"}.issubset(labels3))
        self.assertTrue({"30", "40", "41"}.isdisjoint(labels3))
        article5 = self.data["articles"][4]
        labels5 = {p["number"] for p in article5["provisions"] if p["number"] is not None}
        self.assertTrue({"3-1", "3-2", "3.3", "3.4", "3.5", "3.6", "4-1"}.issubset(labels5))
        letters = [p["number"] for p in article5["provisions"] if p["parent_id"] == "article-5/paragraph-3-2" and p["number"] is not None]
        self.assertEqual(letters, ["а", "а-1", "а-2", "в", "г"])

    def test_repealed_and_excluded_provisions_are_not_active_norms(self):
        all_provisions = [p for a in self.data["articles"] for p in a["provisions"]]
        states = {(p["provision_id"], p["status"]) for p in all_provisions if p["status"] != "active"}
        self.assertEqual(
            states,
            {
                ("article-3/item-15/block-4", "repealed"),
                ("article-3/item-39", "repealed"),
                ("article-3/item-43", "excluded"),
                ("article-3/item-45", "repealed"),
                ("article-5/paragraph-4/block-1", "repealed"),
                ("article-5/paragraph-5", "repealed"),
            },
        )

    def test_editorial_change_notes_are_not_misclassified_as_provisions(self):
        notes = [
            note for article in self.data["articles"] for provision in article["provisions"]
            for note in provision["editorial_notes"]
        ]
        self.assertEqual(len(notes), 3)
        self.assertTrue(any("36-1" in note for note in notes))
        self.assertTrue(any("3-2" in note for note in notes))
        self.assertTrue(any("3.6" in note for note in notes))

    def test_all_generated_outputs_are_reproducible(self):
        for relative_path, expected in render_outputs(parse_source()).items():
            actual = (ROOT / relative_path).read_text(encoding="utf-8")
            self.assertEqual(actual, expected, relative_path)


if __name__ == "__main__":
    unittest.main()
