#!/usr/bin/env python3
"""Export provisional, source-traceable formalizations of Articles 39–41 of 67-FZ."""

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
METADATA_PATH = "data/articles39_41_metadata.json"
MODULE_NAMES = {"39": "Article39", "40": "Article40", "41": "Article41"}
ARTICLE_NUMBERS = {"39": 39, "40": 40, "41": 41}
FAMILIES = {
    "39": "candidate_equality_and_representation",
    "40": "official_position_advantage_restrictions",
    "41": "registered_candidate_guarantees",
}
EXPECTED_IDS = {
    "39": ["article-39/paragraph-1", "article-39/paragraph-2"],
    "40": [
        "article-40/paragraph-1", "article-40/paragraph-2",
        "article-40/paragraph-3", "article-40/paragraph-4",
        "article-40/paragraph-5", "article-40/paragraph-5.a",
        "article-40/paragraph-5.b", "article-40/paragraph-5.v",
        "article-40/paragraph-5.g", "article-40/paragraph-5.d",
        "article-40/paragraph-5.e", "article-40/paragraph-5.zh",
        "article-40/paragraph-5.z", "article-40/paragraph-6",
        "article-40/paragraph-7",
    ],
    "41": [
        "article-41/paragraph-1", "article-41/paragraph-2",
        "article-41/paragraph-3", "article-41/paragraph-4",
        "article-41/paragraph-4.1", "article-41/paragraph-5",
        "article-41/paragraph-6",
    ],
}
REPEALED = {"article-40/paragraph-3"}
ALLOWED_KINDS = {
    "duty", "prohibition", "permission", "power", "right", "procedure",
    "exception", "responsibility", "effect", "delegation", "other", "repeal",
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
    return f"article{article}NormP{safe_name(suffix)}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / METADATA_PATH).read_text(encoding="utf-8"))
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

    cross_checks = data.get("current_text_cross_checks", {})
    for article, expected in EXPECTED_IDS.items():
        rows = data["articles"].get(article, [])
        ids = [row["provision_id"] for row in rows]
        if ids != expected:
            raise ValueError(f"Article {article}: provision inventory/order mismatch")
        if len(set(ids)) != len(ids):
            raise ValueError(f"Article {article}: duplicate provision id")
        check = cross_checks.get(article, {})
        if check.get("provider") != "ConsultantPlus":
            raise ValueError(f"Article {article}: secondary cross-check provider mismatch")
        if check.get("edition_date_reported") != "2026-07-26":
            raise ValueError(f"Article {article}: secondary cross-check edition mismatch")
        if not check.get("url", "").startswith("https://www.consultant.ru/document/cons_doc_LAW_37119/"):
            raise ValueError(f"Article {article}: unexpected cross-check URL")

        for row in rows:
            provision_id = row["provision_id"]
            status = row.get("status", "active")
            expected_status = "repealed" if provision_id in REPEALED else "active"
            if status != expected_status:
                raise ValueError(f"{provision_id}: expected {expected_status}, got {status}")
            if row["rule_kind"] not in ALLOWED_KINDS:
                raise ValueError(f"{provision_id}: unsupported rule kind")
            if (status == "repealed") != (row["rule_kind"] == "repeal"):
                raise ValueError(f"{provision_id}: repeal status/kind mismatch")
            if not row.get("actor", "").strip() or not row.get("what", "").strip():
                raise ValueError(f"{provision_id}: actor and formal rule are required")
            quote = normalize(row.get("quote", ""))
            if not quote or quote not in corpus:
                raise ValueError(f"{provision_id}: quote absent from archived MHTML")

    amendment = data["official_amendment_reference"]
    if amendment.get("publication_number") != "0001202405150026":
        raise ValueError("Federal Law No. 99-FZ official publication locator mismatch")
    if amendment.get("archive_status") != "official_locator_recorded_text_not_archived":
        raise ValueError("Federal Law No. 99-FZ must not be represented as an archived official binary")

    notes = data.get("transitional_notes", [])
    if not any(
        item.get("provision_id") == "article-41/paragraph-4.1"
        and "appointed after 15 May 2024" in item.get("note", "")
        for item in notes
    ):
        raise ValueError("Article 41(4.1) temporal applicability note is missing")

    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row.get("status", "active") == "active"
    declarations = [declaration_name(article, suffix)] if active else []
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article}-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "provision_id": row["provision_id"],
        "rule_family": FAMILIES[article],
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
            "module": f"RFElectionLaw.{MODULE_NAMES[article]}",
            "declarations": declarations,
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied consolidated text is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check and does not replace an official HTTPS capture.",
            "The official locator for Federal Law No. 99-FZ is recorded, but its official binary publication has not been archived in this repository.",
            "The Article 41(4.1) transition depends on the election or referendum appointment date; that date is an external input.",
            "Whether a person, activity, filing, permission, employment decision or committee act meets a legal rule remains a fact-dependent external input.",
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
        "The original user copy is archived byte-for-byte; Federal Law No. 99-FZ is recorded as an official locator but its official binary text is not archived here.",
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

    if article == "40":
        lines.extend([
            "def article40CopiesOfOrdersSubmittedWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)",
            "",
            "theorem article40_copy_of_release_order_deadline_is_five_days : article40CopiesOfOrdersSubmittedWithinFiveDays 5 = true ∧ article40CopiesOfOrdersSubmittedWithinFiveDays 6 = false := by decide",
            "",
            "def article40MunicipalCandidateServiceExemptionThresholdMet (registeredElectors : Nat) : Bool := decide (registeredElectors ≤ 5000)",
            "",
            "theorem article40_municipal_service_exception_ceiling_is_five_thousand_electors : article40MunicipalCandidateServiceExemptionThresholdMet 5000 = true ∧ article40MunicipalCandidateServiceExemptionThresholdMet 5001 = false := by decide",
            "",
        ])
    if article == "41":
        lines.extend([
            "def article41ForeignAgentRestrictionApplies (appointmentDateYYYYMMDD : Nat) : Bool := decide (20240515 < appointmentDateYYYYMMDD)",
            "",
            "theorem article41_foreign_agent_restriction_applies_only_after_15_may_2024 : article41ForeignAgentRestrictionApplies 20240515 = false ∧ article41ForeignAgentRestrictionApplies 20240516 = true := by decide",
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def {prefix}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {ARTICLE_NUMBERS[article]},",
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
    article_summaries = {}

    for article in ("39", "40", "41"):
        rows = data["articles"][article]
        rules = [build_rule(article, row, data) for row in rows]
        all_rules.extend(rules)
        module = MODULE_NAMES[article]
        (root / "RFElectionLaw" / f"{module}.lean").write_text(
            render_lean(article, rows, SOURCE_SHA256), encoding="utf-8"
        )
        stem = f"article{article}"
        (root / "results" / f"{stem}-rules.jsonl").write_text(
            "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules),
            encoding="utf-8",
        )
        with (root / "results" / f"{stem}-rules.csv").open(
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
                "path": SOURCE_PATH,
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
        transition_subset = [
            note for note in data.get("transitional_notes", [])
            if note["provision_id"].startswith(f"article-{article}/")
        ]
        if transition_subset:
            summary["transitional_notes"] = transition_subset
        (root / "results" / f"{stem}-summary.json").write_text(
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
        "scope": "Federal Law No. 67-FZ, Articles 39–41",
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
        "official_amendment_reference": data["official_amendment_reference"],
        "coverage_effect": "none; 67-FZ remains locator_recorded",
        "interpretive_note_count": len(data.get("interpretive_notes", [])),
        "transitional_note_count": len(data.get("transitional_notes", [])),
    }
    (root / "results" / "articles39-41-summary.json").write_text(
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
