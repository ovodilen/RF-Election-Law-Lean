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
META = ROOT / "data/tver_local_referendum_articles1_10_metadata.json"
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


class TverLocalReferendumArticles1To10Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_local_referendum_articles1_10_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.blocks, cls.html_text = source_blocks()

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

    def test_article_scope_and_titles(self):
        self.assertEqual(
            [item["article_label"] for item in self.data["articles"]],
            [str(number) for number in range(1, 11)],
        )
        self.assertEqual(
            [item["article_title"] for item in self.data["articles"]],
            [
                "Правовая основа проведения местного референдума в Тверской области",
                "Основные термины и понятия, используемые в настоящем законе",
                "Принципы проведения референдума",
                "Право граждан на участие в референдуме",
                "Вопросы референдума",
                "Обстоятельства, исключающие назначение и проведение референдума",
                "Порядок исчисления сроков, установленных настоящим законом",
                "Инициатива проведения референдума",
                "Порядок реализации инициативы проведения референдума",
                "Статус членов инициативной группы по проведению референдума и иных групп участников референдума",
            ],
        )

    def test_source_block_ownership_is_exact_and_disjoint(self):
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

    def test_repealed_part_5_of_article_4_is_preserved_as_status_not_dropped(self):
        article4 = next(item for item in self.data["articles"] if item["article_label"] == "4")
        provision = next(
            item for item in article4["provisions"]
            if item["provision_id"] == "article-4/paragraph-5"
        )
        self.assertEqual(provision["status"], "repealed")
        self.assertIn("Часть утратила силу", provision["text"])
        self.assertIsNone(provision["norm_kind"])

    def test_un_numbered_continuation_and_nested_items_keep_parent_links(self):
        article4 = next(item for item in self.data["articles"] if item["article_label"] == "4")
        continuation = next(
            item for item in article4["provisions"]
            if item["provision_id"] == "article-4/paragraph-1/block-1"
        )
        self.assertIn("независимо от пола", continuation["text"])
        self.assertEqual(continuation["parent_id"], "article-4/paragraph-1")

        article8 = next(item for item in self.data["articles"] if item["article_label"] == "8")
        numbered_items = [p for p in article8["provisions"] if p["provision_kind"] == "item"]
        self.assertEqual([p["statutory_number"] for p in numbered_items], ["1", "2", "3"])
        self.assertTrue(all(p["parent_id"] == "article-8/paragraph-1" for p in numbered_items))

        article9 = next(item for item in self.data["articles"] if item["article_label"] == "9")
        paragraph4 = next(p for p in article9["provisions"] if p["provision_id"] == "article-9/paragraph-4")
        subitems = [p for p in article9["provisions"] if p["provision_kind"] == "item" and p["parent_id"] == paragraph4["provision_id"]]
        self.assertEqual([p["statutory_number"] for p in subitems], ["1", "2", "3", "4"])

    def test_chapter_ii_heading_blocks_are_structural_not_norms(self):
        article7 = next(item for item in self.data["articles"] if item["article_label"] == "7")
        heading = next(
            item for item in article7["structural_headings"]
            if item["text"].startswith("Глава II.")
        )
        self.assertEqual(heading["source_element"], "parsed_block")
        source_parts = [self.blocks[index] for index in heading["source_block_indices"]]
        self.assertTrue(source_parts[0].startswith("Глава II."))
        self.assertIn("НАЗНАЧЕНИЕ РЕФЕРЕНДУМА", heading["text"])
        self.assertEqual(len(source_parts), 2)

    def test_editorial_annotations_remain_verbatim_and_are_not_patches(self):
        self.assertFalse(self.data["current_edition_proven"])
        self.assertFalse(self.data["legal_interpretation_proven"])
        self.assertEqual(
            self.data["edition"]["snapshot_last_amendment_listed"],
            "Закон Тверской области от 25.12.2023 № 84-ЗО",
        )
        output = ROOT / "results/tver-local-referendum-70-zo-articles1-10-amendment-impact.jsonl"
        records = [json.loads(line) for line in output.read_text(encoding="utf-8").splitlines() if line.strip()]
        self.assertTrue(records)
        self.assertTrue(all(item["not_an_amendment_operation"] for item in records))
        self.assertTrue(any("84-ЗО" in item["annotation"] for item in records))

    def test_coverage_is_not_promoted_by_a_user_supplied_snapshot(self):
        coverage = json.loads((ROOT / "data/coverage.json").read_text(encoding="utf-8"))
        record = next(
            item for item in coverage["acts"]
            if item["act_id"] == "tver-local-referendum-law-70-zo-2018"
        )
        self.assertEqual(record["stage"], "locator_recorded")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])
        self.assertIsNone(record["lean_module"])
        self.assertEqual(
            self.data["source"]["coverage_effect"],
            "none; act coverage remains locator_recorded",
        )

    def test_outputs_are_deterministic(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_local_referendum_articles1_10_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        for path in [
            ROOT / "RFElectionLaw/TverLocalReferendum/Articles1_10.lean",
            META,
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-rules.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-rules.csv",
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-editorial-notes.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-structural-headings.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-article-status.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-amendment-impact.jsonl",
            ROOT / "results/tver-local-referendum-70-zo-articles1-10-summary.json",
        ]:
            self.assertTrue(path.exists(), str(path))
        lean = (ROOT / "RFElectionLaw/TverLocalReferendum/Articles1_10.lean").read_text(encoding="utf-8")
        self.assertIn("tverLocalReferendumArticles1_10_valid", lean)


if __name__ == "__main__":
    unittest.main()
