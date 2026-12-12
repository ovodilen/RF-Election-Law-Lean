#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-67 Articles 1–10¹."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/articles1_10_1_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-67-2002.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-67-2002.manifest.json"
ARTICLES = ("1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "10¹")
EXPECTED = {"1":6,"2":70,"3":7,"4":19,"5":2,"6":1,"7":1,"8":3,"9":1,"10":10,"10¹":17}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {"1":"scope_and_hierarchy_of_electoral_guarantees","2":"statutory_definitions","3":"principles_of_elections_and_referendums","4":"universal_active_and_passive_suffrage","5":"equal_electoral_rights","6":"direct_suffrage","7":"secret_ballot","8":"terms_of_office","9":"mandatory_periodic_elections","10":"calling_and_timing_of_elections","10¹":"elections_during_emergency_or_martial_law"}
ACTORS = {"1":"Граждане Российской Федерации; избиратели; участники референдумов; органы государственной власти; органы местного самоуправления; законодательные органы","2":"Лица, органы и организации, понятия которых определяются Федеральным законом № 67-ФЗ","3":"Граждане Российской Федерации; избиратели; участники референдумов; избирательные комиссии; органы публичной власти","4":"Граждане Российской Федерации; избиратели; кандидаты; суды; избирательные комиссии; органы государственной власти","5":"Граждане Российской Федерации; избиратели; участники референдумов; органы и должностные лица, назначающие выборы","6":"Граждане Российской Федерации; избиратели; участники референдумов","7":"Избирательные комиссии; граждане Российской Федерации; избиратели; участники референдумов","8":"Органы государственной власти; органы местного самоуправления; депутаты; избиратели","9":"Уполномоченные органы и должностные лица; избирательные комиссии; избиратели","10":"Уполномоченные органы и должностные лица; избирательные комиссии; суды; органы публичной власти; избиратели","10¹":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; высшие должностные лица субъектов Российской Федерации; органы исполнительной власти; избиратели; участники референдумов"}
LIMITS = ["Формализация предварительная, текстовая и не является юридическим заключением.","Источник — пользовательский MHTML-экспорт, предоставленный как выгрузка с pravo.gov.ru и полученный по HTTP без TLS-аутентификации. SHA-256 подтверждает идентичность байтов, но не происхождение от официального сервера.","Электронный и печатный тексты не сопоставлялись байт-в-байт с аутентифицированным HTTPS-ответом официального портала.","rule_kind и actor являются предварительными навигационными аннотациями, а не доказанной юридической квалификацией.","Теоремы ArticleCoverage доказывают структурную полноту и валидность хранения Norm, но не истинность правовой интерпретации.","Отменённые определения статьи 2 сохраняются в покрытии без активных Norm.","Календарные сроки, статусы граждан, судимости, режимы, территориальные обстоятельства и компетенция органов не вычисляются без внешних фактов и правовых источников."]
PROOFS = {"4":["def article4GeneralElectoralAgeYears : Nat := 18","theorem article4_general_electoral_age : article4GeneralElectoralAgeYears = 18 := by decide"],"10":["def article10EarlyElectionMaximumDelayMonths : Nat := 6","def article10NewMunicipalityElectionMaximumDelayYears : Nat := 1","def article10FederalAppointmentEarliestDays : Nat := 110","def article10FederalAppointmentLatestDays : Nat := 90","def article10SubjectAppointmentEarliestDays : Nat := 100","def article10SubjectAppointmentLatestDays : Nat := 90","def article10LocalAppointmentEarliestDays : Nat := 90","def article10LocalAppointmentLatestDays : Nat := 80","def article10AppointmentDecisionPublicationDeadlineDays : Nat := 5","def article10FallbackSubjectAppointmentLatestDays : Nat := 80","def article10FallbackLocalAppointmentLatestDays : Nat := 70","def article10CommissionDecisionPublicationDeadlineDays : Nat := 7","def article10TemporaryCommissionFormationDeadlineDays : Nat := 10","def article10TemporaryCommissionMaximumMembers : Nat := 15","theorem article10_appointment_windows : (article10FederalAppointmentEarliestDays, article10FederalAppointmentLatestDays, article10SubjectAppointmentEarliestDays, article10SubjectAppointmentLatestDays, article10LocalAppointmentEarliestDays, article10LocalAppointmentLatestDays) = (110, 90, 100, 90, 90, 80) := by decide","theorem article10_fallback_and_publication_limits : (article10EarlyElectionMaximumDelayMonths, article10NewMunicipalityElectionMaximumDelayYears, article10AppointmentDecisionPublicationDeadlineDays, article10FallbackSubjectAppointmentLatestDays, article10FallbackLocalAppointmentLatestDays, article10CommissionDecisionPublicationDeadlineDays, article10TemporaryCommissionFormationDeadlineDays, article10TemporaryCommissionMaximumMembers) = (6, 1, 5, 80, 70, 7, 10, 15) := by decide"],"10¹":["def article10_1SubjectElectionProposalEarliestDays : Nat := 105","def article10_1SubjectElectionProposalLatestDays : Nat := 95","def article10_1LocalElectionProposalEarliestDays : Nat := 95","def article10_1LocalElectionProposalLatestDays : Nat := 85","def article10_1ReferendumProposalDeadlineDays : Nat := 5","def article10_1ConsultationDeadlineDays : Nat := 5","theorem article10_1_martial_law_proposal_windows : (article10_1SubjectElectionProposalEarliestDays, article10_1SubjectElectionProposalLatestDays, article10_1LocalElectionProposalEarliestDays, article10_1LocalElectionProposalLatestDays, article10_1ReferendumProposalDeadlineDays, article10_1ConsultationDeadlineDays) = (105, 95, 95, 85, 5, 5) := by decide"]}
HEADER = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
PART = re.compile(r"^(\d+(?:\.\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-\d+)*)\.\s+")
ITEM = re.compile(r"^(\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-\d+)*)\)\s+")
EDITORIAL = re.compile(r"^\((?:Статья|Наименование|Дополнение|В редакции)", re.I)

def classify(article, text):
    if article == "2":
        return "other"
    if re.search(r"(?:не вправе|не имеют права|не допускается|не допускаются|запрещается|не может быть)", text, re.I):
        return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должна|должен|подлежит официальному опубликованию)", text, re.I):
        return "duty"
    if re.search(r"(?:вправе|имеет право|имеют право|обладает правом|право избирать|право на участие)", text, re.I):
        return "power" if re.search(r"(?:комисси|суд|орган|должностное лицо|Центральная избирательная)", text, re.I) else "right"
    if re.search(r"(?:в течение|не позднее|не ранее|срок|дней со дня|месяц со дня|год со дня)", text, re.I):
        return "procedure"
    if re.search(r"(?:назначает|принимает решение|устанавливает|определяет|формирует|может отложить|откладывается)", text, re.I):
        return "power"
    if re.search(r"(?:является|осуществляется|проводится|применяются|считается|устанавливаются|определяются)", text, re.I):
        return "effect"
    return "other"

def article_code(article):
    return article.replace("¹", "_1")

def part_code(part):
    number = re.sub(r"([¹²³⁴⁵⁶⁷⁸⁹])", lambda match: "_" + str("¹²³⁴⁵⁶⁷⁸⁹".index(match.group(1)) + 1), part)
    return re.sub(r"[.-]", "_", number)

def declaration(article, unit):
    suffix = "Chapeau" if unit["node_type"] == "chapeau" else "Body" if unit["node_type"] == "article_body" else ("Item" if article == "2" else "P") + part_code(unit["part"])
    return "article" + article_code(article) + "Norm" + suffix

def read_source(root):
    raw = (root / SOURCE).read_bytes()
    manifest = json.loads((root / MANIFEST).read_text(encoding="utf-8"))
    digest = hashlib.sha256(raw).hexdigest()
    if digest != manifest["source_sha256"] or len(raw) != manifest["source_byte_length"]:
        raise ValueError("MHT bytes do not match the committed source manifest")
    message = BytesParser(policy=policy.default).parsebytes(raw)
    html_parts = [p for p in message.walk() if p.get_content_type() == "text/html"]
    if len(html_parts) != 1:
        raise ValueError(f"expected exactly one HTML part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None:
        raise ValueError("HTML payload cannot be decoded")
    if len(html_bytes) != manifest["html_payload_byte_length"] or hashlib.sha256(html_bytes).hexdigest() != manifest["html_payload_sha256"]:
        raise ValueError("embedded HTML bytes do not match the committed source manifest")
    parser = BlockTextParser()
    parser.feed(html_bytes.decode(part.get_content_charset() or "windows-1251", errors="strict"))
    parser.close()
    return manifest, parser.blocks

def extract_articles(blocks):
    headings = [(i, m.group(1), m.group(2).strip())
                for i, block in enumerate(blocks) if (m := HEADER.match(block["text"]))]
    found = {}
    for index, (start, article, title) in enumerate(headings):
        if article not in ARTICLES:
            continue
        end = headings[index + 1][0] if index + 1 < len(headings) else len(blocks)
        segment = [b["text"] for b in blocks[start + 1:end]]
        notes, units = [], []
        if article == "2":
            for value in segment:
                if EDITORIAL.match(value):
                    notes.append(value)
                    continue
                item = ITEM.match(value)
                if item:
                    number = item.group(1)
                    status = "repealed" if re.match(r"^\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*\)\s+\((?:Подпункт|Пункт)\s+утратил(?:а|о)?\s+силу", value, re.I) else "active"
                    units.append({"provision_id": f"article-2/item-{number}", "part": number, "node_type": "list_item",
                                  "status": status, "rule_kind": "other", "actor": ACTORS[article], "what": value})
                elif units:
                    units[-1]["what"] += "\n" + value
                else:
                    units.append({"provision_id": "article-2/chapeau", "part": None, "node_type": "chapeau",
                                  "status": "active", "rule_kind": "effect", "actor": ACTORS[article], "what": value})
        else:
            has_parts = any(PART.match(value) for value in segment if not EDITORIAL.match(value))
            if has_parts:
                for value in segment:
                    if EDITORIAL.match(value):
                        notes.append(value)
                        continue
                    part = PART.match(value)
                    if part:
                        number = part.group(1)
                        units.append({"provision_id": f"article-{article}/paragraph-{number}", "part": number,
                                      "node_type": "paragraph", "status": "active", "rule_kind": classify(article, value),
                                      "actor": ACTORS[article], "what": value})
                    elif units:
                        units[-1]["what"] += "\n" + value
                    else:
                        units.append({"provision_id": f"article-{article}/chapeau", "part": None,
                                      "node_type": "chapeau", "status": "active", "rule_kind": "effect",
                                      "actor": ACTORS[article], "what": value})
            else:
                notes = [value for value in segment if EDITORIAL.match(value)]
                body = [value for value in segment if not EDITORIAL.match(value)]
                if body:
                    units.append({"provision_id": f"article-{article}/body", "part": None, "node_type": "article_body",
                                  "status": "active", "rule_kind": classify(article, "\n".join(body)),
                                  "actor": ACTORS[article], "what": "\n".join(body)})
        for unit in units:
            unit["quote"] = unit["what"][:125]
            unit["technical_id"] = False
        found[article] = {"title": title, "units": units, "editorial_notes": notes}
    if set(found) != set(ARTICLES):
        raise ValueError(f"article extraction mismatch: {sorted(found)}")
    return found

def article_metadata(root):
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-67-2002", "articles-1-10_1"):
        raise ValueError("metadata version mismatch")
    manifest, blocks = read_source(root)
    source = data["source"]
    if (source.get("sha256"), source.get("byte_length"), source.get("html_payload_sha256")) != (manifest["source_sha256"], manifest["source_byte_length"], manifest["html_payload_sha256"]):
        raise ValueError("metadata source fingerprint mismatch")
    parsed = extract_articles(blocks)
    totals = Counter()
    for article in ARTICLES:
        actual, given = parsed[article], data["articles"].get(article, [])
        if len(actual["units"]) != EXPECTED[article] or len(given) != EXPECTED[article]:
            raise ValueError(f"Article {article}: provision count mismatch")
        if data["article_titles"].get(article) != actual["title"]:
            raise ValueError(f"Article {article}: title differs from source")
        if data["article_editorial_notes"].get(article, []) != actual["editorial_notes"]:
            raise ValueError(f"Article {article}: editorial notes differ from source")
        for a, b in zip(given, actual["units"], strict=True):
            for field in ("provision_id", "part", "node_type", "status", "rule_kind", "actor", "what", "quote", "technical_id"):
                if a.get(field) != b[field]:
                    raise ValueError(f"{a.get('provision_id')}: {field} differs from source/parser")
            if b["status"] not in ("active", "repealed") or b["rule_kind"] not in KINDS:
                raise ValueError(f"{b['provision_id']}: invalid status or NormKind")
            totals[b["status"]] += 1
    if sum(totals.values()) != 137 or totals["active"] != 133 or totals["repealed"] != 4:
        raise ValueError(f"unexpected totals: {dict(totals)}")
    if [u["provision_id"] for u in data["articles"]["2"] if u["status"] == "repealed"] != [
        "article-2/item-29", "article-2/item-44", "article-2/item-45", "article-2/item-50"
    ]:
        raise ValueError("Article 2 repeal inventory changed")
    return data

def make_rule(article, unit, data):
    code = article_code(article)
    slug = unit["node_type"] if unit["part"] is None else ("item" if article == "2" else "p") + part_code(unit["part"])
    return {"schema_version": 1, "act_id": "fz-67-2002", "article_number": article,
        "article_title": data["article_titles"][article], "rule_id": f"fz-67-2002-art{code}-{slug}",
        "provision_id": unit["provision_id"], "rule_family": FAMILY[article], "rule_kind": unit["rule_kind"],
        "provision_status": unit["status"], "status": "provisional_formalization", "source": data["source"],
        "current_text_cross_check": data["current_text_cross_checks"][article], "quote": unit["quote"],
        "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": "RFElectionLaw.Articles1_10_1", "declarations": [declaration(article, unit)] if unit["status"] == "active" else []},
        "limitations": data["limits"]}

def flatten(rule):
    return {"rule_id": rule["rule_id"], "act_id": rule["act_id"], "article_number": rule["article_number"],
        "article_title": rule["article_title"], "provision_id": rule["provision_id"], "rule_family": rule["rule_family"],
        "rule_kind": rule["rule_kind"], "provision_status": rule["provision_status"], "status": rule["status"],
        "source_sha256": rule["source"]["sha256"], "source_path": rule["source"]["source_path"],
        "source_transport_security": rule["source"]["transport_security"], "source_server_authenticated_by_tls": rule["source"]["server_authenticated_by_tls"],
        "edition_date_reported": rule["source"]["edition_date_reported"], "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"], "lean_declarations": ";".join(rule["lean"]["declarations"])}

