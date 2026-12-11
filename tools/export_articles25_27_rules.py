#!/usr/bin/env python3
"""Build Lean modules and provision-level result datasets for Articles 25-27 of 67-FZ."""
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
    25: ["1","2","3","4","5","6","7","7.a","7.b","7.1","7.1.a","7.1.b","7.1.v","8","8.a","8.b","8.v","8.g","8.d","8.e","8.zh","8.z","8.i","8.k","9"],
    26: ["1","2","3","4","5","6","7","7.a","7.b","7.v","8","8.1","9","9.a","9.b","9.v","9.g","9.d","9.e","9.zh","9.z","9.z1","9.i","9.1","9.1.a","9.1.b","9.1.v","9.1.g","9.1.d","9.1.e","9.1.zh","9.1.z","9.1.i","9.1.k","9.1.l","10"],
    27: ["1","1.1","1.2","1.2-1","1.3","2","3","3.a","3.b","3.v","3.1","3.2","4","5","5.a","5.b","5.v","5.1","5.2","6","6.a","6.b","6.v","6.g","6.d","6.e","6.zh","6.z","6.i","6.k","6.l","6.m","6.n","7"],
}
REPEALED = {
    (25, "4"), (25, "5"), (27, "6.e"), (27, "6.l"),
}
CHECKS = {
    25: "https://www.consultant.ru/document/cons_doc_LAW_37119/9b3b81d562f6cd76b125160b3c359804e81cabbb/",
    26: "https://www.consultant.ru/document/cons_doc_LAW_37119/531adf2c7f0e99b59e0887d8a7a25496949656d/",
    27: "https://www.consultant.ru/document/cons_doc_LAW_37119/c3bc08fafa63fc5fa26145ab3f99cc32d1645846/",
}
FAMILY = {
    25: "district_election_commission",
    26: "territorial_election_commission",
    27: "precinct_election_commission",
}
FIELDS = [
    "rule_id", "act_id", "provision_id", "rule_family", "rule_kind", "status",
    "source_sha256", "source_transport_security", "source_server_authenticated_by_tls",
    "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations",
}


def normalize(value: str) -> str:
    return " ".join(value.replace(chr(160), " ").split())


def lean_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def suffix_for(row: dict) -> str:
    return row["provision_id"].split("/paragraph-")[-1]


def declaration_name(article: int, suffix: str) -> str:
    return f"article{article}NormP{suffix.replace('.', '_').replace('-', '_')}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / "data" / "article25_27_metadata.json").read_text(encoding="utf-8"))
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

    for article, numbers in ARTICLES.items():
        rows = data["articles"].get(str(article), [])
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
                raise ValueError(f"{row['provision_id']}: quote is not present in archived MHTML")
    return data


def build_rule(article: int, row: dict, data: dict) -> dict:
    suffix = suffix_for(row)
    active = row.get("status", "active") == "active"
    ident = suffix.replace(".", "_").replace("-", "_")
    declarations = [declaration_name(article, suffix)] if active else []
    declarations += [f"article{article}Coverage_complete", f"article{article}Coverage_valid"]
    return {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article}-p{ident}",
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
            "url": CHECKS[article],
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
            "Facts not derivable from the text, including appointment acts, membership, campaign dates, actual complaints and voting results, remain external inputs.",
            "A rule record is not a finding of a legal defect.",
        ],
    }


