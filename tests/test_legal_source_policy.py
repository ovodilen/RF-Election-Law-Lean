import json
import unittest
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
POLICY_PATH = ROOT / "data" / "legal_source_policy.json"
INVENTORY_PATH = ROOT / "data" / "inventory.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"
TVER_AUDIT_PATH = ROOT / "data" / "tver_referendum_26_zo_consolidation_search_audit.json"
SOURCE_CHAIN_PATH = ROOT / "data" / "tver_referendum_26_zo_source_chain.json"
FEDERAL_130_AUDIT_PATH = ROOT / "data" / "fz67_130fz_amendment_impact_audit.json"
ELECTORAL_CODE_AUDIT_PATH = ROOT / "data" / "tver_electoral_code_20_zo_source_audit.json"
UPSTREAM_MANIFEST_PATH = ROOT / "data" / "upstream-source-manifest.json"


class LegalSourcePolicyTests(unittest.TestCase):
    def setUp(self):
        self.policy = json.loads(POLICY_PATH.read_text(encoding="utf-8"))
        self.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        self.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))
        self.tver_audit = json.loads(TVER_AUDIT_PATH.read_text(encoding="utf-8"))
        self.source_chain = json.loads(SOURCE_CHAIN_PATH.read_text(encoding="utf-8"))
        self.federal_audit = json.loads(FEDERAL_130_AUDIT_PATH.read_text(encoding="utf-8"))
        self.electoral_code_audit = json.loads(ELECTORAL_CODE_AUDIT_PATH.read_text(encoding="utf-8"))
        self.upstream_manifest = json.loads(UPSTREAM_MANIFEST_PATH.read_text(encoding="utf-8"))

    def _assert_approved_url(self, url):
        self.assertTrue(
            any(url.startswith(prefix) for prefix in (
                "https://pravo.gov.ru/",
                "https://publication.pravo.gov.ru/",
                "https://consultant.ru/",
                "https://www.consultant.ru/",
                "https://storage.consultant.ru/",
                "https://base.garant.ru/",
                "https://www.garant.ru/",
            )),
            url,
        )

    def test_policy_defines_exactly_the_three_approved_providers(self):
        providers = {item["provider"] for item in self.policy["approved_providers"]}
        self.assertEqual(providers, {"pravo.gov.ru", "consultant.ru", "garant.ru"})

    def test_official_portal_http_publications_have_explicit_transport_caveat(self):
        self.assertIn(
            "official_publication_unverified_transport",
            self.policy["source_classification"],
        )
        self.assertTrue(any(
            "transport_authenticated=false" in rule and "publication.pravo.gov.ru" in rule
            for rule in self.policy["rules"]
        ))
        for act_id, publication_number, archive_path, digest in (
            (
                "tver-referendum-amendment-26-zo-2022",
                "6900202207130015",
                "sources/tver/2022-26-ZO.pdf",
                "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
            ),
            (
                "tver-referendum-amendment-83-zo-2023",
                "6900202312260001",
                "sources/tver/2023-83-ZO.pdf",
                "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
            ),
        ):
            record = next(
                item for item in self.inventory["revision_publications"]
                if item["id"] == act_id
            )
            self.assertEqual(record["official_publication_provider"], "pravo.gov.ru")
            self.assertEqual(record["text_status"], "official_publication_archived_transport_unverified")
            self.assertEqual(record["publication_number"], publication_number)
            self.assertEqual(record["official_publication_archive_path"], archive_path)
            self.assertEqual(record["official_publication_sha256"], digest)
            self.assertEqual(record["official_publication_retrieval_transport"], "http")
            self.assertFalse(record["official_publication_transport_authenticated"])
            self._assert_approved_url(record["official_publication_url"])
            self.assertEqual(
                urlparse(record["official_publication_retrieval_url"]).hostname,
                "publication.pravo.gov.ru",
            )

    def test_revalidated_amendment_operations_are_not_left_in_the_legacy_source_quarantine(self):
        affected = set(self.policy["legacy_policy"]["affected_paths"])
        self.assertNotIn("RFElectionLaw/TverReferendum/PriorAmendmentOperations.lean", affected)
        self.assertIn("RFElectionLaw/TverReferendum/PriorAmendmentApplicationAudit.lean", affected)
        operations = (
            ROOT / "RFElectionLaw" / "TverReferendum" / "PriorAmendmentOperations.lean"
        ).read_text(encoding="utf-8")
        application = (
            ROOT / "RFElectionLaw" / "TverReferendum" / "PriorAmendmentApplicationAudit.lean"
        ).read_text(encoding="utf-8")
        self.assertNotIn("LEGACY ARCHIVAL MODULE", operations)
        self.assertIn("OFFICIAL-PUBLICATION AMENDMENT TRANSCRIPTION", operations)
        self.assertIn("LEGACY ARCHIVAL MODULE", application)
        self.assertIn("locator_pending", self.source_chain["coverage_policy"]["current_stage"])

    def test_tver_26zo_sources_are_only_from_approved_providers(self):
        self.assertTrue(self.tver_audit["sources"])
        for source in self.tver_audit["sources"]:
            self._assert_approved_url(source["url"])
            self.assertIn(source["provider"], {"pravo.gov.ru", "consultant.ru", "garant.ru"})

        chain = self.source_chain["permitted_reference_sources"]
        self.assertEqual(chain["provider"], "garant.ru")
        self._assert_approved_url(chain["parent_act_url"])
        for amendment in chain["amendment_pages"]:
            self._assert_approved_url(amendment["url"])

    def test_130fz_impact_audit_uses_only_approved_sources(self):
        for source in self.federal_audit["sources"]:
            self._assert_approved_url(source["url"])
            self.assertIn(source["provider"], {"pravo.gov.ru", "consultant.ru", "garant.ru"})
        consultant = next(
            item for item in self.federal_audit["sources"]
            if item["source_id"] == "consultant-130fz-full-text"
        )
        self.assertEqual(consultant["provider"], "consultant.ru")
        self.assertEqual(
            len(consultant["reviewed_sections"]),
            3,
        )
        self.assertEqual(
            [section["article"] for section in consultant["reviewed_sections"]],
            [2, 5, 6],
        )

    def test_electoral_code_amendment_references_are_from_garant(self):
        for source in self.electoral_code_audit["sources"]:
            self._assert_approved_url(source["url"])
            self.assertEqual(source["provider"], "garant.ru")
        self.assertFalse(self.electoral_code_audit["conclusion"]["current_consolidated_code_proven"])
        self.assertFalse(self.electoral_code_audit["conclusion"]["coverage_stage_changed"])
        code = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-code-20-zo-2003"
        )
        self.assertEqual(code["permitted_reference_locator"]["provider"], "garant.ru")
        self.assertEqual(code["permitted_reference_locator"]["url"], "https://base.garant.ru/16303420/")

    def test_electoral_code_sources_are_only_garant_and_not_claimed_current(self):
        for source in self.electoral_code_audit["sources"]:
            self._assert_approved_url(source["url"])
            self.assertEqual(source["provider"], "garant.ru")
        self.assertIs(
            self.electoral_code_audit["conclusion"]["current_consolidated_code_proven"],
            False,
        )
        self.assertIs(
            self.electoral_code_audit["conclusion"]["coverage_stage_changed"],
            False,
        )

        code = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-code-20-zo-2003"
        )
        self.assertEqual(
            code["permitted_reference_locator"]["url"],
            "https://base.garant.ru/16303420/",
        )
        latest = next(
            item for item in self.inventory["revision_publications"]
            if item["id"] == "tver-code-amendment-58-zo-2026"
        )
        self.assertEqual(latest["permitted_reference_provider"], "garant.ru")
        self.assertEqual(latest["permitted_reference_url"], "https://base.garant.ru/415251283/")

    def test_permitted_garant_reference_does_not_upgrade_26zo_coverage(self):
        act = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(
            act["official_portal_locator"]["status"],
            "exact_document_locator_pending",
        )
        self.assertEqual(
            act["permitted_reference_locator"]["status"],
            "reference_found_current_body_not_consolidated",
        )
        record = next(
            item for item in self.coverage["acts"]
            if item["act_id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(record["stage"], "locator_pending")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIs(
            self.tver_audit["conclusion"]["current_consolidated_text_proven"],
            False,
        )

    def test_legacy_upstream_git_copies_do_not_count_as_normative_text(self):
        self.assertEqual(
            self.upstream_manifest["source_policy_status"],
            "legacy_archive_not_approved_for_normative_text",
        )
        self.assertTrue(self.upstream_manifest["source_policy_note"])
        self.assertTrue(all(
            item["source_policy_status"] == "legacy_upstream_copy_not_approved_legal_source"
            for item in self.upstream_manifest["files"]
        ))
        for act_id in ("fz-20-2014-gd", "fz-414-2021", "fz-33-2025"):
            record = next(
                item for item in self.coverage["acts"]
                if item["act_id"] == act_id
            )
            self.assertEqual(record["stage"], "locator_recorded")
            self.assertIsNone(record["official_text_artifact"])
            self.assertIsNone(record["structure_artifact"])
            self.assertIsNone(record["lean_module"])

    def test_consultantplus_current_code_locator_uses_approved_host_and_is_not_text_archive(self):
        code = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-code-20-zo-2003"
        )
        locator = code["additional_permitted_reference_locators"][0]
        self._assert_approved_url(locator["url"])
        self.assertEqual(locator["provider"], "consultant.ru")
        self.assertFalse(locator["exact_text_retrieved"])
        self.assertIsNone(locator["byte_archive"])

    def test_legacy_external_audits_are_not_linked_as_current_source_evidence(self):
        self.assertNotIn("external_corroboration_audit", self.source_chain)
        self.assertNotIn("official_legislative_activity_audit", self.source_chain)
        self.assertNotIn("archive_access_routes", self.source_chain)
        self.assertEqual(
            self.source_chain["latest_amendment"]["transcription_evidence_class"],
            "permitted_reference_locator_only",
        )
        self.assertEqual(
            self.source_chain["latest_amendment"]["legacy_transcription_provenance"]["status"],
            "excluded_from_new_normative_evidence",
        )
        latest = self.source_chain["latest_amendment"]
        self.assertFalse(latest["official_binary_archived"])
        self.assertTrue(latest["legacy_http_copy_archived_in_repository"])
        self.assertEqual(
            latest["legacy_transcription_provenance"]["status"],
            "excluded_from_new_normative_evidence",
        )
        self.assertNotIn("transitional_rule", latest)
        self.assertNotIn("amended_articles_visible_in_secondary_transcription", latest)


if __name__ == "__main__":
    unittest.main()
