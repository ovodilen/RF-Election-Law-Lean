#!/usr/bin/env python3
"""Build Lean and provision-level result datasets for Articles 32-34 of 67-FZ."""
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

ROOT = Path(__file__).resolve().parents[1]
SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"
ARTICLES = {
    "32": ["1", "2", "3", "3.1", "4", "5", "5.1", "5.2", "5.3", "6", "6.1", "7", "8", "9", "10"],
    "33": [
        "1", "2", "2.1", "2.2", "2.2.a", "2.2.b", "2.2.v", "3", "3.1",
        "3.1.a", "3.1.b", "3.2", "3.3", "3.4", "4", "5", "5.1", "6",
        "6.1", "6.2", "6.3", "6.4", "6.5", "6.6", "6.7", "6.8", "7", "8", "9",
    ],
    "34": ["1", "2"],
}
REPEALED = {("32", "5")}
FAMILY = {
    "32": "candidate_nomination_rights",
    "33": "candidate_nomination_conditions",
    "34": "self_nomination",
}
FIELDS = [
    "rule_id", "act_id", "provision_id", "rule_family", "rule_kind", "status",
    "source_sha256", "source_transport_security", "source_server_authenticated_by_tls",
    "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations",
]
CROSS_CHECK = {
    "provider": "Kontur.Extern",
    "url": "https://www.kontur-extern.ru/info/normativ/document/1/507356-federalnyy-zakon-ot-12-06-2002-n-67-fz?rangeId=6715671",
    "edition_date_reported": "2026-07-26",
    "checked_on": "2026-12-11",
    "status": "secondary_reference_cross_check_only",
}


def normalize(value: str) -> str:
    return " ".join(value.replace(chr(160), " ").split())


def declaration_name(article: str, suffix: str) -> str:
    return f"article{article}NormP{suffix.replace('.', '_')}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / "data" / "article32_34_metadata.json").read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002":
        raise ValueError("unsupported metadata schema or act")

    source = data["source"]
    if source["sha256"] != SOURCE_SHA256 or source["transport_security"] != "unencrypted_http":
        raise ValueError("source digest or transport mismatch")
    if source["server_authenticated_by_tls"] is not False or source["source_path"] is not None:
        raise ValueError("user HTTP copy cannot be represented as an official text archive")
    if source["edition_date_reported"] != "2026-07-26":
        raise ValueError("unexpected reported edition date")
    if data["current_text_cross_check"] != CROSS_CHECK:
        raise ValueError("unexpected secondary cross-check metadata")

    source_path = root / "sources" / "user-provided" / "2026-12-11" / "fz-67-2002.mht"
    source_bytes = source_path.read_bytes()
    if hashlib.sha256(source_bytes).hexdigest() != SOURCE_SHA256:
        raise ValueError("archived user copy is missing or its SHA-256 differs")

    message = BytesParser(policy=policy.default).parsebytes(source_bytes)
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    html = part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251", errors="replace")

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

    quote_errors = []
    for article, numbers in ARTICLES.items():
        rows = data["articles"].get(article, [])
        expected = [f"article-{article}/paragraph-{number}" for number in numbers]
        if [row["provision_id"] for row in rows] != expected:
            raise ValueError(f"article {article}: provision inventory/order mismatch")
        if len({row["provision_id"] for row in rows}) != len(rows):
            raise ValueError(f"article {article}: duplicate provision id")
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
    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row.get("status", "active") == "active"
    declarations = [declaration_name(article, suffix)] if active else []
    declarations += [f"article{article}Coverage_complete", f"article{article}Coverage_valid"]
    return {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article}-p{suffix.replace('.', '_')}",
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
            "module": f"RFElectionLaw.Article{article}",
            "declarations": declarations,
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied source is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "Kontur.Extern is a secondary cross-check for the stated edition and does not replace an official HTTPS capture.",
            "The reported consolidated edition is dated 2026-07-26; applicability to an individual campaign may depend on the relevant amendment's transitional clause.",
            "Facts not derivable from the text, including candidate status, submitted documents, commission requests and replies, remain external inputs.",
            "A rule record is not a finding of a legal defect.",
        ],
    }


