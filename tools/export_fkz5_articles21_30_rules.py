#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FCL No. 5-FKZ, Articles 21–30."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path

from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/fkz5_articles21_30_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fkz-5-2004-referendum.mht"
MANIFEST = "sources/user-provided/2026-12-11/fkz-5-2004-referendum.manifest.json"
ARTICLES = tuple(str(n) for n in range(21, 31))
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id", "act_id", "article_number", "article_title", "provision_id", "parent_provision_id", "part_number", "node_type", "numbering_origin", "rule_family", "rule_kind", "provision_status", "status", "source_sha256", "source_path", "source_transport_security", "source_server_authenticated_by_tls", "edition_date_reported", "quote", "formal_rule", "lean_module", "lean_declarations"]
PART_RE = re.compile(r"^(\d+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)\.\s+(.+)$")
ITEM_RE = re.compile(r"^(\d+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)\)\s+(.+)$")
HEADER_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
CHAPTER_RE = re.compile(r"^(?:ГЛАВА|Глава|РАЗДЕЛ|Раздел)\s+", re.I)
REPEALED_RE = re.compile(r"\bутратил(?:а|о)?\s+силу\b", re.I)


def classify(text: str) -> str:
    if re.search(r"(?:не допускается|не могут|не вправе|не имеет права|запрещается|не может|не назначается|не проводится|исключается возможность)", text, re.I):
        return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит|возлагается)", text, re.I):
        return "duty"
    if re.search(r"(?:имеет право|имеют право|право на участие|право участвовать)", text, re.I):
        return "right"
    if re.search(r"(?:вправе|может отменить|назначает|принимает решение|определяет|устанавливает|осуществляет|регистрирует|утверждает)", text, re.I):
        return "power"
    if re.search(r"(?:не позднее|не ранее|в течение|со дня|лет|год|дней|часов|месяц|срок|до дня|по истечении)", text, re.I):
        return "procedure"
    if re.search(r"(?:осуществляется|устанавливается|вступает в силу|хранится|хранятся|является|составляют|обязательны)", text, re.I):
        return "effect"
    return "other"


def has_list_chapeau_colon(value: str) -> bool:
    value = re.sub(r"\s*\((?:В редакции|Дополнение)[^)]*\)\s*$", "", value, flags=re.I)
    return value.rstrip().endswith(":")


def split_article_30_powers(units: list[dict], actor: str) -> list[dict]:
    """The source HTML stores Article 30's 20 numbered powers inline in one paragraph."""
    if len(units) != 1 or units[0]["node_type"] != "article_body":
        raise ValueError("Article 30 must begin as one unnumbered article body")
    original = " ".join(units[0]["what"].split())
    match = re.match(r"^(.*?):\s*1\)\s*(.*)$", original)
    if not match:
        raise ValueError("Article 30 list chapeau or first item not found")
    chapeau = match.group(1).rstrip() + ":"
    remainder = match.group(2)
    markers = list(re.finditer(r"(?<!\w)([2-9]|1[0-9]|20)\)\s+", remainder))
    expected_numbers = [str(n) for n in range(1, 21)]
    found_numbers = ["1", *[marker.group(1) for marker in markers]]
    if found_numbers != expected_numbers:
        raise ValueError(f"Article 30 power markers mismatch: {found_numbers}")
    values = ["1) " + remainder[:markers[0].start()].strip().rstrip(" ;")]
    values.extend(
        remainder[marker.start():markers[index + 1].start()].strip().rstrip(" ;")
        if index + 1 < len(markers)
        else remainder[marker.start():].strip().rstrip(" ;")
        for index, marker in enumerate(markers)
    )
    numbered = []
    for value, expected in zip(values, expected_numbers, strict=True):
        item = ITEM_RE.match(value)
        if not item or item.group(1) != expected:
            raise ValueError(f"Article 30 power numbering mismatch: expected {expected}")
        numbered.append(value)
    if len(values) != 20:
        raise ValueError(f"Article 30 must contain 20 powers, got {len(values)}")
    parent = dict(units[0])
    parent["what"] = chapeau
    parent["quote"] = chapeau[:160]
    children = []
    for number, value in zip(expected_numbers, numbered, strict=True):
        children.append({
            "provision_id": f"article-30/body/item-{number}",
            "parent_provision_id": "article-30/body", "part": number, "node_type": "list_item",
            "status": "repealed" if REPEALED_RE.search(value) else "active",
            "rule_kind": classify(value), "actor": actor, "what": value,
            "quote": value[:160], "technical_id": False, "numbering_origin": "statutory"
        })
    return [parent, *children]


def lean_identifier_fragment(value: str) -> str:
    """Encode non-ASCII and punctuation in legal numbering as stable ASCII fragments."""
    return "".join(
        char if char.isascii() and (char.isalnum() or char == "_")
        else f"_u{ord(char):04X}"
        for char in value
    )


