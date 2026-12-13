import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles71_80_rules import ARTICLE_LABELS, ARTICLE_RE, number_parts, parse_source, render_outputs


class TverCodeArticles71To80Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/tver_code_articles71_80_metadata.json").read_text(encoding="utf-8"))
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

    def test_actual_headings_and_nonexistent_76_to_80_are_explicit(self):
        expected = ["71", "72", "73", "74", "75", "75-1", "75-2", "75-3", "75-4", "75-5", "75-6", "75-7", "75-8"]
        self.assertEqual(ARTICLE_LABELS, expected)
        self.assertEqual([a["article_label"] for a in self.data["articles"]], expected)
        self.assertEqual(self.data["scope"]["labels_not_present"], ["76", "77", "78", "79", "80"])
        self.assertEqual(ARTICLE_RE.match("Статья 75-8. Повторное голосование").group(1), "75-8")
        self.assertEqual(number_parts("2-1) если она собрана с нарушением"), ("2-1", ")", "если она собрана с нарушением"))
        self.assertIsNone(number_parts("501 избирателя"))

    def test_repealed_section_three_and_scope_boundaries_are_preserved(self):
        section = self.data["repealed_sections"][0]
        self.assertEqual(section["section_label"], "III")
        self.assertEqual(section["status"], "repealed")
        self.assertIn("Раздел III утратил силу", section["quote"])
        self.assertIn("21.06.2005", section["quote"])
        self.assertIn("91-ЗО", section["amending_act"])
        self.assertEqual([x["boundary_kind"] for x in self.data["boundary_headings"]],
                         ["part_heading", "repealed_section_heading", "current_section_heading", "next_section_boundary"])

    def test_article_boundaries_and_article_75_7_nested_numbered_subitems(self):
        a75 = next(a for a in self.data["articles"] if a["article_label"] == "75")
        self.assertEqual((a75["source_block_count"], len(a75["provisions"])), (1, 1))
        a758 = next(a for a in self.data["articles"] if a["article_label"] == "75-8")
        self.assertEqual((a758["source_block_count"], len(a758["article_editorial_notes"])), (12, 1))
        a757 = next(a for a in self.data["articles"] if a["article_label"] == "75-7")
        parent = next(p for p in a757["provisions"] if p["number"] == "6")
        child = next(p for p in a757["provisions"] if p["number"] == "2-1")
        self.assertEqual(parent["provision_id"], "article-75-7/paragraph-6")
        self.assertEqual(child["provision_id"], "article-75-7/paragraph-6/subitem-2-1")
        self.assertEqual(child["parent_id"], parent["provision_id"])
        self.assertEqual(child["provision_kind"], "subitem")

    def test_repeal_and_2025_amendment_phrases_are_retained(self):
        a75 = next(a for a in self.data["articles"] if a["article_label"] == "75-5")
        p3 = next(p for p in a75["provisions"] if p["number"] == "3")
        self.assertEqual(p3["status"], "repealed")
        self.assertIn("01.07.2025", p3["status_evidence"])
        a757 = next(a for a in self.data["articles"] if a["article_label"] == "75-7")
        p21 = next(p for p in a757["provisions"] if p["number"] == "2-1")
        self.assertIn("отсутствие нотариального засвидетельствования подлинности подписи", p21["text"])

    def test_source_blocks_and_inventory_counts(self):
        self.assertEqual(self.data["counts"], {
            "article_count": 13, "source_block_count": 145, "provision_count": 141,
            "active": 140, "repealed": 1, "excluded": 0, "article_status_count": 0,
            "editorial_note_count": 4, "status_reference_count": 0, "structural_heading_count": 0,
            "repealed_section_count": 1, "boundary_heading_count": 4,
        })
        provisions = [p for a in self.data["articles"] for p in a["provisions"]]
        self.assertEqual((sum(p["status"] == "active" for p in provisions),
                          sum(p["status"] == "repealed" for p in provisions)), (140, 1))
        for article in self.data["articles"]:
            assigned = ([p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                        + [n["source_block"] for n in article["article_editorial_notes"]]
                        + [h["source_block"] for h in article["structural_headings"]])
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))
            ids = {p["provision_id"] for p in article["provisions"]}
            self.assertEqual(len(ids), len(article["provisions"]))
            for p in article["provisions"]:
                if p["parent_id"] is not None:
                    self.assertIn(p["parent_id"], ids)
                if p["status"] == "active":
                    self.assertTrue(p.get("norm_kind"))
                    self.assertTrue(p.get("who"))
                else:
                    self.assertNotIn("norm_kind", p)

    def test_amendment_registry_is_explicit(self):
        refs = {r["publication_number"]: r for r in self.data["official_amendment_references"]}
        self.assertEqual(refs["6900202507020003"]["affected_articles_in_this_package"], ["75-4", "75-5", "75-6", "75-7"])
        self.assertEqual(refs["6900202606160002"]["affected_articles_in_this_package"], [])
        self.assertEqual(refs["6900202611100014"]["affected_articles"], [32, 34, 36])
        self.assertEqual(refs["6900202611100014"]["affected_articles_in_this_package"], [])
        checks = {x["provision_id"]: x for x in self.data["recent_amendment_checks"]}
        self.assertEqual(checks["article-75-7/paragraph-6/subitem-2-1"]["required_phrase"],
                         "отсутствие нотариального засвидетельствования подлинности подписи")

    def test_generated_artifacts_are_reproducible(self):
        for relative, expected in render_outputs(parse_source()).items():
            self.assertEqual((ROOT / relative).read_text(encoding="utf-8"), expected, relative)


if __name__ == "__main__":
    unittest.main()
