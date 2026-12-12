#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 61–70."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles61_70_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = tuple(str(i) for i in range(61, 71))
EXPECTED = {"61":12,"62":21,"63":4,"64":21,"65":29,"66":18,"67":9,"68":12,"69":10,"70":10}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
HEADER = re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]*)", re.MULTILINE)
PART = re.compile(r"^(\d+)(?:<sup>(\d+(?:-\d+)?)</sup>)?\. +", re.MULTILINE)
FAMILY = {
 "61":"media_organizations_for_election_information",
 "62":"pre_election_agitation",
 "63":"agitation_period",
 "64":"general_media_access_conditions",
 "65":"broadcast_agitation_conditions",
 "66":"print_media_agitation_conditions",
 "67":"public_agitation_events",
 "68":"production_and_distribution_of_agitation_materials",
 "69":"agitation_restrictions",
 "70":"election_budget_funding",
}
ACTORS = {
 "61":"Организации телерадиовещания; редакции периодических печатных изданий; федеральный орган исполнительной власти, уполномоченный в сфере регистрации средств массовой информации; исполнительные органы субъектов Российской Федерации; органы местного самоуправления; избирательные комиссии",
 "62":"Политические партии; кандидаты; физические лица; организации средств массовой информации; избирательные комиссии; органы государственной власти; органы местного самоуправления",
 "63":"Политические партии; кандидаты; организации телерадиовещания; редакции периодических печатных и сетевых изданий; избирательные комиссии",
 "64":"Политические партии; зарегистрированные кандидаты; государственные, муниципальные и негосударственные организации телерадиовещания; редакции периодических печатных и сетевых изданий; избирательные комиссии",
 "65":"Политические партии; зарегистрированные кандидаты; общероссийские и региональные государственные организации телерадиовещания; избирательные комиссии; уполномоченные представители по финансовым вопросам",
 "66":"Политические партии; зарегистрированные кандидаты; редакции общероссийских, региональных и муниципальных государственных периодических печатных изданий; избирательные комиссии; кредитные организации",
 "67":"Государственные органы; органы местного самоуправления; политические партии; зарегистрированные кандидаты; организаторы публичных мероприятий; командиры воинских частей; избирательные комиссии",
 "68":"Политические партии; зарегистрированные кандидаты; организации и индивидуальные предприниматели, изготавливающие агитационные материалы; органы местного самоуправления; собственники объектов; избирательные комиссии",
 "69":"Политические партии; зарегистрированные кандидаты; их доверенные лица и уполномоченные представители; иные лица и организации; избирательные комиссии; правоохранительные органы; суды; федеральный орган по контролю в сфере СМИ",
 "70":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные и территориальные комиссии; федеральные органы исполнительной власти; органы государственной власти субъектов Российской Федерации; органы местного самоуправления",
}
PROOFS = {
 "62":[
  "def dumaArticle62MinimumAgitationStatementAge : Nat := 18",
  "def dumaArticle62ForeignAgentNoticeSharePercent : Nat := 15",
  "def dumaArticle62PartyProgrammePublicationLeadDays : Nat := 20",
  "theorem duma_article62_agitation_material_thresholds : (dumaArticle62MinimumAgitationStatementAge, dumaArticle62ForeignAgentNoticeSharePercent, dumaArticle62PartyProgrammePublicationLeadDays) = (18, 15, 20) := by decide",
 ],
 "63":[
  "def dumaArticle63MediaAgitationPeriodLeadDays : Nat := 28",
  "theorem duma_article63_media_agitation_period : dumaArticle63MediaAgitationPeriodLeadDays = 28 := by decide",
 ],
 "64":[
  "def dumaArticle64PriceTermsPublicationDeadlineDays : Nat := 30",
  "def dumaArticle64MediaAccountingRecordRetentionYears : Nat := 3",
  "theorem duma_article64_media_disclosure_periods : (dumaArticle64PriceTermsPublicationDeadlineDays, dumaArticle64MediaAccountingRecordRetentionYears) = (30, 3) := by decide",
 ],
 "65":[
  "def dumaArticle65NationalBroadcasterFreeAirtimeMinutesPerWorkday : Nat := 60",
  "def dumaArticle65RegionalBroadcasterFreeAirtimeMinutesPerWorkday : Nat := 30",
  "def dumaArticle65AdditionalElectionCandidateAirtimeMinutesPerWorkday : Nat := 10",
  "def dumaArticle65AirtimeCapMinutesPerPartyCandidate : Nat := 60",
  "def dumaArticle65AirtimeRefusalLeadDays : Nat := 35",
  "def dumaArticle65BroadcastLotteryLeadDays : Nat := 30",
  "def dumaArticle65BroadcastRecordRetentionMonths : Nat := 12",
  "theorem duma_article65_broadcast_agitation_thresholds : (dumaArticle65NationalBroadcasterFreeAirtimeMinutesPerWorkday, dumaArticle65RegionalBroadcasterFreeAirtimeMinutesPerWorkday, dumaArticle65AdditionalElectionCandidateAirtimeMinutesPerWorkday, dumaArticle65AirtimeCapMinutesPerPartyCandidate, dumaArticle65AirtimeRefusalLeadDays, dumaArticle65BroadcastLotteryLeadDays, dumaArticle65BroadcastRecordRetentionMonths) = (60, 30, 10, 60, 35, 30, 12) := by decide",
 ],
 "66":[
  "def dumaArticle66NationalWeeklyFreePrintSpaceMinimumPercent : Nat := 10",
  "def dumaArticle66RegionalCandidateWeeklyFreePrintSpaceMinimumPercent : Nat := 5",
  "def dumaArticle66PrintSpaceTermsPublicationDeadlineDays : Nat := 30",
  "def dumaArticle66PrintLotteryLeadDays : Nat := 30",
  "theorem duma_article66_print_agitation_thresholds : (dumaArticle66NationalWeeklyFreePrintSpaceMinimumPercent, dumaArticle66RegionalCandidateWeeklyFreePrintSpaceMinimumPercent, dumaArticle66PrintSpaceTermsPublicationDeadlineDays, dumaArticle66PrintLotteryLeadDays) = (10, 5, 30, 30) := by decide",
 ],
 "67":[
  "def dumaArticle67PublicAuthorityShareInVenueOwnerThresholdPercent : Nat := 30",
  "def dumaArticle67MilitaryUnitMeetingNoticeLeadDays : Nat := 3",
  "theorem duma_article67_public_event_thresholds : (dumaArticle67PublicAuthorityShareInVenueOwnerThresholdPercent, dumaArticle67MilitaryUnitMeetingNoticeLeadDays) = (30, 3) := by decide",
 ],
 "68":[
  "def dumaArticle68AgitationMaterialTermsPublicationDeadlineDays : Nat := 30",
  "def dumaArticle68AgitationSiteAllocationLeadDays : Nat := 30",
  "def dumaArticle68PollingRoomExcludedDistanceMeters : Nat := 50",
  "theorem duma_article68_material_distribution_thresholds : (dumaArticle68AgitationMaterialTermsPublicationDeadlineDays, dumaArticle68AgitationSiteAllocationLeadDays, dumaArticle68PollingRoomExcludedDistanceMeters) = (30, 30, 50) := by decide",
 ],
 "69":[
  "def dumaArticle69AgitationMaterialMaximumCostPercentOfSubsistenceMinimum : Nat := 2",
  "theorem duma_article69_agitation_material_cost_cap : dumaArticle69AgitationMaterialMaximumCostPercentOfSubsistenceMinimum = 2 := by decide",
 ],
 "70":[
  "def dumaArticle70FederalFundsTransferToCikDeadlineDays : Nat := 10",
  "def dumaArticle70CikFundsDistributionLeadDays : Nat := 50",
  "def dumaArticle70SubcommissionFundsDistributionLeadDays : Nat := 30",
  "def dumaArticle70UnusedFundsReturnDeadlineDays : Nat := 60",
  "theorem duma_article70_budget_distribution_deadlines : (dumaArticle70FederalFundsTransferToCikDeadlineDays, dumaArticle70CikFundsDistributionLeadDays, dumaArticle70SubcommissionFundsDistributionLeadDays, dumaArticle70UnusedFundsReturnDeadlineDays) = (10, 50, 30, 60) := by decide",
 ],
}