def render_lean(article: int, rows: list[dict]) -> str:
    lines = [
        "import RFElectionLaw.LegalNorm",
        "",
        "namespace RFElectionLaw",
        "open LegalNorm",
        "",
        f"/-! Provisional typed formalization of Article {article} of Federal Law No. 67-FZ.",
        f"Source: user-supplied export, SHA-256 {SOURCE_SHA256}; obtained over unencrypted HTTP and not TLS-authenticated.",
        "The module records each separately numbered paragraph and nested lettered subparagraph in the supplied edition.",
        "Repealed provisions remain visible as historical coverage entries; they have no active Norm declaration.",
        "-/",
        "",
    ]
    for row in rows:
        if row.get("status") == "repealed":
            continue
        suffix = suffix_for(row)
        name = declaration_name(article, suffix)
        lines.extend([
            f"def {name} : Norm := {{",
            f"  kind := .{row['rule_kind']},",
            f"  who := {lean_string(row['actor'])},",
            f"  what := {lean_string(row['what'])},",
            f"  quote := {lean_string(row['quote'])}",
            "}",
            "",
        ])

    if article == 25:
        lines.extend([
            "def article25OrdinaryTermMayExpire (monthsElapsed : Nat) (complaintPending courtProceedingPending : Bool) : Bool :=",
            "  decide (2 ≤ monthsElapsed) && !complaintPending && !courtProceedingPending",
            "",
            "def article25AtLeastHalfAppointments (appointed total : Nat) : Bool :=",
            "  decide (2 * appointed ≥ total)",
            "",
            "theorem article25_ordinary_term_not_expired_before_two_months :",
            "    article25OrdinaryTermMayExpire 1 false false = false := by decide",
            "",
            "theorem article25_ordinary_term_can_expire_after_two_months_without_pending_review :",
            "    article25OrdinaryTermMayExpire 2 false false = true := by decide",
            "",
            "theorem article25_at_least_half_appointments :",
            "    article25AtLeastHalfAppointments 3 6 = true := by decide",
            "",
        ])
    elif article == 26:
        lines.extend([
            "def article26MemberCountAllowed (members : Nat) : Bool :=",
            "  decide (5 ≤ members) && decide (members ≤ 14)",
            "",
            "def article26AtLeastHalfAppointments (appointed total : Nat) : Bool :=",
            "  decide (2 * appointed ≥ total)",
            "",
            "theorem article26_fewer_than_five_members_not_allowed : article26MemberCountAllowed 4 = false := by decide",
            "",
            "theorem article26_more_than_fourteen_members_not_allowed : article26MemberCountAllowed 15 = false := by decide",
            "",
            "theorem article26_at_least_half_appointments : article26AtLeastHalfAppointments 4 7 = true := by decide",
            "",
        ])
    else:
        lines.extend([
            "def article27UikCompositionA (voters members : Nat) : Bool :=",
            "  decide (voters ≤ 1001) && decide (3 ≤ members) && decide (members ≤ 9)",
            "",
            "def article27UikCompositionB (voters members : Nat) : Bool :=",
            "  decide (1001 ≤ voters) && decide (voters ≤ 2001) && decide (7 ≤ members) && decide (members ≤ 12)",
            "",
            "def article27UikCompositionC (voters members : Nat) : Bool :=",
            "  decide (2000 < voters) && decide (7 ≤ members) && decide (members ≤ 16)",
            "",
            "def article27AdditionalMembersAllowed (additional : Nat) : Bool := decide (additional ≤ 4)",
            "",
            "def article27TermYearsAllowed (years : Nat) : Bool :=",
            "  decide (1 ≤ years) && decide (years ≤ 5)",
            "",
            "theorem article27_first_composition_range : article27UikCompositionA 1000 3 = true := by decide",
            "",
            "theorem article27_second_composition_range : article27UikCompositionB 1500 7 = true := by decide",
            "",
            "theorem article27_third_composition_range : article27UikCompositionC 2001 16 = true := by decide",
            "",
            "theorem article27_at_most_four_additional_members : article27AdditionalMembersAllowed 4 = true := by decide",
            "",
            "theorem article27_overlap_at_1001_is_preserved_in_source_wording :",
            "    article27UikCompositionA 1001 7 = true ∧ article27UikCompositionB 1001 7 = true := by decide",
            "",
            "theorem article27_overlap_at_2001_is_preserved_in_source_wording :",
            "    article27UikCompositionB 2001 7 = true ∧ article27UikCompositionC 2001 7 = true := by decide",
            "",
        ])

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def article{article}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {article},",
        "  expectedProvisionIds := [" + ", ".join(lean_string(value) for value in ids) + "],",
        "  provisions := [",
    ])
    for index, row in enumerate(rows):
        suffix = suffix_for(row)
        status = "repealed" if row.get("status") == "repealed" else "active"
        rules = "[]" if status == "repealed" else f"[{declaration_name(article, suffix)}]"
        comma = "," if index < len(rows) - 1 else ""
        lines.append(
            f"    {{ id := {lean_string(row['provision_id'])}, status := .{status}, rules := {rules} }}{comma}"
        )
    lines.extend([
        "  ]",
        "}",
        "",
        f"theorem article{article}Coverage_complete : article{article}Coverage.complete = true := by decide",
        "",
        f"theorem article{article}Coverage_valid : article{article}Coverage.valid = true := by decide",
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
        rows = data["articles"][str(article)]
        rules = [build_rule(article, row, data) for row in rows]
        all_rules.extend(rules)

        lean_path = root / "RFElectionLaw" / f"Article{article}.lean"
        lean_path.write_text(render_lean(article, rows), encoding="utf-8")

        jsonl = "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules)
        (root / "results" / f"article{article}-rules.jsonl").write_text(jsonl, encoding="utf-8")
        with (root / "results" / f"article{article}-rules.csv").open("w", encoding="utf-8-sig", newline="") as handle:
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
                "url": CHECKS[article],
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
        (root / "results" / f"article{article}-summary.json").write_text(
            json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
        article_summaries[str(article)] = {
            key: summary[key]
            for key in ("rule_count", "provisional_rule_count", "repealed_provision_count", "rule_kind_counts", "current_text_cross_check")
        }

    combined = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Articles 25-27",
        "rule_count": len(all_rules),
        "provisional_rule_count": sum(rule["status"] == "provisional_formalization" for rule in all_rules),
        "repealed_provision_count": sum(rule["status"] == "repealed_provision_retained_for_history" for rule in all_rules),
        "article_summaries": article_summaries,
        "source_sha256": SOURCE_SHA256,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "coverage_effect": "none; 67-FZ remains locator_recorded",
        "textual_note": "Article 27(3)(a)-(c) preserves the source's literal overlapping voter-count boundaries at 1001 and 2001; this package does not reinterpret or resolve them.",
    }
    (root / "results" / "articles25-27-summary.json").write_text(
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
