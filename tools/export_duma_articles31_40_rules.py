#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 31–40."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles31_40_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = tuple(str(i) for i in range(31, 41))
EXPECTED = {"31":14,"32":12,"33":8,"34":11,"35":4,"36":2,"37":5,"38":11,"39":11,"40":8}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
HEADER = re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]+)", re.MULTILINE)
PART = re.compile(r"^(\d+)(?:<sup>(\d+)</sup>)?\. +", re.MULTILINE)
ITEM = re.compile(r"^(\d+)\)\s+", re.MULTILINE)
FAMILY = {
 "31":"polling_station_commission_powers","32":"election_commission_openness","33":"domestic_observers",
 "34":"international_observers","35":"media_representatives","36":"political_party_participation",
 "37":"political_party_name_and_emblem","38":"party_authorized_representatives",
 "39":"federal_candidate_list_nomination","40":"single_member_district_candidate_nomination",
}
ACTORS = {
 "31":"Участковая избирательная комиссия",
 "32":"Избирательные комиссии; лица, наделённые правом присутствия; представители средств массовой информации",
 "33":"Субъекты назначения наблюдателей; наблюдатели; избирательные комиссии",
 "34":"Центральная избирательная комиссия Российской Федерации; иностранные (международные) наблюдатели",
 "35":"Представители средств массовой информации; избирательные комиссии",
 "36":"Политические партии; федеральный орган исполнительной власти, уполномоченный в сфере регистрации политических партий",
 "37":"Политические партии; Центральная избирательная комиссия Российской Федерации",
 "38":"Политические партии; уполномоченные представители политических партий и региональных отделений",
 "39":"Политические партии; съезды политических партий",
 "40":"Политические партии; съезды и уполномоченные органы политических партий",
}
LIMITS = [
 "Provisional text-based formalization; not a legal opinion.",
 "The archived text is a pinned upstream Git copy, not a byte-for-byte raw official portal response. Its Git blob hash proves identity with that upstream commit, not independent portal authenticity.",
 "The current edition is reported as 02.05.2026 and cross-checked against ConsultantPlus as a secondary source.",
 "Actor hints and classifications are provisional annotations; a rule record is not a finding of a legal violation.",
]
EXTRA_LIMITS = {
 "31":["Article 31 direct item 4 is repealed by Federal Law No. 150-FZ and is retained in structural coverage without an active Norm."],
 "32":["Article 32 contains inserted paragraphs 1.1 and 1.2; its 2023 amendment transition applies only where the election appointment date condition is met."],
 "33":["Article 33 contains inserted paragraph 3.1; observer limits apply per appointing subject, commission and voting day."],
 "35":["Nested items 1–3 of paragraph 1 remain within their parent provision record."],
 "37":["Article 37 was amended by Federal Law No. 130-FZ of 02.05.2026; the amendment's application is limited to elections and referenda appointed after 02.05.2026."],
 "39":["Article 39 in the wording of Federal Law No. 96-FZ of 20.04.2021 has a separate appointment-date transition."],
 "40":["Constitutional Court Judgment No. 11-P of 13.04.2017 recognizes a limited constitutional defect in the application of paragraph 2; it does not mark the entire paragraph as repealed."],
}
PROOFS = {
 "32":["def dumaArticle32MediaEmploymentLeadMonths : Nat := 2","theorem duma_article32_media_employment_lead_months : dumaArticle32MediaEmploymentLeadMonths = 2 := by decide"],
 "33":["def dumaArticle33ObserverListSubmissionLeadDays : Nat := 3","def dumaArticle33ObserversPerAppointingSubjectCommissionPerVotingDayMaximum : Nat := 3","theorem duma_article33_observer_constraints : dumaArticle33ObserverListSubmissionLeadDays = 3 ∧ dumaArticle33ObserversPerAppointingSubjectCommissionPerVotingDayMaximum = 3 := by decide"],
 "35":["def dumaArticle35AccreditationApplicationLeadDays : Nat := 7","theorem duma_article35_accreditation_deadline : dumaArticle35AccreditationApplicationLeadDays = 7 := by decide"],
 "36":["def dumaArticle36PartyListPublicationDeadlineDays : Nat := 3","theorem duma_article36_party_list_publication_deadline : dumaArticle36PartyListPublicationDeadlineDays = 3 := by decide"],
 "38":["def dumaArticle38PartyRepresentativesMaximum : Nat := 500","def dumaArticle38FinancialRepresentativeOrdinaryTermDays : Nat := 90","theorem duma_article38_numeric_limits : dumaArticle38PartyRepresentativesMaximum = 500 ∧ dumaArticle38FinancialRepresentativeOrdinaryTermDays = 90 := by decide"],
 "39":["def dumaArticle39NominationPeriodDays : Nat := 25","def dumaArticle39NonMemberCandidateSharePercentMaximum : Nat := 50","def dumaArticle39FederalListCandidateMinimum : Nat := 200","def dumaArticle39FederalListCandidateMaximum : Nat := 400","def dumaArticle39RegionalGroupsMinimum : Nat := 35","def dumaArticle39FederalPartCandidateMaximum : Nat := 15","theorem duma_article39_numeric_constraints : (dumaArticle39NominationPeriodDays, dumaArticle39NonMemberCandidateSharePercentMaximum, dumaArticle39FederalListCandidateMinimum, dumaArticle39FederalListCandidateMaximum, dumaArticle39RegionalGroupsMinimum, dumaArticle39FederalPartCandidateMaximum) = (25, 50, 200, 400, 35, 15) := by decide"],
 "40":["def dumaArticle40NominationPeriodDays : Nat := 25","def dumaArticle40DistrictChangeDeadlineLeadDays : Nat := 55","theorem duma_article40_numeric_deadlines : dumaArticle40NominationPeriodDays = 25 ∧ dumaArticle40DistrictChangeDeadlineLeadDays = 55 := by decide"],
}

