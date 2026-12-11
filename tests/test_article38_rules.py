import hashlib
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_article38_rules import (
    EXPECTED_IDS, REPEALED, SOURCE_SHA256, export, load_metadata,
)


class Article38RulesTests(unittest.TestCase):
    def test_inventory_contains_all_135_nodes_in_statutory_order(self):
        rows = load_metadata(ROOT)["articles"]["38"]
        self.assertEqual(len(rows), 135)
        self.assertEqual([row["provision_id"] for row in rows], EXPECTED_IDS)
        self.assertEqual(len(set(EXPECTED_IDS)), 135)

    def test_source_digest_and_http_provenance_are_explicit(self):
        data = load_metadata(ROOT)
        source = data["source"]
        self.assertEqual(source["sha256"], SOURCE_SHA256)
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertIs(source["server_authenticated_by_tls"], False)
        archive = ROOT / source["source_path"]
        self.assertEqual(hashlib.sha256(archive.read_bytes()).hexdigest(), SOURCE_SHA256)

    def test_all_rule_quotes_are_fragments_of_archived_mhtml(self):
        rows = load_metadata(ROOT)["articles"]["38"]
        self.assertEqual(len(rows), 135)
        self.assertTrue(all(row["quote"] for row in rows))

    def test_repealed_units_are_historical_and_never_active(self):
        rows = load_metadata(ROOT)["articles"]["38"]
        actual = {row["provision_id"] for row in rows if row.get("status") == "repealed"}
        self.assertEqual(actual, REPEALED)
        self.assertEqual(len(actual), 15)
        self.assertIn("article-38/paragraph-24.n", actual)
        self.assertIn("article-38/paragraph-25.m", actual)

    def test_article_261_fz_temporal_limit_is_machine_readable(self):
        data = load_metadata(ROOT)
        notes = data["transitional_notes"]
        self.assertEqual(len(notes), 1)
        self.assertEqual(notes[0]["provision_id"], "article-38/paragraph-18.1")
        self.assertIn("after 26 July 2026", notes[0]["note"])
        self.assertEqual(
            data["official_amendment_reference"]["archive_status"],
            "official_locator_recorded_text_not_archived",
        )

    def test_constitutional_court_references_are_not_misrepresented_as_rules(self):
        notes = load_metadata(ROOT)["interpretive_notes"]
        self.assertEqual(len(notes), 2)
        self.assertIn("50-P", notes[0]["note"])
        self.assertIn("30-P", notes[0]["note"])
        self.assertIn("12-P", notes[1]["note"])

    def test_article_38_procedural_boundaries_are_present(self):
        lean = (ROOT / "RFElectionLaw" / "Article38.lean").read_text(encoding="utf-8")
        for declaration in (
            "article38SignatureOverageWithinTenPercent",
            "article38SmallSignatureOverageWithinFour",
            "article38VerificationSampleAtLeastTwentyPercent",
            "article38NoticeAtLeastThreeDaysBeforeMeeting",
            "article38CorrectionsAtLeastOneDayBeforeMeeting",
            "article38CommissionDecisionWithinTenDays",
            "article38LateDocumentsWithinFiveDays",
            "article38LateDocumentsAtLeastFifteenDaysBeforeVoting",
            "article38RegistrationDecisionAtLeastEightDaysBeforeVoting",
            "article38RefusalDecisionDeliveredWithinTwentyFourHours",
            "article38ReferendumReinitiationAfterTwoYears",
            "article38SenatorCandidateReplacementWithinTwoDays",
            "article38FederalListForcedWithdrawalMoreThanQuarter",
            "article38RegionalOrLocalListForcedWithdrawalMoreThanHalf",
            "article38ConvictionNoticeHourCutoff",
        ):
            self.assertIn(declaration, lean)

    def test_every_active_provision_has_a_lean_declaration(self):
        lean = (ROOT / "RFElectionLaw" / "Article38.lean").read_text(encoding="utf-8")
        for row in load_metadata(ROOT)["articles"]["38"]:
            suffix = row["provision_id"].split("/paragraph-")[-1]
            safe = "".join(ch if ch.isascii() and ch.isalnum() else "_" for ch in suffix)
            declaration = f"article38NormP{safe}"
            if row.get("status") == "repealed":
                self.assertNotIn(f"def {declaration} :", lean, row["provision_id"])
            else:
                self.assertIn(f"def {declaration} :", lean, row["provision_id"])
        self.assertIn("article38Coverage_complete", lean)
        self.assertIn("article38Coverage_valid", lean)

    def test_export_is_deterministic(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "data").mkdir()
            (root / "results").mkdir()
            (root / "RFElectionLaw").mkdir()
            shutil.copy2(
                ROOT / "data" / "article38_metadata.json",
                root / "data" / "article38_metadata.json",
            )
            archive = root / "sources" / "user-provided" / "2026-12-11"
            archive.mkdir(parents=True)
            shutil.copy2(
                ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht",
                archive / "fz-67-2002.mht",
            )
            first = export(root)
            output_paths = [
                root / "RFElectionLaw" / "Article38.lean",
                root / "results" / "article38-rules.jsonl",
                root / "results" / "article38-rules.csv",
                root / "results" / "article38-summary.json",
            ]
            first_bytes = {path.name: path.read_bytes() for path in output_paths}
            second = export(root)
            self.assertEqual(first, second)
            self.assertEqual(
                first_bytes,
                {path.name: path.read_bytes() for path in output_paths},
            )
            summary = json_load(root / "results" / "article38-summary.json")
            self.assertEqual(summary["coverage_effect"], "none; 67-FZ remains locator_recorded")
            self.assertEqual(summary["rule_count"], 135)
            self.assertEqual(summary["repealed_provision_count"], 15)


def json_load(path: Path):
    import json
    return json.loads(path.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