def declaration(article: str, unit: dict) -> str:
    article_id = lean_identifier_fragment(article)
    if unit["node_type"] == "article_body":
        return f"fkz5Article{article_id}NormBody"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"]
        part_id = lean_identifier_fragment(unit["part"])
        if "/item-" in parent and "/paragraph-" in parent:
            paragraph, parent_item = parent.rsplit("/item-", 1)
            parent_number = paragraph.rsplit("paragraph-", 1)[1]
            return (
                f"fkz5Article{article_id}NormP{lean_identifier_fragment(parent_number)}"
                f"Item{lean_identifier_fragment(parent_item)}Subitem{part_id}"
            )
        if "/paragraph-" in parent:
            parent_number = parent.rsplit("paragraph-", 1)[1]
            return f"fkz5Article{article_id}NormP{lean_identifier_fragment(parent_number)}Item{part_id}"
        return f"fkz5Article{article_id}NormBodyItem{part_id}"
    return f"fkz5Article{article_id}NormP{lean_identifier_fragment(unit['part'])}"


def rule_id(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body":
        return f"fkz-5-2004-art{article}-body"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"]
        parent_number = parent.rsplit("paragraph-", 1)[1] if "/paragraph-" in parent else "body"
        return f"fkz-5-2004-art{article}-{parent_number}-item-{unit['part']}"
    return f"fkz-5-2004-art{article}-p{unit['part']}"


def read_source(root: Path):
    raw = (root / SOURCE).read_bytes()
    manifest = json.loads((root / MANIFEST).read_text(encoding="utf-8"))
    if hashlib.sha256(raw).hexdigest() != manifest["source_sha256"] or len(raw) != manifest["source_byte_length"]:
        raise ValueError("MHTML does not match committed source manifest")
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    if len(html_parts) != 1:
        raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError("MIME HTML part has no decodable payload")
    if len(html_bytes) != manifest["html_payload_byte_length"] or hashlib.sha256(html_bytes).hexdigest() != manifest["html_payload_sha256"]:
        raise ValueError("embedded HTML does not match source manifest")
    parser = BlockTextParser()
    parser.feed(html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict"))
    parser.close()
    return manifest, parser.blocks


def extract_articles(blocks: list[dict], data: dict) -> dict:
    headings = [(i, match.group(1), match.group(2).strip())
                for i, block in enumerate(blocks) if (match := HEADER_RE.match(block["text"]))]
    found = {}
    for index, (start, article, title) in enumerate(headings):
        if article not in ARTICLES:
            continue
        end = headings[index + 1][0] if index + 1 < len(headings) else len(blocks)
        units = []
        current = None
        parent = None
        for block in blocks[start + 1:end]:
            value = block["text"]
            if CHAPTER_RE.match(value):
                continue
            part = PART_RE.match(value)
            item = ITEM_RE.match(value)
            if part:
                number = part.group(1)
                unit = {
                    "provision_id": f"article-{article}/paragraph-{number}",
                    "parent_provision_id": None, "part": number, "node_type": "paragraph",
                    "status": "repealed" if REPEALED_RE.search(value) else "active",
                    "rule_kind": classify(value), "actor": data["actors"][article], "what": value,
                    "quote": value[:160], "technical_id": False, "numbering_origin": "statutory"
                }
                units.append(unit)
                current = unit
                parent = unit if has_list_chapeau_colon(value) else None
            elif item and parent is not None:
                number = item.group(1)
                units.append({
                    "provision_id": f"{parent['provision_id']}/item-{number}",
                    "parent_provision_id": parent["provision_id"], "part": number, "node_type": "list_item",
                    "status": "repealed" if REPEALED_RE.search(value) else "active",
                    "rule_kind": classify(value), "actor": data["actors"][article], "what": value,
                    "quote": value[:160], "technical_id": False, "numbering_origin": "statutory"
                })
            else:
                if current is None:
                    unit = {
                        "provision_id": f"article-{article}/body", "parent_provision_id": None,
                        "part": None, "node_type": "article_body",
                        "status": "repealed" if REPEALED_RE.search(value) else "active",
                        "rule_kind": classify(value), "actor": data["actors"][article], "what": value,
                        "quote": value[:160], "technical_id": False, "numbering_origin": "source_unmarked"
                    }
                    units.append(unit)
                    current = unit
                else:
                    current["what"] += "\n" + value
                    current["quote"] = current["what"][:160]
                    if REPEALED_RE.search(value):
                        current["status"] = "repealed"
        if article == "30":
            units = split_article_30_powers(units, data["actors"][article])
        if article not in data["article_titles"] or title != data["article_titles"][article]:
            raise ValueError(f"Article {article}: heading title differs from metadata")
        found[article] = {"title": title, "units": units}
    if set(found) != set(ARTICLES):
        raise ValueError(f"article set mismatch: {sorted(found)}")
    return found


def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fkz-5-2004-referendum", "articles-21-30"):
        raise ValueError("metadata version, act, or batch mismatch")
    manifest, blocks = read_source(root)
    source = data["source"]
    fingerprint = (source.get("sha256"), source.get("byte_length"), source.get("html_payload_sha256"), source.get("html_payload_byte_length"))
    expected = (manifest["source_sha256"], manifest["source_byte_length"], manifest["html_payload_sha256"], manifest["html_payload_byte_length"])
    if fingerprint != expected or source.get("source_path") != SOURCE:
        raise ValueError("source fingerprint mismatch")
    if source.get("transport_security") != "unknown" or source.get("server_authenticated_by_tls") is not None:
        raise ValueError("provenance uncertainty must remain explicit")
    if source.get("reported_provenance") != "origin_not_embedded_in_upload" or source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim an authenticated official capture")
    parsed = extract_articles(blocks, data)
    total = active = repealed = 0
    for article in ARTICLES:
        expected_count = data["expected_article_counts"][article]
        actual = parsed[article]
        if len(actual["units"]) != expected_count:
            raise ValueError(f"Article {article}: source provision count {len(actual['units'])}, expected {expected_count}")
        cross = data["current_text_cross_checks"][article]
        if (cross.get("provider"), cross.get("status"), cross.get("edition_date_reported"), cross.get("checked_on")) != ("ConsultantPlus", "secondary_reference_cross_check_only", "2021-12-30", "2026-12-12"):
            raise ValueError(f"Article {article}: secondary cross-check metadata mismatch")
        if not cross.get("url", "").startswith("https://www.consultant.ru/document/cons_doc_LAW_48221/"):
            raise ValueError(f"Article {article}: missing article-specific secondary URL")
        if not actual["title"]:
            raise ValueError(f"Article {article}: missing heading")
        ids = [unit["provision_id"] for unit in actual["units"]]
        if len(ids) != len(set(ids)):
            raise ValueError(f"Article {article}: duplicate provision IDs")
        for unit in actual["units"]:
            if unit["rule_kind"] not in KINDS or not unit["what"].strip() or unit["quote"] != unit["what"][:160]:
                raise ValueError(f"{unit['provision_id']}: invalid rule metadata or empty text")
            if unit["status"] not in {"active", "repealed"}:
                raise ValueError(f"{unit['provision_id']}: invalid status")
            total += 1
            active += unit["status"] == "active"
            repealed += unit["status"] == "repealed"
    if (total, active, repealed) != (80, 80, 0):
        raise ValueError(f"inventory totals mismatch: {total} total / {active} active / {repealed} repealed")
    if data["expected_article_counts"] != {"21":1,"22":2,"23":7,"24":9,"25":4,"26":12,"27":7,"28":16,"29":1,"30":21}:
        raise ValueError("expected article counts changed without review")
    return {"metadata": data, "articles": parsed}


def make_rule(article: str, unit: dict, data: dict, title: str) -> dict:
    active = unit["status"] == "active"
    declarations = [declaration(article, unit)] if active else []
    return {
        "schema_version": 1, "act_id": "fkz-5-2004-referendum",
        "article_number": article, "article_title": title,
        "rule_id": rule_id(article, unit), "provision_id": unit["provision_id"],
        "parent_provision_id": unit["parent_provision_id"], "part_number": unit["part"],
        "node_type": unit["node_type"], "numbering_origin": unit["numbering_origin"],
        "rule_family": data["family"][article], "rule_kind": unit["rule_kind"],
        "provision_status": unit["status"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": data["source"], "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": unit["quote"],
        "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": "RFElectionLaw.FKZ5Referendum.Articles21_30", "declarations": declarations},
        "limitations": data["interpretive_limits"]
    }


def flatten(rule: dict) -> dict:
    source = rule["source"]
    return {
        "rule_id": rule["rule_id"], "act_id": rule["act_id"], "article_number": rule["article_number"],
        "article_title": rule["article_title"], "provision_id": rule["provision_id"],
        "parent_provision_id": rule["parent_provision_id"], "part_number": rule["part_number"],
        "node_type": rule["node_type"], "numbering_origin": rule["numbering_origin"],
        "rule_family": rule["rule_family"], "rule_kind": rule["rule_kind"],
        "provision_status": rule["provision_status"], "status": rule["status"],
        "source_sha256": source["sha256"], "source_path": source["source_path"],
        "source_transport_security": source["transport_security"],
        "source_server_authenticated_by_tls": "unknown" if source["server_authenticated_by_tls"] is None else str(source["server_authenticated_by_tls"]).lower(),
        "edition_date_reported": source["edition_date_reported"], "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"], "lean_declarations": ";".join(rule["lean"]["declarations"])
    }


def render_lean(result: dict) -> str:
    data = result["metadata"]
    articles = result["articles"]
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.FKZ5Referendum", "open RFElectionLaw.LegalNorm", "",
        "/-! Provisional text-based formalization of Federal Constitutional Law No. 5-FKZ, Articles 21–30.",
        f"Source file: {data['source']['source_path']}.",
        f"Source MHTML SHA-256: {data['source']['sha256']}.",
        f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
        f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
        "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
        "The official portal raw response is not archived; these hashes identify the supplied bytes only.",
        "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
        "Nested lists in Articles 24(2), 26(1, 6), and 28(2) remain child provisions.",
        "Article 30's twenty CEC powers are child provisions of its unnumbered article-body chapeau.",
        "-/"
    ]
    for article in ARTICLES:
        units = articles[article]["units"]
        for unit in units:
            if unit["status"] != "active":
                continue
            name = declaration(article, unit)
            lines += [
                "", f"def {name} : Norm := {{", f"  kind := .{unit['rule_kind']},",
                "  who := " + json.dumps(unit["actor"], ensure_ascii=False) + ",",
                "  what := " + json.dumps(unit["what"], ensure_ascii=False) + ",",
                "  quote := " + json.dumps(unit["quote"], ensure_ascii=False), "}"
            ]
        ids = [unit["provision_id"] for unit in units]
        lines += [
            "", f"def fkz5Article{article}Coverage : ArticleCoverage := {{",
            f"  articleNumber := {int(article)},",
            "  expectedProvisionIds := [" + ", ".join(json.dumps(value, ensure_ascii=False) for value in ids) + "],",
            "  provisions := ["
        ]
        for index, unit in enumerate(units):
            comma = "," if index < len(units) - 1 else ""
            status = "active" if unit["status"] == "active" else "repealed"
            norm_list = f"[{declaration(article, unit)}]" if status == "active" else "[]"
            lines.append(f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .{status}, rules := {norm_list} }}{comma}")
        lines += [
            "  ]", "}", "",
            f"theorem fkz5Article{article}Coverage_complete : fkz5Article{article}Coverage.complete = true := by decide",
            "", f"theorem fkz5Article{article}Coverage_valid : fkz5Article{article}Coverage.valid = true := by decide"
        ]
    lines += ["", "end RFElectionLaw.FKZ5Referendum", ""]
    return "\n".join(lines)


