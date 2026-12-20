from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MATRIX = ROOT / "data/tver_referendum_75_zo_amendment_impact.json"
CHAIN = ROOT / "data/tver_referendum_26_zo_source_chain.json"

EXPECTED_LABELS = [
    "1", "2", "4", "7", "8", "9", "11", "12", "13", "14", "14¹",
    "15", "16", "17", "19", "20", "22", "24", "25", "26", "27", "28",
    "29", "30", "31", "32", "34", "35", "37", "38", "39", "40", "41",
    "42", "42.1", "44", "45", "46", "47", "50", "51", "53", "54",
]

PACKAGE_LABELS = {
    "data/tver_referendum_articles1_10_metadata.json": ["1", "2", "4", "7", "8", "9"],
    "data/tver_referendum_articles11_20_metadata.json": ["11", "12", "13", "14", "14¹", "15", "16", "17", "19", "20"],
    "data/tver_referendum_articles21_30_metadata.json": ["22", "24", "25", "26", "27", "28", "29", "30"],
    "data/tver_referendum_articles31_40_metadata.json": ["31", "32", "34", "35", "37", "38", "39", "40"],
    "data/tver_referendum_articles41_50_metadata.json": ["41", "42", "42.1", "44", "45", "46", "47", "50"],
    "data/tver_referendum_articles51_55_appendices1_2_metadata.json": ["51", "53", "54"],
}


class TverReferendum75ZOImpactTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.matrix = json.loads(MATRIX.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN.read_text(encoding="utf-8"))

    def test_all_change_items_and_article_labels_are_present_once(self):
        items = self.matrix["change_items"]
        labels = self.matrix["scope"]["article_labels"]
        self.assertEqual(len(items), 43)
        self.assertEqual([item["item"] for item in items], list(range(1, 44)))
        self.assertEqual(labels, EXPECTED_LABELS)
        self.assertEqual(len(labels), len(set(labels)))
        self.assertEqual([item["article_label"] for item in items], labels)

    def test_numeric_article_list_keeps_inserted_labels_separate(self):
        self.assertEqual(self.matrix["scope"]["article_label_count"], 43)
        self.assertEqual(self.matrix["scope"]["distinct_article_number_count"], 41)
        self.assertEqual(
            self.matrix["scope"]["distinct_article_numbers"],
            self.chain["latest_amendment"]["amended_articles_visible_in_secondary_transcription"],
        )
        self.assertIn("14¹", self.matrix["scope"]["article_labels"])
        self.assertIn("42.1", self.matrix["scope"]["article_labels"])

    def test_delayed_application_targets_article_37_parts_10_and_11(self):
        transition = self.matrix["transition"]
        self.assertEqual(transition["base_act_article"], "37")
        self.assertEqual(transition["base_act_parts"], ["10", "11"])
        self.assertIn("after 2028-01-01", transition["rule"])
        self.assertEqual(self.chain["latest_amendment"]["transition_reference_articles"], [37])
        self.assertEqual(self.chain["latest_amendment"]["transition_reference_parts"], ["10", "11"])

    def test_secondary_ocr_is_not_promoted_to_primary_verbatim_evidence(self):
        self.assertEqual(self.matrix["transcription"]["evidence_class"], "secondary_ocr_transcription")
        self.assertTrue(self.matrix["project_status"]["amendment_operations_merged_into_lean"])
        self.assertFalse(self.matrix["project_status"]["operations_applied_to_historical_base_act_modules"])
        self.assertFalse(self.matrix["project_status"]["base_law_current_edition_proven"])
        self.assertEqual(self.matrix["project_status"]["coverage_stage"], "locator_pending")
        self.assertEqual(self.matrix["effective_date"]["effective_on"], "2026-12-10")
        self.assertEqual(self.matrix["effective_date"]["status"], "resolved_by_visual_review_of_publication_copy_and_official_publication_record")
        self.assertEqual(self.matrix["primary_pdf_visual_review"]["byte_identity_to_archived_pdf"], "not_verified")
        self.assertEqual(self.chain["coverage_policy"]["current_stage"], "locator_pending")

    def test_all_existing_packages_have_corrected_impact_slices(self):
        for relative_path, expected in PACKAGE_LABELS.items():
            metadata = json.loads((ROOT / relative_path).read_text(encoding="utf-8"))
            context = metadata["amendment_context"]
            self.assertTrue(context["this_package_affected_by_amendment"])
            self.assertEqual(context["this_package_amended_article_labels_visible_in_secondary_transcription"], expected)
            self.assertEqual(context["transition_reference_articles"], [37])
            self.assertEqual(context["transition_reference_parts"], ["10", "11"])


if __name__ == "__main__":
    unittest.main()
