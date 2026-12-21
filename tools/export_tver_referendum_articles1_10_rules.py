#!/usr/bin/env python3
"""Generate provision-level outputs for Tver Referendum Law No. 26-ZO, Articles 1–10."""
from __future__ import annotations

import argparse
import csv
import hashlib
import html
import io
import json
import re
import sys
from email import policy
from email.parser import BytesParser
from pathlib import Path

from tver_referendum_75_zo_impact import (
    ARTICLE_LABELS, ARTICLE_NUMBERS, make_amendment_context, make_amendment_summary,
)

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-referendum-law-26-zo-2007.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-referendum-law-26-zo-2007.manifest.json"
ACT_ID = "tver-referendum-law-26-zo-2007"
CITATION = "Закон Тверской области от 12.04.2007 № 26-ЗО «О референдуме Тверской области»"
SOURCE_SHA = "d45821274c72c524c86e27597afa5f79c996fca248ef8c0f4121ad0551688b90"
HTML_SHA = "1844ee3b2b0b4ac1931c40effa98744f37de307970a3e75e3bcf57a4b90365fa"
SOURCE_LENGTH = 398_264
HTML_LENGTH = 393_592
WHO = "Субъект, указанный в тексте положения"
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\.\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
SECTION_RE = re.compile(r"^(ГЛАВА|Глава|РАЗДЕЛ|Раздел|ПОДРАЗДЕЛ|Подраздел)\s+", re.I)
EDITORIAL_RE = re.compile(
    r"^\s*\((?:в редакции|дополнен|дополнена|исключен|исключена|утратил|утратила)",
    re.I,
)
CSV_COLUMNS = [
    "act_id", "article_number", "article_title", "provision_id", "parent_id",
    "statutory_number", "provision_kind", "status", "norm_kind", "who",
    "what", "quote", "source_block_index", "editorial_notes",
    "source_path", "source_sha256", "source_provenance",
]


def norm_kind(text: str) -> str:
    if re.search(
        r"не\s+вправе|не\s+имеют\s+права|не\s+имеет\s+права|не\s+допускается|"
        r"не\s+могут\s+быть|не\s+может служить|не\s+назначается|не\s+проводится|запрещ",
        text, re.I,
    ):
        return "prohibition"
    if re.search(r"обязан|обязаны|должен|должны|должна", text, re.I):
        return "duty"
    if re.search(r"имеет\s+право|имеют\s+право|обладает\s+правом|вправе", text, re.I):
        return "right"
    if re.search(r"разрешается|может\s+быть\s+использован|может\s+осуществ", text, re.I):
        return "permission"
    if re.search(
        r"назначается|назначаются|проводятся|проводится|порядок|осуществляется|"
        r"устанавливаются|определяется",
        text, re.I,
    ):
        return "procedure"
    if re.search(r"является|имеет\s+прямое\s+действие|применяется|считается", text, re.I):
        return "effect"
    return "other"


def load_source_blocks() -> tuple[list[str], dict, str]:
    raw = SOURCE.read_bytes()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if len(raw) != SOURCE_LENGTH or hashlib.sha256(raw).hexdigest() != SOURCE_SHA:
        raise ValueError("MHTML source size or SHA-256 mismatch")
    if manifest["source_byte_length"] != len(raw) or manifest["source_sha256"] != SOURCE_SHA:
        raise ValueError("MHTML does not match the user-source manifest")

    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    if len(html_parts) != 1:
        raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None or len(html_bytes) != HTML_LENGTH:
        raise ValueError("HTML payload missing or has unexpected length")
    html_sha = hashlib.sha256(html_bytes).hexdigest()
    if html_sha != HTML_SHA or html_sha != manifest["html_payload_sha256"]:
        raise ValueError("HTML payload SHA-256 mismatch")
    if len(html_bytes) != manifest["html_payload_byte_length"]:
        raise ValueError("HTML payload length does not match manifest")

    from parse_official_export import BlockTextParser

    parser = BlockTextParser()
    html_text = html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict")
    parser.feed(html_text)
    parser.close()
    return [item["text"] for item in parser.blocks], manifest, html_text


