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

from export_articles28_28_1_rules import ARTICLES, REPEALED, SOURCE_SHA256, export, load_metadata


class Articles28And28_1RulesTests(unittest.TestCase):
    def test_inventory_contains_all_29_nodes_in_source_order(self):
        data = load_metadata(ROOT)
        counts = {"28": 20, "28.1": 9}
        self.assertEqual(
            {article: len(data["articles"][article]) for article in counts},
            counts,
        )
        self.assertEqual(sum(counts.values()), 29)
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

    def test_all_29_quotes_are_fragments_of_archived_mhtml(self):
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

    def test_three_repealed_paragraphs_are_history_only(self):
        rows = load_metadata(ROOT)["articles"]
        repealed = {
            (article, row["provision_id"].split("/paragraph-")[-1])
            for article, provisions in rows.items()
            for row in provisions
            if row.get("status") == "repealed"
        }
        self.assertEqual(repealed, REPEALED)
        lean = (ROOT / "RFElectionLaw" / "Article28.lean").read_text(encoding="utf-8")
        for suffix in ("5", "5_1", "6"):
            self.assertNotIn(f"def article28NormP{suffix} :", lean)

    def test_quorum_voting_and_special_opinion_properties_are_present(self):
        lean = (ROOT / "RFElectionLaw" / "Article28.lean").read_text(encoding="utf-8")
        self.assertIn("article28TwoThirdsQuorum", lean)
        self.assertIn("article28OneThirdDemand", lean)
        self.assertIn("article28CecMeetingQuorum", lean)
        self.assertIn("особое мнение", lean)

    def test_appeal_deadlines_and_exceptional_extension_are_explicit(self):
        data = load_metadata(ROOT)
        rows = {
            row["provision_id"].split("/paragraph-")[-1]: row
            for row in data["articles"]["28.1"]
        }
        self.assertIn("пятидневный срок", rows["4"]["what"])
        self.assertIn("семидневный срок", rows["4"]["what"])
        self.assertIn("30 дней", rows["5"]["what"])
        self.assertIn("не более чем на 30 дней", rows["5"]["what"])
        lean = (ROOT / "RFElectionLaw" / "Article28_1.lean").read_text(encoding="utf-8")
        self.assertIn("article28_1TransferWithinFiveDays", lean)
        self.assertIn("article28_1TransferWithinSevenDays", lean)
        self.assertIn("article28_1ExceptionalExtensionAllowed", lean)

    def test_every_active_rule_points_to_a_lean_declaration(self):
        for article, module, prefix in (
            ("28", "Article28.lean", "article28"),
            ("28.1", "Article28_1.lean", "article28_1"),
        ):
            lean = (ROOT / "RFElectionLaw" / module).read_text(encoding="utf-8")
            for row in load_metadata(ROOT)["articles"][article]:
                if row.get("status") == "repealed":
                    continue
                suffix = row["provision_id"].split("/paragraph-")[-1]
                declaration = f"{prefix}NormP{suffix.replace('.', '_')}"
                self.assertIn(declaration, lean, row["provision_id"])
            self.assertIn(f"{prefix}Coverage_complete", lean)
            self.assertIn(f"{prefix}Coverage_valid", lean)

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
                ROOT / "data" / "article28_28_1_metadata.json",
                root / "data" / "article28_28_1_metadata.json",
            )
            first = export(root)
            output = {
                path.relative_to(root).as_posix(): path.read_bytes()
                for path in [
                    * (root / "results").glob("*"),
                    * (root / "RFElectionLaw").glob("Article28*.lean"),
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
                        * (root / "RFElectionLaw").glob("Article28*.lean"),
                    ]
                },
            )
            self.assertEqual(first["rule_count"], 29)
            self.assertEqual(first["provisional_rule_count"], 26)
            self.assertEqual(first["repealed_provision_count"], 3)
            self.assertEqual(
                first["coverage_effect"], "none; 67-FZ remains locator_recorded"
            )


if __name__ == "__main__":
    unittest.main()
