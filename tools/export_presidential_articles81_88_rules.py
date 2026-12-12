#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 81–88."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles81_88_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = ["81","82","83","84","85","86","87","88"]
EXPECTED = {"81":6,"82":1,"83":1,"84":19,"85":23,"86":1,"87":6,"88":2}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","parent_provision_id","part_number","node_type","numbering_origin","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {
  "81": "presidential_election_document_retention",
  "82": "presidential_inauguration",
  "83": "election_rights_appeals",
  "84": "candidate_registration_cancellation",
  "85": "judicial_and_commission_review_of_election_results",
  "86": "liability_for_election_law_violations",
  "87": "entry_into_force_and_repeal_of_prior_law",
  "88": "transitional_election_rules"
}
ACTORS = {
  "81": "Участковые, территориальные и вышестоящие избирательные комиссии; Центральная избирательная комиссия Российской Федерации; председатели, заместители председателей и секретари комиссий; архивы",
  "82": "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации",
  "83": "Граждане Российской Федерации; избиратели; суды; избирательные комиссии; иные органы, решения и действия которых обжалуются",
  "84": "Центральная избирательная комиссия Российской Федерации; Верховный Суд Российской Федерации; прокурор; кандидат; политическая партия; зарегистрированные кандидаты",
  "85": "Суды соответствующего уровня; вышестоящие и нижестоящие избирательные комиссии; Центральная избирательная комиссия Российской Федерации; избиратели; зарегистрированные кандидаты",
  "86": "Лица, нарушающие законодательство о выборах Президента Российской Федерации; органы, устанавливающие ответственность по федеральным законам",
  "87": "Российская Федерация; избирательные комиссии; высшее должностное лицо субъекта Российской Федерации; иные уполномоченные должностные лица",
  "88": "Политические общественные объединения; избирательные блоки; политические партии; органы, уполномоченные осуществлять избирательные действия"
}
EXPECTED_TOP = {
  "81": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6"
  ],
  "82": [],
  "83": [],
  "84": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7"
  ],
  "85": [
    "1",
    "1¹",
    "1²",
    "1³",
    "1⁴",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7"
  ],
  "86": [],
  "87": [
    "1",
    "2",
    "3",
    "4"
  ],
  "88": [
    "1",
    "2"
  ]
}
EXPECTED_CHILDREN = {
  "84|5": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10",
    "11",
    "12"
  ],
  "85|1²": [
    "1",
    "2",
    "3",
    "4",
    "5"
  ],
  "85|2": [
    "1",
    "1¹",
    "2",
    "3",
    "4",
    "5",
    "6"
  ],
  "87|2": [
    None,
    None
  ]
}
EXPECTED_NUMERIC_MODELS = {
  "81": {
    "ballots_voter_lists_and_signature_sheets_minimum_retention_years": 1,
    "first_protocols_summary_tables_and_financial_reports_minimum_retention_years": 5
  },
  "82": {
    "regular_inauguration_interval_years": 6,
    "early_or_repeat_election_inauguration_day_after_official_results": 30
  },
  "83": {},
  "84": {
    "candidate_registration_cancellation_request_latest_days_before_vote": 5,
    "candidate_registration_cancellation_lawsuit_latest_days_before_vote": 8,
    "non_fund_campaign_spending_excess_threshold_percent": 5,
    "campaign_spending_over_limit_threshold_percent": 5
  },
  "85": {
    "non_fund_campaign_spending_invalidation_threshold_percent": 10,
    "campaign_spending_over_limit_invalidation_threshold_percent": 10
  },
  "86": {},
  "87": {},
  "88": {
    "first_election_political_associations_condition_years_after_political_parties_law": 2,
    "political_association_registration_deadline_years_before_vote": 1
  }
}
PROOFS = {
  "81": [
    "def article81BallotsVoterListsAndSignatureSheetsMinimumRetentionYears : Nat := 1",
    "def article81FirstProtocolsSummaryTablesAndFinancialReportsMinimumRetentionYears : Nat := 5",
    "theorem article81_numeric_constants : (article81BallotsVoterListsAndSignatureSheetsMinimumRetentionYears, article81FirstProtocolsSummaryTablesAndFinancialReportsMinimumRetentionYears) = (1, 5) := by decide"
  ],
  "82": [
    "def article82RegularInaugurationIntervalYears : Nat := 6",
    "def article82EarlyOrRepeatElectionInaugurationDayAfterOfficialResults : Nat := 30",
    "theorem article82_numeric_constants : (article82RegularInaugurationIntervalYears, article82EarlyOrRepeatElectionInaugurationDayAfterOfficialResults) = (6, 30) := by decide"
  ],
  "84": [
    "def article84CandidateRegistrationCancellationRequestLatestDaysBeforeVote : Nat := 5",
    "def article84CandidateRegistrationCancellationLawsuitLatestDaysBeforeVote : Nat := 8",
    "def article84NonFundCampaignSpendingExcessThresholdPercent : Nat := 5",
    "def article84CampaignSpendingOverLimitThresholdPercent : Nat := 5",
    "theorem article84_numeric_constants : (article84CandidateRegistrationCancellationRequestLatestDaysBeforeVote, article84CandidateRegistrationCancellationLawsuitLatestDaysBeforeVote, article84NonFundCampaignSpendingExcessThresholdPercent, article84CampaignSpendingOverLimitThresholdPercent) = (5, 8, 5, 5) := by decide"
  ],
  "85": [
    "def article85NonFundCampaignSpendingInvalidationThresholdPercent : Nat := 10",
    "def article85CampaignSpendingOverLimitInvalidationThresholdPercent : Nat := 10",
    "theorem article85_numeric_constants : (article85NonFundCampaignSpendingInvalidationThresholdPercent, article85CampaignSpendingOverLimitInvalidationThresholdPercent) = (10, 10) := by decide"
  ],
  "88": [
    "def article88FirstElectionPoliticalAssociationsConditionYearsAfterPoliticalPartiesLaw : Nat := 2",
    "def article88PoliticalAssociationRegistrationDeadlineYearsBeforeVote : Nat := 1",
    "theorem article88_numeric_constants : (article88FirstElectionPoliticalAssociationsConditionYearsAfterPoliticalPartiesLaw, article88PoliticalAssociationRegistrationDeadlineYearsBeforeVote) = (2, 1) := by decide"
  ]
}
EXPECTED_CLOSING = {"88":["Президент Российской Федерации В.Путин","Москва, Кремль","10 января 2003 года","№ 19-ФЗ"]}

