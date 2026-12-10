import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from validate_coverage import is_official_portal_url, validate


class CoverageTests(unittest.TestCase):
    def setUp(self):
        self.inventory = json.loads((ROOT / "data" / "inventory.json").read_text(encoding="utf-8"))
        self.coverage = json.loads((ROOT / "data" / "coverage.json").read_text(encoding="utf-8"))

    def test_coverage_matches_all_current_laws(self):
        self.assertEqual(
            {record["act_id"] for record in self.coverage["acts"]},
            {act["id"] for act in self.inventory["acts"]},
        )

    def test_only_exact_locator_gaps_are_pending(self):
        pending = {
            record["act_id"]
            for record in self.coverage["acts"]
            if record["stage"] == "locator_pending"
        }
        self.assertEqual(
            pending,
            {
                "fz-67-2002",
                "tver-referendum-law-26-zo-2007",
                "tver-local-referendum-law-70-zo-2018",
            },
        )

    def test_no_law_is_claimed_as_archived_or_formalized(self):
        self.assertTrue(
            all(record["stage"] in {"locator_pending", "locator_recorded"}
                for record in self.coverage["acts"])
        )
        self.assertEqual(validate(self.inventory, self.coverage), [])

    def test_official_source_urls_reject_nonstandard_and_malformed_ports(self):
        self.assertTrue(is_official_portal_url("https://publication.pravo.gov.ru:443/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("https://publication.pravo.gov.ru:9443/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("https://publication.pravo.gov.ru:bad/document/0001202607260020"))
        self.assertFalse(is_official_portal_url("http://publication.pravo.gov.ru/document/0001202607260020"))

    def test_archived_text_requires_a_real_hash_and_official_source(self):
        record = self.coverage["acts"][0]
        record["stage"] = "text_archived"
        record["official_text_artifact"] = {
            "path": "missing.txt",
            "sha256": "0" * 64,
            "source_url": "https://example.com/law",
            "captured_on": "2026-12-10",
            "edition_as_of": "2026-12-10",
        }
        errors = validate(self.inventory, self.coverage)
        self.assertTrue(any("source_url must use an official portal" in error for error in errors))
        self.assertTrue(any("path does not exist" in error for error in errors))

    def test_coverage_rejects_missing_law_record(self):
        self.coverage["acts"].pop()
        self.assertTrue(any(
            "must match the current-law inventory exactly" in error
            for error in validate(self.inventory, self.coverage)
        ))


if __name__ == "__main__":
    unittest.main()
