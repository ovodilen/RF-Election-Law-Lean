#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 21–30."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles21_30_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = tuple(str(i) for i in range(21, 31))
EXPECTED = {"21":20,"22":13,"23":47,"24":11,"25":9,"26":16,"27":14,"28":4,"29":2,"30":1}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {
    "21":"territorial_election_commission_powers","22":"precinct_election_commission_powers",
    "23":"election_commission_transparency_and_observation","24":"international_observers",
    "25":"polling_station_formation","26":"voter_list_compilation","27":"voter_list_inclusion_and_exclusion",
    "28":"voter_list_inspection_and_correction","29":"political_party_participation","30":"repealed_article",
}
ACTORS = {
    "21":"Территориальные избирательные комиссии; участковые избирательные комиссии; избиратели; органы местного самоуправления; средства массовой информации",
    "22":"Участковые избирательные комиссии; избиратели; зарегистрированные кандидаты; территориальные избирательные комиссии",
    "23":"Избирательные комиссии; члены избирательных комиссий; наблюдатели; иностранные наблюдатели; зарегистрированные кандидаты; политические партии; субъекты общественного контроля; представители средств массовой информации",
    "24":"Иностранные (международные) наблюдатели; Центральная избирательная комиссия Российской Федерации; органы государственной власти; приглашённые международные организации",
    "25":"Территориальные избирательные комиссии; избирательные комиссии субъектов Российской Федерации; дипломатические представительства и консульские учреждения Российской Федерации; главы местных администраций",
    "26":"Территориальные и участковые избирательные комиссии; органы местного самоуправления; органы регистрационного учёта; органы записи актов гражданского состояния; должностные лица; избиратели",
    "27":"Граждане Российской Федерации; избиратели; участковые и территориальные избирательные комиссии; органы регистрационного учёта; военнослужащие",
    "28":"Граждане Российской Федерации; избиратели; участковые и вышестоящие избирательные комиссии; суды",
    "29":"Политические партии; федеральный орган исполнительной власти, уполномоченный в сфере регистрации политических партий; Центральная избирательная комиссия Российской Федерации",
    "30":"",
}
HEADER = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
PART = re.compile(r"^(\d+(?:\.\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-[0-9⁰¹²³⁴⁵⁶⁷⁸⁹]+)*)\.\s+")
ITEM = re.compile(r"^(\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*)\)\s+")
CHAPTER = re.compile(r"^ГЛАВА\s+", re.I)
HEADING_NOTE = re.compile(r"^\(Наименование(?:\s|$)", re.I)
EDITORIAL = re.compile(r"^\((?:Дополнение|В редакции|Статья(?:\s|$)|Утратил|Утратила|Утратило|Пункт(?:\s|$)|Часть(?:\s|$))", re.I)

def classify(text: str) -> str:
    if re.search(r"(?:не допускается|не могут|не вправе|не имеет права|запрещается|не может)", text, re.I):
        return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит)", text, re.I):
        return "duty"
    if re.search(r"(?:имеет право|вправе|право присутствовать|право быть)", text, re.I):
        return "right"
    if re.search(r"(?:назначает|принимает решение|определяет|устанавливает|может быть сформирован|формирует|может образовываться)", text, re.I):
        return "power"
    if re.search(r"(?:не позднее|не ранее|в течение|со дня|дней|часов|месяц|срок|до дня)", text, re.I):
        return "procedure"
    if re.search(r"(?:осуществляются|проводятся|составляют|является|используется|производится)", text, re.I):
        return "effect"
    return "other"

def part_code(value: str) -> str:
    superscript = {char: f"_{digit}" for digit, char in enumerate("⁰¹²³⁴⁵⁶⁷⁸⁹")}
    return "".join(superscript.get(char, "_" if char in ".-" else char) for char in value)