def extract_pre_section_headings(html_text: str) -> list[dict]:
    headings = []
    pattern = re.compile(r"<pre\b[^>]*>(.*?)</pre\s*>", re.I | re.S)
    for match in pattern.finditer(html_text):
        text = re.sub(r"<[^>]*>", " ", match.group(1))
        text = " ".join(html.unescape(text).split())
        if text.startswith("Глава II. ИНИЦИАТИВА ПРОВЕДЕНИЯ РЕФЕРЕНДУМА."):
            text_offset = match.group(1).find(text)
            if text_offset < 0:
                raise ValueError("could not locate Chapter II text inside its PRE element")
            character_offset = match.start(1) + text_offset
            headings.append({
                "kind": "section_heading",
                "source_element": "pre",
                "source_html_character_offset": character_offset,
                "text": text,
            })
    if len(headings) != 1:
        raise ValueError(f"expected exactly one preformatted Chapter II heading, got {len(headings)}")
    return headings


def parse_articles(blocks: list[str], html_text: str) -> list[dict]:
    headings = []
    for index, text in enumerate(blocks):
        match = ARTICLE_RE.match(text)
        if match:
            headings.append({
                "index": index,
                "label": match.group(1),
                "title": match.group(2).strip(),
            })

    articles = []
    for position, heading in enumerate(headings):
        label = heading["label"]
        if label not in {str(n) for n in range(1, 11)}:
            continue
        stop = headings[position + 1]["index"] if position + 1 < len(headings) else len(blocks)
        body = [
            {"source_block_index": index, "text": text}
            for index, text in enumerate(
                blocks[heading["index"] + 1:stop],
                start=heading["index"] + 1,
            )
        ]
        provisions = []
        structural_headings = []
        editorial_notes = []
        current_parent = None
        child_counts: dict[str, int] = {}
        definition_count = 0
        body_count = 0

        for item in body:
            text = item["text"]
            if SECTION_RE.match(text):
                structural_headings.append({**item, "kind": "section_heading"})
                continue

            if EDITORIAL_RE.match(text):
                if current_parent:
                    parent = next(
                        (p for p in provisions if p["provision_id"] == current_parent),
                        None,
                    )
                    if parent is not None:
                        parent["editorial_notes"].append(text)
                    editorial_notes.append({**item, "parent_id": current_parent})
                else:
                    editorial_notes.append({**item, "parent_id": None})
                continue

            letter = LETTER_RE.match(text)
            numeric = NUMBER_RE.match(text)
            if letter:
                number = letter.group(1)
                parent_id = current_parent
                provision_id = (
                    f"{parent_id}/subitem-{number}"
                    if parent_id else f"article-{label}/subitem-{number}"
                )
                provision = {
                    "provision_id": provision_id,
                    "parent_id": parent_id,
                    "statutory_number": number,
                    "provision_kind": "subitem",
                    "status": "active",
                    "source_block_index": item["source_block_index"],
                    "text": text,
                    "editorial_notes": [],
                    "norm_kind": norm_kind(text),
                    "who": WHO,
                }
                provisions.append(provision)
                continue

            if numeric:
                number, marker = numeric.group(1), numeric.group(2)
                if marker == ".":
                    provision_id = f"article-{label}/paragraph-{number}"
                    parent_id = None
                    kind = "paragraph"
                else:
                    parent_id = current_parent
                    provision_id = (
                        f"{parent_id}/item-{number}"
                        if parent_id else f"article-{label}/item-{number}"
                    )
                    kind = "item"
                provision = {
                    "provision_id": provision_id,
                    "parent_id": parent_id,
                    "statutory_number": number,
                    "provision_kind": kind,
                    "status": "active",
                    "source_block_index": item["source_block_index"],
                    "text": text,
                    "editorial_notes": [],
                    "norm_kind": norm_kind(text),
                    "who": WHO,
                }
                provisions.append(provision)
                if marker == ".":
                    current_parent = provision_id
                continue

            if (
                label == "2"
                and current_parent == "article-2/paragraph-2"
                and " - " in text
            ):
                definition_count += 1
                term = text.split(" - ", 1)[0].strip()
                provision = {
                    "provision_id": f"article-2/paragraph-2/definition-{definition_count}",
                    "parent_id": current_parent,
                    "statutory_number": term,
                    "provision_kind": "definition",
                    "status": "active",
                    "source_block_index": item["source_block_index"],
                    "text": text,
                    "editorial_notes": [],
                    "norm_kind": "other",
                    "who": "Понятие, определяемое нормой",
                }
            elif current_parent:
                child_counts[current_parent] = child_counts.get(current_parent, 0) + 1
                provision = {
                    "provision_id": f"{current_parent}/block-{child_counts[current_parent]}",
                    "parent_id": current_parent,
                    "statutory_number": None,
                    "provision_kind": "block",
                    "status": "active",
                    "source_block_index": item["source_block_index"],
                    "text": text,
                    "editorial_notes": [],
                    "norm_kind": norm_kind(text),
                    "who": WHO,
                }
            else:
                body_count += 1
                provision = {
                    "provision_id": f"article-{label}/body-{body_count}",
                    "parent_id": None,
                    "statutory_number": None,
                    "provision_kind": "article_body",
                    "status": "active",
                    "source_block_index": item["source_block_index"],
                    "text": text,
                    "editorial_notes": [],
                    "norm_kind": norm_kind(text),
                    "who": WHO,
                }
            provisions.append(provision)

        articles.append({
            "article_number": int(label),
            "article_label": label,
            "article_title": heading["title"],
            "heading_source_block_index": heading["index"],
            "source_block_count": len(body),
            "provisions": provisions,
            "structural_headings": structural_headings,
            "editorial_notes": editorial_notes,
        })

    if [a["article_label"] for a in articles] != [str(n) for n in range(1, 11)]:
        raise ValueError("source did not yield Articles 1–10 in sequence")

    article8 = next(a for a in articles if a["article_label"] == "8")
    article8["structural_headings"] = extract_pre_section_headings(html_text)

    for article in articles:
        assigned = (
            [p["source_block_index"] for p in article["provisions"]]
            + [p["source_block_index"] for p in article["editorial_notes"]]
        )
        expected = list(range(
            article["heading_source_block_index"] + 1,
            article["heading_source_block_index"] + 1 + article["source_block_count"],
        ))
        if sorted(assigned) != expected or len(assigned) != len(set(assigned)):
            raise ValueError(f"Article {article['article_label']} source-block ownership mismatch")

    counts = {
        "article_count": len(articles),
        "source_block_count": sum(a["source_block_count"] for a in articles),
        "provision_count": sum(len(a["provisions"]) for a in articles),
        "active_provisions": sum(
            p["status"] == "active" for a in articles for p in a["provisions"]
        ),
        "repealed_provisions": sum(
            p["status"] == "repealed" for a in articles for p in a["provisions"]
        ),
        "excluded_provisions": sum(
            p["status"] == "excluded" for a in articles for p in a["provisions"]
        ),
        "definition_count": sum(
            p["provision_kind"] == "definition"
            for a in articles for p in a["provisions"]
        ),
        "structural_heading_count": sum(len(a["structural_headings"]) for a in articles),
    }
    expected_counts = {
        "article_count": 10,
        "source_block_count": 72,
        "provision_count": 72,
        "active_provisions": 72,
        "repealed_provisions": 0,
        "excluded_provisions": 0,
        "definition_count": 24,
        "structural_heading_count": 1,
    }
    if counts != expected_counts:
        raise ValueError(f"unexpected Articles 1–10 structure: {counts}")
    return articles


