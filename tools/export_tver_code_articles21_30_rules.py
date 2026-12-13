#!/usr/bin/env python3
"""Generate the Tver Election Code Articles 21–30 Lean and machine-readable outputs."""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import re
import sys
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from parse_official_export import BlockTextParser

SOURCE_PATH = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"
MANIFEST_PATH = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json"
ACT_ID = "tver-code-20-zo-2003"
CITATION = "Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»"
SOURCE_URL = "http://pravo.gov.ru/proxy/ips/?savertf=&nd=117032849&page=all"
WHO = "Субъект, указанный в тексте положения"
COMMISSION_PREAMBLE = "На территории Тверской области действуют территориальные избирательные комиссии со следующими наименованиями:"

ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\.\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
EDITORIAL_RE = re.compile(
    r"^\s*\((?:наименовани[ея]|статья|пункт(?:ы)?|абзац(?:ы)?|подпункт(?:ы)?|часть|части)[\s\S]*?"
    r"(?:дополнен|дополнена|дополнено|дополнены|в редакции|изложен|изложена|утратил силу|утратили силу|исключен|исключены)",
    re.I,
)
SECTION_RE = re.compile(r"^(?:ГЛАВА|РАЗДЕЛ|ПОДРАЗДЕЛ)\s+", re.I)
STATUS_RANGE_RE = re.compile(
    r"(?:Пункты|Пункт)\s+(\d+)(?:\s*[-–]\s*(\d+))?\s+(утратили силу|утратил силу|исключены|исключен)",
    re.I,
)
STATUS_ABZAC_RE = re.compile(
    r"Абзац\s+([А-Яа-яё0-9-]+)\s+(утратил силу|утратили силу|исключен|исключены)",
    re.I,
)

COLUMNS = [
    "act_id", "article_number", "article_label", "article_title", "provision_id",
    "parent_id", "statutory_number", "provision_kind", "status", "norm_kind",
    "who", "what", "quote", "source_block", "source_path", "source_sha256",
    "source_provenance",
]
OUT_PATHS = [
    "data/tver_code_articles21_30_metadata.json",
    "RFElectionLaw/TverElectionCode/Articles21_30.lean",
    "results/tver-code-articles21-30-rules.jsonl",
    "results/tver-code-articles21-30-rules.csv",
    "results/tver-code-articles21-30-structured-lists.jsonl",
    "results/tver-code-articles21-30-status-references.jsonl",
    "results/tver-code-articles21-30-editorial-notes.jsonl",
    "results/tver-code-articles21-30-summary.json",
]


def norm_kind(text: str) -> str:
    if re.search(r"не\s+вправе|не\s+имеют\s+права|не\s+имеет\s+права|не\s+допускается|не\s+могут\s+быть\s+избран|запрещ", text, re.I):
        return "prohibition"
    if re.search(r"обязан|обязаны|должен|должны", text, re.I):
        return "duty"
    if re.search(r"имеет\s+право|имеют\s+право|обладает\s+правом|вправе", text, re.I):
        return "right"
    if re.search(r"разрешается|может\s+быть\s+использован|может\s+осуществ", text, re.I):
        return "permission"
    if re.search(r"назначаются|назначается|проводятся|проводится|порядок\s+организации|осуществляется|устанавливаются|определяется\s+порядок", text, re.I):
        return "procedure"
    if re.search(r"является|имеет\s+прямое\s+действие|применяется", text, re.I):
        return "effect"
    return "other"


def provision_status(text: str) -> str:
    numeric = NUMBER_RE.match(text)
    letter = LETTER_RE.match(text)
    value = numeric.group(3) if numeric else (letter.group(2) if letter else text)
    value = value.strip().lstrip("(").strip().lower()
    if value.startswith(("утратил силу", "утратила силу", "утратило силу", "утратили силу")):
        return "repealed"
    if value.startswith(("исключен", "исключена", "исключено", "исключены")):
        return "excluded"
    return "active"


