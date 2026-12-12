#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ 20-FZ (2003), Articles 11–20."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/fz20_gas_vybory_articles11_20_metadata.json"
ARTICLES = tuple(str(i) for i in range(11, 21))
EXPECTED = {"11": 5, "12": 3, "13": 5, "14": 5, "15": 1, "16": 7, "17": 8, "18": 6, "19": 2, "20": 6}
REPEALED = {"article-13/paragraph-3"}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other", "repeal"}
PART_RE = re.compile(r"^(\d+)(?:\s+(\d+))?\s*\.\s+")
ITEM_RE = re.compile(r"^(\d+)(?:\s+(\d+))?\s*\)\s*")
ARTICLE_RE = re.compile(r"^Статья\s+(\d+)\.\s*(.+)$")
FIELDS = [
    "rule_id", "act_id", "article", "provision_id", "node_type",
    "parent_provision_id", "part", "item", "rule_family", "rule_kind",
    "status", "source_sha256", "edition_as_of", "current_text_cross_check",
    "quote", "formal_rule", "lean_module", "lean_declarations",
]
LIMITS = [
    "Provisional text-based formalization, not a legal opinion.",
    "The MHTML was supplied by the user; its embedded origin and retrieval transport are unknown. Its SHA-256 identifies the supplied bytes only.",
    "No official raw HTTPS response is archived. The official portal URL is a locator, not evidence that the archived MHTML came from that endpoint.",
    "Kontur, Garant and ConsultantPlus are secondary cross-checks; they do not authenticate the supplied MHTML.",
    "NormKind and actor annotations are provisional navigation hints, not authoritative legal conclusions.",
    "Lean checks the provision inventory and represented data; it does not prove legal interpretation, practical applicability, facts, or compliance.",
    "This batch covers Articles 11–20 only and does not change act-level coverage.",
]


def norm(value: str) -> str:
    text = " ".join(value.replace("\u00a0", " ").split())
    return re.sub(r"\s+([,;:.!?])", r"\1", text)


class ParagraphParser(HTMLParser):
    """Extract paragraph text while retaining boundaries of inline elements."""
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.paragraphs: list[str] = []
        self.current: list[str] | None = None

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag.lower() == "p":
            self.current = []
        elif self.current is not None:
            self.current.append(" ")

    def handle_data(self, data: str) -> None:
        if self.current is not None:
            self.current.append(data)

    def handle_endtag(self, tag: str) -> None:
        if tag.lower() == "p" and self.current is not None:
            value = norm("".join(self.current))
            if value:
                self.paragraphs.append(value)
            self.current = None
        elif self.current is not None:
            self.current.append(" ")


def source_payload(path: Path) -> tuple[bytes, bytes, str]:
    raw = path.read_bytes()
    message = BytesParser(policy=policy.default).parsebytes(raw)
    part = next((p for p in message.walk() if p.get_content_type() == "text/html"), None)
    if part is None:
        raise ValueError("MHTML does not contain a text/html part")
    payload = part.get_payload(decode=True)
    if payload is None:
        raise ValueError("HTML MIME part has no decodable payload")
    charset = part.get_content_charset() or "windows-1251"
    return raw, payload, payload.decode(charset)


def classify(article: str, value: str, node_type: str, status: str) -> str:
    if status == "repealed":
        return "repeal"
    if article == "11":
        if "являются работниками" in value or "являются федеральными государственными" in value:
            return "effect"
        if "осуществляется на основании" in value:
            return "procedure"
        return "duty"
    if article == "12":
        return "effect"
    if article == "13":
        return "power" if value.startswith("5.") else "duty"
    if article == "14":
        if value.startswith("1.") or value.startswith("5."):
            return "effect"
        if value.startswith("3.") or value.startswith("4."):
            return "power"
        return "duty"
    if article == "15":
        return "duty"
    if article == "16":
        return "effect" if node_type == "body" else "other"
    if article == "17":
        if "за счет средств виновной стороны" in value:
            return "responsibility"
        if "проводятся" in value:
            return "duty"
        return "effect"
    if article == "18":
        return "power" if value.startswith("3.") else "right"
    if article == "19":
        return "procedure"
    if article == "20":
        if value.startswith("1."):
            return "permission"
        if value.startswith("2."):
            return "power"
        return "procedure" if node_type == "paragraph" else "other"
    return "other"