def reconcile_2023_law83_article8_item1(articles: list[dict]) -> dict:
    """Reconcile the MHTML's misplaced 83-ZO insertion to the primary instruction.

    The scanned Law No. 83-ZO page 1 explicitly targets Article 8(1), while the
    user-supplied MHTML places the inserted words and its revision marker in
    Article 7(1). Keep both original MHTML strings for audit; do not modify the
    source file itself.
    """
    article7 = next(article for article in articles if article["article_label"] == "7")
    article8 = next(article for article in articles if article["article_label"] == "8")
    provision7 = next(p for p in article7["provisions"] if p["provision_id"] == "article-7/paragraph-1")
    provision8 = next(p for p in article8["provisions"] if p["provision_id"] == "article-8/paragraph-1")

    misplaced_words = "за исключением случаев, предусмотренных пунктами 8 и 11 статьи 101 Федерального закона"
    target_words = "за исключением случаев, предусмотренных пунктами 8 и 11 статьи 10¹ Федерального закона"
    if misplaced_words not in provision7["text"] or "25.12.2023 г. № 83-ЗО" not in provision7["text"]:
        raise ValueError("MHTML Article 7(1) no longer contains the expected 83-ZO placement conflict")
    if target_words in provision8["text"]:
        raise ValueError("Law No. 83-ZO item 1 appears to have already been applied to Article 8(1)")

    source_article7_text = provision7["text"]
    source_article8_text = provision8["text"]
    corrected_article7_text, removed = re.subn(
        r"\s*,\s*за исключением случаев,\s*предусмотренных пунктами 8 и 11 статьи 101 Федерального закона\s*\.\s*\(В редакции Закона Тверской области от 25\.12\.2023 г\. № 83-ЗО\)\s*$",
        ".",
        source_article7_text,
    )
    if removed != 1 or not source_article8_text.rstrip().endswith("."):
        raise ValueError("Could not reconcile the MHTML placement against the numbered 83-ZO instruction")

    provision7["source_text"] = source_article7_text
    provision8["source_text"] = source_article8_text
    provision7["text"] = corrected_article7_text
    provision8["text"] = source_article8_text.rstrip()[:-1] + ", " + target_words + "."

    return {
        "amendment_citation": "Закон Тверской области от 25.12.2023 № 83-ЗО",
        "official_publication_number": "6900202312260001",
        "source_pdf_kind": "user_supplied_scanned_publication_copy",
        "source_pdf_sha256": "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
        "source_pdf_page": 1,
        "article_1_item": 1,
        "verbatim_instruction": "1) часть 1 статьи 8 дополнить словами «, за исключением случаев, предусмотренных пунктами 8 и 11 статьи 10¹ Федерального закона»;",
        "target_article": "8",
        "target_part": "1",
        "mhtml_source_sha256": SOURCE_SHA,
        "mhtml_observed_location": "article-7/paragraph-1",
        "mhtml_observed_text": source_article7_text,
        "mhtml_article_8_original_text": source_article8_text,
        "resolved_article_7_text": provision7["text"],
        "resolved_article_8_text": provision8["text"],
        "resolution": "The scanned Law No. 83-ZO instruction explicitly targets Article 8(1). The MHTML places the inserted words and its 83-ZO editorial marker under Article 7(1); this exporter removes that misplaced insertion from Article 7(1) and appends the exact words to Article 8(1). Original MHTML texts are retained in source_text and the source file is not modified.",
    }


