#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for FZ-19 Articles 61–70, including Article 68.1."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from pathlib import Path
from parse_official_export import BlockTextParser

ROOT = Path(__file__).resolve().parents[1]
META = "data/presidential_articles61_70_metadata.json"
SOURCE = "sources/user-provided/2026-12-11/fz-19-2003.mht"
MANIFEST = "sources/user-provided/2026-12-11/fz-19-2003.manifest.json"
ARTICLES = ["61","62","63","64","65","66","67","68","68.1","69","70"]
SOURCE_ARTICLE_TO_KEY = {"68¹": "68.1"}
EXPECTED = {"61":8,"62":20,"63":13,"64":19,"65":1,"66":22,"67":34,"68":1,"69":18,"70":14,"68.1":8}
KINDS = {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS = ["rule_id","act_id","article_number","source_article_number","article_title","provision_id","parent_provision_id","part_number","node_type","rule_family","rule_kind","provision_status","status","source_sha256","source_path","source_transport_security","source_server_authenticated_by_tls","edition_date_reported","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {
  "61": "voluntary_donations_to_candidate_fund",
  "62": "candidate_election_fund_reporting",
  "63": "candidate_fund_refunds",
  "64": "election_commission_funding",
  "65": "election_commission_audit_services",
  "66": "polling_station_premises",
  "67": "election_ballot",
  "68": "repealed_provision",
  "69": "voting_procedure",
  "70": "early_voting",
  "68.1": "multiple_voting_days"
}
ACTORS = {
  "61": "Граждане Российской Федерации и юридические лица — жертвователи; кандидаты; отделения связи; кредитные организации; филиалы публичного акционерного общества «Сбербанк России»",
  "62": "Кандидаты и бывшие кандидаты; Центральная избирательная комиссия Российской Федерации; филиалы публичного акционерного общества «Сбербанк России»; редакции государственных периодических печатных изданий; органы регистрационного учета; органы государственной регистрации юридических лиц и некоммерческих организаций",
  "63": "Кандидаты и бывшие кандидаты; граждане и юридические лица — жертвователи; филиалы публичного акционерного общества «Сбербанк России»; федеральный бюджет",
  "64": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; территориальные и участковые избирательные комиссии; члены избирательных комиссий; палаты Федерального Собрания Российской Федерации",
  "65": "Федеральный законодатель; избирательные комиссии; контрольно-ревизионные службы",
  "66": "Главы местных администраций; командиры воинских частей; капитаны судов; руководители полярных станций и дипломатических представительств; участковые избирательные комиссии; Центральная избирательная комиссия Российской Федерации; избиратели; наблюдатели; представители средств массовой информации",
  "67": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; территориальные и участковые избирательные комиссии; полиграфические организации; зарегистрированные кандидаты; избиратели",
  "68": "Федеральный законодатель",
  "69": "Участковые и территориальные избирательные комиссии; избиратели; Центральная избирательная комиссия Российской Федерации; руководители дипломатических представительств и консульских учреждений; суды; правоохранительные органы; наблюдатели",
  "70": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; участковые избирательные комиссии; избиратели; наблюдатели",
  "68.1": "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; органы и лица, участвующие в организации голосования"
}
EXPECTED_REPEALED = set(["article-62/paragraph-2/item-2","article-62/paragraph-10","article-62/paragraph-11","article-62/paragraph-12","article-63/paragraph-3","article-63/paragraph-4","article-63/paragraph-5","article-63/paragraph-6","article-63/paragraph-7","article-63/paragraph-8","article-63/paragraph-9","article-63/paragraph-10","article-63/paragraph-11","article-63/paragraph-12","article-64/paragraph-2/item-1","article-64/paragraph-5","article-64/paragraph-6","article-66/paragraph-3/item-4","article-66/paragraph-3/item-7","article-66/paragraph-5","article-67/paragraph-4/item-7","article-68/body"])
EXPECTED_CHILDREN = {"62|2":["1","2","3"],"62|8":["1","2","3","4","5"],"64|2":["1","2","3","4","5","6","7","8"],"66|3":["1","2","3","4","5","6","7"],"67|4":["1","2","3","4","5","6","7","8"],"67|9":["1","2"],"68.1|3":["1","2"]}
EXPECTED_TOP_LEVEL_PARTS = {
  "61": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8"
  ],
  "62": [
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
  "63": [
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
    "12"
  ],
  "64": [
    "1",
    "2",
    "3",
    "3¹",
    "4",
    "4¹",
    "5",
    "6",
    "7",
    "8",
    "9"
  ],
  "65": [],
  "66": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "9¹",
    "10",
    "11",
    "12",
    "13",
    "14"
  ],
  "67": [
    "1",
    "2",
    "2¹",
    "3",
    "4",
    "4¹",
    "5",
    "5¹",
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
    "20"
  ],
  "68": [],
  "69": [
    "1",
    "1¹",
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
    "17"
  ],
  "70": [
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
    "11",
    "12",
    "13"
  ],
  "68.1": [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6"
  ]
}
EXPECTED_NUMERIC_MODELS = {
  "61": {
    "bank_transfer_maximum_working_days": 3,
    "candidate_return_of_ineligible_donation_deadline_days": 10,
    "anonymous_donation_transfer_to_federal_budget_deadline_days": 10
  },
  "62": {
    "first_report_information_date_maximum_days_before_submission": 5,
    "final_report_deadline_days_after_results_publication": 30,
    "report_copy_publication_deadline_days_after_receipt": 5,
    "printed_press_financial_report_publication_deadline_days_after_receipt": 3,
    "bank_transaction_reporting_frequency_days": 7,
    "bank_transaction_reporting_frequency_operating_days_near_vote": 3,
    "near_vote_reporting_window_days": 10,
    "bank_primary_documents_copy_deadline_days": 3,
    "bank_primary_documents_immediate_window_days_before_vote": 3,
    "published_expense_transaction_threshold_rubles": 100000,
    "published_legal_entity_donation_threshold_rubles": 200000,
    "published_individual_donation_threshold_rubles": 20000,
    "donor_information_verification_deadline_days": 5
  },
  "63": {
    "remaining_funds_transfer_deadline_days_after_vote": 60
  },
  "64": {
    "precinct_commission_budget_report_deadline_days_after_vote": 10,
    "territorial_commission_budget_report_deadline_days_after_vote": 20,
    "regional_commission_budget_report_deadline_days_after_results_publication": 50,
    "cec_budget_report_deadline_months_after_results_publication": 3,
    "cec_report_publication_deadline_months_after_submission": 1
  },
  "65": {},
  "66": {},
  "67": {
    "ballot_production_control_procedure_approval_deadline_days_before_vote": 32,
    "ballot_total_quantity_maximum_excess_percent_tenths": 15,
    "ballot_form_and_russian_text_approval_deadline_days_before_vote": 24,
    "additional_language_text_approval_deadline_days_before_vote": 22,
    "ballot_quantity_decision_deadline_days_before_vote": 24,
    "first_ballot_print_batch_deadline_days_before_vote": 20,
    "precinct_ballot_delivery_deadline_days_before_vote": 1,
    "precinct_ballot_maximum_excess_percent_tenths": 5,
    "precinct_ballot_minimum_excess_absolute_count": 2,
    "precinct_ballot_minimum_quantity_percent_of_voter_list": 70,
    "late_candidate_registration_threshold_days_before_vote": 10,
    "electronic_ballot_approval_deadline_days_before_vote": 20
  },
  "68": {},
  "69": {
    "voting_start_hour_local": 8,
    "voting_end_hour_local": 20,
    "maximum_earlier_voting_start_shift_hours": 2,
    "observer_access_minimum_hours_before_voting": 1,
    "voter_notice_minimum_days_before_vote": 10,
    "voter_notice_maximum_days_before_vote": 30,
    "early_voting_notice_deadline_days_before_early_vote": 5
  },
  "70": {
    "remote_domestic_early_voting_minimum_days_before_vote": 20,
    "outside_russia_early_voting_minimum_days_before_vote": 15,
    "domestic_group_early_voting_minimum_days_before_vote": 20,
    "outside_russia_group_early_voting_minimum_days_before_vote": 15,
    "special_group_early_voting_minimum_days_before_vote": 15,
    "general_early_voting_minimum_days_before_vote": 10
  },
  "68.1": {
    "maximum_consecutive_voting_days": 3,
    "cec_multiday_voting_decision_deadline_days_after_election_call_publication": 10
  }
}
PROOFS = {
  "61": [
    "def article61BankTransferMaximumWorkingDays : Nat := 3",
    "def article61CandidateReturnOfIneligibleDonationDeadlineDays : Nat := 10",
    "def article61AnonymousDonationTransferToFederalBudgetDeadlineDays : Nat := 10",
    "theorem article61_numeric_constants : (article61BankTransferMaximumWorkingDays, article61CandidateReturnOfIneligibleDonationDeadlineDays, article61AnonymousDonationTransferToFederalBudgetDeadlineDays) = (3, 10, 10) := by decide"
  ],
  "62": [
    "def article62FirstReportInformationDateMaximumDaysBeforeSubmission : Nat := 5",
    "def article62FinalReportDeadlineDaysAfterResultsPublication : Nat := 30",
    "def article62ReportCopyPublicationDeadlineDaysAfterReceipt : Nat := 5",
    "def article62PrintedPressFinancialReportPublicationDeadlineDaysAfterReceipt : Nat := 3",
    "def article62BankTransactionReportingFrequencyDays : Nat := 7",
    "def article62BankTransactionReportingFrequencyOperatingDaysNearVote : Nat := 3",
    "def article62NearVoteReportingWindowDays : Nat := 10",
    "def article62BankPrimaryDocumentsCopyDeadlineDays : Nat := 3",
    "def article62BankPrimaryDocumentsImmediateWindowDaysBeforeVote : Nat := 3",
    "def article62PublishedExpenseTransactionThresholdRubles : Nat := 100000",
    "def article62PublishedLegalEntityDonationThresholdRubles : Nat := 200000",
    "def article62PublishedIndividualDonationThresholdRubles : Nat := 20000",
    "def article62DonorInformationVerificationDeadlineDays : Nat := 5",
    "theorem article62_numeric_constants : (article62FirstReportInformationDateMaximumDaysBeforeSubmission, article62FinalReportDeadlineDaysAfterResultsPublication, article62ReportCopyPublicationDeadlineDaysAfterReceipt, article62PrintedPressFinancialReportPublicationDeadlineDaysAfterReceipt, article62BankTransactionReportingFrequencyDays, article62BankTransactionReportingFrequencyOperatingDaysNearVote, article62NearVoteReportingWindowDays, article62BankPrimaryDocumentsCopyDeadlineDays, article62BankPrimaryDocumentsImmediateWindowDaysBeforeVote, article62PublishedExpenseTransactionThresholdRubles, article62PublishedLegalEntityDonationThresholdRubles, article62PublishedIndividualDonationThresholdRubles, article62DonorInformationVerificationDeadlineDays) = (5, 30, 5, 3, 7, 3, 10, 3, 3, 100000, 200000, 20000, 5) := by decide"
  ],
  "63": [
    "def article63RemainingFundsTransferDeadlineDaysAfterVote : Nat := 60",
    "theorem article63_numeric_constants : article63RemainingFundsTransferDeadlineDaysAfterVote = 60 := by decide"
  ],
  "64": [
    "def article64PrecinctCommissionBudgetReportDeadlineDaysAfterVote : Nat := 10",
    "def article64TerritorialCommissionBudgetReportDeadlineDaysAfterVote : Nat := 20",
    "def article64RegionalCommissionBudgetReportDeadlineDaysAfterResultsPublication : Nat := 50",
    "def article64CecBudgetReportDeadlineMonthsAfterResultsPublication : Nat := 3",
    "def article64CecReportPublicationDeadlineMonthsAfterSubmission : Nat := 1",
    "theorem article64_numeric_constants : (article64PrecinctCommissionBudgetReportDeadlineDaysAfterVote, article64TerritorialCommissionBudgetReportDeadlineDaysAfterVote, article64RegionalCommissionBudgetReportDeadlineDaysAfterResultsPublication, article64CecBudgetReportDeadlineMonthsAfterResultsPublication, article64CecReportPublicationDeadlineMonthsAfterSubmission) = (10, 20, 50, 3, 1) := by decide"
  ],
  "67": [
    "def article67BallotProductionControlProcedureApprovalDeadlineDaysBeforeVote : Nat := 32",
    "def article67BallotTotalQuantityMaximumExcessPercentTenths : Nat := 15",
    "def article67BallotFormAndRussianTextApprovalDeadlineDaysBeforeVote : Nat := 24",
    "def article67AdditionalLanguageTextApprovalDeadlineDaysBeforeVote : Nat := 22",
    "def article67BallotQuantityDecisionDeadlineDaysBeforeVote : Nat := 24",
    "def article67FirstBallotPrintBatchDeadlineDaysBeforeVote : Nat := 20",
    "def article67PrecinctBallotDeliveryDeadlineDaysBeforeVote : Nat := 1",
    "def article67PrecinctBallotMaximumExcessPercentTenths : Nat := 5",
    "def article67PrecinctBallotMinimumExcessAbsoluteCount : Nat := 2",
    "def article67PrecinctBallotMinimumQuantityPercentOfVoterList : Nat := 70",
    "def article67LateCandidateRegistrationThresholdDaysBeforeVote : Nat := 10",
    "def article67ElectronicBallotApprovalDeadlineDaysBeforeVote : Nat := 20",
    "theorem article67_numeric_constants : (article67BallotProductionControlProcedureApprovalDeadlineDaysBeforeVote, article67BallotTotalQuantityMaximumExcessPercentTenths, article67BallotFormAndRussianTextApprovalDeadlineDaysBeforeVote, article67AdditionalLanguageTextApprovalDeadlineDaysBeforeVote, article67BallotQuantityDecisionDeadlineDaysBeforeVote, article67FirstBallotPrintBatchDeadlineDaysBeforeVote, article67PrecinctBallotDeliveryDeadlineDaysBeforeVote, article67PrecinctBallotMaximumExcessPercentTenths, article67PrecinctBallotMinimumExcessAbsoluteCount, article67PrecinctBallotMinimumQuantityPercentOfVoterList, article67LateCandidateRegistrationThresholdDaysBeforeVote, article67ElectronicBallotApprovalDeadlineDaysBeforeVote) = (32, 15, 24, 22, 24, 20, 1, 5, 2, 70, 10, 20) := by decide"
  ],
  "69": [
    "def article69VotingStartHourLocal : Nat := 8",
    "def article69VotingEndHourLocal : Nat := 20",
    "def article69MaximumEarlierVotingStartShiftHours : Nat := 2",
    "def article69ObserverAccessMinimumHoursBeforeVoting : Nat := 1",
    "def article69VoterNoticeMinimumDaysBeforeVote : Nat := 10",
    "def article69VoterNoticeMaximumDaysBeforeVote : Nat := 30",
    "def article69EarlyVotingNoticeDeadlineDaysBeforeEarlyVote : Nat := 5",
    "theorem article69_numeric_constants : (article69VotingStartHourLocal, article69VotingEndHourLocal, article69MaximumEarlierVotingStartShiftHours, article69ObserverAccessMinimumHoursBeforeVoting, article69VoterNoticeMinimumDaysBeforeVote, article69VoterNoticeMaximumDaysBeforeVote, article69EarlyVotingNoticeDeadlineDaysBeforeEarlyVote) = (8, 20, 2, 1, 10, 30, 5) := by decide"
  ],
  "70": [
    "def article70RemoteDomesticEarlyVotingMinimumDaysBeforeVote : Nat := 20",
    "def article70OutsideRussiaEarlyVotingMinimumDaysBeforeVote : Nat := 15",
    "def article70DomesticGroupEarlyVotingMinimumDaysBeforeVote : Nat := 20",
    "def article70OutsideRussiaGroupEarlyVotingMinimumDaysBeforeVote : Nat := 15",
    "def article70SpecialGroupEarlyVotingMinimumDaysBeforeVote : Nat := 15",
    "def article70GeneralEarlyVotingMinimumDaysBeforeVote : Nat := 10",
    "theorem article70_numeric_constants : (article70RemoteDomesticEarlyVotingMinimumDaysBeforeVote, article70OutsideRussiaEarlyVotingMinimumDaysBeforeVote, article70DomesticGroupEarlyVotingMinimumDaysBeforeVote, article70OutsideRussiaGroupEarlyVotingMinimumDaysBeforeVote, article70SpecialGroupEarlyVotingMinimumDaysBeforeVote, article70GeneralEarlyVotingMinimumDaysBeforeVote) = (20, 15, 20, 15, 15, 10) := by decide"
  ],
  "68.1": [
    "def article68_1MaximumConsecutiveVotingDays : Nat := 3",
    "def article68_1CecMultidayVotingDecisionDeadlineDaysAfterElectionCallPublication : Nat := 10",
    "theorem article68_1_numeric_constants : (article68_1MaximumConsecutiveVotingDays, article68_1CecMultidayVotingDecisionDeadlineDaysAfterElectionCallPublication) = (3, 10) := by decide"
  ]
}

