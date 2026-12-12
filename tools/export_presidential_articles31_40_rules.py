#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 31–40."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles31_40_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = tuple(str(i) for i in range(31, 41))
EXPECTED = {"31":5,"32":8,"33":1,"34":33,"35":34,"36":16,"37":12,"38":37,"39":23,"40":3}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {
 "31":"political_party_name","32":"political_party_authorized_representatives","33":"political_party_equality",
 "34":"candidate_self_nomination","35":"political_party_candidate_nomination","36":"signature_support_for_candidate",
 "37":"candidate_registration_documents","38":"candidate_nomination_and_signature_verification",
 "39":"candidate_registration","40":"equal_candidate_status"
}
ACTORS = {
 "31":"Политические партии, выдвинувшие кандидатов; кандидаты; Центральная избирательная комиссия Российской Федерации",
 "32":"Политические партии; уполномоченные представители политических партий; Центральная избирательная комиссия Российской Федерации",
 "33":"Политические партии; кандидаты; избиратели; Центральная избирательная комиссия Российской Федерации",
 "34":"Граждане Российской Федерации; кандидаты-самовыдвиженцы; группы избирателей; уполномоченные представители групп; Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации",
 "35":"Политические партии; съезды политических партий; кандидаты; уполномоченные представители; Центральная избирательная комиссия Российской Федерации",
 "36":"Кандидаты; политические партии; избиратели; лица, собирающие подписи; избирательные комиссии",
 "37":"Кандидаты; политические партии; уполномоченные представители; Центральная избирательная комиссия Российской Федерации",
 "38":"Центральная избирательная комиссия Российской Федерации; кандидаты; политические партии; рабочие группы по проверке подписей; избиратели",
 "39":"Центральная избирательная комиссия Российской Федерации; кандидаты; политические партии; уполномоченные представители; территориальные избирательные комиссии; средства массовой информации; Верховный Суд Российской Федерации",
 "40":"Кандидаты; уполномоченные представители по финансовым вопросам; доверенные лица; Центральная избирательная комиссия Российской Федерации"
}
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
 "article-31/paragraph-3","article-34/paragraph-6/item-1","article-34/paragraph-6/item-4",
 "article-35/paragraph-5","article-35/paragraph-10","article-35/paragraph-11/item-2",
 "article-36/paragraph-11","article-38/paragraph-9","article-38/paragraph-14","article-39/paragraph-2/item-7",
}
EXPECTED_CHILDREN = {
 ("34","4"):["1","2"],("34","5"):["1","2","3"],("34","6"):["1","2","3","3¹","4","5"],("34","7¹"):["1","2"],
 ("35","6"):["1","2","3","4","5"],("35","9"):["1","2"],("35","11"):["1","2","3","4","5","6","7"],
 ("37","1"):["1","1¹","2","2¹","3","4","5"],("38","11"):[str(i) for i in range(1,15)],
 ("39","2"):["1","1¹","2","2¹","2²","3","4","5","6","7","8","9","10","11","12","13"],
}
EXPECTED_TOP_LEVEL_PARTS = {
 "31":["1","2","3","4","5"],"32":["1","2","3","4","5","6","7","8"],
 "34":["1","2","3","4","5","6","6¹","7","7¹","8","9","10","11","12","13","14","15","16","17","18"],
 "35":["1","2","3","4","5","6","7","8","9","10","11","11¹","12","13","14","15","16","17","18","19"],
 "36":["1","2","3","4","4¹","5","6","7","8","8¹","9","10","11","12","13","14"],
 "37":["1","1¹","2","3","4"],
 "38":["1","2","2¹","2²","3","3¹","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20"],
 "39":["1","2","3","4","5","6","7"],"40":["1","2","3"],
}
EXPECTED_NUMERIC_MODELS = {
 "34":{"support_group_minimum_electors":500,"support_group_meeting_notice_minimum_days":5,"support_group_registration_petition_deadline_days":20,"support_group_registration_petition_cutoff_hour_moscow":18,"support_group_registration_decision_deadline_days":5,"support_group_refusal_appeal_deadline_days":5},
 "35":{"party_nomination_decision_submission_deadline_days":25,"party_nomination_submission_cutoff_hour_moscow":18,"authorized_representatives_registration_decision_deadline_days":5,"refusal_appeal_deadline_days":5},
 "36":{"self_nomination_minimum_signatures":300000,"self_nomination_maximum_signatures_per_subject":7500,"self_nomination_maximum_signatures_abroad":7500,"party_nomination_minimum_signatures":100000,"party_nomination_maximum_signatures_per_subject":2500,"party_nomination_maximum_signatures_abroad":2500,"party_subject_distribution_threshold_numerator":1,"party_subject_distribution_threshold_denominator":3},
 "37":{"signature_submission_excess_maximum_percent":5},
 "38":{"initial_signature_verification_minimum_percent":20,"additional_signature_verification_minimum_percent":10,"additional_verification_trigger_percent":5,"registration_refusal_invalid_signatures_threshold_percent":5,"signature_protocol_copy_advance_notice_days":2,"candidate_document_defect_notice_minimum_days_before_meeting":3,"candidate_document_correction_deadline_minimum_days_before_meeting":1},
 "39":{"registration_decision_deadline_days":10,"refusal_decision_copy_deadline_hours":24,"appeal_review_deadline_days":5,"registered_candidate_media_notice_deadline_hours":48,"candidate_information_display_deadline_days_before_vote":15,"minimum_registered_candidate_threshold_review_days_before_vote":35,"additional_nomination_postponement_maximum_days":60,"candidate_criminal_record_report_deadline_hour_moscow":18,"minimum_candidate_count_threshold":2},
}
def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-19-2003","articles-31-40"):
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
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source/parser; metadata={supplied_unit.get(field)!r}; parsed={extracted[field]!r}")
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
    if (total,active_total,repealed_total)!=(172,162,10): raise ValueError("Inventory totals differ")
    repealed={u["provision_id"] for a in ARTICLES for u in data["articles"][a] if u["status"]=="repealed"}
    if repealed != EXPECTED_REPEALED: raise ValueError("repealed provision inventory changed")
    for (article,parent),expected_children in EXPECTED_CHILDREN.items():
        children=[u for u in data["articles"][article] if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
        if [u["part"] for u in children] != expected_children: raise ValueError(f"Article {article} paragraph {parent}: child list changed")
    for article,expected_parts in EXPECTED_TOP_LEVEL_PARTS.items():
        actual=[u["part"] for u in data["articles"][article] if u["node_type"]=="paragraph"]
        if actual != expected_parts: raise ValueError(f"Article {article}: inserted or top-level numbering changed")
    if data["articles"]["33"][0]["provision_id"]!="article-33/body" or data["articles"]["33"][0]["node_type"]!="article_body":
        raise ValueError("Article 33 unnumbered body node missing")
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
      "lean":{"module":"RFElectionLaw.PresidentialElection.Articles31_40","declarations":[name] if unit["status"]=="active" else []},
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
"34":[
"def article34SupportGroupMinimumElectors : Nat := 500",
"def article34SupportGroupMeetingNoticeMinimumDays : Nat := 5",
"def article34SupportGroupRegistrationPetitionDeadlineDays : Nat := 20",
"def article34SupportGroupRegistrationPetitionCutoffHourMoscow : Nat := 18",
"def article34SupportGroupRegistrationDecisionDeadlineDays : Nat := 5",
"def article34SupportGroupRefusalAppealDeadlineDays : Nat := 5",
"theorem article34_self_nomination_group_thresholds_and_deadlines : (article34SupportGroupMinimumElectors, article34SupportGroupMeetingNoticeMinimumDays, article34SupportGroupRegistrationPetitionDeadlineDays, article34SupportGroupRegistrationPetitionCutoffHourMoscow, article34SupportGroupRegistrationDecisionDeadlineDays, article34SupportGroupRefusalAppealDeadlineDays) = (500, 5, 20, 18, 5, 5) := by decide"],
"35":[
"def article35PartyNominationDecisionSubmissionDeadlineDays : Nat := 25",
"def article35PartyNominationSubmissionCutoffHourMoscow : Nat := 18",
"def article35AuthorizedRepresentativesRegistrationDecisionDeadlineDays : Nat := 5",
"def article35RefusalAppealDeadlineDays : Nat := 5",
"theorem article35_party_nomination_deadlines : (article35PartyNominationDecisionSubmissionDeadlineDays, article35PartyNominationSubmissionCutoffHourMoscow, article35AuthorizedRepresentativesRegistrationDecisionDeadlineDays, article35RefusalAppealDeadlineDays) = (25, 18, 5, 5) := by decide"],
"36":[
"def article36SelfNominationMinimumSignatures : Nat := 300000",
"def article36SelfNominationMaximumSignaturesPerSubject : Nat := 7500",
"def article36SelfNominationMaximumSignaturesAbroad : Nat := 7500",
"def article36PartyNominationMinimumSignatures : Nat := 100000",
"def article36PartyNominationMaximumSignaturesPerSubject : Nat := 2500",
"def article36PartyNominationMaximumSignaturesAbroad : Nat := 2500",
"def article36PartySubjectDistributionThresholdNumerator : Nat := 1",
"def article36PartySubjectDistributionThresholdDenominator : Nat := 3",
"theorem article36_signature_support_thresholds : (article36SelfNominationMinimumSignatures, article36SelfNominationMaximumSignaturesPerSubject, article36SelfNominationMaximumSignaturesAbroad, article36PartyNominationMinimumSignatures, article36PartyNominationMaximumSignaturesPerSubject, article36PartyNominationMaximumSignaturesAbroad, article36PartySubjectDistributionThresholdNumerator, article36PartySubjectDistributionThresholdDenominator) = (300000, 7500, 7500, 100000, 2500, 2500, 1, 3) := by decide"],
"37":["def article37SignatureSubmissionExcessMaximumPercent : Nat := 5","theorem article37_signature_submission_excess_limit : article37SignatureSubmissionExcessMaximumPercent = 5 := by decide"],
"38":[
"def article38InitialSignatureVerificationMinimumPercent : Nat := 20",
"def article38AdditionalSignatureVerificationMinimumPercent : Nat := 10",
"def article38AdditionalVerificationTriggerPercent : Nat := 5",
"def article38RegistrationRefusalInvalidSignaturesThresholdPercent : Nat := 5",
"def article38SignatureProtocolCopyAdvanceNoticeDays : Nat := 2",
"def article38CandidateDocumentDefectNoticeMinimumDaysBeforeMeeting : Nat := 3",
"def article38CandidateDocumentCorrectionDeadlineMinimumDaysBeforeMeeting : Nat := 1",
"theorem article38_signature_verification_and_document_deadlines : (article38InitialSignatureVerificationMinimumPercent, article38AdditionalSignatureVerificationMinimumPercent, article38AdditionalVerificationTriggerPercent, article38RegistrationRefusalInvalidSignaturesThresholdPercent, article38SignatureProtocolCopyAdvanceNoticeDays, article38CandidateDocumentDefectNoticeMinimumDaysBeforeMeeting, article38CandidateDocumentCorrectionDeadlineMinimumDaysBeforeMeeting) = (20, 10, 5, 5, 2, 3, 1) := by decide"],
"39":[
"def article39RegistrationDecisionDeadlineDays : Nat := 10",
"def article39RefusalDecisionCopyDeadlineHours : Nat := 24",
"def article39AppealReviewDeadlineDays : Nat := 5",
"def article39RegisteredCandidateMediaNoticeDeadlineHours : Nat := 48",
"def article39CandidateInformationDisplayDeadlineDaysBeforeVote : Nat := 15",
"def article39MinimumRegisteredCandidateThresholdReviewDaysBeforeVote : Nat := 35",
"def article39AdditionalNominationPostponementMaximumDays : Nat := 60",
"def article39CandidateCriminalRecordReportDeadlineHourMoscow : Nat := 18",
"def article39MinimumCandidateCountThreshold : Nat := 2",
"theorem article39_candidate_registration_deadlines_and_thresholds : (article39RegistrationDecisionDeadlineDays, article39RefusalDecisionCopyDeadlineHours, article39AppealReviewDeadlineDays, article39RegisteredCandidateMediaNoticeDeadlineHours, article39CandidateInformationDisplayDeadlineDaysBeforeVote, article39MinimumRegisteredCandidateThresholdReviewDaysBeforeVote, article39AdditionalNominationPostponementMaximumDays, article39CandidateCriminalRecordReportDeadlineHourMoscow, article39MinimumCandidateCountThreshold) = (10, 24, 5, 48, 15, 35, 60, 18, 2) := by decide"],
}
def render_lean(data: dict) -> str:
    lines=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw.PresidentialElection","open RFElectionLaw.LegalNorm","",
      "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 31–40.",
      f"Source file: {data['source']['source_path']}.",
      f"Source MHTML SHA-256: {data['source']['sha256']}.",
      f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
      f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
      "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
      "The official portal raw response is not archived; the hashes prove identity with supplied bytes only.",
      "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
      "Lists in articles 34, 35, 37, 38 and 39 retain parent provision IDs; inserted superscripted provision numbers are distinct nodes.",
      "Article 33 is an unnumbered body node. Repealed provisions remain visible without active Norm declarations.","-/"]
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
    (root/"RFElectionLaw/PresidentialElection/Articles31_40.lean").write_text(render_lean(data),encoding="utf-8")
    (root/"results/presidential-articles31-40-rules.jsonl").write_text(
      "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in rules),encoding="utf-8")
    with (root/"results/presidential-articles31-40-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n")
        writer.writeheader();writer.writerows(flatten(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-19-2003","scope":data["scope"],
      "article_count":len(ARTICLES),"structural_provision_count":172,"active_provision_count":162,
      "repealed_provision_count":10,"rule_count":162,"provisional_rule_count":162,
      "articles":per_article,"source":data["source"],"current_text_cross_checks":data["current_text_cross_checks"],
      "latest_consolidation_context":data["latest_consolidation_context"],"article_structure_notes":data["article_structure_notes"],
      "interpretive_notes":data["interpretive_notes"],"numeric_models":data["numeric_models"],"limits":data["limits"],
      "official_raw_response_archived":False,
      "coverage_effect":"none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin"}
    (root/"results/presidential-articles31-40-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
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