def parse_source() -> dict:
    raw = SOURCE_PATH.read_bytes()
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    digest = hashlib.sha256(raw).hexdigest()
    if len(raw) != manifest["source_byte_length"] or digest != manifest["source_sha256"]:
        raise ValueError("MHTML bytes do not match the source manifest")

    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    if len(html_parts) != 1:
        raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError("MHTML HTML part has no decodable payload")
    html = html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict")
    if len(html_bytes) != manifest["html_payload_byte_length"]:
        raise ValueError("HTML payload length does not match the source manifest")
    html_digest = hashlib.sha256(html_bytes).hexdigest()
    if html_digest != manifest["html_payload_sha256"]:
        raise ValueError("HTML payload SHA-256 does not match the source manifest")

    parser = BlockTextParser()
    parser.feed(html)
    parser.close()
    blocks = [item["text"] for item in parser.blocks]
    headings = []
    for index, value in enumerate(blocks):
        match = ARTICLE_RE.match(value)
        if match:
            headings.append({"index": index, "number": match.group(1), "title": match.group(2).strip()})

    expected_labels = ["21", "22", "23", "24", "24-1", "25", "26", "27", "28", "28-1", "29", "30"]
    wanted = set(expected_labels)
    articles = []
    for position, heading in enumerate(headings):
        if heading["number"] not in wanted:
            continue
        stop = headings[position + 1]["index"] if position + 1 < len(headings) else len(blocks)
        body = blocks[heading["index"] + 1:stop]
        provisions = []
        article_editorial_notes = []
        status_references = []
        structural_headings = []
        structured_lists = []
        current_parent = None
        active_list = None
        child_counts: dict[str, int] = {}

        for source_block, text in enumerate(body, start=1):
            if heading["number"] == "22" and text == COMMISSION_PREAMBLE:
                active_list = {
                    "list_id": "article-22/territorial-commissions",
                    "list_kind": "territorial_commission_names",
                    "source_block": source_block,
                    "preamble": text,
                    "entries": [],
                }
                structured_lists.append(active_list)
                continue

            if active_list is not None:
                entry = re.match(r"^(\d+)\)\s*(.*)$", text)
                if entry:
                    active_list["entries"].append({
                        "number": entry.group(1),
                        "status": provision_status(text),
                        "designation": entry.group(2),
                        "quote": text,
                        "source_block": source_block,
                    })
                    continue
                active_list = None

            if SECTION_RE.match(text):
                structural_headings.append({"source_block": source_block, "text": text})
                continue

            if EDITORIAL_RE.match(text):
                article_editorial_notes.append({"source_block": source_block, "text": text})
                range_match = STATUS_RANGE_RE.search(text)
                paragraph_match = STATUS_ABZAC_RE.search(text)
                if range_match:
                    first = int(range_match.group(1))
                    last = int(range_match.group(2) or range_match.group(1))
                    status = "repealed" if "утрат" in range_match.group(3).lower() else "excluded"
                    for target in range(first, last + 1):
                        status_references.append({
                            "target_id": f"article-{heading['number']}/paragraph-{target}",
                            "target_kind": "paragraph",
                            "target_label": str(target),
                            "status": status,
                            "source_block": source_block,
                            "quote": text,
                        })
                elif paragraph_match:
                    target = paragraph_match.group(1)
                    status = "repealed" if "утрат" in paragraph_match.group(2).lower() else "excluded"
                    status_references.append({
                        "target_id": f"{current_parent or ('article-' + heading['number'])}/unnumbered-{target}",
                        "target_kind": "unnumbered_paragraph",
                        "target_label": target,
                        "parent_id": current_parent,
                        "status": status,
                        "source_block": source_block,
                        "quote": text,
                    })
                continue

            numeric = NUMBER_RE.match(text)
            letter = LETTER_RE.match(text)
            if numeric or letter:
                is_letter = letter is not None
                number = letter.group(1) if is_letter else numeric.group(1)
                marker = ")" if is_letter else numeric.group(2)
                parent_id = current_parent if is_letter else None
                provision_kind = "subitem" if is_letter else ("item" if marker == ")" else "paragraph")
                provision_id = (
                    f"{parent_id}/subitem-{number}"
                    if is_letter
                    else f"article-{heading['number']}/{'item' if marker == ')' else 'paragraph'}-{number}"
                )
                status = provision_status(text)
                record = {
                    "provision_id": provision_id,
                    "number": number,
                    "parent_id": parent_id,
                    "provision_kind": provision_kind,
                    "status": status,
                    "source_block": source_block,
                    "text": text,
                }
                if status == "active":
                    record["norm_kind"] = norm_kind(text)
                    record["who"] = WHO
                else:
                    record["status_evidence"] = text
                provisions.append(record)
                if not is_letter:
                    current_parent = provision_id
                continue

            if current_parent:
                sequence = child_counts.get(current_parent, 0) + 1
                child_counts[current_parent] = sequence
                provision_id = f"{current_parent}/block-{sequence}"
                status = provision_status(text)
                record = {
                    "provision_id": provision_id,
                    "number": None,
                    "parent_id": current_parent,
                    "provision_kind": "subitem",
                    "status": status,
                    "source_block": source_block,
                    "text": text,
                }
                if status == "active":
                    record["norm_kind"] = norm_kind(text)
                    record["who"] = WHO
                else:
                    record["status_evidence"] = text
                provisions.append(record)
            else:
                sequence = sum(
                    1 for p in provisions
                    if p["parent_id"] is None and p["provision_kind"] == "article_body"
                ) + 1
                provisions.append({
                    "provision_id": f"article-{heading['number']}/body-{sequence}",
                    "number": None,
                    "parent_id": None,
                    "provision_kind": "article_body",
                    "status": "active",
                    "source_block": source_block,
                    "text": text,
                    "norm_kind": norm_kind(text),
                    "who": WHO,
                })

        articles.append({
            "article_number": int(heading["number"].split("-")[0]),
            "article_label": heading["number"],
            "article_title": heading["title"],
            "source_block_count": len(body),
            "provisions": provisions,
            "article_editorial_notes": article_editorial_notes,
            "status_references": status_references,
            "structural_headings": structural_headings,
            "structured_lists": structured_lists,
        })

    if [a["article_label"] for a in articles] != expected_labels:
        raise ValueError("source did not yield the complete Articles 21–30 range")

    all_provisions = [p for article in articles for p in article["provisions"]]
    all_notes = [n for article in articles for n in article["article_editorial_notes"]]
    all_status_references = [r for article in articles for r in article["status_references"]]
    all_lists = [item for article in articles for item in article["structured_lists"]]
    all_list_entries = [entry for item in all_lists for entry in item["entries"]]
    counts = {
        "article_count": len(articles),
        "source_block_count": sum(a["source_block_count"] for a in articles),
        "provision_count": len(all_provisions),
        "active": sum(p["status"] == "active" for p in all_provisions),
        "repealed": sum(p["status"] == "repealed" for p in all_provisions),
        "excluded": sum(p["status"] == "excluded" for p in all_provisions),
        "editorial_note_count": len(all_notes),
        "status_reference_count": len(all_status_references),
        "structural_heading_count": sum(len(a["structural_headings"]) for a in articles),
        "structured_list_count": len(all_lists),
        "structured_list_entry_count": len(all_list_entries),
        "active_structured_list_entries": sum(e["status"] == "active" for e in all_list_entries),
        "repealed_structured_list_entries": sum(e["status"] == "repealed" for e in all_list_entries),
        "excluded_structured_list_entries": sum(e["status"] == "excluded" for e in all_list_entries),
    }
    expected_counts = {
        "article_count": 12, "source_block_count": 402, "provision_count": 338,
        "active": 323, "repealed": 9, "excluded": 6,
        "editorial_note_count": 19, "status_reference_count": 7,
        "structural_heading_count": 1, "structured_list_count": 1,
        "structured_list_entry_count": 43, "active_structured_list_entries": 42,
        "repealed_structured_list_entries": 1, "excluded_structured_list_entries": 0,
    }
    if counts != expected_counts:
        raise ValueError(f"unexpected Articles 21–30 structure: {counts}")

    for article in articles:
        ids = [provision["provision_id"] for provision in article["provisions"]]
        if len(ids) != len(set(ids)):
            raise ValueError(f"duplicate provision IDs in Article {article['article_label']}")
        id_set = set(ids)
        if any(p["parent_id"] is not None and p["parent_id"] not in id_set for p in article["provisions"]):
            raise ValueError(f"unresolved parent ID in Article {article['article_label']}")
        assigned = (
            [p["source_block"] for p in article["provisions"]]
            + [n["source_block"] for n in article["article_editorial_notes"]]
            + [h["source_block"] for h in article["structural_headings"]]
            + [block for item in article["structured_lists"] for block in
               [item["source_block"], *[entry["source_block"] for entry in item["entries"]]]]
        )
        if sorted(assigned) != list(range(1, article["source_block_count"] + 1)):
            raise ValueError(f"source text block gap in Article {article['article_label']}")

    prior_path = ROOT / "data/tver_code_articles11_20_metadata.json"
    if prior_path.exists():
        prior = json.loads(prior_path.read_text(encoding="utf-8"))
        headings_by_number = {h["number"]: h for h in headings}
        for article in prior["articles"]:
            heading = headings_by_number.get(article["article_label"])
            if heading is None:
                raise ValueError(f"missing prior source heading {article['article_label']}")
            heading_position = next(i for i, h in enumerate(headings) if h["number"] == article["article_label"])
            stop = headings[heading_position + 1]["index"] if heading_position + 1 < len(headings) else len(blocks)
            source_body = blocks[heading["index"] + 1:stop]
            for provision in article["provisions"]:
                if provision["source_block"] > 0 and source_body[provision["source_block"] - 1] != provision["text"]:
                    raise ValueError(f"previous package source text mismatch: {article['article_label']} block {provision['source_block']}")

    return {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "package": "articles-21-30",
        "as_of": "2026-12-13",
        "status": "provisional_formalization_from_user_supplied_http_copy",
        "edition_note": (
            "The supplied MHTML is a research input from the 2026-12-11 intake. "
            "The MHTML itself has no TLS-authenticated retrieval evidence. "
            "Article 22 includes the 2026 amendment that repealed list item 36; "
            "Article 30 preserves repeal references without synthesizing missing provision text."
        ),
        "source": {
            "path": manifest["archive_path"],
            "manifest_path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json",
            "source_kind": manifest["source_kind"],
            "source_sha256": digest,
            "source_byte_length": len(raw),
            "html_payload_sha256": html_digest,
            "html_payload_byte_length": len(html_bytes),
            "reported_provenance": manifest["reported_provenance"],
            "official_locator": manifest["official_portal_locator"],
            "transport_security": "unencrypted_http",
            "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; coverage remains locator_recorded",
        },
        "parser": {
            "implementation": "tools/parse_official_export.py::BlockTextParser plus provision grouping in tools/export_tver_code_articles21_30_rules.py",
            "numbering_policy": "Statutory article labels and provision numbers are retained as strings, including hyphenated, dotted and Cyrillic-letter forms. Gaps are preserved and no missing provision is synthesized.",
            "parent_policy": "Unnumbered source paragraphs are attached to a numbered parent only when they follow that parent in the source; article-body paragraphs use technical body-N IDs.",
            "status_policy": "Explicit repeal/exclusion statements at the beginning of a numbered or lettered provision set its status; plural amendment notes that refer to absent paragraph ranges are stored as status references, not synthetic provisions.",
            "editorial_note_policy": "Standalone amendment notes are retained separately with their source block positions and are not converted into active provisions.",
            "structured_list_policy": "Article 22's 43-item list of territorial election commissions is preserved as structured entity data. It is not modelled as 43 legal Norms; item 36 is explicitly repealed.",
            "structural_heading_policy": "Chapter and section headings inside article boundaries are preserved separately and are not treated as legal provisions.",
            "norm_kind_policy": "NormKind labels are provisional lexical classifications. Actor labels are deliberately generic; the Lean model does not decide legal interpretation or facts.",
        },
        "counts": counts,
        "articles": articles,
    }


