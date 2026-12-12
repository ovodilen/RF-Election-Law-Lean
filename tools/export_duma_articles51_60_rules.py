#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 51–60."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles51_60_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = tuple(str(i) for i in range(51, 61))
EXPECTED = {"51":15,"52":3,"53":6,"54":4,"55":8,"56":9,"57":1,"58":7,"59":3,"60":3}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
HEADER = re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]*)", re.MULTILINE)
PART = re.compile(r"^(\d+)(?:<sup>(\d+)</sup>)?\. +", re.MULTILINE)
FAMILY = {
 "51":"single_member_candidate_registration",
 "52":"candidate_equality",
 "53":"restrictions_on_use_of_official_position",
 "54":"candidate_activity_guarantees",
 "55":"party_and_candidate_trustees",
 "56":"candidate_withdrawal_and_party_list_recall",
 "57":"election_information_support_framework",
 "58":"voter_information",
 "59":"election_commissions_information_support",
 "60":"opinion_poll_publication",
}
ACTORS = {
 "51":"Окружные избирательные комиссии; кандидаты; Центральная избирательная комиссия Российской Федерации",
 "52":"Кандидаты; уполномоченные представители; доверенные лица политических партий",
 "53":"Кандидаты; государственные и муниципальные должностные лица; органы власти; организации, осуществляющие выпуск средств массовой информации",
 "54":"Зарегистрированные кандидаты; работодатели; руководители государственных органов; командиры воинских частей; администрации образовательных организаций; органы расследования и прокуратура",
 "55":"Политические партии; кандидаты; доверенные лица; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; работодатели",
 "56":"Кандидаты; политические партии; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии",
 "57":"Участники выборов; избиратели; органы и организации, обеспечивающие информирование и предвыборную агитацию",
 "58":"Органы государственной власти; органы местного самоуправления; избирательные комиссии; организации средств массовой информации; редакции сетевых изданий; юридические и физические лица",
 "59":"Избирательные комиссии; общероссийские и региональные государственные организации телерадиовещания; избиратели",
 "60":"Редакции средств массовой информации; граждане и организации, публикующие результаты опросов общественного мнения",
}
PROOFS = {
 "51":[
  "def dumaArticle51RegistrationDecisionDeadlineDays : Nat := 10",
  "def dumaArticle51MediaTransferDeadlineHours : Nat := 48",
  "def dumaArticle51CandidateInformationPostingLeadDays : Nat := 15",
  "def dumaArticle51InsufficientCandidatesTriggerDays : Nat := 35",
  "def dumaArticle51MaximumPostponementMonths : Nat := 2",
  "def dumaArticle51ConvictionNoticeDeadlineLocalHour : Nat := 18",
  "theorem duma_article51_registration_deadlines : (dumaArticle51RegistrationDecisionDeadlineDays, dumaArticle51MediaTransferDeadlineHours, dumaArticle51CandidateInformationPostingLeadDays, dumaArticle51InsufficientCandidatesTriggerDays, dumaArticle51MaximumPostponementMonths, dumaArticle51ConvictionNoticeDeadlineLocalHour) = (10, 48, 15, 35, 2, 18) := by decide",
 ],
 "55":[
  "def dumaArticle55PartyTrusteeMaximum : Nat := 1000",
  "def dumaArticle55CandidateTrusteeMaximum : Nat := 20",
  "def dumaArticle55TrusteeRegistrationPeriodDays : Nat := 5",
  "def dumaArticle55TrusteeStatusNotificationPeriodDays : Nat := 3",
  "theorem duma_article55_trustee_limits : (dumaArticle55PartyTrusteeMaximum, dumaArticle55CandidateTrusteeMaximum, dumaArticle55TrusteeRegistrationPeriodDays, dumaArticle55TrusteeStatusNotificationPeriodDays) = (1000, 20, 5, 3) := by decide",
 ],
 "56":[
  "def dumaArticle56FederalListCandidateWithdrawalLeadDays : Nat := 15",
  "def dumaArticle56DistrictCandidateWithdrawalLeadDays : Nat := 5",
  "def dumaArticle56EmergencyWithdrawalLeadDays : Nat := 1",
  "def dumaArticle56CommissionRemovalPeriodDays : Nat := 3",
  "def dumaArticle56PostponementMaximumMonths : Nat := 3",
  "def dumaArticle56ForcedFederalListWithdrawalThresholdPercent : Nat := 25",
  "theorem duma_article56_withdrawal_thresholds : (dumaArticle56FederalListCandidateWithdrawalLeadDays, dumaArticle56DistrictCandidateWithdrawalLeadDays, dumaArticle56EmergencyWithdrawalLeadDays, dumaArticle56CommissionRemovalPeriodDays, dumaArticle56PostponementMaximumMonths, dumaArticle56ForcedFederalListWithdrawalThresholdPercent) = (15, 5, 1, 3, 3, 25) := by decide",
 ],
 "58":[
  "def dumaArticle58MediaWorkerProtectionYears : Nat := 1",
  "theorem duma_article58_media_worker_protection : dumaArticle58MediaWorkerProtectionYears = 1 := by decide",
 ],
 "59":[
  "def dumaArticle59NationalBroadcasterFreeTimeMinutesWeekly : Nat := 15",
  "def dumaArticle59RegionalBroadcasterFreeTimeMinutesWeekly : Nat := 10",
  "theorem duma_article59_free_airtime : (dumaArticle59NationalBroadcasterFreeTimeMinutesWeekly, dumaArticle59RegionalBroadcasterFreeTimeMinutesWeekly) = (15, 10) := by decide",
 ],
 "60":[
  "def dumaArticle60OpinionPollPublicationProhibitionLeadDays : Nat := 5",
  "theorem duma_article60_opinion_poll_prohibition_period : dumaArticle60OpinionPollPublicationProhibitionLeadDays = 5 := by decide",
 ],
}
def strip_markup(value: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def classify(what: str) -> str:
    if re.search(r"(?:не вправе|не могут|не может|не допускается|запрещается|запрещено)", what, re.I):
        return "prohibition"
    if re.search(r"(?:вправе|имеет право|имеют право|может быть|могут быть|свободны)", what, re.I):
        return "right"
    if re.search(r"(?:обязана|обязан|обязаны|должен|должна|должны|представляет|представляют|осуществляет|осуществляют|принимает|принимают|регистрирует|регистрируются|выдает|выдают|публикует|направляет|освобождает|предоставляет|обеспечивает|включает в себя)", what, re.I):
        return "duty"
    if re.search(r"(?:срок|порядок|в течение|не позднее|до дня|после дня)", what, re.I):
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
        body = raw[raw.find("\n")+1:]
        body = "\n".join(line for line in body.splitlines() if not re.match(r"^Глава\s+\d+\.", line)).strip()
        editorial_note = ""
        note = re.search(r"\n+\((Особенности применения статьи\s+[^)]*)\)\s*$", body, re.I)
        if note:
            editorial_note = f"({note.group(1)})"
            body = body[:note.start()].strip()
        parts = list(PART.finditer(body))
        units = []
        if not parts:
            units.append({
                "provision_id":f"article-{article}/body",
                "part":"body",
                "node_type":"body",
                "status":"active",
                "rule_kind":classify(body),
                "actor":ACTORS[article],
                "what":body,
                "quote":strip_markup(body)[:125],
                "technical_id":True,
            })
        else:
            for j, part_match in enumerate(parts):
                number = part_match.group(1) + (f".{part_match.group(2)}" if part_match.group(2) else "")
                value = body[part_match.start():parts[j+1].start() if j+1 < len(parts) else len(body)].strip()
                status = "repealed" if re.search(r"\(\s*Часть (?:утратила силу|признана утратившей силу)", value, re.I) else "active"
                units.append({
                    "provision_id":f"article-{article}/paragraph-{number}",
                    "part":number,
                    "node_type":"paragraph",
                    "status":status,
                    "rule_kind":classify(value),
                    "actor":ACTORS[article],
                    "what":value,
                    "quote":strip_markup(value)[:125],
                    "technical_id":"." in number,
                })
        if article == "57" and len(units) == 1 and units[0]["part"] == "body":
            units[0]["rule_kind"] = "effect"
        found[article] = {"title":match.group(3).strip(),"units":units,"editorial_note":editorial_note}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Articles 51–60 not all found: {sorted(found)}")
    return found

def declaration(article: str, unit: dict) -> str:
    return "dumaArticle" + article + "Norm" + ("Body" if unit["part"] == "body" else "P" + unit["part"].replace(".","_"))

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
        lines.append("Inserted decimal-numbered paragraphs or an unnumbered article body are represented with explicit structural IDs.")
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
    return "\n".join(lines)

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
        "limitations":data["limits"],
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
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-20-2014-gd","articles-51-60"):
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
    if (total,active_total,repealed_total) != (59,59,0):
        raise ValueError(f"inventory totals differ: {(total,active_total,repealed_total)}")
    if data["articles"]["57"] != [next(u for u in data["articles"]["57"] if u["provision_id"] == "article-57/body")]:
        raise ValueError("Article 57 must remain one unnumbered body provision")
    inserted = {u["provision_id"] for u in data["articles"]["58"] if u.get("technical_id")}
    if inserted != {"article-58/paragraph-4.1"}:
        raise ValueError(f"unexpected inserted decimal provisions: {inserted}")
    transition_expectations = {
        "51":["15.05.2024","29.05.2023","30.04.2021","23.05.2020"],
        "52":["15.05.2024"],
        "55":["15.05.2024","29.05.2023"],
        "56":["31.07.2020"],
        "58":["20.04.2021","05.12.2022"],
        "60":["15.05.2024","31.07.2020"],
    }
    for article,dates in transition_expectations.items():
        value=data["current_text_cross_checks"][article].get("transitional_applicability","")
        for date in dates:
            if date not in value:
                raise ValueError(f"Article {article}: transition date {date} missing")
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
        (root/"results"/f"{stem}-rules.jsonl").write_text("".join(json.dumps(x,ensure_ascii=False,separators=(",",":"))+"\n" for x in rules),encoding="utf-8")
        with (root/"results"/f"{stem}-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
            writer = csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n")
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
        (root/"results"/f"{stem}-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
        combined_articles[article] = {
            "structural_provision_count":len(units),"active_provision_count":len(active),
            "rule_count":len(rules),"repealed_provision_count":len(units)-len(active),
            "rule_kind_counts":kinds,"current_text_cross_check":data["current_text_cross_checks"][article]["status"],
        }
        total += len(units); active_total += len(active); repealed_total += len(units)-len(active)
    final = {
        "schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd",
        "scope":"Federal Law No. 20-FZ, Articles 51–60","article_count":len(ARTICLES),
        "structural_provision_count":total,"active_provision_count":active_total,
        "rule_count":active_total,"provisional_rule_count":active_total,"repealed_provision_count":repealed_total,
        "article_summaries":combined_articles,
        "source_upstream_commit":data["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1":data["source"]["upstream_blob_sha1"],"edition_as_of":data["source"]["edition_as_of"],
        "official_raw_response_archived":False,"latest_consolidation_context":data["latest_consolidation_context"],
        "interpretive_notes":data["interpretive_notes"],
        "coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed",
    }
    (root/"results"/"duma-articles51-60-summary.json").write_text(json.dumps(final,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    args = parser.parse_args()
    export(args.root)

if __name__ == "__main__":
    main()