def build_metadata(blocks: list[str], manifest: dict, html_text: str) -> dict:
    articles = parse_articles(blocks, html_text)
    amendment_reconciliation = reconcile_2023_law83_article8_item1(articles)
    provisions = [p for article in articles for p in article["provisions"]]
    return {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "package": "articles-1-10",
        "as_of": "2026-12-16",
        "formalization_status": "provisional_provision_level_formalization_from_user_supplied_mhtml",
        "source": {
            "path": manifest["archive_path"],
            "manifest_path": "sources/user-provided/2026-12-11/tver-referendum-law-26-zo-2007.manifest.json",
            "source_kind": manifest["source_kind"],
            "source_sha256": SOURCE_SHA,
            "source_byte_length": SOURCE_LENGTH,
            "html_payload_sha256": HTML_SHA,
            "html_payload_byte_length": HTML_LENGTH,
            "reported_provenance": manifest["reported_provenance"],
            "transport_security": "unknown_origin_not_embedded_in_upload",
            "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; act coverage remains locator_pending",
        },
        "edition": {
            "status": "not_verified_as_current_2026-12-16",
            "source_snapshot_note": (
                "The MHTML amendment-note header lists Law No. 83-ZO of 25.12.2023 as the latest listed amendment. "
                "It predates the separately archived Law No. 75-ZO of 07.12.2026 and is not a consolidated 2026 edition."
            ),
            "latest_known_amendment_id": "tver-referendum-amendment-75-zo-2026",
        },
        "amendment_context": make_amendment_context(["1","2","4","7","8","9"]),
        "parser": {
            "implementation": "tools/parse_official_export.py::BlockTextParser plus local provision grouping",
            "numbering_policy": (
                "Numeric and Cyrillic-letter labels are retained as source strings; inserted paragraph 1-1 remains distinct; "
                "definitions are numbered by source order under Article 2 paragraph 2."
            ),
            "parent_policy": (
                "Items, subitems, definitions and unnumbered continuation blocks are attached to the preceding numbered "
                "paragraph when the source layout shows that relationship."
            ),
            "status_policy": "Only explicit repeal/exclusion statements set a historical status; no status is inferred from article numbering gaps.",
            "norm_kind_policy": "NormKind and actor annotations are lexical and provisional. Lean does not decide contested interpretation or current legal effect.",
        },
        "counts": {
            "article_count": len(articles),
            "source_block_count": sum(a["source_block_count"] for a in articles),
            "provision_count": len(provisions),
            "active_provisions": sum(p["status"] == "active" for p in provisions),
            "repealed_provisions": sum(p["status"] == "repealed" for p in provisions),
            "excluded_provisions": sum(p["status"] == "excluded" for p in provisions),
            "definition_count": sum(p["provision_kind"] == "definition" for p in provisions),
            "structural_heading_count": sum(len(a["structural_headings"]) for a in articles),
        },
        "articles": articles,
        "amendment_reconciliation": {"law_83_zo_article_1_item_1": amendment_reconciliation},
        "legal_interpretation_proven": False,
        "current_edition_proven": False,
    }


