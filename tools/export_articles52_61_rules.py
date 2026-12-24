#!/usr/bin/env python3
"""Export source-traceable provisional formalizations of Articles 52–61 of 67-FZ."""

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
METADATA_PATH = "data/articles52_61_metadata.json"
ARTICLES = tuple(str(number) for number in range(52, 62))
EXPECTED_COUNTS = {
    "52": 8, "53": 9, "54": 12, "55": 1, "56": 17,
    "57": 15, "58": 48, "59": 19, "60": 14, "61": 20,
}
REPEALED = {
    "article-54/paragraph-4",
    "article-57/paragraph-4",
    "article-57/paragraph-5",
    "article-58/paragraph-5.d",
    "article-58/paragraph-7.repealed",
    "article-59/paragraph-3.g",
    "article-59/paragraph-10",
    "article-61/paragraph-3.g",
    "article-61/paragraph-5",
}
FAMILIES = {
    "52": "print_media_campaign_conditions",
    "53": "public_campaign_events",
    "54": "campaign_material_production_and_distribution",
    "55": "referendum_project_text_access",
    "56": "campaign_restrictions",
    "57": "election_and_referendum_public_financing",
    "58": "election_and_referendum_fund_creation",
    "59": "election_and_referendum_fund_expenditure",
    "60": "financial_audit_services",
    "61": "voting_room_and_information_stand",
}
ALLOWED_KINDS = {
    "duty", "prohibition", "permission", "power", "right", "procedure",
    "exception", "responsibility", "effect", "delegation", "other", "repeal",
}
FIELDS = [
    "rule_id", "act_id", "provision_id", "article", "rule_family", "rule_kind",
    "status", "source_sha256", "source_transport_security",
    "source_server_authenticated_by_tls", "current_text_cross_check",
    "quote", "formal_rule", "lean_module", "lean_declarations",
]


def normalize(value: str) -> str:
    return " ".join(value.replace(chr(160), " ").split())


def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_]", "_", value)


