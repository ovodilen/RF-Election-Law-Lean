from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_26_zo_consolidation_search_audit.json"
EXTERNAL_AUDIT_PATH = ROOT / "data/tver_referendum_26_zo_external_corroboration_audit.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
COVERAGE_PATH = ROOT / "data/coverage.json"


class TverReferendum26ZOConsolidationSearchAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.external_audit = json.loads(EXTERNAL_AUDIT_PATH.read_text(encoding="utf-8"))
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

    def test_archive_access_routes_are_not_misrepresented_as_retrieved_primary_issues(self):
        routes = self.audit["archive_access_routes"]
        self.assertFalse(routes["actual_primary_issue_documents_retrieved"])
        self.assertFalse(routes["conclusion"]["source_mismatches_resolved"])
        self.assertFalse(routes["conclusion"]["current_consolidated_parent_act_proven"])
        self.assertEqual(routes["conclusion"]["coverage_stage"], "locator_pending")
        parent = next(row for row in routes["routes"]
                      if row["route_id"] == "original-parent-law-publication-2007")
        amendment = next(row for row in routes["routes"]
                         if row["route_id"] == "law-40-zo-original-publication-2015")
        self.assertEqual(parent["target_document"], "Тверские ведомости, № 17, 13–19.04.2007")
        self.assertFalse(parent["target_issue_separately_confirmed"])
        self.assertFalse(parent["actual_document_retrieved"])
        self.assertEqual(amendment["target_document"], "Тверские ведомости, официальная часть к № 23, 05.06.2015")
        self.assertTrue(amendment["target_issue_separately_confirmed"])
        self.assertFalse(amendment["actual_document_retrieved"])

    def test_rsl_and_integrum_source_records_preserve_access_limitations(self):
        rsl = next(row for row in self.audit["sources"]
                   if row["source_id"] == "rsl-tver-vedomosti-serial-catalogue")
        self.assertEqual(rsl["observations"]["rsl_record_id"], "01004553643")
        self.assertEqual(rsl["observations"]["holdings_code"], "OG О 4-г/75")
        self.assertTrue(rsl["observations"]["fragment_copy_order_link_present"])
        self.assertFalse(rsl["observations"]["year_2007_main_issue_17_separately_identified_in_visible_composition"])
        self.assertTrue(rsl["observations"]["year_2015_official_part_issue_23_inside_catalogued_range"])
        self.assertFalse(rsl["observations"]["actual_issue_2007_17_retrieved"])
        integrum = next(row for row in self.audit["sources"]
                        if row["source_id"] == "integrum-tver-vedomosti-archive-index")
        self.assertEqual(integrum["observations"]["regional_media_archive_window"],
                         ["1997-05-09", "2008-12-11"])
        self.assertEqual(integrum["observations"]["regional_press_archive_window"],
                         ["2004-11-05", "2024-02-21"])
        self.assertFalse(integrum["observations"]["exact_issue_documents_retrieved"])
        self.assertFalse(integrum["observations"]["specific_document_availability_pricing_and_delivery_confirmed"])

    def test_law40_publication_route_is_secondary_metadata_only(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "garant-law40-zo-publication-metadata")
        self.assertFalse(source["is_official_publisher"])
        self.assertEqual(source["observations"]["newspaper_issue"], "№ 23")
        self.assertEqual(source["observations"]["newspaper_publication_date"], "2015-06-05")
        self.assertFalse(source["observations"]["law_text_or_scan_retrieved"])


    def test_lawmix_2015_law40_text_corroborates_article40_part9_phrase(self):
        source = next(row for row in self.audit["sources"]
                      if row["source_id"] == "lawmix-law-40-zo-2015-full-text")
        observations = source["observations"]
        self.assertFalse(source["is_official_publisher"])
        self.assertEqual(observations["publication_metadata_cross_reference"]["official_internet_publication_date"], "2015-06-03")
        self.assertEqual(observations["publication_metadata_cross_reference"]["newspaper_issue"], "№ 23")
        self.assertEqual(observations["publication_metadata_cross_reference"]["newspaper_publication_date"], "2015-06-05")
        self.assertIn("Федеральным законом, иными федеральными законами", observations["inserted_article_40_part_9"])
        self.assertFalse(observations["official_publication_pdf_retrieved"])
        self.assertFalse(observations["primary_newspaper_issue_retrieved"])
        finding = next(
            row for row in self.external_audit["findings"]
            if row["related_operation_item"] == 32
        )
        self.assertEqual(finding["disposition"], "keep_source_mismatch_held")
        self.assertEqual(finding["additional_corroborating_sources"][0]["source_id"], source["source_id"])
        self.assertFalse(self.external_audit["conclusion"]["source_gap_resolved"])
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

    def test_source_chain_points_to_the_detailed_audit(self):
        self.assertEqual(
            self.chain["consolidation_search_audit"]["path"],
            "data/tver_referendum_26_zo_consolidation_search_audit.json",
        )
        self.assertEqual(self.chain["consolidation_search_audit"]["stage_change"], False)


if __name__ == "__main__":
    unittest.main()
