from __future__ import annotations

import hashlib
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OPERATIONS = ROOT / "data/federal_261_fz_amendment_operations.json"
ARTICLE35 = ROOT / "data/article35_37_metadata.json"
ARTICLE38 = ROOT / "data/article38_metadata.json"
INVENTORY = ROOT / "data/inventory.json"
COVERAGE = ROOT / "data/coverage.json"
SOURCE = ROOT / "sources/user-provided/2026-12-11/fz-67-2002.mht"
LEAN = ROOT / "RFElectionLaw/Amendment261FZ.lean"

SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"


def read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


class FederalLaw261FZAmendmentTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = read_json(OPERATIONS)
        cls.article35 = read_json(ARTICLE35)
        cls.article38 = read_json(ARTICLE38)
        cls.inventory = read_json(INVENTORY)
        cls.coverage = read_json(COVERAGE)
        cls.lean = LEAN.read_text(encoding="utf-8")

    def test_exactly_two_inserted_paragraphs_and_order(self):
        rows = self.data["operations"]
        self.assertEqual(len(rows), 2)
        self.assertEqual([row["item"] for row in rows], [1, 2])
        self.assertEqual(
            [row["target_provision_id"] for row in rows],
            ["article-35/paragraph-14.2-1", "article-38/paragraph-18.1"],
        )
        self.assertTrue(all(row["action"] == "add_paragraph" for row in rows))

    def test_full_quotes_match_article_metadata_and_lean_layer(self):
        rows = self.data["operations"]
        p35 = self.article35["articles"]["35"]
        p38 = self.article38["articles"]["38"]
        quote35 = next(x["quote"] for x in p35 if x["provision_id"] == rows[0]["target_provision_id"])
        quote38 = next(x["quote"] for x in p38 if x["provision_id"] == rows[1]["target_provision_id"])
        self.assertEqual(quote35, rows[0]["verbatim_text"])
        self.assertIn(quote38, rows[1]["verbatim_text"])
        for row in rows:
            self.assertIn(json.dumps(row["verbatim_text"], ensure_ascii=False), self.lean)
            self.assertIn(row["target_provision_id"], self.lean)

    def test_mhtml_hash_and_http_provenance_are_preserved(self):
        source = self.data["consolidated_text_source"]
        self.assertEqual(source["path"], "sources/user-provided/2026-12-11/fz-67-2002.mht")
        self.assertEqual(source["sha256"], SOURCE_SHA256)
        self.assertEqual(hashlib.sha256(SOURCE.read_bytes()).hexdigest(), SOURCE_SHA256)
        self.assertEqual(source["byte_length"], SOURCE.stat().st_size)
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertIs(source["server_authenticated_by_tls"], False)
        self.assertIsNone(self.article35["source"]["source_path"])
        self.assertEqual(self.article38["source"]["source_path"], source["path"])

    def test_label_and_character_normalizations_are_explicit(self):
        rows = self.data["operations"]
        self.assertEqual(rows[0]["source_label_rendered"], "14 2-1")
        self.assertEqual(rows[0]["label_normalization"], "14 2-1 => 14.2-1")
        self.assertEqual(rows[1]["source_label_rendered"], "18 1")
        self.assertEqual(rows[1]["label_normalization"], "18 1 => 18.1")
        self.assertIn("ASCII B", rows[1]["first_character_normalization"])
        self.assertIn("Cyrillic В", rows[1]["first_character_normalization"])

    def test_transition_is_limited_to_elections_appointed_after_effective_date(self):
        transition = self.data["transition"]
        self.assertEqual(transition["effective_on"], "2026-07-26")
        self.assertEqual(transition["election_appointment_condition"], "appointed_after_effective_date")
        self.assertEqual(
            transition["applies_to"],
            ["article-35/paragraph-14.2-1", "article-38/paragraph-18.1"],
        )
        self.assertIn("назначенных после дня вступления в силу", transition["rule"])
        self.assertFalse(transition["exact_article_2_text_archived"])
        self.assertEqual(transition["wording_provenance"], "secondary_cross_check_only")
        self.assertIn('effectiveDate := "2026-07-26"', self.lean)
        self.assertIn('electionAppointmentCondition := "appointed_after_effective_date"', self.lean)
        self.assertIn(json.dumps(transition["rule"], ensure_ascii=False), self.lean)

    def test_official_binary_is_not_misrepresented_as_archived(self):
        self.assertFalse(self.data["evidence"]["official_binary_archived"])
        self.assertEqual(
            self.data["official_publication"]["binary_archive_status"],
            "not_archived",
        )
        self.assertEqual(
            self.article35["official_amendment_reference"]["archive_status"],
            "official_locator_recorded_text_not_archived",
        )
        self.assertEqual(
            self.article38["official_amendment_reference"]["archive_status"],
            "official_locator_recorded_text_not_archived",
        )
        act = next(x for x in self.inventory["revision_publications"] if x["id"] == "federal-67fz-amendment-261fz-2026")
        self.assertEqual(act["text_status"], "not_archived")
        coverage = next(x for x in self.coverage["acts"] if x["act_id"] == "fz-67-2002")
        self.assertEqual(coverage["stage"], "locator_recorded")
        self.assertIsNone(coverage["official_text_artifact"])
        self.assertIsNone(coverage["lean_module"])
        self.assertIn("federalLaw261FZOfficialBinaryArchived_false", self.lean)


if __name__ == "__main__":
    unittest.main()