def render_lean(data):
    lines = ["import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw", "open RFElectionLaw.LegalNorm", "",
        "/-! Provisional text-based formalization of Federal Law No. 67-FZ, Articles 1–10¹.",
        f"Source file: {data['source']['source_path']}.",
        f"Source MHTML SHA-256: {data['source']['sha256']}.",
        f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
        f"Edition reported in supplied export: {data['source']['edition_date_reported']}.",
        "The MHTML was supplied by the user and reportedly retrieved over HTTP; the portal server was not authenticated by TLS.",
        "SHA-256 proves identity with the archived supplied bytes, not official server origin.",
        "Full provision text is retained in Norm.what; quote is a 125-character prefix.",
        "Actor hints and NormKind classifications are provisional; external facts are not inferred.",
        "Article 2 has a chapeau and 69 definition items; four are repealed.",
        "Superscripted statutory numbers are preserved; nested lists remain inside their parent provisions.", "-/", ""]
    for article in ARTICLES:
        code = article_code(article)
        for unit in data["articles"][article]:
            if unit["status"] != "active":
                continue
            lines += [f"def {declaration(article, unit)} : Norm := {{", f"  kind := .{unit['rule_kind']},",
                "  who := " + json.dumps(unit["actor"], ensure_ascii=False) + ",",
                "  what := " + json.dumps(unit["what"], ensure_ascii=False) + ",",
                "  quote := " + json.dumps(unit["quote"], ensure_ascii=False), "}", ""]
        lines += PROOFS.get(article, [])
        if PROOFS.get(article):
            lines.append("")
        lines += [f"def article{code}Coverage : ArticleCoverage := {{",
            f"  articleNumber := {10 if article == '10¹' else int(article)},",
            "  expectedProvisionIds := [" + ", ".join(json.dumps(u["provision_id"], ensure_ascii=False) for u in data["articles"][article]) + "],",
            "  provisions := ["]
        for index, unit in enumerate(data["articles"][article]):
            norm_list = f"[{declaration(article, unit)}]" if unit["status"] == "active" else "[]"
            comma = "," if index < len(data["articles"][article]) - 1 else ""
            lines.append(f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .{unit['status']}, rules := {norm_list} }}{comma}")
        lines += ["  ]", "}", "", f"theorem article{code}Coverage_complete : article{code}Coverage.complete = true := by decide", "",
            f"theorem article{code}Coverage_valid : article{code}Coverage.valid = true := by decide", ""]
    return "\n".join(lines + ["end RFElectionLaw", ""])

