from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_26_zo_consolidation_search_audit.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
COVERAGE_PATH = ROOT / "data/coverage.json"


class TverReferendum26ZOConsolidationSearchAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))

    def test_search_does_not_promote_a_catalog_card_to_current_consolidated_text(self):
        self.assertFalse(self.audit["parent_act"]["official_current_text_proven"])
        self.assertFalse(self.audit["parent_act"]["current_consolidated_text_archived"])
        self.assertEqual(self.audit["parent_act"]["coverage_stage"], "locator_pending")
        self.assertEqual(self.audit["conclusion"]["coverage_stage"], "locator_pending")
        self.assertFalse(self.audit["conclusion"]["current_consolidated_text_proven"])
        act = next(row for row in self.coverage["acts"]
                   if row["act_id"] == "tver-referendum-law-26-zo-2007")
        self.assertEqual(act["stage"], "locator_pending")
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")
        self.assertFalse(self.chain["coverage_policy"]["stage_change_in_this_package"])

    def test_garant_history_is_currenter_than_its_accessible_body_header(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "garant-parent-act-card")
        observations = source["observations"]
        self.assertFalse(source["is_official_publisher"])
        self.assertEqual(observations["body_revision_header_lists_only_through"], "2017-07-18")
        self.assertTrue(observations["body_revision_header_and_amendment_history_disagree"])
        amendment = observations["amendment_history_includes"][0]
        self.assertIn("75-ЗО", amendment["citation"])
        self.assertEqual(amendment["effective_on"], "2026-12-10")
        self.assertEqual(amendment["transition_base_act_article"], "37")
        self.assertEqual(amendment["transition_base_act_parts"], ["10", "11"])
        self.assertIn("secondary", source["assessment"])

    def test_regional_library_copy_is_not_a_current_edition(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "tverlib-consultant-2017-copy")
        self.assertEqual(source["observations"]["body_revision_header_lists_only_through"], "2017-07-18")
        self.assertIn("not a current consolidated edition", source["assessment"])

    def test_tverlib_page_level_corroboration_does_not_promote_current_coverage(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "tverlib-consultant-2017-copy")
        pages = source["page_specific_corroboration"]
        article1 = next(row for row in pages if row["provision_id"] == "article-1/body-1")
        article40 = next(row for row in pages if row["provision_id"] == "article-40/paragraph-9")
        self.assertEqual(article1["pdf_page_index_zero_based"], 0)
        self.assertIn("(далее - Федеральный закон)", article1["excerpt"])
        self.assertEqual(article1["source_mismatch_status"], "retained")
        self.assertEqual(article40["pdf_page_index_zero_based"], 54)
        self.assertIn("Федеральным законом", article40["excerpt"])
        self.assertEqual(article40["source_mismatch_status"], "retained")
        self.assertEqual(source["observations"]["body_revision_header_lists_only_through"], "2017-07-18")
        self.assertFalse(self.audit["conclusion"]["current_consolidated_text_proven"])
        self.assertEqual(self.audit["conclusion"]["coverage_stage"], "locator_pending")

    def test_zsto_committee_note_is_explanatory_not_normative(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "zsto-committee-explanatory-note-2026")
        self.assertEqual(source["observations"]["federal_laws_cited"], [
            "Федеральный закон от 15.05.2024 № 99-ФЗ",
            "Федеральный закон от 08.08.2024 № 232-ФЗ",
            "Федеральный закон от 23.05.2025 № 115-ФЗ",
            "Федеральный закон от 02.05.2026 № 130-ФЗ",
        ])
        self.assertTrue(source["observations"]["committee_recommended_adoption_in_two_readings"])
        self.assertIn("not the final normative text", source["assessment"])

    def test_preexisting_conflict_gap_uses_correct_scanned_grammatical_form(self):
        gaps = self.chain["open_evidence_gaps"]
        article44_gap = next(row for row in gaps if "Article 44(17)" in row)
        self.assertIn("«членах участковой комиссии референдума с правом совещательного голоса»", article44_gap)
        self.assertNotIn("«членам участковой комиссии референдума с правом совещательного голоса»", article44_gap)
        article48_gap = next(row for row in gaps if "Article 48(5)" in row)
        self.assertIn("«хранится не менее одного года»", article48_gap)
        self.assertIn("«хранится не менее одного года со дня опубликования итогов голосования и результатов референдума»", article48_gap)


    def test_tverlib_2017_page_images_corroborate_both_source_mismatches(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "tverlib-consultant-2017-copy")
        self.assertEqual(source["observations"]["total_pdf_pages"], 84)
        self.assertEqual(source["observations"]["body_revision_header_lists_only_through"], "2017-07-18")
        checks = source["observations"]["page_level_corroboration"]
        self.assertEqual([row["pdf_page_number"] for row in checks], [1, 55])
        self.assertIn('(далее - Федеральный закон)', checks[0]["visually_observed_quote"])
        self.assertIn("Федеральным законом, иными федеральными законами", checks[1]["visually_observed_quote"])
        self.assertEqual(checks[1]["observed_old_phrase"], "Федеральным законом")
        self.assertEqual(checks[1]["required_old_phrase_from_amendment"], "Федерального закона")
        self.assertTrue(all(row["evidence_role"] == "secondary_historical_copy_only" for row in checks))
        self.assertEqual(self.audit["page_level_corroboration"]["effect_on_coverage"], "none; coverage remains locator_pending")

    def test_source_chain_points_to_the_detailed_audit(self):
        self.assertEqual(
            self.chain["consolidation_search_audit"]["path"],
            "data/tver_referendum_26_zo_consolidation_search_audit.json",
        )
        self.assertEqual(self.chain["consolidation_search_audit"]["stage_change"], False)


if __name__ == "__main__":
    unittest.main()
