#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 71–80.1."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
META="data/duma_articles71_80_1_metadata.json"
SOURCE="sources/federal/2014-20-FZ/text.md"
ARTICLES=("71","72","73","74","75","76","77","78","79","80","80.1")
EXPECTED={"71":20,"72":12,"73":8,"74":12,"75":2,"76":9,"77":1,"78":17,"79":24,"80":1,"80.1":6}
KINDS={"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS=["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
HEADER=re.compile(r"^Статья[ \t]+(\d+)(?:<sup>(\d+(?:-\d+)?)</sup>)?\.[ \t]*([^\r\n]*)",re.MULTILINE)
PART=re.compile(r"^(\d+)(?:<sup>(\d+(?:-\d+)?)</sup>)?\. +",re.MULTILINE)
FAMILY={"71":"election_fund_creation_and_limits","72":"special_election_accounts","73":"voluntary_donations_to_election_funds","74":"election_fund_financial_reporting","75":"return_of_election_fund_balances","76":"election_commission_financing","77":"commission_audit_services","78":"polling_station_premises","79":"election_ballots","80":"repealed_article","80.1":"multi_day_voting"}
ACTORS={"71":"Политические партии; региональные отделения политических партий; кандидаты; граждане и юридические лица — жертвователи; избирательные комиссии; кредитные организации","72":"Политические партии; региональные отделения политических партий; кандидаты; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные избирательные комиссии; кредитные организации","73":"Политические партии; региональные отделения политических партий; кандидаты; граждане и юридические лица — жертвователи; отделения связи; кредитные организации; избирательные комиссии","74":"Политические партии; региональные отделения политических партий; кандидаты; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные избирательные комиссии; кредитные организации","75":"Политические партии; региональные отделения политических партий; кандидаты; жертвователи; кредитные организации; федеральный бюджет","76":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные и территориальные избирательные комиссии; участковые избирательные комиссии; члены избирательных комиссий; федеральный бюджет","77":"Избирательные комиссии; контрольно-ревизионные службы","78":"Главы местных администраций; командиры воинских частей; капитаны судов; начальники полярных станций; руководители дипломатических представительств и консульских учреждений; участковые избирательные комиссии; наблюдатели; представители средств массовой информации","79":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные, территориальные и участковые избирательные комиссии; полиграфические организации; кандидаты; избиратели","80":"Политические партии; кандидаты; избирательные комиссии","80.1":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии"}
PROOFS={"71":["def dumaArticle71PartyOwnFundsMaximumPercent : Nat := 50","def dumaArticle71PoliticalPartyFundMaximumMillionRubles : Nat := 700","def dumaArticle71CandidateFundMaximumMillionRubles : Nat := 40","def dumaArticle71MinimumDonationPercentOfSubsistenceMinimum : Nat := 3","theorem duma_article71_explicit_fund_limits : (dumaArticle71PartyOwnFundsMaximumPercent, dumaArticle71PoliticalPartyFundMaximumMillionRubles, dumaArticle71CandidateFundMaximumMillionRubles, dumaArticle71MinimumDonationPercentOfSubsistenceMinimum) = (50, 700, 40, 3) := by decide"],"72":["def dumaArticle72FinancialDocumentIssuanceDeadlineDays : Nat := 3","def dumaArticle72MaximumSpecialAccountsPerEntity : Nat := 1","theorem duma_article72_special_account_limits : (dumaArticle72FinancialDocumentIssuanceDeadlineDays, dumaArticle72MaximumSpecialAccountsPerEntity) = (3, 1) := by decide"],"73":["def dumaArticle73MaximumDonationTransferWorkingDays : Nat := 3","def dumaArticle73InvalidDonationReturnDeadlineDays : Nat := 10","theorem duma_article73_donation_deadlines : (dumaArticle73MaximumDonationTransferWorkingDays, dumaArticle73InvalidDonationReturnDeadlineDays) = (3, 10) := by decide"],"74":["def dumaArticle74FinalFinancialReportDeadlineDays : Nat := 30","theorem duma_article74_final_report_deadline : dumaArticle74FinalFinancialReportDeadlineDays = 30 := by decide"],"75":["def dumaArticle75RemainingFundsTransferDeadlineDays : Nat := 60","theorem duma_article75_remaining_funds_transfer_deadline : dumaArticle75RemainingFundsTransferDeadlineDays = 60 := by decide"],"76":["def dumaArticle76PrecinctCommissionReportDeadlineDays : Nat := 10","def dumaArticle76TerritorialCommissionReportDeadlineDays : Nat := 20","def dumaArticle76DistrictCommissionReportDeadlineDays : Nat := 35","def dumaArticle76RegionalCommissionReportDeadlineDays : Nat := 50","theorem duma_article76_commission_reporting_deadlines : (dumaArticle76PrecinctCommissionReportDeadlineDays, dumaArticle76TerritorialCommissionReportDeadlineDays, dumaArticle76DistrictCommissionReportDeadlineDays, dumaArticle76RegionalCommissionReportDeadlineDays) = (10, 20, 35, 50) := by decide"],"79":["def dumaArticle79BallotProductionProcedureLeadDays : Nat := 45","def dumaArticle79SpecialMarkProcedureLeadDays : Nat := 60","def dumaArticle79FederalBallotFormApprovalLeadDays : Nat := 23","def dumaArticle79SingleMemberBallotTextApprovalLeadDays : Nat := 22","def dumaArticle79BallotQuantityDecisionLeadDays : Nat := 24","theorem duma_article79_ballot_preparation_deadlines : (dumaArticle79BallotProductionProcedureLeadDays, dumaArticle79SpecialMarkProcedureLeadDays, dumaArticle79FederalBallotFormApprovalLeadDays, dumaArticle79SingleMemberBallotTextApprovalLeadDays, dumaArticle79BallotQuantityDecisionLeadDays) = (45, 60, 23, 22, 24) := by decide"],"80.1":["def dumaArticle80_1MaximumConsecutiveVotingDays : Nat := 3","def dumaArticle80_1CikDecisionDeadlineDays : Nat := 10","theorem duma_article80_1_multi_day_voting_limits : (dumaArticle80_1MaximumConsecutiveVotingDays, dumaArticle80_1CikDecisionDeadlineDays) = (3, 10) := by decide"]}

def strip_markup(value: str) -> str:
    value = re.sub(r"<sup>", ".", value)
    value = re.sub(r"</sup>", "", value)
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def article_key(match: re.Match[str]) -> str:
    return match.group(1) + (f".{match.group(2)}" if match.group(2) else "")

def classify(what: str) -> str:
    if re.search(r"(?:не вправе|не могут|не может|не допускается|запрещается|запрещено|не допускают)", what, re.I): return "prohibition"
    if re.search(r"(?:вправе|имеет право|имеют право|может быть|могут быть|свободны)", what, re.I): return "right"
    if re.search(r"(?:обязана|обязан|обязаны|должен|должна|должны|представляет|представляют|осуществляет|осуществляют|принимает|принимают|регистрирует|регистрируются|выдает|выдают|публикует|направляет|обеспечивает|предоставляет|должны быть|включает в себя|осуществляются за счет)", what, re.I): return "duty"
    if re.search(r"(?:срок|порядок|в течение|не позднее|до дня|после дня|начинается|прекращается)", what, re.I): return "procedure"
    return "effect"

def whole_part_repealed(value: str) -> bool:
    return bool(re.fullmatch(r"\d+(?:<sup>\d+(?:-\d+)?</sup>)?\.\s*\((?:Часть\s+)?(?:утратила силу|признана утратившей силу)[^)]*\)",value.strip(),re.I))

def extract_articles(text: str) -> dict:
    matches=list(HEADER.finditer(text)); found={}
    for index,match in enumerate(matches):
        article=article_key(match)
        if article not in ARTICLES: continue
        next_match=next((x for x in matches[index+1:] if float(article_key(x))>float(article)),None)
        raw=text[match.start():next_match.start() if next_match else len(text)]
        body=raw[raw.find("\n")+1:]
        body="\n".join(line for line in body.splitlines() if not re.match(r"^Глава\s+\d+\.",line)).strip()
        editorial_note=""
        note=re.search(r"\n+\((Особенности применения статьи\s+[^)]*)\)\s*$",body,re.I)
        if note:
            editorial_note=f"({note.group(1)})";body=body[:note.start()].strip()
        parts=list(PART.finditer(body));units=[]
        if not parts:
            if article not in ("77","80"): raise ValueError(f"Article {article}: unnumbered body is not expected")
            what=strip_markup(body)
            status="repealed" if re.match(r"^\(?Статья\s+утратила\s+силу(?:\s|-)",what,re.I) else "active"
            units.append({"provision_id":f"article-{article}/body","part":None,"node_type":"article_body","status":status,"rule_kind":classify(body),"actor":ACTORS[article],"what":what,"quote":what,"technical_id":False})
        else:
            for j,part_match in enumerate(parts):
                number=part_match.group(1)+(f".{part_match.group(2)}" if part_match.group(2) else "")
                raw_part=body[part_match.start():parts[j+1].start() if j+1<len(parts) else len(body)].strip()
                what=strip_markup(raw_part)
                units.append({"provision_id":f"article-{article}/paragraph-{number}","part":number,"node_type":"paragraph","status":"repealed" if whole_part_repealed(raw_part) else "active","rule_kind":classify(raw_part),"actor":ACTORS[article],"what":what,"quote":what,"technical_id":"." in number or "-" in number})
        found[article]={"title":match.group(3).strip(),"units":units,"editorial_note":editorial_note}
    if set(found)!=set(ARTICLES): raise ValueError(f"Article extraction failed: {sorted(found)}")
    return found

def article_code(article: str) -> str:
    return article.replace(".","_")

def declaration(article: str, unit: dict) -> str:
    suffix="Body" if unit["part"] is None else "P"+unit["part"].replace(".","_").replace("-","_")
    return "dumaArticle"+article_code(article)+"Norm"+suffix

def render_lean(article: str, data: dict) -> str:
    units=data["articles"][article]; active=[u for u in units if u["status"]=="active"]
    title=data["article_titles"][article] or "(repealed article)"
    lines=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw.Duma","open RFElectionLaw.LegalNorm","",
        f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 20-FZ.",
        f"Title: {title}.",f"Upstream source commit: {data['source']['upstream_source_commit_sha']}.",
        f"Upstream Git blob SHA-1: {data['source']['upstream_blob_sha1']}.",
        f"Edition reported as of {data['source']['edition_as_of']}; secondary cross-check only.",
        "The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.",
        "Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.",
        "Actor hints and classifications are provisional. External facts and legal applicability are not inferred."]
    if any(u["technical_id"] for u in units): lines.append("Inserted decimal-numbered paragraphs are represented as separate structural IDs.")
    lines.append("Nested lists within paragraphs remain part of their parent provision.")
    if article=="77": lines.append("This article has no numbered parts and is represented by one article-body node.")
    if article=="80": lines.append("This article is repealed and has no active Norm declaration.")
    if article=="80.1": lines.append("Article 80.1 is modeled separately from repealed Article 80; articleNumber uses integer base 80 while IDs retain 80.1.")
    lines += ["-/",""]
    for unit in active:
        lines += [f"def {declaration(article,unit)} : Norm := {{","  kind := ."+unit["rule_kind"]+",",
            "  who := "+json.dumps(unit["actor"],ensure_ascii=False)+",",
            "  what := "+json.dumps(unit["what"],ensure_ascii=False)+",",
            "  quote := "+json.dumps(unit["quote"],ensure_ascii=False),"}",""]
    lines += PROOFS.get(article,[])
    if PROOFS.get(article): lines.append("")
    c=article_code(article)
    lines += [f"def dumaArticle{c}Coverage : ArticleCoverage := {{",f"  articleNumber := {int(article.split('.')[0])},",
        "  expectedProvisionIds := ["+", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units)+"],","  provisions := ["]
    for i,unit in enumerate(units):
        rules=f"[{declaration(article,unit)}]" if unit["status"]=="active" else "[]"
        lines.append(f"    {{ id := {json.dumps(unit['provision_id'],ensure_ascii=False)}, status := .{unit['status']}, rules := {rules} }}{',' if i<len(units)-1 else ''}")
    lines += ["  ]","}","",f"theorem dumaArticle{c}Coverage_complete : dumaArticle{c}Coverage.complete = true := by decide","",
        f"theorem dumaArticle{c}Coverage_valid : dumaArticle{c}Coverage.valid = true := by decide","","end RFElectionLaw.Duma",""]
    return "\n".join(lines)

def make_rule(article: str, unit: dict, data: dict) -> dict:
    c=article_code(article);part="body" if unit["part"] is None else unit["part"].replace(".","_").replace("-","_")
    return {"schema_version":1,"rule_id":f"duma-2014-art{c}-{part}","act_id":"fz-20-2014-gd",
        "article":int(article.split(".")[0]),"provision_id":unit["provision_id"],"rule_family":FAMILY[article],
        "rule_kind":unit["rule_kind"],"status":"provisional_formalization","source":data["source"],
        "current_text_cross_check":data["current_text_cross_checks"][article],"quote":unit["quote"],
        "formal_rule":{"actor":unit["actor"],"rule":unit["what"],"conditions":[],"exceptions":[],"deadline":""},
        "lean":{"module":f"RFElectionLaw.Duma.Article{c}","declarations":[declaration(article,unit)]},
        "limitations":data["limits"]}

def flatten_rule(value: dict) -> dict:
    return {"rule_id":value["rule_id"],"act_id":value["act_id"],"provision_id":value["provision_id"],
        "article":value["article"],"rule_family":value["rule_family"],"rule_kind":value["rule_kind"],
        "status":value["status"],"source_upstream_commit":value["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1":value["source"]["upstream_blob_sha1"],"edition_as_of":value["source"]["edition_as_of"],
        "current_text_cross_check":value["current_text_cross_check"]["status"],"quote":value["quote"],
        "formal_rule":json.dumps(value["formal_rule"],ensure_ascii=False,separators=(",",":")),
        "lean_module":value["lean"]["module"],"lean_declarations":";".join(value["lean"]["declarations"])}

def load_metadata(root: Path) -> dict:
    data=json.loads((root/META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch"))!=(1,"fz-20-2014-gd","articles-71-80_1"):
        raise ValueError("metadata version mismatch")
    payload=(root/SOURCE).read_bytes();source=data["source"]
    if source.get("source_path")!=SOURCE or git_blob_sha1(payload)!=source.get("upstream_blob_sha1"):
        raise ValueError("source differs from pinned upstream Git blob")
    parsed=extract_articles(payload.decode("utf-8"))
    total=active_total=repealed_total=0
    for article in ARTICLES:
        actual=parsed[article];supplied=data["articles"].get(article,[])
        if len(supplied)!=EXPECTED[article] or len(actual["units"])!=EXPECTED[article]:
            raise ValueError(f"Article {article}: inventory mismatch")
        if data["article_titles"].get(article)!=actual["title"]:
            raise ValueError(f"Article {article}: title mismatch")
        if data.get("article_editorial_notes",{}).get(article,"")!=actual["editorial_note"]:
            raise ValueError(f"Article {article}: editorial note mismatch")
        for given,found in zip(supplied,actual["units"],strict=True):
            for field in ("provision_id","part","status","node_type","what","quote","technical_id","rule_kind","actor"):
                if given.get(field)!=found[field]: raise ValueError(f"{given.get('provision_id')}: {field} differs from source/parser")
            if given["rule_kind"] not in KINDS: raise ValueError(f"{given['provision_id']}: invalid rule kind")
            if given["status"] not in ("active","repealed"): raise ValueError(f"{given['provision_id']}: invalid status")
            total+=1;active_total+=given["status"]=="active";repealed_total+=given["status"]=="repealed"
        check=data["current_text_cross_checks"][article]
        if (check.get("provider"),check.get("status"),check.get("edition_date_reported"))!=("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"):
            raise ValueError(f"Article {article}: cross-check metadata mismatch")
    if (total,active_total,repealed_total)!=(112,111,1): raise ValueError(f"inventory totals differ: {(total,active_total,repealed_total)}")
    if data["articles"]["80"][0]["status"]!="repealed": raise ValueError("Article 80 must stay repealed")
    if data["articles"]["77"][0]["provision_id"]!="article-77/body" or data["articles"]["77"][0]["part"] is not None:
        raise ValueError("Article 77 must remain an unnumbered body")
    part78=next(u for u in data["articles"]["78"] if u["provision_id"]=="article-78/paragraph-3")
    if part78["status"]!="active" or not re.search(r"утратил[аи]? силу",part78["what"],re.I):
        raise ValueError("Article 78 nested repealed item was promoted to article part")
    required={"article-71/paragraph-10.1","article-74/paragraph-10.1","article-76/paragraph-3.1",
        "article-76/paragraph-4.1","article-78/paragraph-3.1","article-79/paragraph-7.1",
        "article-79/paragraph-9.1","article-80.1/paragraph-4.1"}
    found_ids={u["provision_id"] for a in ARTICLES for u in data["articles"][a]}
    if not required.issubset(found_ids): raise ValueError(f"Inserted parts missing: {required-found_ids}")
    if source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim an official raw response was archived")
    return data

def export(root: Path) -> None:
    data=load_metadata(root);rules=[];per_article={}
    for article in ARTICLES:
        units=data["articles"][article];active=[u for u in units if u["status"]=="active"]
        rules.extend(make_rule(article,u,data) for u in active)
        c=article_code(article);(root/"RFElectionLaw"/"Duma"/f"Article{c}.lean").write_text(render_lean(article,data),encoding="utf-8")
        per_article[article]={"structural_provision_count":len(units),"active_provision_count":len(active),
            "rule_count":len(active),"repealed_provision_count":len(units)-len(active),
            "rule_kind_counts":dict(sorted(Counter(u["rule_kind"] for u in active).items()))}
    (root/"results/duma-articles71-80_1-rules.jsonl").write_text(
        "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in rules),encoding="utf-8")
    with (root/"results/duma-articles71-80_1-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n");writer.writeheader()
        writer.writerows(flatten_rule(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd",
        "scope":"Federal Law No. 20-FZ, Articles 71–80.1","article_count":len(ARTICLES),
        "structural_provision_count":112,"active_provision_count":111,"rule_count":111,
        "provisional_rule_count":111,"repealed_provision_count":1,"articles":per_article,
        "source":data["source"],"current_text_cross_checks":data["current_text_cross_checks"],
        "latest_consolidation_context":data["latest_consolidation_context"],
        "interpretive_notes":data["interpretive_notes"],"limits":data["limits"],
        "official_raw_response_archived":False,
        "coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed"}
    (root/"results/duma-articles71-80_1-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def main() -> None:
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument("--root",type=Path,default=ROOT)
    export(parser.parse_args().root)

if __name__=="__main__":main()
