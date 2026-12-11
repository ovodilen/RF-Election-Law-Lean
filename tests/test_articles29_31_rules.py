import hashlib
import shutil
import sys
import tempfile
import unittest
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_articles29_31_rules import ARTICLES, REPEALED, SOURCE_SHA256, export, load_metadata


class Articles29To31RulesTests(unittest.TestCase):
    def test_inventory_contains_all_143_nodes_in_source_order(self):
        data = load_metadata(ROOT)
        counts = {"29": 83, "30": 45, "31": 15}
        self.assertEqual(
            {article: len(data["articles"][article]) for article in counts},
            counts,
        )
        self.assertEqual(sum(counts.values()), 143)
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

    def test_all_143_quotes_are_fragments_of_archived_mhtml(self):
        archive = ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
        message = BytesParser(policy=policy.default).parsebytes(archive.read_bytes())
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        html = part.get_payload(decode=True).decode(
            part.get_content_charset() or "windows-1251", errors="replace"
        )

        class TextOnly(HTMLParser):
            def __init__(self):
                super().__init__()
                self.parts = []

            def handle_data(self, value):
                if value.strip():
                    self.parts.append(value)

        parser = TextOnly()
        parser.feed(html)
        normalize = lambda value: " ".join(value.replace(chr(160), " ").split())
        corpus = normalize(" ".join(parser.parts))
        for rows in load_metadata(ROOT)["articles"].values():
            for row in rows:
                self.assertIn(normalize(row["quote"]), corpus, row["provision_id"])

    def test_five_repealed_units_are_historical_not_active(self):
        rows = load_metadata(ROOT)["articles"]
        repealed = {
            (article, row["provision_id"].split("/paragraph-")[-1])
            for article, provisions in rows.items()
            for row in provisions
            if row.get("status") == "repealed"
        }
        self.assertEqual(repealed, REPEALED)
        for article in ("29", "30", "31"):
            lean = (ROOT / "RFElectionLaw" / f"Article{article}.lean").read_text(
                encoding="utf-8"
            )
            for repealed_article, suffix in REPEALED:
                if repealed_article == article:
                    declaration = f"article{article}NormP{suffix.replace('.', '_')}"
                    self.assertNotIn(f"def {declaration} :", lean)

    def test_article_29_constitutional_interpretation_note_is_explicit(self):
        notes = load_metadata(ROOT)["interpretive_notes"]
        self.assertEqual(len(notes), 1)
        self.assertEqual(notes[0]["provision_id"], "article-29/paragraph-1.a")
        self.assertIn("14-П", notes[0]["note"])
        self.assertIn("Constitutional Court", notes[0]["note"])
        rule = (ROOT / "results" / "article29-rules.jsonl").read_text(encoding="utf-8")
        self.assertIn("interpretive_notes", rule)

    def test_article_29_deadlines_and_replacement_cap_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article29.lean").read_text(encoding="utf-8")
        for declaration in (
            "article29AuthorityDecisionWithinOrdinaryPeriod",
            "article29AuthorityDecisionWithinCampaignPeriod",
            "article29CommissionDecisionAfterDefaultWithin",
            "article29ReplacementWithinCampaign",
            "article29PrecinctReplacementWithinMonths",
            "article29OtherReplacementWithinDays",
            "article29AdvisoryMemberReplacementAllowed",
        ):
            self.assertIn(declaration, lean)

    def test_article_30_observation_and_media_limits_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article30.lean").read_text(encoding="utf-8")
        for declaration in (
            "article30ObserversPerCommissionAllowed",
            "article30ObserverListDeadlineWithinDays",
            "article30MediaAccreditationDeadlineWithinDays",
            "article30MediaEmploymentMinimumMonths",
        ):
            self.assertIn(declaration, lean)
        rows = load_metadata(ROOT)["articles"]["30"]
        repealed = {
            row["provision_id"] for row in rows if row.get("status") == "repealed"
        }
        self.assertEqual(
            repealed,
            {"article-30/paragraph-11.a", "article-30/paragraph-11.g"},
        )

    def test_article_31_court_and_reconstitution_deadlines_are_preserved(self):
        lean = (ROOT / "RFElectionLaw" / "Article31.lean").read_text(encoding="utf-8")
        for declaration in (
            "article31OrdinaryCourtDecisionWithinDays",
            "article31CampaignCourtDecisionWithinDays",
            "article31PostCampaignPetitionWithinMonths",
            "article31OtherCommissionPetitionBeforeVote",
            "article31RepeatVoteUikPetitionBeforeVote",
            "article31TemporaryCommissionFormationWithinDays",
            "article31RegularCommissionFormationWithinMonths",
        ):
            self.assertIn(declaration, lean)

    def test_every_active_rule_points_to_a_lean_declaration(self):
        for article in ARTICLES:
            lean = (ROOT / "RFElectionLaw" / f"Article{article}.lean").read_text(
                encoding="utf-8"
            )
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
                ROOT / "data" / "article29_31_metadata.json",
                root / "data" / "article29_31_metadata.json",
            )
            first = export(root)
            output = {
                path.relative_to(root).as_posix(): path.read_bytes()
                for path in [
                    * (root / "results").glob("*"),
                    * (root / "RFElectionLaw").glob("Article2*.lean"),
                ]
            }
            second = export(root)
            self.assertEqual(first, second)
            self.assertEqual(
                output,
                {
                    path.relative_to(root).as_posix(): path.read_bytes()
                    for path in [
                        * (root / "results").glob("*"),
                        * (root / "RFElectionLaw").glob("Article2*.lean"),
                    ]
                },
            )
            self.assertEqual(first["rule_count"], 143)
            self.assertEqual(first["provisional_rule_count"], 138)
            self.assertEqual(first["repealed_provision_count"], 5)
            self.assertEqual(
                first["coverage_effect"], "none; 67-FZ remains locator_recorded"
            )


if __name__ == "__main__":
    unittest.main()
