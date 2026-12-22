#!/usr/bin/env python3
"""Generate the Tver Election Code Articles 51–60 Lean and machine-readable outputs."""
from __future__ import annotations
import argparse, csv, hashlib, html as html_lib, io, json, re, sys
from email import policy
from email.parser import BytesParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
SUPER_DIGITS = str.maketrans("0123456789", "⁰¹²³⁴⁵⁶⁷⁸⁹")
BLOCK_HTML_RE = re.compile(r"<(p|h[1-6]|pre)\b([^>]*)>([\s\S]*?)</\1\s*>", re.I)


def extract_blocks(html: str) -> list[str]:
    """Extract text using the same fragment-first tag handling as the committed export."""
    blocks = []
    for match in BLOCK_HTML_RE.finditer(html):
        fragment = match.group(3)

        def preserve_superscript(element):
            tag, attrs, inner = element.group(1), element.group(2), element.group(3)
            is_sup = tag.lower() == "sup" or re.search(
                r"\bclass\s*=\s*['\"][^'\"]*\b(?:W9|WA|WB)\b", attrs, re.I
            )
            return inner.translate(SUPER_DIGITS) if is_sup else inner

        fragment = re.sub(
            r"<(sup|span)\b([^>]*)>([\s\S]*?)</\1\s*>",
            preserve_superscript,
            fragment,
            flags=re.I,
        )
        fragment = re.sub(r"<br\b[^>]*>", " ", fragment, flags=re.I)
        fragment = re.sub(r"<(script|style)\b[\s\S]*?</\1\s*>", " ", fragment, flags=re.I)
        plain = re.sub(r"<[^>]*>", " ", fragment)
        value = " ".join(html_lib.unescape(plain).split())
        if value:
            blocks.append(value)
    return blocks

SOURCE_PATH = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.mht"
MANIFEST_PATH = ROOT / "sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json"
ACT_ID = "tver-code-20-zo-2003"
CITATION = "Закон Тверской области от 07.04.2003 № 20-ЗО «Избирательный кодекс Тверской области»"
WHO = "Субъект, указанный в тексте положения"
ARTICLE_LABELS = ["51", "52", "53", "54", "55", "56", "57", "58", "59", "60"]
ARTICLE_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*)\.\s*(.*)$", re.I)
NUMBER_RE = re.compile(r"^(\d+(?:[-.]\d+)*)([.)])\s*(.*)$")
LETTER_RE = re.compile(r"^([а-яё](?:-\d+)?)[)]\s*(.*)$", re.I)
EDITORIAL_RE = re.compile(
    r"^\s*\((?:наименовани[ея]|статья|пункт(?:ы)?|абзац(?:ы)?|подпункт(?:ы)?|часть|части)[\s\S]*?"
    r"(?:дополнен|дополнена|дополнено|дополнены|в редакции|изложен|изложена|утратил силу|утратили силу|исключен|исключены)", re.I)
SECTION_RE = re.compile(r"^(?:ГЛАВА|РАЗДЕЛ|ПОДРАЗДЕЛ)\s+", re.I)
STATUS_RANGE_RE = re.compile(r"(?:Пункты|Пункт)\s+(\d+)(?:\s*[-–]\s*(\d+))?\s+(утратили силу|утратил силу|исключены|исключен)", re.I)
STATUS_ABZAC_RE = re.compile(r"Абзац\s+([А-Яа-яё0-9-]+)\s+(утратил силу|утратили силу|исключен|исключены)", re.I)
STATUS_ABZAC_RANGE_RE = re.compile(r"Абзацы\s+(\d+)\s*[-–]\s*(\d+)\s+(утратили силу|утратил силу|исключены|исключен)", re.I)
STATUS_ABZAC_UNNUMBERED_RE = re.compile(r"Абзац\s+(утратил силу|утратили силу|исключен|исключены)", re.I)
LETTER_RANGE_RE = re.compile(r"^([а-яё])\)\s*[-–]\s*([а-яё])\)\s*(.*)$", re.I)
COLUMNS = ["act_id","article_number","article_label","article_title","provision_id","parent_id","statutory_number","provision_kind","status","norm_kind","who","what","quote","source_block","source_path","source_sha256","source_provenance"]
OUT_PATHS = [
 "data/tver_code_articles51_60_metadata.json",
 "RFElectionLaw/TverElectionCode/Articles51_60.lean",
 "results/tver-code-articles51-60-rules.jsonl",
 "results/tver-code-articles51-60-rules.csv",
 "results/tver-code-articles51-60-editorial-notes.jsonl",
 "results/tver-code-articles51-60-status-references.jsonl",
 "results/tver-code-articles51-60-summary.json",
]


