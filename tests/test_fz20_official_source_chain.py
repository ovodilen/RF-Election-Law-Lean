from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "data/fz20_official_source_chain.json"


class FZ20OfficialSourceChainTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(REGISTRY.read_text(encoding="utf-8"))

    def test_original_publication_bibliography_is_separate_from_consolidated_text(self):
        refs = self.data["act"]["original_publication"]["references"]
        self.assertEqual(
            [(x["publication"], x["issue"], x["date"]) for x in refs],
            [
                ("Российская газета", 5, "2003-01-15"),
                ("Парламентская газета", 7, "2003-01-15"),
                ("Собрание законодательства Российской Федерации", 2, "2003-01-13"),
            ],
        )
        self.assertEqual(refs[2]["article"], 172)
        self.assertIn(self.data["official_current_text"]["capture_status"], {"pending_tls_capture", "tls_capture_verified", "capture_failed"})
        self.assertIsNone(self.data["official_current_text"]["artifact_path"])

    def test_amendment_history_contains_every_revision_cross_checked_in_garant(self):
        actual = [(x["date"], x["number"]) for x in self.data["amendment_history"]["acts"]]
        self.assertEqual(
            actual,
            [
                ("2008-12-25", "292-ФЗ"),
                ("2010-05-08", "83-ФЗ"),
                ("2011-07-11", "200-ФЗ"),
                ("2013-12-28", "396-ФЗ"),
                ("2014-03-12", "33-ФЗ"),
                ("2019-05-29", "104-ФЗ"),
                ("2022-03-14", "60-ФЗ"),
                ("2023-07-10", "287-ФЗ"),
                ("2025-05-23", "115-ФЗ"),
            ],
        )

    def test_115_fz_official_publication_locator_and_changed_articles_are_explicit(self):
        amendment = self.data["amendment_history"]["acts"][-1]
        self.assertEqual(amendment["publication_number"], "0001202505230024")
        self.assertEqual(
            amendment["official_publication_url"],
            "https://publication.pravo.gov.ru/document/0001202505230024",
        )
        self.assertEqual(amendment["amends_fz20_in_article"], 3)
        self.assertEqual(amendment["affected_articles"], [2, 6, 14, 15, 18])
        self.assertEqual(amendment["amendment_operations"], 6)
        amendment_source = self.data["amendment_115_fz"]
        self.assertEqual(amendment_source["amendment_operations"], 6)
        operations = amendment_source["amendments_to_fz20"]
        self.assertEqual([x["clause"] for x in operations], ["1", "2", "3", "4", "5(a)", "5(b)"])
        self.assertEqual([x["target_article"] for x in operations], [2, 6, 14, 15, 18, 18])
        self.assertEqual(sorted({x["target_article"] for x in operations}), [2, 6, 14, 15, 18])

    def test_115_fz_is_a_separate_published_source_record(self):
        amendment = self.data["amendment_115_fz"]
        self.assertEqual(amendment["publication_number"], "0001202505230024")
        self.assertEqual(amendment["amends_fz20_in_article"], 3)
        self.assertEqual(amendment["affected_articles"], [2, 6, 14, 15, 18])
        self.assertIn(amendment["capture_status"], {"pending_tls_capture", "tls_capture_verified", "capture_failed"})

    def test_115_fz_history_capture_state_matches_the_primary_source_record(self):
        source = self.data["amendment_115_fz"]
        history = self.data["amendment_history"]["acts"][-1]
        if source["capture_status"] == "capture_failed":
            self.assertEqual(history["publication_status"], "official_publication_tls_capture_failed")
            self.assertEqual(history["last_capture_error"], source["last_capture_error"])
        elif source["capture_status"] == "tls_capture_verified":
            self.assertEqual(history["publication_status"], "official_tls_copy_archived")
        else:
            self.assertEqual(history["publication_status"], "official_portal_publication_locator_recorded_pending_tls_capture")

    def test_current_consolidated_text_uses_official_integrated_bank_locator(self):
        source = self.data["official_current_text"]
        self.assertEqual(source["role"], "official_consolidated_current_text")
        self.assertEqual(
            source["locator"],
            "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=9&nd=102079678&intelsearch=",
        )
        self.assertEqual(source["edition_date"], "2025-05-23")
        self.assertIn(source["capture_status"], {"pending_tls_capture", "tls_capture_verified", "capture_failed"})

    def test_attempt_history_records_exact_urls_and_two_retries(self):
        expected_urls = {
            "official_current_text": "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=9&nd=102079678&intelsearch=",
            "amendment_115_fz": "https://publication.pravo.gov.ru/document/0001202505230024",
        }
        for key, url in expected_urls.items():
            attempts = self.data[key]["capture_attempts"]
            self.assertGreaterEqual(len(attempts), 1)
            latest = attempts[-1]
            self.assertEqual(latest["requested_url"], url)
            self.assertIn(latest["attempt_count"], (1, 2))
            self.assertIn(latest["result"], {"capture_failed", "tls_capture_verified"})
            if latest["result"] == "capture_failed":
                self.assertIn("timed out", latest["error"])

    def test_capture_state_and_artifact_claims_are_consistent(self):
        for key in ("official_current_text", "amendment_115_fz"):
            source = self.data[key]
            if source["capture_status"] == "tls_capture_verified":
                self.assertTrue(source["artifact_path"])
                self.assertTrue(source["manifest_path"])
                self.assertRegex(source["sha256"], r"^[0-9a-f]{64}$")
                self.assertGreater(source["byte_length"], 0)
            else:
                self.assertIsNone(source["artifact_path"])
                self.assertIsNone(source["manifest_path"])
                self.assertIsNone(source["sha256"])

    def test_2022_and_2023_amendments_have_exact_official_publication_locators_only(self):
        acts = {item["number"]: item for item in self.data["amendment_history"]["acts"]}
        self.assertEqual(acts["60-ФЗ"]["publication_number"], "0001202203140017")
        self.assertEqual(acts["60-ФЗ"]["official_publication_url"], "https://publication.pravo.gov.ru/document/0001202203140017")
        self.assertEqual(acts["287-ФЗ"]["publication_number"], "0001202307100006")
        self.assertEqual(acts["287-ФЗ"]["official_publication_url"], "https://publication.pravo.gov.ru/document/0001202307100006")
        for number in ("60-ФЗ", "287-ФЗ"):
            self.assertEqual(
                acts[number]["publication_status"],
                "official_portal_publication_locator_recorded_pending_tls_capture",
            )
            self.assertNotIn("sha256", acts[number])

    def test_older_amendments_keep_locator_and_archive_statuses_separate(self):
        acts = {item["number"]: item for item in self.data["amendment_history"]["acts"]}
        for number in ("292-ФЗ", "83-ФЗ", "200-ФЗ", "396-ФЗ", "33-ФЗ", "104-ФЗ"):
            self.assertEqual(acts[number]["publication_status"], "primary_copy_not_yet_archived")
        for number in ("60-ФЗ", "287-ФЗ"):
            self.assertEqual(
                acts[number]["publication_status"],
                "official_portal_publication_locator_recorded_pending_tls_capture",
            )
            self.assertIsNone(acts[number].get("sha256"))

    def test_user_supplied_mhtml_is_not_promoted_by_the_source_registry(self):
        self.assertTrue(any("user-supplied MHTML remains a separate provenance class" in item for item in self.data["limitations"]))


if __name__ == "__main__":
    unittest.main()