def render_lean(data: dict) -> str:
    quote = lambda value: json.dumps(value, ensure_ascii=False)
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw.TverReferendum",
        "open RFElectionLaw.LegalNorm",
        "",
        "/-!",
        "Provisional provision-level formalization of Articles 1–10 of Tver Oblast Law No. 26-ZO of 12 April 2007.",
        f"Source bytes: {SOURCE_LENGTH}; SHA-256: {SOURCE_SHA}.",
        "The source is a user-provided MHTML export with no embedded retrieval origin or TLS-authenticated capture evidence.",
        "Law No. 83-ZO item 1 is reconciled to its explicit target, Article 8(1): the MHTML places the insertion under Article 7(1); both original MHTML strings are preserved in metadata.",
        "The source snapshot predates the separately archived 2026 amendment No. 75-ZO; this module does not claim to represent the consolidated 2026 edition.",
        "The 2026 amendment's impact on earlier articles is tracked separately and is not silently merged into these quotations.",
        "NormKind and actor annotations are provisional lexical classifications; Lean checks inventory integrity, not legal interpretation or currentness.",
        "Definitions, unnumbered continuation blocks and structural section headings retain separate source-linked records.",
        "-/",
        "",
    ]
    all_norms = []
    all_coverages = []
    provision_source_indices = []
    for article in data["articles"]:
        norm_names = []
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                norm_names.append(None)
                continue
            name = f"tverReferendumArticle{article['article_number']}Norm{index + 1}"
            norm_names.append(name)
            all_norms.append(name)
            provision_source_indices.append(provision["source_block_index"])
            lines += [
                f"def {name} : Norm := {{",
                f"  kind := .{provision['norm_kind']},",
                f"  who := {quote(provision['who'])},",
                f"  what := {quote(provision['text'])},",
                f"  quote := {quote(provision['text'])}",
                "}",
                "",
            ]
        coverage_name = f"tverReferendumArticle{article['article_number']}Coverage"
        all_coverages.append(coverage_name)
        lines += [
            f"def {coverage_name} : ArticleCoverage := {{",
            f"  articleNumber := {article['article_number']},",
            "  expectedProvisionIds := [" + ", ".join(
                quote(p["provision_id"]) for p in article["provisions"]
            ) + "],",
            "  provisions := [",
        ]
        for index, provision in enumerate(article["provisions"]):
            rules = f"[{norm_names[index]}]" if norm_names[index] else "[]"
            comma = "," if index + 1 < len(article["provisions"]) else ""
            lines.append(
                f"    {{ id := {quote(provision['provision_id'])}, status := .{provision['status']}, rules := {rules} }}{comma}"
            )
        lines += ["  ]", "}", ""]
        lines.append(
            f"theorem {coverage_name}_complete : {coverage_name}.complete = true := by decide"
        )
        lines.append(
            f"theorem {coverage_name}_valid : {coverage_name}.valid = true := by decide"
        )
        lines.append("")

    lines += [
        "def tverReferendumArticles1_10Coverage : List ArticleCoverage := ["
        + ", ".join(all_coverages) + "]",
        "",
        "def tverReferendumArticles1_10Norms : List Norm := ["
        + ", ".join(all_norms) + "]",
        "",
        "def tverReferendumArticles1_10ProvisionSourceBlockIndices : List Nat := ["
        + ", ".join(str(n) for n in provision_source_indices) + "]",
        "",
        "def tverReferendumArticles1_10PackageSourceBlockIndices : List Nat := ["
        + ", ".join(str(n) for n in provision_source_indices) + "]",
        "",
        "structure TverReferendumStructuralHeading where",
        "  text : String",
        "  sourceHtmlCharacterOffset : Nat",
        "  deriving Repr",
        "",
        "def tverReferendumArticles1_10StructuralHeadings : List TverReferendumStructuralHeading := [",
    ]
    for article in data["articles"]:
        for heading in article["structural_headings"]:
            lines.append(
                f"  {{ text := {quote(heading['text'])}, sourceHtmlCharacterOffset := {heading['source_html_character_offset']} }}"
            )
    lines += [
        "]",
        "",
        "theorem tverReferendumArticles1_10_article_count : tverReferendumArticles1_10Coverage.length = 10 := by decide",
        "theorem tverReferendumArticles1_10_provision_count : tverReferendumArticles1_10Norms.length = 72 := by decide",
        "theorem tverReferendumArticles1_10_source_block_count : tverReferendumArticles1_10ProvisionSourceBlockIndices.length = 72 := by decide",
        "theorem tverReferendumArticles1_10_package_source_block_count : tverReferendumArticles1_10PackageSourceBlockIndices.length = 72 := by decide",
        "theorem tverReferendumArticles1_10_structural_heading_count : tverReferendumArticles1_10StructuralHeadings.length = 1 := by decide",
        "theorem tverReferendumArticles1_10_source_block_indices_nodup : tverReferendumArticles1_10PackageSourceBlockIndices.Nodup := by decide",
        "theorem tverReferendumArticles1_10_complete : tverReferendumArticles1_10Coverage.all ArticleCoverage.complete = true := by decide",
        "theorem tverReferendumArticles1_10_valid : tverReferendumArticles1_10Coverage.all ArticleCoverage.valid = true := by decide",
        "",
        "end RFElectionLaw.TverReferendum",
        "",
    ]
    return "\n".join(lines)


