#!/usr/bin/env python3
"""Generate provision-level outputs for Tver Referendum Law No. 26-ZO, Articles 41–50."""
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

from tver_referendum_75_zo_impact import make_amendment_context

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "articles-41-50"
LABELS = ["41", "42", "42.1", "43", "44", "45", "46", "47", "48", "49", "50"]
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
CSV_COLUMNS = [
    "act_id", "article_number", "article_label", "article_title", "provision_id",
    "parent_id", "statutory_number", "provision_kind", "status", "norm_kind",
    "who", "what", "quote", "source_block_index", "editorial_notes",
    "source_path", "source_sha256", "source_provenance",
]


def article_key(label: str) -> str:
    return label.replace("¹", "-1")


def parse_articles(blocks: list[str]) -> list[dict]:
    headings = []
    for index, text in enumerate(blocks):
        match = ARTICLE_RE.match(text)
        if match:
            headings.append({"index": index, "label": match.group(1), "title": match.group(2).strip()})
    articles = []
    for position, heading in enumerate(headings):
        label = heading["label"]
        if label not in LABELS:
            continue
        stop = headings[position + 1]["index"] if position + 1 < len(headings) else len(blocks)
        body = [
            {"source_block_index": index, "text": text}
            for index, text in enumerate(blocks[heading["index"] + 1:stop], start=heading["index"] + 1)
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
                # A note covering several repealed paragraphs has no single parent provision.
                note_parent = None if re.match(r"^\s*\(абзац(?:ы)?\s+\d", text, re.I) else current_parent
                editorial_notes.append({**item, "parent_id": note_parent})
                continue

            letter = LETTER_RE.match(text)
            numeric = NUMBER_RE.match(text)
            bullet = re.match(r"^[-–—]\s+(.+)$", text)
            if letter:
                number = letter.group(1)
                parent_id = current_parent
                provision_id = f"{parent_id}/subitem-{number}" if parent_id else f"article-{article_key(label)}/subitem-{number}"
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
                    provision_id = f"{parent_id}/item-{number}" if parent_id else f"article-{article_key(label)}/item-{number}"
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
                provision_id = f"{parent_id}/block-{child_counts[current_parent]}"
                provision_kind = "block"
                statutory_number = None
            else:
                body_count += 1
                parent_id = None
                provision_id = f"article-{article_key(label)}/body-{body_count}"
                provision_kind = "article_body"
                statutory_number = None

            status = "repealed" if re.search(r"\bутратил[ао]?\s+силу\b", text, re.I) else "active"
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
        article_status = "repealed" if re.search(r"\bутратил[ао]?\s+силу\b", heading["title"], re.I) else "active_or_unspecified"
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

    for article in articles:
        assigned = (
            [p["source_block_index"] for p in article["provisions"]]
            + [p["source_block_index"] for p in article["editorial_notes"]]
            + [p["source_block_index"] for p in article["structural_headings"]]
        )
        expected = list(range(
            article["heading_source_block_index"] + 1,
            article["heading_source_block_index"] + 1 + article["source_block_count"],
        ))
        if sorted(assigned) != expected or len(assigned) != len(set(assigned)):
            raise ValueError(f"Article {article['article_label']} source-block ownership mismatch")

    return articles



def reconcile_2022_law26_article48_item11(articles: list[dict], source_blocks: list[str]) -> dict:
    """Reconcile Article 48(5) with the explicit replacement instruction in Law No. 26-ZO."""
    article48 = next(article for article in articles if article["article_label"] == "48")
    provision = next(
        p for p in article48["provisions"]
        if p["provision_id"] == "article-48/paragraph-5"
    )
    phrase = "со дня опубликования официальных результатов референдума"
    missing_source_phrase = "хранится не менее одного года"
    missing_source_phrase_blocks = [
        index for index, text in enumerate(source_blocks)
        if missing_source_phrase in text
    ]
    duplicated = phrase + " " + phrase
    original = provision["text"]
    if original.count(phrase) != 2 or duplicated not in original:
        raise ValueError("Article 48(5) no longer contains the expected duplicated Law No. 26-ZO date phrase")
    if "13.07.2022 г. № 26-ЗО" not in original:
        raise ValueError("Article 48(5) does not identify the expected 2022 amendment")
    resolved = original.replace(duplicated, phrase, 1)
    if resolved.count(phrase) != 1:
        raise ValueError("Article 48(5) date phrase was not reduced to exactly one occurrence")

    provision["source_text"] = original
    provision["text"] = resolved
    return {
        "amendment_citation": "Закон Тверской области от 13.07.2022 № 26-ЗО",
        "official_publication_number": "6900202207130015",
        "source_pdf_kind": "user_supplied_scanned_publication_copy",
        "source_pdf_sha256": "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
        "source_pdf_page": 4,
        "article_1_item": 11,
        "target_article": "48",
        "target_part": "5",
        "verbatim_instruction": "11) в части 5 статьи 48 слова «подлежит хранению в течение одного года» заменить словами «подлежит хранению в течение одного года со дня опубликования официальных результатов референдума», слова «хранится не менее одного года» заменить словами «хранится не менее одного года со дня опубликования итогов голосования и результатов референдума», слова «пять лет» заменить словами «не менее пяти лет».",
        "mhtml_source_sha256": SOURCE_SHA,
        "mhtml_source_block_index": provision["source_block_index"],
        "mhtml_observed_location": "article-48/paragraph-5",
        "mhtml_observed_text": original,
        "resolved_text": resolved,
        "resolved_phrase_occurrences": 1,
        "unresolved_replacement": {
            "source_words": "хранится не менее одного года",
            "replacement_words": "хранится не менее одного года со дня опубликования итогов голосования и результатов референдума",
            "source_phrase_found_in_mhtml": bool(missing_source_phrase_blocks),
            "source_phrase_source_block_indices": missing_source_phrase_blocks,
            "search_scope": "all parsed paragraph and heading text blocks in the decoded MHTML HTML payload",
            "resolution": "The instruction is present on page 4 of the user-supplied Law No. 26-ZO scan, but the source phrase is absent from Article 48(5) and was not found anywhere in the parsed MHTML blocks. Its target fragment is not reconstructed or added without source evidence."
        },
        "resolution": "The scan instructs replacing the shorter one-year retention wording with the wording that includes the date from which the period runs. The MHTML contains that date phrase twice consecutively in Article 48(5). The structured provision removes the duplicated second occurrence, preserves the exact original MHTML block in source_text, and records the scan instruction and remaining unresolved replacement separately."
    }


def build_metadata(blocks: list[str], manifest: dict) -> dict:
    articles = parse_articles(blocks)
    amendment_reconciliation = {
        "law_26_zo_article_1_item_11": reconcile_2022_law26_article48_item11(articles, blocks)
    }
    provisions = [p for a in articles for p in a["provisions"]]
    return {
        "schema_version": 1,
        "act_id": ACT_ID,
        "citation": CITATION,
        "package": PACKAGE,
        "as_of": "2026-12-19",
        "formalization_status": "provisional_provision_level_formalization_from_user_supplied_mhtml",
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
                "The user-supplied MHTML amendment-note header lists Law No. 83-ZO of 25.12.2023 as the latest listed amendment. "
                "It predates the separately archived Law No. 75-ZO of 07.12.2026 and is not a consolidated 2026 edition."
            ),
            "latest_known_amendment_id": "tver-referendum-amendment-75-zo-2026",
        },
        "amendment_context": make_amendment_context(["41","42","42.1","44","45","46","47","50"]),
        "parser": {
            "implementation": "tools/parse_official_export.py::BlockTextParser plus local provision grouping",
            "article_numbering_policy": "Article labels, including separately numbered Article 42.1, inserted paragraph numbers, Cyrillic subitems and parent-linked continuation blocks are retained as printed.",
            "parent_policy": "Numbered paragraphs, items, Cyrillic subitems, bullets and continuation blocks retain source-linked parent identifiers; notes covering multiple repealed paragraphs have no singular parent.",
            "status_policy": "Only explicit repeal wording marks a provision or whole article repealed; whole-article repeal is stored separately from provision status.",
        "editorial_note_policy": "Standalone parenthetical editorial notes are separated from provisions, including '(Часть N ...)', '(Абзацы N-M ...)', '(Подпункт ...)' and article-amendment notes.",
            "norm_kind_policy": "NormKind and actor annotations are lexical and provisional; Lean checks inventory integrity, not legal interpretation or currentness.",
        },
        "counts": {
            "article_count": len(articles),
            "repealed_articles": sum(a["article_status"] == "repealed" for a in articles),
            "source_block_count": sum(a["source_block_count"] for a in articles),
            "provision_count": len(provisions),
            "active_provisions": sum(p["status"] == "active" for p in provisions),
            "repealed_provisions": sum(p["status"] == "repealed" for p in provisions),
            "editorial_note_count": sum(len(a["editorial_notes"]) for a in articles),
            "structural_heading_count": sum(len(a["structural_headings"]) for a in articles),
        },
        "articles": articles,
        "amendment_reconciliation": amendment_reconciliation,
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
        "Provisional provision-level formalization of Articles 41–50 of Tver Oblast Law No. 26-ZO of 12 April 2007.",
        f"Source bytes: {SOURCE_LENGTH}; SHA-256: {SOURCE_SHA}.",
        "The source is a user-provided MHTML export with no embedded retrieval origin or TLS-authenticated capture evidence.",
        "The source snapshot predates the separately archived 2026 amendment No. 75-ZO; this module does not claim to represent the consolidated 2026 edition.",
        "The secondary transcription identifies Articles 41, 42, 42.1, 44–47 and 50 as affected by Law No. 75-ZO; that impact is tracked separately and is not merged into these historical quotations.",
        "Law No. 26-ZO item 11 is reconciled for Article 48(5): the scan's one-year retention replacement is preserved; the duplicate date phrase in the MHTML is reduced in the structured text, with the original retained in metadata.",
        "The second one-year replacement phrase in Law No. 26-ZO item 11 is not found in the MHTML text and is not reconstructed.",
        "Article 42.1 is retained as a separate article and is not folded into Article 42.",
        "Eight standalone editorial notes in Articles 41, 42.1 and 44–47 are preserved as editorial records, not active Norms.",
        "NormKind and actor annotations are provisional lexical classifications; Lean checks inventory integrity, not legal interpretation or currentness.",
        "Repealed provisions remain in the coverage inventory with no active Norm attached.",
        "-/", "",
    ]
    all_norms, all_coverages, source_indices = [], [], []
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
            source_indices.append(provision["source_block_index"])
            lines += [
                f"def {name} : Norm := {{",
                f"  kind := .{provision['norm_kind']},",
                f"  who := {quote(provision['who'])},",
                f"  what := {quote(provision['text'])},",
                f"  quote := {quote(provision['text'])}",
                "}", "",
            ]
        coverage = f"tverReferendumArticle{lean_key}Coverage"
        all_coverages.append(coverage)
        lines += [
            f"def {coverage} : ArticleCoverage := {{",
            f"  articleNumber := {article['article_number']},",
            f"  articleLabel := {quote(article['article_label'])},",
            "  expectedProvisionIds := [" + ", ".join(quote(p["provision_id"]) for p in article["provisions"]) + "],",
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
    lines += [
        "def tverReferendumArticles41_50RepealedArticleLabels : List String := [" + ", ".join(quote(a["article_label"]) for a in repealed_articles) + "]",
        "def tverReferendumArticles41_50RepealedArticleEvidence : List String := [" + ", ".join(quote(a["article_repeal_evidence"]) for a in repealed_articles) + "]",
        "",
        f"theorem tverReferendumArticles41_50_repealed_article_count : tverReferendumArticles41_50RepealedArticleLabels.length = {len(repealed_articles)} := by decide",
        f"theorem tverReferendumArticles41_50_repeal_evidence_count : tverReferendumArticles41_50RepealedArticleEvidence.length = {len(repealed_articles)} := by decide",
        "",
    ]
    norms_name = "tverReferendumArticles41_50Norms"
    coverages_name = "tverReferendumArticles41_50Coverage"
    indices_name = "tverReferendumArticles41_50ProvisionSourceBlockIndices"
    structural = [h for a in data["articles"] for h in a["structural_headings"]]
    lines += [
        f"def {coverages_name} : List ArticleCoverage := [" + ", ".join(all_coverages) + "]", "",
        f"def {norms_name} : List Norm := [" + ", ".join(all_norms) + "]", "",
        f"def {indices_name} : List Nat := [" + ", ".join(map(str, source_indices)) + "]", "",
        "def tverReferendumArticles41_50StructuralHeadingTexts : List String := [",
    ]
    lines += [f"  {quote(h['text'])}," for h in structural]
    lines += [
        "]", "",
        f"theorem tverReferendumArticles41_50_article_count : {coverages_name}.length = {len(data['articles'])} := by decide",
        f"theorem tverReferendumArticles41_50_provision_count : {norms_name}.length = {len(all_norms)} := by decide",
        f"theorem tverReferendumArticles41_50_source_block_count : {indices_name}.length = {len(source_indices)} := by decide",
        f"theorem tverReferendumArticles41_50_source_block_indices_nodup : {indices_name}.Nodup := by decide",
        f"theorem tverReferendumArticles41_50_complete : {coverages_name}.all ArticleCoverage.complete = true := by decide",
        f"theorem tverReferendumArticles41_50_valid : {coverages_name}.all ArticleCoverage.valid = true := by decide",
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
    writer = csv.DictWriter(stream, fieldnames=CSV_COLUMNS, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    jsonl = lambda items: "".join(json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n" for item in items)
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
    summary = {
        "schema_version": 1, "act_id": ACT_ID, "citation": CITATION,
        "package": PACKAGE, "as_of": data["as_of"],
        "formalization_status": data["formalization_status"], "source": data["source"],
        "edition": data["edition"], "amendment_reconciliation": data["amendment_reconciliation"],
        "amendment_context": data["amendment_context"],
        "counts": data["counts"], "legal_interpretation_proven": False,
        "current_edition_proven": False,
        "coverage_effect": "none; act coverage remains locator_pending",
    }
    amendment = {
        "act_id": ACT_ID, "amendment_citation": "Закон Тверской области от 07.12.2026 № 75-ЗО",
        "publication_number": "6900202612100005", "publication_date": "2026-12-10",
        "official_publication_url": "https://publication.pravo.gov.ru/Document/View/6900202612100005",
        "affected_articles_in_secondary_transcription": [1, 2, 4, 7, 8, 9, 11, 12, 13],
        "package_articles": ["41", "42", "42.1", "43", "44", "45", "46", "47", "48", "49", "50"],
        "package_articles_listed_as_affected": [],
        "reconciliation_status": "open; amendment not merged into supplied base-law snapshot",
        "provenance": "Secondary transcription only; no amended wording is used as verbatim Lean text. Absence of package articles from its list is not proof of no amendment.",
    }
    return {
        "RFElectionLaw/TverReferendum/Articles41_50.lean": render_lean(data),
        "data/tver_referendum_articles41_50_metadata.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        "results/tver-referendum-26-zo-articles41-50-rules.jsonl": jsonl(rows),
        "results/tver-referendum-26-zo-articles41-50-rules.csv": stream.getvalue(),
        "results/tver-referendum-26-zo-articles41-50-editorial-notes.jsonl": jsonl(editorial),
        "results/tver-referendum-26-zo-articles41-50-structural-headings.jsonl": jsonl(structural),
        "results/tver-referendum-26-zo-articles41-50-article-status.jsonl": jsonl(article_status),
        "results/tver-referendum-26-zo-articles41-50-amendment-impact.jsonl": jsonl([amendment]),
        "results/tver-referendum-26-zo-articles41-50-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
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
        print("Tver referendum law Articles 41–50 outputs are reproducible.")
    else:
        print(json.dumps(data["counts"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
