import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data" / "tver_referendum_26_zo_consolidation_search_audit.json"
SOURCE_CHAIN_PATH = ROOT / "data" / "tver_referendum_26_zo_source_chain.json"
INVENTORY_PATH = ROOT / "data" / "inventory.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"


class TverReferendumPrimaryRetrievalRouteTests(unittest.TestCase):
    def setUp(self):
        self.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        self.source_chain = json.loads(SOURCE_CHAIN_PATH.read_text(encoding="utf-8"))
        self.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        self.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))

    def test_official_zsto_search_interface_is_only_a_discovery_route(self):
        source = next(
            item for item in self.audit["sources"]
            if item["source_id"] == "zsto-official-legislation-search-interface"
        )
        self.assertEqual(
            source["url"],
            "https://www.zsto.ru/activity/legislation/",
        )
        self.assertEqual(
            source["source_kind"],
            "official_regional_legislative_body_document_search_interface",
        )
        self.assertEqual(
            source["observations"]["search_fields_visible"],
            ["название НПА", "дата принятия НПА", "номер НПА", "вид", "созыв", "заседание"],
        )
        self.assertIs(source["observations"]["search_form_submitted"], False)
        self.assertIs(source["observations"]["exact_2007_law_26_zo_entry_retrieved"], False)

    def test_rsl_catalogue_records_holdings_and_access_limits(self):
        source = next(
            item for item in self.audit["sources"]
            if item["source_id"] == "rsl-tver-vedomosti-serial-catalogue"
        )
        observations = source["observations"]
        self.assertEqual(observations["rsl_record_id"], "01004553643")
        self.assertEqual(observations["holdings_code"], "OG О 4-г/75")
        self.assertEqual(
            observations["fragment_order_url"],
            "https://search.rsl.ru/ru/fragment-eorder/rsl01004553643",
        )
        self.assertEqual(observations["fragment_order_service_status"], "paid")
        self.assertEqual(
            observations["fragment_order_limit"],
            "Only a short fragment can be supplied remotely; the complete original may be consulted free of charge in an RSL reading room.",
        )
        self.assertIs(observations["actual_issue_2007_17_retrieved"], False)
        self.assertIs(observations["primary_access_possible_in_reading_room"], True)

    def test_primary_retrieval_route_does_not_upgrade_locator_or_coverage(self):
        route = self.source_chain["primary_publication_retrieval_route"]
        self.assertEqual(
            route["official_locator_status_changed"],
            False,
        )
        self.assertEqual(route["coverage_stage_changed"], False)
        self.assertIs(route["exact_primary_issue_retrieved"], False)

        act = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-referendum-law-26-zo-2007"
        )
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


if __name__ == "__main__":
    unittest.main()
