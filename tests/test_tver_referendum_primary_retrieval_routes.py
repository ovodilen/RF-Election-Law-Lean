import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data" / "tver_referendum_26_zo_consolidation_search_audit.json"
SOURCE_CHAIN_PATH = ROOT / "data" / "tver_referendum_26_zo_source_chain.json"
INVENTORY_PATH = ROOT / "data" / "inventory.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"


class TverReferendumPermittedSourceTests(unittest.TestCase):
    def setUp(self):
        self.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        self.source_chain = json.loads(SOURCE_CHAIN_PATH.read_text(encoding="utf-8"))
        self.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        self.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))

    def test_garant_parent_act_reference_and_stale_body_revision_are_recorded(self):
        source = next(
            item for item in self.audit["sources"]
            if item["source_id"] == "garant-parent-act-current-index"
        )
        self.assertEqual(source["provider"], "garant.ru")
        self.assertEqual(source["url"], "https://base.garant.ru/16310426/")
        self.assertEqual(
            source["observations"]["body_revision_header_lists_only_through"],
            "2017-07-18",
        )
        self.assertTrue(source["observations"]["body_revision_header_and_amendment_history_disagree"])
        self.assertEqual(
            source["observations"]["amendment_history_includes"][0]["citation"],
            "Закон Тверской области от 07.12.2026 № 75-ЗО",
        )

    def test_all_amendment_reference_pages_are_garant(self):
        pages = self.source_chain["permitted_reference_sources"]["amendment_pages"]
        self.assertEqual(len(pages), 10)
        for page in pages:
            self.assertTrue(page["url"].startswith("https://base.garant.ru/"))
        self.assertEqual(
            self.source_chain["permitted_reference_sources"]["status"],
            "Ten GARANT history links identified. Full official publication PDFs for the 2022 and 2023 amendments are archived and transcribed; 2019, 2021 and 2026 amendment texts remain to be retrieved. The 2022/2023 transfers used HTTP without TLS authentication.",
        )

    def test_2022_and_2023_publication_archives_are_official_but_http_transport_is_unverified(self):
        pages = self.source_chain["permitted_reference_sources"]["amendment_pages"]
        expected = {
            "Закон Тверской области от 13.07.2022 № 26-ЗО": (
                "sources/tver/2022-26-ZO.pdf",
                "sources/tver/2022-26-ZO.manifest.json",
                "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
            ),
            "Закон Тверской области от 25.12.2023 № 83-ЗО": (
                "sources/tver/2023-83-ZO.pdf",
                "sources/tver/2023-83-ZO.manifest.json",
                "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
            ),
        }
        for page in pages:
            if page["citation"] not in expected:
                continue
            archive_path, manifest_path, digest = expected[page["citation"]]
            self.assertEqual(page["source_class"], "official_publication_unverified_transport")
            self.assertEqual(page["content_retrieval_status"], "full official publication PDF archived from pravo.gov.ru over HTTP; byte identity with user copy confirmed")
            self.assertEqual(page["official_publication_archive_path"], archive_path)
            self.assertEqual(page["official_publication_manifest_path"], manifest_path)
            self.assertEqual(page["official_publication_sha256"], digest)
        intake = self.source_chain["source_artifacts"]["prior_amendment_user_supplied_pdfs"]
        self.assertEqual(
            intake["source_policy_status"],
            "user_supplied_copy_intake_only_excluded_from_normative_evidence",
        )
        self.assertEqual(
            intake["law_26_zo_2022"]["source_policy_status"],
            "user_supplied_copy_intake_only_excluded_from_normative_evidence",
        )
        self.assertEqual(
            intake["law_83_zo_2023"]["source_policy_status"],
            "user_supplied_copy_intake_only_excluded_from_normative_evidence",
        )
        archive = self.source_chain["source_artifacts"]["prior_amendment_pdf_archive"]
        self.assertEqual(
            archive["law_26_zo_2022"]["source_policy_status"],
            "approved_provider_retrieval_over_http_transport_unverified",
        )
        self.assertEqual(
            archive["law_83_zo_2023"]["source_policy_status"],
            "approved_provider_retrieval_over_http_transport_unverified",
        )
        self.assertEqual(archive["law_26_zo_2022"]["source_provider"], "pravo.gov.ru")
        self.assertEqual(archive["law_83_zo_2023"]["source_provider"], "pravo.gov.ru")
        self.assertFalse(archive["law_26_zo_2022"]["source_transport_authenticated"])
        self.assertFalse(archive["law_83_zo_2023"]["source_transport_authenticated"])

    def test_reference_locator_does_not_upgrade_official_locator_or_coverage(self):
        act = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(act["permitted_reference_locator"]["provider"], "garant.ru")
        self.assertEqual(
            act["official_portal_locator"]["status"],
            "exact_document_locator_pending",
        )
        record = next(
            item for item in self.coverage["acts"]
            if item["act_id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(record["stage"], "locator_pending")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIs(
            self.audit["conclusion"]["current_consolidated_text_proven"],
            False,
        )

    def test_previous_offsite_routes_are_not_in_the_current_source_chain(self):
        self.assertNotIn("archive_access_routes", self.source_chain)
        self.assertNotIn("primary_publication_retrieval_route", self.source_chain)
        self.assertNotIn("external_corroboration_audit", self.source_chain)
        self.assertNotIn("official_legislative_activity_audit", self.source_chain)


if __name__ == "__main__":
    unittest.main()
