import hashlib
import sys
import tempfile
import unittest
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_articles20_24_rules import ARTICLES, SOURCE_SHA256, build_rule, export, load_metadata


class Articles20To24RulesTests(unittest.TestCase):
    def test_inventory_contains_all_104_nodes_in_source_order(self):
        data = load_metadata(ROOT)
        counts = {20: 27, 21: 28, 22: 14, 23: 34, 24: 1}
        self.assertEqual({article: len(data["articles"][str(article)]) for article in counts}, counts)
        self.assertEqual(sum(counts.values()), 104)
        for article, numbers in ARTICLES.items():
            rows = data["articles"][str(article)]
            expected = [
                "article-24" if article == 24 else f"article-{article}/paragraph-{number}"
                for number in numbers
            ]
            self.assertEqual([row["provision_id"] for row in rows], expected)

    def test_source_digest_http_provenance_and_secondary_checks_are_explicit(self):
        data = load_metadata(ROOT)
        source = data["source"]
        self.assertEqual(source["sha256"], SOURCE_SHA256)
        self.assertEqual(source["transport_security"], "unencrypted_http")
        self.assertIs(source["server_authenticated_by_tls"], False)
        self.assertIsNone(source["source_path"])
        for article in (20, 21, 22, 23):
            rule = build_rule(article, data["articles"][str(article)][0], data)
            self.assertEqual(
                rule["current_text_cross_check"]["status"],
                "secondary_reference_cross_check_only",
            )
            self.assertEqual(
                rule["current_text_cross_check"]["edition_date_reported"], "2026-07-26"
            )
        self.assertEqual(
            build_rule(24, data["articles"]["24"][0], data)["current_text_cross_check"]["status"],
            "not_applicable_repealed_article",
        )

    def test_repository_user_copy_matches_registered_digest(self):
        source = ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
        self.assertTrue(source.is_file())
        self.assertEqual(hashlib.sha256(source.read_bytes()).hexdigest(), SOURCE_SHA256)

    def test_all_104_quotes_are_fragments_of_archived_mhtml(self):
        source = ROOT / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
        message = BytesParser(policy=policy.default).parsebytes(source.read_bytes())
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        html = part.get_payload(decode=True).decode(
            part.get_content_charset() or "windows-1251", errors="replace"
        )

        class TextOnly(HTMLParser):
            def __init__(self):
                super().__init__()
                self.parts = []

            def handle_data(self, data):
                self.parts.append(data)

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
            (article, row["provision_id"])
            for article, provisions in rows.items()
            for row in provisions
            if row.get("status") == "repealed"
        }
        self.assertEqual(
            repealed,
            {
                ("20", "article-20/paragraph-9"),
                ("22", "article-22/paragraph-3.2"),
                ("23", "article-23/paragraph-8"),
                ("24", "article-24"),
            },
        )

    def test_2026_amendment_and_critical_composition_rules_are_preserved(self):
        rows = load_metadata(ROOT)["articles"]
        article20 = rows["20"]
        p20 = next(row for row in article20 if row["provision_id"] == "article-20/paragraph-20.1")
        self.assertIn("ЕСИА", p20["what"])
        self.assertIn("ГАС", p20["what"])
        repeal20 = next(row for row in article20 if row["provision_id"] == "article-20/paragraph-9")
        self.assertIn("130-ФЗ", repeal20["quote"])
        p21 = next(row for row in rows["21"] if row["provision_id"] == "article-21/paragraph-4")
        self.assertIn("15 членов", p21["what"])
        self.assertIn("по пять", p21["what"])
        p23 = next(row for row in rows["23"] if row["provision_id"] == "article-23/paragraph-4")
        self.assertIn("10 до 14", p23["what"])

    def test_every_rule_points_to_a_lean_declaration(self):
        for article in (20, 21, 22, 23, 24):
            lean = (
                ROOT / "RFElectionLaw" / f"Article{article}.lean"
            ).read_text(encoding="utf-8")
            for row in load_metadata(ROOT)["articles"][str(article)]:
                if row.get("status") == "repealed":
                    continue
                suffix = row["provision_id"].split("/paragraph-")[-1].replace(".", "_")
                self.assertIn(f"article{article}NormP{suffix}", lean, row["provision_id"])
            self.assertIn(f"article{article}Coverage_complete", lean)
            self.assertIn(f"article{article}Coverage_valid", lean)

    def test_export_is_deterministic_and_does_not_promote_coverage(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "data").mkdir()
            (root / "results").mkdir()
            (root / "data" / "article20_24_metadata.json").write_text(
                (ROOT / "data" / "article20_24_metadata.json").read_text(encoding="utf-8"),
                encoding="utf-8",
            )
            first = export(root)
            output = {path.name: path.read_bytes() for path in (root / "results").glob("*")}
            second = export(root)
            self.assertEqual(first, second)
            self.assertEqual(
                output,
                {path.name: path.read_bytes() for path in (root / "results").glob("*")},
            )
            self.assertEqual(first["rule_count"], 104)
            self.assertEqual(first["provisional_rule_count"], 100)
            self.assertEqual(first["repealed_provision_count"], 4)
            self.assertEqual(
                first["coverage_effect"], "none; 67-FZ remains locator_recorded"
            )


if __name__ == "__main__":
    unittest.main()
