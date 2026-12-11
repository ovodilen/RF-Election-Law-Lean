#!/usr/bin/env python3
"""Build Lean and provision-level result datasets for Articles 29-31 of 67-FZ."""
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
    "29": [
        "1","1.a","1.b","1.v","1.g","1.d","1.e","1.zh","1.z","1.i","1.k","1.l","1.m","1.n","1.o",
        "2","3","4","4.1","5","6","6.a","6.b","6.1","6.2","6.3","7",
        "8","8.a","8.b","8.v","8.g","8.d","8.e","8.zh","9","10","11","11.1",
        "12","13","14","15","15.1","15.1.a","15.1.b","15.1.v","15.1.g","15.1.d",
        "15.2","15.3","15.4","15.5","16","16.1","17","17.1","17.2","18","18.1",
        "19","20","21","21.1","21.2","21.3","22","22.a","22.b","22.v","23",
        "23.a","23.b","23.v","23.g","23.g1","23.d","23.e","23.1","24","25","26","27",
    ],
    "30": [
        "1","1.1","1.2","2","2.1","3","4","5","6","7","7.1","8","9",
        "9.a","9.b","9.b1","9.v","9.g","9.d","9.e","9.zh","9.z","9.i","9.k",
        "10","10.a","10.b","10.v","10.g","10.d","10.e","10.zh","10.z",
        "11","11.a","11.b","11.v","11.g","11.1","11.2","11.3","12","13","14","15",
    ],
    "31": ["1","1.a","1.b","1.v","2","3","4","5","6","7","8","9","10","11","12"],
}
REPEALED = {
    ("29", "9"),
    ("29", "27"),
    ("30", "11.a"),
    ("30", "11.g"),
    ("31", "9"),
}
FAMILY = {
    "29": "commission_member_status",
    "30": "commission_transparency",
    "31": "commission_dissolution",
}
ARTICLE_URLS = {
    "29": "https://www.consultant.ru/document/cons_doc_LAW_37119/655f64e9b97066e4c39bf161d30b93d90f3a3a82/",
    "30": "https://www.consultant.ru/document/cons_doc_LAW_37119/823a1b0a46314286135ca4559b73121a927fd163/",
    "31": "https://www.consultant.ru/document/cons_doc_LAW_37119/5593c54339fb5f61f181a8d40a202fa2593207fe/",
}
FIELDS = [
    "rule_id", "act_id", "provision_id", "rule_family", "rule_kind", "status",
    "source_sha256", "source_transport_security", "source_server_authenticated_by_tls",
    "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations",
]


def normalize(value: str) -> str:
    return " ".join(value.replace(chr(160), " ").split())


def declaration_name(article: str, suffix: str) -> str:
    return f"article{article}NormP{suffix.replace('.', '_')}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / "data" / "article29_31_metadata.json").read_text(encoding="utf-8"))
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
    if not source_path.is_file() or hashlib.sha256(source_path.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError("archived user copy is missing or its SHA-256 differs")

    message = BytesParser(policy=policy.default).parsebytes(source_path.read_bytes())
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

    notes = data.get("interpretive_notes", [])
    if not any(note.get("provision_id") == "article-29/paragraph-1.a" for note in notes):
        raise ValueError("Article 29(1)(a) Constitutional Court interpretation note is required")
    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row.get("status", "active") == "active"
    declarations = [declaration_name(article, suffix)] if active else []
    declarations += [f"article{article}Coverage_complete", f"article{article}Coverage_valid"]
    rule = {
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
            "reported_source_url": "http://pravo.gov.ru/proxy/ips/?savertf=&nd=102076507&page=all",
        },
        "current_text_cross_check": {
            "provider": "ConsultantPlus",
            "url": ARTICLE_URLS[article],
            "edition_date_reported": "2026-07-26",
            "checked_on": "2026-12-11",
            "status": "secondary_reference_cross_check_only",
        },
        "quote": row["quote"],
        "formal_rule": {
            "actor": row["actor"],
            "rule": row["what"],
            "conditions": [],
            "exceptions": [],
            "deadline": "",
        },
        "lean": {
            "module": f"RFElectionLaw.Article{article}",
            "declarations": declarations,
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied source is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check for the stated edition and does not replace an official HTTPS capture.",
            "The 2026 amendments and repeal notes in the supplied edition are represented as shown; applicability to an individual campaign may depend on the amendment's transitional clause.",
            "Facts not derivable from the text, including commission membership, appointment acts, employment status, submitted observations and court filings, remain external inputs.",
            "A rule record is not a finding of a legal defect.",
        ],
    }
    notes = [
        note for note in data.get("interpretive_notes", [])
        if note.get("provision_id") == row["provision_id"]
    ]
    if notes:
        rule["interpretive_notes"] = notes
    return rule


