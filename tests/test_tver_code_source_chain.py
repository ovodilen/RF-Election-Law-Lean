import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class TverCodeSourceChainTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.chain = json.loads(
            (ROOT / "data" / "tver_code_20_zo_source_chain.json").read_text(encoding="utf-8")
        )
        cls.manifest = json.loads(
            (
                ROOT
                / "sources"
                / "user-provided"
                / "2026-12-11"
                / "tver-code-20-zo-2003.manifest.json"
            ).read_text(encoding="utf-8")
        )
        cls.coverage = json.loads(
            (ROOT / "data" / "coverage.json").read_text(encoding="utf-8")
        )

    def test_primary_act_and_official_locators_are_recorded(self):
        act = self.chain["act"]
        self.assertEqual(act["act_id"], "tver-code-20-zo-2003")
        self.assertEqual(act["signed"], "2003-04-07")
        self.assertEqual(
            act["official_current_text_locator"],
            "https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849",
        )
        self.assertEqual(
            act["last_located_amendment"]["official_publication_number"],
            "6900202611100014",
        )

    def test_user_supplied_bytes_match_the_existing_manifest_without_claiming_official_capture(self):
        source = self.chain["source_artifacts"]["user_supplied_mhtml"]
        self.assertEqual(source["path"], self.manifest["archive_path"])
        self.assertEqual(source["byte_length"], self.manifest["source_byte_length"])
        self.assertEqual(source["sha256"], self.manifest["source_sha256"])
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertEqual(source["server_authentication"], "not_authenticated_by_tls")
        self.assertEqual(
            source["evidence_role"],
            "research_input_only_not_an_official_capture",
        )

    def test_history_snapshots_are_preserved_separately(self):
        snapshots = {
            item["snapshot_id"]: {(entry["date"], entry["number"]) for entry in item["items"]}
            for item in self.chain["amendment_history_snapshots"]
        }
        self.assertEqual(len(snapshots["2026-58-ZO-preamble"]), 35)
        self.assertEqual(len(snapshots["2025-39-ZO-preamble"]), 37)
        difference = snapshots["2025-39-ZO-preamble"] - snapshots["2026-58-ZO-preamble"]
        expected = {
            ("2012-05-28", "34-ЗО"),
            ("2013-12-19", "122-ЗО"),
            ("2019-11-06", "64-ЗО"),
            ("2022-12-23", "91-ЗО"),
            ("2023-12-25", "82-ЗО"),
        }
        self.assertEqual(difference, expected)
        recorded = {
            (item["date"], item["number"])
            for item in self.chain["history_reconciliation"][
                "present_in_2025_39_zo_preamble_but_absent_from_2026_58_zo_preamble"
            ]
        }
        self.assertEqual(recorded, expected)
        self.assertEqual(
            self.chain["history_reconciliation"]["status"],
            "preamble_difference_confirmed_operating_effects_not_reconciled",
        )

    def test_2026_amendment_is_kept_as_three_separate_operations(self):
        amendments = self.chain["2026_58_zo_amendments"]["operations"]
        self.assertEqual(
            [item["target"] for item in amendments],
            [
                "Статья 32, пункт 7-1",
                "Статья 34, пункт 7",
                "Статья 36, пункт 1-1",
            ],
        )
        self.assertEqual(
            self.chain["act"]["last_located_amendment"]["effective_from"],
            "2026-11-10",
        )

    def test_heading_preview_does_not_promote_coverage(self):
        preview = self.chain["source_artifacts"]["heading_preview"]
        self.assertEqual(preview["counts"]["article_heading_occurrences"], 117)
        self.assertEqual(preview["evidence_role"], "heading_level_preview_only")
        coverage_record = next(
            item
            for item in self.coverage["acts"]
            if item["act_id"] == "tver-code-20-zo-2003"
        )
        self.assertEqual(coverage_record["stage"], "locator_recorded")
        self.assertIsNone(coverage_record["official_text_artifact"])
        self.assertIsNone(coverage_record["structure_artifact"])
        self.assertIsNone(coverage_record["lean_module"])
        self.assertFalse(self.chain["coverage_policy"]["stage_change_in_this_package"])


if __name__ == "__main__":
    unittest.main()
