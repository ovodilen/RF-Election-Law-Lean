#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 51–60."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles51_60_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = tuple(str(i) for i in range(51, 61))
EXPECTED = {"51":31,"52":29,"53":18,"54":9,"55":13,"56":14,"57":12,"58":17,"59":11,"60":11}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {"51":"general_campaign_media_conditions","52":"television_and_radio_campaigning","53":"print_media_campaigning","54":"public_campaign_events","55":"campaign_materials","56":"campaign_restrictions","57":"election_budget_funding","58":"candidate_election_funds","59":"financial_authorized_representatives","60":"special_election_accounts"}
ACTORS = {"51":"Зарегистрированные кандидаты; политические партии, выдвинувшие зарегистрированных кандидатов; организации телерадиовещания; редакции периодических печатных и сетевых изданий; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации","52":"Зарегистрированные кандидаты; политические партии; общероссийские и региональные государственные организации телерадиовещания; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; филиалы ПАО «Сбербанк России»","53":"Зарегистрированные кандидаты; политические партии; редакции государственных и муниципальных периодических печатных изданий; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; филиалы ПАО «Сбербанк России»","54":"Зарегистрированные кандидаты; политические партии; собственники и владельцы помещений; органы местного самоуправления; командиры воинских частей; избирательные комиссии субъектов Российской Федерации и территориальные избирательные комиссии","55":"Зарегистрированные кандидаты; изготовители и распространители агитационных материалов; органы местного самоуправления; собственники и владельцы объектов; организации средств массовой информации; избирательные комиссии","56":"Кандидаты; доверенные лица; уполномоченные представители по финансовым вопросам; политические партии; иные лица и организации; избиратели; организации средств массовой информации","57":"Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; территориальные избирательные комиссии; федеральные органы исполнительной власти; федеральный бюджет","58":"Кандидаты; политические партии; граждане и юридические лица — жертвователи; некоммерческие организации; Центральная избирательная комиссия Российской Федерации; банки","59":"Кандидаты; уполномоченные представители по финансовым вопросам; Центральная избирательная комиссия Российской Федерации; филиалы ПАО «Сбербанк России»","60":"Кандидаты; Центральная избирательная комиссия Российской Федерации; филиалы ПАО «Сбербанк России»"}

HEADER = re.compile(r"^Статья\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\.\s*|\s+)(.*)$", re.I)
PART = re.compile(r"^(\d+(?:\.\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-[0-9⁰¹²³⁴⁵⁶⁷⁸⁹]+)*)\.\s+")
ITEM = re.compile(r"^(\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*)\)\s+")
CHAPTER = re.compile(r"^ГЛАВА\s+", re.I)
HEADING_NOTE = re.compile(r"^\(Наименование(?:\s|$)", re.I)
EDITORIAL = re.compile(r"^\((?:Дополнение|В редакции|Статья(?:\s|$)|Утратил|Утратила|Утратило|Пункт(?:\s|$)|Часть(?:\s|$))", re.I)

def classify(text: str) -> str:
    if re.search(r"(?:не допускается|не могут|не вправе|не имеет права|запрещается|не может)", text, re.I): return "prohibition"
    if re.search(r"(?:обязаны|обязан|должны|должен|подлежит)", text, re.I): return "duty"
    if re.search(r"(?:имеет право|вправе|право присутствовать|право быть)", text, re.I): return "right"
    if re.search(r"(?:назначает|принимает решение|определяет|устанавливает|может быть сформирован|формирует|может образовываться)", text, re.I): return "power"
    if re.search(r"(?:не позднее|не ранее|в течение|со дня|дней|часов|месяц|срок|до дня)", text, re.I): return "procedure"
    if re.search(r"(?:осуществляются|проводятся|составляют|является|используется|производится)", text, re.I): return "effect"
    return "other"

def part_code(value: str) -> str:
    superscript = {char: f"_{digit}" for digit, char in enumerate("⁰¹²³⁴⁵⁶⁷⁸⁹")}
    return "".join(superscript.get(char, "_" if char in ".-" else char) for char in value)