def render_lean(article: str, rows: list[dict], source_sha256: str) -> str:
    prefix = f"article{article}"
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

    if article == "32":
        lines.extend([
            "def article32PriorServicePeriodSatisfied (yearsServed : Nat) : Bool := decide (1 ≤ yearsServed)",
            "",
            "theorem article32_prior_service_minimum_is_one_year : article32PriorServicePeriodSatisfied 1 = true ∧ article32PriorServicePeriodSatisfied 0 = false := by decide",
            "",
        ])
    elif article == "33":
        lines.extend([
            "def article33GeneralVerificationResponseWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "",
            "def article33IncomePropertyVerificationResponseWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 20)",
            "",
            "def article33LateVerificationRequest (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≤ 10)",
            "",
            "def article33ForeignAgentVerificationResponseWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "",
            "def article33FederalNominationPeriodLongEnough (days : Nat) : Bool := decide (40 ≤ days)",
            "",
            "def article33EarlyFederalNominationPeriodLongEnough (days : Nat) : Bool := decide (30 ≤ days)",
            "",
            "def article33RegionalNominationPeriodLongEnough (days : Nat) : Bool := decide (30 ≤ days)",
            "",
            "def article33MunicipalNominationPeriodLongEnough (days : Nat) : Bool := decide (20 ≤ days)",
            "",
            "def article33RegionalOrMunicipalPeriodEndsAt18Local (minuteOfDay : Nat) : Bool := decide (minuteOfDay = 1080)",
            "",
            "theorem article33_general_verification_response_period_is_ten_days : article33GeneralVerificationResponseWithinDays 10 = true ∧ article33GeneralVerificationResponseWithinDays 11 = false := by decide",
            "",
            "theorem article33_income_property_verification_response_period_is_twenty_days : article33IncomePropertyVerificationResponseWithinDays 20 = true ∧ article33IncomePropertyVerificationResponseWithinDays 21 = false := by decide",
            "",
            "theorem article33_late_request_threshold_is_ten_days : article33LateVerificationRequest 10 = true ∧ article33LateVerificationRequest 11 = false := by decide",
            "",
            "theorem article33_foreign_agent_verification_response_period_is_ten_days : article33ForeignAgentVerificationResponseWithinDays 10 = true ∧ article33ForeignAgentVerificationResponseWithinDays 11 = false := by decide",
            "",
            "theorem article33_federal_nomination_period_minimum_is_forty_days : article33FederalNominationPeriodLongEnough 40 = true ∧ article33FederalNominationPeriodLongEnough 39 = false := by decide",
            "",
            "theorem article33_early_federal_nomination_period_minimum_is_thirty_days : article33EarlyFederalNominationPeriodLongEnough 30 = true ∧ article33EarlyFederalNominationPeriodLongEnough 29 = false := by decide",
            "",
            "theorem article33_regional_nomination_period_minimum_is_thirty_days : article33RegionalNominationPeriodLongEnough 30 = true ∧ article33RegionalNominationPeriodLongEnough 29 = false := by decide",
            "",
            "theorem article33_municipal_nomination_period_minimum_is_twenty_days : article33MunicipalNominationPeriodLongEnough 20 = true ∧ article33MunicipalNominationPeriodLongEnough 19 = false := by decide",
            "",
            "theorem article33_regional_and_municipal_cutoff_is_1800_local : article33RegionalOrMunicipalPeriodEndsAt18Local 1080 = true ∧ article33RegionalOrMunicipalPeriodEndsAt18Local 1079 = false := by decide",
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def {prefix}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {int(article)},",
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
        (root / "RFElectionLaw" / f"Article{article}.lean").write_text(
            render_lean(article, rows, SOURCE_SHA256), encoding="utf-8"
        )
        jsonl = "".join(
            json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n"
            for rule in rules
        )
        (root / "results" / f"article{article}-rules.jsonl").write_text(jsonl, encoding="utf-8")
        with (root / "results" / f"article{article}-rules.csv").open(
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
            "current_text_cross_check": data["current_text_cross_check"],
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
        (root / "results" / f"article{article}-summary.json").write_text(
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
        "scope": "Federal Law No. 67-FZ, Articles 32-34",
        "rule_count": len(all_rules),
        "provisional_rule_count": sum(rule["status"] == "provisional_formalization" for rule in all_rules),
        "repealed_provision_count": sum(rule["status"] == "repealed_provision_retained_for_history" for rule in all_rules),
        "article_summaries": article_summaries,
        "source_sha256": SOURCE_SHA256,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "coverage_effect": "none; 67-FZ remains locator_recorded",
    }
    (root / "results" / "articles32-34-summary.json").write_text(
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
