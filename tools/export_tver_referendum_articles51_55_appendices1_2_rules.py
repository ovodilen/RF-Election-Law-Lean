#!/usr/bin/env python3
"""Generate outputs for Articles 51–55 and Appendices 1–2 of Tver Referendum Law No. 26-ZO."""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import re
from pathlib import Path

from export_tver_referendum_articles1_10_rules import (
    ACT_ID, CITATION, SOURCE_SHA, SOURCE_LENGTH, WHO, load_source_blocks, norm_kind,
)

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "articles-51-55-appendices-1-2"
LABELS = ["51", "52", "53", "54", "55"]
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
SECTION_RE = re.compile(r"^(ГЛАВА|Глава|РАЗДЕЛ|Раздел|ПОДРАЗДЕЛ|Подраздел)\s+", re.I)
EDITORIAL_RE = re.compile(
    r"^\s*\((?:в редакции|дополнен|дополнена|исключен|исключена|утратил|утратила|абзац(?:ы)?\s+\d|част(?:ь|и)\s+\d|пункт\s+\d|подпункт\s+|статья\s+\d)",
    re.I,
)
EXTRA_SECTIONS = {
    "СОСТАВЛЕНИЕ СПИСКОВ УЧАСТНИКОВ РЕФЕРЕНДУМА.",
    "ОБРАЗОВАНИЕ УЧАСТКОВ РЕФЕРЕНДУМА",
}
APPENDIX_RE = re.compile(r"^Приложение\s+N\s+(\d+)$", re.I)
APPENDIX_LOCATOR_RE = re.compile(r'^(?:Приложение\b|к закону\b|от\s+\d{2}\.\d{2}\.\d{4}\b|"О референдуме\b)', re.I)

CSV_COLUMNS = [
    "act_id", "article_number", "article_label", "article_title", "provision_id",
    "parent_id", "statutory_number", "provision_kind", "status", "norm_kind",
    "who", "what", "quote", "source_block_index", "editorial_notes",
    "source_path", "source_sha256", "source_provenance",
]


def article_key(label: str) -> str:
    return label.replace("¹", "-1")