HEADER = re.compile(r"^Статья\\s+([0-9]+(?:[-.][0-9]+)*(?:[⁰¹²³⁴⁵⁶⁷⁸⁹]+)?)(?:\\.\\s*|\\s+)(.*)$", re.I)
PART = re.compile(r"^(\\d+(?:\\.\\d+)*[⁰¹²³⁴⁵⁶⁷⁸⁹]*(?:-[0-9⁰¹²³⁴⁵⁶⁷⁸⁹]+)*)\\.\\s+")
ITEM = re.compile(r"^(\\d+[⁰¹²³⁴⁵⁶⁷⁸⁹]*)\\)\\s+")
CHAPTER = re.compile(r"^ГЛАВА\\s+", re.I)
HEADING_NOTE = re.compile(r"^\\(Наименование(?:\\s|$)", re.I)
EDITORIAL = re.compile(r"^\\((?:Дополнение|В редакции|Статья(?:\\s|$)|Утратил|Утратила|Утратило|Пункт(?:\\s|$)|Часть(?:\\s|$))", re.I)
WHOLE_ARTICLE_REPEAL = re.compile(r"Статья\\s+утратила\\s+силу", re.I)

def article_key(source_number: str) -> str:
    return SOURCE_ARTICLE_TO_KEY.get(source_number, source_number)

