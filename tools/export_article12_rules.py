#!/usr/bin/env python3
"""Validate Article 12 rule records and derive their CSV and summary files."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RULES_PATH = ROOT / "results" / "article12-rules.jsonl"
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
    "source_path",
    "source_archive_status",
    "quote",
    "formal_rule",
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
    if len(rules) != 9:
        raise ValueError(f"expected all 9 Article 12 paragraphs, got {len(rules)}")

    seen: set[str] = set()
    for number, rule in enumerate(rules, start=1):
        for key in ("schema_version", "rule_id", "act_id", "provision_id", "quote", "source", "formal_rule", "lean"):
            if key not in rule:
                raise ValueError(f"{rule.get('rule_id', '<unknown>')}: missing {key}")
        if rule["schema_version"] != 1:
            raise ValueError(f"{rule['rule_id']}: unsupported schema_version")
        expected_provision = f"article-12/paragraph-{number}"
        if rule["provision_id"] != expected_provision:
            raise ValueError(f"{rule['rule_id']}: expected {expected_provision}")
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
        if source.get("source_path") != "sources/user-provided/2026-12-11/fz-67-2002.mht":
            raise ValueError(f"{rule['rule_id']}: expected archived user-supplied MHTML path")
        if source.get("repository_copy_status") != "user_supplied_http_copy_archived":
            raise ValueError(f"{rule['rule_id']}: missing explicit user-copy archive status")
        repository_root = path.resolve().parents[1]
        archived_copy = repository_root / source["source_path"]
        if not archived_copy.is_file():
            raise ValueError(f"{rule['rule_id']}: archived user copy does not exist")
        if hashlib.sha256(archived_copy.read_bytes()).hexdigest() != source["sha256"]:
            raise ValueError(f"{rule['rule_id']}: archived user copy SHA-256 mismatch")
        if rule["lean"].get("module") != "RFElectionLaw.Article12":
            raise ValueError(f"{rule['rule_id']}: unexpected Lean module")
        if not rule["quote"].strip():
            raise ValueError(f"{rule['rule_id']}: missing exact source quote")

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
        "source_path": source["source_path"],
        "source_archive_status": source["repository_copy_status"],
        "source_server_authenticated_by_tls": str(source["server_authenticated_by_tls"]).lower(),
        "quote": rule["quote"],
        "formal_rule": json.dumps(rule["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": rule["lean"]["module"],
        "lean_declarations": ";".join(rule["lean"].get("declarations", [])),
    }


def export_rules(root: Path = ROOT) -> dict:
    rules = load_rules(root / "results" / "article12-rules.jsonl")
    csv_path = root / "results" / "article12-rules.csv"
    with csv_path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(flatten(rule) for rule in rules)

    by_kind = Counter(rule["rule_kind"] for rule in rules)
    summary = {
        "schema_version": 1,
        "dataset": "rules",
        "scope": "Federal Law No. 67-FZ, Article 12, paragraphs 1-9",
        "rule_count": len(rules),
        "rule_family_counts": {"referendum_question": len(rules)},
        "rule_kind_counts": dict(by_kind),
        "status_counts": {"provisional_formalization": len(rules)},
        "lean_declaration_references": sum(
            len(rule["lean"].get("declarations", [])) for rule in rules
        ),
        "source_document_count": len({rule["source"]["sha256"] for rule in rules}),
        "source_sha256": sorted({rule["source"]["sha256"] for rule in rules}),
        "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False,
        "archived_official_text_file_count": 0,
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
            "A byte-identical user-supplied MHTML copy is present in the repository; source_path points to that copy, not to an authenticated official-text artifact.",
            "Competence, rights impairment, conflicts, ambiguity, legal consequences and prohibited-topic classification are explicit inputs requiring legal review.",
            "No rule is inferred for federal referendum content beyond paragraph 1's delegation to a federal constitutional law.",
        ],
    }
    (root / "results" / "article12-summary.json").write_text(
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