def strip_markup(value: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def classify(what: str) -> str:
    if re.search(r"(?:не вправе|не могут|не может|не допускается|запрещается|запрещено|не допускают)", what, re.I):
        return "prohibition"
    if re.search(r"(?:вправе|имеет право|имеют право|может быть|могут быть|свободны)", what, re.I):
        return "right"
    if re.search(r"(?:обязана|обязан|обязаны|должен|должна|должны|представляет|представляют|осуществляет|осуществляют|принимает|принимают|регистрирует|регистрируются|выдает|выдают|публикует|направляет|обеспечивает|предоставляет|должны быть|включает в себя|осуществляются за счет)", what, re.I):
        return "duty"
    if re.search(r"(?:срок|порядок|в течение|не позднее|до дня|после дня|начинается|прекращается)", what, re.I):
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
        if not parts:
            raise ValueError(f"Article {article}: numbered paragraph list missing")
        units = []
        for j, part_match in enumerate(parts):
            suffix = part_match.group(2)
            number = part_match.group(1) + (f".{suffix}" if suffix else "")
            value = body[part_match.start():parts[j+1].start() if j+1 < len(parts) else len(body)].strip()
            status = "repealed" if re.search(r"\(\s*(?:Часть\s+)?(?:утратила силу|признана утратившей силу)", value, re.I) else "active"
            units.append({
                "provision_id":f"article-{article}/paragraph-{number}",
                "part":number,
                "node_type":"paragraph",
                "status":status,
                "rule_kind":classify(value),
                "actor":ACTORS[article],
                "what":value,
                "quote":strip_markup(value)[:125],
                "technical_id":"." in number or "-" in number,
            })
        found[article] = {"title":match.group(3).strip(),"units":units,"editorial_note":editorial_note}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Articles 61–70 not all found: {sorted(found)}")
    return found

def declaration(article: str, unit: dict) -> str:
    part = unit["part"].replace(".","_").replace("-","_")
    return "dumaArticle" + article + "NormP" + part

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
        lines.append("Inserted decimal-numbered and hyphen-suffixed paragraphs are represented as separate structural IDs.")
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
    rule_part = unit["part"].replace(".","_").replace("-","_")
    return {
        "schema_version":1,
        "rule_id":f"duma-2014-art{article}-{rule_part}",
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
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-20-2014-gd","articles-61-70"):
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
    if (total,active_total,repealed_total) != (146,145,1):
        raise ValueError(f"inventory totals differ: {(total,active_total,repealed_total)}")
    if {u["provision_id"] for u in data["articles"]["65"] if u["status"] == "repealed"} != {"article-65/paragraph-11"}:
        raise ValueError("Article 65 repealed provision inventory differs")
    expected_62 = {"article-62/paragraph-9.1-1","article-62/paragraph-9.2-1","article-62/paragraph-9.2-2"}
    actual_62 = {u["provision_id"] for u in data["articles"]["62"] if "-" in u["part"]}
    if actual_62 != expected_62:
        raise ValueError(f"Article 62 hyphen-suffixed paragraphs differ: {actual_62}")
    inserted_64 = {u["provision_id"] for u in data["articles"]["64"] if u.get("technical_id")}
    if inserted_64 != {"article-64/paragraph-18.1","article-64/paragraph-18.2"}:
        raise ValueError(f"Article 64 inserted paragraph inventory differs: {inserted_64}")
    inserted_70 = {u["provision_id"] for u in data["articles"]["70"] if u.get("technical_id")}
    if inserted_70 != {"article-70/paragraph-1.1","article-70/paragraph-2.1","article-70/paragraph-3.1"}:
        raise ValueError(f"Article 70 inserted paragraph inventory differs: {inserted_70}")
    transition_expectations = {
        "62":["09.03.2021","02.05.2026"],
        "63":["05.04.2021","30.04.2021"],
        "64":["02.05.2026"],
        "65":["15.05.2024","23.05.2025"],
        "66":["15.05.2024","23.05.2025"],
        "68":["09.03.2021","20.04.2021","02.05.2026"],
        "69":["09.03.2021","29.05.2023"],
        "70":["23.05.2025"],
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
        "scope":"Federal Law No. 20-FZ, Articles 61–70","article_count":len(ARTICLES),
        "structural_provision_count":total,"active_provision_count":active_total,
        "rule_count":active_total,"provisional_rule_count":active_total,"repealed_provision_count":repealed_total,
        "article_summaries":combined_articles,
        "source_upstream_commit":data["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1":data["source"]["upstream_blob_sha1"],"edition_as_of":data["source"]["edition_as_of"],
        "official_raw_response_archived":False,"latest_consolidation_context":data["latest_consolidation_context"],
        "interpretive_notes":data["interpretive_notes"],
        "coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed",
    }
    (root/"results"/"duma-articles61-70-summary.json").write_text(json.dumps(final,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    args = parser.parse_args()
    export(args.root)

if __name__ == "__main__":
    main()