def declaration(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body":
        return f"article{article}NormBody"
    if unit["node_type"] == "list_item":
        parent_part = unit["parent_provision_id"].split("paragraph-", 1)[1]
        return f"article{article}NormP{part_code(parent_part)}Item{part_code(unit['part'])}"
    return f"article{article}NormP{part_code(unit['part'])}"

def rule_id(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body":
        return f"fz-19-2003-art{article}-body"
    if unit["node_type"] == "list_item":
        parent_part = unit["parent_provision_id"].split("paragraph-", 1)[1]
        return f"fz-19-2003-art{article}-p{part_code(parent_part)}-item-{part_code(unit['part'])}"
    return f"fz-19-2003-art{article}-p{part_code(unit['part'])}"

def is_repealed_tail(tail: str) -> bool:
    return bool(re.search(r"утратил(?:а|о)?\s+силу", tail, re.I) and re.fullmatch(r"(?:\s*\([^)]*\)\s*)+", tail))

def has_list_chapeau_colon(value: str) -> bool:
    stripped = re.sub(r"\s*\((?:В редакции|Дополнение)[^)]*\)\s*$", "", value, flags=re.I).rstrip()
    return stripped.endswith(":")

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
        parent = None
        if article == "30":
            repeal = next((value for value in segment if "Статья утратила силу" in value), segment[0] if segment else "Статья утратила силу")
            units.append({
                "provision_id": "article-30/body", "parent_provision_id": None, "part": None,
                "node_type": "article_body", "status": "repealed", "rule_kind": "other",
                "actor": "", "what": repeal, "quote": repeal[:160], "technical_id": False,
            })
            found[article] = {"title": title, "units": units, "heading_note": "", "editorial_notes": []}
            continue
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
                tail = value[part.end():].strip()
                status = "repealed" if is_repealed_tail(tail) else "active"
                current = {
                    "provision_id": f"article-{article}/paragraph-{number}", "parent_provision_id": None,
                    "part": number, "node_type": "paragraph", "status": status, "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False,
                }
                units.append(current)
                parent = current if has_list_chapeau_colon(value) else None
                continue
            item = ITEM.match(value)
            if item and parent is not None:
                tail = value[item.end():].strip()
                status = "repealed" if is_repealed_tail(tail) else "active"
                units.append({
                    "provision_id": f"{parent['provision_id']}/item-{item.group(1)}",
                    "parent_provision_id": parent["provision_id"], "part": item.group(1),
                    "node_type": "list_item", "status": status, "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False,
                })
                continue
            if current is not None:
                current["what"] += "\n" + value
                current["quote"] = current["what"][:160]
            else:
                current = {
                    "provision_id": f"article-{article}/body", "parent_provision_id": None, "part": None,
                    "node_type": "article_body", "status": "active", "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False,
                }
                units.append(current)
        found[article] = {"title": title, "units": units, "heading_note": heading_note, "editorial_notes": notes}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Article set mismatch: {sorted(found)}")
    return found

def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-19-2003", "articles-21-30"):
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
    if (total, active_total, repealed_total) != (137, 129, 8):
        raise ValueError(f"Inventory totals differ: {(total, active_total, repealed_total)}")
    repealed = {unit["provision_id"] for a in ARTICLES for unit in data["articles"][a] if unit["status"] == "repealed"}
    if repealed != {
        "article-21/paragraph-1/item-10", "article-22/paragraph-1/item-6", "article-22/paragraph-2",
        "article-23/paragraph-14/item-1", "article-23/paragraph-14/item-5",
        "article-27/paragraph-5", "article-27/paragraph-6¹", "article-30/body",
    }:
        raise ValueError("repealed provision inventory changed")
    for article, parent_part, children in (("21","1",18),("22","1",11),("23","12",10),("23","13",8),("23","14",5),("25","3",3)):
        found_children = [u for u in data["articles"][article] if u["node_type"] == "list_item" and u["parent_provision_id"] == f"article-{article}/paragraph-{parent_part}"]
        if len(found_children) != children or [u["part"] for u in found_children] != [str(i) for i in range(1,children+1)]:
            raise ValueError(f"Article {article} paragraph {parent_part}: child list changed")
    for article, expected_parts in {
        "23":["1","1¹","1²","2","3","4","5","6","7","8","9","10","11","11¹","12","13","14","14¹","14²","14³","15","16","17","18"],
        "26":["1","2","3","4","5","5¹","5²","6","7","8","9","10","11","12","13","14"],
        "27":["1","2","3","4","4¹","5","6","6¹","7","8","9","10","11","12"],
    }.items():
        actual_parts = [u["part"] for u in data["articles"][article] if u["node_type"] == "paragraph"]
        if actual_parts != expected_parts:
            raise ValueError(f"Article {article}: inserted paragraph numbering changed")
    if data["articles"]["30"][0]["status"] != "repealed":
        raise ValueError("Article 30 whole-article repeal is missing")
    if not data["latest_consolidation_context"].get("secondary_sources") or data["latest_consolidation_context"].get("affects_this_batch") is not False:
        raise ValueError("consolidation context metadata mismatch")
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
        "current_text_cross_check": data["current_text_cross_checks"][article], "quote": unit["quote"],
        "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": "RFElectionLaw.PresidentialElection.Articles21_30",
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
    "23": [
        "def article23MediaContractMinimumMonthsBeforeAppointmentDecision : Nat := 2",
        "theorem article23_media_contract_notice_period : article23MediaContractMinimumMonthsBeforeAppointmentDecision = 2 := by decide",
    ],
    "25": [
        "def article25PollingStationListClarificationDeadlineDays : Nat := 10",
        "def article25FallbackFormationDeadlineDays : Nat := 12",
        "def article25SpecialPollingStationRegularDeadlineDays : Nat := 60",
        "def article25SpecialPollingStationExceptionalDeadlineDays : Nat := 3",
        "def article25ForeignPollingStationRegularDeadlineDays : Nat := 50",
        "def article25ForeignPollingStationExceptionalDeadlineDays : Nat := 5",
        "def article25ForeignPollingStationNoticeRegularDeadlineDays : Nat := 40",
        "def article25ForeignPollingStationNoticeExceptionalDeadlineDays : Nat := 3",
        "def article25PollingStationListPublicationDeadlineDays : Nat := 45",
        "def article25SpecialPollingStationPublicationDeadlineDaysAfterFormation : Nat := 2",
        "theorem article25_polling_station_deadlines : (article25PollingStationListClarificationDeadlineDays, article25FallbackFormationDeadlineDays, article25SpecialPollingStationRegularDeadlineDays, article25SpecialPollingStationExceptionalDeadlineDays, article25ForeignPollingStationRegularDeadlineDays, article25ForeignPollingStationExceptionalDeadlineDays, article25ForeignPollingStationNoticeRegularDeadlineDays, article25ForeignPollingStationNoticeExceptionalDeadlineDays, article25PollingStationListPublicationDeadlineDays, article25SpecialPollingStationPublicationDeadlineDaysAfterFormation) = (10, 12, 60, 3, 50, 5, 40, 3, 45, 2) := by decide",
    ],
    "26": [
        "def article26VoterListCompilationDeadlineDays : Nat := 11",
        "def article26VoterListDeliveryDeadlineDays : Nat := 10",
        "theorem article26_voter_list_deadlines : (article26VoterListCompilationDeadlineDays, article26VoterListDeliveryDeadlineDays) = (11, 10) := by decide",
    ],
    "28": [
        "def article28VoterListInspectionStartDaysBeforeVote : Nat := 10",
        "def article28InitialApplicationResponseDeadlineHours : Nat := 24",
        "def article28ElectionDayApplicationResponseDeadlineHours : Nat := 2",
        "def article28AppealReviewDeadlineDays : Nat := 3",
        "theorem article28_voter_list_review_deadlines : (article28VoterListInspectionStartDaysBeforeVote, article28InitialApplicationResponseDeadlineHours, article28ElectionDayApplicationResponseDeadlineHours, article28AppealReviewDeadlineDays) = (10, 24, 2, 3) := by decide",
    ],
}

def render_lean(data: dict) -> str:
    lines = [
        "import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw.PresidentialElection",
        "open RFElectionLaw.LegalNorm", "",
        "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 21–30.",
        f"Source file: {data['source']['source_path']}.",
        f"Source MHTML SHA-256: {data['source']['sha256']}.",
        f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
        f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
        "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
        "The official portal raw response is not archived; the hashes prove identity with supplied bytes only.",
        "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
        "Lists in articles 21, 22, 23 and 25 retain parent provision IDs; inserted superscripted paragraphs are distinct nodes.",
        "Article 30 is represented as a repealed body node without an active Norm declaration.", "-/",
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
                "  quote := " + json.dumps(unit["quote"], ensure_ascii=False), "}",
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
    (root / "RFElectionLaw/PresidentialElection/Articles21_30.lean").write_text(render_lean(data), encoding="utf-8")
    (root / "results/presidential-articles21-30-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules),
        encoding="utf-8",
    )
    with (root / "results/presidential-articles21-30-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {
        "schema_version": 1, "dataset": "rules", "act_id": "fz-19-2003", "scope": data["scope"],
        "article_count": len(ARTICLES), "structural_provision_count": 137, "active_provision_count": 129,
        "repealed_provision_count": 8, "rule_count": 129, "provisional_rule_count": 129,
        "articles": per_article, "source": data["source"],
        "current_text_cross_checks": data["current_text_cross_checks"],
        "latest_consolidation_context": data["latest_consolidation_context"],
        "article_structure_notes": data["article_structure_notes"],
        "interpretive_notes": data["interpretive_notes"], "numeric_models": data["numeric_models"],
        "limits": data["limits"], "official_raw_response_archived": False,
        "coverage_effect": "none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin",
    }
    (root / "results/presidential-articles21-30-summary.json").write_text(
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