def lean_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def norm_name(article_label: str, provision_index: int) -> str:
    return f"tverArticle{article_label.replace('-', '_')}Norm{provision_index + 1}"


def coverage_name(article_label: str) -> str:
    return f"tverArticle{article_label.replace('-', '_')}Coverage"


def render_lean(data: dict) -> str:
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.TverElectionCode",
        "open RFElectionLaw.LegalNorm", "",
        "/-!",
        "Provisional provision-level formalization of Articles 21–30 (including inserted Articles 24-1 and 28-1) of the Tver Oblast Election Code (Law No. 20-ZO of 7 April 2003).",
        f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {data['source']['source_sha256']}.",
        "The source is a user-supplied MHTML export reported as downloaded over unencrypted HTTP; server TLS authentication is absent.",
        "This module preserves statutory structure and literal text. It does not claim an authenticated official capture or raise the act coverage stage.",
        "Each active structural provision has one typed Norm with a verbatim extracted quote. Repealed and excluded provisions remain visible without active Norms.",
        "Article 22's 43 commission-name entries and Article 30's seven repeal references are modelled separately from legal Norms.",
        "Lean proves inventory completeness and internal validity only; NormKind and actor annotations are provisional.",
        "Exact inserted article labels are stored in ArticleCoverage.articleLabel. No missing statutory text is synthesized.",
        "-/", "",
    ]
    all_norm_names = []
    for article in data["articles"]:
        norm_names = []
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                norm_names.append(None)
                continue
            name = norm_name(article["article_label"], index)
            norm_names.append(name)
            all_norm_names.append(name)
            lines.extend([
                f"def {name} : Norm := {{",
                f"  kind := .{provision['norm_kind']},",
                f"  who := {lean_string(provision['who'])},",
                f"  what := {lean_string(provision['text'])},",
                f"  quote := {lean_string(provision['text'])}",
                "}", "",
            ])
        coverage = coverage_name(article["article_label"])
        lines.extend([
            f"def {coverage} : ArticleCoverage := {{",
            f"  articleNumber := {article['article_number']},",
            f"  articleLabel := {lean_string(article['article_label'])},",
            "  expectedProvisionIds := [" + ", ".join(lean_string(p["provision_id"]) for p in article["provisions"]) + "],",
            "  provisions := [",
        ])
        for index, provision in enumerate(article["provisions"]):
            rules = f"[{norm_names[index]}]" if norm_names[index] else "[]"
            comma = "," if index + 1 < len(article["provisions"]) else ""
            lines.append(
                f"    {{ id := {lean_string(provision['provision_id'])}, status := .{provision['status']}, rules := {rules} }}{comma}"
            )
        lines.extend([
            "  ]", "}", "",
            f"theorem {coverage}_complete : {coverage}.complete = true := by decide",
            f"theorem {coverage}_valid : {coverage}.valid = true := by decide", "",
        ])

    list_entries = [
        entry for article in data["articles"] for item in article["structured_lists"] for entry in item["entries"]
    ]
    status_references = [
        reference for article in data["articles"] for reference in article["status_references"]
    ]
    lines.extend([
        "structure TerritorialCommissionEntry where",
        "  number : String",
        "  designation : String",
        "  status : ProvisionStatus",
        "  quote : String",
        "  deriving Repr", "",
        "def tverTerritorialCommissionEntries : List TerritorialCommissionEntry :=",
        "  [",
    ])
    for index, entry in enumerate(list_entries):
        comma = "," if index + 1 < len(list_entries) else ""
        lines.append(
            f"    {{ number := {lean_string(entry['number'])}, designation := {lean_string(entry['designation'])}, status := .{entry['status']}, quote := {lean_string(entry['quote'])} }}{comma}"
        )
    lines.extend([
        "  ]", "",
        "theorem tverTerritorialCommissionEntries_count : tverTerritorialCommissionEntries.length = 43 := by decide",
        "theorem tverTerritorialCommissionEntries_active_count :",
        "    (tverTerritorialCommissionEntries.filter (fun entry => decide (entry.status = .active))).length = 42 := by decide",
        "theorem tverTerritorialCommissionEntries_repealed_count :",
        "    (tverTerritorialCommissionEntries.filter (fun entry => decide (entry.status = .repealed))).length = 1 := by decide",
        "theorem tverTerritorialCommissionEntries_numbers_unique :",
        "    (tverTerritorialCommissionEntries.map TerritorialCommissionEntry.number).Nodup := by decide", "",
        "structure HistoricalStatusReference where",
        "  targetId : String",
        "  status : ProvisionStatus",
        "  quote : String",
        "  deriving Repr", "",
        "def tverCodeArticles21_30StatusReferences : List HistoricalStatusReference :=",
        "  [",
    ])
    for index, reference in enumerate(status_references):
        comma = "," if index + 1 < len(status_references) else ""
        lines.append(
            f"    {{ targetId := {lean_string(reference['target_id'])}, status := .{reference['status']}, quote := {lean_string(reference['quote'])} }}{comma}"
        )
    lines.extend([
        "  ]", "",
        "theorem tverCodeArticles21_30StatusReferenceCount : tverCodeArticles21_30StatusReferences.length = 7 := by decide",
        "theorem tverCodeArticles21_30StatusReferenceTargetsUnique :",
        "    (tverCodeArticles21_30StatusReferences.map HistoricalStatusReference.targetId).Nodup := by decide", "",
    ])

    aggregate = ", ".join(coverage_name(article["article_label"]) for article in data["articles"])
    lines.extend([
        f"def tverCodeArticles21_30Coverage : List ArticleCoverage := [{aggregate}]", "",
        "def tverCodeArticles21_30Norms : List Norm := [" + ", ".join(all_norm_names) + "]", "",
        "theorem tverCodeArticles21_30_article_count : tverCodeArticles21_30Coverage.length = 12 := by decide",
        "theorem tverCodeArticles21_30_provision_count :",
        "    (tverCodeArticles21_30Coverage.flatMap (fun coverage => coverage.provisions)).length = 338 := by decide",
        "theorem tverCodeArticles21_30_active_provision_count :",
        "    ((tverCodeArticles21_30Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = 323 := by decide",
        "theorem tverCodeArticles21_30_repealed_provision_count :",
        "    ((tverCodeArticles21_30Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = 9 := by decide",
        "theorem tverCodeArticles21_30_excluded_provision_count :",
        "    ((tverCodeArticles21_30Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .excluded))).length = 6 := by decide",
        "theorem tverCodeArticles21_30_norm_count : tverCodeArticles21_30Norms.length = 323 := by decide",
        "theorem tverCodeArticles21_30_complete : tverCodeArticles21_30Coverage.all ArticleCoverage.complete = true := by decide",
        "theorem tverCodeArticles21_30_valid : tverCodeArticles21_30Coverage.all ArticleCoverage.valid = true := by decide", "",
        "end RFElectionLaw.TverElectionCode", "",
    ])
    return "\n".join(lines)