def parse_source_structure(blocks: list[str]) -> tuple[list[dict], list[dict]]:
    headings = []
    appendix_headings = []
    for index, text in enumerate(blocks):
        article_match = ARTICLE_RE.match(text)
        if article_match:
            headings.append({
                "index": index,
                "label": article_match.group(1),
                "title": article_match.group(2).strip(),
            })
        appendix_match = APPENDIX_RE.match(text)
        if appendix_match:
            appendix_headings.append({
                "index": index,
                "number": int(appendix_match.group(1)),
            })

    articles = []
    for position, heading in enumerate(headings):
        label = heading["label"]
        if label not in LABELS:
            continue
        next_article = headings[position + 1]["index"] if position + 1 < len(headings) else len(blocks)
        next_appendix = next(
            (item["index"] for item in appendix_headings if item["index"] > heading["index"]),
            len(blocks),
        )
        stop = min(next_article, next_appendix)
        body = [
            {"source_block_index": index, "text": text}
            for index, text in enumerate(
                blocks[heading["index"] + 1:stop],
                start=heading["index"] + 1,
            )
        ]
        provisions, structural_headings, editorial_notes = [], [], []
        current_parent = None
        child_counts: dict[str, int] = {}
        body_count = 0
        bullet_count = 0

        for item in body:
            text = item["text"]
            if SECTION_RE.match(text) or text in EXTRA_SECTIONS:
                structural_headings.append({**item, "kind": "section_heading"})
                continue
            if EDITORIAL_RE.match(text):
                note_parent = None if re.match(
                    r"^\s*\(абзац(?:ы)?\s+\d", text, re.I
                ) else current_parent
                editorial_notes.append({**item, "parent_id": note_parent})
                continue

            letter = LETTER_RE.match(text)
            numeric = NUMBER_RE.match(text)
            bullet = re.match(r"^[-–—]\s+(.+)$", text)
            if letter:
                number = letter.group(1)
                parent_id = current_parent
                provision_id = (
                    f"{parent_id}/subitem-{number}"
                    if parent_id else f"article-{article_key(label)}/subitem-{number}"
                )
                provision_kind = "subitem"
                statutory_number = number
            elif numeric:
                number, marker = numeric.group(1), numeric.group(2)
                if marker == ".":
                    parent_id = None
                    provision_id = f"article-{article_key(label)}/paragraph-{number}"
                    provision_kind = "paragraph"
                    current_parent = provision_id
                else:
                    parent_id = current_parent
                    provision_id = (
                        f"{parent_id}/item-{number}"
                        if parent_id else f"article-{article_key(label)}/item-{number}"
                    )
                    provision_kind = "item"
                statutory_number = number
            elif bullet:
                bullet_count += 1
                parent_id = current_parent
                provision_id = f"{parent_id or f'article-{article_key(label)}'}/bullet-{bullet_count}"
                provision_kind = "bullet"
                statutory_number = None
            elif current_parent:
                child_counts[current_parent] = child_counts.get(current_parent, 0) + 1
                parent_id = current_parent
                provision_id = f"{parent_id}/block-{child_counts[parent_id]}"
                provision_kind = "block"
                statutory_number = None
            else:
                body_count += 1
                parent_id = None
                provision_id = f"article-{article_key(label)}/body-{body_count}"
                provision_kind = "article_body"
                statutory_number = None
                if label == "54" and text.rstrip().endswith("в случаях:"):
                    current_parent = provision_id

            status = (
                "repealed"
                if re.search(r"\bутратил[ао]?\s+силу\b", text, re.I)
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

        article_status = (
            "repealed"
            if re.search(r"\bутратил[ао]?\s+силу\b", heading["title"], re.I)
            else "active_or_unspecified"
        )
        articles.append({
            "article_number": int(re.match(r"\d+", label).group()),
            "article_status": article_status,
            "article_repeal_evidence": heading["title"] if article_status == "repealed" else None,
            "article_label": label,
            "article_title": heading["title"],
            "heading_source_block_index": heading["index"],
            "source_block_count": len(body),
            "provisions": provisions,
            "structural_headings": structural_headings,
            "editorial_notes": editorial_notes,
        })

    if [a["article_label"] for a in articles] != LABELS:
        raise ValueError(f"source article sequence mismatch: {[a['article_label'] for a in articles]}")
    if any(h["label"] in {"56", "57", "58", "59", "60"} for h in headings):
        raise ValueError("Unexpected numbered articles 56–60 in source snapshot")

    appendices = []
    for position, heading in enumerate(appendix_headings):
        stop = appendix_headings[position + 1]["index"] if position + 1 < len(appendix_headings) else len(blocks)
        source_blocks = [
            {"source_block_index": index, "text": text}
            for index, text in enumerate(
                blocks[heading["index"]:stop],
                start=heading["index"],
            )
        ]
        repeal = next(
            (item for item in source_blocks
             if re.search(r"\bутратил[ао]?\s+силу\b", item["text"], re.I)),
            None,
        )
        title_blocks = [
            item for item in source_blocks[1:]
            if not APPENDIX_LOCATOR_RE.match(item["text"]) and item is not repeal
        ]
        title = " ".join(item["text"] for item in title_blocks).strip()
        appendices.append({
            "appendix_number": heading["number"],
            "appendix_label": f"Приложение № {heading['number']}",
            "title": title,
            "status": "repealed" if repeal else "active_or_unspecified",
            "repeal_evidence": repeal["text"] if repeal else None,
            "repeal_source_block_index": repeal["source_block_index"] if repeal else None,
            "heading_source_block_index": heading["index"],
            "source_block_count": len(source_blocks),
            "source_block_indices": [item["source_block_index"] for item in source_blocks],
            "title_source_block_indices": [item["source_block_index"] for item in title_blocks],
            "source_blocks": source_blocks,
        })

    if [a["appendix_number"] for a in appendices] != [1, 2]:
        raise ValueError(f"source appendix sequence mismatch: {[a['appendix_number'] for a in appendices]}")

    assigned = (
        [p["source_block_index"] for a in articles for p in a["provisions"]]
        + [n["source_block_index"] for a in articles for n in a["editorial_notes"]]
        + [h["source_block_index"] for a in articles for h in a["structural_headings"]]
        + [i for a in appendices for i in a["source_block_indices"]]
    )
    article_heading_indices = {h["index"] for h in headings}
    first_package_heading = next(
        h for h in headings if h["label"] == LABELS[0]
    )
    expected = [
        index for index in range(first_package_heading["index"] + 1, len(blocks))
        if index not in article_heading_indices
    ]
    if sorted(assigned) != expected or len(assigned) != len(set(assigned)):
        raise ValueError("Article and appendix source-block ownership mismatch")

    return articles, appendices


def build_metadata(blocks: list[str], manifest: dict) -> dict:
    articles, appendices = parse_source_structure(blocks)
    provisions = [p for a in articles for p in a["provisions"]]
    return {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "package": PACKAGE,
        "as_of": "2026-12-19",
        "formalization_status": "provisional_provision_level_formalization_from_user_provided_mhtml",
        "source": {
            "path": manifest["archive_path"],
            "manifest_path": "sources/user-provided/2026-12-11/tver-referendum-law-26-zo-2007.manifest.json",
            "source_kind": manifest["source_kind"],
            "source_sha256": SOURCE_SHA,
            "source_byte_length": SOURCE_LENGTH,
            "html_payload_sha256": "1844ee3b2b0b4ac1931c40effa98744f37de307970a3e75e3bcf57a4b90365fa",
            "html_payload_byte_length": 393592,
            "reported_provenance": manifest["reported_provenance"],
            "transport_security": "unknown_origin_not_embedded_in_upload",
            "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; act coverage remains locator_pending",
        },
        "edition": {
            "status": "not_verified_as_current_2026-12-19",
            "source_snapshot_note": (
                "The user-supplied MHTML includes amendment notes through at least Law No. 44-ZO of 25.06.2021. "
                "It predates the separately archived Law No. 75-ZO of 07.12.2026 and is not a consolidated 2026 edition."
            ),
            "latest_known_amendment_id": "tver-referendum-amendment-75-zo-2026",
        },
        "amendment_context": {
            "latest_amendment": "Закон Тверской области от 07.12.2026 № 75-ЗО",
            "publication_number": "6900202612100005",
            "official_publication_url": "https://publication.pravo.gov.ru/Document/View/6900202612100005",
            "publication_date": "2026-12-10",
            "archive_path": "sources/tver/2026-75-ZO.pdf",
            "artifact_sha256": "f6a3d76f751f36292cf413acdf79bba0db1096ed0e8c78ecf56b0502f216bab8",
            "transport_security": "unencrypted_http",
            "server_authentication": "not_authenticated_by_tls",
            "changed_articles_in_secondary_transcription": [1, 2, 4, 7, 8, 9, 11, 12, 13],
            "this_package_articles_listed_as_affected": [],
            "package_articles": ["51", "52", "53", "54", "55"],
            "package_appendices": [1, 2],
            "package_impact_note": (
                "The secondary transcription does not list Articles 51–55 among the affected articles; "
                "this absence is not primary-source evidence that their wording is unchanged."
            ),
            "reconciliation_status": "open; amendment not merged into supplied base-law snapshot",
            "provenance": "Secondary transcription only; not used as verbatim source for Lean quotations.",
        },
        "parser": {
            "implementation": "tools/parse_official_export.py::BlockTextParser plus local provision and appendix grouping",
            "article_numbering_policy": (
                "The source snapshot contains numbered Articles 51–55 only; Articles 56–60 are not present. "
                "The source ends with separately numbered Appendices 1 and 2."
            ),
            "parent_policy": (
                "Paragraphs, lettered subitems, numbered list items and continuation blocks retain source-linked "
                "parent identifiers. Article 54's lettered grounds are attached to its unnumbered lead-in."
            ),
            "status_policy": (
                "Explicit repeal wording marks provisions or appendices repealed. Article 55's historical list "
                "of superseded laws is not misclassified as repeal of Article 55."
            ),
            "editorial_note_policy": "Amendment wording embedded in provision text is preserved verbatim; the repealed status of Appendix 1 is recorded as appendix evidence.",
            "norm_kind_policy": "NormKind and actor annotations are lexical and provisional; Lean checks inventory integrity, not legal interpretation or currentness.",
        },
        "counts": {
            "article_count": len(articles),
            "repealed_articles": sum(a["article_status"] == "repealed" for a in articles),
            "article_body_source_block_count": sum(a["source_block_count"] for a in articles),
            "appendix_count": len(appendices),
            "appendix_source_block_count": sum(a["source_block_count"] for a in appendices),
            "source_block_count": (
                sum(a["source_block_count"] for a in articles)
                + sum(a["source_block_count"] for a in appendices)
            ),
            "provision_count": len(provisions),
            "active_provisions": sum(p["status"] == "active" for p in provisions),
            "repealed_provisions": sum(p["status"] == "repealed" for p in provisions),
            "editorial_note_count": sum(len(a["editorial_notes"]) for a in articles),
            "structural_heading_count": sum(len(a["structural_headings"]) for a in articles),
            "active_appendices": sum(a["status"] != "repealed" for a in appendices),
            "repealed_appendices": sum(a["status"] == "repealed" for a in appendices),
        },
        "articles": articles,
        "appendices": appendices,
        "numbered_articles_after_55_found": [],
        "legal_interpretation_proven": False,
        "current_edition_proven": False,
    }


def render_lean(data: dict) -> str:
    quote = lambda value: json.dumps(value, ensure_ascii=False)
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.TverReferendum",
        "open RFElectionLaw.LegalNorm", "",
        "/-!",
        "Provisional provision-level formalization of Articles 51–55 and Appendices 1–2 of Tver Oblast Law No. 26-ZO of 12 April 2007.",
        f"Source bytes: {SOURCE_LENGTH}; SHA-256: {SOURCE_SHA}.",
        "The source is a user-provided MHTML export with no embedded retrieval origin or TLS-authenticated capture evidence.",
        "The source snapshot predates the separately archived 2026 amendment No. 75-ZO; this module does not claim to represent the consolidated 2026 edition.",
        "The supplied snapshot contains Articles 51–55 and Appendices 1–2; it contains no Articles 56–60.",
        "Appendix 1 is explicitly marked repealed in the supplied snapshot; Appendix 2 is retained as active_or_unspecified source structure.",
        "NormKind and actor annotations are provisional lexical classifications; Lean checks inventory integrity, not legal interpretation or currentness.",
        "-/", "",
    ]
    all_norms, all_coverages, active_source_indices = [], [], []
    for article in data["articles"]:
        key = article_key(article["article_label"])
        lean_key = key.replace("-", "_").replace(".", "_")
        norm_names = []
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                norm_names.append(None)
                continue
            name = f"tverReferendumArticle{lean_key}Norm{index + 1}"
            norm_names.append(name)
            all_norms.append(name)
            active_source_indices.append(provision["source_block_index"])
            lines += [
                f"def {name} : Norm :=" + " {",
                f"  kind := .{provision['norm_kind']},",
                f"  who := {quote(provision['who'])},",
                f"  what := {quote(provision['text'])},",
                f"  quote := {quote(provision['text'])}",
                "}", "",
            ]
        coverage = f"tverReferendumArticle{lean_key}Coverage"
        all_coverages.append(coverage)
        lines += [
            f"def {coverage} : ArticleCoverage :=" + " {",
            f"  articleNumber := {article['article_number']},",
            f"  articleLabel := {quote(article['article_label'])},",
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
        lines += [
            "  ]", "}", "",
            f"theorem {coverage}_complete : {coverage}.complete = true := by decide",
            f"theorem {coverage}_valid : {coverage}.valid = true := by decide", "",
        ]

    repealed_articles = [a for a in data["articles"] if a["article_status"] == "repealed"]
    appendix_labels = [a["appendix_label"] for a in data["appendices"]]
    appendix_titles = [a["title"] for a in data["appendices"]]
    appendix_statuses = [a["status"] for a in data["appendices"]]
    appendix_indices = [i for a in data["appendices"] for i in a["source_block_indices"]]
    all_body_indices = (
        [p["source_block_index"] for a in data["articles"] for p in a["provisions"]]
        + [n["source_block_index"] for a in data["articles"] for n in a["editorial_notes"]]
        + [h["source_block_index"] for a in data["articles"] for h in a["structural_headings"]]
        + appendix_indices
    )
    coverage_name = "tverReferendumArticles51_55Appendices1_2Coverage"
    norms_name = "tverReferendumArticles51_55Appendices1_2Norms"
    source_indices_name = "tverReferendumArticles51_55Appendices1_2SourceBlockIndices"
    lines += [
        "def tverReferendumArticles51_55RepealedArticleLabels : List String := [" +
            ", ".join(quote(a["article_label"]) for a in repealed_articles) + "]",
        "def tverReferendumArticles51_55RepealedArticleEvidence : List String := [" +
            ", ".join(quote(a["article_repeal_evidence"]) for a in repealed_articles) + "]",
        "",
        "def tverReferendumAppendixLabels : List String := [" +
            ", ".join(quote(x) for x in appendix_labels) + "]",
        "def tverReferendumAppendixTitles : List String := [" +
            ", ".join(quote(x) for x in appendix_titles) + "]",
        "def tverReferendumAppendixStatuses : List String := [" +
            ", ".join(quote(x) for x in appendix_statuses) + "]",
        "def tverReferendumAppendix1Status : String := \"repealed\"",
        "",
        f"def {coverage_name} : List ArticleCoverage := [" + ", ".join(all_coverages) + "]",
        "",
        f"def {norms_name} : List Norm := [" + ", ".join(all_norms) + "]",
        "",
        f"def {source_indices_name} : List Nat := [" + ", ".join(map(str, all_body_indices)) + "]",
        "",
        "theorem tverReferendumArticles51_55_article_count : " +
            f"{coverage_name}.length = {len(data['articles'])} := by decide",
        "theorem tverReferendumArticles51_55_provision_count : " +
            f"{norms_name}.length = {len(all_norms)} := by decide",
        "theorem tverReferendumAppendices_count : tverReferendumAppendixLabels.length = " +
            f"{len(data['appendices'])} := by decide",
        "theorem tverReferendumAppendixStatuses_count : tverReferendumAppendixStatuses.length = " +
            f"{len(data['appendices'])} := by decide",
        'theorem tverReferendumAppendix1_repealed : tverReferendumAppendix1Status = "repealed" := rfl',
        "theorem tverReferendumArticles51_55Appendices1_2_source_blocks_count : " +
            f"{source_indices_name}.length = {len(all_body_indices)} := by decide",
        f"theorem {source_indices_name}_nodup : {source_indices_name}.Nodup := by decide",
        f"theorem {coverage_name}_complete : {coverage_name}.all ArticleCoverage.complete = true := by decide",
        f"theorem {coverage_name}_valid : {coverage_name}.all ArticleCoverage.valid = true := by decide",
        "", "end RFElectionLaw.TverReferendum", "",
    ]
    return "\n".join(lines)


def render(data: dict) -> dict[str, str]:
    rows = []
    for article in data["articles"]:
        for p in article["provisions"]:
            rows.append({
                "act_id": ACT_ID, "article_number": article["article_number"],
                "article_label": article["article_label"], "article_title": article["article_title"],
                "provision_id": p["provision_id"], "parent_id": p["parent_id"],
                "statutory_number": p["statutory_number"], "provision_kind": p["provision_kind"],
                "status": p["status"], "norm_kind": p["norm_kind"], "who": p["who"],
                "what": p["text"], "quote": p["text"], "source_block_index": p["source_block_index"],
                "editorial_notes": " | ".join(p["editorial_notes"]),
                "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA,
                "source_provenance": data["source"]["reported_provenance"],
            })
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=CSV_COLUMNS, lineterminator=chr(10))
    writer.writeheader()
    writer.writerows(rows)
    jsonl = lambda items: "".join(
        json.dumps(item, ensure_ascii=False, separators=(",", ":")) + chr(10)
        for item in items
    )
    editorial = [
        {"act_id": ACT_ID, "article_number": a["article_number"], **item}
        for a in data["articles"] for item in a["editorial_notes"]
    ]
    structural = [
        {"act_id": ACT_ID, "article_number": a["article_number"], **item}
        for a in data["articles"] for item in a["structural_headings"]
    ]
    article_status = [
        {
            "act_id": ACT_ID,
            "article_number": a["article_number"],
            "article_label": a["article_label"],
            "article_title": a["article_title"],
            "status": a["article_status"],
            "repeal_evidence": a["article_repeal_evidence"],
            "heading_source_block_index": a["heading_source_block_index"],
            "source_path": data["source"]["path"],
            "source_sha256": SOURCE_SHA,
            "source_provenance": data["source"]["reported_provenance"],
        }
        for a in data["articles"]
    ]
    appendices = [
        {
            "act_id": ACT_ID,
            **{k: v for k, v in appendix.items() if k != "source_blocks"},
            "source_path": data["source"]["path"],
            "source_sha256": SOURCE_SHA,
            "source_provenance": data["source"]["reported_provenance"],
        }
        for appendix in data["appendices"]
    ]
    summary = {
        "schema_version": 1, "act_id": ACT_ID, "citation": CITATION,
        "package": PACKAGE, "as_of": data["as_of"],
        "formalization_status": data["formalization_status"], "source": data["source"],
        "edition": data["edition"], "amendment_context": data["amendment_context"],
        "counts": data["counts"], "legal_interpretation_proven": False,
        "current_edition_proven": False,
        "coverage_effect": "none; act coverage remains locator_pending",
        "numbered_articles_after_55_found": data["numbered_articles_after_55_found"],
    }
    amendment = {
        "act_id": ACT_ID, "amendment_citation": "Закон Тверской области от 07.12.2026 № 75-ЗО",
        "publication_number": "6900202612100005", "publication_date": "2026-12-10",
        "official_publication_url": "https://publication.pravo.gov.ru/Document/View/6900202612100005",
        "affected_articles_in_secondary_transcription": [1, 2, 4, 7, 8, 9, 11, 12, 13],
        "package_articles": ["51", "52", "53", "54", "55"],
        "package_appendices": [1, 2],
        "package_articles_listed_as_affected": [],
        "reconciliation_status": "open; amendment not merged into supplied base-law snapshot",
        "provenance": "Secondary transcription only; no amended wording is used as verbatim Lean text. Absence of package articles from its list is not proof of no amendment.",
    }
    return {
        "RFElectionLaw/TverReferendum/Articles51_55_Appendices1_2.lean": render_lean(data),
        "data/tver_referendum_articles51_55_appendices1_2_metadata.json": json.dumps(data, ensure_ascii=False, indent=2) + chr(10),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-rules.jsonl": jsonl(rows),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-rules.csv": stream.getvalue(),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-editorial-notes.jsonl": jsonl(editorial),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-structural-headings.jsonl": jsonl(structural),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-article-status.jsonl": jsonl(article_status),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-appendices.jsonl": jsonl(appendices),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-amendment-impact.jsonl": jsonl([amendment]),
        "results/tver-referendum-26-zo-articles51-55-appendices1-2-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + chr(10),
    }


def main() -> int:
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--check", action="store_true")
    args = cli.parse_args()
    blocks, manifest, _ = load_source_blocks()
    data = build_metadata(blocks, manifest)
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
        print("Tver referendum law Articles 51–55 and Appendices 1–2 outputs are reproducible.")
    else:
        print(json.dumps(data["counts"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
