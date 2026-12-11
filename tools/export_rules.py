#!/usr/bin/env python3
"""Validate the canonical JSONL rules and derive CSV and summary exports."""

from __future__ import annotations

import argparse
import csv
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RULES_PATH = ROOT / "results" / "rules.jsonl"
CSV_FIELDS = (
    "rule_id",
    "act_id",
    "provision_id",
    "rule_family",
    "rule_kind",
    "status",
    "source_sha256",
    "source_transport_security",
    "source_server_authenticated_by_tls",
    "quote",
    "formal_predicate",
    "lean_module",
    "lean_declarations",
)
SHA256_RE = re.compile(r"^[0-9a-f]{64}$")


def load_rules(path: Path = RULES_PATH) -> list[dict]:
    rules = [
        json.loads(line)
        for line in path.read_text(encoding="utf-8").splitlines()
        if line.strip()
    ]
    if not rules:
        raise ValueError("rules.jsonl must contain at least one rule")

    seen: set[str] = set()
    for rule in rules:
        for key in ("schema_version", "rule_id", "act_id", "provision_id", "quote", "source", "formal_rule", "lean"):
            if key not in rule:
                raise ValueError(f"{rule.get('rule_id', '<unknown>')}: missing {key}")
        if rule["schema_version"] != 1:
            raise ValueError(f"{rule['rule_id']}: unsupported schema_version")
        if rule["rule_id"] in seen:
            raise ValueError(f"duplicate rule_id: {rule['rule_id']}")
        seen.add(rule["rule_id"])
        source = rule["source"]
        if not SHA256_RE.fullmatch(source.get("sha256", "")):
            raise ValueError(f"{rule['rule_id']}: invalid source SHA-256")
        if source.get("transport_security") != "unencrypted_http":
            raise ValueError(f"{rule['rule_id']}: source transport must remain explicit")
        if source.get("server_authenticated_by_tls") is not False:
            raise ValueError(f"{rule['rule_id']}: HTTP source cannot claim TLS authentication")
        if source.get("source_path") is not None:
            if not (ROOT / source["source_path"]).is_file():
                raise ValueError(f"{rule['rule_id']}: archived source path does not exist")
        if not rule["quote"].strip():
            raise ValueError(f"{rule['rule_id']}: missing exact source quote")
        if rule["lean"].get("module") != "RFElectionLaw.Article11_1":
            raise ValueError(f"{rule['rule_id']}: unexpected Lean module")

    return rules


def flatten(rule: dict) -> dict:
    formal_rule = rule["formal_rule"]
    predicate = formal_rule.get("predicate")
    if predicate is None:
        predicate = json.dumps(
            formal_rule.get("predicate_by_mode", {
                "first_day": formal_rule.get("first_day"),
                "last_day": formal_rule.get("last_day"),
            }),
            ensure_ascii=False,
            sort_keys=True,
        )
    source = rule["source"]
    return {
        "rule_id": rule["rule_id"],
        "act_id": rule["act_id"],
        "provision_id": rule["provision_id"],
        "rule_family": rule.get("rule_family", ""),
        "rule_kind": rule.get("rule_kind", ""),
        "status": rule.get("status", ""),
        "source_sha256": source["sha256"],
        "source_transport_security": source["transport_security"],
        "source_server_authenticated_by_tls": str(source["server_authenticated_by_tls"]).lower(),
        "quote": rule["quote"],
        "formal_predicate": predicate,
        "lean_module": rule["lean"]["module"],
        "lean_declarations": ";".join(rule["lean"].get("declarations", [])),
    }


def export_rules(root: Path = ROOT) -> dict:
    rules = load_rules(root / "results" / "rules.jsonl")
    with (root / "results" / "rules.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=CSV_FIELDS)
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)

    by_kind = Counter(rule.get("rule_kind", "unknown") for rule in rules)
    by_status = Counter(rule.get("status", "unknown") for rule in rules)
    declarations = sum(len(rule["lean"].get("declarations", [])) for rule in rules)
    source_hashes = sorted({rule["source"]["sha256"] for rule in rules})
    summary = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Article 11.1, paragraphs 1-4",
        "rule_count": len(rules),
        "rule_family_counts": dict(sorted(Counter(rule.get("rule_family", "unknown") for rule in rules).items())),
        "rule_kind_counts": dict(sorted(by_kind.items())),
        "status_counts": dict(sorted(by_status.items())),
        "lean_declaration_references": declarations,
        "source_document_count": len(source_hashes),
        "source_sha256": source_hashes,
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "archived_source_file_count": sum(rule["source"].get("source_path") is not None for rule in rules),
        "repository_copy_file_count": 1,
        "repository_copy": {
            "status": "user_supplied_http_copy_archived",
            "path": "sources/user-provided/2026-12-11/fz-67-2002.mht",
            "sha256": "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba",
            "byte_length": 1147641,
            "transport_security": "unencrypted_http",
            "server_authenticated_by_tls": False,
            "coverage_effect": "does_not_advance_official_text_coverage",
        },
        "coverage_effect": "none; 67-FZ remains locator_recorded",
        "limitations": [
            "Rules are provisional formalizations, not a legal opinion.",
            "The supplied source was received over unencrypted HTTP and is not TLS-authenticated.",
            "A byte-identical user-supplied MHTML copy is present in the repository; it was received over unencrypted HTTP and is not TLS-authenticated. It remains an intake copy, not a verified official-text artifact.",
            "Lean declarations model stated inputs and do not determine legal facts or resolve special statutory exceptions.",
        ],
    }
    (root / "results" / "summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return summary


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    summary = export_rules(args.root)
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