def extract_articles(html: str) -> tuple[dict[str, list[dict]], dict[str, str], dict[str, list[str]]]:
    parser = ParagraphParser()
    parser.feed(html)
    paragraphs = parser.paragraphs
    headings: list[tuple[int, str, str]] = []
    for index, value in enumerate(paragraphs):
        match = ARTICLE_RE.match(value)
        if match:
            headings.append((index, match.group(1), match.group(2).strip()))
    found = {article for _, article, _ in headings}
    if not set(ARTICLES).issubset(found):
        raise ValueError(f"Articles 11–20 not all found: {sorted(found)}")

    actors = {
        "11": "Системный администратор и системные администраторы ГАС «Выборы»",
        "12": "Должностные лица, подписывающие документы, подготовленные с использованием ГАС «Выборы»; соответствующие документы",
        "13": "Избирательные комиссии и комиссии референдума, должностные лица, вводящие и проверяющие документы в ГАС «Выборы»",
        "14": "Федеральный центр информатизации, избирательные комиссии субъектов РФ и территориальная избирательная комиссия федеральной территории",
        "15": "Федеральные органы исполнительной власти, органы исполнительной власти субъектов РФ, органы публичной власти федеральной территории, органы местного самоуправления и должностные лица этих органов",
        "16": "ГАС «Выборы» и включаемые в её информационные ресурсы категории данных",
        "17": "Информационные ресурсы ГАС «Выборы» и органы, устанавливающие порядок их обращения",
        "18": "Члены избирательных комиссий, работники аппаратов и учреждений, граждане и должностные лица, имеющие право доступа",
        "19": "Правительство Российской Федерации и Центральная избирательная комиссия Российской Федерации",
        "20": "Органы публичной власти, другие организации и пользователи ГАС «Выборы»",
    }

    def number(match: re.Match[str]) -> str:
        return match.group(1) + (f".{match.group(2)}" if match.group(2) else "")

    articles: dict[str, list[dict]] = {}
    titles: dict[str, str] = {}
    editorial: dict[str, list[str]] = {}
    for article in ARTICLES:
        heading_index = next(i for i, (_, number_text, _) in enumerate(headings) if number_text == article)
        start_index, _, title = headings[heading_index]
        end_index = headings[heading_index + 1][0] if heading_index + 1 < len(headings) else len(paragraphs)
        rows: list[dict] = []
        notes: list[str] = []
        parent_id: str | None = None
        for value in paragraphs[start_index + 1:end_index]:
            if re.match(r"^ГЛАВА(?:\s|$)", value, re.I) or re.match(r"^\(Наименование в редакции", value, re.I):
                notes.append(value)
                continue
            part_match = PART_RE.match(value)
            if part_match:
                part = number(part_match)
                provision_id = f"article-{article}/paragraph-{part}"
                status = "repealed" if re.match(r"^\d+(?:\s+\d+)?\.\s+\(Пункт утратил силу", value, re.I) else "active"
                rows.append({
                    "provision_id": provision_id,
                    "node_type": "paragraph",
                    "part": part,
                    "item": None,
                    "parent_provision_id": None,
                    "status": status,
                    "rule_kind": classify(article, value, "paragraph", status),
                    "actor": actors[article],
                    "what": value,
                    "quote": value[:125],
                })
                parent_id = provision_id
                continue
            item_match = ITEM_RE.match(value)
            if item_match:
                if parent_id is None:
                    raise ValueError(f"List item without parent in Article {article}: {value[:120]}")
                item = number(item_match)
                provision_id = f"{parent_id}/item-{item}"
                status = "repealed" if re.search(r"утратил[ао]? силу", value, re.I) else "active"
                rows.append({
                    "provision_id": provision_id,
                    "node_type": "list_item",
                    "part": None,
                    "item": item,
                    "parent_provision_id": parent_id,
                    "status": status,
                    "rule_kind": classify(article, value, "list_item", status),
                    "actor": actors[article],
                    "what": value,
                    "quote": value[:125],
                })
                continue
            if parent_id is not None:
                raise ValueError(f"Unexpected unnumbered paragraph in Article {article}: {value[:160]}")
            parent_id = f"article-{article}/body"
            rows.append({
                "provision_id": parent_id,
                "node_type": "body",
                "part": None,
                "item": None,
                "parent_provision_id": None,
                "status": "active",
                "rule_kind": classify(article, value, "body", "active"),
                "actor": actors[article],
                "what": value,
                "quote": value[:125],
            })
        if len(rows) != EXPECTED[article]:
            raise ValueError(f"Article {article}: expected {EXPECTED[article]} nodes, got {len(rows)}")
        articles[article] = rows
        titles[article] = title
        if notes:
            editorial[article] = notes
    return articles, titles, editorial


