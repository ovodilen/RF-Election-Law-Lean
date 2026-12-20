from __future__ import annotations

import hashlib
import json
import subprocess
import sys
import unittest
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = ROOT / "data/tver_local_referendum_articles11_20_metadata.json"
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.manifest.json"
SOURCE_SHA = "7146502fb7adf52e6e054607af5b3c4e814f6b512d03c3d4a1fc5d7a020cf9e7"
HTML_SHA = "0ddfaf8e748689cfe0a2f5d9650d8b8c5dfd6cad29c0599e1dcd2c253c93b819"


def source_blocks() -> tuple[list[str], str]:
    message = BytesParser(policy=policy.default).parsebytes(SOURCE.read_bytes())
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    sys.path.insert(0, str(ROOT / "tools"))
    from parse_official_export import BlockTextParser
    parser = BlockTextParser()
    html_text = part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251")
    parser.feed(html_text)
    parser.close()
    return [item["text"] for item in parser.blocks], html_text


class TverLocalReferendumArticles11To20Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_local_referendum_articles11_20_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.blocks, cls.html_text = source_blocks()

    def article(self, label: str) -> dict:
        return next(item for item in self.data["articles"] if item["article_label"] == label)

    def test_exact_user_source_and_html_payload_hashes(self):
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

    def test_article_scope_preserves_inserted_article_14_1(self):
        self.assertEqual(
            [item["article_label"] for item in self.data["articles"]],
            ["11", "12", "13", "14", "14.1", "15", "16", "17", "18", "19", "20"],
        )
        self.assertEqual(self.article("14")["article_key"], "14")
        self.assertEqual(self.article("14.1")["article_key"], "14_1")
        self.assertEqual(self.article("14")["article_number"], 14)
        self.assertEqual(self.article("14.1")["article_number"], 14)
        self.assertIn(
            "Проведение референдума при введении режима повышенной готовности",
            self.article("14.1")["article_title"],
        )

    def test_expected_article_titles_and_article_20_repeal(self):
        expected_prefixes = {
            "11": "Сбор подписей участников референдума",
            "12": "Представление подписных листов",
            "13": "Проверка соблюдения порядка сбора подписей",
            "14": "Назначение референдума",
            "14.1": "Проведение референдума при введении режима повышенной готовности",
            "15": "Порядок составления списков участников референдума",
            "16": "Округ референдума",
            "17": "Участки референдума",
            "18": "Система и статус комиссий референдума",
            "19": "Полномочия и статус участковых комиссий",
        }
        for label, prefix in expected_prefixes.items():
            self.assertTrue(self.article(label)["article_title"].startswith(prefix), label)
        article20 = self.article("20")
        self.assertEqual(article20["article_status"], "repealed")
        self.assertIn("Утратила силу", article20["article_title"])
        self.assertEqual(article20["provisions"], [])

    def test_every_body_source_block_has_exactly_one_owner(self):
        for article in self.data["articles"]:
            assigned = (
                [item["source_block_index"] for item in article["provisions"]]
                + [item["source_block_index"] for item in article["editorial_notes"]]
                + [
                    index
                    for item in article["structural_headings"]
                    for index in (
                        item["source_block_indices"]
                        if "source_block_indices" in item
                        else [item["source_block_index"]]
                    )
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

    def test_article_11_inserted_part_5_1_and_continuation_are_kept(self):
        article11 = self.article("11")
        part = next(
            item for item in article11["provisions"]
            if item["provision_id"] == "article-11/paragraph-5-1"
        )
        self.assertEqual(part["statutory_number"], "5-1")
        continuation = next(
            item for item in article11["provisions"]
            if item["provision_id"] == "article-11/paragraph-5-1/block-1"
        )
        self.assertEqual(continuation["parent_id"], part["provision_id"])
        self.assertIn("На основании формы подписного листа", continuation["text"])
        self.assertTrue(any("Часть 5-1 дополнена" in note["text"] for note in article11["editorial_notes"]))

    def test_heading_editorial_annotations_are_exported_separately(self):
        self.assertTrue(any("В редакции Закона" in note for note in self.article("12")["heading_editorial_notes"]))
        self.assertTrue(any("В редакции Закона" in note for note in self.article("14.1")["heading_editorial_notes"]))
        output = ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-editorial-notes.jsonl"
        rows = [json.loads(line) for line in output.read_text(encoding="utf-8").splitlines() if line.strip()]
        headings = [row for row in rows if row.get("source_element") == "article_heading"]
        self.assertTrue(any(row["article_label"] == "12" for row in headings))
        self.assertTrue(any(row["article_label"] == "14.1" for row in headings))

    def test_chapter_iii_remains_a_structural_heading_before_article_15(self):
        article14_1 = self.article("14.1")
        heading = next(
            item for item in article14_1["structural_headings"]
            if item["text"].startswith("Глава III.")
        )
        self.assertIn("ОБРАЗОВАНИЕ УЧАСТКОВ РЕФЕРЕНДУМА", heading["text"])
        source_parts = [self.blocks[index] for index in heading["source_block_indices"]]
        self.assertEqual(len(source_parts), 2)
        self.assertTrue(source_parts[0].startswith("Глава III."))

    def test_article_14_1_lean_names_do_not_collide_with_article_14(self):
        lean = (ROOT / "RFElectionLaw/TverLocalReferendum/Articles11_20_And14_1.lean").read_text(encoding="utf-8")
        self.assertIn("tverLocalReferendumArticle14Coverage", lean)
        self.assertIn("tverLocalReferendumArticle14_1Coverage", lean)
        self.assertIn("tverLocalReferendumArticles11_20And14_1_valid", lean)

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
            [sys.executable, "tools/export_tver_local_referendum_articles11_20_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        paths = [
            ROOT / "RFElectionLaw/TverLocalReferendum/Articles11_20_And14_1.lean",
            META,
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-rules.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-rules.csv",
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-editorial-notes.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-structural-headings.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-article-status.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-amendment-impact.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles11-20-including-14-1-summary.json",
        ]
        for path in paths:
            self.assertTrue(path.exists(), str(path))
        summary = json.loads(paths[-1].read_text(encoding="utf-8"))
        self.assertEqual(summary["counts"]["article_count"], 11)


if __name__ == "__main__":
    unittest.main()
