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
ARTICLE_LABELS = ["98", "99", "100"]
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\s*\.\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
EDITORIAL_RE = re.compile(r"^\s*\((?:наименовани[ея]|статья|в редакции|дополнен|дополнена|утратил силу)[\s\S]*", re.I)


def extract_blocks(source_html: str) -> list[str]:
    blocks: list[str] = []
    pattern = re.compile(r"<(p|h[1-6]|pre)\b([^>]*)>([\s\S]*?)</\1\s*>", re.I)
    supers = str.maketrans("0123456789", "⁰¹²³⁴⁵⁶⁷⁸⁹")
    for match in pattern.finditer(source_html):
        fragment = match.group(3)

        def preserve(match: re.Match[str]) -> str:
            tag, attrs, inner = match.group(1), match.group(2), match.group(3)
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


def make_norm(article_label: str, provision_id: str, number: str | None, parent_id: str | None,
              provision_kind: str, source_block: int, source_text: str, current_text: str | None = None) -> dict:
    text = source_text if current_text is None else current_text
    return {
        "provision_id": provision_id,
        "number": number,
        "parent_id": parent_id,
        "provision_kind": provision_kind,
        "status": "active",
        "source_block": source_block,
        "text": text,
        "quote": source_text,
        "norm_kind": norm_kind(text),
        "who": "Субъект, указанный в тексте положения",
    }