def declaration(article: str, unit: dict) -> str:
    tail = unit["provision_id"].split("/", 1)[1]
    if tail == "body":
        suffix = "Body"
    else:
        suffix = tail.replace("paragraph-", "P").replace("/item-", "Item").replace(".", "_")
    return f"gasArticle{article}Norm{suffix}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-20-2003-gas-vybory", "articles-11-20"):
        raise ValueError("metadata version mismatch")
    source = data["source"]
    manifest = json.loads((root / source["manifest_path"]).read_text(encoding="utf-8"))
    raw, payload, html = source_payload(root / source["source_path"])
    if len(raw) != source["byte_length"] or hashlib.sha256(raw).hexdigest() != source["sha256"]:
        raise ValueError("MHTML hash/length mismatch")
    if len(payload) != source["html_payload_byte_length"] or hashlib.sha256(payload).hexdigest() != source["html_payload_sha256"]:
        raise ValueError("HTML payload hash/length mismatch")
    if (manifest["source_byte_length"], manifest["source_sha256"]) != (len(raw), source["sha256"]):
        raise ValueError("source archive manifest mismatch")
    if (manifest["html_payload_byte_length"], manifest["html_payload_sha256"]) != (len(payload), source["html_payload_sha256"]):
        raise ValueError("HTML payload manifest mismatch")
    if source.get("reported_provenance") != "origin_not_embedded_in_upload":
        raise ValueError("supplied source provenance was overstated")
    if source.get("transport_security") != "unknown" or source.get("server_authenticated_by_tls") is not None:
        raise ValueError("unknown source transport must remain unknown")
    if source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim an official raw response was archived")

    extracted, titles, editorial = extract_articles(html)
    if titles != data["article_titles"]:
        raise ValueError("article titles differ from MHTML")
    if editorial != data.get("article_editorial_notes", {}):
        raise ValueError("editorial notes differ from MHTML")
    if data["current_text_cross_check"]["edition_date_reported"] != "2025-05-23":
        raise ValueError("secondary edition cross-check mismatch")

    total = active = repealed = 0
    all_ids: set[str] = set()
    for article in ARTICLES:
        supplied = data["articles"][article]
        actual = extracted[article]
        if len(supplied) != EXPECTED[article] or len(actual) != EXPECTED[article]:
            raise ValueError(f"Article {article}: inventory mismatch")
        if data["expected_article_counts"][article] != EXPECTED[article]:
            raise ValueError(f"Article {article}: expected count metadata mismatch")
        for recorded, parsed in zip(supplied, actual, strict=True):
            for field in ("provision_id", "node_type", "part", "item", "parent_provision_id", "status", "what", "quote"):
                if recorded.get(field) != parsed.get(field):
                    raise ValueError(f"{recorded.get('provision_id')}: {field} differs from source structure")
            if not recorded.get("actor", "").strip() or recorded.get("rule_kind") not in KINDS:
                raise ValueError(f"{recorded['provision_id']}: missing actor or invalid rule kind")
            if recorded["rule_kind"] != parsed["rule_kind"]:
                raise ValueError(f"{recorded['provision_id']}: classification differs from deterministic classifier")
            if recorded["quote"] != recorded["what"][:125]:
                raise ValueError(f"{recorded['provision_id']}: quote prefix mismatch")
            all_ids.add(recorded["provision_id"])
            total += 1
            if recorded["status"] == "active":
                active += 1
            elif recorded["status"] == "repealed":
                repealed += 1
            else:
                raise ValueError(f"{recorded['provision_id']}: unsupported status")
    if (total, active, repealed) != (48, 47, 1):
        raise ValueError(f"batch totals mismatch: {total}/{active}/{repealed}")
    actual_repealed = {
        unit["provision_id"]
        for article in ARTICLES
        for unit in data["articles"][article]
        if unit["status"] == "repealed"
    }
    if actual_repealed != REPEALED:
        raise ValueError("repealed inventory mismatch")
    if data["expected_totals"] != {"structural_provisions": 48, "active_provisions": 47, "repealed_provisions": 1}:
        raise ValueError("batch total metadata mismatch")
    for article in ARTICLES:
        for unit in data["articles"][article]:
            parent = unit["parent_provision_id"]
            if parent is not None and parent not in all_ids:
                raise ValueError(f"{unit['provision_id']}: missing parent {parent}")
    return data


