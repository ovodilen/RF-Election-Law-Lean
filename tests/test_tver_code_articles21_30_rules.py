import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles21_30_rules import parse_source, render_outputs


class TverCodeArticles21To30Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/tver_code_articles21_30_metadata.json").read_text(encoding="utf-8"))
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

    def test_complete_article_labels_and_counts(self):
        expected = ["21", "22", "23", "24", "24-1", "25", "26", "27", "28", "28-1", "29", "30"]
        self.assertEqual([a["article_label"] for a in self.data["articles"]], expected)
        self.assertEqual(self.data["counts"], {
            "article_count": 12, "source_block_count": 402, "provision_count": 338,
            "active": 323, "repealed": 9, "excluded": 6,
            "editorial_note_count": 19, "status_reference_count": 7,
            "structural_heading_count": 1, "structured_list_count": 1,
            "structured_list_entry_count": 43, "active_structured_list_entries": 42,
            "repealed_structured_list_entries": 1, "excluded_structured_list_entries": 0,
        })

    def test_every_source_block_has_exactly_one_classification(self):
        for article in self.data["articles"]:
            assigned = (
                [p["source_block"] for p in article["provisions"]]
                + [n["source_block"] for n in article["article_editorial_notes"]]
                + [h["source_block"] for h in article["structural_headings"]]
                + [block for item in article["structured_lists"] for block in
                   [item["source_block"], *[e["source_block"] for e in item["entries"]]]]
            )
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))

    def test_inserted_articles_and_numbering(self):
        by_label = {a["article_label"]: a for a in self.data["articles"]}
        self.assertEqual(by_label["24-1"]["article_title"], "Порядок рассмотрения избирательными комиссиями обращений")
        self.assertEqual(by_label["28-1"]["article_title"], "Гарантии реализации пассивного избирательного права граждан, не являющихся членами политических партий")
        labels23 = {p["number"] for p in by_label["23"]["provisions"] if p["number"] is not None}
        self.assertTrue({"1-1", "1-1-1", "1-2"}.issubset(labels23))
        labels30 = {p["number"] for p in by_label["30"]["provisions"] if p["number"] is not None}
        self.assertTrue({"1-1", "1-2", "14-1", "19", "20"}.issubset(labels30))
        self.assertTrue({"2", "3", "5", "6", "7", "8", "11"}.isdisjoint(labels30))

    def test_nonactive_statuses_include_lettered_subitems(self):
        actual = {
            (p["provision_id"], p["status"])
            for a in self.data["articles"] for p in a["provisions"] if p["status"] != "active"
        }
        self.assertEqual(actual, {
            ("article-21/paragraph-7/subitem-е", "excluded"),
            ("article-21/paragraph-7/subitem-н", "excluded"),
            ("article-23/paragraph-7/subitem-ж", "repealed"),
            ("article-23/paragraph-7/subitem-м", "excluded"),
            ("article-24/paragraph-4", "repealed"),
            ("article-24/paragraph-4-1", "repealed"),
            ("article-24/paragraph-5", "repealed"),
            ("article-25/paragraph-25", "repealed"),
            ("article-26/paragraph-11/subitem-а", "repealed"),
            ("article-26/paragraph-13", "repealed"),
            ("article-27/paragraph-7", "repealed"),
            ("article-30/paragraph-4", "excluded"),
            ("article-30/paragraph-16", "excluded"),
            ("article-30/paragraph-17/subitem-е", "repealed"),
            ("article-30/paragraph-18", "excluded"),
        })

    def test_article22_commission_list_is_structured_data(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "22")
        self.assertEqual(len(article["structured_lists"]), 1)
        entries = article["structured_lists"][0]["entries"]
        self.assertEqual(len(entries), 43)
        self.assertEqual([e["number"] for e in entries], [str(n) for n in range(1, 44)])
        self.assertEqual([(e["number"], e["status"]) for e in entries if e["status"] != "active"], [("36", "repealed")])
        self.assertNotIn("article-22/item-36", [p["provision_id"] for p in article["provisions"]])

    def test_article30_repeal_references_do_not_synthesize_text(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "30")
        refs = article["status_references"]
        self.assertEqual(len(refs), 7)
        self.assertEqual(
            {(r["target_id"], r["status"]) for r in refs},
            {
                ("article-30/paragraph-1-2/unnumbered-шестой", "repealed"),
                ("article-30/paragraph-2", "repealed"),
                ("article-30/paragraph-3", "repealed"),
                ("article-30/paragraph-5", "repealed"),
                ("article-30/paragraph-6", "repealed"),
                ("article-30/paragraph-7", "repealed"),
                ("article-30/paragraph-8", "repealed"),
            },
        )
        ids = {p["provision_id"] for p in article["provisions"]}
        self.assertTrue({"article-30/paragraph-2", "article-30/paragraph-3", "article-30/paragraph-5"}.isdisjoint(ids))

    def test_parent_links_and_norm_annotations(self):
        for article in self.data["articles"]:
            provisions = article["provisions"]
            ids = [p["provision_id"] for p in provisions]
            self.assertEqual(len(ids), len(set(ids)))
            id_set = set(ids)
            for p in provisions:
                self.assertTrue(p["text"])
                if p["parent_id"] is not None:
                    self.assertIn(p["parent_id"], id_set)
                if p["status"] == "active":
                    self.assertTrue(p.get("norm_kind"))
                    self.assertTrue(p.get("who"))
                else:
                    self.assertNotIn("norm_kind", p)

    def test_prior_articles11_20_source_preserved(self):
        previous = json.loads((ROOT / "data/tver_code_articles11_20_metadata.json").read_text(encoding="utf-8"))
        parsed = parse_source()
        self.assertEqual(previous["source"]["source_sha256"], parsed["source"]["source_sha256"])

    def test_all_generated_outputs_are_reproducible(self):
        for relative_path, expected in render_outputs(parse_source()).items():
            actual = (ROOT / relative_path).read_text(encoding="utf-8")
            self.assertEqual(actual, expected, relative_path)


if __name__ == "__main__":
    unittest.main()