def parse_source() -> dict:
    raw = SOURCE.read_bytes()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    source_digest = hashlib.sha256(raw).hexdigest()
    assert source_digest == SOURCE_SHA == manifest["source_sha256"], source_digest
    assert len(raw) == manifest["source_byte_length"]

    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    assert len(html_parts) == 1
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    assert hashlib.sha256(html_bytes).hexdigest() == HTML_SHA == manifest["html_payload_sha256"]
    assert len(html_bytes) == manifest["html_payload_byte_length"]
    blocks = extract_blocks(html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict"))

    headings = []
    for index, value in enumerate(blocks):        match = ARTICLE_RE.match(value)
        if match:
            headings.append({"index": index, "label": match.group(1).replace(".", "-"),
                             "raw_label": match.group(1), "title": match.group(2).strip()})
    by_label = {heading["label"]: heading for heading in headings}
    assert all(label in by_label for label in ARTICLE_LABELS)
    assert "91" not in by_label and "92" not in by_label and "93" not in by_label
    assert "94" not in by_label and "95" not in by_label and "96" not in by_label and "97" not in by_label

    section5_index = next(i for i, value in enumerate(blocks) if value.startswith("РАЗДЕЛ 5. ОСОБЕННОСТИ ПРОВЕДЕНИЯ ВЫБОРОВ ДЕПУТАТОВ ПРЕДСТАВИТЕЛЬНЫХ"))
    next_article = next(h for h in headings if h["index"] > by_label["100"]["index"])
    assert next_article["label"] == "101"

    def body_for(label: str) -> list[str]:
        start = by_label[label]["index"] + 1
        following = [h["index"] for h in headings if h["index"] > by_label[label]["index"]]
        stop = min(following) if following else len(blocks)
        return blocks[start:stop]

    body98, body99, body100 = body_for("98"), body_for("99"), body_for("100")
    assert body98 == []
    assert len(body99) == 3 and body99[2].startswith("(Статья 99 в редакции")
    assert len(body100) == 5 and body100[0].startswith("(Наименование статьи в редакции")
    assert "федеральным законом" in body99[0]
    assert "через один год" in body100[4]

    article98_quote = f"Статья {by_label['98']['raw_label']}. {by_label['98']['title']}"
    article98 = {
        "article_number": 98, "article_label": "98", "article_title": by_label["98"]["title"],
        "source_block_count": 0,
        "provisions": [{"provision_id": "article-98/article-status", "number": None, "parent_id": None,
                        "provision_kind": "article_status", "status": "repealed", "source_block": 0,
                        "text": article98_quote, "quote": article98_quote, "status_evidence": article98_quote}],
        "article_editorial_notes": [], "status_references": [], "structural_headings": [],
    }

    # The 2025 amendment changed the prior regional-law wording to "федеральным законом";
    # the supplied MHTML already contains that amended wording.
    article99_p1_current = body99[0]
    article99 = {
        "article_number": 99, "article_label": "99", "article_title": by_label["99"]["title"],
        "source_block_count": len(body99),
        "provisions": [
            make_norm("99", "article-99/paragraph-1", "1", None, "paragraph", 1, body99[0], article99_p1_current),
            make_norm("99", "article-99/paragraph-2", "2", None, "paragraph", 2, body99[1]),
        ],
        "article_editorial_notes": [{"source_block": 3, "text": body99[2]}],
        "status_references": [], "structural_headings": [],
    }

    article100_p3_current = body100[4].replace("через один год", "через шесть месяцев")
    assert article100_p3_current != body100[4]
    article100 = {
        "article_number": 100, "article_label": "100", "article_title": by_label["100"]["title"],
        "source_block_count": len(body100),
        "provisions": [
            make_norm("100", "article-100/body-1", None, None, "article_body", 2, body100[1]),
            make_norm("100", "article-100/body-2", None, None, "article_body", 3, body100[2]),
            make_norm("100", "article-100/paragraph-2", "2", None, "paragraph", 4, body100[3]),
            make_norm("100", "article-100/paragraph-3", "3", None, "paragraph", 5, body100[4], article100_p3_current),
        ],
        "article_editorial_notes": [{"source_block": 1, "text": body100[0]}],
        "status_references": [], "structural_headings": [],
    }

    articles = [article98, article99, article100]
    assert [article["article_label"] for article in articles] == ARTICLE_LABELS
    for article in articles:
        assigned = ([p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                    + [note["source_block"] for note in article["article_editorial_notes"]]
                    + [ref["source_block"] for ref in article["status_references"]]
                    + [heading["source_block"] for heading in article["structural_headings"]])
        assert sorted(assigned) == list(range(1, article["source_block_count"] + 1)), (article["article_label"], assigned)
        ids = [provision["provision_id"] for provision in article["provisions"]]
        assert len(ids) == len(set(ids))
        for provision in article["provisions"]:
            if provision["parent_id"] is not None:
                assert provision["parent_id"] in ids

    all_provisions = [p for article in articles for p in article["provisions"]]
    all_notes = [n for article in articles for n in article["article_editorial_notes"]]
    counts = {
        "article_count": len(articles), "source_block_count": sum(a["source_block_count"] for a in articles),
        "provision_count": len(all_provisions), "active": sum(p["status"] == "active" for p in all_provisions),
        "repealed": sum(p["status"] == "repealed" for p in all_provisions),
        "excluded": sum(p["status"] == "excluded" for p in all_provisions),
        "article_status_count": sum(p["provision_kind"] == "article_status" for p in all_provisions),
        "editorial_note_count": len(all_notes), "status_reference_count": 0, "structural_heading_count": 0,
    }
    assert counts == {"article_count": 3, "source_block_count": 8, "provision_count": 7, "active": 6,
                      "repealed": 1, "excluded": 0, "article_status_count": 1,
                      "editorial_note_count": 2, "status_reference_count": 0, "structural_heading_count": 0}

    exclusion = next((i, value) for i, value in enumerate(blocks) if re.match(r"^Статьи\s+88\s*[-–]\s*97\s*\.\s*\(Исключены", value, re.I))
    boundary = [
        {"source_block_index": section5_index + 1, "boundary_kind": "preceding_section_heading", "text": blocks[section5_index]},
        {"source_block_index": next_article["index"] + 1, "boundary_kind": "next_article_heading", "text": blocks[next_article["index"]]},
        {"source_block_index": exclusion[0] + 1, "boundary_kind": "cross_package_exclusion_evidence", "text": exclusion[1]},
    ]

    amendments = [
        {"citation": "Закон Тверской области от 28.05.2009 № 38-ЗО", "publication_url": None,
         "secondary_text_url": "https://tver-gov.ru/doc/85709", "publication_number": None,
         "published_on": "2009-05-28", "entry_into_force": "после истечения десяти дней со дня официального опубликования (точная дата публикации не установлена)",
         "affected_articles_in_this_package": ["100"], "affected_provisions": ["article-100/paragraph-3"],
         "official_binary_archived": False,         "verification_note": "Статья 1, пункт 34 закона дополнил статью 100 пунктом 3 с формулой «не позднее чем через шесть месяцев». В MHTML записано «через один год»; в Norm.what применяется подтверждённая редакция, а Norm.quote сохраняет расхождение истя."},
        {"citation": "Закон Тверской области от 01.07.2025 № 39-ЗО", "publication_url": "https://publication.pravo.gov.ru/document/6900202507020003",
         "publication_number": "6900202507020003", "published_on": "2025-07-02", "entry_into_force": "2025-07-02",
         "affected_articles_in_this_package": ["99", "100"], "affected_provisions": ["article-99/paragraph-1", "article-100/paragraph-3"],
         "official_binary_archived": False,
         "verification_note": "Статья 1, пункт 63 прямого изменения статей 99 пастья сверской области, прямого федеральным законом. The 2025 amendment was located at publication 6900202507020003. Official binary copy not archived here; this pointer and relevant clause text remain an evidence link."},
        },
        {"citation": "Закон Тверской области от 20.02.2026 № 1-ЗО", "publication_url": None,
         "secondary_text_url": "https://www.garant.ru/hotlaw/tver/2018938/", "publication_number": None,
         "published_on": "2026-02-20", "entry_into_force": "2026-02-20", "affected_articles_in_this_package": [],
         "affected_articles_outside_package": ["22"], "official_binary_archived": False,
         "verification_note": "Law No. 1-ZO 2026 changes Article 22; no change to Articles 98-100 in the screened text."},
        },
         "affected_articles_in_this_package": [], "affected_articles_outside_package": ["4", "13", "16", "17", "23", "26", "30", "32", "34", "39", "45", "47", "51", "54", "60", "61", "63", "64", "65"],
         "official_binary_archived": False, "verification_note": "Закон содержит также корректировку переходных положений закона 39-ЗО 2025 года; прямого изменения статей 98–100 не выявлено."},
        {"citation": "Закон Тверской области от 16.06.2026 № 34-ЗО", "publication_url": "https://publication.pravo.gov.ru/document/6900202606160002",
         "publication_number": "6900202606160002", "published_on": "2026-06-16", "entry_into_force": "2026-06-16",
         "affected_articles_in_this_package": [], "affected_articles_outside_package": ["32", "34", "36"],
         "official_binary_archived": False, "verification_note": "Прямого изменения статей 98–100 не выявлено."},
        {"citation": "Закон Тверской области от 09.11.2026 № 58-ЗО", "publication_url": "https://publication.pravo.gov.ru/document/6900202611100014",
         "publication_number": "6900202611100014", "published_on": "2026-11-10", "entry_into_force": "2026-11-10",
         "affected_articles_in_this_package": [], "affected_articles_outside_package": ["32", "34", "36"],
         "official_binary_archived": False, "verification_note": "Прямого изменения статей 98–100 не выявлено."},
    ]

    return {
        "schema_version": 1, "act_id": "tver-code-20-zo-2003",
        "citation": "Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»",
        "package": "articles-91-100", "as_of": "2026-12-14",
        "status": "provisional_formalization_from_user_supplied_http_copy_with_amendment_reconciliation",
        "scope": {
            "requested_range": "91-100", "actual_article_labels": ["98", "99", "100"],
            "labels_without_article_heading": ["91", "92", "93", "94", "95", "96", "97"],
            "explicitly_excluded_range": "88-97",
         "publication_number": "6900202606160002", "published_on": "2026-06-16", "entry_into_force": "2026-06-16",
         "affected_articles_in_this_package": [], "affected_articles_outside_package": ["32", "34", "36"],
         "official_binary_archived": False, "verification_note": "Прямого изменения статей 98–100 не выявлено."},
        {"citation": "Закон Тверской области от 09.11.2026 № 58-ЗО", "publication_url": "https://publication.pravo.gov.ru/document/6900202611100014",
         "publication_number": "6900202611100014", "published_on": "2026-11-10", "entry_into_force": "2026-11-10",
         "affected_articles_in_this_package": [], "affected_articles_outside_package": ["32", "34", "36"],
         "official_binary_archived": False, "verification_note": "Прямого изменения статей 98–100 не выявлено."},
    ]

    return {
        "schema_version": 1, "act_id": "tver-code-20-zo-2003",
        "citation": "Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»",
        "package": "articles-91-100", "as_of": "2026-12-14",
        "status": "provisional_formalization_from_user_supplied_http_copy_with_amendment_reconciliation",
        "scope": {
            "requested_range": "91–100", "actual_article_labels": ARTICLE_LABELS,
            "labels_without_article_heading": ["91", "92", "93", "94", "95", "96", "97"],
            "explicitly_excluded_range": "88–97",
            "scope_note": "The source explicitly excludes Articles 88–97. Within requested range 91–100, only Article 98 (repealed), Article 99 and Article 100 have headings. No absent article text is synthesized.",
            "article_100_numbering_note": "The supplied MHTML has two unnumbered text blocks before numbered paragraph 2. They are retained as article_body records; no paragraph number 1 is invented.",
            "amendment_reconciliation_note": "Article 99(1) already reflects the 2025 amendment. The MHTML Article 100(3) wording says one year, while the 2009 amending law and checked consolidated text say six months; the original MHTML wording remains in quote and the reconciled wording is stored in what.",
        },
        "source": {
            "path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht",
            "manifest_path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json",
            "source_kind": "user_supplied_mhtml_export", "source_sha256": SOURCE_SHA,
            "source_byte_length": len(raw), "html_payload_sha256": HTML_SHA,
            "html_payload_byte_length": len(html_bytes),
            "reported_provenance": "reported_http_in_existing_source_intake",
            "official_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849",
            "transport_security": "unencrypted_http", "server_authentication": "not_authenticated_by_tls",
            "coverage_effect": "none; coverage remains locator_recorded",
            "secondary_consolidated_checks": [
                {"url": "https://base.garant.ru/16303420/bab13c3f029f87b90e0f9dad5e0f916b/",
                 "assessment": "conflicts_with_2025_amendment_text",
                 "note": "The displayed Article 99(1) says 'в соответствии с законом Тверской области'. The 2025 Law No. 39-ZO amendment text changes those words to 'федеральным законом'; the MHTML contains the amended wording. This secondary consolidated page is not used to override the amendment text."},
                {"url": "https://base.garant.ru/16303420/89300effb84a59912210b23abe10a68f/",
                 "assessment": "confirms_six_month_period",
                 "note": "The displayed Article 100(3) says six months, consistent with the text added by Law No. 38-ZO of 28 May 2009."},
            ],
            "2025_amendment_text_evidence": {
                "url": "https://zakonbaza.com/zakon-tverskaya-oblast-2025-07-01-39-zo/",                "source_note": "OCR transcription of the official publication scan; the official publication locator is stored separately in the amendment registry.",
                "relevant_clauses": ["63(a): Article 99(1), regional-law wording replaced with federal-law wording", "64: Article 100(3), generic Federal Law citation updated to the full 67-FZ citation"],
            },
        },
        "parser": {
            "implementation": "deterministic extraction of p, h1–h6 and pre blocks from the preserved MHTML HTML part",
            "article_heading_policy": "Only actual source article headings are included; absent Articles 91–97 are not synthesized.",
            "status_policy": "Whole-article repeal appears as an article_status record without an active Norm.",
            "unnumbered_policy": "Article 100's two unnumbered source blocks remain article_body records; structural labels are not invented.",
            "amendment_policy": "Source quote is retained verbatim; Article 100(3) what is reconciled to the six-month period in the 2009 amending law and checked consolidated text. Article 99(1) is consistent with the 2025 amendment.",
            "norm_kind_policy": "NormKind and actor annotations are lexical and generic; not legal interpretation.",
        },
        "counts": counts, "official_amendment_references": amendments,
        "boundary_headings": boundary,
        "cross_package_exclusion": {"target_range": "88–97", "status": "excluded", "source_block_index": exclusion[0] + 1, "source_text": exclusion[1]},
        "articles": articles,
    }

        "Provisional structural formalization of the actual Article 91–100 headings in the supplied Tver Election Code MHTML.",
        f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {SOURCE_SHA}.",
        "The user-supplied MHTML was reported as retrieved over unencrypted HTTP; it is not an authenticated official TLS capture.",
        "Only Articles 98, 99 and 100 have headings in this range. Article 98 is repealed; Articles 91–97 are expressly excluded.",
        "Article 99(1) matches the 2025 amendment; Article 100(3) retains the MHTML quote and stores the six-month wording confirmed by the 2009 amendment.",
        "Lean validates inventory completeness and internal references only; it does not prove statutory interpretation or currency.",
        "-/", "",
    ]
    all_norms = []
    for article in data["articles"]:
        names = []
        for index, provision in enumerate(article["provisions"]):
            if provision["status"] != "active":
                names.append(None)
                continue
            name = norm_name(article["article_label"], index)
            names.append(name)
            all_norms.append(name)
            lines += [
                f"def {name}Text : String := {lean_string(provision['text'])}",
                f"def {name}Quote : String := {lean_string(provision['quote']}",
                f"def {name} : Norm := {{", f"  kind := .{provision['norm_kind']},",
                f"  who := {lean_string(provision['who'])},", f"  what := {name}Text,",
                f"  quote := {name}Quote", "}", "",
            ]
        coverage = coverage_name(article["article_label"])
        lines += [
            f"def {coverage} : ArticleCoverage := {{",
            f"  articleNumber := {article['article_number']},",
            f"  articleLabel := {lean_string(article['article_label'])},",
            "  expectedProvisionIds := [" + ", ".join(lean_string(p["provision_id"]) for p in article["provisions"]) + "],",
            "  provisions := [",
        ]
        for index, provision in enumerate(article["provisions"]):
            rules = f"[{names[index]}]" if names[index] else "[]"
            comma = "," if index + 1 < len(article["provisions"]) else ""
            lines.append(f"    {{ id := {lean_string(provision['provision_id'])}, status := .{provision['status']}, rules := {rules} }}{comma}")
        lines += [
            "  ]", "}", "",
            f"theorem {coverage}_complete : {coverage}.complete = true := by decide",            f"theorem {coverage}_valid : {coverage}.valid = true := by decide", "",
        ]

    lines += [
        "structure TverCodeAmendmentReconciliation91_100 where",
        "  articleLabel : String", "  provisionId : String", "  citation : String",
        "  sourceText : String", "  currentText : String", "  deriving Repr", "",
        "def tverCodeArticles91_100AmendmentReconciliations : List TverCodeAmendmentReconciliation91_100 :=", "  [",
    ]
    reconcilations = [
        ("100", "article-100/paragraph-3", "Закон Тверской области от 28.05.2009 № 38-ЗО",
         next(p for p in data["articles"][2]["provisions"] if p["provision_id"] == "article-100/paragraph-3"),)
    ]
    for index, (label, provision_id, citation, provision) in enumerate(reconciliations):
        comma = "," if index + 1 < len(reconciliations) else ""
        lines.append(
            "    { articleLabel := " + lean_string(label)
            + ", provisionId := " + lean_string(provision_id)
            + ", citation := " + lean_string(citation)
            + ", sourceText := " + lean_string(provision["quote"])
            + ", currentText := " + lean_string(provision["text"]) + " }" + comma
        )
    lines += [
        "  ]", "",
        "def tverCodeArticles91_100Coverage : List ArticleCoverage := [tverArticle98Coverage, tverArticle99Coverage, tverArticle100Coverage]", "",
        "def tverCodeArticles91_100Norms : List Norm := [" + ", ".join(all_norms) + "]", "",
        f"theorem tverCodeArticles91_100_article_count : tverCodeArticles91_100Coverage.length = {counts['article_count']} := by decide",
        "theorem tverCodeArticles91_100_provision_count :",
                "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA,
                "source_provenance": data["source"]["source_kind"],
            })
    columns = list(rows[0].keys())
    csv_stream = io.StringIO(newline="")
    writer = csv.DictWriter(csv_stream, fieldnames=columns, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    jsonl = lambda items: "".join(json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n" for item in items)

    editorial = [
        {"act_id": data["act_id"], "article_label": article["article_label"], **note,         "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA}
        for article in data["articles"] for note in article["article_editorial_notes"]]
    ]
    amendment_rows = []
    for amendment in data["official_amendment_references"]:
        for provision_id in amendment.get("affected_provisions", []):
            amendment_rows.append({"act_id": data["act_id"], **amendment,
                                   "provision_id": provision_id, "source_path": data["source"]["path"],
                                   "source_sha256": SOURCE_SHA})
    summary = {
        "schema_version": 1, "act_id": data["act_id"], "package": data["package"], "as_of": data["as_of"],
        "source_sha256": SOURCE_SHA,
        "source_path": data["source"]["path"],
        "formalization_status": data["status"], "coverage_stage": "locator_recorded",
        **data["counts"], "norm_count": data["counts"]["active"],
        "rule_classification": "provisional_lexical_normkind_annotations",
        "legal_interpretation_proven": "no", "articles": [
            {"article_label": article["article_label"], "article_title": article["article_title"],
            "source_block_count": article["source_block_count"], "provision_count": len(article["provisions"]),
            "active": sum(p["status"] == "active" for p in article["provisions"]),
            "repealed": sum(p["status"] == "repealed" for p in article["provisions"]),
            "editorial_note_count": len(article["article_editorial_notes"])} for article in data["articles"]],
        "scope": data["scope"], "official_amendment_references": data["official_amendment_references"],
        "boundary_headings": data["boundary_headings"], "cross_package_exclusion": data["cross_package_exclusion"],
    }
    boundary = [{"act_id": data["act_id"], **item, "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA} for item in data["boundary_headings"]]
    return {
        "data/tver_code_articles91_100_metadata.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        "RFElectionLaw/TverElectionCode/Articles91_100.lean": render_lean(data),
        "results/tver-code-articles91-100-rules.jsonl": jsonl(rows),
        "results/tver-code-articles91-100-rules.csv": csv_stream.getvalue(),
        "results/tver-code-articles91-100-editorial-notes.jsonl": jsonl(editorial),
        "results/tver-code-articles91-100-amendment-evidence.jsonl": jsonl(amendment_rows),
        "results/tver-code-articles91-100-boundary-headings.jsonl": jsonl(boundary),
        "results/tver-code-articles91-100-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = parse_source()
    outputs = render(data)
    tracked = {"RFElectionLaw/TverElectionCode/Articles91_100.lean"}
    mismatches = []
    for relative, content in outputs.items():
        path = ROOT / relative
        if relative not in tracked:
            if not args.check:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8", newline="\n")
            continue
        if args.check:
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                mismatches.append(relative)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8", newline="\n")
    if mismatches:
        raise SystemExit("Generated outputs differ: " + ", ".join(mismatches)))
    if args.check:
