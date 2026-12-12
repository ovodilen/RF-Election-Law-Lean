#!/usr/bin/env python3
"""Build provision-level rules and Lean coverage for FZ-19 Articles 1–10."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles1_10_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = ("1", "2", "3", "4", "5", "6", "7", "8", "9", "10")
EXPECTED = {"1": 2, "2": 2, "3": 24, "4": 1, "5": 8, "6": 3, "7": 4, "8": 4, "9": 2, "10": 2}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {"1":"presidential_election_principles","2":"electoral_legislation_and_interpretation","3":"presidential_suffrage_and_eligibility","4":"federal_electoral_district","5":"calling_presidential_elections","6":"presidential_candidate_nomination","7":"election_commission_administration","8":"campaign_speech_rights","9":"presidential_election_financing","10":"election_transparency"}
ACTORS = {"1":"Граждане Российской Федерации; избиратели; кандидаты; избирательные комиссии","2":"Законодатель Российской Федерации; органы государственной власти; избирательные комиссии","3":"Граждане Российской Федерации; кандидаты на должность Президента Российской Федерации; суды; Центральная избирательная комиссия Российской Федерации","4":"Избиратели Российской Федерации; избирательные комиссии","5":"Совет Федерации Федерального Собрания Российской Федерации; Центральная избирательная комиссия Российской Федерации; избиратели","6":"Политические партии; граждане Российской Федерации; кандидаты","7":"Избирательные комиссии; органы государственной власти; органы местного самоуправления; ГАС «Выборы»","8":"Граждане Российской Федерации; политические партии; иные общественные объединения; зарегистрированные кандидаты","9":"Федеральный бюджет; кандидаты; финансовые органы","10":"Органы государственной власти; органы местного самоуправления; Центральная избирательная комиссия Российской Федерации; избирательные комиссии; граждане"}
PROOFS = {"3":["def article3GeneralVotingAgeYears : Nat := 18","def article3MinimumPresidentialCandidateAgeYears : Nat := 35","def article3MinimumResidenceYears : Nat := 25","def article3SeriousCrimeRestrictionAfterPardonYears : Nat := 10","def article3VerySeriousCrimeRestrictionAfterPardonYears : Nat := 15","def article3ExtremistCrimeRestrictionAfterPardonYears : Nat := 5","def article3CourtDecisionLookbackYears : Nat := 6","theorem article3_basic_eligibility_thresholds : (article3GeneralVotingAgeYears, article3MinimumPresidentialCandidateAgeYears, article3MinimumResidenceYears) = (18, 35, 25) := by decide","theorem article3_restriction_periods : (article3SeriousCrimeRestrictionAfterPardonYears, article3VerySeriousCrimeRestrictionAfterPardonYears, article3ExtremistCrimeRestrictionAfterPardonYears, article3CourtDecisionLookbackYears) = (10, 15, 5, 6) := by decide"],"5":["def article5OrdinaryAppointmentEarliestDaysBeforeVote : Nat := 100","def article5OrdinaryAppointmentLatestDaysBeforeVote : Nat := 90","def article5EarlyElectionAppointmentDeadlineDays : Nat := 14","def article5ShortenedPeriodNumerator : Nat := 3","def article5ShortenedPeriodDenominator : Nat := 4","theorem article5_ordinary_appointment_window : (article5OrdinaryAppointmentEarliestDaysBeforeVote, article5OrdinaryAppointmentLatestDaysBeforeVote) = (100, 90) := by decide","theorem article5_early_appointment_and_shortened_period : (article5EarlyElectionAppointmentDeadlineDays, article5ShortenedPeriodNumerator, article5ShortenedPeriodDenominator) = (14, 3, 4) := by decide"]}
LIMITS = ["Формализация предварительная, текстовая и не является юридическим заключением.","Источник — пользовательский MHTML-архив из репозитория; встроенный файл не содержит подтверждения происхождения. Транспорт загрузки неизвестен, поэтому не утверждается ни HTTP, ни TLS-аутентификация.","SHA-256 подтверждает идентичность архивных байтов, но не юридическую аутентичность и не происхождение от официального сервера.","Справочная редакция 08.08.2024 подтверждена по вторичному источнику; официальный raw response и полный пакет официальных изменений в этом PR не архивируются.","actor и rule_kind являются предварительными навигационными аннотациями, а не доказанной юридической квалификацией.","Теоремы ArticleCoverage проверяют структуру и наличие Norm, но не истинность юридической интерпретации.","Факты о гражданстве, сроках проживания, судимости, административных наказаниях, участии в организациях, календаре выборов и иных условиях остаются внешними входными данными.","Вложенные подпункты статьи 3 в пункте 5² сохранены как отдельные дочерние структурные узлы; Lean Coverage хранит их плоский перечень ID, а связь с родителем сохранена в metadata/JSONL."]
HEADER = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
PART = re.compile(r"^(\d+(?:\.\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-[0-9⁰¹²³⁴⁵⁶⁷⁸⁹]+)*)\.\s+")
ITEM = re.compile(r"^(\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*)\)\s+")
EDITORIAL = re.compile(r"^\((?:Дополнение|В редакции|Статья|Утратил|Утратила|Утратило|Пункт|Часть)", re.I)

def classify(article, text):
    if re.search(r"(?:не имеет права|не вправе|не может быть выдвинут|не может быть зарегистрирован|не могут)", text, re.I):
        return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит)", text, re.I):
        return "duty"
    if re.search(r"(?:имеет право|вправе|обладают правом|право избирать|право быть избранным)", text, re.I):
        return "right"
    if re.search(r"(?:назначает|принимает решение|определяет|устанавливает|может быть|вправе назначить)", text, re.I):
        return "power"
    if re.search(r"(?:не ранее|не позднее|в течение|со дня|лет|дней|срок)", text, re.I):
        return "procedure"
    if re.search(r"(?:осуществляются|проводятся|составляют|является|используется|производится)", text, re.I):
        return "effect"
    return "other"

def part_code(value):
    superscript_digits = str.maketrans({char: f"_{digit}" for digit, char in enumerate("⁰¹²³⁴⁵⁶⁷⁸⁹")})
    return re.sub(r"[.-]", "_", value.translate(superscript_digits))

def declaration(article, unit):
    if unit["node_type"] == "article_body":
        return f"article{article}NormBody"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"].split("paragraph-", 1)[1]
        return f"article{article}NormP{part_code(parent)}Item{part_code(unit['part'])}"
    return f"article{article}NormP{part_code(unit['part'])}"

def read_source(root):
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

def extract_articles(blocks):
    headings = [(i, match.group(1), match.group(2).strip())
                for i, block in enumerate(blocks) if (match := HEADER.match(block["text"]))]
    found = {}
    for index, (start, article, title) in enumerate(headings):
        if article not in ARTICLES:
            continue
        end = headings[index + 1][0] if index + 1 < len(headings) else len(blocks)
        segment = [block["text"] for block in blocks[start + 1:end]]
        units, notes = [], []
        current_nested_parent = None
        current_unit = None
        for value in segment:
            if EDITORIAL.match(value):
                notes.append(value)
                continue
            part = PART.match(value)
            if part:
                number = part.group(1)
                provision_id = f"article-{article}/paragraph-{number}"
                node_type = "chapeau" if article == "3" and number == "5²" else "paragraph"
                current_unit = {"provision_id": provision_id, "parent_provision_id": None, "part": number,
                    "node_type": node_type, "status": "active", "rule_kind": classify(article, value),
                    "actor": ACTORS[article], "what": value}
                units.append(current_unit)
                current_nested_parent = provision_id if article == "3" and number == "5²" else None
                continue
            if article == "3" and current_nested_parent:
                item = ITEM.match(value)
                if item:
                    number = item.group(1)
                    current_unit = {"provision_id": f"{current_nested_parent}/item-{number}",
                        "parent_provision_id": current_nested_parent, "part": number, "node_type": "list_item",
                        "status": "active", "rule_kind": classify(article, value), "actor": ACTORS[article], "what": value}
                    units.append(current_unit)
                    continue
            if current_unit is not None:
                current_unit["what"] += "\n" + value
            else:
                current_unit = {"provision_id": f"article-{article}/body", "parent_provision_id": None,
                    "part": None, "node_type": "article_body", "status": "active",
                    "rule_kind": classify(article, value), "actor": ACTORS[article], "what": value}
                units.append(current_unit)
        for unit in units:
            unit["quote"] = unit["what"][:160]
            unit["technical_id"] = False
        found[article] = {"title": title, "units": units, "editorial_notes": notes}
    if set(found) != set(ARTICLES):
        raise ValueError(f"article set mismatch: {sorted(found)}")
    return found

def validate(root):
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-19-2003", "articles-1-10"):
        raise ValueError("metadata version mismatch")
    manifest, blocks = read_source(root)
    source = data["source"]
    if (source.get("sha256"), source.get("byte_length"), source.get("html_payload_sha256"), source.get("html_payload_byte_length")) != (
        manifest["source_sha256"], manifest["source_byte_length"], manifest["html_payload_sha256"], manifest["html_payload_byte_length"]
    ):
        raise ValueError("metadata source fingerprint mismatch")
    parsed = extract_articles(blocks)
    total = 0
    for article in ARTICLES:
        actual, given = parsed[article], data["articles"].get(article, [])
        if len(actual["units"]) != EXPECTED[article] or len(given) != EXPECTED[article]:
            raise ValueError(f"Article {article}: provision count mismatch")
        if data["article_titles"].get(article) != actual["title"]:
            raise ValueError(f"Article {article}: title differs from source")
        if data["article_editorial_notes"].get(article, []) != actual["editorial_notes"]:
            raise ValueError(f"Article {article}: editorial notes differ from source")
        for supplied, extracted in zip(given, actual["units"], strict=True):
            for field in ("provision_id", "parent_provision_id", "part", "node_type", "status", "rule_kind", "actor", "what", "quote", "technical_id"):
                if supplied.get(field) != extracted[field]:
                    raise ValueError(f"{supplied.get('provision_id')}: {field} differs from source/parser")
            if supplied["status"] != "active" or supplied["rule_kind"] not in KINDS:
                raise ValueError(f"{supplied['provision_id']}: invalid status or NormKind")
            total += 1
    if total != 52:
        raise ValueError(f"expected 52 structural nodes, got {total}")
    nested = [unit for unit in data["articles"]["3"] if unit["parent_provision_id"]]
    if [unit["part"] for unit in nested] != ["1", "1¹", "1²", "2", "2¹", "3", "4"]:
        raise ValueError("Article 3 paragraph 5² child items changed")
    if not any("5²-¹." in unit["what"] for unit in data["articles"]["3"]):
        raise ValueError("hyphenated inserted paragraph 5²-¹ missing")
    if any(unit["node_type"] == "article_body" for article in ARTICLES if article != "4" for unit in data["articles"][article]):
        raise ValueError("unexpected unnumbered body outside Article 4")
    return data

def make_rule(article, unit, data):
    if unit["node_type"] == "article_body":
        slug = "body"
    elif unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"].split("paragraph-", 1)[1]
        slug = f"p{part_code(parent)}_item{part_code(unit['part'])}"
    else:
        slug = "p" + part_code(unit["part"])
    return {"schema_version": 1, "act_id": "fz-19-2003", "article_number": article,
        "article_title": data["article_titles"][article], "rule_id": f"fz-19-2003-art{article}-{slug}",
        "provision_id": unit["provision_id"], "parent_provision_id": unit["parent_provision_id"],
        "part_number": unit["part"], "node_type": unit["node_type"], "rule_family": FAMILY[article],
        "rule_kind": unit["rule_kind"], "provision_status": unit["status"], "status": "provisional_formalization",
        "source": data["source"], "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": unit["quote"], "formal_rule": {"actor": unit["actor"], "rule": unit["what"],
        "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": "RFElectionLaw.PresidentialElection.Articles1_10",
        "declarations": [declaration(article, unit)]}, "limitations": data["limits"]}

def flatten(rule):
    source = rule["source"]
    return {"rule_id": rule["rule_id"], "act_id": rule["act_id"], "article_number": rule["article_number"],
        "article_title": rule["article_title"], "provision_id": rule["provision_id"],
        "parent_provision_id": rule["parent_provision_id"], "part_number": rule["part_number"],
        "node_type": rule["node_type"], "rule_family": rule["rule_family"], "rule_kind": rule["rule_kind"],
        "provision_status": rule["provision_status"], "status": rule["status"],
        "source_sha256": source["sha256"], "source_path": source["source_path"],
        "source_transport_security": source["transport_security"],
        "source_server_authenticated_by_tls": "unknown" if source["server_authenticated_by_tls"] is None else str(source["server_authenticated_by_tls"]).lower(),
        "edition_date_reported": source["edition_date_reported"], "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"], "lean_declarations": ";".join(rule["lean"]["declarations"])}

def render_lean(data):
    lines = ["import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw.PresidentialElection",
        "open RFElectionLaw.LegalNorm", "", "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 1–10.",
        f"Source file: {data['source']['source_path']}.", f"Source MHTML SHA-256: {data['source']['sha256']}.",
        f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
        f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
        "The MHTML archive has no embedded source-origin proof; transfer transport and TLS authentication are unknown.",
        "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
        "Article 3 paragraph 5² is split into its chapeau and seven child items; hyphenated paragraphs 5²‑¹–5²‑⁴ remain separate top-level paragraphs.",
        "ArticleCoverage uses a flat ordered ID list; parent_provision_id is preserved in JSON metadata and JSONL.", "-/", ""]
    for article in ARTICLES:
        units = data["articles"][article]
        for unit in units:
            lines += [f"def {declaration(article, unit)} : Norm := {{", f"  kind := .{unit['rule_kind']},",
                "  who := " + json.dumps(unit["actor"], ensure_ascii=False) + ",",
                "  what := " + json.dumps(unit["what"], ensure_ascii=False) + ",",
                "  quote := " + json.dumps(unit["quote"], ensure_ascii=False), "}", ""]
        lines += PROOFS.get(article, [])
        if PROOFS.get(article):
            lines.append("")
        lines += [f"def article{article}Coverage : ArticleCoverage := {{", f"  articleNumber := {int(article)},",
            "  expectedProvisionIds := [" + ", ".join(json.dumps(u["provision_id"], ensure_ascii=False) for u in units) + "],",
            "  provisions := ["]
        for index, unit in enumerate(units):
            comma = "," if index < len(units) - 1 else ""
            lines.append(f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .active, rules := [{declaration(article, unit)}] }}{comma}")
        lines += ["  ]", "}", "", f"theorem article{article}Coverage_complete : article{article}Coverage.complete = true := by decide", "",
            f"theorem article{article}Coverage_valid : article{article}Coverage.valid = true := by decide", ""]
    return "\n".join(lines + ["end RFElectionLaw.PresidentialElection", ""])

def export(root):
    data = validate(root)
    rules = [make_rule(article, unit, data) for article in ARTICLES for unit in data["articles"][article]]
    per_article = {}
    for article in ARTICLES:
        units = data["articles"][article]
        kinds = Counter(unit["rule_kind"] for unit in units)
        per_article[article] = {"structural_provision_count": len(units),
            "active_provision_count": len(units), "repealed_provision_count": 0,
            "rule_count": len(units), "rule_kind_counts": dict(sorted(kinds.items()))}
    (root / "RFElectionLaw" / "PresidentialElection" / "Articles1_10.lean").write_text(render_lean(data), encoding="utf-8")
    (root / "results/presidential-articles1-10-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules), encoding="utf-8")
    with (root / "results/presidential-articles1-10-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {"schema_version": 1, "dataset": "rules", "act_id": "fz-19-2003",
        "scope": "Federal Law No. 19-FZ, Articles 1–10", "article_count": 10,
        "structural_provision_count": 52, "active_provision_count": 52, "repealed_provision_count": 0,
        "rule_count": 52, "provisional_rule_count": 52, "articles": per_article, "source": data["source"],
        "current_text_cross_check": data["current_text_cross_checks"]["1"],
        "latest_consolidation_context": data["latest_consolidation_context"],
        "limits": data["limits"], "official_raw_response_archived": False,
        "coverage_effect": "none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin"}
    (root / "results/presidential-articles1-10-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return summary

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    summary = export(args.root)
    print(json.dumps({key: summary[key] for key in ("article_count", "structural_provision_count", "active_provision_count", "repealed_provision_count")}, ensure_ascii=False))

if __name__ == "__main__":
    main()