def export(root):
    data = article_metadata(root)
    rules = [make_rule(article, unit, data) for article in ARTICLES for unit in data["articles"][article]]
    per_article = {}
    for article in ARTICLES:
        units = data["articles"][article]
        counts = Counter(unit["status"] for unit in units)
        kinds = Counter(unit["rule_kind"] for unit in units if unit["status"] == "active")
        per_article[article] = {"structural_provision_count": len(units), "active_provision_count": counts["active"],
            "repealed_provision_count": counts["repealed"], "rule_count": counts["active"],
            "rule_kind_counts": dict(sorted(kinds.items()))}
    (root / "RFElectionLaw" / "Articles1_10_1.lean").write_text(render_lean(data), encoding="utf-8")
    (root / "results/articles1-10_1-rules.jsonl").write_text(
        "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules), encoding="utf-8")
    with (root / "results/articles1-10_1-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)
    summary = {"schema_version": 1, "dataset": "rules", "act_id": "fz-67-2002",
        "scope": "Federal Law No. 67-FZ, Articles 1–10¹", "article_count": len(ARTICLES),
        "structural_provision_count": 137, "active_provision_count": 133, "repealed_provision_count": 4,
        "rule_count": 133, "provisional_rule_count": 133, "articles": per_article, "source": data["source"],
        "current_text_cross_checks": data["current_text_cross_checks"],
        "latest_consolidation_context": data["latest_consolidation_context"],
        "interpretive_notes": data["interpretive_notes"], "limits": data["limits"],
        "official_raw_response_archived": False,
        "coverage_effect": "none; data/coverage.json remains locator_recorded because supplied MHT was retrieved over HTTP without TLS server authentication"}
    (root / "results/articles1-10_1-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return summary

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    summary = export(args.root)
    print(json.dumps({key: summary[key] for key in ("article_count", "structural_provision_count", "active_provision_count", "repealed_provision_count")}, ensure_ascii=False))

if __name__ == "__main__":
    main()
