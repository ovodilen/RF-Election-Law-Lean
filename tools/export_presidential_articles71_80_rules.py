#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 71–80."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles71_80_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = ["71","72","73","74","75","76","77","78","79","80"]
EXPECTED = {"71":25,"72":15,"73":46,"74":26,"75":24,"76":29,"77":5,"78":5,"79":5,"80":10}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","article_number","source_article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {
  "71": "off_premises_voting",
  "72": "precinct_voting_protocol",
  "73": "precinct_vote_counting",
  "74": "territorial_vote_tabulation",
  "75": "regional_vote_tabulation",
  "76": "presidential_election_results",
  "77": "runoff_voting",
  "78": "repeat_presidential_election",
  "79": "publication_of_voting_results",
  "80": "gas_vybory_use"
}
ACTORS = {
  "71": "Участковые избирательные комиссии; территориальные избирательные комиссии; избиратели; наблюдатели; члены избирательных комиссий с правом решающего голоса; лица, содействующие передаче обращений",
  "72": "Участковые избирательные комиссии; председатель, заместитель председателя, секретарь и члены участковой комиссии; наблюдатели; зарегистрированные кандидаты; избиратели",
  "73": "Участковые избирательные комиссии; председатель, заместитель председателя, секретарь и члены участковой комиссии; наблюдатели; зарегистрированные кандидаты; территориальные и вышестоящие избирательные комиссии",
  "74": "Территориальные избирательные комиссии; участковые избирательные комиссии; избирательные комиссии субъектов Российской Федерации; члены комиссий; наблюдатели; зарегистрированные кандидаты",
  "75": "Избирательные комиссии субъектов Российской Федерации; территориальные избирательные комиссии; Центральная избирательная комиссия Российской Федерации; члены комиссий; наблюдатели; зарегистрированные кандидаты",
  "76": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; территориальные избирательные комиссии; Совет Федерации Федерального Собрания Российской Федерации; зарегистрированные кандидаты; избиратели",
  "77": "Центральная избирательная комиссия Российской Федерации; зарегистрированные кандидаты; кандидаты, получившие наибольшее число голосов; избиратели",
  "78": "Совет Федерации Федерального Собрания Российской Федерации; Центральная избирательная комиссия Российской Федерации; избирательные комиссии; зарегистрированные кандидаты",
  "79": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; территориальные и участковые избирательные комиссии; избиратели; иностранные (международные) наблюдатели; представители средств массовой информации; общедоступные библиотеки",
  "80": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; члены комиссий с правом решающего и совещательного голоса; наблюдатели; группы контроля; пользователи сети Интернет"
}
EXPECTED_REPEALED = set(["article-72/paragraph-4","article-73/paragraph-5/item-5","article-73/paragraph-5/item-6","article-73/paragraph-5/item-7","article-73/paragraph-6/item-5","article-73/paragraph-6/item-6","article-73/paragraph-6/item-7","article-73/paragraph-6¹","article-74/paragraph-7/item-4","article-74/paragraph-9/item-3","article-75/paragraph-6/item-5","article-75/paragraph-8/item-3","article-76/paragraph-2/item-5¹","article-76/paragraph-2/item-9","article-76/paragraph-4/item-1","article-80/paragraph-5"])
EXPECTED_CHILDREN = {"71|7":["1","2","3"],"71|7¹":["1","2","3","4"],"72|2":["1","2","3","4","5","6","7","8","9"],"73|5":["1","2","3","4","5","6","7"],"73|6":["1","2","3","4","5","6","7"],"74|7":["1","2","2¹","3","4"],"74|9":["1","2","3"],"75|6":["1","2","3","4","5"],"75|8":["1","2","3"],"76|2":["1","2","3","4","5","5¹","6","7","8","9"],"76|4":["1","2","3","4"],"76|5":["1","2","3"]}
EXPECTED_TOP_LEVEL_PARTS = {
  "71": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "7¹",
    "8",
    "9",
    "10",
    "10¹",
    "11",
    "12",
    "13",
    "14",
    "15",
    "16"
  ],
  "72": [
    "1",
    "1¹",
    "2",
    "3",
    "4",
    "5"
  ],
  "73": [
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
    "26",
    "27",
    "28",
    "29",
    "30",
    "31"
  ],
  "74": [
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
    "13",
    "14",
    "15",
    "16",
    "17",
    "18"
  ],
  "75": [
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
    "13",
    "14",
    "15",
    "16"
  ],
  "76": [
    "1",
    "2",
    "2¹",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10",
    "11"
  ],
  "77": [
    "1",
    "2",
    "3",
    "4",
    "5"
  ],
  "78": [
    "1",
    "2",
    "3",
    "4",
    "5"
  ],
  "79": [
    "1",
    "2",
    "3",
    "4",
    "5"
  ],
  "80": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10"
  ]
}
EXPECTED_NUMERIC_MODELS = {
  "71": {
    "voter_request_submission_window_days_before_vote": 10,
    "voter_request_latest_submission_hours_before_close": 6,
    "commission_notice_before_offsite_departure_minutes": 30,
    "portable_box_tier_1_voter_boundary": 501,
    "portable_box_tier_1_box_count": 1,
    "portable_box_tier_2_voter_boundary": 1001,
    "portable_box_tier_2_box_count": 2,
    "portable_box_tier_3_voter_threshold": 1001,
    "portable_box_tier_3_box_count": 3,
    "additional_portable_boxes_maximum": 2,
    "additional_boxes_special_voter_count_threshold": 50,
    "additional_boxes_special_voter_age_threshold": 80,
    "offsite_ballot_issue_maximum_excess_percent": 5,
    "offsite_ballot_issue_minimum_absolute_count": 2,
    "minimum_commission_members_offsite_voting": 2,
    "minimum_observers_for_equal_access": 2,
    "earliest_additional_offsite_voting_days_before_vote": 7
  },
  "72": {},
  "73": {},
  "74": {
    "territorial_commission_tabulation_deadline_days_after_vote": 3
  },
  "75": {
    "subject_commission_tabulation_deadline_days_after_vote": 5
  },
  "76": {
    "cec_results_determination_deadline_days_after_vote": 10,
    "winner_minimum_vote_share_percent": 50,
    "invalidated_precincts_voter_list_share_threshold_percent": 25
  },
  "77": {
    "candidate_count_trigger_for_runoff": 2,
    "runoff_day_after_general_election": 21,
    "runoff_publication_deadline_days_after_decision": 2,
    "replacement_candidate_consent_deadline_days_after_withdrawal": 2,
    "replacement_runoff_first_sunday_offset_days": 14,
    "single_candidate_runoff_minimum_vote_share_percent": 50
  },
  "78": {
    "repeat_election_notice_deadline_days_after_decision": 3,
    "repeat_election_voting_deadline_months_after_initial_vote_or_invalidity": 4,
    "maximum_reduction_of_election_action_deadlines_fraction_numerator": 1,
    "maximum_reduction_of_election_action_deadlines_fraction_denominator": 3
  },
  "79": {
    "regional_publication_deadline_weeks_after_vote": 2,
    "corrected_results_publication_deadline_weeks_after_decision": 1,
    "cec_results_publication_deadline_days_after_protocol": 3,
    "cec_full_protocol_data_publication_deadline_days_after_protocol": 10,
    "cec_complete_voting_information_publication_deadline_months_after_vote": 2,
    "cec_online_publication_deadline_days_after_print_publication": 7,
    "cec_online_information_retention_minimum_years": 1
  },
  "80": {}
}
PROOFS = {
  "71": [
    "def article71VoterRequestSubmissionWindowDaysBeforeVote : Nat := 10",
    "def article71VoterRequestLatestSubmissionHoursBeforeClose : Nat := 6",
    "def article71CommissionNoticeBeforeOffsiteDepartureMinutes : Nat := 30",
    "def article71PortableBoxTier1VoterBoundary : Nat := 501",
    "def article71PortableBoxTier1BoxCount : Nat := 1",
    "def article71PortableBoxTier2VoterBoundary : Nat := 1001",
    "def article71PortableBoxTier2BoxCount : Nat := 2",
    "def article71PortableBoxTier3VoterThreshold : Nat := 1001",
    "def article71PortableBoxTier3BoxCount : Nat := 3",
    "def article71AdditionalPortableBoxesMaximum : Nat := 2",
    "def article71AdditionalBoxesSpecialVoterCountThreshold : Nat := 50",
    "def article71AdditionalBoxesSpecialVoterAgeThreshold : Nat := 80",
    "def article71OffsiteBallotIssueMaximumExcessPercent : Nat := 5",
    "def article71OffsiteBallotIssueMinimumAbsoluteCount : Nat := 2",
    "def article71MinimumCommissionMembersOffsiteVoting : Nat := 2",
    "def article71MinimumObserversForEqualAccess : Nat := 2",
    "def article71EarliestAdditionalOffsiteVotingDaysBeforeVote : Nat := 7",
    "theorem article71_numeric_constants : (article71VoterRequestSubmissionWindowDaysBeforeVote, article71VoterRequestLatestSubmissionHoursBeforeClose, article71CommissionNoticeBeforeOffsiteDepartureMinutes, article71PortableBoxTier1VoterBoundary, article71PortableBoxTier1BoxCount, article71PortableBoxTier2VoterBoundary, article71PortableBoxTier2BoxCount, article71PortableBoxTier3VoterThreshold, article71PortableBoxTier3BoxCount, article71AdditionalPortableBoxesMaximum, article71AdditionalBoxesSpecialVoterCountThreshold, article71AdditionalBoxesSpecialVoterAgeThreshold, article71OffsiteBallotIssueMaximumExcessPercent, article71OffsiteBallotIssueMinimumAbsoluteCount, article71MinimumCommissionMembersOffsiteVoting, article71MinimumObserversForEqualAccess, article71EarliestAdditionalOffsiteVotingDaysBeforeVote) = (10, 6, 30, 501, 1, 1001, 2, 1001, 3, 2, 50, 80, 5, 2, 2, 2, 7) := by decide"
  ],
  "74": [
    "def article74TerritorialCommissionTabulationDeadlineDaysAfterVote : Nat := 3",
    "theorem article74_numeric_constants : article74TerritorialCommissionTabulationDeadlineDaysAfterVote = 3 := by decide"
  ],
  "75": [
    "def article75SubjectCommissionTabulationDeadlineDaysAfterVote : Nat := 5",
    "theorem article75_numeric_constants : article75SubjectCommissionTabulationDeadlineDaysAfterVote = 5 := by decide"
  ],
  "76": [
    "def article76CecResultsDeterminationDeadlineDaysAfterVote : Nat := 10",
    "def article76WinnerMinimumVoteSharePercent : Nat := 50",
    "def article76InvalidatedPrecinctsVoterListShareThresholdPercent : Nat := 25",
    "theorem article76_numeric_constants : (article76CecResultsDeterminationDeadlineDaysAfterVote, article76WinnerMinimumVoteSharePercent, article76InvalidatedPrecinctsVoterListShareThresholdPercent) = (10, 50, 25) := by decide"
  ],
  "77": [
    "def article77CandidateCountTriggerForRunoff : Nat := 2",
    "def article77RunoffDayAfterGeneralElection : Nat := 21",
    "def article77RunoffPublicationDeadlineDaysAfterDecision : Nat := 2",
    "def article77ReplacementCandidateConsentDeadlineDaysAfterWithdrawal : Nat := 2",
    "def article77ReplacementRunoffFirstSundayOffsetDays : Nat := 14",
    "def article77SingleCandidateRunoffMinimumVoteSharePercent : Nat := 50",
    "theorem article77_numeric_constants : (article77CandidateCountTriggerForRunoff, article77RunoffDayAfterGeneralElection, article77RunoffPublicationDeadlineDaysAfterDecision, article77ReplacementCandidateConsentDeadlineDaysAfterWithdrawal, article77ReplacementRunoffFirstSundayOffsetDays, article77SingleCandidateRunoffMinimumVoteSharePercent) = (2, 21, 2, 2, 14, 50) := by decide"
  ],
  "78": [
    "def article78RepeatElectionNoticeDeadlineDaysAfterDecision : Nat := 3",
    "def article78RepeatElectionVotingDeadlineMonthsAfterInitialVoteOrInvalidity : Nat := 4",
    "def article78MaximumReductionOfElectionActionDeadlinesFractionNumerator : Nat := 1",
    "def article78MaximumReductionOfElectionActionDeadlinesFractionDenominator : Nat := 3",
    "theorem article78_numeric_constants : (article78RepeatElectionNoticeDeadlineDaysAfterDecision, article78RepeatElectionVotingDeadlineMonthsAfterInitialVoteOrInvalidity, article78MaximumReductionOfElectionActionDeadlinesFractionNumerator, article78MaximumReductionOfElectionActionDeadlinesFractionDenominator) = (3, 4, 1, 3) := by decide"
  ],
  "79": [
    "def article79RegionalPublicationDeadlineWeeksAfterVote : Nat := 2",
    "def article79CorrectedResultsPublicationDeadlineWeeksAfterDecision : Nat := 1",
    "def article79CecResultsPublicationDeadlineDaysAfterProtocol : Nat := 3",
    "def article79CecFullProtocolDataPublicationDeadlineDaysAfterProtocol : Nat := 10",
    "def article79CecCompleteVotingInformationPublicationDeadlineMonthsAfterVote : Nat := 2",
    "def article79CecOnlinePublicationDeadlineDaysAfterPrintPublication : Nat := 7",
    "def article79CecOnlineInformationRetentionMinimumYears : Nat := 1",
    "theorem article79_numeric_constants : (article79RegionalPublicationDeadlineWeeksAfterVote, article79CorrectedResultsPublicationDeadlineWeeksAfterDecision, article79CecResultsPublicationDeadlineDaysAfterProtocol, article79CecFullProtocolDataPublicationDeadlineDaysAfterProtocol, article79CecCompleteVotingInformationPublicationDeadlineMonthsAfterVote, article79CecOnlinePublicationDeadlineDaysAfterPrintPublication, article79CecOnlineInformationRetentionMinimumYears) = (2, 1, 3, 10, 2, 7, 1) := by decide"
  ]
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

def part_code(value: str | None) -> str:
    superscript = {char: f"_{digit}" for digit, char in enumerate("⁰¹²³⁴⁵⁶⁷⁸⁹")}
    return "".join(superscript.get(char, "_" if char in ".-" else char) for char in (value or ""))

def article_code(article: str) -> str:
    return article.replace(".", "_")

def declaration(article: str, unit: dict) -> str:
    code=article_code(article)
    if unit["node_type"] == "article_body": return f"article{code}NormBody"
    if unit["node_type"] == "list_item":
        parent_part = unit["parent_provision_id"].split("paragraph-", 1)[1]
        return f"article{code}NormP{part_code(parent_part)}Item{part_code(unit['part'])}"
    return f"article{code}NormP{part_code(unit['part'])}"

def rule_id(article: str, unit: dict) -> str:
    code=article_code(article)
    if unit["node_type"] == "article_body": return f"fz-19-2003-art{code}-body"
    if unit["node_type"] == "list_item":
        parent_part = unit["parent_provision_id"].split("paragraph-", 1)[1]
        return f"fz-19-2003-art{code}-p{part_code(parent_part)}-item-{part_code(unit['part'])}"
    return f"fz-19-2003-art{code}-p{part_code(unit['part'])}"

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
        found[article] = {"title":title,"units":units,"heading_note":heading_note,"editorial_notes":notes}
    if set(found) != set(ARTICLES): raise ValueError(f"Article set mismatch: {sorted(found)}")
    return found

def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-19-2003","articles-71-80"):
        raise ValueError("metadata version mismatch")
    manifest, blocks = read_source(root)
    source = data["source"]
    fingerprint = (source.get("sha256"),source.get("byte_length"),source.get("html_payload_sha256"),source.get("html_payload_byte_length"))
    expected_fingerprint = (manifest["source_sha256"],manifest["source_byte_length"],manifest["html_payload_sha256"],manifest["html_payload_byte_length"])
    if fingerprint != expected_fingerprint or source.get("source_path") != SOURCE: raise ValueError("metadata source fingerprint mismatch")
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
    if (total,active_total,repealed_total)!=(190,174,16): raise ValueError("Inventory totals differ")
    repealed={u["provision_id"] for a in ARTICLES for u in data["articles"][a] if u["status"]=="repealed"}
    if repealed != EXPECTED_REPEALED: raise ValueError("repealed provision inventory changed")
    for key,expected_children in EXPECTED_CHILDREN.items():
        article,parent=key.split("|")
        children=[u for u in data["articles"][article] if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
        if [u["part"] for u in children] != expected_children: raise ValueError(f"Article {article} paragraph {parent}: child list changed")
    for article,expected_parts in EXPECTED_TOP_LEVEL_PARTS.items():
        actual=[u["part"] for u in data["articles"][article] if u["node_type"]=="paragraph"]
        if actual != expected_parts: raise ValueError(f"Article {article}: inserted or top-level numbering changed")
    if data["numeric_models"] != EXPECTED_NUMERIC_MODELS: raise ValueError("numeric model constants changed")
    context=data["latest_consolidation_context"]
    if not context.get("secondary_sources") or context.get("affects_this_batch") is not False:
        raise ValueError("consolidation context metadata mismatch")
    return data

def make_rule(article: str, unit: dict, data: dict) -> dict:
    name=declaration(article,unit)
    return {
      "schema_version":1,"act_id":"fz-19-2003","article_number":article,
      "source_article_number":article,"article_title":data["article_titles"][article],
      "rule_id":rule_id(article,unit),"provision_id":unit["provision_id"],"parent_provision_id":unit["parent_provision_id"],
      "part_number":unit["part"],"node_type":unit["node_type"],"rule_family":FAMILY[article],
      "rule_kind":unit["rule_kind"],"provision_status":unit["status"],
      "status":"provisional_formalization","source":data["source"],
      "current_text_cross_check":data["current_text_cross_checks"][article],"quote":unit["quote"],
      "formal_rule":{"actor":unit["actor"],"rule":unit["what"],"conditions":[],"exceptions":[],"deadline":""},
      "lean":{"module":"RFElectionLaw.PresidentialElection.Articles71_80","declarations":[name] if unit["status"]=="active" else []},
      "limitations":data["limits"],
    }

def flatten(rule: dict) -> dict:
    source=rule["source"]
    return {
      "rule_id":rule["rule_id"],"act_id":rule["act_id"],"article_number":rule["article_number"],
      "source_article_number":rule["source_article_number"],"article_title":rule["article_title"],
      "provision_id":rule["provision_id"],"parent_provision_id":rule["parent_provision_id"],
      "part_number":rule["part_number"],"node_type":rule["node_type"],"rule_family":rule["rule_family"],
      "rule_kind":rule["rule_kind"],"provision_status":rule["provision_status"],"status":rule["status"],
      "source_sha256":source["sha256"],"source_path":source["source_path"],"source_transport_security":source["transport_security"],
      "source_server_authenticated_by_tls":"unknown" if source["server_authenticated_by_tls"] is None else str(source["server_authenticated_by_tls"]).lower(),
      "edition_date_reported":source["edition_date_reported"],"quote":rule["quote"],
      "formal_rule":json.dumps(rule["formal_rule"],ensure_ascii=False,separators=(",",":")),
      "lean_module":rule["lean"]["module"],"lean_declarations":";".join(rule["lean"]["declarations"]),
    }

def render_lean(data: dict) -> str:
    lines=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw.PresidentialElection","open RFElectionLaw.LegalNorm","",
      "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 71–80.",
      f"Source file: {data['source']['source_path']}.",
      f"Source MHTML SHA-256: {data['source']['sha256']}.",
      f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
      f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
      "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
      "The official portal raw response is not archived; the hashes prove identity with supplied bytes only.",
      "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
      "Repealed paragraphs and nested items remain visible in ArticleCoverage and do not receive active Norm declarations.","-/"]
    for article in ARTICLES:
        units=data["articles"][article]
        code=article_code(article)
        for unit in units:
            if unit["status"]!="active": continue
            lines += ["",f"def {declaration(article,unit)} : Norm := {{",
              f"  kind := .{unit['rule_kind']},",
              "  who := "+json.dumps(unit["actor"],ensure_ascii=False)+",",
              "  what := "+json.dumps(unit["what"],ensure_ascii=False)+",",
              "  quote := "+json.dumps(unit["quote"],ensure_ascii=False),"}"]
        if article in PROOFS: lines += ["",*PROOFS[article]]
        lines += ["",f"def article{code}Coverage : ArticleCoverage := {{",
          f"  articleNumber := {int(article)},",
          "  expectedProvisionIds := ["+", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units)+"],",
          "  provisions := ["]
        for index,unit in enumerate(units):
            norms=f"[{declaration(article,unit)}]" if unit["status"]=="active" else "[]"
            comma="," if index<len(units)-1 else ""
            lines.append(f"    {{ id := {json.dumps(unit['provision_id'],ensure_ascii=False)}, status := .{unit['status']}, rules := {norms} }}{comma}")
        lines += ["  ]","}","",f"theorem article{code}Coverage_complete : article{code}Coverage.complete = true := by decide","",f"theorem article{code}Coverage_valid : article{code}Coverage.valid = true := by decide"]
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
        per_article[article]={"source_article_number":article,
          "structural_provision_count":len(units),"active_provision_count":len(active),
          "repealed_provision_count":len(units)-len(active),"rule_count":len(active),
          "rule_kind_counts":dict(sorted(kinds.items()))}
    (root/"RFElectionLaw/PresidentialElection/Articles71_80.lean").write_text(render_lean(data),encoding="utf-8")
    (root/"results/presidential-articles71-80-rules.jsonl").write_text(
      "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\n" for r in rules),encoding="utf-8")
    with (root/"results/presidential-articles71-80-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\r\n")
        writer.writeheader();writer.writerows(flatten(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-19-2003","scope":data["scope"],
      "article_count":len(ARTICLES),"structural_provision_count":190,"active_provision_count":174,
      "repealed_provision_count":16,"rule_count":174,"provisional_rule_count":174,
      "articles":per_article,"source":data["source"],"article_source_numbers":data["article_source_numbers"],
      "current_text_cross_checks":data["current_text_cross_checks"],"latest_consolidation_context":data["latest_consolidation_context"],
      "article_structure_notes":data["article_structure_notes"],"interpretive_notes":data["interpretive_notes"],
      "numeric_models":data["numeric_models"],"limits":data["limits"],"official_raw_response_archived":False,
      "coverage_effect":"none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin"}
    (root/"results/presidential-articles71-80-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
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
