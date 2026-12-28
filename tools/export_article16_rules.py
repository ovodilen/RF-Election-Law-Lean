#!/usr/bin/env python3
"""Validate Article 16 rule records and derive their CSV and summary files."""

from __future__ import annotations

import argparse
import csv
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RULES_PATH = ROOT / "results" / "article16-rules.jsonl"
FIELDS = (
    "rule_id",
    "act_id",
    "provision_id",
    "rule_family",
    "rule_kind",
    "status",
    "source_sha256",
    "source_transport_security",
    "source_server_authenticated_by_tls",
    "current_text_cross_check",
    "quote",
    "formal_rule",
    "lean_module",
    "lean_declarations",
)
SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"
ARTICLE_URL = (
    "https://www.consultant.ru/document/cons_doc_LAW_37119/"
    "d06567c4151e154115ddf0f7a286b2b703bc3230/"
)
EXPECTED_PROVISIONS = (
    [f"article-16/paragraph-{number}" for number in range(1, 10)]
    + ["article-16/paragraph-9.1"]
    + [f"article-16/paragraph-{number}" for number in range(10, 13)]
)
SHA256_RE = re.compile(r"^[0-9a-f]{64}$")


def load_rules(path: Path = RULES_PATH) -> list[dict]:
    rules = [
        json.loads(line)
        for line in path.read_text(encoding="utf-8").splitlines()
        if line.strip()
    ]
    if len(rules) != len(EXPECTED_PROVISIONS):
        raise ValueError(
            f"expected all {len(EXPECTED_PROVISIONS)} Article 16 provisions, got {len(rules)}"
        )

    seen: set[str] = set()
    for expected_provision, rule in zip(EXPECTED_PROVISIONS, rules, strict=True):
        for key in (
            "schema_version", "rule_id", "act_id", "provision_id", "quote",
            "source", "current_text_cross_check", "formal_rule", "lean",
            "limitations",
        ):
            if key not in rule:
                raise ValueError(f"{rule.get('rule_id', '<unknown>')}: missing {key}")
        if rule["schema_version"] != 1:
            raise ValueError(f"{rule['rule_id']}: unsupported schema_version")
        if rule["act_id"] != "fz-67-2002":
            raise ValueError(f"{rule['rule_id']}: unexpected act_id")
        if rule["provision_id"] != expected_provision:
            raise ValueError(
                f"{rule['rule_id']}: expected {expected_provision}, got {rule['provision_id']}"
            )
        if rule["rule_id"] in seen:
            raise ValueError(f"duplicate rule_id: {rule['rule_id']}")
        seen.add(rule["rule_id"])

        source = rule["source"]
        if not SHA256_RE.fullmatch(source.get("sha256", "")):
            raise ValueError(f"{rule['rule_id']}: invalid source SHA-256")
        if source.get("sha256") != SOURCE_SHA256:
            raise ValueError(f"{rule['rule_id']}: unexpected source SHA-256")
        if source.get("transport_security") != "unencrypted_http":
            raise ValueError(f"{rule['rule_id']}: source transport must remain explicit")
        if source.get("server_authenticated_by_tls") is not False:
            raise ValueError(f"{rule['rule_id']}: HTTP source cannot claim TLS authentication")
        if source.get("source_path") is not None:
            raise ValueError(f"{rule['rule_id']}: user-supplied source must not be labelled an official text artifact")
        if rule["lean"].get("module") != "RFElectionLaw.Article16":
            raise ValueError(f"{rule['rule_id']}: unexpected Lean module")
        if not rule["lean"].get("declarations"):
            raise ValueError(f"{rule['rule_id']}: missing Lean declarations")
        if not rule["quote"].strip():
            raise ValueError(f"{rule['rule_id']}: missing exact source quote")
        if not isinstance(rule["formal_rule"], dict):
            raise ValueError(f"{rule['rule_id']}: formal_rule must be an object")
        if not rule["limitations"]:
            raise ValueError(f"{rule['rule_id']}: limitations must be explicit")

        cross_check = rule["current_text_cross_check"]
        if cross_check.get("url") != ARTICLE_URL:
            raise ValueError(f"{rule['rule_id']}: unexpected current-text cross-check URL")
        if cross_check.get("status") != "secondary_reference_cross_check_only":
            raise ValueError(f"{rule['rule_id']}: secondary cross-check must not be called official")

    return rules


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
        "source_server_authenticated_by_tls": str(
            source["server_authenticated_by_tls"]
        ).lower(),
        "current_text_cross_check": rule["current_text_cross_check"]["status"],
        "quote": rule["quote"],
        "formal_rule": json.dumps(
            rule["formal_rule"], ensure_ascii=False, separators=(",", ":")
        ),
        "lean_module": rule["lean"]["module"],
        "lean_declarations": ";".join(rule["lean"]["declarations"]),
    }


def export_rules(root: Path = ROOT) -> dict:
    rules = load_rules(root / "results" / "article16-rules.jsonl")
    csv_path = root / "results" / "article16-rules.csv"
    with csv_path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)

    by_kind = Counter(rule["rule_kind"] for rule in rules)
    by_family = Counter(rule["rule_family"] for rule in rules)
    source_hashes = sorted({rule["source"]["sha256"] for rule in rules})
    summary = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Article 16, paragraphs 1-12 and 9.1",
        "rule_count": len(rules),
        "rule_family_counts": dict(sorted(by_family.items())),
        "rule_kind_counts": dict(sorted(by_kind.items())),
        "status_counts": {"provisional_formalization": len(rules)},
        "lean_declaration_references": sum(
            len(rule["lean"].get("declarations", [])) for rule in rules
        ),
        "source_document_count": len(source_hashes),
        "source_sha256": source_hashes,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "current_text_cross_check": {
            "provider": "ConsultantPlus",
            "edition_date_reported": "2026-07-26",
            "checked_on": "2026-12-11",
            "status": "secondary_reference_cross_check_only",
        },
        "archived_source_file_count": 0,
        "repository_copy_file_count": 1,
        "repository_copy": {
            "status": "user_supplied_http_copy_archived",
            "path": "sources/user-provided/2026-12-11/fz-67-2002.mht",
            "sha256": SOURCE_SHA256,
            "byte_length": 1147641,
            "transport_security": "unencrypted_http",
            "server_authenticated_by_tls": False,
            "coverage_effect": "does_not_advance_official_text_coverage",
        },
        "coverage_effect": "none; 67-FZ remains locator_recorded",
        "limitations": [
            "Rules are provisional formalizations, not a legal opinion.",
            "The supplied source was received over unencrypted HTTP and is not TLS-authenticated.",
            "A byte-identical user-supplied MHTML copy is present in the repository; it remains an intake copy, not a verified official-text artifact.",
            "The current-text comparison uses a secondary legal reference and does not replace official publication capture.",
            "Residence, eligibility, court decisions, military-unit location, reporting events, authority and completeness of submitted data are explicit legal or factual inputs.",
            "Calendar intervals are represented as externally checked reporting-frequency facts; this module does not calculate calendar months.",
            "The model does not implement Federal Law No. 143-FZ, the CEC regulation on the state registration system, or internal GAS Vybory procedures.",
            "Personal-data fields are modelled only as completeness predicates; no personal data is stored in this rule dataset.",
            "The federal-city territorial executive recipient under Article 16(5) is a separate route; city-law designation and correspondence to the reporting body's location are external evidence and are not inferred from municipality names.",
        ],
    }
    (root / "results" / "article16-summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return summary


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    print(json.dumps(export_rules(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
