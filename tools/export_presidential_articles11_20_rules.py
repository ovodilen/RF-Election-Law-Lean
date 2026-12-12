#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 11–20."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles11_20_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = tuple(str(i) for i in range(11, 21))
EXPECTED = {"11": 2, "12": 11, "13": 1, "14": 5, "15": 6, "16": 5, "17": 3, "18": 1, "19": 30, "20": 20}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {
    "11":"foreign_participation_and_observers",
    "12":"electoral_commission_system_and_powers",
    "13":"commission_formation",
    "14":"territorial_commission_formation",
    "15":"precinct_commission_formation",
    "16":"advisory_voting_members",
    "17":"commission_public_information",
    "18":"commission_member_status",
    "19":"central_election_commission_powers",
    "20":"regional_election_commission_powers",
}
ACTORS = {
    "11":"Иностранные граждане; лица без гражданства; иностранные организации; международные организации; международные общественные движения; иностранные агенты; иностранные наблюдатели",
    "12":"Избирательные комиссии; вышестоящие и нижестоящие избирательные комиссии; государственные органы и организации; органы местного самоуправления; организации телерадиовещания; редакции периодических печатных изданий; кандидаты; политические партии; граждане Российской Федерации",
    "13":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации",
    "14":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; территориальные избирательные комиссии",
    "15":"Участковые избирательные комиссии; избирательные комиссии субъектов Российской Федерации; Центральная избирательная комиссия Российской Федерации; политические партии; избиратели",
    "16":"Кандидаты; члены избирательных комиссий с правом совещательного голоса; избирательные комиссии",
    "17":"Общероссийские и региональные государственные организации телерадиовещания; редакции государственных периодических печатных изданий; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации",
    "18":"Члены избирательных комиссий с правом решающего голоса; члены избирательных комиссий с правом совещательного голоса",
    "19":"Центральная избирательная комиссия Российской Федерации",
    "20":"Избирательная комиссия субъекта Российской Федерации",
}
HEADER = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
PART = re.compile(r"^(\d+(?:\.\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-[0-9⁰¹²³⁴⁵⁶⁷⁸⁹]+)*)\.\s+")
ITEM = re.compile(r"^(\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*)\)\s+")
CHAPTER = re.compile(r"^ГЛАВА\s+", re.I)
HEADING_NOTE = re.compile(r"^\(Наименование(?:\s|$)", re.I)
EDITORIAL = re.compile(r"^\((?:Дополнение|В редакции|Статья(?:\s|$)|Утратил|Утратила|Утратило|Пункт(?:\s|$)|Часть(?:\s|$))", re.I)

def classify(text: str) -> str:
    if re.search(r"(?:не допускается|не могут|не вправе|не имеет права|не может)", text, re.I):
        return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит)", text, re.I):
        return "duty"
    if re.search(r"(?:вправе|имеет право|могут назначить|может назначить)", text, re.I):
        return "power"
    if re.search(r"(?:не позднее|не ранее|в течение|со дня|дней|месяц|срок)", text, re.I):
        return "procedure"
    if re.search(r"(?:устанавливается|формируются|устанавливаются)", text, re.I):
        return "delegation"
    if re.search(r"(?:осуществляет|организует|регистрирует|формирует|обеспечивает|координирует|распределяет|утверждает|рассматривает|назначается|определяет|проводятся)", text, re.I):
        return "power"
    return "other"

def part_code(value: str) -> str:
    superscript = {char: f"_{digit}" for digit, char in enumerate("⁰¹²³⁴⁵⁶⁷⁸⁹")}
    return "".join(superscript.get(char, "_" if char in ".-" else char) for char in value)