def norm_kind(value: str) -> str:
    if re.search(r"не\s+вправе|не\s+имеют\s+права|не\s+имеет\s+права|не\s+допускается|не\s+могут\s+быть\s+избран|запрещ", value, re.I): return "prohibition"
    if re.search(r"обязан|обязаны|должен|должны", value, re.I): return "duty"
    if re.search(r"имеет\s+право|имеют\s+право|обладает\s+правом|вправе", value, re.I): return "right"
    if re.search(r"разрешается|может\s+быть\s+использован|может\s+осуществ", value, re.I): return "permission"
    if re.search(r"назначаются|назначается|проводятся|проводится|порядок\s+организации|осуществляется|устанавливаются|определяется\s+порядок", value, re.I): return "procedure"
    if re.search(r"является|имеет\s+прямое\s+действие|применяется", value, re.I): return "effect"
    return "other"


def provision_status(value: str) -> str:
    numeric, letter = NUMBER_RE.match(value), LETTER_RE.match(value)
    text = (numeric.group(3) if numeric else (letter.group(2) if letter else value)).strip().lstrip("(").strip().lower()
    if text.startswith(("утратил силу","утратила силу","утратило силу","утратили силу")): return "repealed"
    if text.startswith(("исключен","исключена","исключено","исключены")): return "excluded"
    return "active"


