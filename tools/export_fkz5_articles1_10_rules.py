#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Federal Constitutional Law No. 5-FKZ, Articles 1–10."""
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
META = "data/fkz5_articles1_10_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fkz-5-2004-referendum.mht"
MANIFEST = "sources/user-provided/2026-12-11/fkz-5-2004-referendum.manifest.json"
ARTICLES = tuple(str(n) for n in range(1, 11))
EXPECTED_COUNTS = {"1": 1, "2": 6, "3": 3, "4": 14, "5": 3, "6": 21, "7": 6, "8": 2, "9": 4, "10": 2}
EXPECTED_REPEALED = {
    "article-6/paragraph-5/item-6",
    "article-6/paragraph-5/item-7",
    "article-6/paragraph-5/item-9",
    "article-6/paragraph-6",
}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id", "act_id", "article_number", "article_title", "provision_id", "parent_provision_id", "part_number", "node_type", "numbering_origin", "rule_family", "rule_kind", "provision_status", "status", "source_sha256", "source_path", "source_transport_security", "source_server_authenticated_by_tls", "edition_date_reported", "quote", "formal_rule", "lean_module", "lean_declarations"]
FAMILY = {
    "1": "definition_of_federal_referendum", "2": "principles_of_referendum",
    "3": "sources_of_referendum_law", "4": "referendum_legal_definitions",
    "5": "right_to_participate_in_referendum", "6": "referendum_questions_and_subject_matter_limits",
    "7": "circumstances_precluding_referendum", "8": "languages_of_referendum",
    "9": "referendum_financing", "10": "referendum_commissions_and_administration"
}
PART_RE = re.compile(r"^(\d+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)\.\s+(.+)$")
ITEM_RE = re.compile(r"^(\d+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?\))\s+(.+)$")
HEADER_RE = re.compile(r"^Статья\s+([0-9]+(?:[-.]\d+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
CHAPTER_RE = re.compile(r"^(?:ГЛАВА|Глава|РАЗДЕЛ|Раздел)\s+", re.I)
REPEALED_RE = re.compile(r"\bутратил(?:а|о)?\s+силу\b", re.I)
ACTORS = {
  "1": "Граждане Российской Федерации; участники референдума",
  "2": "Граждане Российской Федерации; участники референдума; органы и лица, участвующие в подготовке и проведении референдума",
  "3": "Федеральные органы государственной власти; Центральная избирательная комиссия Российской Федерации",
  "4": "Участники референдума; инициативная группа; комиссия референдума; политические партии",
  "5": "Граждане Российской Федерации; дипломатические представительства и консульские учреждения Российской Федерации",
  "6": "Конституционное Собрание; федеральные органы государственной власти; инициативные группы; участники референдума",
  "7": "Инициативные группы; Центральная избирательная комиссия Российской Федерации; органы, уполномоченные назначать и проводить референдум",
  "8": "Комиссии референдума; органы государственной власти; органы местного самоуправления",
  "9": "Федеральный бюджет; инициативная группа; инициативная агитационная группа; граждане и российские юридические лица",
  "10": "Комиссии референдума; органы государственной власти; органы местного самоуправления; организации; инициативные группы"
}
NUMERIC_MODELS = {
    "5": {"minimum_age_for_participation_years": 18},
    "7": {
        "military_or_emergency_rule_wait_after_cancellation_months": 3,
        "repeat_referendum_wait_on_same_meaning_or_content_years": 2,
        "no_referendum_during_last_year_of_federal_term_years": 1
    }
}
NUMERIC_PROOFS = {
    "5": [
        "def fkz5Article5MinimumAgeForParticipationYears : Nat := 18",
        "theorem fkz5Article5_numeric_constants : fkz5Article5MinimumAgeForParticipationYears = 18 := by decide"
    ],
    "7": [
        "def fkz5Article7MilitaryOrEmergencyRuleWaitAfterCancellationMonths : Nat := 3",
        "def fkz5Article7RepeatReferendumWaitOnSameMeaningOrContentYears : Nat := 2",
        "def fkz5Article7NoReferendumDuringLastYearOfFederalTermYears : Nat := 1",
        "theorem fkz5Article7_numeric_constants : (fkz5Article7MilitaryOrEmergencyRuleWaitAfterCancellationMonths, fkz5Article7RepeatReferendumWaitOnSameMeaningOrContentYears, fkz5Article7NoReferendumDuringLastYearOfFederalTermYears) = (3, 2, 1) := by decide"
    ]
}


def classify(text: str) -> str:
    if re.search(r"(?:не допускается|не могут|не вправе|не имеет права|запрещается|не может|не назначается|не проводится|исключается возможность)", text, re.I):
        return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит|возлагается)", text, re.I):
        return "duty"
    if re.search(r"(?:имеет право|имеют право|право на участие|право участвовать)", text, re.I):
        return "right"
    if re.search(r"(?:вправе|может отменить|назначает|принимает решение|определяет|устанавливает)", text, re.I):
        return "power"
    if re.search(r"(?:не позднее|не ранее|в течение|со дня|лет|год|дней|часов|месяц|срок|до дня|по истечении)", text, re.I):
        return "procedure"
    if re.search(r"(?:осуществляется|устанавливается|вступает в силу|хранится|хранятся|является|составляют|обязательны)", text, re.I):
        return "effect"
    return "other"


