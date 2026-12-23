import json
import subprocess
import sys
import unittest
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from legal_sources import is_permitted_legal_source_url, legal_source_provider
from validate_inventory import valid_portal_url, validate
INVENTORY = ROOT / "data" / "inventory.json"
VALIDATOR = ROOT / "tools" / "validate_inventory.py"


class CurrentLawInventoryTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(INVENTORY.read_text(encoding="utf-8"))
        self.acts = {act["id"]: act for act in self.data["acts"]}

    def test_inventory_is_current_laws_only(self):
        self.assertEqual(self.data["scope"], "current_electoral_laws_only")
        self.assertIs(self.data["inventory_is_complete"], False)

    def test_both_jurisdictions_are_present(self):
        self.assertEqual({a["jurisdiction"] for a in self.data["acts"]}, {"federal", "tver"})

    def test_repealed_1994_local_referendum_law_is_excluded(self):
        self.assertNotIn("tver-local-referendum-law-1994", self.acts)

    def test_current_local_referendum_law_is_2018_act(self):
        act = self.acts["tver-local-referendum-law-70-zo-2018"]
        self.assertEqual(act["citation"], "Закон Тверской области от 10.12.2018 № 70-ЗО")

    def test_regional_and_local_referendum_laws_are_distinct(self):
        regional = self.acts["tver-referendum-law-26-zo-2007"]
        local = self.acts["tver-local-referendum-law-70-zo-2018"]
        self.assertNotEqual(regional["id"], local["id"])
        self.assertIn("референдуме Тверской области", regional["title"])
        self.assertIn("местном референдуме", local["title"])

    def test_no_drafts_or_repealed_acts_are_registered(self):
        ids = set(self.acts)
        self.assertNotIn("tver-58-zo-2026", ids)
        self.assertNotIn("tver-local-referendum-law-1994", ids)

    def test_official_portal_urls_reject_nonstandard_and_malformed_ports(self):
        self.assertTrue(valid_portal_url("https://pravo.gov.ru:443/proxy/ips/?nd=117032849"))
        self.assertFalse(valid_portal_url("https://pravo.gov.ru:8443/proxy/ips/?nd=117032849"))
        self.assertFalse(valid_portal_url("https://pravo.gov.ru:not-a-port/proxy/ips/?nd=117032849"))
        self.assertFalse(valid_portal_url("http://pravo.gov.ru/proxy/ips/?nd=117032849"))

    def test_all_sources_are_official_portal_urls(self):
        for act in self.data["acts"]:
            host = urlparse(act["official_portal_locator"]["url"]).hostname
            self.assertIn(host, {"pravo.gov.ru", "publication.pravo.gov.ru"})
        for doc in self.data["revision_publications"]:
            host = urlparse(doc["url"]).hostname
            self.assertEqual(host, "publication.pravo.gov.ru")

    def test_revision_documents_point_to_current_acts(self):
        ids = set(self.acts)
        for doc in self.data["revision_publications"]:
            self.assertIn(doc["parent_act_id"], ids)

    def test_tver_code_export_is_recorded_with_http_provenance(self):
        locator = self.acts["tver-code-20-zo-2003"]["official_portal_locator"]
        self.assertEqual(locator["status"], "direct_locator")
        self.assertEqual(
            locator["user_confirmed_export_url"],
            "http://pravo.gov.ru/proxy/ips/?savertf=&nd=117032849&page=all",
        )
        self.assertEqual(locator["export_transport_security"], "unencrypted_http")

    def test_67fz_locator_is_confirmed_from_user_provided_official_export(self):
        locator = self.acts["fz-67-2002"]["official_portal_locator"]
        self.assertEqual(locator["url"], "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507")
        self.assertEqual(locator["status"], "direct_locator")
        self.assertEqual(
            locator["user_confirmed_export_url"],
            "http://pravo.gov.ru/proxy/ips/?savertf=&nd=102076507&page=all",
        )
        self.assertEqual(locator["export_transport_security"], "unencrypted_http")
        self.assertIn("261-ФЗ", locator["note"])
        self.assertEqual(
            self.acts["fz-20-2003-gas-vybory"]["official_portal_locator"]["status"],
            "direct_locator",
        )

    def test_67fz_latest_known_amendment_has_exact_portal_record(self):
        act = self.acts["fz-67-2002"]
        amendment = act["latest_known_official_amendment"]
        self.assertEqual(amendment["citation"], "Федеральный закон от 26.07.2026 № 261-ФЗ")
        self.assertEqual(amendment["publication_number"], "0001202607260020")
        self.assertEqual(amendment["publication_date"], "2026-07-26")
        self.assertEqual(amendment["changed_provisions"], ["статья 35", "статья 38"])
        self.assertEqual(amendment["text_status"], "not_archived")

        record = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "federal-67fz-amendment-261fz-2026"
        )
        self.assertEqual(record["parent_act_id"], "fz-67-2002")
        self.assertEqual(record["url"], "https://publication.pravo.gov.ru/document/0001202607260020")

    def test_lean_inventory_uses_the_confirmed_67fz_locator(self):
        act = self.acts["fz-67-2002"]
        lean_inventory = (ROOT / "RFElectionLaw" / "Inventory.lean").read_text(encoding="utf-8")

        self.assertEqual(
            act["official_portal_locator"]["url"],
            "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507",
        )
        self.assertIn(
            'officialPortalUrl := some "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507"',
            lean_inventory,
        )
        self.assertNotIn("nd=102074279", lean_inventory)

    def test_lean_registers_are_generated_from_canonical_json(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "generate_lean_registers.py"), "--check"],
            cwd=ROOT, capture_output=True, text=True, check=False
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_pending_tver_regional_referendum_has_no_exact_lean_url(self):
        lean_inventory = (ROOT / "RFElectionLaw" / "Inventory.lean").read_text(
            encoding="utf-8"
        )
        start = lean_inventory.index("def tverRegionalReferendum")
        end = lean_inventory.index("def tverLocalReferendum")
        regional_record = lean_inventory[start:end]
        self.assertIn("officialPortalUrl := none", regional_record)
        self.assertIn("locatorStatus := .exactDocumentLocatorPending", regional_record)
        self.assertNotIn("6900201812110004", regional_record)

    def test_duplicate_direct_official_locators_are_rejected(self):
        data = json.loads(json.dumps(self.data))
        acts = {act["id"]: act for act in data["acts"]}
        regional = acts["tver-referendum-law-26-zo-2007"]["official_portal_locator"]
        local = acts["tver-local-referendum-law-70-zo-2018"]["official_portal_locator"]
        regional["status"] = "direct_locator"
        regional["url"] = local["url"]
        errors = validate(data)
        self.assertTrue(any("duplicates the direct official locator" in error for error in errors))

    def test_exact_official_locators_are_recorded(self):
        for act_id in (
            "fz-19-2003",
            "fz-20-2014-gd",
            "fkz-5-2004-referendum",
            "fz-414-2021",
            "fz-67-2002",
            "tver-code-20-zo-2003",
        ):
            self.assertEqual(
                self.acts[act_id]["official_portal_locator"]["status"],
                "direct_locator",
            )

    def test_only_2007_tver_referendum_still_needs_exact_locator(self):
        pending = [
            act["id"] for act in self.data["acts"]
            if act["official_portal_locator"]["status"] == "exact_document_locator_pending"
        ]
        self.assertEqual(set(pending), {"tver-referendum-law-26-zo-2007"})

    def test_tver_2018_local_referendum_locator_matches_official_publication(self):
        locator = self.acts["tver-local-referendum-law-70-zo-2018"]["official_portal_locator"]
        self.assertEqual(locator["status"], "direct_locator")
        self.assertEqual(locator["publication_number"], "6900201812110004")
        self.assertEqual(locator["url"], "https://publication.pravo.gov.ru/Document/View/6900201812110004")

    def test_permitted_reference_sources_are_limited_to_three_providers(self):
        for url in (
            "https://publication.pravo.gov.ru/document/0001202605020015",
            "https://www.consultant.ru/document/cons_doc_LAW_533418/",
            "https://storage.consultant.ru/site20/202605/02/130-fz.pdf",
            "https://base.garant.ru/16310426/",
            "https://www.garant.ru/",
        ):
            self.assertTrue(is_permitted_legal_source_url(url), url)
        for url in (
            "https://www.gb-dnr.ru/normative-base/detail/2763",
            "https://www.zsto.ru/activity/legislation/",
            "https://projects.tverlib.ru/vibory/zakonodatelnaya_sistema/1/04_1.pdf",
            "https://www.lawmix.ru/zakonodatelstvo/662315",
            "https://search.rsl.ru/ru/record/01004553643",
        ):
            self.assertFalse(is_permitted_legal_source_url(url), url)

    def test_tver_26zo_reference_locator_is_garant_not_official_publication(self):
        act = self.acts["tver-referendum-law-26-zo-2007"]
        reference = act["permitted_reference_locator"]
        self.assertEqual(reference["provider"], "garant.ru")
        self.assertEqual(reference["url"], "https://base.garant.ru/16310426/")
        self.assertEqual(legal_source_provider(reference["url"]), "garant.ru")
        self.assertEqual(reference["status"], "reference_found_current_body_not_consolidated")
        self.assertEqual(reference["body_revision_as_of"], "2017-07-18")
        self.assertEqual(
            act["official_portal_locator"]["status"],
            "exact_document_locator_pending",
        )

    def test_inventory_snapshot_is_refreshed(self):
        self.assertEqual(self.data["inventory_as_of"], "2026-12-23")

    def test_67fz_130fz_is_recorded_without_displacing_latest_261fz(self):
        act = self.acts["fz-67-2002"]
        self.assertEqual(
            act["latest_known_official_amendment"]["citation"],
            "Федеральный закон от 26.07.2026 № 261-ФЗ",
        )
        record = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "federal-67fz-amendment-130fz-2026"
        )
        self.assertEqual(record["parent_act_id"], "fz-67-2002")
        self.assertEqual(record["citation"], "Федеральный закон от 02.05.2026 № 130-ФЗ")
        self.assertEqual(record["publication_number"], "0001202605020015")
        self.assertEqual(
            record["url"],
            "https://publication.pravo.gov.ru/document/0001202605020015",
        )
        self.assertEqual(record["text_status"], "not_archived")

    def test_tver_code_39zo_garant_excerpt_is_recorded_without_claiming_full_text(self):
        record = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "tver-code-amendment-39-zo-2025"
        )
        self.assertEqual(record["parent_act_id"], "tver-code-20-zo-2003")
        self.assertEqual(record["publication_number"], "6900202507020003")
        self.assertEqual(record["publication_date"], "2025-07-02")
        self.assertEqual(record["permitted_reference_provider"], "garant.ru")
        self.assertEqual(record["permitted_reference_url"], "https://base.garant.ru/412272442/")
        self.assertEqual(record["text_status"], "permitted_reference_excerpt_retrieved_not_archived")
        self.assertEqual(record["permitted_reference_excerpt_audit_path"], "data/tver_code_2025_2026_recent_amendments_audit.json")
        coverage = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))
        code = next(item for item in coverage["acts"] if item["act_id"] == "tver-code-20-zo-2003")
        self.assertEqual(code["stage"], "locator_recorded")

    def test_tver_code_58zo_article_excerpt_is_recorded_without_claiming_full_text(self):
        record = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "tver-code-amendment-58-zo-2026"
        )
        self.assertEqual(record["publication_number"], "6900202611100014")
        self.assertEqual(record["permitted_reference_provider"], "garant.ru")
        self.assertEqual(record["permitted_reference_url"], "https://base.garant.ru/415251283/")
        self.assertEqual(record["text_status"], "permitted_reference_excerpt_retrieved_not_archived")
        self.assertEqual(record["permitted_reference_retrieval_status"], "partial GARANT Article 1 search excerpt retrieved; full article page not retrieved")
        self.assertEqual(
            record["permitted_reference_excerpt_audit_path"],
            "data/tver_code_58zo_article1_excerpt_audit.json",
        )
        coverage = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))
        code = next(item for item in coverage["acts"] if item["act_id"] == "tver-code-20-zo-2003")
        self.assertEqual(code["stage"], "locator_recorded")

    def test_tver_58zo_excerpt_audit_does_not_claim_complete_wording_or_apply_operations(self):
        audit = json.loads(
            (ROOT / "data" / "tver_code_58zo_article1_excerpt_audit.json")
            .read_text(encoding="utf-8")
        )
        self.assertEqual(audit["provider"], "garant.ru")
        self.assertEqual(
            audit["retrieval_status"],
            "partial_article1_excerpt_retrieved_full_page_not_retrieved",
        )
        self.assertEqual(audit["legal_review"]["two_target_articles_confirmed"], [32, 34])
        self.assertTrue(audit["legal_review"]["item_1_semantic_summary_available"])
        self.assertTrue(audit["legal_review"]["item_2_semantic_summary_partial"])
        self.assertFalse(audit["legal_review"]["exact_wording_archived"])
        self.assertFalse(audit["legal_review"]["operations_applied_to_code_modules"])
        self.assertFalse(audit["legal_review"]["current_code_consolidation_proven"])
        self.assertEqual(audit["operations"][0]["target_article"], 32)
        self.assertEqual(audit["operations"][1]["target_article"], 34)
        self.assertFalse(audit["operations"][0]["exact_wording_archived"])
        self.assertFalse(audit["operations"][1]["exact_wording_archived"])

    def test_tver_referendum_2022_and_2023_official_publication_pdfs_are_archived(self):
        expected = {
            "tver-referendum-amendment-26-zo-2022": (
                "https://base.garant.ru/404989323/",
                "6900202207130015",
                "2022-07-13",
            ),
            "tver-referendum-amendment-83-zo-2023": (
                "https://base.garant.ru/408284405/",
                "6900202312260001",
                "2023-12-26",
            ),
        }
        expected_official = {
            "tver-referendum-amendment-26-zo-2022": (
                "sources/tver/2022-26-ZO.pdf",
                "sources/tver/2022-26-ZO.manifest.json",
                "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
                277730,
                5,
            ),
            "tver-referendum-amendment-83-zo-2023": (
                "sources/tver/2023-83-ZO.pdf",
                "sources/tver/2023-83-ZO.manifest.json",
                "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
                273679,
                3,
            ),
        }
        for act_id, (url, publication_number, effective_on) in expected.items():
            record = next(
                item for item in self.data["revision_publications"]
                if item["id"] == act_id
            )
            self.assertEqual(record["permitted_reference_provider"], "garant.ru")
            self.assertEqual(record["permitted_reference_url"], url)
            self.assertEqual(record["text_status"], "official_publication_archived_transport_unverified")
            self.assertEqual(record["permitted_reference_retrieval_status"], "GARANT act metadata cross-check; full text independently archived from official pravo.gov.ru publication PDF")
            self.assertEqual(record["metadata_review"]["publication_number"], publication_number)
            self.assertEqual(record["metadata_review"]["effective_on"], effective_on)
            self.assertEqual(record["official_publication_provider"], "pravo.gov.ru")
            self.assertEqual(
                record["official_publication_url"],
                f"https://publication.pravo.gov.ru/Document/View/{publication_number}",
            )
            self.assertEqual(
                record["official_publication_transport_authenticated"],
                False,
            )
            archive_path, manifest_path, digest, byte_length, page_count = expected_official[act_id]
            self.assertEqual(record["official_publication_archive_path"], archive_path)
            self.assertEqual(record["official_publication_manifest_path"], manifest_path)
            self.assertEqual(record["official_publication_sha256"], digest)
            self.assertEqual(record["official_publication_byte_length"], byte_length)
            self.assertEqual(record["official_publication_page_count"], page_count)
            self.assertEqual(record["official_publication_retrieval_transport"], "http")
            self.assertEqual(
                record["official_publication_retrieval_url"],
                f"http://publication.pravo.gov.ru/File/Pdf?eoNumber={publication_number}",
            )

    def test_tver_75zo_garant_reference_is_separate_from_legacy_http_archive(self):
        parent = self.acts["tver-referendum-law-26-zo-2007"]
        latest = parent["latest_known_official_amendment"]
        self.assertEqual(latest["text_status"], "permitted_reference_locator_found_not_archived")
        self.assertEqual(latest["permitted_reference_provider"], "garant.ru")
        self.assertEqual(latest["permitted_reference_url"], "https://base.garant.ru/415443089/")
        self.assertEqual(
            latest["legacy_archive"]["source_policy_status"],
            "legacy_http_copy_excluded_from_current_normative_evidence",
        )
        self.assertFalse(latest["legacy_archive"]["tls_authenticated"])

        revision = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "tver-referendum-amendment-75-zo-2026"
        )
        self.assertEqual(revision["text_status"], "permitted_reference_locator_found_not_archived")
        self.assertEqual(revision["permitted_reference_provider"], "garant.ru")
        self.assertEqual(revision["permitted_reference_url"], "https://base.garant.ru/415443089/")
        self.assertFalse(revision["legacy_archive"]["tls_authenticated"])

    def test_tver_code_19zo_garant_locator_is_not_mislabeled_as_retrieved_text(self):
        record = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "tver-code-amendment-19-zo-2018"
        )
        self.assertEqual(record["permitted_reference_provider"], "garant.ru")
        self.assertEqual(record["permitted_reference_url"], "https://base.garant.ru/47471288/")
        self.assertEqual(record["text_status"], "permitted_reference_locator_found_text_not_retrieved")
        self.assertEqual(record["permitted_reference_retrieval_status"], "not_retrieved_by_web_or_fetch_tool")

    def test_legacy_committee_audit_is_quarantined_from_current_evidence(self):
        audit = json.loads(
            (ROOT / "data" / "tver_referendum_26_zo_legislative_activity_audit.json")
            .read_text(encoding="utf-8")
        )
        self.assertEqual(
            audit["source_policy_status"],
            "legacy_excluded_from_new_normative_evidence",
        )
        regional = self.acts["tver-referendum-law-26-zo-2007"]
        self.assertEqual(
            regional["official_portal_locator"]["status"],
            "exact_document_locator_pending",
        )

    def test_tver_2018_electoral_code_amendment_has_garant_reference(self):
        record = next(
            item for item in self.data["revision_publications"]
            if item["id"] == "tver-code-amendment-19-zo-2018"
        )
        self.assertEqual(record["parent_act_id"], "tver-code-20-zo-2003")
        self.assertEqual(record["publication_number"], "6900201805110003")
        self.assertEqual(record["permitted_reference_provider"], "garant.ru")
        self.assertEqual(record["permitted_reference_url"], "https://base.garant.ru/47471288/")
        self.assertEqual(record["text_status"], "permitted_reference_locator_found_text_not_retrieved")
        self.assertEqual(record["permitted_reference_retrieval_status"], "not_retrieved_by_web_or_fetch_tool")

    def test_tver_electoral_code_consultantplus_current_text_locator_is_not_treated_as_archived(self):
        code = next(
            item for item in self.data["acts"]
            if item["id"] == "tver-code-20-zo-2003"
        )
        self.assertEqual(len(code["additional_permitted_reference_locators"]), 1)
        locator = code["additional_permitted_reference_locators"][0]
        self.assertEqual(locator["provider"], "consultant.ru")
        self.assertEqual(locator["document_database"], "RLAW436")
        self.assertEqual(locator["document_number"], "137256")
        self.assertEqual(locator["displayed_edition_as_of"], "2026-11-09")
        self.assertEqual(
            locator["url"],
            "https://www.consultant.ru/regbase/cgi/online.cgi?req=doc%3Bbase%3DRLAW436%3Bn%3D137256",
        )
        self.assertFalse(locator["exact_text_retrieved"])
        self.assertIsNone(locator["byte_archive"])
        coverage = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))
        record = next(
            item for item in coverage["acts"]
            if item["act_id"] == "tver-code-20-zo-2003"
        )
        self.assertEqual(record["stage"], "locator_recorded")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])

    def test_tver_electoral_code_garant_parent_and_58zo_text_are_recorded(self):
        act = self.acts["tver-code-20-zo-2003"]
        self.assertEqual(act["permitted_reference_locator"]["provider"], "garant.ru")
        self.assertEqual(act["permitted_reference_locator"]["url"], "https://base.garant.ru/16303420/")
        self.assertEqual(act["permitted_reference_locator"]["body_revision_as_of"], "2017-05-26")
        self.assertEqual(act["permitted_reference_locator"]["amendment_history_as_of"], "2026-06-16")
        self.assertEqual(
            act["permitted_reference_locator"]["status"],
            "reference_found_current_body_not_consolidated",
        )
        audit = json.loads(
            (ROOT / "data" / "tver_electoral_code_20_zo_source_audit.json")
            .read_text(encoding="utf-8")
        )
        self.assertEqual(audit["conclusion"]["later_amendment_58zo_text_found"], True)
        self.assertEqual(audit["conclusion"]["later_amendment_58zo_targets"], [32, 34])
        self.assertEqual(audit["sources"][0]["observations"]["body_change_list_includes_through"], "2017-05-26")
        latest = next(item for item in audit["sources"] if item["source_id"] == "garant-electoral-code-amendment-58zo-2026")
        self.assertEqual(latest["article_1_url"], "https://base.garant.ru/415251283/1cafb24d049dcd1e7707a22d98e9858f/")
        self.assertEqual(latest["target_articles"], [32, 34])
        self.assertEqual(latest["operation_count"] if "operation_count" in latest else len(latest["operations"]), 2)
        self.assertEqual(audit["conclusion"]["current_consolidated_code_proven"], False)
        self.assertEqual(audit["conclusion"]["coverage_stage"], "locator_recorded")

    def test_inventory_validator_passes(self):
        result = subprocess.run(
            [sys.executable, str(VALIDATOR)],
            cwd=ROOT, capture_output=True, text=True, check=False
        )
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
