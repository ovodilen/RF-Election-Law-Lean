#!/usr/bin/env python3
"""Build provision-level rules for Articles 20-24 of Federal Law No. 67-FZ."""
from __future__ import annotations

import argparse
import csv
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"
ARTICLES = {
    20: ["1","2","3","4","5","5.1","6","7","8","9","10","11","12","13","14","15","16","16.1","16.1.a","16.1.b","16.2","17","18","19","20","20.1","21"],
    21: ["1","2","3","4","5","6","7","8","9","9.a","9.b","9.v","9.g","9.d","9.e","9.zh","9.z","9.i","9.k","9.l","10","10.1","11","12","12.1","13","14","15"],
    22: ["1","2","3","3.1","3.2","3.3","4","5","6","6.1","6.2","7","8","9"],
    23: ["1","1.1","2","3","4","5","6","7","7.a","7.b","8","9","9.1","10","10.a","10.b","10.v","10.g","10.d","10.d1","10.e","10.e1","10.zh","10.z","10.i","10.k","10.l","10.l1","10.l2","10.m","10.1","11","11.1","12"],
    24: ["article-24"],
}
CHECKS = {
    "20": ("https://www.consultant.ru/document/cons_doc_LAW_37119/8f8aab26ecdfdb07161aebe2f7be6ec43962d8fc/", "secondary_reference_cross_check_only"),
    "21": ("https://www.consultant.ru/document/cons_doc_LAW_37119/fd0df9a51ab9cef22e50ec0cb752aecec0ed6a05/", "secondary_reference_cross_check_only"),
    "22": ("https://www.consultant.ru/document/cons_doc_LAW_37119/fd24a4346505fe7fa24ff4805ca399354bafad89/", "secondary_reference_cross_check_only"),
    "23": ("https://www.consultant.ru/document/cons_doc_LAW_37119/cf83a01318313ef3b5cd5dbd48b79003883918b5/", "secondary_reference_cross_check_only"),
    "24": (None, "not_applicable_repealed_article"),
}
FAMILY = {
    20: "commission_system",
    21: "central_election_commission",
    22: "commission_formation",
    23: "regional_election_commission",
    24: "repealed_provision",
}
FIELDS = [
    "rule_id", "act_id", "provision_id", "rule_family", "rule_kind", "status",
    "source_sha256", "source_transport_security", "source_server_authenticated_by_tls",
    "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations",
]


def load_metadata(root: Path) -> dict:
    data = json.loads((root / "data" / "article20_24_metadata.json").read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002":
        raise ValueError("unsupported metadata schema or act")

    source = data["source"]
    if source["sha256"] != SOURCE_SHA256 or source["transport_security"] != "unencrypted_http":
        raise ValueError("source digest or transport mismatch")
    if source["server_authenticated_by_tls"] is not False or source["source_path"] is not None:
        raise ValueError("user HTTP copy cannot be represented as an official text archive")

    for article, numbers in ARTICLES.items():
        rows = data["articles"].get(str(article), [])
        expected = [
            "article-24" if article == 24 else f"article-{article}/paragraph-{number}"
            for number in numbers
        ]
        if [row["provision_id"] for row in rows] != expected:
            raise ValueError(f"article {article}: provision inventory/order mismatch")
        if len({row["provision_id"] for row in rows}) != len(rows):
            raise ValueError(f"article {article}: duplicate provision id")
        for row in rows:
            if not row.get("quote", "").strip() or not row.get("what", "").strip():
                raise ValueError(f"{row['provision_id']}: quote and formal rule are required")
            status = row.get("status", "active")
            if status not in {"active", "repealed"}:
                raise ValueError(f"{row['provision_id']}: unsupported status")
            if (status == "repealed") != (row["rule_kind"] == "repeal"):
                raise ValueError(f"{row['provision_id']}: repeal status/kind mismatch")
    return data


def build_rule(article: int, row: dict, data: dict) -> dict:
    suffix = "repealed" if article == 24 else row["provision_id"].split("/paragraph-")[-1]
    rule_id = (f"fz-67-2002-art{article}-repealed" if article == 24 else f"fz-67-2002-art{article}-p" + suffix.replace(".", "_"))
    active = row.get("status", "active") == "active"
    declarations = [f"article{article}NormP{suffix.replace('.', '_')}"] if active else []
    declarations += [f"article{article}Coverage_complete", f"article{article}Coverage_valid"]
    url, cross_status = CHECKS[str(article)]
    return {
        "schema_version": 1,
        "rule_id": rule_id,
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
            "url": url,
            "edition_date_reported": "2026-07-26",
            "checked_on": "2026-12-11",
            "status": cross_status,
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
            "Facts not derivable from the text, including appointment acts, membership, campaign dates, actual complaints and budget execution, remain external inputs.",
            "A rule record is not a finding of a legal defect.",
        ],
    }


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
        rows = [build_rule(article, row, data) for row in data["articles"][str(article)]]
        all_rules.extend(rows)

        jsonl = "".join(
            json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n"
            for row in rows
        )
        (root / "results" / f"article{article}-rules.jsonl").write_text(jsonl, encoding="utf-8")

        with (root / "results" / f"article{article}-rules.csv").open(
            "w", encoding="utf-8-sig", newline=""
        ) as handle:
            writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
            writer.writeheader()
            writer.writerows(flatten(row) for row in rows)

        provisional = sum(row["status"] == "provisional_formalization" for row in rows)
        kind_counts = dict(sorted(Counter(row["rule_kind"] for row in rows).items()))
        url, cross_status = CHECKS[str(article)]
        summary = {
            "schema_version": 1,
            "dataset": "rules",
            "scope": f"Federal Law No. 67-FZ, Article {article}",
            "rule_count": len(rows),
            "provisional_rule_count": provisional,
            "repealed_provision_count": len(rows) - provisional,
            "rule_kind_counts": kind_counts,
            "current_text_cross_check": {
                "provider": "ConsultantPlus",
                "url": url,
                "edition_date_reported": "2026-07-26",
                "checked_on": "2026-12-11",
                "status": cross_status,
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
            for key in (
                "rule_count", "provisional_rule_count", "repealed_provision_count",
                "rule_kind_counts", "current_text_cross_check",
            )
        }

    combined = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Articles 20-24",
        "rule_count": len(all_rules),
        "provisional_rule_count": sum(
            row["status"] == "provisional_formalization" for row in all_rules
        ),
        "repealed_provision_count": sum(
            row["status"] == "repealed_provision_retained_for_history" for row in all_rules
        ),
        "article_summaries": article_summaries,
        "source_sha256": SOURCE_SHA256,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "coverage_effect": "none; 67-FZ remains locator_recorded",
    }
    (root / "results" / "articles20-24-summary.json").write_text(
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
