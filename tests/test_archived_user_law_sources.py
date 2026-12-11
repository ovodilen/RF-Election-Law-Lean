import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from archive_tver_amendment_pdf import PDF, source_text_status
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

    def test_inventory_text_status_matches_the_actual_transport(self):
        inventory = json.loads((ROOT / "data/inventory.json").read_text(encoding="utf-8"))
        amendment = next(
            item for item in inventory["revision_publications"]
            if item["id"] == PDF["act_id"]
        )
        self.assertEqual(amendment["text_status"], source_text_status("http"))
        self.assertEqual(
            inventory["acts"][[item["id"] for item in inventory["acts"]].index(PDF["parent_act_id"])]
            ["latest_known_official_amendment"]["text_status"],
            source_text_status("http"),
        )


if __name__ == "__main__":
    unittest.main()
