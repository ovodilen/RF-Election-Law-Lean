from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
import unittest
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_local_referendum_articles31_40_metadata.json"
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.manifest.json"
LEAN = ROOT / "RFElectionLaw/TverLocalReferendum/Articles31_40.lean"
SOURCE_SHA = "7146502fb7adf52e6e054607af5b3c4e814f6b512d03c3d4a1fc5d7a020cf9e7"
HTML_SHA = "0ddfaf8e748689cfe0a2f5d9650d8b8c5dfd6cad29c0599e1dcd2c253c93b819"
ARTICLE_RE = re.compile(
    r"^Статья\s+([0-9]+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$",
    re.I,
)


def canonical_label(raw: str) -> str:
    match = re.fullmatch(r"([0-9]+)([⁰¹²³⁴⁵⁶⁷⁸⁹]+)", raw)
    return match.group(1) + "." + match.group(2).translate(
        str.maketrans("⁰¹²³⁴⁵⁶⁷⁸⁹", "0123456789")
    ) if match else raw


def source_blocks() -> list[str]:
    message = BytesParser(policy=policy.default).parsebytes(SOURCE.read_bytes())
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    sys.path.insert(0, str(ROOT / "tools"))
    from parse_official_export import BlockTextParser

    parser = BlockTextParser()
    html_text = part.get_payload(decode=True).decode(
        part.get_content_charset() or "windows-1251", errors="strict"
    )
    parser.feed(html_text)
    parser.close()
    return [item["text"] for item in parser.blocks]


class TverLocalReferendumArticles31To40Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_local_referendum_articles31_40_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.blocks = source_blocks()

    def test_exact_source_and_payload_hashes(self):
        raw = SOURCE.read_bytes()
        manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
        self.assertEqual(len(raw), 456_740)
        self.assertEqual(hashlib.sha256(raw).hexdigest(), SOURCE_SHA)
        self.assertEqual(manifest["source_byte_length"], len(raw))
        self.assertEqual(manifest["source_sha256"], SOURCE_SHA)
        message = BytesParser(policy=policy.default).parsebytes(raw)
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        html_bytes = part.get_payload(decode=True)
        self.assertEqual(len(html_bytes), 449_834)
        self.assertEqual(hashlib.sha256(html_bytes).hexdigest(), HTML_SHA)
        self.assertEqual(manifest["html_payload_sha256"], HTML_SHA)

    def test_article_range_matches_every_source_heading_including_insertions(self):
        source_labels = []
        for block in self.blocks:
            match = ARTICLE_RE.match(block)
            if not match:
                continue
            label = canonical_label(match.group(1))
            number = int(re.match(r"^\d+", label).group(0))
            if 31 <= number <= 40:
                source_labels.append(label)
        actual = [article["article_label"] for article in self.data["articles"]]
        self.assertEqual(actual, source_labels)
        self.assertEqual(len(actual), len(set(actual)))
        self.assertTrue({str(n) for n in range(31, 41)}.issubset(set(actual)))
        for article in self.data["articles"]:
            self.assertTrue(article["article_title"].strip())
            self.assertEqual(
                article["article_number"],
                int(re.match(r"^\d+", article["article_label"]).group(0)),
            )
            self.assertEqual(
                article["article_key"],
                re.sub(r"[^0-9A-Za-z_]", "_", article["article_label"]),
            )

    def test_every_body_source_block_has_exactly_one_owner(self):
        for article in self.data["articles"]:
            assigned = (
                [item["source_block_index"] for item in article["provisions"]]
                + [item["source_block_index"] for item in article["editorial_notes"]]
                + [
                    index
                    for item in article["structural_headings"]
                    for index in item.get("source_block_indices", [item["source_block_index"]])
                ]
            )
            expected = list(range(
                article["heading_source_block_index"] + 1,
                article["heading_source_block_index"] + 1 + article["source_block_count"],
            ))
            self.assertEqual(sorted(assigned), expected, article["article_label"])
            self.assertEqual(len(assigned), len(set(assigned)), article["article_label"])
            for item in [*article["provisions"], *article["editorial_notes"]]:
                self.assertEqual(self.blocks[item["source_block_index"]], item["text"])

    def test_provision_identity_parentage_and_status_are_consistent(self):
        for article in self.data["articles"]:
            ids = [item["provision_id"] for item in article["provisions"]]
            self.assertEqual(len(ids), len(set(ids)), article["article_label"])
            id_set = set(ids)
            for item in article["provisions"]:
                if item["parent_id"] is not None:
                    self.assertIn(item["parent_id"], id_set, item["provision_id"])
                if item["status"] != "active":
                    self.assertIsNone(item["norm_kind"], item["provision_id"])
                    self.assertIsNone(item["who"], item["provision_id"])
        self.assertEqual(
            self.data["counts"]["provision_count"],
            sum(len(article["provisions"]) for article in self.data["articles"]),
        )
        self.assertEqual(
            self.data["counts"]["source_block_count"],
            sum(article["source_block_count"] for article in self.data["articles"]),
        )

    def test_article_status_register_keeps_repealed_and_active_headings(self):
        path = ROOT / "results/tver-local-referendum-70-zo-articles31-40-article-status.jsonl"
        rows = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
        self.assertEqual(
            [row["article_label"] for row in rows],
            [article["article_label"] for article in self.data["articles"]],
        )
        for row, article in zip(rows, self.data["articles"]):
            self.assertEqual(row["status"], article["article_status"])
            if row["status"] == "repealed":
                self.assertIsNotNone(row["repeal_evidence"])

    def test_lean_names_are_unique_and_cover_all_articles(self):
        lean = LEAN.read_text(encoding="utf-8")
        keys = [article["article_key"] for article in self.data["articles"]]
        self.assertEqual(len(keys), len(set(keys)))
        for key in keys:
            self.assertIn(f"tverLocalReferendumArticle{key}Coverage", lean)
        self.assertIn("tverLocalReferendumArticles31_40_valid", lean)
        self.assertIn("tverLocalReferendumArticles31_40SourceBlockCount_exact", lean)

    def test_provenance_and_coverage_are_not_overclaimed(self):
        self.assertFalse(self.data["current_edition_proven"])
        self.assertFalse(self.data["legal_interpretation_proven"])
        self.assertEqual(
            self.data["source"]["coverage_effect"],
            "none; act coverage remains locator_recorded",
        )
        self.assertEqual(
            self.data["edition"]["snapshot_last_amendment_listed"],
            "Закон Тверской области от 25.12.2023 № 84-ЗО",
        )
        coverage = json.loads((ROOT / "data/coverage.json").read_text(encoding="utf-8"))
        record = next(
            item for item in coverage["acts"]
            if item["act_id"] == "tver-local-referendum-law-70-zo-2018"
        )
        self.assertEqual(record["stage"], "locator_recorded")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])
        self.assertIsNone(record["lean_module"])

    def test_outputs_are_deterministic(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_local_referendum_articles31_40_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        paths = [
            LEAN,
            META,
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-rules.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-rules.csv",
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-editorial-notes.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-structural-headings.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-article-status.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-amendment-impact.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles31-40-summary.json",
        ]
        for path in paths:
            self.assertTrue(path.exists(), str(path))
        summary = json.loads(paths[-1].read_text(encoding="utf-8"))
        self.assertEqual(summary["counts"]["article_count"], len(self.data["articles"]))
        self.assertEqual(summary["package"], "articles-31-40")


if __name__ == "__main__":
    unittest.main()
