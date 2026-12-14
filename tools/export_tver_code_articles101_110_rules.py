from __future__ import annotations

import argparse
import csv
import hashlib
import html
import io
import json
import re
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"
MANIFEST = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json"
SOURCE_SHA = "0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747"
HTML_SHA = "0c69fce565192c19ff3318e6945390037240651b4da364a5fdd2fbd67a2c196b"
ARTICLE_LABELS = ["101", "101-1", "102", "103", "104", "104-1", "105", "106", "106-1", "107", "108", "109", "110"]
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\s*\.?\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
STATUS_RE = re.compile(r"(утратил[аи]? силу|утратили силу|исключен[аыо]?\\b)", re.I)
SECTION_RE = re.compile(r"^(?:ГЛАВА|РАЗДЕЛ|ПОДРАЗДЕЛ)\s+", re.I)
EDITORIAL_RE = re.compile(
    r"^\((?:(?:наименовани[ея]|статья|пункт(?:ы)?|абзац(?:ы)?|подпункт(?:ы)?|часть|части)"
    r"[\s\S]*?(?:дополнен|дополнена|дополнено|дополнены|в редакции|изложен|изложена)"
    r"|в редакции[\s\S]*|дополнен[\s\S]*|дополнена[\s\S]*)",
    re.I,
)


def extract_blocks(source_html: str) -> list[str]:
    blocks = []
    pattern = re.compile(r"<(p|h[1-6]|pre)\b([^>]*)>([\s\S]*?)</\1\s*>", re.I)
    supers = str.maketrans("0123456789", "⁰¹²³⁴⁵⁶⁷⁸⁹")
    for match in pattern.finditer(source_html):
        fragment = match.group(3)

        def preserve(m: re.Match[str]) -> str:
            tag, attrs, inner = m.group(1), m.group(2), m.group(3)
            if tag.lower() == "sup" or re.search(r"\bclass\s*=\s*['\"][^'\"]*\b(?:W9|WA|WB)\b", attrs, re.I):
                return inner.translate(supers)
            return inner

        fragment = re.sub(r"<(sup|span)\b([^>]*)>([\s\S]*?)</\1\s*>", preserve, fragment, flags=re.I)
        fragment = re.sub(r"<br\b[^>]*>", " ", fragment, flags=re.I)
        fragment = re.sub(r"<(script|style)\b[\s\S]*?</\1\s*>", " ", fragment, flags=re.I)
        plain = re.sub(r"<[^>]*>", " ", fragment)
        value = " ".join(html.unescape(plain).split())
        if value:
            blocks.append(value)
    return blocks


def parse_heading(value: str):
    # The final two headings are split by Word layout into "Статья 10 9." and "Статья 1 10.".
    malformed = re.match(r"^Статья\s+10\s+9\.\s*(.*)$", value, re.I)
    if malformed:
        return {"label": "109", "raw_label": "10 9", "title": malformed.group(1).strip(), "raw_text": value}
    malformed = re.match(r"^Статья\s+1\s+10\.\s*(.*)$", value, re.I)
    if malformed:
        return {"label": "110", "raw_label": "1 10", "title": malformed.group(1).strip(), "raw_text": value}
    match = ARTICLE_RE.match(value)
    if not match:
        return None
    raw_label, title = match.groups()
    return {
        "label": raw_label.replace(".", "-"),
        "raw_label": raw_label,
        "title": title.strip(),
        "raw_text": value,
    }


def norm_kind(text: str) -> str:
    if re.search(r"не\s+вправе|не\s+имеют\s+права|не\s+имеет\s+права|не\s+допускается|запрещ", text, re.I):
        return "prohibition"
    if re.search(r"\b(?:обязан|обязаны|должен|должны|должно)\b", text, re.I):
        return "duty"
    if re.search(r"имеет\s+право|имеют\s+право|обладает\s+правом|вправе", text, re.I):
        return "right"
    if re.search(r"разрешается|может\s+быть\s+использован|может\s+осуществ", text, re.I):
        return "permission"
    if re.search(r"назначаются|назначается|проводятся|проводится|порядок\s+организации|осуществляется|устанавливается|устанавливаются|определяется\s+порядок", text, re.I):
        return "procedure"
    if re.search(r"является|имеет\s+прямое\s+действие|применяется", text, re.I):
        return "effect"
    return "other"


