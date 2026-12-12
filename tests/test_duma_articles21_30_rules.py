from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_duma_articles21_30_rules as exporter

EXPECTED = {"21": 8, "22": 5, "23": 5, "24": 1, "25": 5,
            "26": 2, "27": 32, "28": 21, "29": 2, "30": 2}

class DumaArticles21To30Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.load_metadata(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_provision(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 83)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 82)
        repealed = {u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}
        self.assertEqual(repealed, {"article-27/item-7"})

    def test_27_and_28_powers_are_individually_structured(self):
        a27 = self.data["articles"]["27"]
        a28 = self.data["articles"]["28"]
        self.assertEqual(a27[0]["provision_id"], "article-27/chapeau")
        self.assertEqual([u["part"] for u in a27[1:]], [f"item-{i}" for i in range(1, 32)])
        self.assertEqual(a28[0]["provision_id"], "article-28/chapeau")
        self.assertEqual([u["part"] for u in a28[1:]], [f"item-{i}" for i in range(1, 21)])
        self.assertEqual(a27[7]["status"], "repealed")
        self.assertTrue(a27[7]["what"].startswith("7)"))

    def test_inserted_part_and_unnumbered_article(self):
        ids = {u["provision_id"] for _, u in self.rows}
        self.assertIn("article-23/paragraph-2.1", ids)
        self.assertIn("article-24/body", ids)
        self.assertIn("article-27/chapeau", ids)
        self.assertIn("article-28/chapeau", ids)

    def test_nested_repealed_article30_item_is_explicit(self):
        note = self.data["nested_provision_notes"]["30"][0]
        self.assertEqual(note["provision_id"], "article-30/paragraph-1/item-8")
        self.assertEqual(note["parent_provision_id"], "article-30/paragraph-1")
        text = next(u for u in self.data["articles"]["30"] if u["part"] == "1")["what"]
        self.assertIn("(Пункт утратил силу - Федеральный закон от 04.06.2018 № 150-ФЗ)", text)

    def test_editorial_and_source_notes_are_separate(self):
        self.assertIn("Особенности применения статьи 23", self.data["article_editorial_notes"]["23"])
        self.assertEqual("2026-05-02", self.data["latest_consolidation_context"]["federal_law_130_fz"]["published_on"])
        self.assertFalse(self.data["latest_consolidation_context"]["federal_law_130_fz"]["affects_this_batch"])
        self.assertFalse(self.data["latest_consolidation_context"]["federal_law_546_fz_2025"]["affects_text_of_this_batch"])

    def test_source_is_pinned_and_not_mislabeled(self):
        source = self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"], "9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"], "baa28df216fee02db3d4354144b52a96210e4494")
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(source["edition_as_of"], "2026-05-02")

    def test_current_secondary_cross_checks(self):
        for article in exporter.ARTICLES:
            check = self.data["current_text_cross_checks"][article]
            self.assertEqual(
                (check["provider"], check["status"], check["edition_date_reported"]),
                ("ConsultantPlus", "secondary_reference_cross_check_only", "2026-05-02"),
            )

    def test_lean_coverage_and_numeric_theorems(self):
        checks = {
            "21": "duma_article21_numeric_requirements",
            "22": "duma_article22_numeric_requirements",
            "23": "duma_article23_numeric_requirements",
            "25": "duma_article25_numeric_deadlines",
            "27": "duma_article27_power_inventory",
            "28": "duma_article28_power_inventory",
            "29": "duma_article29_commission_term_is_two_months",
        }
        for article in exporter.ARTICLES:
            lean = (ROOT / "RFElectionLaw" / "Duma" / f"Article{article}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem dumaArticle{article}Coverage_complete", lean)
            self.assertIn(f"theorem dumaArticle{article}Coverage_valid", lean)
        for article, theorem in checks.items():
            lean = (ROOT / "RFElectionLaw" / "Duma" / f"Article{article}.lean").read_text(encoding="utf-8")
            self.assertIn(f"theorem {theorem}", lean)

    def test_exports_match_metadata(self):
        exporter.export(ROOT)
        for article in exporter.ARTICLES:
            units = self.data["articles"][article]
            active = [u for u in units if u["status"] == "active"]
            stem = f"duma-article{article}"
            rules = [json.loads(line) for line in (ROOT / "results" / f"{stem}-rules.jsonl").read_text(encoding="utf-8").splitlines()]
            self.assertEqual([x["provision_id"] for x in rules], [u["provision_id"] for u in active])
            with (ROOT / "results" / f"{stem}-rules.csv").open(encoding="utf-8-sig", newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))), len(active))
            summary = json.loads((ROOT / "results" / f"{stem}-summary.json").read_text(encoding="utf-8"))
            self.assertEqual(summary["structural_provision_count"], len(units))
            self.assertEqual(summary["active_provision_count"], len(active))
            self.assertEqual(summary["repealed_provision_count"], len(units) - len(active))
            self.assertFalse(summary["official_raw_response_archived"])

    def test_combined_summary_does_not_upgrade_act_coverage(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/duma-articles21-30-summary.json").read_text(encoding="utf-8"))
        self.assertEqual(
            (summary["article_count"], summary["structural_provision_count"],
             summary["active_provision_count"], summary["repealed_provision_count"]),
            (10, 83, 82, 1),
        )
        self.assertEqual(summary["coverage_effect"], "none; act-level coverage remains text_archived until full-act structure and provenance are completed")
        self.assertFalse(summary["official_raw_response_archived"])

if __name__ == "__main__":
    unittest.main()