def export(root: Path = ROOT) -> dict:
    result = validate(root)
    data = result["metadata"]
    parsed = result["articles"]
    rules = [make_rule(article, unit, data, parsed[article]["title"]) for article in ARTICLES for unit in parsed[article]["units"]]
    per_article = {}
    for article in ARTICLES:
        units = parsed[article]["units"]
        kinds = Counter(unit["rule_kind"] for unit in units if unit["status"] == "active")
        per_article[article] = {
            "title": parsed[article]["title"],
            "structural_provision_count": len(units),
            "active_provision_count": sum(unit["status"] == "active" for unit in units),
            "repealed_provision_count": sum(unit["status"] == "repealed" for unit in units),
            "rule_count": sum(unit["status"] == "active" for unit in units),
            "rule_kind_counts": dict(sorted(kinds.items()))
        }
    lean_path = root / "RFElectionLaw/FKZ5Referendum/Articles21_30.lean"
    lean_path.parent.mkdir(parents=True, exist_ok=True)
    results = root / "results"
    results.mkdir(parents=True, exist_ok=True)
    lean_path.write_text(render_lean(result), encoding="utf-8")
    (results / "fkz5-articles21-30-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules), encoding="utf-8"
    )
    with (results / "fkz5-articles21-30-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {
        "schema_version": 1, "dataset": "rules", "act_id": "fkz-5-2004-referendum",
        "scope": data["scope"], "article_count": len(ARTICLES),
        "structural_provision_count": len(rules),
        "active_provision_count": sum(rule["provision_status"] == "active" for rule in rules),
        "repealed_provision_count": sum(rule["provision_status"] == "repealed" for rule in rules),
        "rule_count": sum(rule["status"] == "provisional_formalization" for rule in rules),
        "provisional_rule_count": sum(rule["status"] == "provisional_formalization" for rule in rules),
        "articles": per_article, "source": data["source"],
        "current_text_cross_checks": data["current_text_cross_checks"],
        "article_structure_notes": data["structure_notes"], "numeric_models": {},
        "interpretive_limits": data["interpretive_limits"], "official_raw_response_archived": False,
        "coverage_effect": "none; data/coverage.json remains locator_recorded because the user-supplied MHTML has no embedded source-origin proof"
    }
    (results / "fkz5-articles21-30-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return summary


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    summary = export(args.root)
    print(json.dumps({key: summary[key] for key in ("article_count", "structural_provision_count", "active_provision_count", "repealed_provision_count")}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