def parse_source() -> dict:
    raw = SOURCE_PATH.read_bytes()
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    digest = hashlib.sha256(raw).hexdigest()
    if len(raw) != manifest["source_byte_length"] or digest != manifest["source_sha256"]:
        raise ValueError("MHTML bytes do not match the source manifest")
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [p for p in message.walk() if p.get_content_type() == "text/html"]
    if len(html_parts) != 1: raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None: raise ValueError("MHTML HTML part has no decodable payload")
    html = html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict")
    if len(html_bytes) != manifest["html_payload_byte_length"]: raise ValueError("HTML payload length mismatch")
    html_digest = hashlib.sha256(html_bytes).hexdigest()
    if html_digest != manifest["html_payload_sha256"]: raise ValueError("HTML payload SHA-256 mismatch")

    blocks = extract_blocks(html)
    headings = []
    for i, value in enumerate(blocks):
        match = ARTICLE_RE.match(value)
        if match: headings.append({"index": i, "number": match.group(1), "title": match.group(2).strip()})

    articles = []
    for pos, heading in enumerate(headings):
        if heading["number"] not in ARTICLE_LABELS: continue
        stop = headings[pos + 1]["index"] if pos + 1 < len(headings) else len(blocks)
        body = blocks[heading["index"] + 1:stop]
        provisions, notes, refs, structural = [], [], [], []
        if re.match(r"^\(\s*Утратила силу", heading["title"], re.I):
            quote = f"Статья {heading['number']}. {heading['title']}"
            provisions.append({"provision_id": f"article-{heading['number']}/article-status",
                               "number": None, "parent_id": None, "provision_kind": "article_status",
                               "status": "repealed", "source_block": 0, "text": quote,
                               "status_evidence": quote})
        current_parent = None
        child_counts: dict[str, int] = {}
        for source_block, value in enumerate(body, start=1):
            if SECTION_RE.match(value):
                structural.append({"source_block": source_block, "text": value})
                continue
            if EDITORIAL_RE.match(value):
                notes.append({"source_block": source_block, "text": value})
                rm = STATUS_RANGE_RE.search(value)
                arm = STATUS_ABZAC_RANGE_RE.search(value)
                am = STATUS_ABZAC_RE.search(value)
                au = STATUS_ABZAC_UNNUMBERED_RE.search(value)
                if rm:
                    first, last = int(rm.group(1)), int(rm.group(2) or rm.group(1))
                    status = "repealed" if "утрат" in rm.group(3).lower() else "excluded"
                    for target in range(first, last + 1):
                        refs.append({"target_id": f"article-{heading['number']}/paragraph-{target}",
                                     "target_kind": "paragraph", "target_label": str(target),
                                     "status": status, "source_block": source_block, "quote": value})
                elif arm:
                    first, last = int(arm.group(1)), int(arm.group(2))
                    status = "repealed" if "утрат" in arm.group(3).lower() else "excluded"
                    for target in range(first, last + 1):
                        refs.append({"target_id": f"{current_parent or ('article-' + heading['number'])}/unnumbered-{target}",
                                     "target_kind": "unnumbered_paragraph", "target_label": str(target),
                                     "parent_id": current_parent, "status": status,
                                     "source_block": source_block, "quote": value})
                elif am:
                    target = am.group(1)
                    status = "repealed" if "утрат" in am.group(2).lower() else "excluded"
                    refs.append({"target_id": f"{current_parent or ('article-' + heading['number'])}/unnumbered-{target}",
                                 "target_kind": "unnumbered_paragraph", "target_label": target,
                                 "parent_id": current_parent, "status": status,
                                 "source_block": source_block, "quote": value})
                elif au:
                    status = "repealed" if "утрат" in au.group(1).lower() else "excluded"
                    refs.append({"target_id": f"{current_parent or ('article-' + heading['number'])}/unnumbered-unspecified-{source_block}",
                                 "target_kind": "unnumbered_paragraph_unidentified", "target_label": None,
                                 "parent_id": current_parent, "status": status,
                                 "source_block": source_block, "quote": value})
                continue

            letter_range = LETTER_RANGE_RE.match(value)
            if letter_range:
                first, last = letter_range.group(1).lower(), letter_range.group(2).lower()
                if current_parent is None:
                    raise ValueError(f"unparented subitem range in Article {heading['number']}")
                number = f"{first}-{last}"
                status = "repealed" if "утрат" in value.lower() else ("excluded" if "исключ" in value.lower() else "active")
                record = {"provision_id": f"{current_parent}/subitem-range-{first}-{last}",
                          "number": number, "parent_id": current_parent, "provision_kind": "subitem_range",
                          "covered_numbers": [first, last], "status": status,
                          "source_block": source_block, "text": value}
                if status == "active":
                    record["norm_kind"], record["who"] = norm_kind(value), WHO
                else:
                    record["status_evidence"] = value
                provisions.append(record)
                continue

            numeric, letter = NUMBER_RE.match(value), LETTER_RE.match(value)
            if numeric or letter:
                is_letter = letter is not None
                number = letter.group(1) if is_letter else numeric.group(1)
                marker = ")" if is_letter else numeric.group(2)
                parent_id = current_parent if is_letter else None
                provision_kind = "subitem" if is_letter else ("item" if marker == ")" else "paragraph")
                provision_id = f"{parent_id}/subitem-{number}" if is_letter else f"article-{heading['number']}/{'item' if marker == ')' else 'paragraph'}-{number}"
                status = provision_status(value)
                record = {"provision_id": provision_id, "number": number, "parent_id": parent_id,
                          "provision_kind": provision_kind, "status": status,
                          "source_block": source_block, "text": value}
                if status == "active":
                    record["norm_kind"], record["who"] = norm_kind(value), WHO
                else: record["status_evidence"] = value
                provisions.append(record)
                if not is_letter: current_parent = provision_id
                continue

            if current_parent:
                sequence = child_counts.get(current_parent, 0) + 1
                child_counts[current_parent] = sequence
                status = provision_status(value)
                record = {"provision_id": f"{current_parent}/block-{sequence}", "number": None,
                          "parent_id": current_parent, "provision_kind": "subitem",
                          "status": status, "source_block": source_block, "text": value}
                if status == "active": record["norm_kind"], record["who"] = norm_kind(value), WHO
                else: record["status_evidence"] = value
                provisions.append(record)
            else:
                sequence = sum(1 for p in provisions if p["parent_id"] is None and p["provision_kind"] == "article_body") + 1
                provisions.append({"provision_id": f"article-{heading['number']}/body-{sequence}",
                                   "number": None, "parent_id": None, "provision_kind": "article_body",
                                   "status": "active", "source_block": source_block, "text": value,
                                   "norm_kind": norm_kind(value), "who": WHO})

        articles.append({"article_number": int(heading["number"].split("-")[0]),
                         "article_label": heading["number"], "article_title": heading["title"],
                         "source_block_count": len(body), "provisions": provisions,
                         "article_editorial_notes": notes, "status_references": refs,
                         "structural_headings": structural})

    if [a["article_label"] for a in articles] != ARTICLE_LABELS:
        raise ValueError("source did not yield the complete Articles 51–60 range")
    all_p = [p for a in articles for p in a["provisions"]]
    all_n = [n for a in articles for n in a["article_editorial_notes"]]
    all_r = [r for a in articles for r in a["status_references"]]
    counts = {"article_count": len(articles), "source_block_count": sum(a["source_block_count"] for a in articles),
              "provision_count": len(all_p), "active": sum(p["status"] == "active" for p in all_p),
              "repealed": sum(p["status"] == "repealed" for p in all_p),
              "excluded": sum(p["status"] == "excluded" for p in all_p),
              "article_status_count": sum(p["provision_kind"] == "article_status" for p in all_p),
              "editorial_note_count": len(all_n), "status_reference_count": len(all_r),
              "structural_heading_count": sum(len(a["structural_headings"]) for a in articles)}
    expected = {"article_count":10,"source_block_count":246,"provision_count":231,"active":213,
                "repealed":14,"excluded":4,"article_status_count":2,"editorial_note_count":15,
                "status_reference_count":5,"structural_heading_count":2}
    if counts != expected: raise ValueError(f"unexpected Articles 51–60 structure: {counts}")
    for article in articles:
        ids = [p["provision_id"] for p in article["provisions"]]
        if len(ids) != len(set(ids)): raise ValueError(f"duplicate provision IDs in Article {article['article_label']}")
        id_set = set(ids)
        if any(p["parent_id"] is not None and p["parent_id"] not in id_set for p in article["provisions"]):
            raise ValueError(f"unresolved parent ID in Article {article['article_label']}")
        assigned = ([p["source_block"] for p in article["provisions"] if p["source_block"] > 0]
                    + [n["source_block"] for n in article["article_editorial_notes"]]
                    + [h["source_block"] for h in article["structural_headings"]])
        if sorted(assigned) != list(range(1, article["source_block_count"] + 1)):
            raise ValueError(f"source text block gap in Article {article['article_label']}")

    amendment_checks = []
    official_amendment_references = [{
        "citation":"Закон Тверской области от 16.06.2026 № 34-ЗО «О внесении изменений в Избирательный кодекс Тверской области»",
        "official_publication_url":"https://publication.pravo.gov.ru/document/6900202606160002",
        "publication_number":"6900202606160002","published_on":"2026-06-16","entry_into_force":"2026-06-16",
        "official_binary_archived":False,
        "secondary_context_url":"https://www.zsto.ru/press-center/news/news-zsto/vneseny-izmeneniya-v-izbiratelnyy-kodeks-tverskoy-oblasti-16062026/",
        "scope_note":"The Legislative Assembly press release says this amendment also adjusted maximum spending limits for election funds. This is context, not a clause-level redline proof."
    }]

    return {
        "schema_version":1,"act_id":ACT_ID,"citation":CITATION,"package":"articles-51-60",
        "as_of":"2026-12-13","status":"provisional_formalization_from_user_supplied_http_copy",
        "edition_note":("The archived MHTML research input was reported as retrieved over unencrypted HTTP and is not a TLS-authenticated official capture. "
                        "It contains the consolidated text available in the user-supplied copy; exact currency of every provision has not been independently established. Source coverage remains locator_recorded."),
        "source":{"path":manifest["archive_path"],"manifest_path":"sources/user-provided/2026-12-11/tver-code-20-zo-2003.manifest.json",
                  "source_kind":manifest["source_kind"],"source_sha256":digest,"source_byte_length":len(raw),
                  "html_payload_sha256":html_digest,"html_payload_byte_length":len(html_bytes),
                  "reported_provenance":manifest["reported_provenance"],
                  "official_locator":manifest["official_portal_locator"],"transport_security":"unencrypted_http",
                  "server_authentication":"not_authenticated_by_tls","coverage_effect":"none; coverage remains locator_recorded"},
        "parser":{"implementation":"fragment-first MHTML block extraction in tools/export_tver_code_articles51_60_rules.py",
                  "block_tags":"p, h1–h6 and pre; pre is required for article headings 44 and 50 in this source",
                  "numbering_policy":"Statutory article labels and provision numbers are retained as strings, including hyphenated, dotted and Cyrillic-letter forms. Gaps are preserved and no missing provision is synthesized.",
                  "parent_policy":"Unnumbered source paragraphs are attached to a numbered parent only when they follow that parent in the source; article-body paragraphs use technical body-N IDs.",
                  "status_policy":"Explicit repeal/exclusion statements at the beginning of a numbered, lettered or ranged subitem set its status; amendment notes referring to absent or unnumbered paragraphs are stored as status references, not synthetic provisions.",
                  "article_status_policy":"Articles whose own heading states that the entire article is repealed are represented by one article_status record with source_block 0; this is not counted as a body text block.",
                  "editorial_note_policy":"Standalone amendment notes are retained separately with their source block positions and are not converted into active provisions.",
                  "structural_heading_policy":"Chapter and section headings inside article boundaries are preserved separately and are not treated as legal provisions.",
                  "norm_kind_policy":"NormKind labels are provisional lexical classifications. Actor labels are deliberately generic; the Lean model does not decide legal interpretation or facts."},
        "counts":counts,
        "law_58_zo_amendment_checks":[{"provision_id":p,"article_label":a,"number":n,"required_phrase":phrase}
                                      for p,a,n,phrase in amendment_checks],
        "official_amendment_references":official_amendment_references,
        "articles":articles,
    }