def has_list_chapeau_colon(value: str) -> bool:
    stripped = re.sub(r"\s*\((?:В редакции|Дополнение)[^)]*\)\s*$", "", value, flags=re.I).rstrip()
    return stripped.endswith(":")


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
        parent = unit["parent_provision_id"].rsplit("paragraph-", 1)[1]
        return f"fkz-5-2004-art{article}-p{parent}-item-{unit['part']}"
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


def extract_articles(blocks: list[dict]) -> dict:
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
                    "rule_kind": classify(value), "actor": ACTORS[article], "what": value,
                    "quote": value[:160], "technical_id": False, "numbering_origin": "statutory"
                }
                units.append(unit)
                current = unit
                parent = unit if has_list_chapeau_colon(value) else None
            elif item and parent is not None:
                number = item.group(1)[:-1]
                units.append({
                    "provision_id": f"{parent['provision_id']}/item-{number}",
                    "parent_provision_id": parent["provision_id"], "part": number, "node_type": "list_item",
                    "status": "repealed" if REPEALED_RE.search(value) else "active",
                    "rule_kind": classify(value), "actor": ACTORS[article], "what": value,
                    "quote": value[:160], "technical_id": False, "numbering_origin": "statutory"
                })
            else:
                if current is None:
                    unit = {
                        "provision_id": f"article-{article}/body", "parent_provision_id": None,
                        "part": None, "node_type": "article_body",
                        "status": "repealed" if REPEALED_RE.search(value) else "active",
                        "rule_kind": classify(value), "actor": ACTORS[article], "what": value,
                        "quote": value[:160], "technical_id": False, "numbering_origin": "source_unmarked"
                    }
                    units.append(unit)
                    current = unit
                else:
                    current["what"] += "\n" + value
                    current["quote"] = current["what"][:160]
                    if REPEALED_RE.search(value):
                        current["status"] = "repealed"
        found[article] = {"title": title, "units": units}
    if set(found) != set(ARTICLES):
        raise ValueError(f"article set mismatch: {sorted(found)}")
    return found


