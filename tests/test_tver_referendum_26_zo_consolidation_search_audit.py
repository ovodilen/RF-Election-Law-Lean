from __future__ import annotations

import json
import unittest
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_26_zo_consolidation_search_audit.json"
EXTERNAL_AUDIT_PATH = ROOT / "data/tver_referendum_26_zo_external_corroboration_audit.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
INVENTORY_PATH = ROOT / "data/inventory.json"
COVERAGE_PATH = ROOT / "data/coverage.json"

APPROVED_HOSTS = {
    "pravo.gov.ru",
    "publication.pravo.gov.ru",
    "consultant.ru",
    "www.consultant.ru",
    "storage.consultant.ru",
    "base.garant.ru",
    "www.garant.ru",
}


class TverReferendum26ZOPermittedSourceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.external_audit = json.loads(EXTERNAL_AUDIT_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))

    def test_all_current_parent_and_amendment_sources_are_from_garant(self):
        self.assertEqual(len(self.audit["sources"]), 11)
        for source in self.audit["sources"]:
            self.assertEqual(source["provider"], "garant.ru")
            self.assertEqual(urlparse(source["url"]).hostname, "base.garant.ru")
        self.assertEqual(
            self.audit["sources"][0]["url"],
            "https://base.garant.ru/16310426/",
        )

    def test_original_publication_metadata_is_confirmed_by_garant(self):
        metadata = self.audit["sources"][0]["observations"]["original_publication_metadata"]
        self.assertEqual(metadata["publication"], "Тверские ведомости")
        self.assertEqual(metadata["issue"], "№ 17")
        self.assertEqual(metadata["date_range"], "13–19.04.2007")
        self.assertEqual(metadata["retrieval"], "https://base.garant.ru/16310426/")

    def test_parent_body_revision_is_not_confused_with_latest_amendment_history(self):
        source = self.audit["sources"][0]
        observations = source["observations"]
        self.assertEqual(
            observations["body_revision_header_lists_only_through"],
            "2017-07-18",
        )
        self.assertTrue(observations["body_revision_header_and_amendment_history_disagree"])
        amendments = observations["amendment_history_includes"]
        self.assertEqual(len(amendments), 10)
        self.assertEqual(amendments[0]["citation"], "Закон Тверской области от 07.12.2026 № 75-ЗО")
        self.assertEqual(amendments[0]["garant_url"], "https://base.garant.ru/415443089/")

    def test_individual_amendment_pages_are_recorded_in_the_source_chain(self):
        chain = self.chain["permitted_reference_sources"]
        self.assertEqual(chain["provider"], "garant.ru")
        self.assertEqual(chain["parent_act_url"], "https://base.garant.ru/16310426/")
        self.assertEqual(
            [item["citation"] for item in chain["amendment_pages"]],
            [
                "Закон Тверской области от 07.12.2026 № 75-ЗО",
                "Закон Тверской области от 25.12.2023 № 83-ЗО",
                "Закон Тверской области от 13.07.2022 № 26-ЗО",
                "Закон Тверской области от 25.06.2021 № 44-ЗО",
                "Закон Тверской области от 06.11.2019 № 65-ЗО",
                "Закон Тверской области от 18.07.2017 № 43-ЗО",
                "Закон Тверской области от 02.06.2015 № 40-ЗО",
                "Закон Тверской области от 07.11.2014 № 77-ЗО",
                "Закон Тверской области от 10.06.2013 № 34-ЗО",
                "Закон Тверской области от 06.10.2011 № 59-ЗО",
            ],
        )
        for amendment in chain["amendment_pages"]:
            self.assertEqual(urlparse(amendment["url"]).hostname, "base.garant.ru")
        self.assertEqual(chain["status"], "Ten GARANT history links identified. Full official publication PDFs for the 2022 and 2023 amendments are archived and transcribed; 2019, 2021 and 2026 amendment texts remain to be retrieved. The 2022/2023 transfers used HTTP without TLS authentication.")

    def test_individual_amendment_pages_distinguish_archived_text_from_locators(self):
        for source in self.audit["sources"][1:]:
            self.assertEqual(source["provider"], "garant.ru")
            if source["source_id"] == "garant-amendment-75zo-2026":
                self.assertEqual(
                    source["content_retrieval_status"],
                    "act_page_retrieved_article_1_page_not_retrieved",
                )
            elif source["source_id"] in {
                "garant-amendment-26zo-2022",
                "garant-amendment-83zo-2023",
            }:
                archive = source["observations"]["official_publication_archive"]
                self.assertEqual(
                    source["content_retrieval_status"],
                    "official_publication_pdf_archived; retrieval_over_http_transport_unverified",
                )
                self.assertEqual(archive["provider"], "pravo.gov.ru")
                self.assertEqual(archive["source_class"], "official_publication_unverified_transport")
                self.assertTrue(archive["full_article_text_retrieved"])
                self.assertFalse(archive["transport_authenticated"])
                self.assertTrue(archive["byte_identical_to_user_supplied_copy"])
            else:
                self.assertEqual(
                    source["content_retrieval_status"],
                    "locator_identified_full_text_not_retrieved_in_this_review",
                )


    def test_2022_and_2023_official_publication_pdfs_are_archived_with_garant_metadata_crosscheck(self):
        for source_id, publication_number, effective_on in (
            ("garant-amendment-26zo-2022", "6900202207130015", "2022-07-13"),
            ("garant-amendment-83zo-2023", "6900202312260001", "2023-12-26"),
        ):
            source = next(
                item for item in self.audit["sources"]
                if item["source_id"] == source_id
            )
            metadata = source["observations"]["garant_indexed_metadata"]
            archive = source["observations"]["official_publication_archive"]
            self.assertEqual(metadata["official_publication_number"], publication_number)
            self.assertEqual(metadata["effective_on"], effective_on)
            self.assertFalse(metadata["full_article_text_retrieved"])
            self.assertEqual(archive["publication_number"], publication_number)
            self.assertEqual(archive["source_class"], "official_publication_unverified_transport")
            self.assertTrue(archive["full_article_text_retrieved"])
            self.assertFalse(archive["transport_authenticated"])
            self.assertEqual(
                source["content_retrieval_status"],
                "official_publication_pdf_archived; retrieval_over_http_transport_unverified",
            )

    def test_garant_reference_does_not_promote_current_consolidated_coverage(self):
        parent = self.audit["parent_act"]
        conclusion = self.audit["conclusion"]
        self.assertFalse(parent["official_current_text_proven"])
        self.assertFalse(parent["current_consolidated_text_archived"])
        self.assertFalse(conclusion["current_consolidated_text_proven"])
        self.assertEqual(conclusion["coverage_stage"], "locator_pending")

        act = next(
            row for row in self.inventory["acts"]
            if row["id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(act["permitted_reference_locator"]["provider"], "garant.ru")
        self.assertEqual(
            act["official_portal_locator"]["status"],
            "exact_document_locator_pending",
        )
        coverage = next(
            row for row in self.coverage["acts"]
            if row["act_id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(coverage["stage"], "locator_pending")
        self.assertIsNone(coverage["official_text_artifact"])
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")

    def test_previous_offsite_audits_are_quarantined_not_used_as_current_evidence(self):
        self.assertEqual(
            self.external_audit["source_policy_status"],
            "legacy_excluded_from_new_normative_evidence",
        )
        self.assertNotIn("external_corroboration_audit", self.chain)
        self.assertNotIn("official_legislative_activity_audit", self.chain)
        self.assertNotIn("archive_access_routes", self.chain)


if __name__ == "__main__":
    unittest.main()
