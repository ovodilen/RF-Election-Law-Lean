import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from archive_tver_amendment_pdf import PDF
from verify_archived_user_law_sources import verify_existing_archive


class ArchivedUserLawSourceTests(unittest.TestCase):
    def test_all_seven_mhtml_files_remain_byte_identical_to_their_manifests(self):
        verified = verify_existing_archive(ROOT)
        self.assertEqual(len(verified), 7)

    def test_75_zo_pdf_is_archived_with_exact_pinned_bytes(self):
        raw = (ROOT / PDF["archive_path"]).read_bytes()
        self.assertEqual(len(raw), PDF["byte_length"])
        self.assertEqual(hashlib.sha256(raw).hexdigest(), PDF["sha256"])
        manifest = json.loads((ROOT / PDF["manifest_path"]).read_text(encoding="utf-8"))
        self.assertEqual(manifest["retrieval_transport"], "http")
        self.assertEqual(manifest["transport_security"], "unencrypted_http")
        self.assertEqual(manifest["server_authentication"], "not_authenticated_by_tls")

    def test_inventory_separates_garant_reference_from_legacy_http_archive(self):
        inventory = json.loads((ROOT / "data/inventory.json").read_text(encoding="utf-8"))
        amendment = next(
            item for item in inventory["revision_publications"]
            if item["id"] == PDF["act_id"]
        )
        self.assertEqual(
            amendment["text_status"],
            "permitted_reference_locator_found_not_archived",
        )
        self.assertEqual(amendment["permitted_reference_provider"], "garant.ru")
        self.assertEqual(amendment["permitted_reference_url"], "https://base.garant.ru/415443089/")
        self.assertEqual(amendment["legacy_archive"]["retrieval_transport"], "http")
        self.assertFalse(amendment["legacy_archive"]["tls_authenticated"])

        parent = next(
            item for item in inventory["acts"]
            if item["id"] == PDF["parent_act_id"]
        )
        latest = parent["latest_known_official_amendment"]
        self.assertEqual(
            latest["text_status"],
            "permitted_reference_locator_found_not_archived",
        )
        self.assertEqual(latest["permitted_reference_provider"], "garant.ru")
        self.assertEqual(latest["permitted_reference_url"], "https://base.garant.ru/415443089/")
        self.assertEqual(latest["legacy_archive"]["retrieval_transport"], "http")
        self.assertFalse(latest["legacy_archive"]["tls_authenticated"])


if __name__ == "__main__":
    unittest.main()