HEADER = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
PART = re.compile(r"^(\d+(?:\.\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-[0-9⁰¹²³⁴⁵⁶⁷⁸⁹]+)*)\.\s+")
ITEM = re.compile(r"^(\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*)\)\s+")
CHAPTER = re.compile(r"^ГЛАВА\s+", re.I)
APPENDIX = re.compile(r"^Приложение\s+\d", re.I)
EDITORIAL = re.compile(r"^\((?:В редакции|Дополнение|Статья в редакции)", re.I)
SIGNATURE = re.compile(r"^(?:Президент Российской Федерации В\.Путин|Москва, Кремль|\d{1,2}\s+\w+\s+\d{4}\s+года|№\s*19-ФЗ)$")

def classify(text: str) -> str:
    if re.search(r"(?:не допускается|не могут|не вправе|не имеет права|запрещается|не может)", text, re.I): return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит|возлагается)", text, re.I): return "duty"
    if re.search(r"(?:имеет право|вправе|право присутствовать|право быть)", text, re.I): return "right"
    if re.search(r"(?:аннулируется|отменяется|признается|признаются|назначает|принимает решение|определяет|устанавливает|может отменить|может быть отменена)", text, re.I): return "power"
    if re.search(r"(?:не позднее|не ранее|в течение|со дня|лет|год|дней|часов|месяц|срок|до дня)", text, re.I): return "procedure"
    if re.search(r"(?:осуществляется|устанавливается|вступает в силу|хранится|хранятся|сохраняет)", text, re.I): return "effect"
    return "other"