def status_of(text: str) -> str:
    return "excluded" if re.search(r"исключен[аыо]?", text, re.I) else "repealed"


def is_status_note(value: str) -> bool:
    return value.startswith("(") and STATUS_RE.search(value) is not None


def is_editorial_note(value: str) -> bool:
    return EDITORIAL_RE.match(value) is not None


def normalized_number(value: str) -> str:
    return value.replace(".", "-")


def parse_source() -> dict:
    raw = SOURCE.read_bytes()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    digest = hashlib.sha256(raw).hexdigest()
    assert digest == SOURCE_SHA == manifest["source_sha256"]
    assert len(raw) == manifest["source_byte_length"]
    message = BytesParser(policy=policy.default).parsebytes(raw)
    parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    assert len(parts) == 1
    part = parts[0]
    html_bytes = part.get_payload(decode=True)
    assert hashlib.sha256(html_bytes).hexdigest() == HTML_SHA == manifest["html_payload_sha256"]
    assert len(html_bytes) == manifest["html_payload_byte_length"]
    blocks = extract_blocks(html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict"))

    headings = []
    for index, value in enumerate(blocks):
        heading = parse_heading(value)
        if heading:
            headings.append({"index": index, **heading})
    # The source contains an old "Article 106 excluded" note immediately before a
    # separate, complete Article 106 heading. Keep the former as an event, not as
    # a duplicate current article object.
    legacy_106 = [h for h in headings if h["label"] == "106" and re.search(r"исключен", h["title"], re.I)]
    assert len(legacy_106) == 1
    selected = {}
    for heading in headings:
        if heading["label"] == "106" and heading in legacy_106:
            continue
        if heading["label"] in ARTICLE_LABELS:
            assert heading["label"] not in selected, heading
            selected[heading["label"]] = heading
    assert list(selected) == ARTICLE_LABELS, (list(selected), ARTICLE_LABELS)
    assert any(h["label"] == "111" for h in headings)

    def body(label: str) -> list[str]:
        heading = selected[label]
        stop = min((h["index"] for h in headings if h["index"] > heading["index"]), default=len(blocks))
        return blocks[heading["index"] + 1:stop]

    articles = []
    for label in ARTICLE_LABELS:
        heading = selected[label]
        title = heading["title"]
        body_blocks = body(label)
        provisions = []
        notes = []
        status_refs = []
        structural = []
        disposition = None
        if re.search(r"утратил[аи]? силу", title, re.I):
            disposition = "repealed"
        elif re.search(r"исключен[аыо]?", title, re.I):
            disposition = "excluded"

        if disposition:
            quote = heading["raw_text"]
            provisions.append({
                "provision_id": f"article-{label}/article-status",
                "number": None,
                "parent_id": None,
                "provision_kind": "article_status",
                "status": disposition,
                "source_block": 0,
                "text": quote,
                "quote": quote,
            })
            for block_no, value in enumerate(body_blocks, 1):
                if SECTION_RE.match(value):
                    structural.append({"source_block": block_no, "text": value})
                elif is_status_note(value):
                    status_refs.append({
                        "target_id": f"article-{label}/historical-status-{len(status_refs) + 1}",
                        "target_kind": "historical_status_note", "status": status_of(value),
                        "source_block": block_no, "text": value, "quote": value,
                    })
                else:
                    structural.append({"source_block": block_no, "text": value})
        else:
            parent = None
            list_parent = None
            child_counts = {}
            for block_no, value in enumerate(body_blocks, 1):
                if SECTION_RE.match(value):
                    structural.append({"source_block": block_no, "text": value})
                    parent = None
                    list_parent = None
                    continue
                if is_status_note(value):
                    status_refs.append({
                        "target_id": f"article-{label}/historical-status-{len(status_refs) + 1}",
                        "target_kind": "historical_status_note",
                        "status": status_of(value),
                        "source_block": block_no,
                        "text": value,
                        "quote": value,
                    })
                    continue
                if is_editorial_note(value):
                    notes.append({"source_block": block_no, "text": value})
                    continue

                numbered = NUMBER_RE.match(value)
                if numbered:
                    number, marker, content = numbered.groups()
                    number_id = normalized_number(number)
                    if marker == ")" and list_parent:
                        pid = f"{list_parent}/subitem-{number_id}"
                        record = {
                            "provision_id": pid, "number": number, "parent_id": list_parent,
                            "provision_kind": "subitem", "status": "active", "source_block": block_no,
                            "text": value, "quote": value, "norm_kind": norm_kind(value),
                            "who": "Субъект, указанный в тексте положения",
                        }
                        if STATUS_RE.search(content):
                            record["status"] = status_of(content)
                            record.pop("norm_kind", None)
                            record.pop("who", None)
                        provisions.append(record)
                        if value.rstrip().endswith("."):
                            parent = None
                            list_parent = None
                        continue

                    pid = f"article-{label}/paragraph-{number_id}" if marker == "." else f"article-{label}/item-{number_id}"
                    status = status_of(content) if STATUS_RE.search(content) else "active"
                    record = {
                        "provision_id": pid, "number": number, "parent_id": None,
                        "provision_kind": "paragraph" if marker == "." else "item",
                        "status": status, "source_block": block_no, "text": value, "quote": value,
                    }
                    if status == "active":
                        record["norm_kind"] = norm_kind(value)
                        record["who"] = "Субъект, указанный в тексте положения"
                    provisions.append(record)
                    parent = pid if status == "active" else None
                    list_parent = pid if status == "active" and value.rstrip().endswith(":") else None
                    continue

                letter = LETTER_RE.match(value)
                if letter and parent:
                    number = letter.group(1)
                    pid = f"{parent}/subitem-{number}"
                    status = status_of(value) if STATUS_RE.search(value) else "active"
                    record = {
                        "provision_id": pid, "number": number, "parent_id": parent,
                        "provision_kind": "subitem", "status": status, "source_block": block_no,
                        "text": value, "quote": value,
                    }
                    if status == "active":
                        record["norm_kind"] = norm_kind(value)
                        record["who"] = "Субъект, указанный в тексте положения"
                    provisions.append(record)
                    if value.rstrip().endswith("."):
                        parent = None
                        list_parent = None
                    continue

                if parent:
                    child_counts[parent] = child_counts.get(parent, 0) + 1
                    pid = f"{parent}/block-{child_counts[parent]}"
                    provisions.append({
                        "provision_id": pid, "number": None, "parent_id": parent,
                        "provision_kind": "subitem", "status": "active", "source_block": block_no,
                        "text": value, "quote": value, "norm_kind": norm_kind(value),
                        "who": "Субъект, указанный в тексте положения",
                    })
                else:
                    body_no = sum(1 for provision in provisions if provision["provision_kind"] == "article_body") + 1
                    pid = f"article-{label}/body-{body_no}"
                    provisions.append({
                        "provision_id": pid, "number": None, "parent_id": None,
                        "provision_kind": "article_body", "status": "active", "source_block": block_no,
                        "text": value, "quote": value, "norm_kind": norm_kind(value),
                        "who": "Субъект, указанный в тексте положения",
                    })
                    parent = pid if value.rstrip().endswith(":") else None
                    list_parent = pid if value.rstrip().endswith(":") else None

        articles.append({
            "article_number": int(label.split("-")[0]),
            "article_label": label,
            "article_title": title,
            "source_heading": heading["raw_text"],
            "source_block_count": len(body_blocks),
            "provisions": provisions,
            "article_editorial_notes": notes,
            "status_references": status_refs,
            "structural_headings": structural,
        })

    for article in articles:
        assigned = (
            [p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
            + [n["source_block"] for n in article["article_editorial_notes"]]
            + [r["source_block"] for r in article["status_references"]]
            + [h["source_block"] for h in article["structural_headings"]]
        )
        assert sorted(assigned) == list(range(1, article["source_block_count"] + 1)), (
            article["article_label"], article["source_block_count"], assigned
        )
        ids = [p["provision_id"] for p in article["provisions"]]
        assert len(ids) == len(set(ids)), article["article_label"]
        for provision in article["provisions"]:
            if provision["parent_id"] is not None:
                assert provision["parent_id"] in ids, (article["article_label"], provision)

    all_provisions = [p for article in articles for p in article["provisions"]]
    all_notes = [n for article in articles for n in article["article_editorial_notes"]]
    all_status_refs = [r for article in articles for r in article["status_references"]]
    all_structural = [h for article in articles for h in article["structural_headings"]]
    counts = {
        "article_count": len(articles),
        "source_block_count": sum(a["source_block_count"] for a in articles),
        "provision_count": len(all_provisions),
        "active": sum(p["status"] == "active" for p in all_provisions),
        "repealed": sum(p["status"] == "repealed" for p in all_provisions),
        "excluded": sum(p["status"] == "excluded" for p in all_provisions),
        "article_status_count": sum(p["provision_kind"] == "article_status" for p in all_provisions),
        "editorial_note_count": len(all_notes),
        "status_reference_count": len(all_status_refs),
        "historical_heading_note_count": len(legacy_106),
        "structural_heading_count": len(all_structural),
    }

    historical_heading_notes = [{
        "article_label": "106",
        "status": "excluded",
        "source_block_index": legacy_106[0]["index"] + 1,
        "source_text": legacy_106[0]["raw_text"],
        "note": "A separate active Article 106 heading follows; this exclusion line is retained as a historical heading event.",
    }]
    section5 = next((i for i, value in enumerate(blocks) if value.startswith("РАЗДЕЛ 5. ОСОБЕННОСТИ ПРОВЕДЕНИЯ ВЫБОРОВ ДЕПУТАТОВ ПРЕДСТАВИТЕЛЬНЫХ")), None)
    section6 = next(i for i, value in enumerate(blocks) if value.startswith("РАЗДЕЛ 6. ЗАКЛЮЧИТЕЛЬНЫЕ И ПЕРЕХОДНЫЕ ПОЛОЖЕНИЯ"))
    next_article = next(h for h in headings if h["label"] == "111")
    boundaries = [
        {"source_block_index": section5 + 1 if section5 is not None else None,
         "boundary_kind": "preceding_section_heading", "text": blocks[section5] if section5 is not None else None},
        {"source_block_index": section6 + 1, "boundary_kind": "next_section_heading", "text": blocks[section6]},
        {"source_block_index": next_article["index"] + 1, "boundary_kind": "next_article_heading", "text": next_article["raw_text"]},
    ]
    amendments = [
        {"citation": "Закон Тверской области от 21.06.2005 № 91-ЗО",
         "affected_articles_in_this_package": ["110"], "affected_provisions": ["article-110/article-status"],
         "official_binary_archived": False,
         "verification_note": "The preserved Article 110 heading states that the article was excluded by this law."},
        {"citation": "Закон Тверской области от 10.10.2006 № 99-ЗО",
         "secondary_text_url": "https://www.tver-gov.ru/doc/78845",
         "affected_articles_in_this_package": ["106", "107"],
         "affected_provisions": ["historical-heading/article-106", "article-107/article-status"],
         "official_binary_archived": False,
         "verification_note": "The MHTML includes an excluded-Article-106 heading event and an excluded Article 107 heading. Article 106 is then separately headed with a substantive text; the duplicate source event is preserved."},
        {"citation": "Закон Тверской области от 28.05.2009 № 38-ЗО",
         "affected_articles_in_this_package": ["101-1"],
         "affected_provisions": ["article-101-1/paragraph-1"],
         "official_binary_archived": False,
         "verification_note": "Article 101-1's heading and source text carry amendment references to Law No. 38-ZO; this record is an amendment locator, not an archived official binary."},
        {"citation": "Закон Тверской области от 28.05.2012 № 34-ЗО",
         "affected_articles_in_this_package": ["101-1"],
         "affected_provisions": ["article-101-1/paragraph-1", "article-101-1/paragraph-3"],
         "official_binary_archived": False,
         "verification_note": "The source marks paragraph 1 and the paragraph 3 text/heading as revised by Law No. 34-ZO; exact structural reconciliation of paragraph 3 remains unresolved."},
        {"citation": "Закон Тверской области от 05.07.2012 № 51-ЗО",
         "affected_articles_in_this_package": ["106-1"],
         "affected_provisions": ["article-106-1/article-body"],
         "official_binary_archived": False,
         "verification_note": "The source identifies Article 106-1 as added by Law No. 51-ZO."},
        {"citation": "Закон Тверской области от 29.04.2016 № 26-ЗО",
         "affected_articles_in_this_package": ["106"],
         "affected_provisions": ["article-106/paragraph-2"],
         "official_binary_archived": False,
         "verification_note": "The source marks paragraph 2 of Article 106 as repealed by Law No. 26-ZO."},
        {"citation": "Закон Тверской области от 17.04.2017 № 21-ЗО",
         "affected_articles_in_this_package": ["106-1"],
         "affected_provisions": ["article-106-1/paragraph-4-1", "article-106-1/paragraph-4-2", "article-106-1/paragraph-4-3", "article-106-1/paragraph-4-4"],
         "official_binary_archived": False,
         "verification_note": "Article 106-1 includes multiple source notes identifying provisions added by Law No. 21-ZO."},
        {"citation": "Закон Тверской области от 12.05.2022 № 20-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202205130006",
         "publication_number": "6900202205130006", "published_on": "2022-05-13",
         "affected_articles_in_this_package": ["101", "102", "104", "106-1"],
         "affected_provisions": ["article-101/paragraph-1", "article-101/paragraph-2", "article-102/paragraph-2-1", "article-104/body-1", "article-106-1/paragraph-4-2"],
         "official_binary_archived": False,
         "verification_note": "The source carries direct amendment notes for Articles 101, 102, 104 and 106-1. The official publication locator is recorded; its binary is not archived in this package."},
        {"citation": "Закон Тверской области от 25.12.2023 № 82-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202312260003",
         "publication_number": "6900202312260003", "published_on": "2023-12-26",
         "affected_articles_in_this_package": ["108"],
         "affected_provisions": ["article-108/paragraph-4", "article-108/paragraph-5"],
         "official_binary_archived": False,
         "verification_note": "The Article 108 source text expressly marks paragraphs 4 and 5 as repealed by Law No. 82-ZO."},
        {"citation": "Закон Тверской области от 21.12.2024 № 54-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202412210005",
         "publication_number": "6900202412210005", "published_on": "2024-12-21",
         "affected_articles_in_this_package": ["103"],
         "affected_provisions": ["article-103/article-status"],
         "official_binary_archived": False,
         "verification_note": "The consolidated source marks Article 103 repealed by Law No. 54-ZO."},
        {"citation": "Закон Тверской области от 01.07.2025 № 39-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202507020003",
         "publication_number": "6900202507020003", "published_on": "2025-07-02",
         "affected_articles_in_this_package": ["101-1", "104"],
         "affected_provisions": ["article-101-1/paragraph-2", "article-101-1/paragraph-3", "article-101-1/paragraph-3-1", "article-101-1/paragraph-5", "article-104/historical-status-1"],
         "official_binary_archived": False,
         "verification_note": "The source marks paragraphs 2, 3 and 3-1 of Article 101-1 as repealed and records later wording in paragraph 5; Article 104 also contains a 2025 repealed-para marker. The following unnumbered Article 101-1 rule and its paragraph-3 editorial note are kept as a separate unresolved structural conflict."},
        {"citation": "Закон Тверской области от 20.02.2026 № 1-ЗО",
         "publication_url": "https://www.zsto.ru/upload/iblock/212/y9wbpcpp59kvc37vj6onlimb414kv60u.pdf",
         "published_on": "2026-02-20",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "The identified 2026 law amends Article 22, outside this package."},
        {"citation": "Закон Тверской области от 29.05.2026 № 30-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202606010010",
         "publication_number": "6900202606010010", "published_on": "2026-06-01",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "The screened 2026 amendment set did not identify a direct change to Articles 101–110."},
        {"citation": "Закон Тверской области от 16.06.2026 № 34-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202606160002",
         "publication_number": "6900202606160002", "published_on": "2026-06-16",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "The screened 2026 amendment set did not identify a direct change to Articles 101–110."},
        {"citation": "Закон Тверской области от 09.11.2026 № 58-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202611100014",
         "publication_number": "6900202611100014", "published_on": "2026-11-10",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "The 2026 law's amendment list identifies changes elsewhere in the Code; no direct Article 101–110 amendment was identified in the checked material."},
    ]

    unresolved = [{
        "issue_id": "article-101-1-paragraph-3-structure",
        "provision_id": "article-101-1/paragraph-3",
        "source_status_line": "3. (Утратил силу - Закон Тверской области от 01.07.2025 г. № 39-ЗО)",
        "following_source_text": next((p["text"] for a in articles if a["article_label"] == "101-1"
                                       for p in a["provisions"] if p["provision_kind"] == "article_body"), None),
        "following_editorial_note": "(Пункт 3 в редакции Закона Тверской области от 28.05.2012 г. N 34-ЗО)",
        "cross_reference_in_source": "Пункт 5 статьи 101-1 отсылает к установленным пунктом 3 видам избирательных систем.",
        "status": "unresolved",
        "handling": "The numbered repealed paragraph record and the following unnumbered text are preserved separately; no paragraph number is inferred for the unnumbered text."
    }]

    return {
        "schema_version": 1,
        "act_id": "tver-code-20-zo-2003",
        "citation": "Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»",
        "package": "articles-101-110",
        "as_of": "2026-12-14",
        "status": "provisional_formalization_from_user_supplied_http_copy_with_structural_reconciliation",
        "scope": {
            "requested_range": "101–110",
            "actual_article_labels": ARTICLE_LABELS,
            "labels_without_article_heading": [],
            "inserted_article_labels": ["101-1", "104-1", "106-1"],
            "duplicate_heading_labels": ["106"],
            "historical_heading_events": historical_heading_notes,
            "scope_note": "All numeric labels 101–110 occur in the extracted source, with inserted labels 101-1, 104-1 and 106-1. The source has two Article 106 heading events: an exclusion note followed by a separate substantive Article 106 heading. The former is preserved as a historical heading event, not merged into the active Article 106.",
            "unnumbered_policy": "Unnumbered body blocks remain source-order records; no paragraph number is inferred when source numbering is absent.",
        },
        "source": {
            "path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht",
            "manifest_path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json",
            "source_kind": "user_supplied_mhtml_export",
            "source_sha256": SOURCE_SHA,
            "source_byte_length": len(raw),
            "html_payload_sha256": HTML_SHA,
            "html_payload_byte_length": len(html_bytes),
            "reported_provenance": "reported_http_in_existing_source_intake",
            "official_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849",
            "transport_security": "unencrypted_http",
            "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; coverage remains locator_recorded",
        },
        "articles": articles,
        "counts": counts,
        "official_amendment_references": amendments,
        "boundary_headings": boundaries,
        "historical_heading_notes": historical_heading_notes,
        "unresolved_structural_conflicts": unresolved,
        "parser": {
            "implementation": "deterministic extraction of p, h1–h6 and pre blocks from the preserved MHTML HTML part",
            "heading_policy": "The malformed Word-rendered labels 'Статья 10 9.' and 'Статья 1 10.' are normalized to 109 and 110 while original heading strings remain preserved.",
            "duplicate_heading_policy": "The first Article 106 exclusion heading is retained as a separate historical heading event; the subsequent substantive Article 106 is the coverage article.",
            "status_policy": "Whole-article and numbered-paragraph repeal/exclusion records do not receive active Norm annotations.",
            "unnumbered_policy": "Unnumbered source blocks are preserved without invented paragraph numbering.",
        },
    }


def q(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def norm_name(label: str, index: int) -> str:
    return "tverArticle" + label.replace("-", "_") + "Norm" + str(index + 1)


def coverage_name(label: str) -> str:
    return "tverArticle" + label.replace("-", "_") + "Coverage"


def render_lean(data: dict) -> str:
    counts = data["counts"]
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.TverElectionCode",
        "open RFElectionLaw.LegalNorm", "", "/-!",
        "Provisional provision-level formalization of the actual Article 101–110 source headings in the supplied Tver Election Code MHTML.",
        f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {SOURCE_SHA}.",
        "The user-supplied MHTML was reported as retrieved over unencrypted HTTP; it is not an authenticated official TLS capture.",
        "The source includes inserted articles 101-1, 104-1 and 106-1; Articles 103, 104-1, 105, 107 and 110 have status-only records.",
        "A former Article 106 exclusion heading is retained separately from the later substantive Article 106 heading.",
        "An unresolved structural conflict in Article 101-1 is preserved without assigning a number to the following unnumbered text.",
        "Lean validates inventory completeness and internal references only; it does not prove statutory interpretation or currency.",
        "-/", "",
    ]
    kind_map = {
        "duty": ".duty", "prohibition": ".prohibition", "permission": ".permission",
        "right": ".right", "procedure": ".procedure", "effect": ".effect", "other": ".other",
    }
    norm_names = []
    coverage_names = []
    for article in data["articles"]:
        label = article["article_label"]
        cov = coverage_name(label)
        coverage_names.append(cov)
        active_names = {}
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                continue
            name = norm_name(label, index)
            active_names[provision["provision_id"]] = name
            norm_names.append(name)
            lines += [
                f"def {name} : Norm :=",
                f"  let text : String := {q(provision['text'])}",
                "  {",
                f"    kind := {kind_map[provision['norm_kind']]},",
                f"    who := {q(provision['who'])},",
                "    what := text,",
                "    quote := text",
                "  }", "",
            ]
        lines += [
            f"def {cov} : ArticleCoverage := {{",
            f"  articleNumber := {article['article_number']},",
            f"  articleLabel := {q(label)},",
            "  expectedProvisionIds := [" + ", ".join(q(p["provision_id"]) for p in article["provisions"]) + "],",
            "  provisions := [",
        ]
        for index, provision in enumerate(article["provisions"]):
            rules = f"[{active_names[provision['provision_id']]}]" if provision["status"] == "active" else "[]"
            comma = "," if index + 1 < len(article["provisions"]) else ""
            lines.append(
                f"    {{ id := {q(provision['provision_id'])}, status := .{provision['status']}, rules := {rules} }}{comma}"
            )
        lines += [
            "  ]", "}", "",
            f"theorem {cov}_complete : {cov}.complete = true := by decide",
            f"theorem {cov}_valid : {cov}.valid = true := by decide", "",
        ]

    structural_headings = [
        {"article_label": article["article_label"], **heading}
        for article in data["articles"] for heading in article["structural_headings"]
    ]
    lines += [
        "structure TverCodeStructuralHeading101_110 where",
        "  articleLabel : String",
        "  sourceBlock : Nat",
        "  text : String",
        "  deriving Repr", "",
        "def tverCodeArticles101_110StructuralHeadings : List TverCodeStructuralHeading101_110 := [",
    ]
    for index, heading in enumerate(structural_headings):
        comma = "," if index + 1 < len(structural_headings) else ""
        lines.append(
            f"  {{ articleLabel := {q(heading['article_label'])}, sourceBlock := {heading['source_block']}, "
            f"text := {q(heading['text'])} }}{comma}"
        )
    lines += [
        "]", "",
        "structure TverCodeHistoricalHeading101_110 where",
        "  articleLabel : String",
        "  status : ProvisionStatus",
        "  sourceBlockIndex : Nat",
        "  sourceText : String",
        "  deriving Repr", "",
        "def tverCodeArticles101_110HistoricalHeadings : List TverCodeHistoricalHeading101_110 := [",
    ]
    for index, note in enumerate(data["historical_heading_notes"]):
        comma = "," if index + 1 < len(data["historical_heading_notes"]) else ""
        lines.append(
            f"  {{ articleLabel := {q(note['article_label'])}, status := .excluded, "
            f"sourceBlockIndex := {note['source_block_index']}, sourceText := {q(note['source_text'])} }}{comma}"
        )
    lines += [
        "]", "",
        "structure TverCodeStructuralConflict101_110 where",
        "  issueId : String",
        "  provisionId : String",
        "  status : String",
        "  handling : String",
        "  deriving Repr", "",
        "def tverCodeArticles101_110StructuralConflicts : List TverCodeStructuralConflict101_110 := [",
    ]
    for index, conflict in enumerate(data["unresolved_structural_conflicts"]):
        comma = "," if index + 1 < len(data["unresolved_structural_conflicts"]) else ""
        lines.append(
            f"  {{ issueId := {q(conflict['issue_id'])}, provisionId := {q(conflict['provision_id'])}, "
            f"status := {q(conflict['status'])}, handling := {q(conflict['handling'])} }}{comma}"
        )
    lines += [
        "]", "",
        "def tverCodeArticles101_110Coverage : List ArticleCoverage := [" + ", ".join(coverage_names) + "]", "",
        "def tverCodeArticles101_110Norms : List Norm := [" + ", ".join(norm_names) + "]", "",
        f"theorem tverCodeArticles101_110_article_count : tverCodeArticles101_110Coverage.length = {counts['article_count']} := by decide",
        f"theorem tverCodeArticles101_110_provision_count : (tverCodeArticles101_110Coverage.flatMap (fun coverage => coverage.provisions)).length = {counts['provision_count']} := by decide",
        f"theorem tverCodeArticles101_110_active_provision_count : ((tverCodeArticles101_110Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = {counts['active']} := by decide",
        f"theorem tverCodeArticles101_110_repealed_provision_count : ((tverCodeArticles101_110Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = {counts['repealed']} := by decide",
        f"theorem tverCodeArticles101_110_excluded_provision_count : ((tverCodeArticles101_110Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .excluded))).length = {counts['excluded']} := by decide",
        f"theorem tverCodeArticles101_110_norm_count : tverCodeArticles101_110Norms.length = {counts['active']} := by decide",
        "theorem tverCodeArticles101_110_complete : tverCodeArticles101_110Coverage.all ArticleCoverage.complete = true := by decide",
        "theorem tverCodeArticles101_110_valid : tverCodeArticles101_110Coverage.all ArticleCoverage.valid = true := by decide",
        f"theorem tverCodeArticles101_110_historical_heading_count : tverCodeArticles101_110HistoricalHeadings.length = {len(data['historical_heading_notes'])} := by decide",
        f"theorem tverCodeArticles101_110_structural_heading_count : tverCodeArticles101_110StructuralHeadings.length = {counts['structural_heading_count']} := by decide",
        f"theorem tverCodeArticles101_110_structural_conflict_count : tverCodeArticles101_110StructuralConflicts.length = {len(data['unresolved_structural_conflicts'])} := by decide",
        "", "end RFElectionLaw.TverElectionCode", "",
    ]
    return "\n".join(lines)


def render(data: dict) -> dict[str, str]:
    rows = []
    for article in data["articles"]:
        for provision in article["provisions"]:
            active = provision["status"] == "active"
            rows.append({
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
                "quote": provision["quote"],
                "source_block": provision["source_block"],
                "source_path": data["source"]["path"],
                "source_sha256": SOURCE_SHA,
            })
    fields = list(dict.fromkeys(key for row in rows for key in row))
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=fields, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)

    jsonl = lambda items: "".join(json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n" for item in items)
    editorial = [
        {"act_id": data["act_id"], "article_label": article["article_label"], **note,
         "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA}
        for article in data["articles"] for note in article["article_editorial_notes"]
    ]
    status = [
        {"act_id": data["act_id"], "article_label": article["article_label"], **reference,
         "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA}
        for article in data["articles"] for reference in article["status_references"]
    ]
    amendments = [{"act_id": data["act_id"], **item} for item in data["official_amendment_references"]]
    structural_headings = [
        {"act_id": data["act_id"], "article_label": article["article_label"], **heading,
         "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA}
        for article in data["articles"] for heading in article["structural_headings"]
    ]
    boundary = [{"act_id": data["act_id"], **item} for item in data["boundary_headings"]]
    summary = {
        "schema_version": 1, "act_id": data["act_id"], "package": data["package"], "as_of": data["as_of"],
        "citation": data["citation"], "source": data["source"], "formalization_status": data["status"],
        "coverage_stage": "locator_recorded", "counts": data["counts"], "scope": data["scope"],
        "unresolved_structural_conflicts": data["unresolved_structural_conflicts"],
        "article_headings": [{
            "article_label": a["article_label"], "article_title": a["article_title"],
            "status": next((p["status"] for p in a["provisions"] if p["provision_kind"] == "article_status"), "active"),
        } for a in data["articles"]],
        "legal_interpretation_proven": False,
    }
    return {
        "data/tver_code_articles101_110_metadata.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        "RFElectionLaw/TverElectionCode/Articles101_110.lean": render_lean(data),
        "results/tver-code-articles101-110-rules.jsonl": jsonl(rows),
        "results/tver-code-articles101-110-rules.csv": stream.getvalue(),
        "results/tver-code-articles101-110-editorial-notes.jsonl": jsonl(editorial),
        "results/tver-code-articles101-110-status-references.jsonl": jsonl(status),
        "results/tver-code-articles101-110-amendment-evidence.jsonl": jsonl(amendments),
        "results/tver-code-articles101-110-boundary-headings.jsonl": jsonl(boundary),
        "results/tver-code-articles101-110-historical-heading-notes.jsonl": jsonl(data["historical_heading_notes"]),
        "results/tver-code-articles101-110-structural-headings.jsonl": jsonl(structural_headings),
        "results/tver-code-articles101-110-structural-conflicts.jsonl": jsonl(data["unresolved_structural_conflicts"]),
        "results/tver-code-articles101-110-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    outputs = render(parse_source())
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
    print("Articles 101–110 generated outputs are reproducible." if args.check else json.dumps(parse_source()["counts"], ensure_ascii=False))


if __name__ == "__main__":
    main()