def jstr(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)

def norm_name(label: str, index: int) -> str:
    return f"tverArticle{label.replace('-', '_')}Norm{index + 1}"

def coverage_name(label: str) -> str:
    return f"tverArticle{label.replace('-', '_')}Coverage"


def render_lean(data: dict) -> str:
    lines = ["import RFElectionLaw.LegalNorm","",
             "namespace RFElectionLaw.TverElectionCode",
             "open RFElectionLaw.LegalNorm","",
             "/-!",
             "Provisional provision-level formalization of Articles 51–60 of the Tver Oblast Election Code (Law No. 20-ZO of 7 April 2003).",
             f"Source bytes: {data['source']['source_byte_length']}; SHA-256: {data['source']['source_sha256']}.",
             "The source is a user-supplied MHTML export reported as downloaded over unencrypted HTTP; server TLS authentication is absent.",
             "This module preserves statutory structure and literal text. It does not claim an authenticated official capture or raise the act coverage stage.",
             "Each active structural provision has one typed Norm with a verbatim extracted quote. Repealed and excluded provisions remain visible without active Norms.",
             "Articles 55 and 59 are wholly repealed; their article-heading status is preserved without inventing numbered paragraphs.",
             "Lean proves inventory completeness and internal validity only; NormKind and actor annotations are provisional.",
             "Exact inserted article labels are stored in ArticleCoverage.articleLabel. No missing statutory text is synthesized.",
             "-/",""]
    all_norms = []
    for article in data["articles"]:
        norm_names = []
        for i, p in enumerate(article["provisions"]):
            if p["status"] != "active":
                norm_names.append(None)
                continue
            name = norm_name(article["article_label"], i)
            norm_names.append(name)
            all_norms.append(name)
            lines += [f"def {name} : Norm := {{",f"  kind := .{p['norm_kind']},",
                      f"  who := {jstr(p['who'])},",f"  what := {jstr(p['text'])},",
                      f"  quote := {jstr(p['text'])}","}",""]
        cov = coverage_name(article["article_label"])
        lines += [f"def {cov} : ArticleCoverage := {{",f"  articleNumber := {article['article_number']},",
                  f"  articleLabel := {jstr(article['article_label'])},",
                  "  expectedProvisionIds := [" + ", ".join(jstr(p["provision_id"]) for p in article["provisions"]) + "],",
                  "  provisions := ["]
        for i,p in enumerate(article["provisions"]):
            rules = f"[{norm_names[i]}]" if norm_names[i] else "[]"
            comma = "," if i+1 < len(article["provisions"]) else ""
            lines.append(f"    {{ id := {jstr(p['provision_id'])}, status := .{p['status']}, rules := {rules} }}{comma}")
        lines += ["  ]","}","",f"theorem {cov}_complete : {cov}.complete = true := by decide",
                  f"theorem {cov}_valid : {cov}.valid = true := by decide",""]

    refs = [r for a in data["articles"] for r in a["status_references"]]
    heads = [{"article_label":a["article_label"],**h} for a in data["articles"] for h in a["structural_headings"]]
    lines += ["structure Articles51_60HistoricalStatusReference where","  targetId : String","  status : ProvisionStatus",
              "  quote : String","  deriving Repr","","def tverCodeArticles51_60StatusReferences : List Articles51_60HistoricalStatusReference :=","  ["]
    for i,r in enumerate(refs):
        comma = "," if i+1 < len(refs) else ""
        lines.append(f"    {{ targetId := {jstr(r['target_id'])}, status := .{r['status']}, quote := {jstr(r['quote'])} }}{comma}")
    lines += ["  ]","","theorem tverCodeArticles51_60StatusReferenceCount : tverCodeArticles51_60StatusReferences.length = 5 := by decide","",
              "structure TverCodeArticles51_60StructuralHeading where","  articleLabel : String","  sourceBlock : Nat","  text : String",
              "  deriving Repr","","def tverCodeArticles51_60StructuralHeadings : List TverCodeArticles51_60StructuralHeading :=","  ["]
    for i,h in enumerate(heads):
        comma = "," if i+1 < len(heads) else ""
        lines.append(f"    {{ articleLabel := {jstr(h['article_label'])}, sourceBlock := {h['source_block']}, text := {jstr(h['text'])} }}{comma}")
    lines += ["  ]","","theorem tverCodeArticles51_60StructuralHeadingCount : tverCodeArticles51_60StructuralHeadings.length = 2 := by decide",""]
    aggregate = ", ".join(coverage_name(a["article_label"]) for a in data["articles"])
    lines += [f"def tverCodeArticles51_60Coverage : List ArticleCoverage := [{aggregate}]","",
              "def tverCodeArticles51_60Norms : List Norm := [" + ", ".join(all_norms) + "]","",
              "theorem tverCodeArticles51_60_article_count : tverCodeArticles51_60Coverage.length = 10 := by decide",
              "theorem tverCodeArticles51_60_provision_count :",
              "    (tverCodeArticles51_60Coverage.flatMap (fun coverage => coverage.provisions)).length = 231 := by decide",
              "theorem tverCodeArticles51_60_active_provision_count :",
              "    ((tverCodeArticles51_60Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = 213 := by decide",
              "theorem tverCodeArticles51_60_repealed_provision_count :",
              "    ((tverCodeArticles51_60Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = 14 := by decide",
              "theorem tverCodeArticles51_60_excluded_provision_count :",
              "    ((tverCodeArticles51_60Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .excluded))).length = 4 := by decide",
              "theorem tverCodeArticles51_60_norm_count : tverCodeArticles51_60Norms.length = 213 := by decide",
              "theorem tverCodeArticles51_60_complete : tverCodeArticles51_60Coverage.all ArticleCoverage.complete = true := by decide",
              "theorem tverCodeArticles51_60_valid : tverCodeArticles51_60Coverage.all ArticleCoverage.valid = true := by decide","",
              "end RFElectionLaw.TverElectionCode",""]
    return "\n".join(lines)


