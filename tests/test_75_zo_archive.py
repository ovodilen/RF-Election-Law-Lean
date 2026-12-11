import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from archive_tver_amendment_pdf import PDF, source_text_status


class Tver75ZOArchiveMetadataTests(unittest.TestCase):
    def test_pdf_fingerprint_is_pinned(self):
        self.assertEqual(PDF["byte_length"], 1893383)
        self.assertEqual(PDF["sha256"], "f6a3d76f751f36292cf413acdf79bba0db1096ed0e8c78ecf56b0502f216bab8")

    def test_retrieval_endpoints_are_explicit_and_transport_is_tracked(self):
        self.assertEqual(PDF["file_url"], "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202612100005")
        self.assertEqual(PDF["portal_document_id"], "c0572e4a-3159-492d-bf87-3c7c47b6f393")
        self.assertEqual(PDF["official_publication_url"], "https://publication.pravo.gov.ru/Document/View/6900202612100005")

    def test_inventory_text_status_preserves_actual_transport(self):
        self.assertEqual(source_text_status("http"), "official_portal_http_pdf_archived")
        self.assertEqual(source_text_status("https"), "official_portal_https_pdf_archived")
        self.assertEqual(
            source_text_status("user_supplied"),
            "user_supplied_official_publication_pdf_archived",
        )

    def test_official_publication_locator_and_temporal_status(self):
        self.assertEqual(PDF["publication_number"], "6900202612100005")
        self.assertEqual(PDF["published_on"], "2026-12-10")
        self.assertEqual(PDF["effective_from"], "2026-12-10")
        self.assertEqual(PDF["parent_act_id"], "tver-referendum-law-26-zo-2007")
        self.assertIn("после 01.01.2028", PDF["delayed_application"])


if __name__ == "__main__":
    unittest.main()
