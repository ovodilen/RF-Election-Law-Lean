from __future__ import annotations
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles51_60_rules as exporter

EXPECTED = {"51":31,"52":29,"53":18,"54":9,"55":13,"56":14,"57":12,"58":17,"59":11,"60":11}
EXPECTED_REPEALED = {
    "article-52/paragraph-2",
    "article-53/paragraph-2",
    "article-55/paragraph-4",
    "article-55/paragraph-12",
    "article-57/paragraph-4",
    "article-57/paragraph-5",
    "article-57/paragraph-9",
    "article-58/paragraph-5",
}


class PresidentialArticles51To60Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_nodes(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 165)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 157)
        self.assertEqual({u["provision_id"] for _, u in self.rows if u["status"] == "repealed"}, EXPECTED_REPEALED)

    def test_nested_lists_preserve_parent_ids(self):
        for (article, parent), expected in exporter.EXPECTED_CHILDREN.items():
            children = [u for u in self.data["articles"][article]
                        if u["node_type"] == "list_item"
                        and u["parent_provision_id"] == f"article-{article}/paragraph-{parent}"]
            self.assertEqual([u["part"] for u in children], expected, (article, parent))

    def test_inserted_superscripted_numbering_is_preserved(self):
        for article, expected in exporter.EXPECTED_TOP_LEVEL_PARTS.items():
            actual = [u["part"] for u in self.data["articles"][article] if u["node_type"] == "paragraph"]
            self.assertEqual(actual, expected, article)
        ids = {u["provision_id"] for _, u in self.rows}
        for item in (
            "article-51/paragraph-2¹", "article-51/paragraph-2²", "article-51/paragraph-13¹",
            "article-52/paragraph-3¹", "article-52/paragraph-9¹", "article-52/paragraph-9²",
            "article-53/paragraph-3¹", "article-54/paragraph-4¹", "article-56/paragraph-5¹",
            "article-56/paragraph-5²", "article-57/paragraph-1¹", "article-57/paragraph-2¹",
            "article-57/paragraph-6¹", "article-58/paragraph-6¹",
        ):
            self.assertIn(item, ids)

    def test_every_provision_is_numbered_and_editorial_notes_are_separate(self):
        self.assertTrue(all(u["node_type"] in ("paragraph", "list_item") for _, u in self.rows))
        self.assertIn("Наименование в редакции", self.data["article_heading_notes"]["51"])
        self.assertTrue(any("Дополнение пунктом" in x for x in self.data["article_editorial_notes"]["51"]))
        self.assertTrue(any("Статья в редакции" in x for x in self.data["article_editorial_notes"]["54"]))

    def test_numeric_models_are_literal(self):
        self.assertEqual(self.data["numeric_models"], exporter.EXPECTED_NUMERIC_MODELS)
        n = self.data["numeric_models"]
        self.assertEqual(n["52"]["national_state_broadcaster_minimum_daily_airtime_minutes"], 60)
        self.assertEqual(n["53"]["national_state_print_media_minimum_weekly_area_percent"], 5)
        self.assertEqual(n["54"]["premises_notice_publication_deadline_days"], 2)
        self.assertEqual(n["56"]["campaign_material_unit_cost_cap_percent_of_subsistence_minimum"], 2)
        self.assertEqual(n["57"]["cec_distribution_deadline_days_before_vote"], 50)
        self.assertEqual(n["58"]["candidate_fund_spending_cap_rubles"], 400000000)
        self.assertEqual(n["59"]["financial_representative_mandate_expiry_days_after_vote"], 90)

    def test_source_hash_transport_and_secondary_edition_are_not_overstated(self):
        source = self.data["source"]
        self.assertEqual(source["sha256"], "5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"], "d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["transport_security"], "unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(self.data["latest_consolidation_context"]["edition_date_reported"], "2024-08-08")
        self.assertFalse(self.data["latest_consolidation_context"]["affects_this_batch"])

    def test_all_active_units_have_lean_declarations(self):
        lean = (ROOT / "RFElectionLaw/PresidentialElection/Articles51_60.lean").read_text(encoding="utf-8")
        for a, u in self.rows:
            name = exporter.declaration(a, u)
            if u["status"] == "active":
                self.assertIn(f"def {name} : Norm", lean, u["provision_id"])
            else:
                self.assertNotIn(f"def {name} : Norm", lean, u["provision_id"])

    def test_exports_are_reproducible(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            for relative in (
                "data/presidential_articles51_60_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
            ):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes((ROOT / relative).read_bytes())
            (root / "RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root / "results").mkdir()
            result = exporter.export(root)
            self.assertEqual(result["rule_count"], 157)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles51_60.lean",
                "results/presidential-articles51-60-rules.jsonl",
                "results/presidential-articles51-60-rules.csv",
                "results/presidential-articles51-60-summary.json",
            ):
                self.assertEqual((root / relative).read_bytes(), (ROOT / relative).read_bytes(), relative)

    def test_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary = json.loads((ROOT / "results/presidential-articles51-60-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"], summary["structural_provision_count"],
                          summary["active_provision_count"], summary["repealed_provision_count"]), (10, 165, 157, 8))
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded", summary["coverage_effect"])


if __name__ == "__main__":
    unittest.main()
