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
LABELS = ["98", "99", "100"]
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\s*\.\s*(.*)$", re.I)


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


def make_norm(article: str, pid: str, number: str | None, kind: str, block: int,
              quote: str, current: str | None = None) -> dict:
    text = quote if current is None else current
    return {
        "provision_id": pid, "number": number, "parent_id": None,
        "provision_kind": kind, "status": "active", "source_block": block,
        "text": text, "quote": quote, "norm_kind": norm_kind(text),
        "who": "Субъект, указанный в тексте положения",
    }


def parse_source() -> dict:
    raw = SOURCE.read_bytes()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    digest = hashlib.sha256(raw).hexdigest()
    assert digest == SOURCE_SHA == manifest["source_sha256"]
    assert len(raw) == manifest["source_byte_length"]
    message = BytesParser(policy=policy.default).parsebytes(raw)
    parts = [p for p in message.walk() if p.get_content_type() == "text/html"]
    assert len(parts) == 1
    part = parts[0]
    html_bytes = part.get_payload(decode=True)
    assert hashlib.sha256(html_bytes).hexdigest() == HTML_SHA == manifest["html_payload_sha256"]
    assert len(html_bytes) == manifest["html_payload_byte_length"]
    blocks = extract_blocks(html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict"))
    headings = []
    for index, value in enumerate(blocks):
        m = ARTICLE_RE.match(value)
        if m:
            headings.append({"index": index, "label": m.group(1).replace(".", "-"),
                             "raw_label": m.group(1), "title": m.group(2).strip()})
    by_label = {h["label"]: h for h in headings}
    assert [x for x in LABELS if x in by_label] == LABELS
    assert all(x not in by_label for x in ["91", "92", "93", "94", "95", "96", "97"])
    assert next(h for h in headings if h["index"] > by_label["100"]["index"])["label"] == "101"

    def body(label: str) -> list[str]:
        start = by_label[label]["index"] + 1
        stop = min((h["index"] for h in headings if h["index"] > by_label[label]["index"]), default=len(blocks))
        return blocks[start:stop]

    b98, b99, b100 = body("98"), body("99"), body("100")
    assert b98 == []
    assert len(b99) == 3 and b99[2].startswith("(Статья 99 в редакции")
    assert len(b100) == 5 and b100[0].startswith("(Наименование статьи в редакции")
    assert "в соответствии с федеральным законом" in b99[0]
    assert "через один год" in b100[4]
    article98_quote = f"Статья 98. {by_label['98']['title']}"
    a98 = {"article_number": 98, "article_label": "98", "article_title": by_label["98"]["title"],
           "source_block_count": 0, "provisions": [{
               "provision_id": "article-98/article-status", "number": None, "parent_id": None,
               "provision_kind": "article_status", "status": "repealed", "source_block": 0,
               "text": article98_quote, "quote": article98_quote,
           }], "article_editorial_notes": [], "status_references": [], "structural_headings": []}
    a99 = {"article_number": 99, "article_label": "99", "article_title": by_label["99"]["title"],
           "source_block_count": 3,
           "provisions": [
               make_norm("99", "article-99/paragraph-1", "1", "paragraph", 1, b99[0]),
               make_norm("99", "article-99/paragraph-2", "2", "paragraph", 2, b99[1]),
           ],
           "article_editorial_notes": [{"source_block": 3, "text": b99[2]}],
           "status_references": [], "structural_headings": []}
    # Keep the source wording verbatim. It conflicts with the 2009 amendment and
    # a current consolidated copy; the available evidence does not justify silently
    # replacing one year with six months in this user-supplied MHTML capture.
    current100p3 = b100[4]
    a100 = {"article_number": 100, "article_label": "100", "article_title": by_label["100"]["title"],
            "source_block_count": 5,
            "provisions": [
                make_norm("100", "article-100/body-1", None, "article_body", 2, b100[1]),
                make_norm("100", "article-100/body-2", None, "article_body", 3, b100[2]),
                make_norm("100", "article-100/paragraph-2", "2", "paragraph", 4, b100[3]),
                make_norm("100", "article-100/paragraph-3", "3", "paragraph", 5, b100[4], current100p3),
            ],
            "article_editorial_notes": [{"source_block": 1, "text": b100[0]}],
            "status_references": [], "structural_headings": []}
    articles = [a98, a99, a100]
    for article in articles:
        assigned = ([p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                    + [n["source_block"] for n in article["article_editorial_notes"]])
        assert sorted(assigned) == list(range(1, article["source_block_count"] + 1))
    provisions = [p for a in articles for p in a["provisions"]]
    notes = [n for a in articles for n in a["article_editorial_notes"]]
    counts = {
        "article_count": 3, "source_block_count": 8, "provision_count": 7,
        "active": 6, "repealed": 1, "excluded": 0, "article_status_count": 1,
        "editorial_note_count": 2, "status_reference_count": 0, "structural_heading_count": 0,
    }
    assert len(provisions) == 7 and len(notes) == 2

    exclusion = next((i, v) for i, v in enumerate(blocks) if re.match(r"^Статьи\s+88\s*[-–]\s*97\s*\.\s*\(Исключены", v, re.I))
    section_index = next(i for i, v in enumerate(blocks) if v.startswith("РАЗДЕЛ 5. ОСОБЕННОСТИ ПРОВЕДЕНИЯ ВЫБОРОВ ДЕПУТАТОВ ПРЕДСТАВИТЕЛЬНЫХ"))
    next_article = next(h for h in headings if h["index"] > by_label["100"]["index"])
    boundaries = [
        {"source_block_index": section_index + 1, "boundary_kind": "preceding_section_heading", "text": blocks[section_index]},
        {"source_block_index": next_article["index"] + 1, "boundary_kind": "next_article_heading", "text": blocks[next_article["index"]]},
        {"source_block_index": exclusion[0] + 1, "boundary_kind": "cross_package_exclusion_evidence", "text": exclusion[1]},
    ]
    amendments = [
        {"citation": "Закон Тверской области от 28.05.2009 № 38-ЗО",
         "secondary_text_url": "https://tver-gov.ru/doc/85709", "published_on": "2009-05-28",
         "affected_articles_in_this_package": ["98", "99", "100"],
         "affected_provisions": ["article-99/paragraph-2", "article-100/paragraph-3"],
         "official_binary_archived": False,
         "verification_note": "Пункт 32 статьи 1 изменяет исторический текст статьи 98; пункт 33 меняет статью 99(2); пункт 34 добавляет статью 100(3) со сроком шесть месяцев. Статья 98 позже полностью утратила силу."},
        {"citation": "Закон Тверской области от 06.07.2010 № 53-ЗО",
         "secondary_text_url": "https://base.garant.ru/16320053/", "published_on": "2010-07-06",
         "affected_articles_in_this_package": ["98"],
         "affected_provisions": ["article-98/article-status"],
         "official_binary_archived": False,
         "verification_note": "Пункт 34 статьи 1 прямо признаёт статью 98 утратившей силу."},
        {"citation": "Закон Тверской области от 28.05.2015 № 39-ЗО",
         "secondary_text_url": "https://base.garant.ru/16320939/", "published_on": "2015-05-29",
         "affected_articles_in_this_package": ["99"],
         "affected_provisions": ["article-99/paragraph-1"],
         "official_binary_archived": False,
         "verification_note": "Пункт 32 изменений заменил в статье 99(1) прежнюю формулировку о сроке «не менее двух и не более пяти лет» словами «законом Тверской области». Эта редакция затем изменена Законом № 39-ЗО от 01.07.2025."},
        {"citation": "Закон Тверской области от 01.07.2025 № 39-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202507020003",
         "secondary_text_url": "https://base.garant.ru/412272442/",
         "publication_number": "6900202507020003", "published_on": "2025-07-02",
         "affected_articles_in_this_package": ["99", "100"],
         "affected_provisions": ["article-99/paragraph-1", "article-99/paragraph-2", "article-100/paragraph-3"],
         "official_binary_archived": False,
         "verification_note": "Пункт 63(а) статьи 1 заменяет в статье 99(1) слова «законом Тверской области» словами «федеральным законом»; пункт 63(б) уточняет ссылку в статье 99(2); пункт 64 уточняет ссылку в статье 100(3). Срок в статье 100(3) этим пунктом не меняется."},
        {"citation": "Закон Тверской области от 02.06.2020 № 36-ЗО",
         "secondary_text_url": "https://base.garant.ru/74208526/", "published_on": "2020-06-03",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "Проверенные положения Закона № 36-ЗО относятся к другим статьям; прямого изменения статей 98–100 не выявлено."},
        {"citation": "Закон Тверской области от 20.02.2026 № 1-ЗО", "published_on": "2026-02-20",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "В проверенном тексте прямых изменений статей 98–100 не выявлено."},
        {"citation": "Закон Тверской области от 29.05.2026 № 30-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202606010010",
         "publication_number": "6900202606010010", "published_on": "2026-06-01",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "Статья 2 меняет переходные положения Закона № 39-ЗО от 01.07.2025, касающиеся отложенного применения правил дистанционного открытия специальных избирательных счетов; нормы статей 98–100 непосредственно не изменяются."},
        {"citation": "Закон Тверской области от 16.06.2026 № 34-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202606160002",
         "publication_number": "6900202606160002", "published_on": "2026-06-16",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "В проверенных положениях прямых изменений статей 98–100 не выявлено."},
        {"citation": "Закон Тверской области от 09.11.2026 № 58-ЗО",
         "publication_url": "https://publication.pravo.gov.ru/document/6900202611100014",
         "publication_number": "6900202611100014", "published_on": "2026-11-10",
         "affected_articles_in_this_package": [], "affected_provisions": [],
         "official_binary_archived": False,
         "verification_note": "В проверенных положениях прямых изменений статей 98–100 не выявлено."},
    ]
    raw_count = len(raw)
    metadata = {
        "schema_version": 1, "act_id": "tver-code-20-zo-2003",
        "citation": "Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»",
        "package": "articles-91-100", "as_of": "2026-12-14",
        "status": "provisional_formalization_from_user_supplied_http_copy_with_amendment_reconciliation",
        "scope": {"requested_range": "91–100", "actual_article_labels": LABELS,
                  "labels_without_article_heading": ["91", "92", "93", "94", "95", "96", "97"],
                  "explicitly_excluded_range": "88–97",
                  "scope_note": "Источник прямо исключает статьи 88–97. В диапазоне 91–100 присутствуют заголовки только статей 98, 99 и 100; отсутствующий текст не синтезируется.",
                  "article_100_numbering_note": "Два ненумерованных блока статьи 100 сохранены как article_body; номер пункта 1 не придуман.",
                  "amendment_reconciliation_note": "Статья 99(1) отражает последовательные изменения: Закон № 39-ЗО от 28.05.2015 заменил прежнее ограничение срока формулировкой «законом Тверской области», а Закон № 39-ЗО от 01.07.2025 заменил её словами «федеральным законом». Статья 100(3) сохранена дословно из MHTML («один год»); эта формулировка расходится с шестимесячным сроком в Законе № 38-ЗО от 28.05.2009 и текущей сводной редакции ГАРАНТ. Поправка 2025 года меняет только ссылку на федеральный закон, не срок. Конфликт помечен отдельно, автоматическая подмена не выполняется."},
        "source": {"path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht",
                   "manifest_path": "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json",
                   "source_kind": "user_supplied_mhtml_export", "source_sha256": SOURCE_SHA,
                   "source_byte_length": raw_count, "html_payload_sha256": HTML_SHA,
                   "html_payload_byte_length": len(html_bytes), "transport_security": "unencrypted_http",
                   "server_authentication": "not_authenticated_by_tls",
                   "official_locator": "https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849",
                   "coverage_effect": "none; coverage remains locator_recorded"},
        "articles": articles, "counts": counts, "official_amendment_references": amendments,
        "boundary_headings": boundaries,
        "cross_package_exclusion": {"target_range": "88–97", "status": "excluded",
                                    "source_block_index": exclusion[0] + 1, "source_text": exclusion[1]},
        "unresolved_text_conflicts": [{
            "provision_id": "article-100/paragraph-3",
            "source_quote": b100[4],
            "historical_amendment": "Закон Тверской области от 28.05.2009 № 38-ЗО, статья 1, пункт 34",
            "historical_amendment_text": "через шесть месяцев со дня его создания",
            "secondary_consolidated_source_url": "https://base.garant.ru/16303420/89300effb84a59912210b23abe10a68f/",
            "secondary_consolidated_text": "через шесть месяцев со дня его создания",
            "later_amendment_review": "Пункт 64 статьи 1 Закона № 39-ЗО от 01.07.2025 меняет только ссылку на Федеральный закон № 67-ФЗ, а не срок.",
            "resolution": "unresolved; source text remains verbatim and is not silently normalized"
        }],
        "parser": {"implementation": "deterministic extraction of p, h1–h6 and pre blocks from preserved MHTML HTML part",
                   "status_policy": "whole-article repeal stored as article_status record",
                   "unnumbered_policy": "two unnumbered article body blocks preserved without invented numbering"},
    }
    return metadata


def q(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def render_lean(data: dict) -> str:
    articles = {a["article_label"]: a for a in data["articles"]}
    out = [
        "import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw.TverElectionCode",
        "open RFElectionLaw.LegalNorm", "", "/-!",
        "Provisional structural formalization of the actual Article 91–100 headings in the supplied Tver Election Code MHTML.",
        f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {SOURCE_SHA}.",
        "The user-supplied MHTML was reported as retrieved over unencrypted HTTP; it is not an authenticated official TLS capture.",
        "Only Articles 98, 99 and 100 have headings in this range. Article 98 is repealed; Articles 91–97 are expressly excluded.",
        "Article 99(1) reflects the 2015 and 2025 amendments; Article 100(3) preserves a source quotation that conflicts with the 2009 amendment and a current consolidated copy.",
        "Lean validates inventory completeness and internal references only; it does not prove statutory interpretation or currency.", "-/", ""
    ]
    norm_names = {}
    kind_map = {"procedure": ".procedure", "prohibition": ".prohibition", "right": ".right",
                "permission": ".permission", "duty": ".duty", "effect": ".effect", "other": ".other"}
    for label in ["99", "100"]:
        article = articles[label]
        for i, p in enumerate(article["provisions"], 1):
            name = f"tverArticle{label}Norm{i}"
            norm_names[p["provision_id"]] = name
            out += [
                f"def {name}Text : String := {q(p['text'])}",
                f"def {name}Quote : String := {q(p['quote'])}",
                f"def {name} : Norm := {{",
                f"  kind := {kind_map[p['norm_kind']]},",
                f"  who := {q(p['who'])},",
                f"  what := {name}Text,",
                f"  quote := {name}Quote",
                "}", ""
            ]
    out += [
        "def tverArticle98Coverage : ArticleCoverage := {",
        "  articleNumber := 98, articleLabel := \"98\",",
        "  expectedProvisionIds := [\"article-98/article-status\"],",
        "  provisions := [{ id := \"article-98/article-status\", status := .repealed, rules := [] }]",
        "}", "",
        "theorem tverArticle98Coverage_complete : tverArticle98Coverage.complete = true := by decide",
        "theorem tverArticle98Coverage_valid : tverArticle98Coverage.valid = true := by decide", ""
    ]
    for label in ["99", "100"]:
        article = articles[label]
        names = [norm_names[p["provision_id"]] for p in article["provisions"]]
        out += [
            f"def tverArticle{label}Coverage : ArticleCoverage := {{",
            f"  articleNumber := {label}, articleLabel := \"{label}\",",
            "  expectedProvisionIds := [" + ", ".join(q(p["provision_id"]) for p in article["provisions"]) + "],",
            "  provisions := ["
        ]
        for p, name in zip(article["provisions"], names):
            out.append(f"    {{ id := {q(p['provision_id'])}, status := .active, rules := [{name}] }},")
        out += ["  ]", "}", "",
                f"theorem tverArticle{label}Coverage_complete : tverArticle{label}Coverage.complete = true := by decide",
                f"theorem tverArticle{label}Coverage_valid : tverArticle{label}Coverage.valid = true := by decide", ""]
    recon = next(p for p in articles["100"]["provisions"] if p["provision_id"] == "article-100/paragraph-3")
    conflict = data["unresolved_text_conflicts"][0]
    out += [
        "structure TverCodeAmendmentReconciliation91_100 where",
        "  articleLabel : String",
        "  provisionId : String",
        "  citation : String",
        "  sourceText : String",
        "  formalizedText : String",
        "  comparisonText : String",
        "  status : String",
        "  note : String",
        "  deriving Repr", "",
        "def tverCodeArticles91_100AmendmentReconciliations : List TverCodeAmendmentReconciliation91_100 := [",
        f"  {{ articleLabel := \"100\", provisionId := \"article-100/paragraph-3\", citation := {q('Закон Тверской области от 28.05.2009 № 38-ЗО')}, sourceText := {q(recon['quote'])}, formalizedText := {q(recon['text'])}, comparisonText := {q(conflict['historical_amendment_text'])}, status := \"unresolved\", note := {q('MHTML содержит «один год», тогда как Закон № 38-ЗО и сводная редакция ГАРАНТ указывают шесть месяцев; без подтверждённой промежуточной поправки расхождение не устраняется.')} }}",
        "]", "",
        "def tverCodeArticles91_100Coverage : List ArticleCoverage := [tverArticle98Coverage, tverArticle99Coverage, tverArticle100Coverage]", "",
        "def tverCodeArticles91_100Norms : List Norm := [" + ", ".join(norm_names.values()) + "]", "",
        "theorem tverCodeArticles91_100_article_count : tverCodeArticles91_100Coverage.length = 3 := by decide",
        "theorem tverCodeArticles91_100_provision_count :",
        "    (tverCodeArticles91_100Coverage.flatMap (fun coverage => coverage.provisions)).length = 7 := by decide",
        "theorem tverCodeArticles91_100_active_provision_count :",
        "    ((tverCodeArticles91_100Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = 6 := by decide",
        "theorem tverCodeArticles91_100_repealed_provision_count :",
        "    ((tverCodeArticles91_100Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = 1 := by decide",
        "theorem tverCodeArticles91_100_norm_count : tverCodeArticles91_100Norms.length = 6 := by decide",
        "theorem tverCodeArticles91_100_complete : tverCodeArticles91_100Coverage.all ArticleCoverage.complete = true := by decide",
        "theorem tverCodeArticles91_100_valid : tverCodeArticles91_100Coverage.all ArticleCoverage.valid = true := by decide",
        "theorem tverCodeArticles91_100_amendment_reconciliation_count : tverCodeArticles91_100AmendmentReconciliations.length = 1 := by decide",
        "", "end RFElectionLaw.TverElectionCode", ""
    ]
    return "\n".join(out)


def render(data: dict) -> dict[str, str]:
    rows = []
    for article in data["articles"]:
        for p in article["provisions"]:
            rows.append({"act_id": data["act_id"], "article_number": article["article_number"],
                         "article_label": article["article_label"], "article_title": article["article_title"],
                         **p, "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA})
    fields = list(dict.fromkeys(key for row in rows for key in row))
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=fields, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    editorial = [{"act_id": data["act_id"], "article_label": a["article_label"],
                  "source_block": n["source_block"], "text": n["text"],
                  "source_path": data["source"]["path"], "source_sha256": SOURCE_SHA}
                 for a in data["articles"] for n in a["article_editorial_notes"]]
    amendments = [{"act_id": data["act_id"], **a} for a in data["official_amendment_references"]]
    summary = {"schema_version": 1, "act_id": data["act_id"], "package": data["package"],
               "as_of": data["as_of"], "citation": data["citation"], "counts": data["counts"],
               "scope": data["scope"], "source": data["source"],
               "unresolved_text_conflicts": data["unresolved_text_conflicts"],
               "article_headings": [{"article_label": a["article_label"], "article_title": a["article_title"],
                                     "status": "repealed" if a["article_label"] == "98" else "active"}
                                    for a in data["articles"]],
               "legal_interpretation_proven": False}
    jsonl = lambda items: "".join(json.dumps(x, ensure_ascii=False, separators=(",", ":")) + "\n" for x in items)
    return {
        "data/tver_code_articles91_100_metadata.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        "RFElectionLaw/TverElectionCode/Articles91_100.lean": render_lean(data),
        "results/tver-code-articles91-100-rules.jsonl": jsonl(rows),
        "results/tver-code-articles91-100-rules.csv": stream.getvalue(),
        "results/tver-code-articles91-100-editorial-notes.jsonl": jsonl(editorial),
        "results/tver-code-articles91-100-amendment-evidence.jsonl": jsonl(amendments),
        "results/tver-code-articles91-100-boundary-headings.jsonl": jsonl(data["boundary_headings"]),
        "results/tver-code-articles91-100-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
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
    print("Articles 91–100 generated outputs are reproducible." if args.check else json.dumps(parse_source()["counts"], ensure_ascii=False))


if __name__ == "__main__":
    main()
