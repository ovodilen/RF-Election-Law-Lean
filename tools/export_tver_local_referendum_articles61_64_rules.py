#!/usr/bin/env python3
"""Generate a provisional, source-linked Lean inventory for Tver Law No. 70-ZO, Articles 61–64."""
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

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.manifest.json"
ACT_ID = "tver-local-referendum-law-70-zo-2018"
CITATION = "Закон Тверской области от 10.12.2018 № 70-ЗО «О местном референдуме в Тверской области»"
SOURCE_SHA = "7146502fb7adf52e6e054607af5b3c4e814f6b512d03c3d4a1fc5d7a020cf9e7"
SOURCE_LENGTH = 456_740
HTML_SHA = "0ddfaf8e748689cfe0a2f5d9650d8b8c5dfd6cad29c0599e1dcd2c253c93b819"
HTML_LENGTH = 449_834
ARTICLE_START = 61
ARTICLE_END = 64
WHO = "Субъект, указанный в тексте положения"

ARTICLE_RE = re.compile(
    r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$",
    re.I,
)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
SECTION_RE = re.compile(r"^(ГЛАВА|Глава|РАЗДЕЛ|Раздел|ПОДРАЗДЕЛ|Подраздел)\s+", re.I)
EDITORIAL_RE = re.compile(
    r"^\s*\((?:в редакции|дополнен|дополнена|дополнено|исключен|исключена|"
    r"утратил|утратила|абзац(?:ы)?\s+\d|част(?:ь|и)\s+\d|пункт\s+\d)\b",
    re.I,
)
REPEALED_RE = re.compile(r"\b(?:утратил|утратила|утратило)\s+силу\b", re.I)
EXCLUDED_RE = re.compile(r"\bисключен[ао]?\b", re.I)
AMENDMENT_RE = re.compile(
    r"\((?:(?:в редакции|дополнен(?:а|о)?|изложен(?:а|о)?|исключен(?:а|о)?|"
    r"часть утратила силу)[^)]*)\)",
    re.I,
)

CSV_COLUMNS = [
    "act_id", "article_number", "article_label", "article_title", "provision_id",
    "parent_id", "statutory_number", "provision_kind", "status", "norm_kind",
    "who", "what", "quote", "source_block_index", "editorial_notes",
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


def load_source() -> tuple[list[str], dict, str]:
    raw = SOURCE.read_bytes()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if len(raw) != SOURCE_LENGTH or hashlib.sha256(raw).hexdigest() != SOURCE_SHA:
        raise ValueError("MHTML source size or SHA-256 mismatch")
    if manifest["source_byte_length"] != SOURCE_LENGTH or manifest["source_sha256"] != SOURCE_SHA:
        raise ValueError("MHTML does not match its per-file manifest")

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

    html_text = html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict")
    from parse_official_export import BlockTextParser

    parser = BlockTextParser()
    parser.feed(html_text)
    parser.close()
    return [item["text"] for item in parser.blocks], manifest, html_text


SUPERSCRIPT_TO_ASCII = str.maketrans("⁰¹²³⁴⁵⁶⁷⁸⁹", "0123456789")


def canonical_article_label(raw_label: str) -> str:
    match = re.fullmatch(r"([0-9]+)([⁰¹²³⁴⁵⁶⁷⁸⁹]+)", raw_label)
    if match:
        return match.group(1) + "." + match.group(2).translate(SUPERSCRIPT_TO_ASCII)
    return raw_label


def parse_articles(blocks: list[str], html_text: str) -> list[dict]:
    headings = []
    for index, text in enumerate(blocks):
        match = ARTICLE_RE.match(text)
        if match:
            headings.append({
                "index": index,
                "label": canonical_article_label(match.group(1)),
                "title": match.group(2).strip(),
            })

    signature_start = next(
        (index for index, text in enumerate(blocks) if text.startswith("Губернатор Тверской области")),
        len(blocks),
    )

    articles = []
    for position, heading in enumerate(headings):
        label = heading["label"]
        primary_number = re.match(r"^\d+", label)
        if primary_number is None or not ARTICLE_START <= int(primary_number.group(0)) <= ARTICLE_END:
            continue
        next_article = headings[position + 1]["index"] if position + 1 < len(headings) else signature_start
        body = [
            {"source_block_index": index, "text": text}
            for index, text in enumerate(blocks[heading["index"] + 1:next_article], start=heading["index"] + 1)
        ]
        provisions, editorial_notes, structural_headings = [], [], []
        current_parent = None
        child_counts: dict[str, int] = {}
        body_count = 0

        active_section = None
        for item in body:
            text = item["text"]
            if SECTION_RE.match(text):
                section_heading = {
                    **item,
                    "kind": "section_heading",
                    "source_element": "parsed_block",
                    "source_block_indices": [item["source_block_index"]],
                }
                structural_headings.append(section_heading)
                active_section = section_heading
                continue
            if active_section and text and text == text.upper() and re.search(r"[А-ЯЁ]", text):
                active_section["text"] += " " + text
                active_section["source_block_indices"].append(item["source_block_index"])
                continue
            active_section = None

            letter = LETTER_RE.match(text)
            numeric = NUMBER_RE.match(text)
            if numeric:
                number, marker = numeric.group(1), numeric.group(2)
                if marker == ".":
                    parent_id = None
                    provision_id = f"article-{label}/paragraph-{number}"
                    provision_kind = "paragraph"
                    current_parent = provision_id
                else:
                    parent_id = current_parent
                    provision_id = (
                        f"{parent_id}/item-{number}"
                        if parent_id else f"article-{label}/item-{number}"
                    )
                    provision_kind = "item"
                statutory_number = number
            elif letter:
                number = letter.group(1)
                parent_id = current_parent
                provision_id = (
                    f"{parent_id}/subitem-{number}"
                    if parent_id else f"article-{label}/subitem-{number}"
                )
                provision_kind = "subitem"
                statutory_number = number
            elif EDITORIAL_RE.match(text):
                editorial_notes.append({**item, "parent_id": current_parent})
                continue
            elif current_parent:
                child_counts[current_parent] = child_counts.get(current_parent, 0) + 1
                parent_id = current_parent
                provision_id = f"{parent_id}/block-{child_counts[parent_id]}"
                provision_kind = "block"
                statutory_number = None
            else:
                body_count += 1
                parent_id = None
                provision_id = f"article-{label}/body-{body_count}"
                provision_kind = "article_body"
                statutory_number = None

            status = (
                "repealed" if REPEALED_RE.search(text)
                else "excluded" if EXCLUDED_RE.search(text)
                else "active"
            )
            provisions.append({
                "provision_id": provision_id,
                "parent_id": parent_id,
                "statutory_number": statutory_number,
                "provision_kind": provision_kind,
                "status": status,
                "source_block_index": item["source_block_index"],
                "text": text,
                "editorial_notes": [],
                "norm_kind": norm_kind(text) if status == "active" else None,
                "who": WHO if status == "active" else None,
            })

        articles.append({
            "article_number": int(re.match(r"^\d+", label).group(0)),
            "article_key": re.sub(r"[^0-9A-Za-z_]", "_", label),
            "article_label": label,
            "article_title": heading["title"],
            "heading_editorial_notes": [match.group(0) for match in AMENDMENT_RE.finditer(heading["title"])],
            "article_status": (
                "repealed" if REPEALED_RE.search(heading["title"]) else "active_or_unspecified"
            ),
            "heading_source_block_index": heading["index"],
            "source_block_count": len(body),
            "provisions": provisions,
            "editorial_notes": editorial_notes,
            "structural_headings": structural_headings,
        })

    article_labels = [article["article_label"] for article in articles]
    expected_primary_labels = {str(number) for number in range(ARTICLE_START, ARTICLE_END + 1)}
    actual_primary_labels = {
        re.match(r"^\d+", label).group(0)
        for label in article_labels
    }
    if not expected_primary_labels.issubset(actual_primary_labels):
        missing = sorted(expected_primary_labels - actual_primary_labels, key=int)
        raise ValueError(f"source is missing primary article headings: {missing}")
    if len(article_labels) != len(set(article_labels)):
        raise ValueError(f"duplicate article labels in source range: {article_labels}")

    for article in articles:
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
        if sorted(assigned) != expected or len(assigned) != len(set(assigned)):
            raise ValueError(f"Article {article['article_label']} source-block ownership mismatch")

    return articles


def build_metadata(blocks: list[str], manifest: dict, html_text: str) -> dict:
    articles = parse_articles(blocks, html_text)
    provisions = [item for article in articles for item in article["provisions"]]
    signature_start = next(
        (index for index, text in enumerate(blocks) if text.startswith("Губернатор Тверской области")),
        None,
    )
    appendix_start = next(
        (index for index, text in enumerate(blocks) if text == "Приложение"),
        None,
    )
    if signature_start is None or appendix_start is None or signature_start >= appendix_start:
        raise ValueError("expected the Governor signature block and the separate Appendix after Article 64")
    signature_blocks = [
        {
            "act_id": ACT_ID,
            "source_block_index": index,
            "text": blocks[index],
            "source_sha256": SOURCE_SHA,
        }
        for index in range(signature_start, appendix_start)
    ]
    appendix_source_blocks = [
        {"source_block_index": index, "text": blocks[index]}
        for index in range(appendix_start, len(blocks))
    ]
    if not any("КОНТРОЛЬНЫЕ СООТНОШЕНИЯ" in item["text"] for item in appendix_source_blocks):
        raise ValueError("the Appendix control-ratio heading was not found")
    appendices = [{
        "act_id": ACT_ID,
        "appendix_label": "Приложение",
        "source_block_indices": [item["source_block_index"] for item in appendix_source_blocks],
        "source_blocks": appendix_source_blocks,
        "source_sha256": SOURCE_SHA,
    }]
    article_body_source_block_count = sum(article["source_block_count"] for article in articles)
    end_matter_source_block_count = len(signature_blocks) + len(appendix_source_blocks)
    complete_source_block_count = len(articles) + article_body_source_block_count + end_matter_source_block_count
    return {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "official_publication": {
            "url": "https://publication.pravo.gov.ru/Document/View/6900201812110004",
            "publication_number": "6900201812110004",
            "publication_date": "2018-12-11",
            "locator_status": "direct_locator",
            "locator_evidence": "Exact document URL and publication number are recorded in the upstream Tver-law catalogue; the catalogue is metadata, not the text source.",
        },
        "package": "articles-61-64",
        "as_of": "2026-12-21",
        "formalization_status": "provisional_provision_level_formalization_from_user_supplied_mhtml",
        "source": {
            "path": manifest["archive_path"],
            "manifest_path": "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.manifest.json",
            "source_kind": manifest["source_kind"],
            "source_sha256": SOURCE_SHA,
            "source_byte_length": SOURCE_LENGTH,
            "html_payload_sha256": HTML_SHA,
            "html_payload_byte_length": HTML_LENGTH,
            "reported_provenance": manifest["reported_provenance"],
            "transport_security": "unknown_origin_not_embedded_in_upload",
            "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; act coverage remains locator_recorded",
        },
        "edition": {
            "status": "not_verified_as_current_2026-12-21",
            "snapshot_last_amendment_listed": "Закон Тверской области от 25.12.2023 № 84-ЗО",
            "snapshot_note": (
                "The MHTML title lists amendment laws dated 06.11.2019 No. 63-ZO, "
                "25.06.2021 No. 45-ZO, 13.07.2022 No. 27-ZO and 25.12.2023 No. 84-ZO. "
                "This is a user-provided historical snapshot, not proof that no later amendments exist."
            ),
            "later_amendments_reviewed_through": None,
        },
        "parser": {
            "implementation": "tools/parse_official_export.py::BlockTextParser plus local provision grouping",
            "article_scope": "Articles 61–64, including any separately numbered inserted articles.",
            "numbering_policy": "Paragraphs, numbered items, Cyrillic subitems and unnumbered continuation blocks retain source-linked identifiers.",
            "parent_policy": "Numbered items and continuation blocks are attached to the preceding numbered paragraph where the source layout indicates that relationship.",
            "status_policy": "Only explicit repeal/exclusion language in a provision or article heading sets historical status.",
            "editorial_note_policy": "Amendment annotations inside provisions are retained verbatim and exported separately as evidence; they are not treated as verified amendment operations.",
            "norm_kind_policy": "NormKind and actor annotations are lexical and provisional. Lean checks inventory integrity, not legal interpretation or current legal effect.",
        },
        "counts": {
            "article_count": len(articles),
            "source_block_count": sum(article["source_block_count"] for article in articles),
            "provision_count": len(provisions),
            "active_provisions": sum(item["status"] == "active" for item in provisions),
            "repealed_provisions": sum(item["status"] == "repealed" for item in provisions),
            "excluded_provisions": sum(item["status"] == "excluded" for item in provisions),
            "editorial_note_count": sum(len(article["editorial_notes"]) + len(article["heading_editorial_notes"]) for article in articles),
            "structural_heading_count": sum(len(article["structural_headings"]) for article in articles),
            "article_heading_count": len(articles),
            "signature_block_count": len(signature_blocks),
            "appendix_count": len(appendices),
            "appendix_source_block_count": len(appendix_source_blocks),
            "end_matter_source_block_count": end_matter_source_block_count,
            "complete_source_block_count": complete_source_block_count,
        },
        "articles": articles,
        "signature_blocks": signature_blocks,
        "appendices": appendices,
        "legal_interpretation_proven": False,
        "current_edition_proven": False,
    }


def render_lean(data: dict) -> str:
    quote = lambda value: json.dumps(value, ensure_ascii=False)
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw.TverLocalReferendum",
        "open RFElectionLaw.LegalNorm",
        "",
        "/-!",
        "Provisional provision-level formalization of Articles 61–64, of Tver Oblast Law No. 70-ZO of 10 December 2018.",
        f"Source bytes: {SOURCE_LENGTH}; SHA-256: {SOURCE_SHA}.",
        "The source is a user-provided MHTML export with no embedded retrieval origin or TLS-authenticated capture evidence.",
        "The source lists amendments through Law No. 84-ZO of 25 December 2023; this module does not claim to represent the consolidated 2026 edition.",
        "NormKind and actor annotations are provisional lexical classifications; Lean checks inventory integrity, not legal interpretation or currentness.",
        "-/",
        "",
    ]
    coverage_names = []
    for article in data["articles"]:
        norm_names = []
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                norm_names.append(None)
                continue
            name = f"tverLocalReferendumArticle{article['article_key']}Norm{index + 1}"
            norm_names.append(name)
            lines += [
                f"def {name} : Norm := {{",
                f"  kind := .{provision['norm_kind']},",
                f"  who := {quote(provision['who'])},",
                f"  what := {quote(provision['text'])},",
                f"  quote := {quote(provision['text'])}",
                "}",
                "",
            ]

        coverage = f"tverLocalReferendumArticle{article['article_key']}Coverage"
        coverage_names.append(coverage)
        lines += [
            f"def {coverage} : ArticleCoverage := {{",
            f"  articleNumber := {article['article_number']},",
            f"  articleLabel := {quote(article['article_label'])},",
            "  expectedProvisionIds := [" + ", ".join(
                quote(item["provision_id"]) for item in article["provisions"]
            ) + "],",
            "  provisions := [",
        ]
        for index, provision in enumerate(article["provisions"]):
            rules = f"[{norm_names[index]}]" if norm_names[index] else "[]"
            comma = "," if index + 1 < len(article["provisions"]) else ""
            lines.append(
                f"    {{ id := {quote(provision['provision_id'])}, status := .{provision['status']}, rules := {rules} }}{comma}"
            )
        lines += [
            "  ]",
            "}",
            "",
            f"theorem {coverage}_complete : {coverage}.complete = true := by decide",
            f"theorem {coverage}_valid : {coverage}.valid = true := by decide",
            "",
        ]

    lines += [
        "def tverLocalReferendumArticles61_64 : List ArticleCoverage := [",
        "  " + ",\n  ".join(coverage_names),
        "]",
        "",
        "theorem tverLocalReferendumArticles61_64_valid :",
        "    tverLocalReferendumArticles61_64.all (fun coverage => coverage.valid) = true := by",
        "  decide",
        "",
        f"def tverLocalReferendumArticles61_64SourceBlockCount : Nat := {data['counts']['source_block_count']}",
        "theorem tverLocalReferendumArticles61_64SourceBlockCount_exact :",
        f"    tverLocalReferendumArticles61_64SourceBlockCount = {data['counts']['source_block_count']} := by rfl",
        "",
        f"def tverLocalReferendumArticles61_64EndMatterSourceBlockCount : Nat := {data['counts']['end_matter_source_block_count']}",
        "theorem tverLocalReferendumArticles61_64EndMatterSourceBlockCount_exact :",
        f"    tverLocalReferendumArticles61_64EndMatterSourceBlockCount = {data['counts']['end_matter_source_block_count']} := by rfl",
        "",
        f"def tverLocalReferendumArticles61_64CompleteSourceBlockCount : Nat := {data['counts']['complete_source_block_count']}",
        "theorem tverLocalReferendumArticles61_64CompleteSourceBlockCount_exact :",
        f"    tverLocalReferendumArticles61_64CompleteSourceBlockCount = {data['counts']['complete_source_block_count']} := by rfl",
        "",
        "end RFElectionLaw.TverLocalReferendum",
        "",
    ]
    return "\n".join(lines)


def jsonl(records: list[dict]) -> str:
    return "".join(json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n" for item in records)


def build_outputs(data: dict) -> dict[str, str]:
    source_path = "sources/user-provided/2026-12-11/tver-local-referendum-law-70-zo-2018.mht"
    provisions = []
    editorial_notes = []
    structural_headings = []
    article_status = []
    amendment_impact = []

    for article in data["articles"]:
        article_status.append({
            "act_id": ACT_ID,
            "article_number": article["article_number"],
            "article_label": article["article_label"],
            "article_title": article["article_title"],
            "status": article["article_status"],
            "repeal_evidence": article["article_title"] if article["article_status"] == "repealed" else None,
            "source_sha256": SOURCE_SHA,
        })
        editorial_notes.extend({
            "act_id": ACT_ID,
            "article_number": article["article_number"],
            "article_label": article["article_label"],
            "source_block_index": note["source_block_index"],
            "parent_id": note["parent_id"],
            "text": note["text"],
            "source_sha256": SOURCE_SHA,
        } for note in article["editorial_notes"])

        editorial_notes.extend({
            "act_id": ACT_ID,
            "article_number": article["article_number"],
            "article_label": article["article_label"],
            "source_block_index": article["heading_source_block_index"],
            "source_element": "article_heading",
            "parent_id": None,
            "text": annotation,
            "source_sha256": SOURCE_SHA,
        } for annotation in article["heading_editorial_notes"])
        structural_headings.extend({
            "act_id": ACT_ID,
            "article_number": article["article_number"],
            "article_label": article["article_label"],
            **heading,
            "source_sha256": SOURCE_SHA,
        } for heading in article["structural_headings"])

        for annotation in article["heading_editorial_notes"]:
            amendment_impact.append({
                "act_id": ACT_ID,
                "article_number": article["article_number"],
                "article_label": article["article_label"],
                "provision_id": None,
                "source_block_index": article["heading_source_block_index"],
                "annotation": annotation,
                "evidence_class": "verbatim_article_heading_annotation_in_user_supplied_snapshot",
                "not_an_amendment_operation": True,
                "source_sha256": SOURCE_SHA,
            })

        for provision in article["provisions"]:
            base = {
                "act_id": ACT_ID,
                "article_number": article["article_number"],
                "article_label": article["article_label"],
                "article_title": article["article_title"],
                "provision_id": provision["provision_id"],
                "parent_id": provision["parent_id"],
                "statutory_number": provision["statutory_number"],
                "provision_kind": provision["provision_kind"],
                "status": provision["status"],
                "norm_kind": provision["norm_kind"],
                "who": provision["who"],
                "what": provision["text"],
                "quote": provision["text"],
                "source_block_index": provision["source_block_index"],
                "editorial_notes": provision["editorial_notes"],
                "source_path": source_path,
                "source_sha256": SOURCE_SHA,
                "source_provenance": "user_supplied_mhtml_origin_not_embedded_not_tls_authenticated",
            }
            provisions.append(base)
            for match in AMENDMENT_RE.finditer(provision["text"]):
                amendment_impact.append({
                    "act_id": ACT_ID,
                    "article_number": article["article_number"],
                    "article_label": article["article_label"],
                    "provision_id": provision["provision_id"],
                    "source_block_index": provision["source_block_index"],
                    "annotation": match.group(0),
                    "evidence_class": "verbatim_editorial_annotation_in_user_supplied_snapshot",
                    "not_an_amendment_operation": True,
                    "source_sha256": SOURCE_SHA,
                })

    csv_buffer = io.StringIO(newline="")
    writer = csv.DictWriter(csv_buffer, fieldnames=CSV_COLUMNS, lineterminator="\n")
    writer.writeheader()
    for item in provisions:
        row = dict(item)
        row["editorial_notes"] = json.dumps(row["editorial_notes"], ensure_ascii=False)
        writer.writerow({key: row.get(key) for key in CSV_COLUMNS})

    prefix = "results/tver-local-referendum-70-zo-articles61-64"
    return {
        "RFElectionLaw/TverLocalReferendum/Articles61_64.lean": render_lean(data),
        "data/tver_local_referendum_articles61_64_metadata.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        f"{prefix}-rules.jsonl": jsonl(provisions),
        f"{prefix}-rules.csv": csv_buffer.getvalue(),
        f"{prefix}-editorial-notes.jsonl": jsonl(editorial_notes),
        f"{prefix}-structural-headings.jsonl": jsonl(structural_headings),
        f"{prefix}-article-status.jsonl": jsonl(article_status),
        f"{prefix}-amendment-impact.jsonl": jsonl(amendment_impact),
        f"{prefix}-signature-blocks.jsonl": jsonl(data["signature_blocks"]),
        f"{prefix}-appendices.jsonl": jsonl(data["appendices"]),
        f"{prefix}-summary.json": json.dumps({
            "schema_version": 1,
            "act_id": ACT_ID,
            "citation": CITATION,
            "package": "articles-61-64",
            "source_sha256": SOURCE_SHA,
            "counts": data["counts"],
            "current_edition_proven": False,
            "legal_interpretation_proven": False,
        }, ensure_ascii=False, indent=2) + "\n",
    }


def main() -> int:
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--check", action="store_true", help="fail if generated files differ from committed outputs")
    args = cli.parse_args()
    try:
        blocks, manifest, html_text = load_source()
        metadata = build_metadata(blocks, manifest, html_text)
        outputs = build_outputs(metadata)
        stale = []
        for relative, content in outputs.items():
            target = ROOT / relative
            if args.check:
                if not target.exists() or target.read_text(encoding="utf-8") != content:
                    stale.append(relative)
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(content, encoding="utf-8", newline="\n")
        if stale:
            print("Generated outputs differ or are missing:")
            print("\n".join(stale))
            return 1
    except (OSError, ValueError, KeyError) as error:
        print(f"local referendum export failed: {error}", file=sys.stderr)
        return 1

    print(json.dumps(metadata["counts"], ensure_ascii=False))
    print("Current edition and legal interpretation remain unproven; coverage is unchanged.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
