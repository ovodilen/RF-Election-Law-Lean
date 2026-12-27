#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 91–100."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
META="data/duma_articles91_100_metadata.json"
SOURCE="sources/federal/2014-20-FZ/text.md"
ARTICLES=("91","92","93","94","95","96","97","98","99","100")
EXPECTED={"91":3,"92":6,"93":5,"94":9,"95":6,"96":6,"97":6,"98":3,"99":16,"100":13}
KINDS={"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS=["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
HEADER=re.compile(r"^Статья[ \t]+(\d+)(?:<sup>(\d+(?:-\d+)?)</sup>)?\.[ \t]*([^\r\n]*)",re.MULTILINE)
PART=re.compile(r"^(\d+)(?:<sup>(\d+(?:-\d+)?)</sup>)?\. +",re.MULTILINE)
FAMILY={"91":"repeat_elections","92":"registration_of_elected_duma_members","93":"publication_of_voting_and_election_results","94":"gas_vybory_use","95":"election_document_retention","96":"vacant_federal_list_mandates","97":"supplementary_single_member_district_elections","98":"election_rights_appeals_and_commission_control","99":"candidate_and_list_registration_cancellation","100":"cancellation_of_voting_and_election_results"}
ACTORS={"91":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии; зарегистрированные кандидаты; избиратели","92":"Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; зарегистрированные кандидаты, избранные депутатами Государственной Думы","93":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные и территориальные избирательные комиссии; средства массовой информации; избиратели","94":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии; Государственная автоматизированная система Российской Федерации «Выборы»; члены комиссий; наблюдатели","95":"Участковые, территориальные, окружные и региональные избирательные комиссии; Центральная избирательная комиссия Российской Федерации; политические партии; председатели, заместители председателей и секретари комиссий","96":"Политические партии; их коллегиальные постоянно действующие руководящие органы; Центральная избирательная комиссия Российской Федерации; зарегистрированные кандидаты","97":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели","98":"Избирательные комиссии; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; граждане; политические партии; кандидаты","99":"Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; политические партии; кандидаты; Верховный Суд Российской Федерации; суды субъектов Российской Федерации; избиратели","100":"Избирательные комиссии; вышестоящие избирательные комиссии; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; суды; политические партии; кандидаты; избиратели"}
PROOFS={"91":["def dumaArticle91ExceptionalRepeatElectionDeadlineMonths : Nat := 4","def dumaArticle91OrdinaryRepeatElectionDeadlineYears : Nat := 1","def dumaArticle91RepeatElectionNoticeDeadlineDays : Nat := 3","def dumaArticle91MaximumCampaignPeriodReductionNumerator : Nat := 1","def dumaArticle91MaximumCampaignPeriodReductionDenominator : Nat := 3","theorem duma_article91_repeat_election_limits : (dumaArticle91ExceptionalRepeatElectionDeadlineMonths, dumaArticle91OrdinaryRepeatElectionDeadlineYears, dumaArticle91RepeatElectionNoticeDeadlineDays, dumaArticle91MaximumCampaignPeriodReductionNumerator, dumaArticle91MaximumCampaignPeriodReductionDenominator) = (4, 1, 3, 1, 3) := by decide"],"92":["def dumaArticle92ElectedCandidateDocumentDeadlineDays : Nat := 5","def dumaArticle92NoticeOfApplicationDeadlineDays : Nat := 3","theorem duma_article92_document_deadlines : (dumaArticle92ElectedCandidateDocumentDeadlineDays, dumaArticle92NoticeOfApplicationDeadlineDays) = (5, 3) := by decide"],"93":["def dumaArticle93RegionalResultsPublicationDeadlineWeeks : Nat := 2","def dumaArticle93CorrectionPublicationDeadlineWeeks : Nat := 1","def dumaArticle93OverallResultsPublicationDeadlineWeeks : Nat := 3","def dumaArticle93DetailedPublicationDeadlineMonths : Nat := 2","def dumaArticle93OnlinePostingDeadlineDays : Nat := 7","def dumaArticle93OnlineRetentionMinimumYears : Nat := 1","theorem duma_article93_publication_periods : (dumaArticle93RegionalResultsPublicationDeadlineWeeks, dumaArticle93CorrectionPublicationDeadlineWeeks, dumaArticle93OverallResultsPublicationDeadlineWeeks, dumaArticle93DetailedPublicationDeadlineMonths, dumaArticle93OnlinePostingDeadlineDays, dumaArticle93OnlineRetentionMinimumYears) = (2, 1, 3, 2, 7, 1) := by decide"],"95":["def dumaArticle95BallotAndVoterListRetentionMinimumYears : Nat := 1","def dumaArticle95ElectionProtocolAndFinancialReportRetentionMinimumYears : Nat := 5","theorem duma_article95_document_retention_periods : (dumaArticle95BallotAndVoterListRetentionMinimumYears, dumaArticle95ElectionProtocolAndFinancialReportRetentionMinimumYears) = (1, 5) := by decide"],"96":["def dumaArticle96PoliticalPartyMandateReplacementResponseDeadlineDays : Nat := 14","def dumaArticle96MaximumCandidateVacancyReplacementCount : Nat := 2","theorem duma_article96_vacancy_replacement_limits : (dumaArticle96PoliticalPartyMandateReplacementResponseDeadlineDays, dumaArticle96MaximumCandidateVacancyReplacementCount) = (14, 2) := by decide"],"97":["def dumaArticle97SupplementaryElectionAppointmentLeadDays : Nat := 85","theorem duma_article97_supplementary_election_lead_time : dumaArticle97SupplementaryElectionAppointmentLeadDays = 85 := by decide"],"98":["def dumaArticle98OrdinaryAppealResponseDeadlineDays : Nat := 5","def dumaArticle98AdditionalVerificationDecisionDeadlineDays : Nat := 10","theorem duma_article98_appeal_response_periods : (dumaArticle98OrdinaryAppealResponseDeadlineDays, dumaArticle98AdditionalVerificationDecisionDeadlineDays) = (5, 10) := by decide"],"99":["def dumaArticle99ListCandidateWithdrawalCancellationThresholdPercent : Nat := 25","def dumaArticle99MinimumRegionalGroupsForRegisteredFederalList : Nat := 20","def dumaArticle99OtherFundsCancellationThresholdPercent : Nat := 5","def dumaArticle99RegistrationCancellationApplicationLeadDays : Nat := 5","def dumaArticle99CancellationApplicationLeadDays : Nat := 8","theorem duma_article99_registration_cancellation_thresholds : (dumaArticle99ListCandidateWithdrawalCancellationThresholdPercent, dumaArticle99MinimumRegionalGroupsForRegisteredFederalList, dumaArticle99OtherFundsCancellationThresholdPercent, dumaArticle99RegistrationCancellationApplicationLeadDays, dumaArticle99CancellationApplicationLeadDays) = (25, 20, 5, 5, 8) := by decide"],"100":["def dumaArticle100OtherCampaignFundsCancellationThresholdPercent : Nat := 10","theorem duma_article100_other_campaign_funds_threshold : dumaArticle100OtherCampaignFundsCancellationThresholdPercent = 10 := by decide"]}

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
    if (data.get("schema_version"),data.get("act_id"),data.get("batch"))!=(1,"fz-20-2014-gd","articles-91-100"):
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
        if (check.get("provider"),check.get("status"),check.get("edition_date_reported"))!=("ConsultantPlus","secondary_reference_pointer_only","2026-05-02"):
            raise ValueError(f"Article {article}: secondary reference metadata mismatch")
    if (total,active_total,repealed_total)!=(73,73,0): raise ValueError(f"inventory totals differ: {(total,active_total,repealed_total)}")
    if data["articles"]["99"][-1]["provision_id"]!="article-99/paragraph-16":
        raise ValueError("Article 99 final provision structure mismatch")
    if data["article_editorial_notes"]["99"]!="(Особенности применения статьи 99 - федеральные законы от 31.07.2020 № 267-ФЗ, от 15.05.2024 № 99-ФЗ)":
        raise ValueError("Article 99 editorial note missing")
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
    (root/"results/duma-articles91-100-rules.jsonl").write_text(
        "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in rules),encoding="utf-8")
    with (root/"results/duma-articles91-100-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n");writer.writeheader()
        writer.writerows(flatten_rule(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd",
        "scope":"Federal Law No. 20-FZ, Articles 91–100","article_count":len(ARTICLES),
        "structural_provision_count":73,"active_provision_count":73,"rule_count":73,
        "provisional_rule_count":73,"repealed_provision_count":0,"articles":per_article,
        "source":data["source"],"current_text_cross_checks":data["current_text_cross_checks"],
        "latest_consolidation_context":data["latest_consolidation_context"],
        "interpretive_notes":data["interpretive_notes"],"limits":data["limits"],
        "official_raw_response_archived":False,
        "coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed"}
    (root/"results/duma-articles91-100-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


def main() -> None:
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument("--root",type=Path,default=ROOT)
    export(parser.parse_args().root)

if __name__=="__main__":main()
