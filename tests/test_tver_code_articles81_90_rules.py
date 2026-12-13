import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from export_tver_code_articles81_90_rules import ARTICLE_LABELS, parse_source, render


class TverCodeArticles81To90Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = parse_source()
        cls.metadata = json.loads((ROOT / "data/tver_code_articles81_90_metadata.json").read_text(encoding="utf-8"))

    def test_source_hash_and_provenance(self):
        raw = (ROOT / self.data["source"]["path"]).read_bytes()
        self.assertEqual(hashlib.sha256(raw).hexdigest(), self.data["source"]["source_sha256"])
        self.assertEqual(self.data["source"]["transport_security"], "unencrypted_http")
        self.assertEqual(self.data["source"]["coverage_effect"], "none; coverage remains locator_recorded")

    def test_real_article_labels_only(self):
        self.assertEqual(ARTICLE_LABELS, ["82", "83", "84", "85", "86", "87", "87-1", "87-2"])
        self.assertEqual([a["article_label"] for a in self.data["articles"]], ARTICLE_LABELS)
        self.assertEqual(self.data["scope"]["labels_without_article_heading"], ["81", "88", "89", "90"])
        self.assertEqual(self.data["scope"]["explicitly_excluded_range"], "88–97")

    def test_repealed_articles_and_excluded_range(self):
        articles = {a["article_label"]: a for a in self.data["articles"]}
        for label in ["82", "87", "87-2"]:
            p = articles[label]["provisions"]
            self.assertEqual(len(p), 1)
            self.assertEqual(p[0]["provision_kind"], "article_status")
            self.assertEqual(p[0]["status"], "repealed")
            self.assertNotIn("norm_kind", p[0])
        self.assertEqual(articles["87-2"]["status_references"][0]["status"], "excluded")
        self.assertEqual(articles["87-2"]["status_references"][0]["target_id"], "articles-88-97")

    def test_every_source_block_has_one_owner_and_parent_links_resolve(self):
        for article in self.data["articles"]:
            assigned = (
                [p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                + [n["source_block"] for n in article["article_editorial_notes"]]
                + [r["source_block"] for r in article["status_references"]]
                + [h["source_block"] for h in article["structural_headings"]]
            )
            self.assertEqual(sorted(assigned), list(range(1, article["source_block_count"] + 1)))
            ids = {p["provision_id"] for p in article["provisions"]}
            self.assertEqual(len(ids), len(article["provisions"]))
            for p in article["provisions"]:
                if p["parent_id"] is not None:
                    self.assertIn(p["parent_id"], ids)

    def test_article_87_1_tie_break_and_vacancy_procedure(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "87-1")
        children = [p for p in article["provisions"] if p["parent_id"] == "article-87-1/paragraph-2"]
        self.assertEqual([p["number"] for p in children], ["1", "2", "3"])
        self.assertIn("по порядку размещения в зарегистрированном списке кандидатов", children[2]["text"])
        vacancy = next(p for p in article["provisions"] if p["provision_id"] == "article-87-1/paragraph-4-2")
        self.assertIn("14 дней", vacancy["text"])
        self.assertTrue(any("семи рабочих дней" in p["text"] for p in article["provisions"]))
        self.assertTrue(any("пятидневный срок" in p["text"] for p in article["provisions"]))

    def test_amendment_registry_contains_relevant_and_out_of_scope_changes(self):
        refs = {r["citation"]: r for r in self.data["official_amendment_references"]}
        law2021 = refs["Закон Тверской области от 05.04.2021 № 15-ЗО"]
        self.assertIn("article-87-1/paragraph-2/subitem-3", law2021["affected_provisions"])
        law2022 = refs["Закон Тверской области от 12.05.2022 № 20-ЗО"]
        self.assertIn("article-87-2/article-status", law2022["affected_provisions"])
        self.assertEqual(refs["Закон Тверской области от 20.02.2026 № 1-ЗО"]["affected_articles_outside_package"], ["22"])
        for citation in [
            "Закон Тверской области от 29.05.2026 № 30-ЗО",
            "Закон Тверской области от 16.06.2026 № 34-ЗО",
            "Закон Тверской области от 09.11.2026 № 58-ЗО",
        ]:
            self.assertEqual(refs[citation]["affected_articles_in_this_package"], [])

    def test_inventory_counts_and_coverage_stage(self):
        self.assertEqual(self.data["counts"], {
            "article_count": 8, "source_block_count": 40, "provision_count": 36,
            "active": 33, "repealed": 3, "excluded": 0, "article_status_count": 3,
            "editorial_note_count": 6, "status_reference_count": 1, "structural_heading_count": 0,
        })
        self.assertEqual(self.data["source"]["coverage_effect"], "none; coverage remains locator_recorded")

    def test_generated_outputs_are_reproducible(self):
        for path, content in render(self.data).items():
            self.assertEqual((ROOT / path).read_text(encoding="utf-8"), content, path)


if __name__ == "__main__":
    unittest.main()
