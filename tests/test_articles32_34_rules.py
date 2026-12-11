import hashlib
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_articles32_34_rules import ARTICLES, REPEALED, SOURCE_SHA256, export, load_metadata


class Articles32To34RulesTests(unittest.TestCase):
    def test_inventory_contains_all_46_nodes_in_source_order(self):
        data = load_metadata(ROOT)
        counts = {"32": 15, "33": 29, "34": 2}
        self.assertEqual(
            {article: len(data["articles"][article]) for article in counts},
            counts,
        )
        self.assertEqual(sum(counts.values()), 46)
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

    def test_all_46_quotes_are_fragments_of_archived_mhtml(self):
        data = load_metadata(ROOT)
        self.assertEqual(sum(len(rows) for rows in data["articles"].values()), 46)

    def test_only_article_32_paragraph_5_is_repealed(self):
        rows = load_metadata(ROOT)["articles"]
        repealed = {
            (article, row["provision_id"].split("/paragraph-")[-1])
            for article, provisions in rows.items()
            for row in provisions
            if row.get("status") == "repealed"
        }
        self.assertEqual(repealed, REPEALED)
        lean = (ROOT / "RFElectionLaw" / "Article32.lean").read_text(encoding="utf-8")
        self.assertNotIn("def article32NormP5 :", lean)

    def test_article_33_deadlines_and_periods_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article33.lean").read_text(encoding="utf-8")
        for declaration in (
            "article33GeneralVerificationResponseWithinDays",
            "article33IncomePropertyVerificationResponseWithinDays",
            "article33LateVerificationRequest",
            "article33ForeignAgentVerificationResponseWithinDays",
            "article33FederalNominationPeriodLongEnough",
            "article33EarlyFederalNominationPeriodLongEnough",
            "article33RegionalNominationPeriodLongEnough",
            "article33MunicipalNominationPeriodLongEnough",
            "article33RegionalOrMunicipalPeriodEndsAt18Local",
        ):
            self.assertIn(declaration, lean)

    def test_article_32_one_year_service_condition_is_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article32.lean").read_text(encoding="utf-8")
        self.assertIn("article32PriorServicePeriodSatisfied", lean)

    def test_every_active_rule_points_to_a_lean_declaration(self):
        for article in ARTICLES:
            lean = (ROOT / "RFElectionLaw" / f"Article{article}.lean").read_text(encoding="utf-8")
            for row in load_metadata(ROOT)["articles"][article]:
                if row.get("status") == "repealed":
                    continue
                suffix = row["provision_id"].split("/paragraph-")[-1]
                declaration = f"article{article}NormP{suffix.replace('.', '_')}"
                self.assertIn(declaration, lean, row["provision_id"])
            self.assertIn(f"article{article}Coverage_complete", lean)
            self.assertIn(f"article{article}Coverage_valid", lean)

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
                ROOT / "data" / "article32_34_metadata.json",
                root / "data" / "article32_34_metadata.json",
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
            self.assertEqual(first["rule_count"], 46)
            self.assertEqual(first["provisional_rule_count"], 45)
            self.assertEqual(first["repealed_provision_count"], 1)
            self.assertEqual(first["coverage_effect"], "none; 67-FZ remains locator_recorded")


if __name__ == "__main__":
    unittest.main()
