import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data" / "tver_code_2025_2026_recent_amendments_audit.json"
SOURCE_AUDIT_PATH = ROOT / "data" / "tver_electoral_code_20_zo_source_audit.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"


class TverCodeRecentAmendmentsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.source_audit = json.loads(SOURCE_AUDIT_PATH.read_text(encoding="utf-8"))
        cls.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))

    def _source(self, source_id):
        return next(item for item in self.audit["sources"] if item["source_id"] == source_id)

    def test_only_permitted_garant_source_hosts_are_used(self):
        for source in self.audit["sources"]:
            self.assertEqual(source["provider"], "garant.ru")
            url = source.get("act_url") or source.get("url")
            self.assertTrue(
                url.startswith("https://base.garant.ru/")
                or url.startswith("https://www.garant.ru/"),
                url,
            )

    def test_39zo_article17_and_article24_1_are_grounded_in_literal_garant_excerpts(self):
        source = self._source("tver-code-amendment-39-zo-2025")
        self.assertEqual(source["official_publication"]["number"], "6900202507020003")
        self.assertEqual(source["effective_on"], "2025-07-02")
        self.assertFalse(source["full_article_1_archived"])
        evidence = {item["target"]: item for item in source["evidence"]}
        self.assertEqual(
            evidence["article-17/point-19"]["status"],
            "literal_indexed_excerpt_visible",
        )
        self.assertIn("едином федеральном информационном регистре", evidence["article-17/point-19"]["text"])
        article_24_1 = evidence["article-24-1"]
        self.assertEqual(
            article_24_1["status"],
            "literal_complete_inserted_article_text_visible",
        )
        self.assertTrue(article_24_1["inserted_article_complete_in_indexed_excerpt"])
        self.assertFalse(article_24_1["full_text_archived"])
        self.assertNotIn("parts 1–2", article_24_1["summary"])
        self.assertEqual(
            article_24_1["text"],
            "1. Обращения, в том числе жалобы, граждан, их объединений, иных организаций и их должностных лиц рассматриваются избирательными комиссиями в соответствии с установленной законом компетенцией в порядке, установленном Федеральным законом от 12.06.2002 N 67-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\".",
        )
        self.assertEqual(
            article_24_1["source_url"],
            "https://base.garant.ru/412272442/1cafb24d049dcd1e7707a22d98e9858f/",
        )

    def test_30zo_special_transition_is_after_2028_for_electoral_associations(self):
        source = self._source("tver-code-amendment-30-zo-2026-article-2")
        self.assertEqual(source["effective_on"], "2026-06-01")
        self.assertEqual(len(source["article_2_operations"]), 2)
        transition = source["article_2_operations"][1]["text"]
        self.assertIn("избирательных объединений", transition)
        self.assertIn("после 1 января 2028 года", transition)
        self.assertFalse(source["exact_page_bytes_archived"])

    def test_1zo_tverzhok_tik_change_is_metadata_summary_not_verbatim_text(self):
        source = self._source("tver-code-amendment-1-zo-2026")
        self.assertIn("территориальная избирательная комиссия города Торжка", source["summary"])
        self.assertFalse(source["exact_article_1_text_retrieved"])
        self.assertIsNone(source["official_publication_number"])

    def test_34zo_and_54zo_remain_metadata_only(self):
        for source_id in (
            "tver-code-amendment-34-zo-2026",
            "tver-code-amendment-54-zo-2024",
        ):
            source = self._source(source_id)
            self.assertEqual(source["text_status"], "permitted_reference_locator_found_text_not_retrieved")

    def test_five_preamble_omissions_are_confirmed_but_not_substantively_resolved(self):
        comparison = self.audit["preamble_reconciliation"]
        self.assertEqual(
            comparison["status"],
            "preamble_difference_confirmed_operating_effects_not_reconciled",
        )
        self.assertEqual(
            [(x["date"], x["number"]) for x in comparison["present_in_39_zo_preamble_but_absent_from_58_zo_preamble"]],
            [
                ("2012-05-28", "34-ЗО"),
                ("2013-12-19", "122-ЗО"),
                ("2019-11-06", "64-ЗО"),
                ("2022-12-23", "91-ЗО"),
                ("2023-12-25", "82-ЗО"),
            ],
        )

    def test_source_audit_links_recent_evidence_and_does_not_claim_current_consolidation(self):
        self.assertEqual(
            self.source_audit["recent_amendment_audit_path"],
            "data/tver_code_2025_2026_recent_amendments_audit.json",
        )
        self.assertFalse(self.source_audit["conclusion"]["current_consolidated_code_proven"])
        self.assertFalse(self.source_audit["conclusion"]["coverage_stage_changed"])

    def test_code_coverage_and_lean_modules_remain_unchanged(self):
        code = next(
            item for item in self.coverage["acts"]
            if item["act_id"] == "tver-code-20-zo-2003"
        )
        self.assertEqual(code["stage"], "locator_recorded")
        self.assertIsNone(code["official_text_artifact"])
        self.assertIsNone(code["structure_artifact"])
        self.assertIsNone(code["lean_module"])
        self.assertFalse(self.audit["coverage_and_application"]["lean_modules_changed"])
        self.assertEqual(self.audit["coverage_and_application"]["amendments_applied_to_article_modules"], [])


if __name__ == "__main__":
    unittest.main()