def article_code(article: str) -> str:
    return article.replace(".", "_")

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
    return bool(re.search(r"утратил(?:а|о)?\\s+силу", tail, re.I) and re.fullmatch(r"(?:\\s*\\([^)]*\\)\\s*)+", tail))

def has_list_chapeau_colon(value: str) -> bool:
    stripped = re.sub(r"\\s*\\((?:В редакции|Дополнение)[^)]*\\)\\s*$", "", value, flags=re.I).rstrip()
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
    headings = [(i, match.group(1), article_key(match.group(1)), match.group(2).strip())
                for i, block in enumerate(blocks) if (match := HEADER.match(block["text"]))]
    found = {}
    for index, (start, source_number, article, title) in enumerate(headings):
        if article not in ARTICLES: continue
        end = headings[index + 1][0] if index + 1 < len(headings) else len(blocks)
        segment = [block["text"] for block in blocks[start + 1:end] if not CHAPTER.match(block["text"])]
        units, notes = [], []
        heading_note, current, parent = "", None, None
        for value in segment:
            if HEADING_NOTE.match(value):
                heading_note = value
                continue
            if article == "68" and WHOLE_ARTICLE_REPEAL.search(value):
                units.append({
                    "provision_id":"article-68/body","parent_provision_id":None,"part":None,
                    "node_type":"article_body","status":"repealed","rule_kind":"other",
                    "actor":ACTORS[article],"what":value,"quote":value[:160],"technical_id":False,
                })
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
                current["what"] += "\\n" + value
                current["quote"] = current["what"][:160]
            else:
                current = {
                    "provision_id": f"article-{article}/body", "parent_provision_id": None, "part": None,
                    "node_type": "article_body", "status": "active", "rule_kind": classify(value),
                    "actor": ACTORS[article], "what": value, "quote": value[:160], "technical_id": False,
                }
                units.append(current)
        found[article] = {"source_article_number":source_number,"title":title,"units":units,
                          "heading_note":heading_note,"editorial_notes":notes}
    if set(found) != set(ARTICLES): raise ValueError(f"Article set mismatch: {sorted(found)}")
    return found