def render_records(data: dict) -> list[dict]:
    rows = []
    for article in data["articles"]:
        for p in article["provisions"]:
            active = p["status"] == "active"
            rows.append({"act_id":data["act_id"],"article_number":str(article["article_number"]),
                         "article_label":article["article_label"],"article_title":article["article_title"],
                         "provision_id":p["provision_id"],"parent_id":p["parent_id"],
                         "statutory_number":p["number"],"provision_kind":p["provision_kind"],
                         "status":p["status"],"norm_kind":p.get("norm_kind"),"who":p.get("who"),
                         "what":p["text"] if active else None,"quote":p["text"],
                         "source_block":p["source_block"],"source_path":data["source"]["path"],
                         "source_sha256":data["source"]["source_sha256"],
                         "source_provenance":data["source"]["source_kind"]})
    return rows


def render_outputs(data: dict) -> dict[str, str]:
    metadata_text = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    records = render_records(data)
    jsonl_text = "".join(json.dumps(r, ensure_ascii=False, separators=(",", ":")) + "\n" for r in records)
    stream = io.StringIO(newline="")
    writer = csv.DictWriter(stream, fieldnames=COLUMNS, lineterminator="\n")
    writer.writeheader()
    writer.writerows(records)

    editorial_records = [{"act_id":data["act_id"],"article_label":a["article_label"],
                          "source_block":n["source_block"],"note_text":n["text"],
                          "source_path":data["source"]["path"],"source_sha256":data["source"]["source_sha256"]}
                         for a in data["articles"] for n in a["article_editorial_notes"]]
    editorial_text = "".join(json.dumps(r, ensure_ascii=False, separators=(",", ":")) + "\n" for r in editorial_records)
    reference_records = [{"act_id":data["act_id"],"article_label":a["article_label"],**r,
                          "source_path":data["source"]["path"],"source_sha256":data["source"]["source_sha256"]}
                         for a in data["articles"] for r in a["status_references"]]
    references_text = "".join(json.dumps(r, ensure_ascii=False, separators=(",", ":")) + "\n" for r in reference_records)
    summary = {"schema_version":1,"act_id":data["act_id"],"package":data["package"],"as_of":data["as_of"],
               "source_sha256":data["source"]["source_sha256"],"source_path":data["source"]["path"],
               "formalization_status":data["status"],"coverage_stage":"locator_recorded",**data["counts"],
               "norm_count":data["counts"]["active"],"rule_classification":"provisional_lexical_normkind_annotations",
               "legal_interpretation_proven":"no","law_58_zo_amendment_checks":data["law_58_zo_amendment_checks"], "official_amendment_references":data["official_amendment_references"],
               "articles":[{"article_number":a["article_number"],"article_label":a["article_label"],
                            "article_title":a["article_title"],"source_block_count":a["source_block_count"],
                            "provision_count":len(a["provisions"]),
                            "active":sum(p["status"]=="active" for p in a["provisions"]),
                            "repealed":sum(p["status"]=="repealed" for p in a["provisions"]),
                            "excluded":sum(p["status"]=="excluded" for p in a["provisions"]),
                            "article_status_count":sum(p["provision_kind"]=="article_status" for p in a["provisions"]),
                            "editorial_note_count":len(a["article_editorial_notes"]),
                            "status_reference_count":len(a["status_references"]),
                            "structural_heading_count":len(a["structural_headings"])} for a in data["articles"]]}
    return {
      OUT_PATHS[0]:metadata_text, OUT_PATHS[1]:render_lean(data),
      OUT_PATHS[2]:jsonl_text, OUT_PATHS[3]:stream.getvalue(),
      OUT_PATHS[4]:"".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in editorial_records),
      OUT_PATHS[5]:references_text,
      OUT_PATHS[6]:json.dumps(summary,ensure_ascii=False,indent=2)+"\n",
    }


def main() -> int:
    arg = argparse.ArgumentParser(description=__doc__)
    arg.add_argument("--check", action="store_true")
    args = arg.parse_args()
    outputs = render_outputs(parse_source())
    if args.check:
        mismatches = [p for p,v in outputs.items() if not (ROOT/p).exists() or (ROOT/p).read_text(encoding="utf-8") != v]
        if mismatches:
            print("Generated outputs differ: " + ", ".join(mismatches), file=sys.stderr)
            return 1
        print("Tver Election Code Articles 51–60 exports are reproducible.")
        return 0
    for relative, content in outputs.items():
        path = ROOT / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    print(json.dumps(parse_source()["counts"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