def build_rule(article: str, unit: dict, data: dict) -> dict:
    repealed = unit["status"] == "repealed"
    suffix = unit["provision_id"].split("/", 1)[1].replace("/", "-").replace(".", "-")
    return {
        "schema_version": 1,
        "rule_id": f"fz20-gas-vybory-art{article}-{suffix}",
        "act_id": "fz-20-2003-gas-vybory",
        "article": int(article),
        "provision_id": unit["provision_id"],
        "node_type": unit["node_type"],
        "parent_provision_id": unit["parent_provision_id"],
        "part": unit["part"],
        "item": unit["item"],
        "rule_family": data["rule_families"][article],
        "rule_kind": unit["rule_kind"],
        "status": "repealed_provision_retained_for_history" if repealed else "provisional_formalization",
        "source": data["source"],
        "current_text_cross_check": data["current_text_cross_check"],
        "quote": unit["quote"],
        "formal_rule": {
            "actor": unit["actor"],
            "rule": unit["what"],
            "conditions": [],
            "exceptions": [],
            "deadline": "",
        },
        "lean": {
            "module": "RFElectionLaw.FZ20GASVybory.Articles11_20",
            "declarations": [] if repealed else [declaration(article, unit)],
        },
        "limitations": LIMITS,
    }


def render_lean(data: dict) -> str:
    out = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw.FZ20GASVybory",
        "open RFElectionLaw.LegalNorm",
        "",
        "/-!",
        "Provisional, source-anchored formalization of Articles 11–20 of Federal Law No. 20-FZ of 10 January 2003.",
        "The supplied MHTML is fingerprinted, but its origin and transport are unknown; no official raw HTTPS response is archived.",
        "The edition is cross-checked against secondary references as of 23 May 2025.",
        "Actor labels and NormKind classification are provisional. The model does not resolve facts, legal interpretation, or compliance.",
        "Article body identifiers are technical keys, not invented statutory part numbers. Repealed provisions remain visible with no active Norm.",
        "-/",
        "",
    ]
    for article in ARTICLES:
        for unit in data["articles"][article]:
            if unit["status"] == "repealed":
                continue
            out.extend([
                f"def {declaration(article, unit)} : Norm := {{",
                f"  kind := .{unit['rule_kind']},",
                f"  who := {json.dumps(unit['actor'], ensure_ascii=False)},",
                f"  what := {json.dumps(unit['what'], ensure_ascii=False)},",
                f"  quote := {json.dumps(unit['quote'], ensure_ascii=False)}",
                "}",
                "",
            ])
        rows = data["articles"][article]
        out.extend([
            f"def gasArticle{article}Coverage : ArticleCoverage := {{",
            f"  articleNumber := {article},",
            "  expectedProvisionIds := [" + ", ".join(json.dumps(x["provision_id"], ensure_ascii=False) for x in rows) + "],",
            "  provisions := [",
        ])
        for index, unit in enumerate(rows):
            status = "active" if unit["status"] == "active" else "repealed"
            rules = [declaration(article, unit)] if status == "active" else []
            out.append(
                f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .{status}, rules := [{', '.join(rules)}] }}"
                + ("," if index < len(rows) - 1 else "")
            )
        out.extend([
            "  ]",
            "}",
            "",
            f"theorem gasArticle{article}Coverage_complete : gasArticle{article}Coverage.complete = true := by decide",
            "",
            f"theorem gasArticle{article}Coverage_valid : gasArticle{article}Coverage.valid = true := by decide",
            "",
        ])
    out.extend([
        "def gasArticles11_20Coverage : List ArticleCoverage := [",
        "  " + ", ".join(f"gasArticle{article}Coverage" for article in ARTICLES),
        "]",
        "",
        "theorem gasArticles11_20Coverage_complete : gasArticles11_20Coverage.all ArticleCoverage.complete = true := by decide",
        "",
        "theorem gasArticles11_20Coverage_valid : gasArticles11_20Coverage.all ArticleCoverage.valid = true := by decide",
        "",
        "end RFElectionLaw.FZ20GASVybory",
        "",
    ])
    return "\n".join(out)