def render_records(data: dict) -> list[dict]:
    records = []
    for article in data["articles"]:
        for provision in article["provisions"]:
            active = provision["status"] == "active"
            records.append({
                "act_id": data["act_id"],
                "article_number": str(article["article_number"]),
                "article_label": article["article_label"],
                "article_title": article["article_title"],
                "provision_id": provision["provision_id"],
                "parent_id": provision["parent_id"],
                "statutory_number": provision["number"],
                "provision_kind": provision["provision_kind"],
                "status": provision["status"],
                "norm_kind": provision.get("norm_kind"),
                "who": provision.get("who"),
                "what": provision["text"] if active else None,
                "quote": provision["text"],
                "source_block": provision["source_block"],
                "source_path": data["source"]["path"],
                "source_sha256": data["source"]["source_sha256"],
                "source_provenance": data["source"]["source_kind"],
            })
    return records


def render_outputs(data: dict) -> dict[str, str]:
    metadata_text = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    records = render_records(data)
    jsonl_text = "".join(
        json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n"
        for record in records
    )
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=COLUMNS, lineterminator="\n")
    writer.writeheader()
    writer.writerows(records)

    structured_list_records = []
    for article in data["articles"]:
        for item in article["structured_lists"]:
            structured_list_records.append({
                "record_type": "preamble",
                "act_id": data["act_id"],
                "article_label": article["article_label"],
                "list_id": item["list_id"],
                "list_kind": item["list_kind"],
                "source_block": item["source_block"],
                "quote": item["preamble"],
                "source_path": data["source"]["path"],
                "source_sha256": data["source"]["source_sha256"],
            })
            for entry in item["entries"]:
                structured_list_records.append({
                    "record_type": "entry",
                    "act_id": data["act_id"],
                    "article_label": article["article_label"],
                    "list_id": item["list_id"],
                    "number": entry["number"],
                    "designation": entry["designation"],
                    "status": entry["status"],
                    "source_block": entry["source_block"],
                    "quote": entry["quote"],
                    "source_path": data["source"]["path"],
                    "source_sha256": data["source"]["source_sha256"],
                })
    structured_lists_text = "".join(
        json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n"
        for record in structured_list_records
    )

    status_reference_records = []
    for article in data["articles"]:
        for reference in article["status_references"]:
            status_reference_records.append({
                "act_id": data["act_id"],
                "article_label": article["article_label"],
                **reference,
                "source_path": data["source"]["path"],
                "source_sha256": data["source"]["source_sha256"],
            })
    status_references_text = "".join(
        json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n"
        for record in status_reference_records
    )

    editorial_note_records = []
    for article in data["articles"]:
        for note in article["article_editorial_notes"]:
            editorial_note_records.append({
                "act_id": data["act_id"],
                "article_label": article["article_label"],
                "source_block": note["source_block"],
                "note_text": note["text"],
                "source_path": data["source"]["path"],
                "source_sha256": data["source"]["source_sha256"],
            })
    editorial_notes_text = "".join(
        json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n"
        for record in editorial_note_records
    )

    summary = {
        "schema_version": 1,
        "act_id": data["act_id"],
        "package": data["package"],
        "as_of": data["as_of"],
        "source_sha256": data["source"]["source_sha256"],
        "source_path": data["source"]["path"],
        "formalization_status": data["status"],
        "coverage_stage": "locator_recorded",
        **data["counts"],
        "norm_count": data["counts"]["active"],
        "rule_classification": "provisional_lexical_normkind_annotations",
        "legal_interpretation_proven": "no",
        "articles": [
            {
                "article_number": article["article_number"],
                "article_label": article["article_label"],
                "article_title": article["article_title"],
                "source_block_count": article["source_block_count"],
                "provision_count": len(article["provisions"]),
                "active": sum(p["status"] == "active" for p in article["provisions"]),
                "repealed": sum(p["status"] == "repealed" for p in article["provisions"]),
                "excluded": sum(p["status"] == "excluded" for p in article["provisions"]),
                "editorial_note_count": len(article["article_editorial_notes"]),
                "status_reference_count": len(article["status_references"]),
                "structural_heading_count": len(article["structural_headings"]),
                "structured_list_count": len(article["structured_lists"]),
                "structured_list_entry_count": sum(len(item["entries"]) for item in article["structured_lists"]),
            }
            for article in data["articles"]
        ],
    }
    return {
        OUT_PATHS[0]: metadata_text,
        OUT_PATHS[1]: render_lean(data),
        OUT_PATHS[2]: jsonl_text,
        OUT_PATHS[3]: stream.getvalue(),
        OUT_PATHS[4]: structured_lists_text,
        OUT_PATHS[5]: status_references_text,
        OUT_PATHS[6]: editorial_notes_text,
        OUT_PATHS[7]: json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if generated outputs differ from committed files")
    args = parser.parse_args()
    outputs = render_outputs(parse_source())
    if args.check:
        mismatches = []
        for relative_path, expected in outputs.items():
            path = ROOT / relative_path
            if not path.exists() or path.read_text(encoding="utf-8") != expected:
                mismatches.append(relative_path)
        if mismatches:
            print("Generated outputs differ: " + ", ".join(mismatches), file=sys.stderr)
            return 1
        print("Tver Election Code Articles 21–30 exports are reproducible.")
        return 0
    for relative_path, content in outputs.items():
        path = ROOT / relative_path
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    print(json.dumps(parse_source()["counts"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