def declaration(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body":
        return f"article{article}NormBody"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"]
        if parent.endswith("/body"):
            return f"article{article}NormBodyItem{part_code(unit['part'])}"
        part = parent.split("paragraph-", 1)[1]
        return f"article{article}NormP{part_code(part)}Item{part_code(unit['part'])}"
    return f"article{article}NormP{part_code(unit['part'])}"

def rule_id(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body":
        return f"fz-19-2003-art{article}-body"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"]
        prefix = "body" if parent.endswith("/body") else "p" + part_code(parent.split("paragraph-", 1)[1])
        return f"fz-19-2003-art{article}-{prefix}-item-{part_code(unit['part'])}"
    return f"fz-19-2003-art{article}-p{part_code(unit['part'])}"

def read_source(root: Path):
    raw = (root / SOURCE).read_bytes()
    manifest = json.loads((root / MANIFEST).read_text(encoding="utf-8"))
    if hashlib.sha256(raw).hexdigest() != manifest["source_sha256"] or len(raw) != manifest["source_byte_length"]:
        raise ValueError("MHTML does not match the committed source manifest")
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [part for part in message.walk() if part.get_content_type() == "text/html"]
    if len(html_parts) != 1:
        raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError("HTML payload cannot be decoded")
    if len(html_bytes) != manifest["html_payload_byte_length"] or hashlib.sha256(html_bytes).hexdigest() != manifest["html_payload_sha256"]:
        raise ValueError("embedded HTML does not match the committed manifest")
    parser = BlockTextParser()
    parser.feed(html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict"))
    parser.close()
    return manifest, parser.blocks

def extract_articles(blocks: list[dict]) -> dict:
    headings = [(i, match.group(1), match.group(2).strip())
                for i, block in enumerate(blocks) if (match := HEADER.match(block["text"]))]
    found = {}
    for index, (start, article, title) in enumerate(headings):
        if article not in ARTICLES:
            continue
        end = headings[index + 1][0] if index + 1 < len(headings) else len(blocks)
        segment = [block["text"] for block in blocks[start + 1:end] if not CHAPTER.match(block["text"])]
        units, notes = [], []
        heading_note = ""
        current = None
        parent_for_items = None
        for value in segment:
            if HEADING_NOTE.match(value):
                heading_note = value
                continue
            if EDITORIAL.match(value):
                notes.append(value)
                continue
            part = PART.match(value)
            if part:
                number = part.group(1)
                provision_id = f"article-{article}/paragraph-{number}"
                status = "repealed" if re.search(r"(?:Пункт|Часть)\s+утратил(?:а|о)?\s+силу", value, re.I) else "active"
                current = {"provision_id": provision_id, "parent_provision_id": None, "part": number,
                    "node_type": "paragraph", "status": status, "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False}
                units.append(current)
                parent_for_items = provision_id if article == "15" and number == "4" else None
                continue
            item = ITEM.match(value)
            if item and ((article == "15" and parent_for_items) or article in ("19", "20")):
                parent = parent_for_items or f"article-{article}/body"
                number = item.group(1)
                status = "repealed" if re.search(r"Подпункт\s+утратил\s+силу", value, re.I) else "active"
                units.append({"provision_id": f"{parent}/item-{number}", "parent_provision_id": parent,
                    "part": number, "node_type": "list_item", "status": status, "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False})
                continue
            if current is not None:
                current["what"] += "\n" + value
                current["quote"] = current["what"][:160]
            else:
                current = {"provision_id": f"article-{article}/body", "parent_provision_id": None, "part": None,
                    "node_type": "article_body", "status": "active", "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False}
                units.append(current)
                if article in ("19", "20"):
                    parent_for_items = current["provision_id"]
        found[article] = {"title": title, "units": units, "heading_note": heading_note, "editorial_notes": notes}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Article set mismatch: {sorted(found)}")
    return found

def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-19-2003", "articles-11-20"):
        raise ValueError("metadata version mismatch")
    manifest, blocks = read_source(root)
    source = data["source"]
    fingerprint = (source.get("sha256"), source.get("byte_length"), source.get("html_payload_sha256"), source.get("html_payload_byte_length"))
    expected_fingerprint = (manifest["source_sha256"], manifest["source_byte_length"], manifest["html_payload_sha256"], manifest["html_payload_byte_length"])
    if fingerprint != expected_fingerprint or source.get("source_path") != SOURCE:
        raise ValueError("metadata source fingerprint mismatch")
    if source.get("transport_security") != "unknown" or source.get("server_authenticated_by_tls") is not None:
        raise ValueError("source origin must remain explicitly unknown")
    if source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim an official raw response was archived")
    parsed = extract_articles(blocks)
    total = active_total = repealed_total = 0
    for article in ARTICLES:
        actual, supplied = parsed[article], data["articles"].get(article, [])
        if len(actual["units"]) != EXPECTED[article] or len(supplied) != EXPECTED[article]:
            raise ValueError(f"Article {article}: provision count mismatch")
        if data["article_titles"].get(article) != actual["title"]:
            raise ValueError(f"Article {article}: title differs from source")
        if data.get("article_heading_notes", {}).get(article, "") != actual["heading_note"]:
            raise ValueError(f"Article {article}: heading note differs from source")
        if data.get("article_editorial_notes", {}).get(article, []) != actual["editorial_notes"]:
            raise ValueError(f"Article {article}: editorial notes differ from source")
        for supplied_unit, extracted in zip(supplied, actual["units"], strict=True):
            for field in ("provision_id", "parent_provision_id", "part", "node_type", "status",
                          "rule_kind", "actor", "what", "quote", "technical_id"):
                if supplied_unit.get(field) != extracted[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser")
            if supplied_unit["status"] not in ("active", "repealed") or supplied_unit["rule_kind"] not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status or NormKind")
            if supplied_unit["status"] == "active" and not supplied_unit.get("actor", "").strip():
                raise ValueError(f"{supplied_unit['provision_id']}: active actor annotation missing")
            total += 1
            active_total += supplied_unit["status"] == "active"
            repealed_total += supplied_unit["status"] == "repealed"
        check = data["current_text_cross_checks"][article]
        if (check.get("provider"), check.get("status"), check.get("edition_date_reported")) != (
            "ConsultantPlus", "secondary_reference_only", "2024-08-08"
        ):
            raise ValueError(f"Article {article}: secondary cross-check metadata mismatch")
    if (total, active_total, repealed_total) != (84, 79, 5):
        raise ValueError(f"Inventory totals differ: {(total, active_total, repealed_total)}")
    repealed = {unit["provision_id"] for a in ARTICLES for unit in data["articles"][a] if unit["status"] == "repealed"}
    if repealed != {
        "article-12/paragraph-9", "article-16/paragraph-5",
        "article-19/body/item-6", "article-19/body/item-16", "article-20/body/item-10"
    }:
        raise ValueError("repealed provision inventory changed")
    if [u["part"] for u in data["articles"]["15"] if u["node_type"] == "list_item"] != ["1", "2"]:
        raise ValueError("Article 15 paragraph 4 child items changed")
    for article, maximum in (("19", 29), ("20", 19)):
        children = [u for u in data["articles"][article] if u["node_type"] == "list_item"]
        if len(children) != maximum or [u["part"] for u in children] != [str(i) for i in range(1, maximum + 1)]:
            raise ValueError(f"Article {article}: chapeau child list changed")
    for article in ("13", "18"):
        if len(data["articles"][article]) != 1 or data["articles"][article][0]["node_type"] != "article_body":
            raise ValueError(f"Article {article}: unnumbered body representation changed")
    if "Центральная избирательная комиссия Российской Федерации" not in data["articles"]["12"][0]["what"]:
        raise ValueError("Article 12 paragraph 1 commission list text missing")
    if not data["latest_consolidation_context"].get("secondary_sources"):
        raise ValueError("secondary consolidation references missing")
    if data["latest_consolidation_context"].get("affects_this_batch") is not False:
        raise ValueError("unexpected transition amendment scope")
    return data

def make_rule(article: str, unit: dict, data: dict) -> dict:
    name = declaration(article, unit)
    return {
        "schema_version": 1, "act_id": "fz-19-2003", "article_number": article,
        "article_title": data["article_titles"][article], "rule_id": rule_id(article, unit),
        "provision_id": unit["provision_id"], "parent_provision_id": unit["parent_provision_id"],
        "part_number": unit["part"], "node_type": unit["node_type"], "rule_family": FAMILY[article],
        "rule_kind": unit["rule_kind"], "provision_status": unit["status"],
        "status": "provisional_formalization", "source": data["source"],
        "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": unit["quote"],
        "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": "RFElectionLaw.PresidentialElection.Articles11_20",
                 "declarations": [name] if unit["status"] == "active" else []},
        "limitations": data["limits"],
    }

def flatten(rule: dict) -> dict:
    source = rule["source"]
    return {
        "rule_id": rule["rule_id"], "act_id": rule["act_id"], "article_number": rule["article_number"],
        "article_title": rule["article_title"], "provision_id": rule["provision_id"],
        "parent_provision_id": rule["parent_provision_id"], "part_number": rule["part_number"],
        "node_type": rule["node_type"], "rule_family": rule["rule_family"], "rule_kind": rule["rule_kind"],
        "provision_status": rule["provision_status"], "status": rule["status"],
        "source_sha256": source["sha256"], "source_path": source["source_path"],
        "source_transport_security": source["transport_security"],
        "source_server_authenticated_by_tls": "unknown" if source["server_authenticated_by_tls"] is None else str(source["server_authenticated_by_tls"]).lower(),
        "edition_date_reported": source["edition_date_reported"], "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"], "lean_declarations": ";".join(rule["lean"]["declarations"]),
    }

PROOFS = {
    "12": [
        "def article12WrittenResponseDays : Nat := 5",
        "def article12AdditionalVerificationDecisionDays : Nat := 10",
        "theorem article12_response_periods : (article12WrittenResponseDays, article12AdditionalVerificationDecisionDays) = (5, 10) := by decide",
    ],
    "14": [
        "def article14TerritorialCommissionFormationDeadlineDays : Nat := 35",
        "def article14MinimumProposalPeriodMonths : Nat := 1",
        "def article14OverseasCommissionMinimumMembers : Nat := 5",
        "def article14OverseasCommissionMaximumMembers : Nat := 9",
        "theorem article14_formation_limits : (article14TerritorialCommissionFormationDeadlineDays, article14MinimumProposalPeriodMonths, article14OverseasCommissionMinimumMembers, article14OverseasCommissionMaximumMembers) = (35, 1, 5, 9) := by decide",
    ],
    "15": [
        "def article15LargeStationRegisteredVoterThreshold : Nat := 3000",
        "theorem article15_large_station_threshold_is_literal : article15LargeStationRegisteredVoterThreshold = 3000 := by decide",
    ],
    "16": [
        "def article16AdvisoryMemberMinimumAgeYears : Nat := 18",
        "theorem article16_advisory_member_age_threshold : article16AdvisoryMemberMinimumAgeYears = 18 := by decide",
    ],
    "17": [
        "def article17NationalBroadcastMinutesPerWeek : Nat := 15",
        "def article17RegionalBroadcastMinutesPerWeek : Nat := 10",
        "def article17PreAppointmentBroadcastMinutesPerWeek : Nat := 10",
        "def article17PreAppointmentLeadMonths : Nat := 6",
        "def article17WeeklyPrintSpaceFractionNumerator : Nat := 1",
        "def article17WeeklyPrintSpaceFractionDenominator : Nat := 100",
        "theorem article17_information_allocation_values : (article17NationalBroadcastMinutesPerWeek, article17RegionalBroadcastMinutesPerWeek, article17PreAppointmentBroadcastMinutesPerWeek, article17PreAppointmentLeadMonths, article17WeeklyPrintSpaceFractionNumerator, article17WeeklyPrintSpaceFractionDenominator) = (15, 10, 10, 6, 1, 100) := by decide",
    ],
}

def render_lean(data: dict) -> str:
    lines = [
        "import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw.PresidentialElection",
        "open RFElectionLaw.LegalNorm", "",
        "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 11–20.",
        f"Source file: {data['source']['source_path']}.",
        f"Source MHTML SHA-256: {data['source']['sha256']}.",
        f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
        f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
        "The MHTML archive has no embedded source-origin proof; transfer transport and TLS authentication are unknown.",
        "The official portal raw response is not archived in this package; hashes prove identity with the supplied bytes only.",
        "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
        "Article 13 and 18 are unnumbered body nodes; article 15 children and article 19–20 lists retain parent IDs.",
        "Repealed paragraphs/items remain in ArticleCoverage with no active Norm declaration.", "-/",
    ]
    for article in ARTICLES:
        units = data["articles"][article]
        for unit in units:
            if unit["status"] != "active":
                continue
            lines += [
                "", f"def {declaration(article, unit)} : Norm := {{",
                f"  kind := .{unit['rule_kind']},",
                "  who := " + json.dumps(unit["actor"], ensure_ascii=False) + ",",
                "  what := " + json.dumps(unit["what"], ensure_ascii=False) + ",",
                "  quote := " + json.dumps(unit["quote"], ensure_ascii=False),
                "}",
            ]
        if article in PROOFS:
            lines += ["", *PROOFS[article]]
        lines += [
            "", f"def article{article}Coverage : ArticleCoverage := {{",
            f"  articleNumber := {int(article)},",
            "  expectedProvisionIds := [" + ", ".join(json.dumps(u["provision_id"], ensure_ascii=False) for u in units) + "],",
            "  provisions := [",
        ]
        for index, unit in enumerate(units):
            norm_list = f"[{declaration(article, unit)}]" if unit["status"] == "active" else "[]"
            comma = "," if index < len(units) - 1 else ""
            lines.append(
                f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .{unit['status']}, rules := {norm_list} }}{comma}"
            )
        lines += [
            "  ]", "}", "",
            f"theorem article{article}Coverage_complete : article{article}Coverage.complete = true := by decide", "",
            f"theorem article{article}Coverage_valid : article{article}Coverage.valid = true := by decide",
        ]
    lines += ["", "end RFElectionLaw.PresidentialElection", ""]
    return "\n".join(lines)

def export(root: Path = ROOT) -> dict:
    data = validate(root)
    rules = [make_rule(article, unit, data) for article in ARTICLES for unit in data["articles"][article]]
    per_article = {}
    for article in ARTICLES:
        units = data["articles"][article]
        active = [unit for unit in units if unit["status"] == "active"]
        kinds = Counter(unit["rule_kind"] for unit in active)
        per_article[article] = {
            "structural_provision_count": len(units), "active_provision_count": len(active),
            "repealed_provision_count": len(units) - len(active), "rule_count": len(active),
            "rule_kind_counts": dict(sorted(kinds.items())),
        }
    (root / "RFElectionLaw/PresidentialElection/Articles11_20.lean").write_text(render_lean(data), encoding="utf-8")
    (root / "results/presidential-articles11-20-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules),
        encoding="utf-8",
    )
    with (root / "results/presidential-articles11-20-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {
        "schema_version": 1, "dataset": "rules", "act_id": "fz-19-2003",
        "scope": data["scope"], "article_count": len(ARTICLES),
        "structural_provision_count": 84, "active_provision_count": 79,
        "repealed_provision_count": 5, "rule_count": 79, "provisional_rule_count": 79,
        "articles": per_article, "source": data["source"],
        "current_text_cross_checks": data["current_text_cross_checks"],
        "latest_consolidation_context": data["latest_consolidation_context"],
        "article_structure_notes": data["article_structure_notes"],
        "interpretive_notes": data["interpretive_notes"], "numeric_models": data["numeric_models"],
        "limits": data["limits"], "official_raw_response_archived": False,
        "coverage_effect": "none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin",
    }
    (root / "results/presidential-articles11-20-summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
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
