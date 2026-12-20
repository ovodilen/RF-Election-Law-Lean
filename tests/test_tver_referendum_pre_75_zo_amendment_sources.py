from __future__ import annotations

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INVENTORY_PATH = ROOT / "data/tver_referendum_pre_75_zo_amendment_sources.json"
CHAIN_PATH = ROOT / "data/tver_referendum_26_zo_source_chain.json"
LEAN_PATH = ROOT / "RFElectionLaw/TverReferendum/PriorAmendmentEvidence.lean"

EXPECTED = [
    ("2022-07-13", "6900202207130015", 16, 6),
    ("2023-12-26", "6900202312260001", 28, 5),
]


class TverReferendumPriorAmendmentEvidenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.lean = LEAN_PATH.read_text(encoding="utf-8")

    def test_two_prior_amendments_have_verified_publication_metadata(self):
        rows = self.inventory["amendments"]
        self.assertEqual(len(rows), 2)
        actual = [
            (row["effective_on"], row["official_publication_number"],
             row["official_explanatory_source"]["printed_pages_reviewed"][0],
             len(row["verified_topic_summary"]))
            for row in rows
        ]
        self.assertEqual(actual, EXPECTED)
        self.assertTrue(all(row["official_publication_url"].startswith("http://publication.pravo.gov.ru/") for row in rows))

    def test_official_legislative_reports_are_classified_as_explanatory_only(self):
        for row in self.inventory["amendments"]:
            source = row["official_explanatory_source"]
            self.assertEqual(source["authority"], "Законодательное Собрание Тверской области")
            self.assertTrue(source["manually_reviewed_page_image"])
            self.assertEqual(source["evidence_role"], "official_legislative_explanatory_summary_not_normative_text")
            self.assertFalse(row["exact_text_status"]["full_primary_amendment_text_archived"])
            self.assertFalse(row["exact_text_status"]["article_level_operations_extracted"])

    def test_repository_records_are_metadata_cards_not_full_texts(self):
        for row in self.inventory["amendments"]:
            card = next(source for source in row["metadata_sources"] if source["kind"] == "repository_catalog_record")
            self.assertEqual(card["evidence_role"], "metadata_card_only_not_full_amendment_text")
            self.assertEqual(len(card["blob_sha"]), 40)

    def test_lean_evidence_registry_matches_json(self):
        lean_rows = re.findall(r'publicationNumber := "([^"]+)", effectiveOn := "([^"]+)", reportPage := (\d+)', self.lean)
        expected = [(row[1], row[0], str(row[2])) for row in EXPECTED]
        self.assertEqual(lean_rows, expected)
        self.assertEqual(self.lean.count("fullPrimaryTextArchived := false"), 2)
        self.assertEqual(self.lean.count("articleOperationsExtracted := false"), 2)
        self.assertIn("theorem priorAmendmentEvidenceCount_exact", self.lean)
        self.assertIn("theorem priorAmendmentAllTextsUnarchived_true", self.lean)

    def test_source_chain_keeps_current_consolidated_edition_unproven(self):
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")
        self.assertFalse(self.inventory["evidence_policy"]["consolidated_parent_law_reconstructed"])
        self.assertEqual(len(self.chain["scope_history"]["missing_amendment_layers_identified_in_75_zo_preamble"]), 2)
        self.assertTrue(any("full official-publication text of Tver Law No. 26-ZO" in item for item in self.chain["open_evidence_gaps"]))
        self.assertTrue(any("full official-publication text of Tver Law No. 83-ZO" in item for item in self.chain["open_evidence_gaps"]))


if __name__ == "__main__":
    unittest.main()
