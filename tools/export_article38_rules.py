#!/usr/bin/env python3
"""Export the provisional, source-traceable formalization of Article 38 of 67-FZ."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import Counter
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"
SOURCE_PATH = "sources/user-provided/2026-12-11/fz-67-2002.mht"
CROSS_CHECK_URL = "https://www.consultant.ru/document/cons_doc_LAW_37119/32f345a13c6ae8d5afd61eb2746dcd75354a2663/"
MODULE_NAME = "Article38"
FAMILY = "candidate_registration_and_signature_review"
ALLOWED_KINDS = {
    "duty", "prohibition", "permission", "power", "right", "procedure",
    "exception", "responsibility", "effect", "delegation", "other", "repeal",
}
MAIN_IDS = [
    "1", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7",
    "2", "3", "3.1", "4", "5", "6", "6.1", "6.2", "6.3", "6.4",
    "6.5", "6.6", "7",
    *(str(number) for number in range(8, 16)),
    "16", *(f"16.{number}" for number in range(1, 6)),
    "17", "18", "18.1", *(str(number) for number in range(19, 39)),
]
NESTED_IDS = {
    "1.2": ["a", "b", "v", "g"],
    "1.4": ["a", "b", "v", "g", "d", "e", "e.1", "zh"],
    "6.4": ["a", "b", "v", "g", "d", "e", "zh", "z", "i", "k", "l", "m", "n", "o"],
    "24": ["a", "a.1", "a.2", "a.3", "b", "v", "v.1", "v.2", "g", "g.1",
           "d", "d.1", "e", "zh", "z", "i", "k", "l", "m", "n", "o"],
    "25": ["a", "b", "b.1", "b.2", "b.3", "v", "v.1", "g", "d", "e",
           "zh", "z", "i", "k", "l", "m", "n"],
    "26": ["a", "b", "v", "v.1", "v.2", "g", "d", "e", "zh", "z", "i"],
}
EXPECTED_IDS = [
    f"article-38/paragraph-{number}"
    for number in MAIN_IDS
    for _ in [0]
]  # Expanded below to keep the statutory reading order explicit.
EXPECTED_IDS = []
for number in MAIN_IDS:
    EXPECTED_IDS.append(f"article-38/paragraph-{number}")
    EXPECTED_IDS.extend(
        f"article-38/paragraph-{number}.{suffix}"
        for suffix in NESTED_IDS.get(number, [])
    )
REPEALED = {
    *(f"article-38/paragraph-{number}" for number in range(8, 16)),
    *(f"article-38/paragraph-16.{number}" for number in range(1, 6)),
    "article-38/paragraph-24.n",
    "article-38/paragraph-25.m",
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


def declaration_name(suffix: str) -> str:
    return f"article38NormP{safe_name(suffix)}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / "data" / "article38_metadata.json").read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002":
        raise ValueError("unsupported metadata schema or act")

    source = data["source"]
    if source["sha256"] != SOURCE_SHA256:
        raise ValueError("source digest mismatch")
    if source["transport_security"] != "unencrypted_http":
        raise ValueError("unexpected source transport")
    if source["server_authenticated_by_tls"] is not False:
        raise ValueError("user-provided HTTP copy must not be marked TLS-authenticated")
    if source["edition_date_reported"] != "2026-07-26":
        raise ValueError("unexpected reported edition date")
    if source["source_path"] != SOURCE_PATH:
        raise ValueError("unexpected archived user-copy path")

    source_bytes = (root / SOURCE_PATH).read_bytes()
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
            self.parts: list[str] = []

        def handle_data(self, value: str) -> None:
            if value.strip():
                self.parts.append(value)

    parser = TextOnly()
    parser.feed(html)
    corpus = normalize(" ".join(parser.parts))

    rows = data["articles"].get("38", [])
    ids = [row["provision_id"] for row in rows]
    if ids != EXPECTED_IDS:
        raise ValueError(
            f"Article 38 inventory/order mismatch: expected {len(EXPECTED_IDS)} nodes, got {len(ids)}"
        )
    if len(set(ids)) != len(ids):
        raise ValueError("Article 38 contains duplicate provision ids")

    cross_check = data["current_text_cross_check"]
    if cross_check.get("url") != CROSS_CHECK_URL:
        raise ValueError("unexpected secondary cross-check URL")
    if cross_check.get("provider") != "ConsultantPlus":
        raise ValueError("secondary cross-check provider mismatch")
    if cross_check.get("edition_date_reported") != "2026-07-26":
        raise ValueError("secondary cross-check edition mismatch")

    quote_errors = []
    for row in rows:
        status = row.get("status", "active")
        expected_status = "repealed" if row["provision_id"] in REPEALED else "active"
        if status != expected_status:
            raise ValueError(
                f"{row['provision_id']}: expected {expected_status}, got {status}"
            )
        if row["rule_kind"] not in ALLOWED_KINDS:
            raise ValueError(f"{row['provision_id']}: unsupported rule kind")
        if (status == "repealed") != (row["rule_kind"] == "repeal"):
            raise ValueError(f"{row['provision_id']}: repeal status/kind mismatch")
        if not row.get("actor", "").strip() or not row.get("what", "").strip():
            raise ValueError(f"{row['provision_id']}: actor and formal rule are required")
        quote = normalize(row.get("quote", ""))
        if not quote or quote not in corpus:
            quote_errors.append(row["provision_id"])

    if quote_errors:
        raise ValueError("quotes absent from archived MHTML: " + ", ".join(quote_errors))

    amendment = data["official_amendment_reference"]
    if amendment.get("archive_status") != "official_locator_recorded_text_not_archived":
        raise ValueError("Federal Law No. 261-FZ must not be represented as an archived official binary")
    if amendment.get("official_publication_url") != "https://publication.pravo.gov.ru/document/0001202607260020":
        raise ValueError("unexpected official publication locator")

    transitions = data.get("transitional_notes", [])
    if not any(
        item.get("provision_id") == "article-38/paragraph-18.1"
        and "only to legal relationships" in item.get("note", "")
        and "after 26 July 2026" in item.get("note", "")
        for item in transitions
    ):
        raise ValueError("Article 38(18.1) temporal applicability note is missing")

    return data


def build_rule(row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row.get("status", "active") == "active"
    declarations = [declaration_name(suffix)] if active else []
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art38-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "provision_id": row["provision_id"],
        "rule_family": FAMILY,
        "rule_kind": row["rule_kind"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": {
            **data["source"],
            "source_basis": "user_supplied_export",
            "reported_source_url": data["source"]["reported_url"],
        },
        "current_text_cross_check": data["current_text_cross_check"],
        "quote": row["quote"],
        "formal_rule": {
            "actor": row["actor"],
            "rule": row["what"],
            "conditions": row.get("conditions", []),
            "exceptions": row.get("exceptions", []),
            "deadline": row.get("deadline", ""),
        },
        "lean": {
            "module": f"RFElectionLaw.{MODULE_NAME}",
            "declarations": declarations,
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied consolidated text is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check and does not replace an official HTTPS capture.",
            "The official publication locator for Federal Law No. 261-FZ is recorded, but the official binary publication has not been archived in this repository.",
            "Article 38(18.1) is limited to elections appointed after the entry into force of Federal Law No. 261-FZ; the election appointment date is an external input.",
            "Whether documents, signatures, filings, court acts or committee decisions satisfy a legal rule remains a fact-dependent external input.",
            "A rule record is not a finding of a legal defect.",
        ],
    }
    for key in ("interpretive_notes", "transitional_notes"):
        notes = [
            note for note in data.get(key, [])
            if note.get("provision_id") == row["provision_id"]
        ]
        if notes:
            rule[key] = notes
    return rule


def render_lean(rows: list[dict], source_sha256: str) -> str:
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw",
        "open LegalNorm",
        "",
        "/-! Provisional typed formalization of Article 38 of Federal Law No. 67-FZ.",
        f"Source: user-provided consolidated MHTML, SHA-256 {source_sha256}; received over unencrypted HTTP, not TLS-authenticated.",
        "The original user copy is archived byte-for-byte; Federal Law No. 261-FZ is recorded as an official locator but its official binary text is not archived here.",
        "Every separately numbered paragraph and nested lettered subparagraph represented in the source is inventoried.",
        "Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.",
        "-/",
        "",
    ]
    for row in rows:
        if row.get("status") == "repealed":
            continue
        suffix = row["provision_id"].split("/paragraph-")[-1]
        name = declaration_name(suffix)
        lines.extend([
            f"def {name} : Norm := {{",
            f"  kind := .{row['rule_kind']},",
            f"  who := {json.dumps(row['actor'], ensure_ascii=False)},",
            f"  what := {json.dumps(row['what'], ensure_ascii=False)},",
            f"  quote := {json.dumps(row['quote'], ensure_ascii=False)}",
            "}",
            "",
        ])

    predicates = [
        ("article38SignatureOverageWithinTenPercent", "(required submitted : Nat) : Bool := decide (100 * submitted ≤ 110 * required)", "theorem article38_signature_overage_is_at_most_ten_percent : article38SignatureOverageWithinTenPercent 100 110 = true ∧ article38SignatureOverageWithinTenPercent 100 111 = false := by decide"),
        ("article38SmallSignatureOverageWithinFour", "(required submitted : Nat) : Bool := decide (required < 40 ∧ submitted ≤ required + 4)", "theorem article38_small_signature_overage_is_at_most_four : article38SmallSignatureOverageWithinFour 39 43 = true ∧ article38SmallSignatureOverageWithinFour 39 44 = false := by decide"),
        ("article38VerificationSampleAtLeastTwentyPercent", "(required sampled : Nat) : Bool := decide (5 * sampled ≥ required)", "theorem article38_signature_verification_sample_is_at_least_twenty_percent : article38VerificationSampleAtLeastTwentyPercent 100 20 = true ∧ article38VerificationSampleAtLeastTwentyPercent 100 19 = false := by decide"),
        ("article38NoticeAtLeastThreeDaysBeforeMeeting", "(daysBefore : Nat) : Bool := decide (3 ≤ daysBefore)", "theorem article38_candidate_notice_lead_time_is_three_days : article38NoticeAtLeastThreeDaysBeforeMeeting 3 = true ∧ article38NoticeAtLeastThreeDaysBeforeMeeting 2 = false := by decide"),
        ("article38CorrectionsAtLeastOneDayBeforeMeeting", "(daysBefore : Nat) : Bool := decide (1 ≤ daysBefore)", "theorem article38_document_correction_deadline_is_one_day_before : article38CorrectionsAtLeastOneDayBeforeMeeting 1 = true ∧ article38CorrectionsAtLeastOneDayBeforeMeeting 0 = false := by decide"),
        ("article38CommissionDecisionWithinTenDays", "(daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)", "theorem article38_commission_decision_maximum_is_ten_days : article38CommissionDecisionWithinTenDays 10 = true ∧ article38CommissionDecisionWithinTenDays 11 = false := by decide"),
        ("article38LateDocumentsWithinFiveDays", "(daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)", "theorem article38_late_registration_documents_due_within_five_days : article38LateDocumentsWithinFiveDays 5 = true ∧ article38LateDocumentsWithinFiveDays 6 = false := by decide"),
        ("article38LateDocumentsAtLeastFifteenDaysBeforeVoting", "(daysBefore : Nat) : Bool := decide (15 ≤ daysBefore)", "theorem article38_late_documents_are_due_at_least_fifteen_days_before_voting : article38LateDocumentsAtLeastFifteenDaysBeforeVoting 15 = true ∧ article38LateDocumentsAtLeastFifteenDaysBeforeVoting 14 = false := by decide"),
        ("article38RegistrationDecisionAtLeastEightDaysBeforeVoting", "(daysBefore : Nat) : Bool := decide (8 ≤ daysBefore)", "theorem article38_registration_decision_is_at_least_eight_days_before_voting : article38RegistrationDecisionAtLeastEightDaysBeforeVoting 8 = true ∧ article38RegistrationDecisionAtLeastEightDaysBeforeVoting 7 = false := by decide"),
        ("article38ReferendumDocumentsForwardedWithinFifteenDays", "(daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)", "theorem article38_referendum_documents_forwarded_within_fifteen_days : article38ReferendumDocumentsForwardedWithinFifteenDays 15 = true ∧ article38ReferendumDocumentsForwardedWithinFifteenDays 16 = false := by decide"),
        ("article38RefusalDecisionDeliveredWithinTwentyFourHours", "(hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 24)", "theorem article38_refusal_decision_delivered_within_one_day : article38RefusalDecisionDeliveredWithinTwentyFourHours 24 = true ∧ article38RefusalDecisionDeliveredWithinTwentyFourHours 25 = false := by decide"),
        ("article38ReferendumReinitiationAfterTwoYears", "(yearsElapsed : Nat) : Bool := decide (2 ≤ yearsElapsed)", "theorem article38_referendum_reinitiation_restriction_is_two_years : article38ReferendumReinitiationAfterTwoYears 2 = true ∧ article38ReferendumReinitiationAfterTwoYears 1 = false := by decide"),
        ("article38ListCandidateWithdrawalAtLeastFifteenDaysBeforeVoting", "(daysBefore : Nat) : Bool := decide (15 ≤ daysBefore)", "theorem article38_list_candidate_withdrawal_cutoff_is_fifteen_days : article38ListCandidateWithdrawalAtLeastFifteenDaysBeforeVoting 15 = true ∧ article38ListCandidateWithdrawalAtLeastFifteenDaysBeforeVoting 14 = false := by decide"),
        ("article38DirectCandidateWithdrawalAtLeastFiveDaysBeforeVoting", "(daysBefore : Nat) : Bool := decide (5 ≤ daysBefore)", "theorem article38_direct_candidate_withdrawal_cutoff_is_five_days : article38DirectCandidateWithdrawalAtLeastFiveDaysBeforeVoting 5 = true ∧ article38DirectCandidateWithdrawalAtLeastFiveDaysBeforeVoting 4 = false := by decide"),
        ("article38ForcedWithdrawalAtLeastOneDayBeforeVoting", "(daysBefore : Nat) : Bool := decide (1 ≤ daysBefore)", "theorem article38_forced_candidate_withdrawal_cutoff_is_one_day : article38ForcedWithdrawalAtLeastOneDayBeforeVoting 1 = true ∧ article38ForcedWithdrawalAtLeastOneDayBeforeVoting 0 = false := by decide"),
        ("article38PartyWithdrawalAtLeastFiveDaysBeforeVoting", "(daysBefore : Nat) : Bool := decide (5 ≤ daysBefore)", "theorem article38_party_withdrawal_cutoff_is_five_days : article38PartyWithdrawalAtLeastFiveDaysBeforeVoting 5 = true ∧ article38PartyWithdrawalAtLeastFiveDaysBeforeVoting 4 = false := by decide"),
        ("article38ExtraNominationDeferralWithinThreeMonths", "(months : Nat) : Bool := decide (months ≤ 3)", "theorem article38_additional_nomination_deferral_is_at_most_three_months : article38ExtraNominationDeferralWithinThreeMonths 3 = true ∧ article38ExtraNominationDeferralWithinThreeMonths 4 = false := by decide"),
        ("article38SingleCandidateElectionThresholdAtLeastFiftyPercent", "(basisPoints : Nat) : Bool := decide (5000 ≤ basisPoints)", "theorem article38_single_candidate_election_threshold_is_fifty_percent : article38SingleCandidateElectionThresholdAtLeastFiftyPercent 5000 = true ∧ article38SingleCandidateElectionThresholdAtLeastFiftyPercent 4999 = false := by decide"),
        ("article38SenatorCandidateReplacementWithinTwoDays", "(daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 2)", "theorem article38_senator_candidate_replacement_period_is_two_days : article38SenatorCandidateReplacementWithinTwoDays 2 = true ∧ article38SenatorCandidateReplacementWithinTwoDays 3 = false := by decide"),
        ("article38FederalListForcedWithdrawalMoreThanQuarter", "(total withdrawn : Nat) : Bool := decide (4 * withdrawn > total)", "theorem article38_federal_list_forced_withdrawal_exceeds_one_quarter : article38FederalListForcedWithdrawalMoreThanQuarter 100 26 = true ∧ article38FederalListForcedWithdrawalMoreThanQuarter 100 25 = false := by decide"),
        ("article38RegionalOrLocalListForcedWithdrawalMoreThanHalf", "(total withdrawn : Nat) : Bool := decide (2 * withdrawn > total)", "theorem article38_regional_or_local_list_forced_withdrawal_exceeds_one_half : article38RegionalOrLocalListForcedWithdrawalMoreThanHalf 100 51 = true ∧ article38RegionalOrLocalListForcedWithdrawalMoreThanHalf 100 50 = false := by decide"),
        ("article38ConvictionNoticeHourCutoff", "(hourOfNextLocalDay : Nat) : Bool := decide (hourOfNextLocalDay ≤ 18)", "theorem article38_conviction_notice_cutoff_is_eighteen_local_time : article38ConvictionNoticeHourCutoff 18 = true ∧ article38ConvictionNoticeHourCutoff 19 = false := by decide"),
    ]
    for name, signature, theorem in predicates:
        lines.extend([
            f"def {name} {signature}",
            "",
            theorem,
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        "def article38Coverage : ArticleCoverage := {",
        "  articleNumber := 38,",
        "  expectedProvisionIds := [" + ", ".join(json.dumps(value) for value in ids) + "],",
        "  provisions := [",
    ])
    for index, row in enumerate(rows):
        suffix = row["provision_id"].split("/paragraph-")[-1]
        status = "repealed" if row.get("status") == "repealed" else "active"
        rules = "[]" if status == "repealed" else f"[{declaration_name(suffix)}]"
        comma = "," if index < len(rows) - 1 else ""
        lines.append(
            f"    {{ id := {json.dumps(row['provision_id'])}, status := .{status}, rules := {rules} }}{comma}"
        )
    lines.extend([
        "  ]",
        "}",
        "",
        "theorem article38Coverage_complete : article38Coverage.complete = true := by decide",
        "",
        "theorem article38Coverage_valid : article38Coverage.valid = true := by decide",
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
    rows = data["articles"]["38"]
    rules = [build_rule(row, data) for row in rows]

    (root / "RFElectionLaw" / "Article38.lean").write_text(
        render_lean(rows, SOURCE_SHA256), encoding="utf-8"
    )
    jsonl = "".join(
        json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n"
        for rule in rules
    )
    (root / "results" / "article38-rules.jsonl").write_text(jsonl, encoding="utf-8")
    with (root / "results" / "article38-rules.csv").open(
        "w", encoding="utf-8-sig", newline=""
    ) as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)

    provisional = sum(rule["status"] == "provisional_formalization" for rule in rules)
    summary = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Article 38",
        "rule_count": len(rules),
        "provisional_rule_count": provisional,
        "repealed_provision_count": len(rules) - provisional,
        "rule_kind_counts": dict(sorted(Counter(rule["rule_kind"] for rule in rules).items())),
        "current_text_cross_check": data["current_text_cross_check"],
        "source_sha256": [SOURCE_SHA256],
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "archived_official_source_file_count": 0,
        "repository_user_copy": {
            "status": "user_supplied_http_copy_archived",
            "path": SOURCE_PATH,
            "byte_length": 1147641,
            "sha256": SOURCE_SHA256,
            "transport_security": "unencrypted_http",
            "server_authenticated_by_tls": False,
        },
        "official_amendment_reference": data["official_amendment_reference"],
        "coverage_effect": "none; 67-FZ remains locator_recorded",
        "interpretive_notes": data.get("interpretive_notes", []),
        "transitional_notes": data.get("transitional_notes", []),
    }
    (root / "results" / "article38-summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    return summary


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    print(json.dumps(export(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
