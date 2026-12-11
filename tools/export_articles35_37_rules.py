#!/usr/bin/env python3
"""Build Lean and provision-level result datasets for Articles 35, 35.1, 36 and 37 of 67-FZ."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"
ARTICLES = {
    "35": [
        "1", "1.1", "2", "2.1", "3", "4", "5", "6", "7", "8", "9", "10",
        "11", "12", "13", "13.1", "13.2", "14", "14.1",
        "14.1.a", "14.1.b", "14.1.v", "14.1.g", "14.1.d", "14.1.e", "14.1.zh",
        "14.2", "14.2-1", "14.3", "14.4", "14.5",
        "14.5.a", "14.5.b", "14.5.v", "14.5.g", "14.6",
        "15", "16", "17", "18", "19", "20",
    ],
    "35.1": ["1", "2", "3", "4", "5", "5.a", "5.b", "6", "7", "8", "9", "10"],
    "36": [str(n) for n in range(1, 14)],
    "37": [
        "1", "1.1", "1.2", "2", "3", "4", "5", "6", "7", "8", "8.1",
        "9", "10", "11", "12", "13", "14", "15", "16",
        "16.1", "16.2", "16.3", "16.4", "16.5", "16.6", "16.7", "16.8", "16.9",
        "17", "18", "19", "20",
    ],
}
ARTICLE_NUMBERS = {"35": 35, "35.1": 351, "36": 36, "37": 37}
MODULE_NAMES = {"35": "Article35", "35.1": "Article35_1", "36": "Article36", "37": "Article37"}
FAMILY = {
    "35": "party_nomination_procedure",
    "35.1": "electoral_support_exemption",
    "36": "referendum_initiative_registration",
    "37": "signature_collection",
}
REPEALED = {
    *(("35", str(n)) for n in range(3, 9)),
    ("35", "11"), ("35", "14.1.b"), ("35", "17"),
    ("37", "14"),
}
CROSS_CHECK_URLS = {
    "35": "https://www.consultant.ru/document/cons_doc_LAW_37119/669e131275baa0c84e52ad39ae2a3cafc4be1548/",
    "35.1": "https://www.consultant.ru/document/cons_doc_LAW_37119/f03a65df253eee2575073ee18dc6fa2d9c5c03b9/",
    "36": "https://www.consultant.ru/document/cons_doc_LAW_37119/75f367ee7e19a9b282b6610b17d892f7f855650f/",
    "37": "https://www.consultant.ru/document/cons_doc_LAW_37119/434b59bc5f3bef0ae12f0ca5454a6623f83a14f1/",
}
REQUIRED_NOTES = {
    ("article-35/paragraph-14.1.a", "43-P"),
    ("article-35/paragraph-14.1.e", "43-P"),
    ("article-37/paragraph-6", "23-P"),
}
FIELDS = [
    "rule_id", "act_id", "provision_id", "rule_family", "rule_kind", "status",
    "source_sha256", "source_transport_security", "source_server_authenticated_by_tls",
    "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations",
]


def normalize(value: str) -> str:
    return " ".join(value.replace(chr(160), " ").split())


def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_]", "_", value)


def declaration_name(article: str, suffix: str) -> str:
    return f"article{safe_name(article)}NormP{safe_name(suffix)}"


def module_name(article: str) -> str:
    return f"RFElectionLaw.{MODULE_NAMES[article]}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / "data" / "article35_37_metadata.json").read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002":
        raise ValueError("unsupported metadata schema or act")

    source = data["source"]
    if source["sha256"] != SOURCE_SHA256 or source["transport_security"] != "unencrypted_http":
        raise ValueError("source digest or transport mismatch")
    if source["server_authenticated_by_tls"] is not False or source["source_path"] is not None:
        raise ValueError("user HTTP copy cannot be represented as an official text archive")
    if source["edition_date_reported"] != "2026-07-26":
        raise ValueError("unexpected reported edition date")

    source_path = root / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
    source_bytes = source_path.read_bytes()
    if hashlib.sha256(source_bytes).hexdigest() != SOURCE_SHA256:
        raise ValueError("archived user copy is missing or its SHA-256 differs")

    message = BytesParser(policy=policy.default).parsebytes(source_bytes)
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    html = part.get_payload(decode=True).decode(
        part.get_content_charset() or "windows-1251", errors="replace"
    )

    class TextOnly(HTMLParser):
        def __init__(self):
            super().__init__()
            self.parts = []

        def handle_data(self, value):
            if value.strip():
                self.parts.append(value)

    parser = TextOnly()
    parser.feed(html)
    corpus = normalize(" ".join(parser.parts))

    cross_checks = data.get("current_text_cross_checks", {})
    quote_errors = []
    for article, numbers in ARTICLES.items():
        rows = data["articles"].get(article, [])
        expected = [f"article-{article}/paragraph-{number}" for number in numbers]
        if [row["provision_id"] for row in rows] != expected:
            raise ValueError(f"article {article}: provision inventory/order mismatch")
        if len({row["provision_id"] for row in rows}) != len(rows):
            raise ValueError(f"article {article}: duplicate provision id")
        check = cross_checks.get(article, {})
        if check.get("url") != CROSS_CHECK_URLS[article]:
            raise ValueError(f"article {article}: unexpected secondary cross-check URL")
        if check.get("provider") != "ConsultantPlus" or check.get("edition_date_reported") != "2026-07-26":
            raise ValueError(f"article {article}: secondary cross-check metadata mismatch")
        for number, row in zip(numbers, rows, strict=True):
            status = row.get("status", "active")
            expected_status = "repealed" if (article, number) in REPEALED else "active"
            if status != expected_status:
                raise ValueError(f"{row['provision_id']}: expected {expected_status}, got {status}")
            if row["rule_kind"] not in {
                "duty", "prohibition", "permission", "power", "right", "procedure",
                "exception", "responsibility", "effect", "delegation", "other", "repeal",
            }:
                raise ValueError(f"{row['provision_id']}: unsupported rule kind")
            if (status == "repealed") != (row["rule_kind"] == "repeal"):
                raise ValueError(f"{row['provision_id']}: repeal status/kind mismatch")
            if not row.get("what", "").strip() or not row.get("quote", "").strip():
                raise ValueError(f"{row['provision_id']}: quote and formal rule are required")
            if normalize(row["quote"]) not in corpus:
                quote_errors.append(row["provision_id"])

    if quote_errors:
        raise ValueError("quotes are not present in archived MHTML: " + ", ".join(quote_errors))

    notes = data.get("interpretive_notes", [])
    found_notes = {
        (note.get("provision_id", ""), note.get("note", ""))
        for note in notes
    }
    for provision_id, marker in REQUIRED_NOTES:
        if not any(pid == provision_id and marker in note for pid, note in found_notes):
            raise ValueError(f"required Constitutional Court reference note missing: {provision_id} {marker}")
    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row.get("status", "active") == "active"
    declarations = [declaration_name(article, suffix)] if active else []
    declarations += [
        f"article{safe_name(article)}Coverage_complete",
        f"article{safe_name(article)}Coverage_valid",
    ]
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article.replace('.', '_')}-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "provision_id": row["provision_id"],
        "rule_family": FAMILY[article],
        "rule_kind": row["rule_kind"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": {
            **data["source"],
            "source_basis": "user_supplied_export",
            "reported_source_url": data["source"]["reported_url"],
        },
        "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": row["quote"],
        "formal_rule": {
            "actor": row["actor"],
            "rule": row["what"],
            "conditions": row.get("conditions", []),
            "exceptions": row.get("exceptions", []),
            "deadline": row.get("deadline", ""),
        },
        "lean": {
            "module": module_name(article),
            "declarations": declarations,
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied source is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check for the stated edition and does not replace an official HTTPS capture.",
            "The reported consolidated edition is dated 2026-07-26; applicability to an individual campaign may depend on the amendment's transitional clause.",
            "Facts not derivable from the text, including party eligibility, candidate documents, voter signatures and committee decisions, remain external inputs.",
            "A rule record is not a finding of a legal defect.",
        ],
    }
    notes = [
        note for note in data.get("interpretive_notes", [])
        if note.get("provision_id") == row["provision_id"]
    ]
    if notes:
        rule["interpretive_notes"] = notes
    transitional_notes = [
        note for note in data.get("transitional_notes", [])
        if note.get("provision_id") == row["provision_id"]
    ]
    if transitional_notes:
        rule["transitional_notes"] = transitional_notes
    return rule


def render_lean(article: str, rows: list[dict], source_sha256: str) -> str:
    prefix = f"article{safe_name(article)}"
    module = MODULE_NAMES[article]
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw",
        "open LegalNorm",
        "",
        f"/-! Provisional typed formalization of Article {article} of Federal Law No. 67-FZ.",
        f"Source: user-supplied export, SHA-256 {source_sha256}; obtained over unencrypted HTTP and not TLS-authenticated.",
        "Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.",
        "Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.",
        "-/",
        "",
    ]
    for row in rows:
        if row.get("status") == "repealed":
            continue
        suffix = row["provision_id"].split("/paragraph-")[-1]
        name = declaration_name(article, suffix)
        lines.extend([
            f"def {name} : Norm := {{",
            f"  kind := .{row['rule_kind']},",
            f"  who := {json.dumps(row['actor'], ensure_ascii=False)},",
            f"  what := {json.dumps(row['what'], ensure_ascii=False)},",
            f"  quote := {json.dumps(row['quote'], ensure_ascii=False)}",
            "}",
            "",
        ])

    if article == "35":
        lines.extend([
            "def article35PartyEligibilityListPublishedWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)",
            "",
            "def article35PartyListEndorsementWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)",
            "",
            "def article35ListReconsiderationAfterReversalWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 1)",
            "",
            "def article35DecisionDeliveredWithinHours (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 24)",
            "",
            "def article35MunicipalPopulationBelowThreshold (population : Nat) : Bool := decide (population < 3000)",
            "",
            "def article35MunicipalBodyBelowSeatThreshold (deputies : Nat) : Bool := decide (deputies < 15)",
            "",
            "def article35MinimumProportionalMandates (mandates : Nat) : Bool := decide (10 ≤ mandates)",
            "",
            "theorem article35_party_list_publication_period_is_three_days : article35PartyEligibilityListPublishedWithinDays 3 = true ∧ article35PartyEligibilityListPublishedWithinDays 4 = false := by decide",
            "",
            "theorem article35_list_endorsement_period_is_three_days : article35PartyListEndorsementWithinDays 3 = true ∧ article35PartyListEndorsementWithinDays 4 = false := by decide",
            "",
            "theorem article35_reconsideration_period_is_one_day : article35ListReconsiderationAfterReversalWithinDays 1 = true ∧ article35ListReconsiderationAfterReversalWithinDays 2 = false := by decide",
            "",
            "theorem article35_delivery_period_is_one_day : article35DecisionDeliveredWithinHours 24 = true ∧ article35DecisionDeliveredWithinHours 25 = false := by decide",
            "",
            "theorem article35_municipal_population_threshold_is_three_thousand : article35MunicipalPopulationBelowThreshold 2999 = true ∧ article35MunicipalPopulationBelowThreshold 3000 = false := by decide",
            "",
            "theorem article35_municipal_body_threshold_is_fifteen_deputies : article35MunicipalBodyBelowSeatThreshold 14 = true ∧ article35MunicipalBodyBelowSeatThreshold 15 = false := by decide",
            "",
            "theorem article35_minimum_proportional_mandate_count_is_ten : article35MinimumProportionalMandates 10 = true ∧ article35MinimumProportionalMandates 9 = false := by decide",
            "",
        ])
    elif article == "35.1":
        lines.extend([
            "def article35_1FederalSupportThresholdReached (basisPoints : Nat) : Bool := decide (300 ≤ basisPoints)",
            "",
            "def article35_1RegionalSupportThresholdReached (basisPoints : Nat) : Bool := decide (300 ≤ basisPoints)",
            "",
            "def article35_1MunicipalSupportThresholdReached (basisPoints : Nat) : Bool := decide (50 ≤ basisPoints)",
            "",
            "theorem article35_1FederalAndRegionalSupportThreshold_is_three_percent : article35_1FederalSupportThresholdReached 300 = true ∧ article35_1FederalSupportThresholdReached 299 = false := by decide",
            "",
            "theorem article35_1MunicipalHistoryThreshold_is_half_percent : article35_1MunicipalSupportThresholdReached 50 = true ∧ article35_1MunicipalSupportThresholdReached 49 = false := by decide",
            "",
        ])
    elif article == "36":
        lines.extend([
            "def article36RegionalInitiativeGroupLargeEnough (members : Nat) : Bool := decide (20 ≤ members)",
            "",
            "def article36LocalInitiativeGroupLargeEnough (members : Nat) : Bool := decide (10 ≤ members)",
            "",
            "def article36CommissionReviewWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)",
            "",
            "def article36QuestionReviewWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 20)",
            "",
            "def article36FederalAuthoritiesNotifiedWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)",
            "",
            "def article36RegistrationDecisionWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)",
            "",
            "theorem article36_regional_initiative_group_minimum_is_twenty : article36RegionalInitiativeGroupLargeEnough 20 = true ∧ article36RegionalInitiativeGroupLargeEnough 19 = false := by decide",
            "",
            "theorem article36_local_initiative_group_minimum_is_ten : article36LocalInitiativeGroupLargeEnough 10 = true ∧ article36LocalInitiativeGroupLargeEnough 9 = false := by decide",
            "",
            "theorem article36_commission_review_period_is_fifteen_days : article36CommissionReviewWithinDays 15 = true ∧ article36CommissionReviewWithinDays 16 = false := by decide",
            "",
            "theorem article36_question_review_limit_is_twenty_days : article36QuestionReviewWithinDays 20 = true ∧ article36QuestionReviewWithinDays 21 = false := by decide",
            "",
            "theorem article36_notification_period_is_five_days : article36FederalAuthoritiesNotifiedWithinDays 5 = true ∧ article36FederalAuthoritiesNotifiedWithinDays 6 = false := by decide",
            "",
            "theorem article36_registration_decision_period_is_fifteen_days : article36RegistrationDecisionWithinDays 15 = true ∧ article36RegistrationDecisionWithinDays 16 = false := by decide",
            "",
        ])
    else:
        lines.extend([
            "def article37HalfPercentThresholdReached (basisPoints : Nat) : Bool := decide (50 ≤ basisPoints)",
            "",
            "def article37TwoPercentCeilingRespected (basisPoints : Nat) : Bool := decide (basisPoints ≤ 200)",
            "",
            "def article37FivePercentCeilingRespected (basisPoints : Nat) : Bool := decide (basisPoints ≤ 500)",
            "",
            "def article37ThreePercentThresholdReached (basisPoints : Nat) : Bool := decide (300 ≤ basisPoints)",
            "",
            "def article37SingleMemberMinimumSignatureCountMet (signatures : Nat) : Bool := decide (10 ≤ signatures)",
            "",
            "def article37MultiMemberMinimumSignatureCountMet (signatures : Nat) : Bool := decide (60 ≤ signatures)",
            "",
            "def article37LocalReferendumMinimumSignatureCountMet (signatures : Nat) : Bool := decide (25 ≤ signatures)",
            "",
            "def article37RegionalReferendumCollectionPeriodLongEnough (days : Nat) : Bool := decide (30 ≤ days)",
            "",
            "def article37LocalReferendumCollectionPeriodLongEnough (days : Nat) : Bool := decide (20 ≤ days)",
            "",
            "def article37CollectorAgeEligible (age : Nat) : Bool := decide (18 ≤ age)",
            "",
            "def article37SignatureSheetsPerFolderAllowed (sheets : Nat) : Bool := decide (sheets ≤ 100)",
            "",
            "def article37PortalSignaturesWithinHalfQuota (portalSignatures requiredSignatures : Nat) : Bool := decide (2 * portalSignatures ≤ requiredSignatures)",
            "",
            "def article37MunicipalSupportExcessWithinFivePercent (requiredSignatures submittedSignatures : Nat) : Bool := decide (100 * submittedSignatures ≤ 105 * requiredSignatures)",
            "",
            "def article37SmallMunicipalSupportExcessWithinTwo (requiredSignatures submittedSignatures : Nat) : Bool := decide (requiredSignatures < 40 ∧ submittedSignatures ≤ requiredSignatures + 2)",
            "",
            "def article37SupportSheetVerificationWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "",
            "def article37CandidateNotifiedThreeDaysBefore (daysBeforeRegistrationMeeting : Nat) : Bool := decide (3 ≤ daysBeforeRegistrationMeeting)",
            "",
            "theorem article37_half_percent_threshold_is_fifty_basis_points : article37HalfPercentThresholdReached 50 = true ∧ article37HalfPercentThresholdReached 49 = false := by decide",
            "",
            "theorem article37_referendum_two_percent_ceiling_is_two_hundred_basis_points : article37TwoPercentCeilingRespected 200 = true ∧ article37TwoPercentCeilingRespected 201 = false := by decide",
            "",
            "theorem article37_local_referendum_five_percent_ceiling_is_five_hundred_basis_points : article37FivePercentCeilingRespected 500 = true ∧ article37FivePercentCeilingRespected 501 = false := by decide",
            "",
            "theorem article37_three_percent_threshold_is_three_hundred_basis_points : article37ThreePercentThresholdReached 300 = true ∧ article37ThreePercentThresholdReached 299 = false := by decide",
            "",
            "theorem article37_single_member_minimum_signature_count_is_ten : article37SingleMemberMinimumSignatureCountMet 10 = true ∧ article37SingleMemberMinimumSignatureCountMet 9 = false := by decide",
            "",
            "theorem article37_multi_member_minimum_signature_count_is_sixty : article37MultiMemberMinimumSignatureCountMet 60 = true ∧ article37MultiMemberMinimumSignatureCountMet 59 = false := by decide",
            "",
            "theorem article37_local_referendum_minimum_signature_count_is_twenty_five : article37LocalReferendumMinimumSignatureCountMet 25 = true ∧ article37LocalReferendumMinimumSignatureCountMet 24 = false := by decide",
            "",
            "theorem article37_regional_referendum_collection_minimum_is_thirty_days : article37RegionalReferendumCollectionPeriodLongEnough 30 = true ∧ article37RegionalReferendumCollectionPeriodLongEnough 29 = false := by decide",
            "",
            "theorem article37_local_referendum_collection_minimum_is_twenty_days : article37LocalReferendumCollectionPeriodLongEnough 20 = true ∧ article37LocalReferendumCollectionPeriodLongEnough 19 = false := by decide",
            "",
            "theorem article37_signature_collector_minimum_age_is_eighteen : article37CollectorAgeEligible 18 = true ∧ article37CollectorAgeEligible 17 = false := by decide",
            "",
            "theorem article37_folder_limit_is_one_hundred_sheets : article37SignatureSheetsPerFolderAllowed 100 = true ∧ article37SignatureSheetsPerFolderAllowed 101 = false := by decide",
            "",
            "theorem article37_portal_signature_limit_is_half_the_required_total : article37PortalSignaturesWithinHalfQuota 50 100 = true ∧ article37PortalSignaturesWithinHalfQuota 51 100 = false := by decide",
            "",
            "theorem article37_municipal_support_excess_is_at_most_five_percent : article37MunicipalSupportExcessWithinFivePercent 100 105 = true ∧ article37MunicipalSupportExcessWithinFivePercent 100 106 = false := by decide",
            "",
            "theorem article37_small_municipal_support_excess_is_at_most_two : article37SmallMunicipalSupportExcessWithinTwo 39 41 = true ∧ article37SmallMunicipalSupportExcessWithinTwo 39 42 = false := by decide",
            "",
            "theorem article37_support_sheet_verification_period_is_ten_days : article37SupportSheetVerificationWithinDays 10 = true ∧ article37SupportSheetVerificationWithinDays 11 = false := by decide",
            "",
            "theorem article37_candidate_notification_lead_time_is_three_days : article37CandidateNotifiedThreeDaysBefore 3 = true ∧ article37CandidateNotifiedThreeDaysBefore 2 = false := by decide",
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def {prefix}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {ARTICLE_NUMBERS[article]},",
        "  expectedProvisionIds := [" + ", ".join(json.dumps(value, ensure_ascii=False) for value in ids) + "],",
        "  provisions := [",
    ])
    for index, row in enumerate(rows):
        suffix = row["provision_id"].split("/paragraph-")[-1]
        status = "repealed" if row.get("status") == "repealed" else "active"
        rules = "[]" if status == "repealed" else f"[{declaration_name(article, suffix)}]"
        comma = "," if index < len(rows) - 1 else ""
        lines.append(
            f"    {{ id := {json.dumps(row['provision_id'], ensure_ascii=False)}, status := .{status}, rules := {rules} }}{comma}"
        )
    lines.extend([
        "  ]",
        "}",
        "",
        f"theorem {prefix}Coverage_complete : {prefix}Coverage.complete = true := by decide",
        "",
        f"theorem {prefix}Coverage_valid : {prefix}Coverage.valid = true := by decide",
        "",
        "end RFElectionLaw",
        "",
    ])
    return "\n".join(lines)


def flatten(rule: dict) -> dict:
    source = rule["source"]
    return {
        "rule_id": rule["rule_id"],
        "act_id": rule["act_id"],
        "provision_id": rule["provision_id"],
        "rule_family": rule["rule_family"],
        "rule_kind": rule["rule_kind"],
        "status": rule["status"],
        "source_sha256": source["sha256"],
        "source_transport_security": source["transport_security"],
        "source_server_authenticated_by_tls": str(source["server_authenticated_by_tls"]).lower(),
        "current_text_cross_check": rule["current_text_cross_check"]["status"],
        "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"],
        "lean_declarations": ";".join(rule["lean"]["declarations"]),
    }


def export(root: Path) -> dict:
    data = load_metadata(root)
    article_summaries = {}
    all_rules = []

    for article in ARTICLES:
        rows = data["articles"][article]
        rules = [build_rule(article, row, data) for row in rows]
        all_rules.extend(rules)
        (root / "RFElectionLaw" / f"{MODULE_NAMES[article]}.lean").write_text(
            render_lean(article, rows, SOURCE_SHA256), encoding="utf-8"
        )
        jsonl = "".join(
            json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n"
            for rule in rules
        )
        (root / "results" / f"article{article.replace('.', '_')}-rules.jsonl").write_text(
            jsonl, encoding="utf-8"
        )
        with (root / "results" / f"article{article.replace('.', '_')}-rules.csv").open(
            "w", encoding="utf-8-sig", newline=""
        ) as handle:
            writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
            writer.writeheader()
            writer.writerows(flatten(rule) for rule in rules)

        provisional = sum(rule["status"] == "provisional_formalization" for rule in rules)
        summary = {
            "schema_version": 1,
            "dataset": "rules",
            "scope": f"Federal Law No. 67-FZ, Article {article}",
            "rule_count": len(rules),
            "provisional_rule_count": provisional,
            "repealed_provision_count": len(rules) - provisional,
            "rule_kind_counts": dict(sorted(Counter(rule["rule_kind"] for rule in rules).items())),
            "current_text_cross_check": data["current_text_cross_checks"][article],
            "source_sha256": [SOURCE_SHA256],
            "source_transport": "unencrypted_http",
            "source_authenticated_by_tls": False,
            "archived_official_source_file_count": 0,
            "repository_user_copy": {
                "status": "user_supplied_http_copy_archived",
                "path": "sources/user-provided/2026-12-11/fz-67-2002.mht",
                "byte_length": 1147641,
                "sha256": SOURCE_SHA256,
                "transport_security": "unencrypted_http",
                "server_authenticated_by_tls": False,
            },
            "coverage_effect": "none; 67-FZ remains locator_recorded",
        }
        note_subset = [
            note for note in data.get("interpretive_notes", [])
            if note["provision_id"].startswith(f"article-{article}/")
        ]
        if note_subset:
            summary["interpretive_notes"] = note_subset
        transitional_note_subset = [
            note for note in data.get("transitional_notes", [])
            if note["provision_id"].startswith(f"article-{article}/")
        ]
        if transitional_note_subset:
            summary["transitional_notes"] = transitional_note_subset
        (root / "results" / f"article{article.replace('.', '_')}-summary.json").write_text(
            json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
        article_summaries[article] = {
            key: summary[key]
            for key in (
                "rule_count", "provisional_rule_count", "repealed_provision_count",
                "rule_kind_counts", "current_text_cross_check",
            )
        }

    combined = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Articles 35, 35.1, 36 and 37",
        "rule_count": len(all_rules),
        "provisional_rule_count": sum(
            rule["status"] == "provisional_formalization" for rule in all_rules
        ),
        "repealed_provision_count": sum(
            rule["status"] == "repealed_provision_retained_for_history" for rule in all_rules
        ),
        "article_summaries": article_summaries,
        "source_sha256": SOURCE_SHA256,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "coverage_effect": "none; 67-FZ remains locator_recorded",
        "interpretive_note_count": len(data.get("interpretive_notes", [])),
        "transitional_note_count": len(data.get("transitional_notes", [])),
    }
    (root / "results" / "articles35-37-summary.json").write_text(
        json.dumps(combined, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    return combined


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    print(json.dumps(export(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