def strip_markup(value: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def classify(article: str, what: str) -> str:
    if article == "31":
        return "power"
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
        body = raw[raw.find("\n")+1:]
        body = "\n".join(line for line in body.splitlines() if not re.match(r"^Глава\s+\d+\.", line)).strip()
        editorial_note = ""
        note = re.search(r"\n+\((Особенности применения статьи\s+[^)]*)\)\s*$", body, re.I)
        if note:
            editorial_note = f"({note.group(1)})"
            body = body[:note.start()].strip()
        units = []
        if article == "31":
            items = list(ITEM.finditer(body))
            if not items:
                raise ValueError("Article 31 direct item list missing")
            chapeau = body[:items[0].start()].strip()
            units.append({
                "provision_id":"article-31/chapeau","part":"chapeau","node_type":"chapeau",
                "status":"active","rule_kind":classify(article,chapeau),"actor":ACTORS[article],
                "what":chapeau,"quote":strip_markup(chapeau)[:125],"technical_id":True,
            })
            for j,item in enumerate(items):
                value=body[item.start():items[j+1].start() if j+1<len(items) else len(body)].strip()
                status="repealed" if re.search(r"\(\s*Пункт (?:утратил силу|признан утратившим силу)",value,re.I) else "active"
                units.append({
                    "provision_id":f"article-31/item-{item.group(1)}","part":f"item-{item.group(1)}","node_type":"item",
                    "status":status,"rule_kind":classify(article,value),"actor":ACTORS[article],
                    "what":value,"quote":strip_markup(value)[:125],"technical_id":False,
                })
        else:
            parts=list(PART.finditer(body))
            if not parts:
                units.append({
                    "provision_id":f"article-{article}/body","part":"body","node_type":"body",
                    "status":"active","rule_kind":classify(article,body),"actor":ACTORS[article],
                    "what":body,"quote":strip_markup(body)[:125],"technical_id":True,
                })
            else:
                for j,part_match in enumerate(parts):
                    number=part_match.group(1)+(f".{part_match.group(2)}" if part_match.group(2) else "")
                    value=body[part_match.start():parts[j+1].start() if j+1<len(parts) else len(body)].strip()
                    status="repealed" if re.search(r"\(\s*Часть (?:утратила силу|признана утратившей силу)",value,re.I) else "active"
                    units.append({
                        "provision_id":f"article-{article}/paragraph-{number}","part":number,"node_type":"paragraph",
                        "status":status,"rule_kind":classify(article,value),"actor":ACTORS[article],
                        "what":value,"quote":strip_markup(value)[:125],"technical_id":bool(part_match.group(2)),
                    })
        found[article]={"title":match.group(3).strip(),"units":units,"editorial_note":editorial_note}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Articles 31–40 not all found: {sorted(found)}")
    return found

def declaration(article: str, unit: dict) -> str:
    part=unit["part"]
    suffix="Body" if part=="body" else "Chapeau" if part=="chapeau" else "Item"+part[5:] if part.startswith("item-") else "P"+part.replace(".","_")
    return "dumaArticle"+article+"Norm"+suffix

def render_lean(article: str, data: dict) -> str:
    units=data["articles"][article]
    active=[u for u in units if u["status"]=="active"]
    lines=[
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
    if article=="31":
        lines.append("The unnumbered chapeau and each direct enumerated item are represented separately.")
    if article in ("32","33"):
        lines.append("Inserted decimal-numbered paragraphs are represented as separate provisions.")
    if article=="40":
        lines.append("The Constitutional Court's limited constitutional holding is recorded separately in metadata; paragraph 2 is not marked as wholly repealed.")
    lines += ["-/",""]
    for unit in active:
        lines += [
            f"def {declaration(article,unit)} : Norm := {{",
            "  kind := ."+unit["rule_kind"]+",",
            "  who := "+json.dumps(unit["actor"],ensure_ascii=False)+",",
            "  what := "+json.dumps(unit["what"],ensure_ascii=False)+",",
            "  quote := "+json.dumps(unit["quote"],ensure_ascii=False),
            "}","",
        ]
    proof_lines=PROOFS.get(article,[])
    if proof_lines:
        lines += proof_lines+[""]
    lines += [
        f"def dumaArticle{article}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {article},",
        "  expectedProvisionIds := ["+", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units)+"],",
        "  provisions := [",
    ]
    for i,unit in enumerate(units):
        rules=f"[{declaration(article,unit)}]" if unit["status"]=="active" else "[]"
        comma="," if i<len(units)-1 else ""
        lines.append(f"    {{ id := {json.dumps(unit['provision_id'],ensure_ascii=False)}, status := .{unit['status']}, rules := {rules} }}{comma}")
    lines += [
        "  ]","}","",
        f"theorem dumaArticle{article}Coverage_complete : dumaArticle{article}Coverage.complete = true := by decide","",
        f"theorem dumaArticle{article}Coverage_valid : dumaArticle{article}Coverage.valid = true := by decide","",
        "end RFElectionLaw.Duma","",
    ]
    return "\n".join(lines)

def rule(article: str, unit: dict, data: dict) -> dict:
    name=declaration(article,unit)
    return {
        "schema_version":1,
        "rule_id":f"duma-2014-art{article}-{unit['part'].replace('.','_').replace('item-','item_')}",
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
    data=json.loads((root/META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-20-2014-gd","articles-31-40"):
        raise ValueError("metadata version mismatch")
    payload=(root/SOURCE).read_bytes()
    source=data["source"]
    if source.get("source_path")!=SOURCE or git_blob_sha1(payload)!=source.get("upstream_blob_sha1"):
        raise ValueError("source differs from pinned upstream Git blob")
    parsed=extract_articles(payload.decode("utf-8"))
    total=active_total=repealed_total=0
    for article in ARTICLES:
        actual=parsed[article]
        supplied=data["articles"].get(article,[])
        if len(supplied)!=EXPECTED[article] or len(actual["units"])!=EXPECTED[article]:
            raise ValueError(f"Article {article}: inventory mismatch")
        if data["article_titles"].get(article)!=actual["title"]:
            raise ValueError(f"Article {article}: title mismatch")
        if data.get("article_editorial_notes",{}).get(article,"")!=actual["editorial_note"]:
            raise ValueError(f"Article {article}: editorial note mismatch")
        for supplied_unit,actual_unit in zip(supplied,actual["units"],strict=True):
            for field in ("provision_id","part","status","node_type","what","quote","technical_id","rule_kind","actor"):
                if supplied_unit.get(field)!=actual_unit[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser")
            if supplied_unit.get("rule_kind") not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid rule kind")
            if supplied_unit["status"]=="active":
                if not supplied_unit.get("actor","").strip() or not supplied_unit.get("what","").strip():
                    raise ValueError(f"{supplied_unit['provision_id']}: actor/text missing")
            elif supplied_unit.get("status")!="repealed":
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status")
            total += 1
            active_total += supplied_unit["status"]=="active"
            repealed_total += supplied_unit["status"]=="repealed"
        check=data["current_text_cross_checks"][article]
        if (check.get("provider"),check.get("status"),check.get("edition_date_reported")) != ("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"):
            raise ValueError(f"Article {article}: secondary cross-check mismatch")
    if (total,active_total,repealed_total)!=(86,85,1):
        raise ValueError(f"inventory totals differ: {(total,active_total,repealed_total)}")
    repealed={u["provision_id"] for u in data["articles"]["31"] if u["status"]=="repealed"}
    if repealed!={"article-31/item-4"}:
        raise ValueError(f"unexpected repealed article 31 items: {repealed}")
    if "после 02.05.2026" not in data["current_text_cross_checks"]["37"].get("transitional_applicability",""):
        raise ValueError("Article 37 transition condition missing")
    if "после 29.05.2023" not in data["current_text_cross_checks"]["32"].get("transitional_applicability",""):
        raise ValueError("Article 32 transition condition missing")
    if "после 15.05.2024" not in data["current_text_cross_checks"]["33"].get("transitional_applicability",""):
        raise ValueError("Article 33 transition condition missing")
    note=data["interpretive_notes"]["40"][0]
    part2=next(u for u in data["articles"]["40"] if u["part"]=="2")
    if note["source"]!="Постановление Конституционного Суда Российской Федерации от 13.04.2017 № 11-П" or "О несоответствии Конституции" not in part2["what"]:
        raise ValueError("Article 40 Constitutional Court interpretive note mismatch")
    if source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim raw official response was archived")
    return data

def export(root: Path) -> None:
    data=load_metadata(root)
    combined_articles={}
    total=active_total=repealed_total=0
    for article in ARTICLES:
        units=data["articles"][article]
        active=[u for u in units if u["status"]=="active"]
        rules=[rule(article,u,data) for u in active]
        stem=f"duma-article{article}"
        (root/"RFElectionLaw"/"Duma"/f"Article{article}.lean").write_text(render_lean(article,data),encoding="utf-8")
        (root/"results"/f"{stem}-rules.jsonl").write_text("".join(json.dumps(x,ensure_ascii=False,separators=(",",":"))+"\n" for x in rules),encoding="utf-8")
        with (root/"results"/f"{stem}-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
            writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n")
            writer.writeheader()
            writer.writerows(flatten_rule(x) for x in rules)
        kinds=dict(sorted(Counter(x["rule_kind"] for x in rules).items()))
        summary={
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
        combined_articles[article]={
            "structural_provision_count":len(units),"active_provision_count":len(active),
            "rule_count":len(rules),"repealed_provision_count":len(units)-len(active),
            "rule_kind_counts":kinds,"current_text_cross_check":data["current_text_cross_checks"][article]["status"],
        }
        total += len(units); active_total += len(active); repealed_total += len(units)-len(active)
    final={
        "schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd",
        "scope":"Federal Law No. 20-FZ, Articles 31–40","article_count":len(ARTICLES),
        "structural_provision_count":total,"active_provision_count":active_total,
        "rule_count":active_total,"provisional_rule_count":active_total,"repealed_provision_count":repealed_total,
        "article_summaries":combined_articles,
        "source_upstream_commit":data["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1":data["source"]["upstream_blob_sha1"],"edition_as_of":data["source"]["edition_as_of"],
        "official_raw_response_archived":False,"latest_consolidation_context":data["latest_consolidation_context"],
        "interpretive_notes":data["interpretive_notes"],
        "coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed",
    }
    (root/"results"/"duma-articles31-40-summary.json").write_text(json.dumps(final,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def main() -> None:
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    args=parser.parse_args()
    export(args.root)

if __name__=="__main__":
    main()