def declaration_name(article: str, suffix: str) -> str:
    return f"article{article}NormP{safe_name(suffix)}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / METADATA_PATH).read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002":
        raise ValueError("unsupported metadata schema or act")
    if data.get("batch") != "articles-52-61":
        raise ValueError("unexpected batch identifier")

    source = data["source"]
    if source["sha256"] != SOURCE_SHA256 or source["source_path"] != SOURCE_PATH:
        raise ValueError("source digest or path mismatch")
    if source["transport_security"] != "unencrypted_http":
        raise ValueError("user-provided copy must remain marked as unencrypted HTTP")
    if source["server_authenticated_by_tls"] is not False:
        raise ValueError("user-provided copy must not be marked TLS-authenticated")
    if source["edition_date_reported"] != "2026-07-26":
        raise ValueError("unexpected source edition date")

    source_bytes = (root / SOURCE_PATH).read_bytes()
    if len(source_bytes) != source["byte_length"]:
        raise ValueError("archived source byte length mismatch")
    if hashlib.sha256(source_bytes).hexdigest() != SOURCE_SHA256:
        raise ValueError("archived source SHA-256 mismatch")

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

    cross_checks = data.get("current_text_cross_checks", {})
    total = 0
    actual_repealed = set()
    for article in ARTICLES:
        rows = data["articles"].get(article, [])
        if len(rows) != EXPECTED_COUNTS[article]:
            raise ValueError(
                f"Article {article}: expected {EXPECTED_COUNTS[article]} provisions, got {len(rows)}"
            )
        ids = [row["provision_id"] for row in rows]
        if len(ids) != len(set(ids)):
            raise ValueError(f"Article {article}: duplicate provision id")
        if any(not value.startswith(f"article-{article}/paragraph-") for value in ids):
            raise ValueError(f"Article {article}: provision id is outside its article")

        check = cross_checks.get(article, {})
        if check.get("provider") != "ConsultantPlus":
            raise ValueError(f"Article {article}: cross-check provider mismatch")
        if check.get("edition_date_reported") != "2026-07-26":
            raise ValueError(f"Article {article}: cross-check edition mismatch")
        if check.get("status") != "secondary_reference_cross_check_only":
            raise ValueError(f"Article {article}: cross-check must remain secondary")
        if not check.get("url", "").startswith(
            "https://www.consultant.ru/document/cons_doc_LAW_37119/"
        ):
            raise ValueError(f"Article {article}: unexpected cross-check URL")

        for row in rows:
            provision_id = row["provision_id"]
            status = row.get("status", "active")
            expected_status = "repealed" if provision_id in REPEALED else "active"
            if status != expected_status:
                raise ValueError(
                    f"{provision_id}: expected {expected_status}, got {status}"
                )
            if row["rule_kind"] not in ALLOWED_KINDS:
                raise ValueError(f"{provision_id}: unsupported rule kind")
            if (status == "repealed") != (row["rule_kind"] == "repeal"):
                raise ValueError(f"{provision_id}: repeal status/kind mismatch")
            if not row.get("actor", "").strip() or not row.get("what", "").strip():
                raise ValueError(f"{provision_id}: actor and formal rule are required")
            quote = normalize(row.get("quote", ""))
            if not quote or quote not in corpus:
                raise ValueError(f"{provision_id}: quote absent from archived MHTML")
            if status == "repealed":
                actual_repealed.add(provision_id)
        total += len(rows)

    if total != 163:
        raise ValueError(f"expected 163 total provisions, got {total}")
    if actual_repealed != REPEALED:
        raise ValueError(f"repealed provision inventory mismatch: {actual_repealed ^ REPEALED}")

    amendments = {item["citation"]: item for item in data["official_amendment_references"]}
    law99 = amendments.get("Федеральный закон от 15.05.2024 № 99-ФЗ")
    law115 = amendments.get("Федеральный закон от 23.05.2025 № 115-ФЗ")
    law130 = amendments.get("Федеральный закон от 02.05.2026 № 130-ФЗ")
    if not law99 or law99.get("publication_number") != "0001202405150026":
        raise ValueError("Federal Law No. 99-FZ official locator is missing")
    if law99.get("archive_status") != "official_locator_recorded_text_not_archived":
        raise ValueError("Federal Law No. 99-FZ binary must not be marked as archived")
    if not law115 or law115.get("official_publication_url") is not None:
        raise ValueError("unverified Federal Law No. 115-FZ locator must remain unset")
    if law115.get("archive_status") != "official_locator_not_verified_text_not_archived":
        raise ValueError("Federal Law No. 115-FZ source status mismatch")
    if not law130 or law130.get("publication_number") != "0001202605020015":
        raise ValueError("Federal Law No. 130-FZ official locator is missing")
    if law130.get("archive_status") != "official_locator_recorded_text_not_archived":
        raise ValueError("Federal Law No. 130-FZ binary must not be marked as archived")

    transition_ids = {note["provision_id"] for note in data.get("transitional_notes", [])}
    required = {
        "article-52/paragraph-1", "article-54/paragraph-5",
        "article-56/paragraph-1", "article-57/paragraph-1",
        "article-58/paragraph-1", "article-58/paragraph-11",
        "article-58/paragraph-12", "article-59/paragraph-8", "article-59/paragraph-9.1",
        "article-60/paragraph-1", "article-61/paragraph-2",
        "article-61/paragraph-3", "article-61/paragraph-4",
    }
    if not required.issubset(transition_ids):
        raise ValueError(f"missing transitional notes: {required - transition_ids}")
    if "article-59/paragraph-2" in transition_ids:
        raise ValueError("Article 59(2) must not carry the 130-FZ publication transition")
    if not any(
        item["provision_id"] == "article-58/paragraph-11"
        and "after 1 January 2026" in item["note"]
        and "after 1 January 2028" in item["note"]
        for item in data["transitional_notes"]
    ):
        raise ValueError("Article 58(11) dual transition dates are missing")
    if not any(
        item["provision_id"] == "article-58/paragraph-12"
        and "after 1 January 2026" in item["note"]
        and "after 1 January 2028" in item["note"]
        for item in data["transitional_notes"]
    ):
        raise ValueError("Article 58(12) dual transition dates are missing")

    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row.get("status", "active") == "active"
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article}-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "article": int(article),
        "provision_id": row["provision_id"],
        "rule_family": FAMILIES[article],
        "rule_kind": row["rule_kind"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": {
            **data["source"],
            "source_basis": "user_supplied_export",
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
            "module": f"RFElectionLaw.Article{article}",
            "declarations": [declaration_name(article, suffix)] if active else [],
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied consolidated text is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check and does not replace an official HTTPS capture.",
            "Official amendment locators and binary archives are tracked separately; no official amendment binary for this batch is archived.",
            "Appointment-date transition conditions are external inputs; this module does not select an applicable edition without the appointment date.",
            "Whether a person, donor, contribution, campaign act, public purchase, bank operation or commission action meets a rule remains a fact-dependent external input.",
            "A rule record is not a finding of a legal violation.",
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


def render_lean(article: str, rows: list[dict], source_sha256: str) -> str:
    prefix = f"article{article}"
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw",
        "open LegalNorm",
        "",
        f"/-! Provisional typed formalization of Article {article} of Federal Law No. 67-FZ.",
        f"Source: user-provided consolidated MHTML, SHA-256 {source_sha256}; received over unencrypted HTTP, not TLS-authenticated.",
        "ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.",
        "The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.",
        "Repealed provisions remain visible in coverage but have no active Norm declaration.",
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

    if article == "53":
        lines.extend([
            "def article53RoomNoticeWithinOneDay (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 1)",
            "def article53MeetingRequestWithinThreeDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)",
            "theorem article53_room_notice_deadline_is_next_day : article53RoomNoticeWithinOneDay 1 = true ∧ article53RoomNoticeWithinOneDay 2 = false := by decide",
            "theorem article53_meeting_request_review_deadline_is_three_days : article53MeetingRequestWithinThreeDays 3 = true ∧ article53MeetingRequestWithinThreeDays 4 = false := by decide",
            "",
        ])
    if article == "54":
        lines.extend([
            "def article54SpecialAgitationPlacesDeadlineMet (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≥ 30)",
            "theorem article54_special_place_deadline_is_at_least_thirty_days : article54SpecialAgitationPlacesDeadlineMet 30 = true ∧ article54SpecialAgitationPlacesDeadlineMet 29 = false := by decide",
            "",
        ])
    if article == "55":
        lines.extend([
            "def article55ReferendumTextAvailableThirtyDaysBefore (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≥ 30)",
            "theorem article55_project_text_access_deadline_is_thirty_days : article55ReferendumTextAvailableThirtyDaysBefore 30 = true ∧ article55ReferendumTextAvailableThirtyDaysBefore 29 = false := by decide",
            "",
        ])
    if article == "57":
        lines.extend([
            "def article57BudgetFinancingWithinTenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "theorem article57_budget_financing_deadline_is_ten_days : article57BudgetFinancingWithinTenDays 10 = true ∧ article57BudgetFinancingWithinTenDays 11 = false := by decide",
            "",
        ])
    if article == "58":
        lines.extend([
            "def article58MunicipalFundExceptionThresholdMet (registeredElectors : Nat) : Bool := decide (registeredElectors ≤ 5000)",
            "def article58RuralNoSpecialAccountSpendingThresholdMet (spendingRubles : Nat) : Bool := decide (spendingRubles ≤ 15000)",
            "def article58PreRegistrationSpendingWithinThirtyPercent (spendingPercent : Nat) : Bool := decide (spendingPercent ≤ 30)",
            "theorem article58_municipal_fund_exception_ceiling_is_five_thousand : article58MunicipalFundExceptionThresholdMet 5000 = true ∧ article58MunicipalFundExceptionThresholdMet 5001 = false := by decide",
            "theorem article58_rural_no_special_account_threshold_is_fifteen_thousand_rubles : article58RuralNoSpecialAccountSpendingThresholdMet 15000 = true ∧ article58RuralNoSpecialAccountSpendingThresholdMet 15001 = false := by decide",
            "theorem article58_pre_registration_spending_cap_is_thirty_percent : article58PreRegistrationSpendingWithinThirtyPercent 30 = true ∧ article58PreRegistrationSpendingWithinThirtyPercent 31 = false := by decide",
            "",
        ])
    if article == "59":
        lines.extend([
            "def article59FinancialReportWithinThirtyDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 30)",
            "def article59ReportCopyPublishedWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)",
            "def article59UnusedFundsTransferredAfterSixtyDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≥ 60)",
            "theorem article59_financial_report_deadline_is_thirty_days : article59FinancialReportWithinThirtyDays 30 = true ∧ article59FinancialReportWithinThirtyDays 31 = false := by decide",
            "theorem article59_report_copy_deadline_is_five_days : article59ReportCopyPublishedWithinFiveDays 5 = true ∧ article59ReportCopyPublishedWithinFiveDays 6 = false := by decide",
            "theorem article59_bank_transfer_threshold_is_sixty_days : article59UnusedFundsTransferredAfterSixtyDays 60 = true ∧ article59UnusedFundsTransferredAfterSixtyDays 59 = false := by decide",
            "",
        ])
    if article == "60":
        lines.extend([
            "def article60SpecialistSecondmentDeadlineMet (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 1)",
            "def article60SpecialistSecondmentDurationWithinSixMonths (months : Nat) : Bool := decide (months ≤ 6)",
            "theorem article60_specialist_secondment_deadline_is_one_month : article60SpecialistSecondmentDeadlineMet 1 = true ∧ article60SpecialistSecondmentDeadlineMet 2 = false := by decide",
            "theorem article60_specialist_secondment_duration_cap_is_six_months : article60SpecialistSecondmentDurationWithinSixMonths 6 = true ∧ article60SpecialistSecondmentDurationWithinSixMonths 7 = false := by decide",
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def {prefix}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {int(article)},",
        "  expectedProvisionIds := [" + ", ".join(json.dumps(value) for value in ids) + "],",
        "  provisions := [",
    ])
    for index, row in enumerate(rows):
        suffix = row["provision_id"].split("/paragraph-")[-1]
        status = "repealed" if row.get("status") == "repealed" else "active"
        rules = "[]" if status == "repealed" else f"[{declaration_name(article, suffix)}]"
        comma = "," if index < len(rows) - 1 else ""
        lines.append(
            f"    {{ id := {json.dumps(row['provision_id'])}, status := .{status}, rules := {rules} }}{comma}"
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
        "article": rule["article"],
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
    all_rules = []
    summaries = {}

    for article in ARTICLES:
        rows = data["articles"][article]
        rules = [build_rule(article, row, data) for row in rows]
        all_rules.extend(rules)
        (root / "RFElectionLaw" / f"Article{article}.lean").write_text(
            render_lean(article, rows, SOURCE_SHA256), encoding="utf-8"
        )
        stem = f"article{article}"
        (root / "results" / f"{stem}-rules.jsonl").write_text(
            "".join(
                json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n"
                for rule in rules
            ),
            encoding="utf-8",
        )
        with (root / "results" / f"{stem}-rules.csv").open(
            "w", encoding="utf-8-sig", newline=""
        ) as handle:
            writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
            writer.writeheader()
            writer.writerows(flatten(rule) for rule in rules)

        provisional = sum(rule["status"] == "provisional_formalization" for rule in rules)
        interpretive = [
            note for note in data.get("interpretive_notes", [])
            if note["provision_id"].startswith(f"article-{article}/")
        ]
        transitional = [
            note for note in data.get("transitional_notes", [])
            if note["provision_id"].startswith(f"article-{article}/")
        ]
        summary = {
            "schema_version": 1,
            "dataset": "rules",
            "scope": f"Federal Law No. 67-FZ, Article {article}",
            "article_title": data["article_titles"][article],
            "structural_provision_count": len(rows),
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
                "path": SOURCE_PATH,
                "byte_length": data["source"]["byte_length"],
                "sha256": SOURCE_SHA256,
                "transport_security": "unencrypted_http",
                "server_authenticated_by_tls": False,
            },
            "coverage_effect": "none; 67-FZ remains locator_recorded",
            "interpretive_notes": interpretive,
            "transitional_notes": transitional,
            "interpretive_note_count": len(interpretive),
            "transitional_note_count": len(transitional),
        }
        (root / "results" / f"{stem}-summary.json").write_text(
            json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        summaries[article] = {
            key: summary[key]
            for key in (
                "structural_provision_count", "rule_count",
                "provisional_rule_count", "repealed_provision_count",
                "rule_kind_counts", "current_text_cross_check",
                "interpretive_note_count", "transitional_note_count",
            )
        }

    combined = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Articles 52–61",
        "article_count": len(ARTICLES),
        "structural_provision_count": sum(EXPECTED_COUNTS.values()),
        "rule_count": len(all_rules),
        "provisional_rule_count": sum(rule["status"] == "provisional_formalization" for rule in all_rules),
        "repealed_provision_count": sum(rule["status"] == "repealed_provision_retained_for_history" for rule in all_rules),
        "article_summaries": summaries,
        "source_sha256": SOURCE_SHA256,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "archived_official_source_file_count": 0,
        "official_amendment_references": data["official_amendment_references"],
        "transitional_note_count": len(data.get("transitional_notes", [])),
        "interpretive_note_count": len(data.get("interpretive_notes", [])),
        "coverage_effect": "none; 67-FZ remains locator_recorded",
    }
    (root / "results" / "articles52-61-summary.json").write_text(
        json.dumps(combined, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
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