def render_lean(article: str, rows: list[dict], source_sha256: str) -> str:
    number = int(article)
    prefix = f"article{article}"
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw",
        "open LegalNorm",
        "",
        f"/-! Provisional typed formalization of Article {article} of Federal Law No. 67-FZ.",
        f"Source: user-supplied export, SHA-256 {source_sha256}; obtained over unencrypted HTTP and not TLS-authenticated.",
        "The module records each separately numbered paragraph and nested lettered subparagraph in the supplied edition.",
        "Repealed provisions remain visible as historical coverage entries; they have no active Norm declaration.",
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

    if article == "29":
        lines.extend([
            "def article29AuthorityDecisionWithinOrdinaryPeriod (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 30)",
            "",
            "def article29AuthorityDecisionWithinCampaignPeriod (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "",
            "def article29CommissionDecisionAfterDefaultWithin (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)",
            "",
            "def article29ReplacementWithinCampaign (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "",
            "def article29PrecinctReplacementWithinMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 3)",
            "",
            "def article29OtherReplacementWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 30)",
            "",
            "def article29AdvisoryMemberReplacementAllowed (replacementCount : Nat) : Bool := decide (replacementCount ≤ 5)",
            "",
            "theorem article29_ordinary_decision_period_is_thirty_days : article29AuthorityDecisionWithinOrdinaryPeriod 30 = true ∧ article29AuthorityDecisionWithinOrdinaryPeriod 31 = false := by decide",
            "",
            "theorem article29_campaign_decision_period_is_ten_days : article29AuthorityDecisionWithinCampaignPeriod 10 = true ∧ article29AuthorityDecisionWithinCampaignPeriod 11 = false := by decide",
            "",
            "theorem article29_commission_fallback_period_is_three_days : article29CommissionDecisionAfterDefaultWithin 3 = true ∧ article29CommissionDecisionAfterDefaultWithin 4 = false := by decide",
            "",
            "theorem article29_campaign_replacement_period_is_ten_days : article29ReplacementWithinCampaign 10 = true ∧ article29ReplacementWithinCampaign 11 = false := by decide",
            "",
            "theorem article29_precinct_replacement_period_is_three_months : article29PrecinctReplacementWithinMonths 3 = true ∧ article29PrecinctReplacementWithinMonths 4 = false := by decide",
            "",
            "theorem article29_other_replacement_period_is_thirty_days : article29OtherReplacementWithinDays 30 = true ∧ article29OtherReplacementWithinDays 31 = false := by decide",
            "",
            "theorem article29_advisory_member_replacements_are_capped_at_five : article29AdvisoryMemberReplacementAllowed 5 = true ∧ article29AdvisoryMemberReplacementAllowed 6 = false := by decide",
            "",
        ])
    elif article == "30":
        lines.extend([
            "def article30ObserversPerCommissionAllowed (observerCount : Nat) : Bool := decide (observerCount ≤ 3)",
            "",
            "def article30ObserverListDeadlineWithinDays (daysBeforeVoting : Nat) : Bool := decide (3 ≤ daysBeforeVoting)",
            "",
            "def article30MediaAccreditationDeadlineWithinDays (daysBeforeVoting : Nat) : Bool := decide (7 ≤ daysBeforeVoting)",
            "",
            "def article30MediaEmploymentMinimumMonths (monthsBeforeAppointment : Nat) : Bool := decide (2 ≤ monthsBeforeAppointment)",
            "",
            "theorem article30_observer_limit_is_three_per_commission : article30ObserversPerCommissionAllowed 3 = true ∧ article30ObserversPerCommissionAllowed 4 = false := by decide",
            "",
            "theorem article30_observer_list_is_due_three_days_before : article30ObserverListDeadlineWithinDays 3 = true ∧ article30ObserverListDeadlineWithinDays 2 = false := by decide",
            "",
            "theorem article30_media_accreditation_is_due_seven_days_before : article30MediaAccreditationDeadlineWithinDays 7 = true ∧ article30MediaAccreditationDeadlineWithinDays 6 = false := by decide",
            "",
            "theorem article30_media_contract_must_precede_appointment_by_two_months : article30MediaEmploymentMinimumMonths 2 = true ∧ article30MediaEmploymentMinimumMonths 1 = false := by decide",
            "",
        ])
    else:
        lines.extend([
            "def article31OrdinaryCourtDecisionWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 14)",
            "",
            "def article31CampaignCourtDecisionWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)",
            "",
            "def article31PostCampaignPetitionWithinMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 3)",
            "",
            "def article31OtherCommissionPetitionBeforeVote (daysBeforeVoting : Nat) : Bool := decide (30 ≤ daysBeforeVoting)",
            "",
            "def article31RepeatVoteUikPetitionBeforeVote (daysBeforeRepeatVoting : Nat) : Bool := decide (7 ≤ daysBeforeRepeatVoting)",
            "",
            "def article31TemporaryCommissionFormationWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)",
            "",
            "def article31RegularCommissionFormationWithinMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 1)",
            "",
            "theorem article31_ordinary_court_period_is_fourteen_days : article31OrdinaryCourtDecisionWithinDays 14 = true ∧ article31OrdinaryCourtDecisionWithinDays 15 = false := by decide",
            "",
            "theorem article31_campaign_court_period_is_three_days : article31CampaignCourtDecisionWithinDays 3 = true ∧ article31CampaignCourtDecisionWithinDays 4 = false := by decide",
            "",
            "theorem article31_post_campaign_petition_period_is_three_months : article31PostCampaignPetitionWithinMonths 3 = true ∧ article31PostCampaignPetitionWithinMonths 4 = false := by decide",
            "",
            "theorem article31_petition_minimum_lead_time_is_thirty_days : article31OtherCommissionPetitionBeforeVote 30 = true ∧ article31OtherCommissionPetitionBeforeVote 29 = false := by decide",
            "",
            "theorem article31_repeat_vote_uik_petition_minimum_lead_time_is_seven_days : article31RepeatVoteUikPetitionBeforeVote 7 = true ∧ article31RepeatVoteUikPetitionBeforeVote 6 = false := by decide",
            "",
            "theorem article31_temporary_commission_formation_period_is_three_days : article31TemporaryCommissionFormationWithinDays 3 = true ∧ article31TemporaryCommissionFormationWithinDays 4 = false := by decide",
            "",
            "theorem article31_regular_commission_formation_period_is_one_month : article31RegularCommissionFormationWithinMonths 1 = true ∧ article31RegularCommissionFormationWithinMonths 2 = false := by decide",
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def {prefix}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {number},",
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

    for article, numbers in ARTICLES.items():
        rows = data["articles"][article]
        rules = [build_rule(article, row, data) for row in rows]
        all_rules.extend(rules)

        lean_path = root / "RFElectionLaw" / f"Article{article}.lean"
        lean_path.write_text(render_lean(article, rows, SOURCE_SHA256), encoding="utf-8")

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
            "current_text_cross_check": {
                "provider": "ConsultantPlus",
                "url": ARTICLE_URLS[article],
                "edition_date_reported": "2026-07-26",
                "checked_on": "2026-12-11",
                "status": "secondary_reference_cross_check_only",
            },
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
        if article == "29":
            summary["interpretive_notes"] = data["interpretive_notes"]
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
        "scope": "Federal Law No. 67-FZ, Articles 29-31",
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
    }
    (root / "results" / "articles29-31-summary.json").write_text(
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
