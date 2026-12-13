import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles11_20_rules import parse_source, render_outputs


class TverCodeArticles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(
            (ROOT / "data" / "tver_code_articles11_20_metadata.json").read_text(encoding="utf-8")
        )
        cls.source_path = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"

    def test_source_bytes_match_manifest_and_metadata(self):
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

    def test_article_labels_and_totals_include_inserted_articles(self):
        expected = ["11", "11-1", "11-2", *[str(number) for number in range(12, 21)]]
        self.assertEqual([a["article_label"] for a in self.data["articles"]], expected)
        self.assertEqual(self.data["counts"], {
            "article_count": 12, "source_block_count": 180, "provision_count": 171,
            "active": 165, "repealed": 5, "excluded": 1, "editorial_note_count": 8,
        })
        self.assertEqual([a["article_number"] for a in self.data["articles"][:3]], [11, 11, 11])

    def test_inserted_articles_and_structural_headings_are_preserved(self):
        a11_1, a11_2 = self.data["articles"][1:3]
        self.assertEqual(a11_1["article_label"], "11-1")
        self.assertEqual(a11_1["article_title"], "Порядок исчисления сроков")
        self.assertEqual(a11_2["article_label"], "11-2")
        self.assertTrue(a11_2["article_title"].startswith("Проведение выборов при введении режима"))
        self.assertEqual(len(a11_2["provisions"]), 2)
        self.assertEqual(len(a11_2["structural_headings"]), 2)
        self.assertTrue(any("Статья 10-1 дополнена" in n for p in a11_2["provisions"] for n in p["editorial_notes"]))

    def test_unique_ids_parent_links_and_norm_annotations(self):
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
                    self.assertTrue(provision.get("norm_kind"))
                    self.assertTrue(provision.get("who"))

    def test_repealed_and_excluded_provisions(self):
        all_provisions = [p for a in self.data["articles"] for p in a["provisions"]]
        states = {(p["provision_id"], p["status"]) for p in all_provisions if p["status"] != "active"}
        self.assertEqual(states, {
            ("article-13/paragraph-3-1", "repealed"),
            ("article-13/paragraph-9-2", "excluded"),
            ("article-17/paragraph-1/block-2", "repealed"),
            ("article-17/paragraph-7", "repealed"),
            ("article-18/paragraph-3-2", "repealed"),
            ("article-20/heading", "repealed"),
        })
        article20 = self.data["articles"][-1]
        self.assertEqual(article20["source_block_count"], 0)
        self.assertEqual(article20["provisions"][0]["provision_kind"], "article_status")
        self.assertTrue(article20["provisions"][0]["text"].startswith("Статья 20. (Утратила силу"))

    def test_editorial_notes_are_separate_from_norms(self):
        notes = [
            note for article in self.data["articles"] for provision in article["provisions"]
            for note in provision["editorial_notes"]
        ]
        self.assertEqual(len(notes), 8)
        self.assertTrue(any("Статья 11 в редакции" in note for note in notes))
        self.assertTrue(any("Статья 11-1 дополнена" in note for note in notes))
        self.assertTrue(any("Пункт 15 дополнен" in note for note in notes))
        self.assertTrue(any("Пункт 14-1 в редакции" in note for note in notes))

    def test_generated_outputs_are_reproducible(self):
        for relative_path, expected in render_outputs(parse_source()).items():
            actual = (ROOT / relative_path).read_text(encoding="utf-8")
            self.assertEqual(actual, expected, relative_path)


if __name__ == "__main__":
    unittest.main()
