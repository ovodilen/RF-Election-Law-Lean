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
META = ROOT / "data/tver_referendum_articles1_10_metadata.json"
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-referendum-law-26-zo-2007.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-referendum-law-26-zo-2007.manifest.json"
SOURCE_SHA = "d45821274c72c524c86e27597afa5f79c996fca248ef8c0f4121ad0551688b90"
HTML_SHA = "1844ee3b2b0b4ac1931c40effa98744f37de307970a3e75e3bcf57a4b90365fa"


def blocks_from_source() -> list[str]:
    message = BytesParser(policy=policy.default).parsebytes(SOURCE.read_bytes())
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    from tools.parse_official_export import BlockTextParser
    parser = BlockTextParser()
    parser.feed(part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251"))
    parser.close()
    return [item["text"] for item in parser.blocks]


class TverReferendumArticles1To10Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles1_10_rules.py"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        cls.data = json.loads(META.read_text(encoding="utf-8"))
        cls.raw = SOURCE.read_bytes()
        cls.blocks = blocks_from_source()
        message = BytesParser(policy=policy.default).parsebytes(cls.raw)
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        cls.html_text = part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251")

    def test_user_source_bytes_and_html_payload_are_pinned(self):
        raw = SOURCE.read_bytes()
        manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
        self.assertEqual(len(raw), 398_264)
        self.assertEqual(hashlib.sha256(raw).hexdigest(), SOURCE_SHA)
        self.assertEqual(manifest["source_sha256"], SOURCE_SHA)
        self.assertEqual(manifest["source_byte_length"], len(raw))
        message = BytesParser(policy=policy.default).parsebytes(raw)
        part = next(p for p in message.walk() if p.get_content_type() == "text/html")
        html_bytes = part.get_payload(decode=True)
        self.assertEqual(len(html_bytes), 393_592)
        self.assertEqual(hashlib.sha256(html_bytes).hexdigest(), HTML_SHA)
        self.assertEqual(manifest["html_payload_sha256"], HTML_SHA)

    def test_exact_article_scope_and_titles(self):
        self.assertEqual(
            [article["article_label"] for article in self.data["articles"]],
            [str(number) for number in range(1, 11)],
        )
        self.assertEqual(
            [article["article_title"] for article in self.data["articles"]],
            [
                "Правовая основа назначения и проведения референдума Тверской области",
                "Основные термины и понятия",
                "Общие принципы проведения референдума",
                "Право граждан на участие в референдуме",
                "Право гражданина на прямое волеизъявление на референдуме",
                "Тайное голосование",
                "Вопросы референдума",
                "Обстоятельства, исключающие назначение и проведение референдума",
                "Инициатива проведения референдума",
                "Образование инициативной группы по проведению референдума",
            ],
        )

    def test_all_body_source_blocks_have_one_owner(self):
        self.assertEqual(
            [article["source_block_count"] for article in self.data["articles"]],
            [1, 26, 5, 6, 1, 1, 12, 4, 3, 13],
        )
        self.assertEqual(sum(a["source_block_count"] for a in self.data["articles"]), 72)
        for article in self.data["articles"]:
            assigned = (
                [p["source_block_index"] for p in article["provisions"]]
                + [p["source_block_index"] for p in article["editorial_notes"]]
            )
            expected = range(
                article["heading_source_block_index"] + 1,
                article["heading_source_block_index"] + 1 + article["source_block_count"],
            )
            self.assertEqual(sorted(assigned), list(expected))
            self.assertEqual(len(assigned), len(set(assigned)))
            for record in [*article["provisions"], *article["editorial_notes"]]:
                self.assertEqual(self.blocks[record["source_block_index"]], record.get("source_text", record["text"]))

    def test_article_2_definitions_remain_individually_addressable(self):
        article = next(a for a in self.data["articles"] if a["article_label"] == "2")
        definitions = [p for p in article["provisions"] if p["provision_kind"] == "definition"]
        self.assertEqual(len(definitions), 24)
        self.assertTrue(all(p["parent_id"] == "article-2/paragraph-2" for p in definitions))
        self.assertEqual(definitions[0]["statutory_number"], "агитационные материалы")
        self.assertEqual(definitions[-1]["statutory_number"], "дистанционное электронное голосование")

    def test_hyphenated_paragraph_and_lettered_subitems_are_preserved(self):
        article4 = next(a for a in self.data["articles"] if a["article_label"] == "4")
        self.assertIn("article-4/paragraph-1-1", [p["provision_id"] for p in article4["provisions"]])
        article7 = next(a for a in self.data["articles"] if a["article_label"] == "7")
        subitems = [p for p in article7["provisions"] if p["provision_kind"] == "subitem"]
        self.assertEqual([p["statutory_number"] for p in subitems], ["а", "б", "в", "г", "д"])
        self.assertTrue(all(p["parent_id"] == "article-7/paragraph-6" for p in subitems))

    def test_chapter_heading_is_not_misclassified_as_a_legal_norm(self):
        article8 = next(a for a in self.data["articles"] if a["article_label"] == "8")
        self.assertEqual(len(article8["structural_headings"]), 1)
        heading = article8["structural_headings"][0]
        self.assertTrue(heading["text"].startswith("Глава II."))
        self.assertEqual(heading["source_element"], "pre")
        offset = heading["source_html_character_offset"]
        self.assertEqual(self.html_text[offset:offset + len(heading["text"])], heading["text"])
        self.assertEqual(len(article8["provisions"]), 4)

    def test_2023_law83_item1_is_reconciled_to_article8_not_mhtml_article7(self):
        article7 = next(a for a in self.data["articles"] if a["article_label"] == "7")
        article8 = next(a for a in self.data["articles"] if a["article_label"] == "8")
        p7 = next(p for p in article7["provisions"] if p["provision_id"] == "article-7/paragraph-1")
        p8 = next(p for p in article8["provisions"] if p["provision_id"] == "article-8/paragraph-1")
        inserted = "за исключением случаев, предусмотренных пунктами 8 и 11 статьи 10¹ Федерального закона"
        self.assertNotIn(inserted, p7["text"])
        self.assertIn(inserted, p8["text"])
        self.assertIn("25.12.2023 г. № 83-ЗО", p7["source_text"])
        self.assertNotIn("83-ЗО", p7["text"])
        reconciliation = self.data["amendment_reconciliation"]["law_83_zo_article_1_item_1"]
        self.assertEqual(reconciliation["mhtml_observed_location"], "article-7/paragraph-1")
        self.assertEqual(reconciliation["target_article"], "8")
        self.assertEqual(reconciliation["target_part"], "1")
        self.assertEqual(reconciliation["source_pdf_page"], 1)
        self.assertEqual(reconciliation["source_pdf_sha256"], "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3")
        self.assertIn("Law No. 83-ZO", reconciliation["resolution"])
        self.assertIn("Law No. 83-ZO of 25.12.2023", self.data["edition"]["source_snapshot_note"])

    def test_article_10_un_numbered_continuations_keep_the_parent_relationship(self):
        article10 = next(a for a in self.data["articles"] if a["article_label"] == "10")
        items = [p for p in article10["provisions"] if p["provision_kind"] == "item"]
        self.assertEqual([p["statutory_number"] for p in items], ["1", "2", "3"])
        self.assertTrue(all(p["parent_id"] == "article-10/paragraph-2" for p in items))
        continuation = next(
            p for p in article10["provisions"]
            if p["provision_id"] == "article-10/paragraph-2/block-1"
        )
        self.assertIn("Днем выдвижения", continuation["text"])

    def test_2026_amendment_is_kept_separate_from_pre_2026_text(self):
        amendment = self.data["amendment_context"]
        self.assertEqual(amendment["publication_number"], "6900202612100005")
        self.assertEqual(amendment["archive_path"], "sources/tver/2026-75-ZO.pdf")
        self.assertEqual(amendment["transport_security"], "unencrypted_http")
        self.assertEqual(
            amendment["amended_articles_visible_in_secondary_transcription"],
            [1, 2, 4, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 19, 20, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35, 37, 38, 39, 40, 41, 42, 44, 45, 46, 47, 50, 51, 53, 54],
        )
        self.assertEqual(amendment["transition_reference_articles"], [37])
        self.assertEqual(amendment["transition_reference_parts"], ["10", "11"])
        self.assertEqual(len(amendment["amended_article_labels_visible_in_secondary_transcription"]), 43)
        self.assertIn("not applied to historical base-law quotations", amendment["reconciliation_status"])
        self.assertFalse(self.data["current_edition_proven"])
        self.assertFalse(self.data["legal_interpretation_proven"])

    def test_coverage_is_not_promoted_by_user_copy_or_http_amendment_pdf(self):
        coverage = json.loads((ROOT / "data/coverage.json").read_text(encoding="utf-8"))
        record = next(
            item for item in coverage["acts"]
            if item["act_id"] == "tver-referendum-law-26-zo-2007"
        )
        self.assertEqual(record["stage"], "locator_pending")
        self.assertIsNone(record["official_text_artifact"])
        self.assertIsNone(record["structure_artifact"])
        self.assertIsNone(record["lean_module"])
        self.assertEqual(
            self.data["source"]["coverage_effect"],
            "none; act coverage remains locator_pending",
        )

    def test_exports_are_deterministic_and_exist(self):
        subprocess.run(
            [sys.executable, "tools/export_tver_referendum_articles1_10_rules.py", "--check"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        for path in [
            ROOT / "RFElectionLaw/TverReferendum/Articles1_10.lean",
            ROOT / "data/tver_referendum_articles1_10_metadata.json",
            ROOT / "results/tver-referendum-26-zo-articles1-10-rules.jsonl",
            ROOT / "results/tver-referendum-26-zo-articles1-10-rules.csv",
            ROOT / "results/tver-referendum-26-zo-articles1-10-structural-headings.jsonl",
            ROOT / "results/tver-referendum-26-zo-articles1-10-amendment-impact.jsonl",
            ROOT / "results/tver-referendum-26-zo-articles1-10-summary.json",
        ]:
            self.assertTrue(path.exists(), str(path))
        lean = (ROOT / "RFElectionLaw/TverReferendum/Articles1_10.lean").read_text(encoding="utf-8")
        self.assertIn("tverReferendumArticles1_10_complete", lean)
        self.assertIn("tverReferendumArticles1_10_package_source_block_count", lean)


if __name__ == "__main__":
    unittest.main()