def flatten(rule: dict) -> dict:
    return {
        "rule_id": rule["rule_id"],
        "act_id": rule["act_id"],
        "article": rule["article"],
        "provision_id": rule["provision_id"],
        "node_type": rule["node_type"],
        "parent_provision_id": rule["parent_provision_id"] or "",
        "part": rule["part"] or "",
        "item": rule["item"] or "",
        "rule_family": rule["rule_family"],
        "rule_kind": rule["rule_kind"],
        "status": rule["status"],
        "source_sha256": rule["source"]["sha256"],
        "edition_as_of": rule["source"]["edition_date_reported"],
        "current_text_cross_check": rule["current_text_cross_check"]["status"],
        "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"],
        "lean_declarations": ";".join(rule["lean"]["declarations"]),
    }


def export(root: Path) -> dict:
    data = load_metadata(root)
    rules = [build_rule(article, unit, data) for article in ARTICLES for unit in data["articles"][article]]
    (root / "RFElectionLaw" / "FZ20GASVybory").mkdir(parents=True, exist_ok=True)
    (root / "RFElectionLaw" / "FZ20GASVybory" / "Articles11_20.lean").write_text(render_lean(data), encoding="utf-8")
    (root / "results").mkdir(exist_ok=True)
    stem = "fz20-gas-vybory-articles11-20"
    (root / "results" / f"{stem}-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules),
        encoding="utf-8",
    )
    with (root / "results" / f"{stem}-rules.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {
        "schema_version": 1,
        "dataset": "rules",
        "act_id": "fz-20-2003-gas-vybory",
        "scope": "Federal Law No. 20-FZ of 10.01.2003, Articles 11–20",
        "article_count": len(ARTICLES),
        "structural_provision_count": len(rules),
        "active_provision_count": sum(unit["status"] == "active" for article in ARTICLES for unit in data["articles"][article]),
        "repealed_provision_count": sum(unit["status"] == "repealed" for article in ARTICLES for unit in data["articles"][article]),
        "article_summaries": {
            article: {
                "article_title": data["article_titles"][article],
                "structural_provision_count": len(data["articles"][article]),
                "active_provision_count": sum(x["status"] == "active" for x in data["articles"][article]),
                "repealed_provision_count": sum(x["status"] == "repealed" for x in data["articles"][article]),
                "rule_kind_counts": dict(sorted(Counter(x["rule_kind"] for x in data["articles"][article]).items())),
            }
            for article in ARTICLES
        },
        "source_sha256": data["source"]["sha256"],
        "source_byte_length": data["source"]["byte_length"],
        "source_transport_security": data["source"]["transport_security"],
        "source_authenticated_by_tls": data["source"]["server_authenticated_by_tls"],
        "official_raw_response_archived": False,
        "current_text_cross_check": data["current_text_cross_check"],
        "coverage_effect": "none; act-level coverage remains locator_recorded",
        "limitations": LIMITS,
    }
    (root / "results" / f"{stem}-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return summary


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    print(json.dumps(export(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
