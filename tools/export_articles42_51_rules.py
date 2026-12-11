#!/usr/bin/env python3
"""Export source-traceable provisional formalizations of Articles 42–51 of 67-FZ."""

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
METADATA_PATH = "data/articles42_51_metadata.json"
ARTICLES = tuple(str(number) for number in range(42, 52))
EXPECTED_COUNTS = {
    "42": 2, "43": 4, "44": 1, "45": 8, "46": 3,
    "47": 23, "48": 47, "49": 5, "50": 23, "51": 12,
}
FAMILIES = {
    "42": "referendum_group_status",
    "43": "trusted_representatives",
    "44": "election_information_support",
    "45": "voter_information",
    "46": "opinion_poll_publication",
    "47": "broadcast_and_print_media_categories",
    "48": "campaign_agitation_definition_and_limits",
    "49": "agitation_period",
    "50": "general_media_agitation_conditions",
    "51": "television_and_radio_agitation_conditions",
}
ALLOWED_KINDS = {
    "duty", "prohibition", "permission", "power", "right", "procedure",
    "exception", "responsibility", "effect", "delegation", "other",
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
    if data.get("batch") != "articles-42-51":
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
            if row.get("status", "active") != "active":
                raise ValueError(f"{provision_id}: unexpected non-active status")
            if row["rule_kind"] not in ALLOWED_KINDS:
                raise ValueError(f"{provision_id}: unsupported rule kind")
            if not row.get("actor", "").strip() or not row.get("what", "").strip():
                raise ValueError(f"{provision_id}: actor and formal rule are required")
            quote = normalize(row.get("quote", ""))
            if not quote or quote not in corpus:
                raise ValueError(f"{provision_id}: quote absent from archived MHTML")
        total += len(rows)

    if total != 128:
        raise ValueError(f"expected 128 total provisions, got {total}")

    amendments = data.get("official_amendment_references", [])
    by_citation = {item["citation"]: item for item in amendments}
    law99 = by_citation.get("Федеральный закон от 15.05.2024 № 99-ФЗ")
    law130 = by_citation.get("Федеральный закон от 02.05.2026 № 130-ФЗ")
    if not law99 or law99.get("publication_number") != "0001202405150026":
        raise ValueError("Federal Law No. 99-FZ official locator is missing")
    if law99.get("archive_status") != "official_locator_recorded_text_not_archived":
        raise ValueError("Federal Law No. 99-FZ binary must not be marked as archived")
    if not law130 or law130.get("official_publication_url") is not None:
        raise ValueError("unverified Federal Law No. 130-FZ locator must remain unset")
    if law130.get("archive_status") != "official_locator_not_verified_text_not_archived":
        raise ValueError("Federal Law No. 130-FZ source status mismatch")

    transitions = data.get("transitional_notes", [])
    required_transitions = {
        ("article-43/paragraph-2", "after 15 May 2024"),
        ("article-46/paragraph-3", "after 15 May 2024"),
        ("article-48/paragraph-9.1-1", "after 2 May 2026"),
        ("article-50/paragraph-11.1", "after 2 May 2026"),
        ("article-51/paragraph-4.1", "after 15 May 2024"),
    }
    for provision_id, phrase in required_transitions:
        found = [
            note for note in transitions
            if note.get("provision_id") == provision_id and phrase in note.get("note", "")
        ]
        if not found:
            raise ValueError(f"missing transition note for {provision_id}")

    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article}-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "article": int(article),
        "provision_id": row["provision_id"],
        "rule_family": FAMILIES[article],
        "rule_kind": row["rule_kind"],
        "status": "provisional_formalization",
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
            "declarations": [declaration_name(article, suffix)],
        },
        "limitations": [
            "Provisional formalization, not a legal opinion.",
            "The supplied consolidated text is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check and does not replace an official HTTPS capture.",
            "Official amendment locators and binary archives are tracked separately; no official amendment binary for this batch is archived.",
            "Temporal applicability of amended provisions depends on the external appointment date of the relevant election or referendum.",
            "Whether a person, publication, campaign act, media service or commission action meets a rule remains a fact-dependent external input.",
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
        "ConsultantPlus is only a secondary cross-check. The official text of the amendments is not archived in this batch.",
        "The module models provision structure and selected legal propositions; it does not determine facts or legal violations.",
        "-/",
        "",
    ]
    for row in rows:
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

    if article == "43":
        lines.extend([
            "def article43RegistrationWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)",
            "",
            "theorem article43_registration_deadline_is_five_days : article43RegistrationWithinFiveDays 5 = true ∧ article43RegistrationWithinFiveDays 6 = false := by decide",
            "",
        ])
    if article == "46":
        lines.extend([
            "def article46PollPublicationEmbargoApplies (daysUntilVoting : Nat) : Bool := decide (daysUntilVoting ≤ 5)",
            "",
            "theorem article46_poll_embargo_covers_five_days_before_voting : article46PollPublicationEmbargoApplies 5 = true ∧ article46PollPublicationEmbargoApplies 6 = false := by decide",
            "",
        ])
    if article == "47":
        lines.extend([
            "def article47CommissionListSubmissionWithinTenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "def article47PublicationWithinFifteenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)",
            "theorem article47_list_submission_deadline_is_ten_days : article47CommissionListSubmissionWithinTenDays 10 = true ∧ article47CommissionListSubmissionWithinTenDays 11 = false := by decide",
            "theorem article47_publication_deadline_is_fifteen_days : article47PublicationWithinFifteenDays 15 = true ∧ article47PublicationWithinFifteenDays 16 = false := by decide",
            "",
        ])
    if article == "51":
        lines.extend([
            "def article51NationwideMinimumAirtimeMet (minutesPerWeekday : Nat) : Bool := decide (minutesPerWeekday ≥ 60)",
            "def article51RegionalMinimumAirtimeMet (minutesPerWeekday : Nat) : Bool := decide (minutesPerWeekday ≥ 30)",
            "theorem article51_minimum_airtime_thresholds : article51NationwideMinimumAirtimeMet 60 = true ∧ article51NationwideMinimumAirtimeMet 59 = false ∧ article51RegionalMinimumAirtimeMet 30 = true ∧ article51RegionalMinimumAirtimeMet 29 = false := by decide",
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
        comma = "," if index < len(rows) - 1 else ""
        lines.append(
            f"    {{ id := {json.dumps(row['provision_id'])}, status := .active, rules := [{declaration_name(article, suffix)}] }}{comma}"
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

        summary = {
            "schema_version": 1,
            "dataset": "rules",
            "scope": f"Federal Law No. 67-FZ, Article {article}",
            "article_title": data["article_titles"][article],
            "structural_provision_count": len(rows),
            "rule_count": len(rules),
            "provisional_rule_count": len(rules),
            "repealed_provision_count": 0,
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
            "interpretive_notes": [
                note for note in data.get("interpretive_notes", [])
                if note["provision_id"].startswith(f"article-{article}/")
            ],
            "transitional_notes": [
                note for note in data.get("transitional_notes", [])
                if note["provision_id"].startswith(f"article-{article}/")
            ],
        }
        summary["interpretive_note_count"] = len(summary["interpretive_notes"])
        summary["transitional_note_count"] = len(summary["transitional_notes"])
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
        "scope": "Federal Law No. 67-FZ, Articles 42–51",
        "article_count": len(ARTICLES),
        "structural_provision_count": sum(EXPECTED_COUNTS.values()),
        "rule_count": len(all_rules),
        "provisional_rule_count": len(all_rules),
        "repealed_provision_count": 0,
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
    (root / "results" / "articles42-51-summary.json").write_text(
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