def validate(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"),data.get("act_id"),data.get("batch")) != (1,"fz-19-2003","articles-61-70"):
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
        if actual["source_article_number"] != data["article_source_numbers"].get(article):
            raise ValueError(f"Article {article}: source article number mismatch")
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
    if (total,active_total,repealed_total)!=(158,136,22): raise ValueError("Inventory totals differ")
    repealed={u["provision_id"] for a in ARTICLES for u in data["articles"][a] if u["status"]=="repealed"}
    if repealed != EXPECTED_REPEALED: raise ValueError("repealed provision inventory changed")
    for key,expected_children in EXPECTED_CHILDREN.items():
        article,parent=key.split("|")
        children=[u for u in data["articles"][article] if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
        if [u["part"] for u in children] != expected_children: raise ValueError(f"Article {article} paragraph {parent}: child list changed")
    for article,expected_parts in EXPECTED_TOP_LEVEL_PARTS.items():
        actual=[u["part"] for u in data["articles"][article] if u["node_type"]=="paragraph"]
        if actual != expected_parts: raise ValueError(f"Article {article}: inserted or top-level numbering changed")
    if [u["provision_id"] for u in data["articles"]["68"] if u["status"]=="repealed"] != ["article-68/body"]:
        raise ValueError("Article 68 whole repeal note missing")
    if data["numeric_models"] != EXPECTED_NUMERIC_MODELS: raise ValueError("numeric model constants changed")
    context=data["latest_consolidation_context"]
    if not context.get("secondary_sources") or context.get("affects_this_batch") is not False:
        raise ValueError("consolidation context metadata mismatch")
    return data

def make_rule(article: str, unit: dict, data: dict) -> dict:
    name=declaration(article,unit)
    return {
      "schema_version":1,"act_id":"fz-19-2003","article_number":article,
      "source_article_number":data["article_source_numbers"][article],"article_title":data["article_titles"][article],
      "rule_id":rule_id(article,unit),"provision_id":unit["provision_id"],"parent_provision_id":unit["parent_provision_id"],
      "part_number":unit["part"],"node_type":unit["node_type"],"rule_family":FAMILY[article],
      "rule_kind":unit["rule_kind"],"provision_status":unit["status"],
      "status":"provisional_formalization","source":data["source"],
      "current_text_cross_check":data["current_text_cross_checks"][article],"quote":unit["quote"],
      "formal_rule":{"actor":unit["actor"],"rule":unit["what"],"conditions":[],"exceptions":[],"deadline":""},
      "lean":{"module":"RFElectionLaw.PresidentialElection.Articles61_70","declarations":[name] if unit["status"]=="active" else []},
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
      "/-! Provisional text-based formalization of Federal Law No. 19-FZ, Articles 61–70 (including Article 68.1).",
      f"Source file: {data['source']['source_path']}.",
      f"Source MHTML SHA-256: {data['source']['sha256']}.",
      f"Embedded HTML SHA-256: {data['source']['html_payload_sha256']}.",
      f"Edition reported in archive and secondary cross-check: {data['source']['edition_date_reported']}.",
      "The MHTML has no embedded source-origin proof; transport and TLS authentication are unknown.",
      "The official portal raw response is not archived; the hashes prove identity with supplied bytes only.",
      "Full provision text is retained in Norm.what. Actor hints and NormKind classifications are provisional.",
      "Article 68 is repealed. The source writes Article 68.1 as 68¹; its canonical identifier is 68.1.",
      "ArticleCoverage.articleNumber is the integer base number; provision IDs disambiguate Article 68 from Article 68.1.",
      "Repealed provisions remain visible in coverage and do not receive active Norm declarations.","-/"]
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
        base_number=int(article.split(".")[0])
        lines += ["",f"def article{code}Coverage : ArticleCoverage := {{",
          f"  articleNumber := {base_number},",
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
        per_article[article]={"source_article_number":data["article_source_numbers"][article],
          "structural_provision_count":len(units),"active_provision_count":len(active),
          "repealed_provision_count":len(units)-len(active),"rule_count":len(active),
          "rule_kind_counts":dict(sorted(kinds.items()))}
    (root/"RFElectionLaw/PresidentialElection/Articles61_70.lean").write_text(render_lean(data),encoding="utf-8")
    (root/"results/presidential-articles61-70-rules.jsonl").write_text(
      "".join(json.dumps(r,ensure_ascii=False,separators=(",",":"))+"\\n" for r in rules),encoding="utf-8")
    with (root/"results/presidential-articles61-70-rules.csv").open("w",encoding="utf-8-sig",newline="") as stream:
        writer=csv.DictWriter(stream,fieldnames=FIELDS,lineterminator="\\r\\n")
        writer.writeheader();writer.writerows(flatten(r) for r in rules)
    summary={"schema_version":1,"dataset":"rules","act_id":"fz-19-2003","scope":data["scope"],
      "article_count":len(ARTICLES),"structural_provision_count":158,"active_provision_count":136,
      "repealed_provision_count":22,"rule_count":136,"provisional_rule_count":136,
      "articles":per_article,"source":data["source"],"article_source_numbers":data["article_source_numbers"],
      "current_text_cross_checks":data["current_text_cross_checks"],"latest_consolidation_context":data["latest_consolidation_context"],
      "article_structure_notes":data["article_structure_notes"],"interpretive_notes":data["interpretive_notes"],
      "numeric_models":data["numeric_models"],"limits":data["limits"],"official_raw_response_archived":False,
      "coverage_effect":"none; data/coverage.json remains locator_recorded because the archived MHTML has no embedded proof of source origin"}
    (root/"results/presidential-articles61-70-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\\n",encoding="utf-8")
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
