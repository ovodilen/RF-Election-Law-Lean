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
            "full_article_24_1_visible_in_garant_indexed_extract",
        )
        self.assertTrue(article_24_1["full_article_visible_in_indexed_extract"])
        self.assertEqual(article_24_1["visible_numbered_paragraphs"], 9)
        self.assertFalse(article_24_1["full_text_archived"])
        self.assertIn("all nine numbered paragraphs", article_24_1["summary"])
        self.assertEqual(
            article_24_1["visible_excerpt"],
            "Обращения, в том числе жалобы, граждан, их объединений...",
        )
        self.assertNotIn("text", article_24_1)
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
        cross = source["permitted_reference_cross_check"]
        self.assertEqual(cross["provider"], "consultant.ru")
        self.assertEqual(
            cross["source_url"],
            "https://www.consultant.ru/law/review/reg/rlaw/rlaw4362026-06-05.html",
        )
        self.assertEqual(cross["source_class"], "permitted_reference_editorial_summary")
        self.assertFalse(cross["exact_article_1_text_retrieved"])
        self.assertIsNone(cross["affected_article_numbers"])
        self.assertIn("самозанятые", cross["summary"]["candidate_occupation"])
        self.assertIn("иностранных граждан", cross["summary"]["foreign_participation"])
        self.assertIn("голоса человека", cross["summary"]["campaign_image_and_voice"])

    def test_1zo_tverzhok_tik_change_is_metadata_summary_not_verbatim_text(self):
        source = self._source("tver-code-amendment-1-zo-2026")
        self.assertIn("территориальная избирательная комиссия города Торжка", source["summary"])
        self.assertFalse(source["exact_article_1_text_retrieved"])
        self.assertIsNone(source["official_publication_number"])

    def test_34zo_consultant_summary_records_fund_limits_without_claiming_exact_text(self):
        source = self._source("tver-code-amendment-34-zo-2026")
        cross = source["permitted_reference_cross_check"]
        self.assertEqual(cross["provider"], "consultant.ru")
        self.assertEqual(
            cross["source_url"],
            "https://www.consultant.ru/law/review/reg/rlaw/rlaw4362026-06-19.html",
        )
        self.assertEqual(cross["source_class"], "permitted_reference_editorial_summary")
        self.assertFalse(cross["exact_article_1_text_retrieved"])
        self.assertEqual(
            cross["reported_limits_thousand_rub"],
            {
                "governor_candidate": {"previous": 60000, "current": 90000},
                "regional_list_electoral_association": {"previous": 50000, "current": 80000},
                "legislative_assembly_candidate": {"previous": 5000, "current": 8000},
            },
        )
        self.assertEqual(source["official_publication"]["number"], "6900202606160002")

    def test_1zo_consultant_review_is_only_editorial_cross_check(self):
        source = self._source("tver-code-amendment-1-zo-2026")
        cross = source["permitted_reference_cross_check"]
        self.assertEqual(cross["provider"], "consultant.ru")
        self.assertEqual(
            cross["source_url"],
            "https://www.consultant.ru/law/review/reg/rlaw/rlaw4362026-02-27.html",
        )
        self.assertIn("города Торжка", cross["summary"])
        self.assertFalse(cross["exact_article_1_text_retrieved"])
        self.assertIsNone(cross["official_publication_number"])
        self.assertFalse(source["exact_article_1_text_retrieved"])

    def test_54zo_official_publication_metadata_is_retrieved_but_text_is_not(self):
        source = self._source("tver-code-amendment-54-zo-2024")
        self.assertEqual(source["official_publication"]["number"], "6900202412210005")
        self.assertEqual(source["official_publication"]["date"], "2024-12-21")
        self.assertEqual(source["official_publication"]["provider"], "pravo.gov.ru")
        self.assertFalse(source["full_article_1_retrieved"])
        self.assertEqual(source["text_status"], "permitted_reference_locator_found_text_not_retrieved")

    def test_cross_check_registry_contains_only_approved_consultant_hosts(self):
        cross_checks = self.audit["permitted_reference_cross_checks"]
        self.assertEqual(len(cross_checks), 3)
        for cross in cross_checks:
            self.assertEqual(cross["provider"], "consultant.ru")
            self.assertTrue(cross["source_url"].startswith("https://www.consultant.ru/"))
            self.assertFalse(cross["exact_normative_text"])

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


    def test_historical_preamble_difference_followups_are_metadata_only(self):
        followups = self.audit["historical_preamble_followups"]
        self.assertEqual(followups["coverage_stage_changed"], False)
        self.assertEqual(followups["code_modules_changed"], False)
        records = {item["act_id"]: item for item in followups["records"]}
        law82 = records["tver-code-amendment-82-zo-2023"]
        self.assertEqual(law82["official_publication"]["number"], "6900202312260003")
        self.assertEqual(law82["effective_on"], "2023-12-26")
        law91 = records["tver-code-amendment-91-zo-2022"]
        self.assertEqual(law91["official_publication"]["number"], "6900202212240047")
        self.assertEqual(law91["effective_on"], "2022-12-24")
        self.assertIn("Territorial election commissions", law91["transition_summary"])
        law64 = records["tver-code-amendment-64-zo-2019"]
        self.assertEqual(law64["effective_on"], "2019-11-08")
        self.assertFalse(law64["full_article_1_text_retrieved"])
        for source_id in (
            "tver-code-amendment-122-zo-2013",
            "tver-code-amendment-34-zo-2012",
        ):
            self.assertEqual(records[source_id]["source_class"], "permitted_reference_parent_code_history_index")
            self.assertFalse(records[source_id]["individual_act_card_retrieved"])
            self.assertFalse(records[source_id]["full_text_retrieved"])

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
