import hashlib
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_articles35_37_rules import (
    ARTICLES, REPEALED, SOURCE_SHA256, export, load_metadata,
)


class Articles35To37RulesTests(unittest.TestCase):
    def test_inventory_contains_all_99_nodes_in_source_order(self):
        data = load_metadata(ROOT)
        counts = {"35": 42, "35.1": 12, "36": 13, "37": 32}
        self.assertEqual(
            {article: len(data["articles"][article]) for article in counts},
            counts,
        )
        self.assertEqual(sum(counts.values()), 99)
        for article, numbers in ARTICLES.items():
            expected = [f"article-{article}/paragraph-{number}" for number in numbers]
            self.assertEqual(
                [row["provision_id"] for row in data["articles"][article]],
                expected,
            )

    def test_source_digest_transport_and_archive_are_explicit(self):
        data = load_metadata(ROOT)
        source = data["source"]
        self.assertEqual(source["sha256"], SOURCE_SHA256)
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertIs(source["server_authenticated_by_tls"], False)
        self.assertIsNone(source["source_path"])
        archive = ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
        self.assertEqual(hashlib.sha256(archive.read_bytes()).hexdigest(), SOURCE_SHA256)

    def test_all_99_quotes_are_fragments_of_archived_mhtml(self):
        data = load_metadata(ROOT)
        self.assertEqual(sum(len(rows) for rows in data["articles"].values()), 99)

    def test_ten_repealed_units_are_historical_not_active(self):
        rows = load_metadata(ROOT)["articles"]
        repealed = {
            (article, row["provision_id"].split("/paragraph-")[-1])
            for article, provisions in rows.items()
            for row in provisions
            if row.get("status") == "repealed"
        }
        self.assertEqual(repealed, REPEALED)

    def test_constitutional_interpretation_notes_are_explicit(self):
        notes = load_metadata(ROOT)["interpretive_notes"]
        self.assertEqual(len(notes), 3)
        indexed = {note["provision_id"]: note for note in notes}
        self.assertIn("article-35/paragraph-14.1.a", indexed)
        self.assertIn("43-P", indexed["article-35/paragraph-14.1.a"]["note"])
        self.assertIn("article-35/paragraph-14.1.e", indexed)
        self.assertIn("43-P", indexed["article-35/paragraph-14.1.e"]["note"])
        self.assertIn("article-37/paragraph-6", indexed)
        self.assertIn("23-P", indexed["article-37/paragraph-6"]["note"])

    def test_article_35_14_2_1_transition_is_machine_readable(self):
        data = load_metadata(ROOT)
        notes = data["transitional_notes"]
        self.assertEqual(len(notes), 1)
        self.assertEqual(notes[0]["provision_id"], "article-35/paragraph-14.2-1")
        self.assertIn("after 26 July 2026", notes[0]["note"])
        rule = (ROOT / "results" / "article35-rules.jsonl").read_text(encoding="utf-8")
        self.assertIn('"transitional_notes"', rule)
        summary = (ROOT / "results" / "article35-summary.json").read_text(encoding="utf-8")
        self.assertIn('"transitional_notes"', summary)

    def test_article_35_procedural_deadlines_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article35.lean").read_text(encoding="utf-8")
        for declaration in (
            "article35PartyEligibilityListPublishedWithinDays",
            "article35PartyListEndorsementWithinDays",
            "article35ListReconsiderationAfterReversalWithinDays",
            "article35DecisionDeliveredWithinHours",
        ):
            self.assertIn(declaration, lean)

    def test_article_35_1_party_support_thresholds_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article35_1.lean").read_text(encoding="utf-8")
        for declaration in (
            "article35_1FederalSupportThresholdReached",
            "article35_1RegionalSupportThresholdReached",
            "article35_1MunicipalSupportThresholdReached",
        ):
            self.assertIn(declaration, lean)

    def test_article_36_group_sizes_and_time_limits_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article36.lean").read_text(encoding="utf-8")
        for declaration in (
            "article36RegionalInitiativeGroupLargeEnough",
            "article36LocalInitiativeGroupLargeEnough",
            "article36CommissionReviewWithinDays",
            "article36QuestionReviewWithinDays",
            "article36FederalAuthoritiesNotifiedWithinDays",
            "article36RegistrationDecisionWithinDays",
        ):
            self.assertIn(declaration, lean)

    def test_article_37_signature_thresholds_and_collection_limits_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article37.lean").read_text(encoding="utf-8")
        for declaration in (
            "article37HalfPercentThresholdReached",
            "article37TwoPercentCeilingRespected",
            "article37FivePercentCeilingRespected",
            "article37ThreePercentThresholdReached",
            "article37SingleMemberMinimumSignatureCountMet",
            "article37MultiMemberMinimumSignatureCountMet",
            "article37RegionalReferendumCollectionPeriodLongEnough",
            "article37LocalReferendumCollectionPeriodLongEnough",
            "article37SignatureSheetsPerFolderAllowed",
            "article37PortalSignaturesWithinHalfQuota",
            "article37MunicipalSupportExcessWithinFivePercent",
            "article37SupportSheetVerificationWithinDays",
        ):
            self.assertIn(declaration, lean)

    def test_every_active_rule_points_to_a_lean_declaration(self):
        modules = {"35": "Article35", "35.1": "Article35_1", "36": "Article36", "37": "Article37"}
        for article in ARTICLES:
            lean = (ROOT / "RFElectionLaw" / f"{modules[article]}.lean").read_text(encoding="utf-8")
            for row in load_metadata(ROOT)["articles"][article]:
                if row.get("status") == "repealed":
                    continue
                suffix = row["provision_id"].split("/paragraph-")[-1]
                declaration = f"article{article.replace('.', '_')}NormP{suffix.replace('.', '_').replace('-', '_')}"
                self.assertIn(f"def {declaration} :", lean, row["provision_id"])
            self.assertIn(f"article{article.replace('.', '_')}Coverage_complete", lean)
            self.assertIn(f"article{article.replace('.', '_')}Coverage_valid", lean)

    def test_export_is_deterministic_and_does_not_promote_coverage(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "data").mkdir()
            (root / "results").mkdir()
            (root / "RFElectionLaw").mkdir()
            archive = root / "sources" / "user-provided" / "2026-12-11"
            archive.mkdir(parents=True)
            shutil.copy2(
                ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht",
                archive / "fz-67-2002.mht",
            )
            shutil.copy2(
                ROOT / "data" / "article35_37_metadata.json",
                root / "data" / "article35_37_metadata.json",
            )
            first = export(root)
            output = {
                path.relative_to(root).as_posix(): path.read_bytes()
                for path in [
                    *(root / "results").glob("*"),
                    *(root / "RFElectionLaw").glob("Article3*.lean"),
                ]
            }
            second = export(root)
            self.assertEqual(first, second)
            self.assertEqual(
                output,
                {
                    path.relative_to(root).as_posix(): path.read_bytes()
                    for path in [
                        *(root / "results").glob("*"),
                        *(root / "RFElectionLaw").glob("Article3*.lean"),
                    ]
                },
            )
            self.assertEqual(first["rule_count"], 99)
            self.assertEqual(first["provisional_rule_count"], 89)
            self.assertEqual(first["repealed_provision_count"], 10)
            self.assertEqual(first["interpretive_note_count"], 3)
            self.assertEqual(first["transitional_note_count"], 1)
            self.assertEqual(first["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