def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fkz-5-2004-referendum", "articles-1-10"):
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
    parsed = extract_articles(blocks)
    total = active = 0
    for article in ARTICLES:
        expected_units = EXPECTED_COUNTS[article]
        actual = parsed[article]
        supplied = data["articles"].get(article, [])
        if len(actual["units"]) != expected_units or len(supplied) != expected_units:
            raise ValueError(f"Article {article}: provision count mismatch")
        if data["article_counts"].get(article) != expected_units or data["article_titles"].get(article) != actual["title"]:
            raise ValueError(f"Article {article}: title/count mismatch")
        for supplied_unit, extracted in zip(supplied, actual["units"], strict=True):
            for field in ("provision_id", "parent_provision_id", "part", "node_type", "status", "rule_kind", "actor", "what", "quote", "technical_id", "numbering_origin"):
                if supplied_unit.get(field) != extracted[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser")
            if supplied_unit["status"] not in {"active", "repealed"} or supplied_unit["rule_kind"] not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status/kind")
            if not supplied_unit.get("what", "").strip() or not supplied_unit.get("quote", "").strip():
                raise ValueError(f"{supplied_unit['provision_id']}: missing source text")
            total += 1
            active += supplied_unit["status"] == "active"
        cross = data["current_text_cross_checks"][article]
        if (cross.get("provider"), cross.get("status"), cross.get("edition_date_reported"), cross.get("checked_on")) != ("ConsultantPlus", "secondary_reference_cross_check_only", "2021-12-30", "2026-12-12"):
            raise ValueError(f"Article {article}: secondary cross-check metadata mismatch")
    if total != 62 or active != 58:
        raise ValueError(f"inventory totals mismatch: {total} total / {active} active")
    actual_repealed = {unit["provision_id"] for units in data["articles"].values() for unit in units if unit["status"] == "repealed"}
    if actual_repealed != EXPECTED_REPEALED:
        raise ValueError(f"repealed inventory mismatch: {sorted(actual_repealed)}")
    if data["numeric_models"] != NUMERIC_MODELS:
        raise ValueError("numeric model constants changed")
    return data


def make_rule(article: str, unit: dict, data: dict) -> dict:
    active = unit["status"] == "active"
    declarations = [declaration(article, unit)] if active else []
    return {
        "schema_version": 1, "act_id": "fkz-5-2004-referendum",
        "article_number": article, "article_title": data["article_titles"][article],
        "rule_id": rule_id(article, unit), "provision_id": unit["provision_id"],
        "parent_provision_id": unit["parent_provision_id"], "part_number": unit["part"],
        "node_type": unit["node_type"], "numbering_origin": unit["numbering_origin"],
        "rule_family": FAMILY[article], "rule_kind": unit["rule_kind"],
        "provision_status": unit["status"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": data["source"], "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": unit["quote"],
        "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": "RFElectionLaw.FKZ5Referendum.Articles1_10", "declarations": declarations},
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


def render_lean(data: dict) -> str:
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.FKZ5Referendum", "open RFElectionLaw.LegalNorm", "",
        "/-! Provisional text-based formalization of Federal Constitutional Law No. 5-FKZ, Articles 1–10.",
        f"Source file: {data['source']['source_path']}.",
        f"Source MHTML SHA-256: {data['source']['sha256']}.",
        f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
        f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
        "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
        "The official portal raw response is not archived; these hashes identify the supplied bytes only.",
        "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
        "Article 4 paragraph 2 definitions and Article 6 paragraph 5 items remain child provisions.",
        "Repealed Article 6 items 6, 7, 9 and paragraph 6 remain in coverage without active Norm declarations.",
        "-/"
    ]
    for article in ARTICLES:
        units = data["articles"][article]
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
        if article in NUMERIC_PROOFS:
            lines += ["", *NUMERIC_PROOFS[article]]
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
    data = validate(root)
    rules = [make_rule(article, unit, data) for article in ARTICLES for unit in data["articles"][article]]
    per_article = {}
    for article in ARTICLES:
        units = data["articles"][article]
        kinds = Counter(unit["rule_kind"] for unit in units if unit["status"] == "active")
        per_article[article] = {
            "structural_provision_count": len(units),
            "active_provision_count": sum(unit["status"] == "active" for unit in units),
            "repealed_provision_count": sum(unit["status"] == "repealed" for unit in units),
            "rule_count": sum(unit["status"] == "active" for unit in units),
            "rule_kind_counts": dict(sorted(kinds.items()))
        }
    lean_path = root / "RFElectionLaw/FKZ5Referendum/Articles1_10.lean"
    lean_path.parent.mkdir(parents=True, exist_ok=True)
    results = root / "results"
    results.mkdir(parents=True, exist_ok=True)
    lean_path.write_text(render_lean(data), encoding="utf-8")
    (results / "fkz5-articles1-10-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules), encoding="utf-8"
    )
    with (results / "fkz5-articles1-10-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {
        "schema_version": 1, "dataset": "rules", "act_id": "fkz-5-2004-referendum",
        "scope": data["scope"], "article_count": len(ARTICLES),
        "structural_provision_count": 62, "active_provision_count": 58, "repealed_provision_count": 4,
        "rule_count": 58, "provisional_rule_count": 58, "articles": per_article,
        "source": data["source"], "current_text_cross_checks": data["current_text_cross_checks"],
        "article_structure_notes": data["article_structure_notes"], "numeric_models": data["numeric_models"],
        "interpretive_limits": data["interpretive_limits"], "official_raw_response_archived": False,
        "coverage_effect": "none; data/coverage.json remains locator_recorded because the user-supplied MHTML has no embedded source-origin proof"
    }
    (results / "fkz5-articles1-10-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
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