def declaration(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body": return f"article{article}NormBody"
    if unit["node_type"] == "list_item":
        parent_part = unit["parent_provision_id"].split("paragraph-", 1)[1]
        return f"article{article}NormP{part_code(parent_part)}Item{part_code(unit['part'])}"
    return f"article{article}NormP{part_code(unit['part'])}"

def rule_id(article: str, unit: dict) -> str:
    if unit["node_type"] == "article_body": return f"fz-19-2003-art{article}-body"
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
    if len(html_parts) != 1: raise ValueError(f"expected exactly one text/html MIME part, got {len(html_parts)}")
    part = html_parts[0]
    html_bytes = part.get_payload(decode=True)
    if html_bytes is None: raise ValueError("HTML payload cannot be decoded")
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
        if article not in ARTICLES: continue
        end = headings[index + 1][0] if index + 1 < len(headings) else len(blocks)
        segment = [block["text"] for block in blocks[start + 1:end] if not CHAPTER.match(block["text"])]
        units, notes = [], []
        heading_note, current, parent = "", None, None
        for value in segment:
            if HEADING_NOTE.match(value):
                heading_note = value
                continue
            if EDITORIAL.match(value):
                notes.append(value)
                continue
            part = PART.match(value)
            if part:
                number, tail = part.group(1), value[part.end():].strip()
                current = {
                    "provision_id": f"article-{article}/paragraph-{number}", "parent_provision_id": None,
                    "part": number, "node_type": "paragraph", "status": "repealed" if is_repealed_tail(tail) else "active",
                    "rule_kind": classify(value), "actor": ACTORS[article], "what": value,
                    "quote": value[:160], "technical_id": False,
                }
                units.append(current)
                parent = current if has_list_chapeau_colon(value) else None
                continue
            item = ITEM.match(value)
            if item and parent is not None:
                tail = value[item.end():].strip()
                units.append({
                    "provision_id": f"{parent['provision_id']}/item-{item.group(1)}",
                    "parent_provision_id": parent["provision_id"], "part": item.group(1),
                    "node_type": "list_item", "status": "repealed" if is_repealed_tail(tail) else "active",
                    "rule_kind": classify(value), "actor": ACTORS[article], "what": value,
                    "quote": value[:160], "technical_id": False,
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
    if set(found) != set(ARTICLES): raise ValueError(f"Article set mismatch: {sorted(found)}")
    return found

EXPECTED_REPEALED = {
 "article-52/paragraph-2",
 "article-53/paragraph-2",
 "article-55/paragraph-4",
 "article-55/paragraph-12",
 "article-57/paragraph-4",
 "article-57/paragraph-5",
 "article-57/paragraph-9",
 "article-58/paragraph-5",
}
EXPECTED_CHILDREN = {
 ("51","2¹"):["1","2","3"],
 ("51","9"):["1","2"],
 ("51","10"):["1","2","3","4","5"],
 ("51","11"):["1","2"],
 ("51","13¹"):["1","2"],
 ("56","5²"):["1","2","3","4"],
 ("58","2"):["1","2","3"],
 ("58","7"):["1","2","3"],
 ("59","2"):["1","2","3","4","5"],
}
EXPECTED_TOP_LEVEL_PARTS = {
 "51": [
  "1",
  "2",
  "2¹",
  "2²",
  "3",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "10",
  "11",
  "12",
  "13",
  "13¹",
  "14"
 ],
 "52": [
  "1",
  "2",
  "3",
  "3¹",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "9¹",
  "9²",
  "10",
  "11",
  "12",
  "13",
  "14",
  "15",
  "16",
  "17",
  "18",
  "19",
  "20",
  "21",
  "22",
  "23",
  "24",
  "25",
  "26"
 ],
 "53": [
  "1",
  "2",
  "3",
  "3¹",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "10",
  "11",
  "12",
  "13",
  "14",
  "15",
  "16",
  "17"
 ],
 "54": [
  "1",
  "2",
  "3",
  "4",
  "4¹",
  "5",
  "6",
  "7",
  "8"
 ],
 "55": [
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
  "12",
  "13"
 ],
 "56": [
  "1",
  "2",
  "3",
  "4",
  "5",
  "5¹",
  "5²",
  "6",
  "7",
  "8"
 ],
 "57": [
  "1",
  "1¹",
  "2",
  "2¹",
  "3",
  "4",
  "5",
  "6",
  "6¹",
  "7",
  "8",
  "9"
 ],
 "58": [
  "1",
  "2",
  "3",
  "4",
  "5",
  "6",
  "6¹",
  "7",
  "8",
  "9",
  "10"
 ],
 "59": [
  "1",
  "2",
  "3",
  "4",
  "5",
  "6"
 ],
 "60": [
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
  "11"
 ]
}
EXPECTED_NUMERIC_MODELS = {
 "51": {
  "previous_presidential_vote_threshold_percent": 2,
  "media_registration_minimum_years_before_election": 1,
  "media_rates_publication_deadline_days_after_call": 30,
  "media_accounting_data_submission_deadline_days_after_vote": 10,
  "media_documents_retention_minimum_years_after_vote": 3
 },
 "52": {
  "national_state_broadcaster_minimum_daily_airtime_minutes": 60,
  "regional_state_broadcaster_minimum_daily_airtime_minutes": 30,
  "low_broadcast_daily_time_threshold_minutes": 120,
  "low_broadcast_airtime_share_numerator": 1,
  "low_broadcast_airtime_share_denominator": 4,
  "party_airtime_share_numerator": 1,
  "party_airtime_share_denominator": 3,
  "candidate_joint_airtime_share_numerator": 1,
  "candidate_joint_airtime_share_denominator": 2,
  "repeat_vote_joint_airtime_share_numerator": 2,
  "repeat_vote_joint_airtime_share_denominator": 3,
  "remaining_airtime_distribution_deadline_days_before_vote": 30,
  "candidate_joint_event_withdrawal_notice_deadline_days": 5,
  "candidate_airtime_payment_deadline_days_before_broadcast": 2,
  "bank_transfer_maximum_working_days": 3,
  "broadcast_campaign_recording_retention_months_after_results": 12
 },
 "53": {
  "national_state_print_media_minimum_weekly_area_percent": 5,
  "candidate_print_area_share_numerator": 1,
  "candidate_print_area_share_denominator": 2,
  "party_print_area_share_numerator": 1,
  "party_print_area_share_denominator": 2,
  "print_lottery_deadline_days_before_vote": 30,
  "print_area_withdrawal_notice_deadline_days_before_publication": 5,
  "print_area_payment_deadline_days_before_publication": 2,
  "repeat_vote_print_area_payment_deadline_days_before_publication": 1,
  "bank_transfer_maximum_working_days": 3
 },
 "54": {
  "premises_notice_publication_deadline_days": 2,
  "premises_application_review_deadline_days": 3,
  "other_candidates_meeting_notice_deadline_days": 3
 },
 "55": {
  "campaign_material_sites_deadline_days_before_vote": 30,
  "state_owned_asset_capital_share_threshold_percent": 30,
  "manufacturer_rate_publication_deadline_days_after_call": 30
 },
 "56": {
  "campaign_material_unit_cost_cap_percent_of_subsistence_minimum": 2
 },
 "57": {
  "federal_election_funds_transfer_deadline_days_after_call": 10,
  "cec_distribution_deadline_days_before_vote": 50,
  "regional_commission_distribution_deadline_days_before_vote": 30,
  "unspent_funds_return_deadline_days_after_report": 60
 },
 "58": {
  "candidate_own_funds_maximum_percent": 10,
  "self_nominated_candidate_own_funds_maximum_percent": 15,
  "nominating_party_funds_maximum_percent": 50,
  "individual_donation_maximum_percent_tenths": 15,
  "legal_entity_donation_maximum_percent": 7,
  "candidate_fund_spending_cap_rubles": 400000000,
  "repeat_vote_candidate_fund_spending_cap_rubles": 500000000,
  "additional_nomination_spending_multiplier_numerator": 3,
  "additional_nomination_spending_multiplier_denominator": 2
 },
 "59": {
  "financial_representative_mandate_expiry_days_after_vote": 90
 },
 "60": {}
}

def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-19-2003","articles-51-60"):
        raise ValueError("metadata version mismatch")
    manifest, blocks = read_source(root)
    source = data["source"]
    fingerprint = (source.get("sha256"),source.get("byte_length"),source.get("html_payload_sha256"),source.get("html_payload_byte_length"))
    expected = (manifest["source_sha256"],manifest["source_byte_length"],manifest["html_payload_sha256"],manifest["html_payload_byte_length"])
    if fingerprint != expected or source.get("source_path") != SOURCE: raise ValueError("metadata source fingerprint mismatch")
    if source.get("transport_security") != "unknown" or source.get("server_authenticated_by_tls") is not None:
        raise ValueError("source origin must remain explicitly unknown")
    if source.get("official_raw_response_archived") is not False or source.get("reported_provenance") != "origin_not_embedded_in_upload":
        raise ValueError("must not claim an authenticated official source capture")
    parsed = extract_articles(blocks)
    total = active_total = repealed_total = 0
    for article in ARTICLES:
        actual, supplied = parsed[article], data["articles"].get(article, [])
        if len(actual["units"]) != EXPECTED[article] or len(supplied) != EXPECTED[article]:
            raise ValueError(f"Article {article}: provision count mismatch")
        if data["article_counts"].get(article) != EXPECTED[article] or data["article_titles"].get(article) != actual["title"]:
            raise ValueError(f"Article {article}: count or title differs from source")
        if data.get("article_heading_notes",{}).get(article,"") != actual["heading_note"]:
            raise ValueError(f"Article {article}: heading note differs from source")
        if data.get("article_editorial_notes",{}).get(article,[]) != actual["editorial_notes"]:
            raise ValueError(f"Article {article}: editorial notes differ from source")
        for supplied_unit, extracted in zip(supplied,actual["units"],strict=True):
            for field in ("provision_id","parent_provision_id","part","node_type","status","rule_kind","actor","what","quote","technical_id"):
                if supplied_unit.get(field) != extracted[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser")
            if supplied_unit["status"] not in ("active","repealed") or supplied_unit["rule_kind"] not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status or NormKind")
            if supplied_unit["status"] == "active" and not supplied_unit.get("actor","").strip():
                raise ValueError(f"{supplied_unit['provision_id']}: active actor annotation missing")
            total += 1
            active_total += supplied_unit["status"] == "active"
            repealed_total += supplied_unit["status"] == "repealed"
        check=data["current_text_cross_checks"][article]
        if (check.get("provider"),check.get("status"),check.get("edition_date_reported")) != ("ConsultantPlus","secondary_reference_only","2024-08-08"):
            raise ValueError(f"Article {article}: secondary cross-check metadata mismatch")
    if (total,active_total,repealed_total)!=(165,157,8): raise ValueError("Inventory totals differ")
    repealed={u["provision_id"] for a in ARTICLES for u in data["articles"][a] if u["status"]=="repealed"}
    if repealed != EXPECTED_REPEALED: raise ValueError("repealed provision inventory changed")
    for (article,parent),expected_children in EXPECTED_CHILDREN.items():
        children=[u for u in data["articles"][article] if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
        if [u["part"] for u in children] != expected_children: raise ValueError(f"Article {article} paragraph {parent}: child list changed")
    for article,expected_parts in EXPECTED_TOP_LEVEL_PARTS.items():
        actual=[u["part"] for u in data["articles"][article] if u["node_type"]=="paragraph"]
        if actual != expected_parts: raise ValueError(f"Article {article}: inserted or top-level numbering changed")
    if any(unit["node_type"]=="article_body" for article in ARTICLES for unit in data["articles"][article]):
        raise ValueError("Articles 51–60 must retain numbered paragraph/list structure")
    if data["numeric_models"] != EXPECTED_NUMERIC_MODELS: raise ValueError("numeric model constants changed")
    context=data["latest_consolidation_context"]
    if not context.get("secondary_sources") or context.get("affects_this_batch") is not False:
        raise ValueError("consolidation context metadata mismatch")
    return data

def make_rule(article: str, unit: dict, data: dict) -> dict:
    name=declaration(article,unit)
    return {
      "schema_version":1,"act_id":"fz-19-2003","article_number":article,
      "article_title":data["article_titles"][article],"rule_id":rule_id(article,unit),
      "provision_id":unit["provision_id"],"parent_provision_id":unit["parent_provision_id"],
      "part_number":unit["part"],"node_type":unit["node_type"],"rule_family":FAMILY[article],
      "rule_kind":unit["rule_kind"],"provision_status":unit["status"],
      "status":"provisional_formalization","source":data["source"],
      "current_text_cross_check":data["current_text_cross_checks"][article],"quote":unit["quote"],
      "formal_rule":{"actor":unit["actor"],"rule":unit["what"],"conditions":[],"exceptions":[],"deadline":""},
      "lean":{"module":"RFElectionLaw.PresidentialElection.Articles51_60","declarations":[name] if unit["status"]=="active" else []},
      "limitations":data["limits"],
    }

def flatten(rule: dict) -> dict:
    source=rule["source"]
    return {
      "rule_id":rule["rule_id"],"act_id":rule["act_id"],"article_number":rule["article_number"],
      "article_title":rule["article_title"],"provision_id":rule["provision_id"],
      "parent_provision_id":rule["parent_provision_id"],"part_number":rule["part_number"],
      "node_type":rule["node_type"],"rule_family":rule["rule_family"],"rule_kind":rule["rule_kind"],
      "provision_status":rule["provision_status"],"status":rule["status"],
      "source_sha256":source["sha256"],"source_path":source["source_path"],
      "source_transport_security":source["transport_security"],
      "source_server_authenticated_by_tls":"unknown" if source["server_authenticated_by_tls"] is None else str(source["server_authenticated_by_tls"]).lower(),
      "edition_date_reported":source["edition_date_reported"],"quote":rule["quote"],
      "formal_rule":json.dumps(rule["formal_rule"],ensure_ascii=False,separators=(",",":")),
      "lean_module":rule["lean"]["module"],"lean_declarations":";".join(rule["lean"]["declarations"]),
    }

PROOFS = {
  "51": [
    "def article51PreviousPresidentialVoteThresholdPercent : Nat := 2",
    "def article51MediaRegistrationMinimumYearsBeforeElection : Nat := 1",
    "def article51MediaRatesPublicationDeadlineDaysAfterCall : Nat := 30",
    "def article51MediaAccountingDataSubmissionDeadlineDaysAfterVote : Nat := 10",
    "def article51MediaDocumentsRetentionMinimumYearsAfterVote : Nat := 3",
    "theorem article51_numeric_constants : (article51PreviousPresidentialVoteThresholdPercent, article51MediaRegistrationMinimumYearsBeforeElection, article51MediaRatesPublicationDeadlineDaysAfterCall, article51MediaAccountingDataSubmissionDeadlineDaysAfterVote, article51MediaDocumentsRetentionMinimumYearsAfterVote) = (2, 1, 30, 10, 3) := by decide"
  ],
  "52": [
    "def article52NationalStateBroadcasterMinimumDailyAirtimeMinutes : Nat := 60",
    "def article52RegionalStateBroadcasterMinimumDailyAirtimeMinutes : Nat := 30",
    "def article52LowBroadcastDailyTimeThresholdMinutes : Nat := 120",
    "def article52LowBroadcastAirtimeShareNumerator : Nat := 1",
    "def article52LowBroadcastAirtimeShareDenominator : Nat := 4",
    "def article52PartyAirtimeShareNumerator : Nat := 1",
    "def article52PartyAirtimeShareDenominator : Nat := 3",
    "def article52CandidateJointAirtimeShareNumerator : Nat := 1",
    "def article52CandidateJointAirtimeShareDenominator : Nat := 2",
    "def article52RepeatVoteJointAirtimeShareNumerator : Nat := 2",
    "def article52RepeatVoteJointAirtimeShareDenominator : Nat := 3",
    "def article52RemainingAirtimeDistributionDeadlineDaysBeforeVote : Nat := 30",
    "def article52CandidateJointEventWithdrawalNoticeDeadlineDays : Nat := 5",
    "def article52CandidateAirtimePaymentDeadlineDaysBeforeBroadcast : Nat := 2",
    "def article52BankTransferMaximumWorkingDays : Nat := 3",
    "def article52BroadcastCampaignRecordingRetentionMonthsAfterResults : Nat := 12",
    "theorem article52_numeric_constants : (article52NationalStateBroadcasterMinimumDailyAirtimeMinutes, article52RegionalStateBroadcasterMinimumDailyAirtimeMinutes, article52LowBroadcastDailyTimeThresholdMinutes, article52LowBroadcastAirtimeShareNumerator, article52LowBroadcastAirtimeShareDenominator, article52PartyAirtimeShareNumerator, article52PartyAirtimeShareDenominator, article52CandidateJointAirtimeShareNumerator, article52CandidateJointAirtimeShareDenominator, article52RepeatVoteJointAirtimeShareNumerator, article52RepeatVoteJointAirtimeShareDenominator, article52RemainingAirtimeDistributionDeadlineDaysBeforeVote, article52CandidateJointEventWithdrawalNoticeDeadlineDays, article52CandidateAirtimePaymentDeadlineDaysBeforeBroadcast, article52BankTransferMaximumWorkingDays, article52BroadcastCampaignRecordingRetentionMonthsAfterResults) = (60, 30, 120, 1, 4, 1, 3, 1, 2, 2, 3, 30, 5, 2, 3, 12) := by decide"
  ],
  "53": [
    "def article53NationalStatePrintMediaMinimumWeeklyAreaPercent : Nat := 5",
    "def article53CandidatePrintAreaShareNumerator : Nat := 1",
    "def article53CandidatePrintAreaShareDenominator : Nat := 2",
    "def article53PartyPrintAreaShareNumerator : Nat := 1",
    "def article53PartyPrintAreaShareDenominator : Nat := 2",
    "def article53PrintLotteryDeadlineDaysBeforeVote : Nat := 30",
    "def article53PrintAreaWithdrawalNoticeDeadlineDaysBeforePublication : Nat := 5",
    "def article53PrintAreaPaymentDeadlineDaysBeforePublication : Nat := 2",
    "def article53RepeatVotePrintAreaPaymentDeadlineDaysBeforePublication : Nat := 1",
    "def article53BankTransferMaximumWorkingDays : Nat := 3",
    "theorem article53_numeric_constants : (article53NationalStatePrintMediaMinimumWeeklyAreaPercent, article53CandidatePrintAreaShareNumerator, article53CandidatePrintAreaShareDenominator, article53PartyPrintAreaShareNumerator, article53PartyPrintAreaShareDenominator, article53PrintLotteryDeadlineDaysBeforeVote, article53PrintAreaWithdrawalNoticeDeadlineDaysBeforePublication, article53PrintAreaPaymentDeadlineDaysBeforePublication, article53RepeatVotePrintAreaPaymentDeadlineDaysBeforePublication, article53BankTransferMaximumWorkingDays) = (5, 1, 2, 1, 2, 30, 5, 2, 1, 3) := by decide"
  ],
  "54": [
    "def article54PremisesNoticePublicationDeadlineDays : Nat := 2",
    "def article54PremisesApplicationReviewDeadlineDays : Nat := 3",
    "def article54OtherCandidatesMeetingNoticeDeadlineDays : Nat := 3",
    "theorem article54_numeric_constants : (article54PremisesNoticePublicationDeadlineDays, article54PremisesApplicationReviewDeadlineDays, article54OtherCandidatesMeetingNoticeDeadlineDays) = (2, 3, 3) := by decide"
  ],
  "55": [
    "def article55CampaignMaterialSitesDeadlineDaysBeforeVote : Nat := 30",
    "def article55StateOwnedAssetCapitalShareThresholdPercent : Nat := 30",
    "def article55ManufacturerRatePublicationDeadlineDaysAfterCall : Nat := 30",
    "theorem article55_numeric_constants : (article55CampaignMaterialSitesDeadlineDaysBeforeVote, article55StateOwnedAssetCapitalShareThresholdPercent, article55ManufacturerRatePublicationDeadlineDaysAfterCall) = (30, 30, 30) := by decide"
  ],
  "56": [
    "def article56CampaignMaterialUnitCostCapPercentOfSubsistenceMinimum : Nat := 2",
    "theorem article56_numeric_constants : article56CampaignMaterialUnitCostCapPercentOfSubsistenceMinimum = 2 := by decide"
  ],
  "57": [
    "def article57FederalElectionFundsTransferDeadlineDaysAfterCall : Nat := 10",
    "def article57CecDistributionDeadlineDaysBeforeVote : Nat := 50",
    "def article57RegionalCommissionDistributionDeadlineDaysBeforeVote : Nat := 30",
    "def article57UnspentFundsReturnDeadlineDaysAfterReport : Nat := 60",
    "theorem article57_numeric_constants : (article57FederalElectionFundsTransferDeadlineDaysAfterCall, article57CecDistributionDeadlineDaysBeforeVote, article57RegionalCommissionDistributionDeadlineDaysBeforeVote, article57UnspentFundsReturnDeadlineDaysAfterReport) = (10, 50, 30, 60) := by decide"
  ],
  "58": [
    "def article58CandidateOwnFundsMaximumPercent : Nat := 10",
    "def article58SelfNominatedCandidateOwnFundsMaximumPercent : Nat := 15",
    "def article58NominatingPartyFundsMaximumPercent : Nat := 50",
    "def article58IndividualDonationMaximumPercentTenths : Nat := 15",
    "def article58LegalEntityDonationMaximumPercent : Nat := 7",
    "def article58CandidateFundSpendingCapRubles : Nat := 400000000",
    "def article58RepeatVoteCandidateFundSpendingCapRubles : Nat := 500000000",
    "def article58AdditionalNominationSpendingMultiplierNumerator : Nat := 3",
    "def article58AdditionalNominationSpendingMultiplierDenominator : Nat := 2",
    "theorem article58_numeric_constants : (article58CandidateOwnFundsMaximumPercent, article58SelfNominatedCandidateOwnFundsMaximumPercent, article58NominatingPartyFundsMaximumPercent, article58IndividualDonationMaximumPercentTenths, article58LegalEntityDonationMaximumPercent, article58CandidateFundSpendingCapRubles, article58RepeatVoteCandidateFundSpendingCapRubles, article58AdditionalNominationSpendingMultiplierNumerator, article58AdditionalNominationSpendingMultiplierDenominator) = (10, 15, 50, 15, 7, 400000000, 500000000, 3, 2) := by decide"
  ],
  "59": [
    "def article59FinancialRepresentativeMandateExpiryDaysAfterVote : Nat := 90",
    "theorem article59_numeric_constants : article59FinancialRepresentativeMandateExpiryDaysAfterVote = 90 := by decide"
  ]
}

def render_lean(data: dict) -> str:
    lines=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw.PresidentialElection","open RFElectionLaw.LegalNorm","",
      "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 51–60.",
      f"Source file: {data['source']['source_path']}.",
      f"Source MHTML SHA-256: {data['source']['sha256']}.",
      f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
      f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
      "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
      "The official portal raw response is not archived; the hashes prove identity with supplied bytes only.",
      "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
      "Lists in articles 51, 56, 58 and 59 retain parent provision IDs; inserted superscripted provision numbers are distinct nodes.",
      "Repealed provisions remain visible without active Norm declarations.","-/"]
    for article in ARTICLES:
        units=data["articles"][article]
        for unit in units:
            if unit["status"]!="active": continue
            lines += ["",f"def {declaration(article,unit)} : Norm := {{",
              f"  kind := .{unit['rule_kind']},",
              "  who := "+json.dumps(unit["actor"],ensure_ascii=False)+",",
              "  what := "+json.dumps(unit["what"],ensure_ascii=False)+",",
              "  quote := "+json.dumps(unit["quote"],ensure_ascii=False),"}"]
        if article in PROOFS: lines += ["",*PROOFS[article]]
        lines += ["",f"def article{article}Coverage : ArticleCoverage := {{",
          f"  articleNumber := {int(article)},",
          "  expectedProvisionIds := ["+", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units)+"],",
          "  provisions := ["]
        for index,unit in enumerate(units):
            norms=f"[{declaration(article,unit)}]" if unit["status"]=="active" else "[]"
            comma="," if index<len(units)-1 else ""
            lines.append(f"    {{ id := {json.dumps(unit['provision_id'],ensure_ascii=False)}, status := .{unit['status']}, rules := {norms} }}{comma}")
        lines += ["  ]","}","",f"theorem article{article}Coverage_complete : article{article}Coverage.complete = true := by decide","",f"theorem article{article}Coverage_valid : article{article}Coverage.valid = true := by decide"]
    lines += ["","end RFElectionLaw.PresidentialElection",""]
    return "\n".join(lines)

def export(root: Path = ROOT) -> dict:
    data=validate(root)
    rules=[make_rule(article,unit,data) for article in ARTICLES for unit in data["articles"][article]]
    per_article={}
    for article in ARTICLES:
        units=data["articles"][article]
        active=[u for u in units if u["status"]=="active"]
        kinds=Counter(u["rule_kind"] for u in active)
        per_article[article]={"structural_provision_count":len(units),"active_provision_count":len(active),
          "repealed_provision_count":len(units)-len(active),"rule_count":len(active),"rule_kind_counts":dict(sorted(kinds.items()))}
    (root/"RFElectionLaw/PresidentialElection/Articles51_60.lean").write_text(render_lean(data),encoding="utf-8")
    (root/"results/presidential-articles51-60-rules.jsonl").write_text(
      "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in rules),encoding="utf-8")
    with (root/"results/presidential-articles51-60-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n")
        writer.writeheader();writer.writerows(flatten(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-19-2003","scope":data["scope"],
      "article_count":len(ARTICLES),"structural_provision_count":165,"active_provision_count":157,
      "repealed_provision_count":8,"rule_count":157,"provisional_rule_count":157,
      "articles":per_article,"source":data["source"],"current_text_cross_checks":data["current_text_cross_checks"],
      "latest_consolidation_context":data["latest_consolidation_context"],"article_structure_notes":data["article_structure_notes"],
      "interpretive_notes":data["interpretive_notes"],"numeric_models":data["numeric_models"],"limits":data["limits"],
      "official_raw_response_archived":False,
      "coverage_effect":"none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin"}
    (root/"results/presidential-articles51-60-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    return summary

def main() -> int:
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    args=parser.parse_args()
    summary=export(args.root)
    print(json.dumps({key:summary[key] for key in ("article_count","structural_provision_count","active_provision_count","repealed_provision_count")},ensure_ascii=False))
    return 0

if __name__=="__main__":
    raise SystemExit(main())
