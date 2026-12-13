#!/usr/bin/env python3
"""Generate the Tver Election Code Articles 11–20 Lean and machine-readable outputs."""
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

ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\.\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
EDITORIAL_RE = re.compile(
    r"^\s*\((?:статья|пункт|абзац|подпункт|часть)[\s\S]*?"
    r"(?:дополнен|дополнена|дополнено|в редакции|изложен|изложена)",
    re.I,
)
SECTION_RE = re.compile(r"^(?:ГЛАВА|РАЗДЕЛ|ПОДРАЗДЕЛ)\s+", re.I)

COLUMNS = [
    "act_id", "article_number", "article_label", "article_title", "provision_id",
    "parent_id", "statutory_number", "provision_kind", "status", "norm_kind",
    "who", "what", "quote", "editorial_notes", "source_path", "source_sha256",
    "source_provenance",
]
OUT_PATHS = [
    "data/tver_code_articles11_20_metadata.json",
    "RFElectionLaw/TverElectionCode/Articles11_20.lean",
    "results/tver-code-articles11-20-rules.jsonl",
    "results/tver-code-articles11-20-rules.csv",
    "results/tver-code-articles11-20-summary.json",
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
    value = numeric.group(3).strip() if numeric else text.strip()
    value = value.lstrip("(").strip()
    value = re.sub(r"^абзац\.?\s*", "", value, flags=re.I).strip()
    value = value.lstrip("(").strip().lower()
    if value.startswith(("утратил силу", "утратила силу", "утратило силу")):
        return "repealed"
    if value.startswith(("исключен", "исключена", "исключено")):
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
            headings.append({
                "index": index,
                "number": match.group(1),
                "title": match.group(2).strip(),
            })

    expected_labels = ["11", "11-1", "11-2", *[str(number) for number in range(12, 21)]]
    wanted = set(expected_labels)
    articles = []
    for position, heading in enumerate(headings):
        if heading["number"] not in wanted:
            continue
        stop = headings[position + 1]["index"] if position + 1 < len(headings) else len(blocks)
        body = blocks[heading["index"] + 1:stop]
        provisions = []
        structural_headings = []
        article_editorial_notes = []
        current_parent = None
        child_counts: dict[str, int] = {}

        for source_block, text in enumerate(body, start=1):
            numeric = NUMBER_RE.match(text)
            letter = LETTER_RE.match(text)

            if SECTION_RE.match(text):
                structural_headings.append({"source_block": source_block, "text": text})
                continue

            if EDITORIAL_RE.match(text):
                parent = (
                    next((p for p in provisions if p["provision_id"] == current_parent), None)
                    if current_parent else (provisions[-1] if provisions else None)
                )
                if parent is not None:
                    parent["editorial_notes"].append(text)
                else:
                    article_editorial_notes.append(text)
                continue

            if numeric or letter:
                is_letter = letter is not None
                number = letter.group(1) if is_letter else numeric.group(1)
                marker = ")" if is_letter else numeric.group(2)
                parent_id = current_parent if is_letter else None
                provision_kind = "subitem" if is_letter else ("item" if marker == ")" else "paragraph")
                provision_id = (
                    f"{parent_id}/subitem-{number}"
                    if is_letter else
                    f"article-{heading['number']}/{'item' if marker == ')' else 'paragraph'}-{number}"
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
                    "editorial_notes": [],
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
                    "editorial_notes": [],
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
                    "editorial_notes": [],
                    "norm_kind": norm_kind(text),
                    "who": WHO,
                })

        if heading["number"] == "20" and not provisions and re.match(r"^\s*\(?\s*утратила силу", heading["title"], re.I):
            heading_text = blocks[heading["index"]]
            provisions.append({
                "provision_id": "article-20/heading",
                "number": None,
                "parent_id": None,
                "provision_kind": "article_status",
                "status": "repealed",
                "source_block": 0,
                "text": heading_text,
                "editorial_notes": [],
                "status_evidence": heading_text,
            })

        articles.append({
            "article_number": int(heading["number"].split("-")[0]),
            "article_label": heading["number"],
            "article_title": heading["title"],
            "source_block_count": len(body),
            "structural_headings": structural_headings,
            "article_editorial_notes": article_editorial_notes,
            "provisions": provisions,
        })

    if [a["article_label"] for a in articles] != expected_labels:
        raise ValueError("source did not yield the complete Articles 11–20 range")

    all_provisions = [p for article in articles for p in article["provisions"]]
    counts = {
        "article_count": len(articles),
        "source_block_count": sum(a["source_block_count"] for a in articles),
        "provision_count": len(all_provisions),
        "active": sum(p["status"] == "active" for p in all_provisions),
        "repealed": sum(p["status"] == "repealed" for p in all_provisions),
        "excluded": sum(p["status"] == "excluded" for p in all_provisions),
        "editorial_note_count": sum(len(p["editorial_notes"]) for p in all_provisions)
            + sum(len(a["article_editorial_notes"]) for a in articles),
    }
    expected_counts = {
        "article_count": 12,
        "source_block_count": 180,
        "provision_count": 171,
        "active": 165,
        "repealed": 5,
        "excluded": 1,
        "editorial_note_count": 8,
    }
    if counts != expected_counts:
        raise ValueError(f"unexpected Articles 11–20 structure: {counts}")

    return {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "package": "articles-11-20",
        "as_of": "2026-12-13",
        "status": "provisional_formalization_from_user_supplied_http_copy",
        "edition_note": (
            "The supplied MHTML is a research input from the 2026-12-11 intake. "
            "The official locator and the 2026-11-10 amendment date are recorded in the source-chain registry; "
            "the MHTML itself has no TLS-authenticated retrieval evidence."
        ),
        "source": {
            "path": manifest["archive_path"],
            "manifest_path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json",
            "source_kind": manifest["source_kind"],
            "source_sha256": digest,
            "source_byte_length": len(raw),
            "html_payload_sha256": html_digest,
            "html_payload_byte_length": len(html_bytes),
            "reported_download_url": SOURCE_URL,
            "official_locator": manifest["official_portal_locator"],
            "transport_security": "unencrypted_http",
            "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; coverage remains locator_recorded",
        },
        "parser": {
            "implementation": "tools/parse_official_export.py::BlockTextParser plus provision grouping in tools/export_tver_code_articles11_20_rules.py",
            "numbering_policy": "Statutory article labels and provision numbers are retained as strings, including hyphenated, dotted and Cyrillic-letter forms. Gaps are preserved and no missing number is synthesized.",
            "parent_policy": "Unnumbered source paragraphs are attached to a numbered parent only when they follow that parent in the source; unnumbered article-body paragraphs use technical body-N IDs.",
            "status_policy": "Only explicit repeal/exclusion statements at the beginning of a provision or source paragraph set repealed/excluded status; a wholly repealed article is represented by its explicit article heading.",
            "editorial_note_policy": "Standalone article/part/item amendment notes are retained as editorial_notes and are not converted into active provisions.",
            "structural_heading_policy": "Section, chapter and subsection headings inside an article boundary are preserved as structural_headings and are not treated as legal provisions.",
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
        "Provisional provision-level formalization of Articles 11–20 (including inserted Articles 11-1 and 11-2) of the Tver Oblast Election Code (Law No. 20-ZO of 7 April 2003).",
        f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {data['source']['source_sha256']}.",
        "The source is a user-supplied MHTML export reported as downloaded over unencrypted HTTP; server TLS authentication is absent.",
        "This module preserves statutory structure and literal text. It does not claim an authenticated official capture or raise the act coverage stage.",
        "Each active structural record has one typed Norm with a verbatim extracted quote. Repealed and excluded records remain visible without active Norms.",
        "Lean proves inventory completeness and internal validity only; NormKind and actor annotations are provisional.",
        "Unnumbered source paragraphs use technical body/block IDs, not invented statutory numbering. Exact statutory article labels are stored in ArticleCoverage.articleLabel.",
        "-/", "",
    ]
    for article in data["articles"]:
        norm_names = []
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                norm_names.append(None)
                continue
            name = norm_name(article["article_label"], index)
            norm_names.append(name)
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
    aggregate = ", ".join(coverage_name(a["article_label"]) for a in data["articles"])
    lines.extend([
        f"def tverCodeArticles11_20Coverage : List ArticleCoverage := [{aggregate}]", "",
        "theorem tverCodeArticles11_20_count : tverCodeArticles11_20Coverage.length = 12 := by decide",
        "theorem tverCodeArticles11_20_complete : tverCodeArticles11_20Coverage.all ArticleCoverage.complete = true := by decide",
        "theorem tverCodeArticles11_20_valid : tverCodeArticles11_20Coverage.all ArticleCoverage.valid = true := by decide", "",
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
                "editorial_notes": provision["editorial_notes"],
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
    for record in records:
        row = dict(record)
        row["editorial_notes"] = json.dumps(row["editorial_notes"], ensure_ascii=False, separators=(",", ":"))
        writer.writerow(row)

    summary = {
        "schema_version": 1,
        "act_id": data["act_id"],
        "package": data["package"],
        "as_of": data["as_of"],
        "source_sha256": data["source"]["source_sha256"],
        "source_path": data["source"]["path"],
        "formalization_status": data["status"],
        "coverage_stage": "locator_recorded",
        "article_count": data["counts"]["article_count"],
        "source_block_count": data["counts"]["source_block_count"],
        "provision_count": data["counts"]["provision_count"],
        "active_provisions": data["counts"]["active"],
        "repealed_provisions": data["counts"]["repealed"],
        "excluded_provisions": data["counts"]["excluded"],
        "editorial_note_count": data["counts"]["editorial_note_count"],
        "rule_classification": "provisional_lexical_normkind_annotations",
        "legal_interpretation_proven": "no",
        "articles": [
            {
                "article_number": article["article_number"],
                "article_label": article["article_label"],
                "article_title": article["article_title"],
                "source_block_count": article["source_block_count"],
                "structural_heading_count": len(article["structural_headings"]),
                "provision_count": len(article["provisions"]),
                "active": sum(p["status"] == "active" for p in article["provisions"]),
                "repealed": sum(p["status"] == "repealed" for p in article["provisions"]),
                "excluded": sum(p["status"] == "excluded" for p in article["provisions"]),
                "editorial_note_count": sum(len(p["editorial_notes"]) for p in article["provisions"]),
            }
            for article in data["articles"]
        ],
    }
    return {
        OUT_PATHS[0]: metadata_text,
        OUT_PATHS[1]: render_lean(data),
        OUT_PATHS[2]: jsonl_text,
        OUT_PATHS[3]: stream.getvalue(),
        OUT_PATHS[4]: json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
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
        print("Tver Election Code Articles 11–20 exports are reproducible.")
        return 0
    for relative_path, content in outputs.items():
        path = ROOT / relative_path
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    print(json.dumps(parse_source()["counts"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
