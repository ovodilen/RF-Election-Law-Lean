import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles41_50_rules import parse_source, render_outputs


class TverCodeArticles41To50Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/tver_code_articles41_50_metadata.json").read_text(encoding="utf-8"))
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
        self.assertEqual([a["article_label"] for a in self.data["articles"]], [str(n) for n in range(41, 51)])
        self.assertEqual(
            next(a["article_title"] for a in self.data["articles"] if a["article_label"] == "44"),
            "Организации телерадиовещания и периодические печатные издания, используемые для информационного обеспечения выборов",
        )
        self.assertIn("посредством агитационных публичных мероприятий",
                      next(a["article_title"] for a in self.data["articles"] if a["article_label"] == "50"))

    def test_preformatted_article_headings_are_not_lost(self):
        parsed = parse_source()
        self.assertEqual([a["article_label"] for a in parsed["articles"]], [str(n) for n in range(41, 51)])
        self.assertEqual(parsed["counts"]["article_count"], 10)

    def test_complete_source_block_inventory_and_counts(self):
        self.assertEqual(self.data["counts"], {
            "article_count": 10, "source_block_count": 159, "provision_count": 149,
            "active": 146, "repealed": 2, "excluded": 1, "editorial_note_count": 10,
            "status_reference_count": 0, "structural_heading_count": 0,
        })
        for article in self.data["articles"]:
            assigned = (
                [p["source_block"] for p in article["provisions"]]
                + [n["source_block"] for n in article["article_editorial_notes"]]
                + [h["source_block"] for h in article["structural_headings"]]
            )
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))

    def test_statuses_parent_links_and_typed_active_norms(self):
        provisions = [p for a in self.data["articles"] for p in a["provisions"]]
        nonactive = [p for p in provisions if p["status"] != "active"]
        self.assertEqual(len(nonactive), 3)
        self.assertEqual(sum(p["status"] == "repealed" for p in nonactive), 2)
        self.assertEqual(sum(p["status"] == "excluded" for p in nonactive), 1)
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

    def test_editorial_notes_are_separate_from_norms(self):
        notes = [n for a in self.data["articles"] for n in a["article_editorial_notes"]]
        self.assertEqual(len(notes), 10)
        self.assertTrue(all(n["text"].startswith("(") for n in notes))
        self.assertEqual(sum(len(a["status_references"]) for a in self.data["articles"]), 0)

    def test_generated_outputs_are_reproducible(self):
        for relative, expected in render_outputs(parse_source()).items():
            self.assertEqual((ROOT / relative).read_text(encoding="utf-8"), expected, relative)


if __name__ == "__main__":
    unittest.main()