def render(data: dict) -> dict[str, str]:
    rows = []
    for article in data["articles"]:
        for provision in article["provisions"]:
            rows.append({
                "act_id": ACT_ID,
                "article_number": article["article_number"],
                "article_title": article["article_title"],
                "provision_id": provision["provision_id"],
                "parent_id": provision["parent_id"],
                "statutory_number": provision["statutory_number"],
                "provision_kind": provision["provision_kind"],
                "status": provision["status"],
                "norm_kind": provision.get("norm_kind"),
                "who": provision.get("who"),
                "what": provision["text"],
                "quote": provision["text"],
                "source_block_index": provision["source_block_index"],
                "editorial_notes": " | ".join(provision["editorial_notes"]),
                "source_path": data["source"]["path"],
                "source_sha256": SOURCE_SHA,
                "source_provenance": data["source"]["reported_provenance"],
            })
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=CSV_COLUMNS, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)

    jsonl = lambda items: "".join(
        json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n"
        for item in items
    )
    structural_rows = [
        {"act_id": ACT_ID, "article_number": article["article_number"], **item}
        for article in data["articles"]
        for item in article["structural_headings"]
    ]
    amendment = make_amendment_summary()
    amendment["act_id"] = ACT_ID
    summary = {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "package": "articles-1-10",
        "as_of": data["as_of"],
        "formalization_status": data["formalization_status"],
        "source": data["source"],
        "edition": data["edition"],
        "amendment_reconciliation": data["amendment_reconciliation"],
        "amendment_context": data["amendment_context"],
        "counts": data["counts"],
        "legal_interpretation_proven": False,
        "current_edition_proven": False,
        "coverage_effect": "none; coverage remains locator_pending",
    }
    return {
        "data/tver_referendum_articles1_10_metadata.json":
            json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        "RFElectionLaw/TverReferendum/Articles1_10.lean": render_lean(data),
        "results/tver-referendum-26-zo-articles1-10-rules.jsonl": jsonl(rows),
        "results/tver-referendum-26-zo-articles1-10-rules.csv": stream.getvalue(),
        "results/tver-referendum-26-zo-articles1-10-structural-headings.jsonl": jsonl(structural_rows),
        "results/tver-referendum-26-zo-articles1-10-amendment-impact.jsonl": jsonl([amendment]),
        "results/tver-referendum-26-zo-articles1-10-summary.json":
            json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    blocks, manifest, html_text = load_source_blocks()
    data = build_metadata(blocks, manifest, html_text)
    outputs = render(data)
    mismatches = []
    for relative, content in outputs.items():
        path = ROOT / relative
        if args.check:
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                mismatches.append(relative)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8", newline="\n")
    if mismatches:
        raise SystemExit("Generated outputs differ: " + ", ".join(mismatches))
    if args.check:
        print("Tver referendum law Articles 1–10 outputs are reproducible.")
    else:
        print(json.dumps(data["counts"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
