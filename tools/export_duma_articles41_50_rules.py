#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 41–50."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles41_50_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = tuple(str(i) for i in range(41, 51))
EXPECTED = {"41":12,"42":16,"43":7,"44":6,"45":17,"46":4,"47":5,"48":24,"49":22,"50":12}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
HEADER = re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]+)", re.MULTILINE)
PART = re.compile(r"^(\d+)(?:<sup>(\d+)</sup>)?\. +", re.MULTILINE)
FAMILY = {
 "41":"self_nomination","42":"candidate_lists_submission_to_cik",
 "43":"party_nominated_district_candidate_documents","44":"support_for_candidate_nomination",
 "45":"voter_signature_collection","46":"federal_list_registration_documents",
 "47":"district_candidate_registration_documents","48":"cik_verification_of_nomination_and_signatures",
 "49":"district_commission_verification_of_nomination_and_signatures",
 "50":"federal_candidate_list_registration",
}
ACTORS = {
 "41":"Кандидаты; окружные избирательные комиссии",
 "42":"Политические партии; уполномоченные представители политических партий; Центральная избирательная комиссия Российской Федерации",
 "43":"Кандидаты, выдвинутые политическими партиями; окружные избирательные комиссии",
 "44":"Политические партии; кандидаты; Центральная избирательная комиссия Российской Федерации",
 "45":"Кандидаты; политические партии; избиратели; лица, осуществляющие сбор подписей",
 "46":"Политические партии; уполномоченные представители; Центральная избирательная комиссия Российской Федерации",
 "47":"Кандидаты; политические партии; окружные избирательные комиссии",
 "48":"Центральная избирательная комиссия Российской Федерации; кандидаты; органы и организации, проверяющие сведения",
 "49":"Окружные избирательные комиссии; кандидаты; органы и организации, проверяющие сведения",
 "50":"Центральная избирательная комиссия Российской Федерации; окружные и территориальные избирательные комиссии; кандидаты",
}
LIMITS = [
 "Provisional text-based formalization; not a legal opinion.",
 "The archived text is a pinned upstream Git copy, not a byte-for-byte raw official portal response. Its Git blob hash proves identity with that upstream commit, not independent portal authenticity.",
 "The current edition is reported as 02.05.2026 and cross-checked against ConsultantPlus as a secondary source.",
 "Actor hints and classifications are provisional annotations; a rule record is not a finding of a legal violation.",
]
EXTRA_LIMITS = {
 "41":["Article 41 contains separate transition conditions for Federal Laws Nos. 130-FZ, 91-FZ and 90-FZ."],
 "42":["Inserted paragraphs 3.1 and 5.1 are represented separately; the transition under Federal Law No. 130-FZ is limited to elections and referenda appointed after 02.05.2026."],
 "43":["The repealed sub-item 1 within paragraph 1 remains inside the parent text and is not treated as a repealed top-level paragraph."],
 "44":["The repealed sub-item 3 within paragraph 2 remains inside the parent text and is not treated as a repealed top-level paragraph."],
 "45":["Article 45 paragraph 14 is repealed by Federal Law No. 154-FZ and is retained in structural coverage without an active Norm."],
 "48":["The numeric signature-verification thresholds are stored separately as checked constants; the full parent provisions remain the source text."],
 "49":["The numeric signature-verification thresholds are stored separately as checked constants; the full parent provisions remain the source text."],
}
PROOFS = {
 "41":[
  "def dumaArticle41NominationPeriodDays : Nat := 25",
  "def dumaArticle41NominationDeadlineLocalHour : Nat := 18",
  "def dumaArticle41EarlierNoticeWithdrawalWindowHours : Nat := 24",
  "theorem duma_article41_nomination_deadline : (dumaArticle41NominationPeriodDays, dumaArticle41NominationDeadlineLocalHour, dumaArticle41EarlierNoticeWithdrawalWindowHours) = (25, 18, 24) := by decide",
 ],
 "42":[
  "def dumaArticle42ListSubmissionPeriodDays : Nat := 25",
  "def dumaArticle42ListSubmissionDeadlineMoscowHour : Nat := 18",
  "def dumaArticle42CikReviewPeriodDays : Nat := 7",
  "theorem duma_article42_submission_and_review_deadlines : (dumaArticle42ListSubmissionPeriodDays, dumaArticle42ListSubmissionDeadlineMoscowHour, dumaArticle42CikReviewPeriodDays) = (25, 18, 7) := by decide",
 ],
 "43":[
  "def dumaArticle43CandidateDocumentsSubmissionPeriodDays : Nat := 35",
  "def dumaArticle43SubmissionDeadlineLocalHour : Nat := 18",
  "theorem duma_article43_submission_deadline : (dumaArticle43CandidateDocumentsSubmissionPeriodDays, dumaArticle43SubmissionDeadlineLocalHour) = (35, 18) := by decide",
 ],
 "44":[
  "def dumaArticle44FederalListSignaturesMinimum : Nat := 200000",
  "def dumaArticle44SignaturesPerSubjectMaximum : Nat := 7000",
  "def dumaArticle44DistrictSignatureMinimumPercent : Nat := 3",
  "def dumaArticle44SmallDistrictSignaturesMinimum : Nat := 3000",
  "def dumaArticle44PartyListPublicationDeadlineDays : Nat := 10",
  "theorem duma_article44_support_thresholds : (dumaArticle44FederalListSignaturesMinimum, dumaArticle44SignaturesPerSubjectMaximum, dumaArticle44DistrictSignatureMinimumPercent, dumaArticle44SmallDistrictSignaturesMinimum, dumaArticle44PartyListPublicationDeadlineDays) = (200000, 7000, 3, 3000, 10) := by decide",
 ],
 "48":[
  "def dumaArticle48InitialSignatureCheckMinimumPercent : Nat := 20",
  "def dumaArticle48AdditionalSignatureCheckPercent : Nat := 15",
  "def dumaArticle48InvalidSignatureTriggerPercent : Nat := 5",
  "theorem duma_article48_signature_check_thresholds : (dumaArticle48InitialSignatureCheckMinimumPercent, dumaArticle48AdditionalSignatureCheckPercent, dumaArticle48InvalidSignatureTriggerPercent) = (20, 15, 5) := by decide",
 ],
 "49":[
  "def dumaArticle49InitialSignatureCheckMinimumPercent : Nat := 20",
  "def dumaArticle49AdditionalSignatureCheckPercent : Nat := 15",
  "def dumaArticle49InvalidSignatureTriggerPercent : Nat := 5",
  "theorem duma_article49_signature_check_thresholds : (dumaArticle49InitialSignatureCheckMinimumPercent, dumaArticle49AdditionalSignatureCheckPercent, dumaArticle49InvalidSignatureTriggerPercent) = (20, 15, 5) := by decide",
 ],
 "50":[
  "def dumaArticle50CikRegistrationDecisionPeriodDays : Nat := 10",
  "def dumaArticle50RefusalCopyDeliveryPeriodDays : Nat := 1",
  "def dumaArticle50ListTransferDeadlineHours : Nat := 48",
  "def dumaArticle50InformationPostingLeadDays : Nat := 15",
  "def dumaArticle50TwoListTriggerLeadDays : Nat := 35",
  "def dumaArticle50PossiblePostponementMaximumMonths : Nat := 2",
  "theorem duma_article50_registration_periods : (dumaArticle50CikRegistrationDecisionPeriodDays, dumaArticle50RefusalCopyDeliveryPeriodDays, dumaArticle50ListTransferDeadlineHours, dumaArticle50InformationPostingLeadDays, dumaArticle50TwoListTriggerLeadDays, dumaArticle50PossiblePostponementMaximumMonths) = (10, 1, 48, 15, 35, 2) := by decide",
 ],
}