def part_code(value: str | None) -> str:
    superscript = {char: f"_{digit}" for digit, char in enumerate("⁰¹²³⁴⁵⁶⁷⁸⁹")}
    return "".join(superscript.get(char, "_" if char in ".-" else char) for char in (value or ""))

def declaration(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body": return f"article{article}NormBody"
    if unit["node_type"] == "list_item" and unit["part"] is None:
        ordinal = unit["provision_id"].rsplit("unmarked-item-",1)[1]
        return f"article{article}NormP2UnmarkedItem{ordinal}"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"].split("paragraph-",1)[1]
        return f"article{article}NormP{part_code(parent)}Item{part_code(unit['part'])}"
    return f"article{article}NormP{part_code(unit['part'])}"

def rule_id(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body": return f"fz-19-2003-art{article}-body"
    if unit["node_type"] == "list_item" and unit["part"] is None:
        ordinal = unit["provision_id"].rsplit("unmarked-item-",1)[1]
        return f"fz-19-2003-art{article}-p2-unmarked-item-{ordinal}"
    if unit["node_type"] == "list_item":
        parent = unit["parent_provision_id"].split("paragraph-",1)[1]
        return f"fz-19-2003-art{article}-p{part_code(parent)}-item-{part_code(unit['part'])}"
    return f"fz-19-2003-art{article}-p{part_code(unit['part'])}"

def has_list_chapeau_colon(value: str) -> bool:
    stripped = re.sub(r"\s*\((?:В редакции|Дополнение)[^)]*\)\s*$","",value,flags=re.I).rstrip()
    return stripped.endswith(":")

def read_source(root: Path):
    raw=(root/SOURCE).read_bytes()
    manifest=json.loads((root/MANIFEST).read_text(encoding="utf-8"))
    if hashlib.sha256(raw).hexdigest()!=manifest["source_sha256"] or len(raw)!=manifest["source_byte_length"]:
        raise ValueError("MHTML does not match committed manifest")
    message=BytesParser(policy=policy.default).parsebytes(raw)
    html_parts=[p for p in message.walk() if p.get_content_type()=="text/html"]
    if len(html_parts)!=1: raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part=html_parts[0];html_bytes=part.get_payload(decode=True)
    if html_bytes is None: raise ValueError("HTML payload cannot be decoded")
    if len(html_bytes)!=manifest["html_payload_byte_length"] or hashlib.sha256(html_bytes).hexdigest()!=manifest["html_payload_sha256"]:
        raise ValueError("embedded HTML does not match manifest")
    parser=BlockTextParser()
    parser.feed(html_bytes.decode(part.get_content_charset() or "windows-1251",errors="strict"));parser.close()
    return manifest,parser.blocks

def extract_articles(blocks: list[dict]) -> dict:
    headings=[(i,m.group(1),m.group(2).strip()) for i,b in enumerate(blocks) if (m:=HEADER.match(b["text"]))]
    found={}
    for ix,(start,article,title) in enumerate(headings):
        if article not in ARTICLES: continue
        end=headings[ix+1][0] if ix+1<len(headings) else len(blocks)
        segment=[b["text"] for b in blocks[start+1:end] if not CHAPTER.match(b["text"])]
        appendix=next((i for i,value in enumerate(segment) if APPENDIX.match(value)),None)
        if appendix is not None: segment=segment[:appendix]
        units,notes,closing=[],[],[]
        current=parent=None
        for value in segment:
            if SIGNATURE.match(value):
                closing.append(value);continue
            if EDITORIAL.match(value):
                notes.append(value);continue
            part=PART.match(value)
            if part:
                number=part.group(1)
                current={"provision_id":f"article-{article}/paragraph-{number}","parent_provision_id":None,
                 "part":number,"node_type":"paragraph","status":"active","rule_kind":classify(value),
                 "actor":ACTORS[article],"what":value,"quote":value[:160],"technical_id":False,"numbering_origin":"statutory"}
                units.append(current);parent=current if has_list_chapeau_colon(value) else None
                continue
            item=ITEM.match(value)
            if item and parent is not None:
                number=item.group(1)
                units.append({"provision_id":f"{parent['provision_id']}/item-{number}",
                 "parent_provision_id":parent["provision_id"],"part":number,"node_type":"list_item","status":"active",
                 "rule_kind":classify(value),"actor":ACTORS[article],"what":value,"quote":value[:160],
                 "technical_id":False,"numbering_origin":"statutory"})
                continue
            if article=="87" and parent is not None and parent["part"]=="2" and re.match(r"^(?:Федеральный закон|пункт\s+\d+)",value,re.I):
                ordinal=sum(1 for u in units if u["node_type"]=="list_item" and u["parent_provision_id"]==parent["provision_id"])+1
                units.append({"provision_id":f"{parent['provision_id']}/unmarked-item-{ordinal}",
                 "parent_provision_id":parent["provision_id"],"part":None,"node_type":"list_item","status":"active",
                 "rule_kind":classify(value),"actor":ACTORS[article],"what":value,"quote":value[:160],
                 "technical_id":False,"numbering_origin":"source_unmarked_order"})
                continue
            if current is None:
                current={"provision_id":f"article-{article}/body","parent_provision_id":None,"part":None,
                 "node_type":"article_body","status":"active","rule_kind":classify(value),"actor":ACTORS[article],
                 "what":value,"quote":value[:160],"technical_id":False,"numbering_origin":"source_unmarked"}
                units.append(current)
            else:
                current["what"]+="\n"+value;current["quote"]=current["what"][:160]
        found[article]={"title":title,"units":units,"editorial_notes":notes,"closing_material":closing}
    if set(found)!=set(ARTICLES): raise ValueError(f"Article set mismatch: {sorted(found)}")
    return found

def validate(root: Path) -> dict:
    data=json.loads((root/META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch"))!=(1,"fz-19-2003","articles-81-88"):
        raise ValueError("metadata version mismatch")
    manifest,blocks=read_source(root);source=data["source"]
    fingerprint=(source.get("sha256"),source.get("byte_length"),source.get("html_payload_sha256"),source.get("html_payload_byte_length"))
    expected=(manifest["source_sha256"],manifest["source_byte_length"],manifest["html_payload_sha256"],manifest["html_payload_byte_length"])
    if fingerprint!=expected or source.get("source_path")!=SOURCE: raise ValueError("source fingerprint mismatch")
    if source.get("transport_security")!="unknown" or source.get("server_authenticated_by_tls") is not None:
        raise ValueError("MHTML provenance uncertainty must remain explicit")
    if source.get("official_raw_response_archived") is not False or source.get("reported_provenance")!="origin_not_embedded_in_upload":
        raise ValueError("must not claim an authenticated official capture")
    parsed=extract_articles(blocks);total=active=0
    for article in ARTICLES:
        actual=parsed[article];supplied=data["articles"].get(article,[])
        if len(actual["units"])!=EXPECTED[article] or len(supplied)!=EXPECTED[article]:
            raise ValueError(f"Article {article}: provision count mismatch")
        if data["article_counts"].get(article)!=EXPECTED[article] or data["article_titles"].get(article)!=actual["title"]:
            raise ValueError(f"Article {article}: title/count differs")
        if data.get("article_editorial_notes",{}).get(article,[])!=actual["editorial_notes"]:
            raise ValueError(f"Article {article}: editorial notes differ")
        if data.get("article_closing_material",{}).get(article,[])!=actual["closing_material"]:
            raise ValueError(f"Article {article}: closing material differs")
        for supplied_unit,extracted in zip(supplied,actual["units"],strict=True):
            for field in ("provision_id","parent_provision_id","part","node_type","status","rule_kind","actor","what","quote","technical_id","numbering_origin"):
                if supplied_unit.get(field)!=extracted[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser")
            if supplied_unit["status"]!="active" or supplied_unit["rule_kind"] not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status/kind")
            if not supplied_unit.get("actor","").strip() or not supplied_unit.get("what","").strip():
                raise ValueError(f"{supplied_unit['provision_id']}: missing actor or text")
            total+=1;active+=1
        check=data["current_text_cross_checks"][article]
        if (check.get("provider"),check.get("status"),check.get("edition_date_reported"))!=("ConsultantPlus","secondary_reference_only","2024-08-08"):
            raise ValueError(f"Article {article}: secondary cross-check metadata mismatch")
    if (total,active)!=(59,59): raise ValueError(f"inventory totals mismatch {total}/{active}")
    for article,expected_parts in EXPECTED_TOP.items():
        actual=[u["part"] for u in data["articles"][article] if u["node_type"]=="paragraph"]
        if actual!=expected_parts: raise ValueError(f"Article {article}: top-level numbering changed")
    for key,expected_children in EXPECTED_CHILDREN.items():
        article,parent=key.split("|")
        actual=[u["part"] for u in data["articles"][article] if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
        if actual!=expected_children: raise ValueError(f"Article {article} paragraph {parent}: child inventory changed")
    if data["numeric_models"]!=EXPECTED_NUMERIC_MODELS: raise ValueError("numeric models changed")
    if data.get("article_closing_material",{}).get("88")!=EXPECTED_CLOSING["88"]:
        raise ValueError("Article 88 signature material changed")
    if data["latest_consolidation_context"].get("affects_this_batch") is not False:
        raise ValueError("consolidation context mismatch")
    return data

def flatten(rule: dict) -> dict:
    source=rule["source"]
    return {
     "rule_id":rule["rule_id"],"act_id":rule["act_id"],"article_number":rule["article_number"],
     "article_title":rule["article_title"],"provision_id":rule["provision_id"],"parent_provision_id":rule["parent_provision_id"],
     "part_number":rule["part_number"],"node_type":rule["node_type"],"numbering_origin":rule["numbering_origin"],
     "rule_family":rule["rule_family"],"rule_kind":rule["rule_kind"],"provision_status":rule["provision_status"],
     "status":rule["status"],"source_sha256":source["sha256"],"source_path":source["source_path"],
     "source_transport_security":source["transport_security"],
     "source_server_authenticated_by_tls":"unknown" if source["server_authenticated_by_tls"] is None else str(source["server_authenticated_by_tls"]).lower(),
     "edition_date_reported":source["edition_date_reported"],"quote":rule["quote"],
     "formal_rule":json.dumps(rule["formal_rule"],ensure_ascii=False,separators=(",",":")),
     "lean_module":rule["lean"]["module"],"lean_declarations":";".join(rule["lean"]["declarations"])
    }

def make_rule(article: str,unit: dict,data: dict) -> dict:
    decl=declaration(article,unit)
    return {
     "schema_version":1,"act_id":"fz-19-2003","article_number":article,
     "article_title":data["article_titles"][article],"rule_id":rule_id(article,unit),
     "provision_id":unit["provision_id"],"parent_provision_id":unit["parent_provision_id"],
     "part_number":unit["part"],"node_type":unit["node_type"],"numbering_origin":unit["numbering_origin"],
     "rule_family":FAMILY[article],"rule_kind":unit["rule_kind"],"provision_status":unit["status"],
     "status":"provisional_formalization","source":data["source"],
     "current_text_cross_check":data["current_text_cross_checks"][article],"quote":unit["quote"],
     "formal_rule":{"actor":unit["actor"],"rule":unit["what"],"conditions":[],"exceptions":[],"deadline":""},
     "lean":{"module":"RFElectionLaw.PresidentialElection.Articles81_88","declarations":[decl]},
     "limitations":data["interpretive_limits"]
    }

def render_lean(data: dict) -> str:
    lines=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw.PresidentialElection","open RFElectionLaw.LegalNorm","",
     "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 81–88.",
     f"Source file: {data['source']['source_path']}.",
     f"Source MHTML SHA-256: {data['source']['sha256']}.",
     f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
     f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
     "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
     "The official portal raw response is not archived; these hashes identify the supplied bytes only.",
     "Full text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
     "The two unnumbered repeal clauses in Article 87 paragraph 2 have technical order IDs, not invented statutory numbers.",
     "The Article 88 signature block and appendices are not modeled as legal norms.","-/"]
    for article in ARTICLES:
        units=data["articles"][article]
        for unit in units:
            name=declaration(article,unit)
            lines += ["",f"def {name} : Norm := {{",f"  kind := .{unit['rule_kind']},",
             "  who := "+json.dumps(unit["actor"],ensure_ascii=False)+",",
             "  what := "+json.dumps(unit["what"],ensure_ascii=False)+",",
             "  quote := "+json.dumps(unit["quote"],ensure_ascii=False),"}"]
        if article in PROOFS: lines += ["",*PROOFS[article]]
        lines += ["",f"def article{article}Coverage : ArticleCoverage := {{",
         f"  articleNumber := {int(article)},",
         "  expectedProvisionIds := ["+", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units)+"],",
         "  provisions := ["]
        for index,unit in enumerate(units):
            comma="," if index<len(units)-1 else ""
            lines.append(f"    {{ id := {json.dumps(unit['provision_id'],ensure_ascii=False)}, status := .active, rules := [{declaration(article,unit)}] }}{comma}")
        lines += ["  ]","}","",f"theorem article{article}Coverage_complete : article{article}Coverage.complete = true := by decide",
         "",f"theorem article{article}Coverage_valid : article{article}Coverage.valid = true := by decide"]
    lines += ["","end RFElectionLaw.PresidentialElection",""]
    return "\n".join(lines)

def export(root: Path = ROOT) -> dict:
    data=validate(root)
    rules=[make_rule(article,unit,data) for article in ARTICLES for unit in data["articles"][article]]
    per_article={}
    for article in ARTICLES:
        units=data["articles"][article];kinds=Counter(u["rule_kind"] for u in units)
        per_article[article]={"structural_provision_count":len(units),"active_provision_count":len(units),
         "repealed_provision_count":0,"rule_count":len(units),"rule_kind_counts":dict(sorted(kinds.items()))}
    (root/"RFElectionLaw/PresidentialElection/Articles81_88.lean").write_text(render_lean(data),encoding="utf-8")
    (root/"results/presidential-articles81-88-rules.jsonl").write_text(
     "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in rules),encoding="utf-8")
    with (root/"results/presidential-articles81-88-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n");writer.writeheader()
        writer.writerows(flatten(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-19-2003","scope":data["scope"],
     "article_count":len(ARTICLES),"structural_provision_count":59,"active_provision_count":59,
     "repealed_provision_count":0,"rule_count":59,"provisional_rule_count":59,
     "articles":per_article,"source":data["source"],"current_text_cross_checks":data["current_text_cross_checks"],
     "latest_consolidation_context":data["latest_consolidation_context"],"article_structure_notes":data["article_structure_notes"],
     "article_closing_material":data["article_closing_material"],"interpretive_notes":data["interpretive_notes"],
     "numeric_models":data["numeric_models"],"interpretive_limits":data["interpretive_limits"],
     "official_raw_response_archived":False,
     "coverage_effect":"none; data/coverage.json remains locator_recorded because the user-supplied MHTML has no embedded source-origin proof"}
    (root/"results/presidential-articles81-88-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    return summary

def main() -> int:
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument("--root",type=Path,default=ROOT)
    args=parser.parse_args();summary=export(args.root)
    print(json.dumps({k:summary[k] for k in ("article_count","structural_provision_count","active_provision_count","repealed_provision_count")},ensure_ascii=False))
    return 0

if __name__=="__main__":
    raise SystemExit(main())
