import json
import unittest
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data" / "tver_referendum_75_zo_garant_review.json"
CHAIN_PATH = ROOT / "data" / "tver_referendum_26_zo_source_chain.json"
INVENTORY_PATH = ROOT / "data" / "inventory.json"


class TverReferendum75ZOGarantReviewTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.chain = json.loads(CHAIN_PATH.read_text(encoding="utf-8"))
        cls.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))

    def test_act_identity_and_effective_date_are_recorded_from_garant(self):
        review = self.audit["source_page_review"]
        self.assertEqual(self.audit["provider"], "garant.ru")
        self.assertEqual(self.audit["source_url"], "https://base.garant.ru/415443089/")
        self.assertEqual(review["legislative_assembly_adoption_date"], "2026-11-27")
        self.assertEqual(review["signed_date"], "2026-12-07")
        self.assertEqual(review["entry_into_force_date"], "2026-12-10")
        publication = review["official_publication"]
        self.assertEqual(publication["publication_number"], "6900202612100005")
        self.assertEqual(publication["publication_date"], "2026-12-10")
        self.assertEqual(urlparse(publication["url"]).hostname, "publication.pravo.gov.ru")

    def test_transition_summary_is_garant_evidence_not_old_ocr(self):
        transition = self.audit["transition_summary"]
        self.assertEqual(transition["provider"], "garant.ru")
        self.assertEqual(transition["base_act_article"], "37")
        self.assertEqual(transition["base_act_parts"], ["10", "11"])
        self.assertEqual(transition["appointment_cutoff"], "after 2028-01-01")
        self.assertEqual(
            transition["evidence_class"],
            "permitted_reference_page_summary_not_primary_pdf_transcription",
        )
        self.assertTrue(transition["exact_primary_wording_from_article_2_not_yet_archived"])

    def test_article_1_operations_remain_unverified_and_unapplied(self):
        article_1 = self.audit["article_1_review"]
        self.assertEqual(article_1["retrieval_status"], "not_retrieved_by_review_tool")
        self.assertIsNone(article_1["operation_count"])
        self.assertFalse(article_1["operations_transcribed"])
        self.assertEqual(self.audit["reconciliation_status"]["base_act_articles_updated"], "none")
        self.assertEqual(
            self.audit["reconciliation_status"]["prior_43_item_ledger"],
            "excluded_from_new_normative_evidence",
        )
        latest = self.chain["latest_amendment"]
        self.assertEqual(
            latest["garant_review_status"],
            "act_identity_effective_date_and_transition_summary_verified_from_garant; article_1_operations_not_retrieved",
        )
        self.assertFalse(latest["garant_review"]["operations_applied"])
        self.assertEqual(latest["garant_review"]["article_1_operations_status"], "not_retrieved")

    def test_inventory_uses_garant_reference_not_the_legacy_pdf_as_current_text(self):
        parent = next(
            item for item in self.inventory["acts"]
            if item["id"] == "tver-referendum-law-26-zo-2007"
        )
        latest = parent["latest_known_official_amendment"]
        self.assertEqual(latest["text_status"], "permitted_reference_locator_found_not_archived")
        self.assertEqual(latest["permitted_reference_provider"], "garant.ru")
        self.assertEqual(latest["permitted_reference_url"], "https://base.garant.ru/415443089/")
        self.assertFalse(latest["legacy_archive"]["tls_authenticated"])
        amendment = next(
            item for item in self.inventory["revision_publications"]
            if item["id"] == "tver-referendum-amendment-75-zo-2026"
        )
        self.assertEqual(
            amendment["text_status"],
            "permitted_reference_locator_found_not_archived",
        )
        self.assertFalse(amendment["legacy_archive"]["tls_authenticated"])


if __name__ == "__main__":
    unittest.main()