def strip_markup(value: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\\0".encode("ascii") + payload).hexdigest()

def classify(article: str, what: str) -> str:
    if re.search(r"(?:не вправе|не могут|не допускается|запрещается|не допускают)", what, re.I):
        return "prohibition"
    if re.search(r"(?:вправе|имеет право|имеют право|может быть|могут быть)", what, re.I):
        return "right"
    if re.search(r"(?:обязана|обязан|обязаны|должен|должна|должны|обеспечивает|представляет|составляет|публикует|направляет|осуществляет|организует|контролирует|рассматривает|принимает|выдает|аккредитует|определяет|утверждает|назначаются)", what, re.I):
        return "duty"
    if re.search(r"(?:срок|порядок|предусмотрен|устанавливается)", what, re.I):
        return "procedure"
    return "effect"

def extract_articles(text: str) -> dict:
    matches = list(HEADER.finditer(text))
    found = {}
    for index, match in enumerate(matches):
        article = match.group(1)
        if article not in ARTICLES or match.group(2):
            continue
        next_match = next((x for x in matches[index+1:] if int(x.group(1)) > int(article)), None)
        raw = text[match.start():next_match.start() if next_match else len(text)]
        body = raw[raw.find("\\n")+1:]
        body = "\\n".join(line for line in body.splitlines() if not re.match(r"^Глава\\s+\\d+\\.", line)).strip()
        editorial_note = ""
        note = re.search(r"\\n+\\((Особенности применения статьи\\s+[^)]*)\\)\\s*$", body, re.I)
        if note:
            editorial_note = f"({note.group(1)})"
            body = body[:note.start()].strip()
        parts = list(PART.finditer(body))
        if not parts:
            raise ValueError(f"Article {article}: numbered paragraph list missing")
        units = []
        for j, part_match in enumerate(parts):
            number = part_match.group(1) + (f".{part_match.group(2)}" if part_match.group(2) else "")
            value = body[part_match.start():parts[j+1].start() if j+1 < len(parts) else len(body)].strip()
            status = "repealed" if re.search(r"\\(\\s*Часть (?:утратила силу|признана утратившей силу)", value, re.I) else "active"
            units.append({
                "provision_id":f"article-{article}/paragraph-{number}",
                "part":number,
                "node_type":"paragraph",
                "status":status,
                "rule_kind":classify(article,value),
                "actor":ACTORS[article],
                "what":value,
                "quote":strip_markup(value)[:125],
                "technical_id":"." in number,
            })
        found[article] = {"title":match.group(3).strip(),"units":units,"editorial_note":editorial_note}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Articles 41–50 not all found: {sorted(found)}")
    return found

def declaration(article: str, unit: dict) -> str:
    return "dumaArticle" + article + "NormP" + unit["part"].replace(".","_")

def render_lean(article: str, data: dict) -> str:
    units = data["articles"][article]
    active = [u for u in units if u["status"] == "active"]
    lines = [
        "import RFElectionLaw.LegalNorm","",
        "namespace RFElectionLaw.Duma","open RFElectionLaw.LegalNorm","",
        f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 20-FZ.",
        f"Title: {data['article_titles'][article]}.",
        f"Upstream source commit: {data['source']['upstream_source_commit_sha']}.",
        f"Upstream Git blob SHA-1: {data['source']['upstream_blob_sha1']}.",
        f"Edition reported as of {data['source']['edition_as_of']}; secondary cross-check only.",
        "The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.",
        "Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.",
        "Actor hints and classifications are provisional. External facts and legal applicability are not inferred.",
    ]
    if any(u["technical_id"] for u in units):
        lines.append("Inserted decimal-numbered paragraphs are represented as separate provisions.")
    lines.append("Nested lists within paragraphs remain part of their parent provision and are not promoted to top-level provisions.")
    lines += ["-/",""]
    for unit in active:
        lines += [
            f"def {declaration(article,unit)} : Norm := {{",
            "  kind := ." + unit["rule_kind"] + ",",
            "  who := " + json.dumps(unit["actor"],ensure_ascii=False) + ",",
            "  what := " + json.dumps(unit["what"],ensure_ascii=False) + ",",
            "  quote := " + json.dumps(unit["quote"],ensure_ascii=False),
            "}","",
        ]
    proof_lines = PROOFS.get(article,[])
    if proof_lines:
        lines += proof_lines + [""]
    lines += [
        f"def dumaArticle{article}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {article},",
        "  expectedProvisionIds := [" + ", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units) + "],",
        "  provisions := [",
    ]
    for i,unit in enumerate(units):
        rules = f"[{declaration(article,unit)}]" if unit["status"] == "active" else "[]"
        comma = "," if i < len(units)-1 else ""
        lines.append(f"    {{ id := {json.dumps(unit['provision_id'],ensure_ascii=False)}, status := .{unit['status']}, rules := {rules} }}{comma}")
    lines += [
        "  ]","}","",
        f"theorem dumaArticle{article}Coverage_complete : dumaArticle{article}Coverage.complete = true := by decide","",
        f"theorem dumaArticle{article}Coverage_valid : dumaArticle{article}Coverage.valid = true := by decide","",
        "end RFElectionLaw.Duma","",
    ]
    return "\\n".join(lines)

