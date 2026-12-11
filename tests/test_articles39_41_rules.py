import hashlib
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_articles39_41_rules import (
    EXPECTED_IDS, REPEALED, SOURCE_SHA256, export, load_metadata,
)


class Articles39To41RulesTests(unittest.TestCase):
    def test_inventory_contains_all_24_nodes_in_statutory_order(self):
        data = load_metadata(ROOT)
        counts = {"39": 2, "40": 15, "41": 7}
        self.assertEqual(
            {article: len(data["articles"][article]) for article in counts},
            counts,
        )
        self.assertEqual(sum(counts.values()), 24)
        for article, expected in EXPECTED_IDS.items():
            self.assertEqual(
                [row["provision_id"] for row in data["articles"][article]],
                expected,
            )

    def test_source_digest_and_http_provenance_are_explicit(self):
        data = load_metadata(ROOT)
        source = data["source"]
        self.assertEqual(source["sha256"], SOURCE_SHA256)
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertIs(source["server_authenticated_by_tls"], False)
        archive = ROOT / source["source_path"]
        self.assertEqual(hashlib.sha256(archive.read_bytes()).hexdigest(), SOURCE_SHA256)

    def test_every_quote_is_present_in_the_archived_mhtml(self):
        data = load_metadata(ROOT)
        self.assertEqual(
            sum(len(rows) for rows in data["articles"].values()),
            24,
        )

    def test_only_article_40_paragraph_3_is_repealed(self):
        rows = [
            row
            for provisions in load_metadata(ROOT)["articles"].values()
            for row in provisions
        ]
        actual = {row["provision_id"] for row in rows if row.get("status") == "repealed"}
        self.assertEqual(actual, REPEALED)
        self.assertEqual(actual, {"article-40/paragraph-3"})

    def test_article_41_foreign_agent_rule_has_temporal_scope(self):
        data = load_metadata(ROOT)
        self.assertEqual(
            data["official_amendment_reference"]["publication_number"],
            "0001202405150026",
        )
        notes = data["transitional_notes"]
        self.assertEqual(len(notes), 1)
        self.assertEqual(notes[0]["provision_id"], "article-41/paragraph-4.1")
        self.assertIn("appointed after 15 May 2024", notes[0]["note"])
        self.assertEqual(
            data["official_amendment_reference"]["archive_status"],
            "official_locator_recorded_text_not_archived",
        )

    def test_interpretive_references_are_metadata_not_active_norms(self):
        notes = load_metadata(ROOT)["interpretive_notes"]
        self.assertEqual(len(notes), 4)
        self.assertIn("6-P", notes[0]["note"])
        self.assertIn("57-P", notes[1]["note"])
        self.assertIn("paragraph 118", notes[2]["note"])
        self.assertIn("paragraph 118", notes[3]["note"])

    def test_article_40_deadline_and_threshold_predicates_are_present(self):
        lean = (ROOT / "RFElectionLaw" / "Article40.lean").read_text(encoding="utf-8")
        self.assertIn("article40CopiesOfOrdersSubmittedWithinFiveDays", lean)
        self.assertIn("article40MunicipalCandidateServiceExemptionThresholdMet", lean)

    def test_article_41_temporal_cutoff_predicate_is_present(self):
        lean = (ROOT / "RFElectionLaw" / "Article41.lean").read_text(encoding="utf-8")
        self.assertIn("article41ForeignAgentRestrictionApplies", lean)
        self.assertIn("20240515 < appointmentDateYYYYMMDD", lean)

    def test_every_active_provision_has_a_lean_declaration(self):
        for article, rows in load_metadata(ROOT)["articles"].items():
            lean = (
                ROOT / "RFElectionLaw" / f"Article{article}.lean"
            ).read_text(encoding="utf-8")
            for row in rows:
                suffix = row["provision_id"].split("/paragraph-")[-1]
                safe = "".join(
                    ch if ch.isascii() and ch.isalnum() else "_"
                    for ch in suffix
                )
                declaration = f"article{article}NormP{safe}"
                if row.get("status") == "repealed":
                    self.assertNotIn(f"def {declaration} :", lean, row["provision_id"])
                else:
                    self.assertIn(f"def {declaration} :", lean, row["provision_id"])
            self.assertIn(f"article{article}Coverage_complete", lean)
            self.assertIn(f"article{article}Coverage_valid", lean)

    def test_export_is_deterministic(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name in ("data", "results", "RFElectionLaw"):
                (root / name).mkdir()
            shutil.copy2(
                ROOT / "data" / "articles39_41_metadata.json",
                root / "data" / "articles39_41_metadata.json",
            )
            archive = root / "sources" / "user-provided" / "2026-12-11"
            archive.mkdir(parents=True)
            shutil.copy2(
                ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht",
                archive / "fz-67-2002.mht",
            )

            first = export(root)
            output_paths = [
                *(root / "RFElectionLaw").glob("Article3*.lean"),
                *(root / "results").glob("article3*"),
                root / "results" / "articles39-41-summary.json",
            ]
            first_bytes = {path.relative_to(root).as_posix(): path.read_bytes() for path in output_paths}
            second = export(root)
            self.assertEqual(first, second)
            self.assertEqual(
                first_bytes,
                {
                    path.relative_to(root).as_posix(): path.read_bytes()
                    for path in output_paths
                },
            )
            self.assertEqual(first["rule_count"], 24)
            self.assertEqual(first["provisional_rule_count"], 23)
            self.assertEqual(first["repealed_provision_count"], 1)


if __name__ == "__main__":
    unittest.main()
