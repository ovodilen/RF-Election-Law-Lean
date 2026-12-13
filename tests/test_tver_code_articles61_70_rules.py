import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles61_70_rules import ARTICLE_RE, number_parts, parse_source, render_outputs


class TverCodeArticles61To70Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/tver_code_articles61_70_metadata.json").read_text(encoding="utf-8"))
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

    def test_article_headings_and_nonstandard_numbering_are_preserved(self):
        labels = ["61", "61-1", "61-2", "62", "63", "64", "65", "65-1", "65-2", "66", "67", "67-1", "68", "69", "70"]
        self.assertEqual([a["article_label"] for a in self.data["articles"]], labels)
        self.assertEqual(ARTICLE_RE.match("Статья 61-2 . (Утратила силу)").group(1), "61-2")
        self.assertEqual(number_parts("8-1 Решением соответствующей комиссии"), ("8-1", ".", "Решением соответствующей комиссии"))
        self.assertIsNone(number_parts("501 избирателя"))

    def test_article_62_paragraph_8_1_owns_its_lettered_subitems(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "62")
        paragraph = next(p for p in article["provisions"] if p["number"] == "8-1")
        self.assertEqual(paragraph["provision_kind"], "paragraph")
        self.assertEqual(paragraph["provision_id"], "article-62/paragraph-8-1")
        children = {p["provision_id"] for p in article["provisions"] if p["parent_id"] == paragraph["provision_id"]}
        self.assertEqual(children, {
            paragraph["provision_id"] + "/subitem-а",
            paragraph["provision_id"] + "/subitem-б",
            paragraph["provision_id"] + "/subitem-в",
            paragraph["provision_id"] + "/subitem-г",
        })

    def test_article_66_repeated_lettered_lists_have_distinct_parents(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "66")
        intros = [p for p in article["provisions"] if p["provision_kind"] == "sublist_intro"]
        self.assertEqual(len(intros), 2)
        child_sets = [
            {p["number"] for p in article["provisions"] if p["parent_id"] == intro["provision_id"]}
            for intro in intros
        ]
        self.assertEqual(child_sets, [{"а","б","в"},{"а","б","в"}])
        self.assertEqual(len({p["provision_id"] for p in article["provisions"]}), len(article["provisions"]))

    def test_wholly_repealed_article_and_repealed_paragraphs_are_preserved(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "61-2")
        self.assertEqual(article["source_block_count"], 0)
        self.assertEqual(len(article["provisions"]), 1)
        p = article["provisions"][0]
        self.assertEqual(p["provision_kind"], "article_status")
        self.assertEqual(p["status"], "repealed")
        self.assertEqual(p["source_block"], 0)
        self.assertIn("Утратила силу", p["text"])
        article_61_1 = next(a for a in self.data["articles"] if a["article_label"] == "61-1")
        self.assertEqual([p["number"] for p in article_61_1["provisions"] if p["status"] == "repealed"], ["14","16"])

    def test_all_source_blocks_are_assigned_exactly_once_and_counts_match(self):
        self.assertEqual(self.data["counts"], {
            "article_count": 15, "source_block_count": 282, "provision_count": 261,
            "active": 248, "repealed": 13, "excluded": 0, "article_status_count": 1,
            "editorial_note_count": 21, "status_reference_count": 17, "structural_heading_count": 1,
        })
        for article in self.data["articles"]:
            assigned = (
                [p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                + [n["source_block"] for n in article["article_editorial_notes"]]
                + [h["source_block"] for h in article["structural_headings"]]
            )
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))

    def test_parent_links_statuses_and_active_norm_annotations(self):
        provisions = [p for a in self.data["articles"] for p in a["provisions"]]
        self.assertEqual(len(provisions), 261)
        self.assertEqual(sum(p["status"] == "active" for p in provisions), 248)
        self.assertEqual(sum(p["status"] == "repealed" for p in provisions), 13)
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

    def test_2026_law_30_text_checks_and_law_58_scope_are_recorded(self):
        checks = self.data["recent_amendment_checks"]
        self.assertEqual(len(checks), 4)
        references = {r["publication_number"]: r for r in self.data["official_amendment_references"]}
        law30 = references["6900202606010010"]
        self.assertEqual(law30["affected_articles_in_this_package"], [61,63,64,65])
        self.assertFalse(law30["official_binary_archived"])
        law58 = references["6900202611100014"]
        self.assertEqual(law58["affected_articles"], [32,34,36])
        self.assertEqual(law58["affected_articles_in_this_package"], [])
        self.assertFalse(law58["official_binary_archived"])
        provisions = {p["provision_id"]:p for a in self.data["articles"] for p in a["provisions"]}
        for check in checks:
            self.assertIn(check["required_phrase"], provisions[check["provision_id"]]["text"])

    def test_generated_outputs_are_reproducible(self):
        for relative, expected in render_outputs(parse_source()).items():
            self.assertEqual((ROOT / relative).read_text(encoding="utf-8"), expected, relative)


if __name__ == "__main__":
    unittest.main()