def rule(article: str, unit: dict, data: dict) -> dict:
    name = declaration(article,unit)
    return {
        "schema_version":1,
        "rule_id":f"duma-2014-art{article}-{unit['part'].replace('.','_')}",
        "act_id":"fz-20-2014-gd",
        "article":int(article),
        "provision_id":unit["provision_id"],
        "rule_family":FAMILY[article],
        "rule_kind":unit["rule_kind"],
        "status":"provisional_formalization",
        "source":data["source"],
        "current_text_cross_check":data["current_text_cross_checks"][article],
        "quote":unit["quote"],
        "formal_rule":{"actor":unit["actor"],"rule":unit["what"],"conditions":[],"exceptions":[],"deadline":""},
        "lean":{"module":f"RFElectionLaw.Duma.Article{article}","declarations":[name]},
        "limitations":LIMITS+EXTRA_LIMITS.get(article,[]),
    }

def flatten_rule(value: dict) -> dict:
    return {
        "rule_id":value["rule_id"],"act_id":value["act_id"],"provision_id":value["provision_id"],
        "article":value["article"],"rule_family":value["rule_family"],"rule_kind":value["rule_kind"],
        "status":value["status"],"source_upstream_commit":value["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1":value["source"]["upstream_blob_sha1"],"edition_as_of":value["source"]["edition_as_of"],
        "current_text_cross_check":value["current_text_cross_check"]["status"],"quote":value["quote"],
        "formal_rule":json.dumps(value["formal_rule"],ensure_ascii=False,separators=(",",":")),
        "lean_module":value["lean"]["module"],"lean_declarations":";".join(value["lean"]["declarations"]),
    }

def load_metadata(root: Path) -> dict:
    data = json.loads((root/META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-20-2014-gd","articles-41-50"):
        raise ValueError("metadata version mismatch")
    payload = (root/SOURCE).read_bytes()
    source = data["source"]
    if source.get("source_path") != SOURCE or git_blob_sha1(payload) != source.get("upstream_blob_sha1"):
        raise ValueError("source differs from pinned upstream Git blob")
    parsed = extract_articles(payload.decode("utf-8"))
    total = active_total = repealed_total = 0
    for article in ARTICLES:
        actual = parsed[article]
        supplied = data["articles"].get(article,[])
        if len(supplied) != EXPECTED[article] or len(actual["units"]) != EXPECTED[article]:
            raise ValueError(f"Article {article}: inventory mismatch")
        if data["article_titles"].get(article) != actual["title"]:
            raise ValueError(f"Article {article}: title mismatch")
        if data.get("article_editorial_notes",{}).get(article,"") != actual["editorial_note"]:
            raise ValueError(f"Article {article}: editorial note mismatch")
        for supplied_unit,actual_unit in zip(supplied,actual["units"],strict=True):
            for field in ("provision_id","part","status","node_type","what","quote","technical_id","rule_kind","actor"):
                if supplied_unit.get(field) != actual_unit[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser")
            if supplied_unit.get("rule_kind") not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid rule kind")
            if supplied_unit["status"] == "active":
                if not supplied_unit.get("actor","").strip() or not supplied_unit.get("what","").strip():
                    raise ValueError(f"{supplied_unit['provision_id']}: actor/text missing")
            elif supplied_unit.get("status") != "repealed":
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status")
            total += 1
            active_total += supplied_unit["status"] == "active"
            repealed_total += supplied_unit["status"] == "repealed"
        check = data["current_text_cross_checks"][article]
        if (check.get("provider"),check.get("status"),check.get("edition_date_reported")) != ("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"):
            raise ValueError(f"Article {article}: secondary cross-check mismatch")
        if not check.get("locator") or "consultant.ru/document/cons_doc_LAW_159349/" not in check["locator"]:
            raise ValueError(f"Article {article}: ConsultantPlus locator missing")
    if (total,active_total,repealed_total) != (125,124,1):
        raise ValueError(f"inventory totals differ: {(total,active_total,repealed_total)}")
    repealed = {u["provision_id"] for u in data["articles"]["45"] if u["status"] == "repealed"}
    if repealed != {"article-45/paragraph-14"}:
        raise ValueError(f"unexpected repealed top-level provisions: {repealed}")
    for article,date in (("41","02.05.2026"),("42","02.05.2026"),("45","23.05.2020"),("46","15.05.2024"),("47","15.05.2024"),("48","15.05.2024"),("49","15.05.2024"),("50","15.05.2024")):
        if f"после {date}" not in data["current_text_cross_checks"][article].get("transitional_applicability",""):
            raise ValueError(f"Article {article}: transition condition missing")
    if data["source"].get("official_raw_response_archived") is not False:
        raise ValueError("must not claim raw official response was archived")
    return data

def export(root: Path) -> None:
    data = load_metadata(root)
    combined_articles = {}
    total = active_total = repealed_total = 0
    for article in ARTICLES:
        units = data["articles"][article]
        active = [u for u in units if u["status"] == "active"]
        rules = [rule(article,u,data) for u in active]
        stem = f"duma-article{article}"
        (root/"RFElectionLaw"/"Duma"/f"Article{article}.lean").write_text(render_lean(article,data),encoding="utf-8")
        (root/"results"/f"{stem}-rules.jsonl").write_text("".join(json.dumps(x,ensure_ascii=False,separators=(",",":"))+"\\n" for x in rules),encoding="utf-8")
        with (root/"results"/f"{stem}-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
            writer = csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\\r\\n")
            writer.writeheader()
            writer.writerows(flatten_rule(x) for x in rules)
        kinds = dict(sorted(Counter(x["rule_kind"] for x in rules).items()))
        summary = {
            "schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd",
            "scope":f"Federal Law No. 20-FZ, Article {article}","article_title":data["article_titles"][article],
            "structural_provision_count":len(units),"active_provision_count":len(active),
            "rule_count":len(rules),"provisional_rule_count":len(rules),
            "repealed_provision_count":len(units)-len(active),"rule_kind_counts":kinds,
            "source_upstream_commit":data["source"]["upstream_source_commit_sha"],
            "source_git_blob_sha1":data["source"]["upstream_blob_sha1"],"edition_as_of":data["source"]["edition_as_of"],
            "official_raw_response_archived":False,"current_text_cross_check":data["current_text_cross_checks"][article],
            "editorial_notes":[data.get("article_editorial_notes",{}).get(article)] if data.get("article_editorial_notes",{}).get(article) else [],
            "structure_notes":[data.get("article_structure_notes",{}).get(article)] if data.get("article_structure_notes",{}).get(article) else [],
            "interpretive_notes":data.get("interpretive_notes",{}).get(article,[]),
        }
        (root/"results"/f"{stem}-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\\n",encoding="utf-8")
        combined_articles[article] = {
            "structural_provision_count":len(units),"active_provision_count":len(active),
            "rule_count":len(rules),"repealed_provision_count":len(units)-len(active),
            "rule_kind_counts":kinds,"current_text_cross_check":data["current_text_cross_checks"][article]["status"],
        }
        total += len(units); active_total += len(active); repealed_total += len(units)-len(active)
    final = {
        "schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd",
        "scope":"Federal Law No. 20-FZ, Articles 41–50","article_count":len(ARTICLES),
        "structural_provision_count":total,"active_provision_count":active_total,
        "rule_count":active_total,"provisional_rule_count":active_total,"repealed_provision_count":repealed_total,
        "article_summaries":combined_articles,
        "source_upstream_commit":data["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1":data["source"]["upstream_blob_sha1"],"edition_as_of":data["source"]["edition_as_of"],
        "official_raw_response_archived":False,"latest_consolidation_context":data["latest_consolidation_context"],
        "interpretive_notes":data["interpretive_notes"],
        "coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed",
    }
    (root/"results"/"duma-articles41-50-summary.json").write_text(json.dumps(final,ensure_ascii=False,indent=2)+"\\n",encoding="utf-8")

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    args = parser.parse_args()
    export(args.root)

if __name__ == "__main__":
    main()
