import hashlib
import json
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

from export_articles25_27_rules import ARTICLES, REPEALED, SOURCE_SHA256, export, load_metadata


class Articles25To27RulesTests(unittest.TestCase):
    def test_inventory_contains_all_95_nodes_in_source_order(self):
        data = load_metadata(ROOT)
        counts = {25: 25, 26: 36, 27: 34}
        self.assertEqual(
            {article: len(data["articles"][str(article)]) for article in counts},
            counts,
        )
        self.assertEqual(sum(counts.values()), 95)
        for article, numbers in ARTICLES.items():
            expected = [f"article-{article}/paragraph-{number}" for number in numbers]
            self.assertEqual(
                [row["provision_id"] for row in data["articles"][str(article)]],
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

    def test_all_95_quotes_are_fragments_of_archived_mhtml(self):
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

    def test_only_four_repealed_units_are_historical(self):
        rows = load_metadata(ROOT)["articles"]
        repealed = {
            (int(article), row["provision_id"].split("/paragraph-")[-1])
            for article, provisions in rows.items()
            for row in provisions
            if row.get("status") == "repealed"
        }
        self.assertEqual(repealed, REPEALED)

    def test_article_27_literal_threshold_overlap_is_preserved(self):
        rows = load_metadata(ROOT)["articles"]["27"]
        by_id = {
            row["provision_id"].split("/paragraph-")[-1]: row
            for row in rows
        }
        self.assertIn("до 1001", by_id["3.a"]["quote"])
        self.assertIn("от 1001 до 2001", by_id["3.b"]["quote"])
        self.assertIn("более 2000", by_id["3.v"]["quote"])
        lean = (ROOT / "RFElectionLaw" / "Article27.lean").read_text(encoding="utf-8")
        self.assertIn("article27_overlap_at_1001_is_preserved_in_source_wording", lean)
        self.assertIn("article27_overlap_at_2001_is_preserved_in_source_wording", lean)

    def test_2025_and_2026_amendment_context_is_retained(self):
        data = load_metadata(ROOT)
        article26_p3 = next(
            row for row in data["articles"]["26"]
            if row["provision_id"] == "article-26/paragraph-3"
        )
        self.assertIn("досрочно", article26_p3["what"])
        article27_p1 = next(
            row for row in data["articles"]["27"]
            if row["provision_id"] == "article-27/paragraph-1"
        )
        self.assertIn("голосования", article27_p1["what"])
        archive = ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
        message = BytesParser(policy=policy.default).parsebytes(archive.read_bytes())
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        html = part.get_payload(decode=True).decode(
            part.get_content_charset() or "windows-1251", errors="replace"
        )

        class VisibleText(HTMLParser):
            def __init__(self):
                super().__init__()
                self.parts = []

            def handle_data(self, value):
                if value.strip():
                    self.parts.append(value)

        visible = VisibleText()
        visible.feed(html)
        text = " ".join(" ".join(visible.parts).replace(chr(160), " ").split())
        self.assertIn("02.05.2026 № 130-ФЗ", text)
        self.assertIn("23.05.2025 № 115-ФЗ", text)

    def test_every_active_rule_points_to_a_lean_declaration(self):
        for article in ARTICLES:
            lean = (ROOT / "RFElectionLaw" / f"Article{article}.lean").read_text(
                encoding="utf-8"
            )
            for row in load_metadata(ROOT)["articles"][str(article)]:
                if row.get("status") == "repealed":
                    continue
                suffix = row["provision_id"].split("/paragraph-")[-1]
                declaration = f"article{article}NormP{suffix.replace('.', '_').replace('-', '_')}"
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
                ROOT / "data" / "article25_27_metadata.json",
                root / "data" / "article25_27_metadata.json",
            )
            first = export(root)
            output = {
                path.relative_to(root).as_posix(): path.read_bytes()
                for path in [* (root / "results").glob("*"), * (root / "RFElectionLaw").glob("Article2*.lean")]
            }
            second = export(root)
            self.assertEqual(first, second)
            self.assertEqual(
                output,
                {
                    path.relative_to(root).as_posix(): path.read_bytes()
                    for path in [* (root / "results").glob("*"), * (root / "RFElectionLaw").glob("Article2*.lean")]
                },
            )
            self.assertEqual(first["rule_count"], 95)
            self.assertEqual(first["provisional_rule_count"], 91)
            self.assertEqual(first["repealed_provision_count"], 4)
            self.assertEqual(
                first["coverage_effect"], "none; 67-FZ remains locator_recorded"
            )


if __name__ == "__main__":
    unittest.main()
