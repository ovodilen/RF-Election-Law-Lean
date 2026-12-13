#!/usr/bin/env python3
"""Validate and export the complete provision inventory for Federal Law No. 20-FZ."""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
from collections import Counter
from pathlib import Path

from tools import (
    export_fz20_gas_vybory_articles1_10_rules as articles1_10,
    export_fz20_gas_vybory_articles11_20_rules as articles11_20,
    export_fz20_gas_vybory_articles21_25_rules as articles21_25,
)

ROOT = Path(__file__).resolve().parents[1]
PACKAGES = (
    (articles1_10, tuple(str(i) for i in range(1, 11)), "RFElectionLaw/FZ20GASVybory/Articles1_10.lean"),
    (articles11_20, tuple(str(i) for i in range(11, 21)), "RFElectionLaw/FZ20GASVybory/Articles11_20.lean"),
    (articles21_25, tuple(str(i) for i in range(21, 26)), "RFElectionLaw/FZ20GASVybory/Articles21_25.lean"),
)
EXPECTED_BATCH_TOTALS = (
    {"structural_provisions": 80, "active_provisions": 79, "repealed_provisions": 1},
    {"structural_provisions": 48, "active_provisions": 47, "repealed_provisions": 1},
    {"structural_provisions": 38, "active_provisions": 38, "repealed_provisions": 0},
)
EXPECTED_TOTALS = {"structural_provisions": 166, "active_provisions": 164, "repealed_provisions": 2}
EXPECTED_REPEALED = {
    "article-2/paragraph-1/item-13",
    "article-13/paragraph-3",
}
ACT_ID = "fz-20-2003-gas-vybory"
ACT_MODULE = "RFElectionLaw/FZ20GASVybory/ActCoverage.lean"
FACADE_MODULE = "RFElectionLaw/FZ20GASVybory.lean"
FIELDS = articles1_10.FIELDS
OUTPUTS = {
    "results/fz20-gas-vybory-act-rules.jsonl": "jsonl",
    "results/fz20-gas-vybory-act-rules.csv": "csv",
    "results/fz20-gas-vybory-act-summary.json": "summary",
}


def render_act_coverage() -> str:
    out = [
        "import RFElectionLaw.FZ20GASVybory.Articles1_10",
        "import RFElectionLaw.FZ20GASVybory.Articles11_20",
        "import RFElectionLaw.FZ20GASVybory.Articles21_25",
        "",
        "namespace RFElectionLaw.FZ20GASVybory",
        "open RFElectionLaw.LegalNorm",
        "",
        "/-!",
        "Act-wide inventory for Federal Law No. 20-FZ of 10 January 2003.",
        "This module joins the three independently generated article packages.",
        "It checks article numbering, coverage completeness and structural validity.",
        "It does not prove legal interpretation or source authenticity.",
        "-/",
        "",
        "def gasVyboryActCoverage : List ArticleCoverage := [",
    ]
    names = [f"gasArticle{i}Coverage" for i in range(1, 26)]
    for start in range(0, len(names), 4):
        chunk = names[start:start + 4]
        suffix = "," if start + 4 < len(names) else ""
        out.append("  " + ", ".join(chunk) + suffix)
    out.extend([
        "]",
        "",
        "def gasVyboryActArticleNumbers : List Nat :=",
        "  gasVyboryActCoverage.map ArticleCoverage.articleNumber",
        "",
        "theorem gasVyboryAct_article_count : gasVyboryActCoverage.length = 25 := by decide",
        "",
        "theorem gasVyboryAct_article_numbers :",
        "    gasVyboryActArticleNumbers = List.range 25 |>.map (· + 1) := by decide",
        "",
        "theorem gasVyboryAct_coverage_complete :",
        "    gasVyboryActCoverage.all ArticleCoverage.complete = true := by decide",
        "",
        "theorem gasVyboryAct_coverage_valid :",
        "    gasVyboryActCoverage.all ArticleCoverage.valid = true := by decide",
        "",
        "end RFElectionLaw.FZ20GASVybory",
        "",
    ])
    return "\n".join(out)


def validate_act(root: Path = ROOT) -> dict:
    packages: list[dict] = []
    articles: dict[str, list[dict]] = {}
    all_rows: list[tuple[str, dict, object, dict]] = []
    source_fingerprints: list[dict] = []
    current_editions: list[dict] = []

    for (exporter, expected_articles, lean_path), expected_totals in zip(PACKAGES, EXPECTED_BATCH_TOTALS, strict=True):
        data = exporter.load_metadata(root)
        actual_articles = tuple(exporter.ARTICLES)
        if actual_articles != expected_articles:
            raise ValueError(f"{exporter.__name__}: article range mismatch: {actual_articles}")
        if set(data["articles"]) != set(expected_articles):
            raise ValueError(f"{exporter.__name__}: metadata article keys mismatch")
        if data.get("act_id") != ACT_ID:
            raise ValueError(f"{exporter.__name__}: wrong act_id")
        if data.get("expected_totals") != expected_totals:
            raise ValueError(f"{exporter.__name__}: batch totals mismatch")
        if (root / lean_path).read_text(encoding="utf-8") != exporter.render_lean(data):
            raise ValueError(f"{lean_path}: generated Lean does not match package metadata")

        source = data["source"]
        source_fingerprints.append({
            "sha256": source["sha256"],
            "byte_length": source["byte_length"],
            "html_payload_sha256": source["html_payload_sha256"],
            "html_payload_byte_length": source["html_payload_byte_length"],
            "source_path": source["source_path"],
            "manifest_path": source["manifest_path"],
            "reported_provenance": source["reported_provenance"],
            "transport_security": source["transport_security"],
            "server_authenticated_by_tls": source["server_authenticated_by_tls"],
            "official_raw_response_archived": source["official_raw_response_archived"],
        })
        edition = data["current_text_cross_check"]
        current_editions.append({
            "provider": edition["provider"],
            "status": edition["status"],
            "edition_date_reported": edition["edition_date_reported"],
        })

        for article in expected_articles:
            if article in articles:
                raise ValueError(f"Duplicate article package: {article}")
            rows = data["articles"][article]
            if len(rows) != exporter.EXPECTED[article]:
                raise ValueError(f"Article {article}: package row count mismatch")
            articles[article] = rows
            for row in rows:
                all_rows.append((article, row, exporter, data))

        packages.append({
            "batch": data["batch"],
            "scope": data["scope"],
            "articles": list(expected_articles),
            "structural_provisions": expected_totals["structural_provisions"],
            "active_provisions": expected_totals["active_provisions"],
            "repealed_provisions": expected_totals["repealed_provisions"],
            "lean_module": lean_path,
        })

    expected_numbers = [str(i) for i in range(1, 26)]
    if sorted(articles, key=int) != expected_numbers:
        raise ValueError("The act must contain each Article 1–25 exactly once")
    if len(source_fingerprints) != len(PACKAGES) or any(x != source_fingerprints[0] for x in source_fingerprints[1:]):
        raise ValueError("The three packages must use the exact same pinned source archive and provenance")
    if len(current_editions) != 3 or any(x != current_editions[0] for x in current_editions[1:]):
        raise ValueError("The three packages disagree on the secondary edition cross-check")
    source = source_fingerprints[0]
    if source["reported_provenance"] != "origin_not_embedded_in_upload":
        raise ValueError("User-supplied source origin was overstated")
    if source["transport_security"] != "unknown" or source["server_authenticated_by_tls"] is not None:
        raise ValueError("Unknown source transport must remain unknown")
    if source["official_raw_response_archived"] is not False:
        raise ValueError("No official raw HTTPS response was archived")

    ids: set[str] = set()
    status_totals: Counter[str] = Counter()
    article_summaries: dict[str, dict] = {}
    for article in expected_numbers:
        rows = articles[article]
        article_ids: set[str] = set()
        for row in rows:
            provision_id = row["provision_id"]
            if provision_id in ids:
                raise ValueError(f"Duplicate provision ID: {provision_id}")
            ids.add(provision_id)
            article_ids.add(provision_id)
            if not provision_id.startswith(f"article-{article}/"):
                raise ValueError(f"{provision_id}: ID points to another article")
            if row["status"] not in {"active", "repealed"}:
                raise ValueError(f"{provision_id}: unsupported status {row['status']}")
            status_totals[row["status"]] += 1
            if row["node_type"] == "list_item":
                parent_id = row["parent_provision_id"]
                if not parent_id or parent_id not in article_ids and parent_id not in {
                    item["provision_id"] for item in rows
                }:
                    raise ValueError(f"{provision_id}: missing parent within Article {article}")
                parent = next(item for item in rows if item["provision_id"] == parent_id)
                if parent["node_type"] not in {"paragraph", "body"}:
                    raise ValueError(f"{provision_id}: list item parent must be a paragraph/body")
                if row["item"] is None or row["part"] is not None:
                    raise ValueError(f"{provision_id}: malformed list item numbering")
            elif row["node_type"] in {"paragraph", "body"}:
                if row["parent_provision_id"] is not None or row["item"] is not None:
                    raise ValueError(f"{provision_id}: top-level provision has child metadata")
                if row["node_type"] == "body" and row["part"] is not None:
                    raise ValueError(f"{provision_id}: unnumbered body has a statutory part number")
                if row["node_type"] == "paragraph" and row["part"] is None:
                    raise ValueError(f"{provision_id}: paragraph has no statutory part number")
            else:
                raise ValueError(f"{provision_id}: unknown node_type {row['node_type']}")
            if not row["what"].strip() or not row["quote"].strip():
                raise ValueError(f"{provision_id}: empty legal text or source quote")
            if row["quote"] != row["what"][:125]:
                raise ValueError(f"{provision_id}: quote prefix mismatch")

        article_summaries[article] = {
            "article_title": next(data["article_titles"][article] for _, _, _, data in all_rows if False) if False else None,
            "structural_provision_count": len(rows),
            "active_provision_count": sum(row["status"] == "active" for row in rows),
            "repealed_provision_count": sum(row["status"] == "repealed" for row in rows),
            "node_type_counts": dict(sorted(Counter(row["node_type"] for row in rows).items())),
            "rule_kind_counts": dict(sorted(Counter(row["rule_kind"] for row in rows).items())),
        }

    if len(all_rows) != EXPECTED_TOTALS["structural_provisions"]:
        raise ValueError(f"Expected 166 structural provisions, got {len(all_rows)}")
    actual_totals = {
        "structural_provisions": len(all_rows),
        "active_provisions": status_totals["active"],
        "repealed_provisions": status_totals["repealed"],
    }
    if actual_totals != EXPECTED_TOTALS:
        raise ValueError(f"Act totals mismatch: {actual_totals}")
    actual_repealed = {
        row["provision_id"]
        for _, row, _, _ in all_rows
        if row["status"] == "repealed"
    }
    if actual_repealed != EXPECTED_REPEALED:
        raise ValueError(f"Unexpected repealed inventory: {sorted(actual_repealed)}")

    for article in expected_numbers:
        article_summaries[article]["article_title"] = next(
            data["article_titles"][article]
            for exporter, _, _ in PACKAGES
            for data in [exporter.load_metadata(root)]
            if article in data["article_titles"]
        )

    root_text = (root / "RFElectionLaw.lean").read_text(encoding="utf-8")
    if root_text.count("import RFElectionLaw.FZ20GASVybory") != 1 or "import RFElectionLaw.FZ20GASVybory\n" not in root_text:
        raise ValueError("RFElectionLaw.lean must import the single act facade exactly once")
    facade = (root / FACADE_MODULE).read_text(encoding="utf-8")
    if facade != f"import RFElectionLaw.FZ20GASVybory.ActCoverage\n":
        raise ValueError("The act facade must expose ActCoverage only")
    if (root / ACT_MODULE).read_text(encoding="utf-8") != render_act_coverage():
        raise ValueError("ActCoverage Lean module does not match the canonical integration model")

    packages_lean = [lean_path for _, _, lean_path in PACKAGES]
    return {
        "packages": packages,
        "articles": articles,
        "all_rows": all_rows,
        "source": source,
        "edition": current_editions[0],
        "actual_totals": actual_totals,
        "article_summaries": article_summaries,
        "package_lean_modules": packages_lean,
    }


def render_outputs(root: Path = ROOT) -> dict[str, str]:
    act = validate_act(root)
    rules = [
        exporter.build_rule(article, row, data)
        for article, row, exporter, data in act["all_rows"]
    ]
    if len({rule["rule_id"] for rule in rules}) != len(rules):
        raise ValueError("Combined rule_id values are not unique")
    if len({rule["provision_id"] for rule in rules}) != len(rules):
        raise ValueError("Combined provision_id values are not unique")

    field_sets = {tuple(exporter.FIELDS) for exporter, _, _ in PACKAGES}
    if len(field_sets) != 1:
        raise ValueError("The package exporters use inconsistent CSV schemas")
    fields = list(FIELDS)
    jsonl = "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules)

    csv_buffer = io.StringIO(newline="")
    writer = csv.DictWriter(csv_buffer, fieldnames=fields, lineterminator="\r\n")
    writer.writeheader()
    for rule in rules:
        exporter = next(module for module, _, _ in PACKAGES if module.META == next(m for m in (articles1_10.META, articles11_20.META, articles21_25.META) if True)) if False else None
        source_exporter = next(module for module, _, _ in PACKAGES if rule["lean"]["module"].endswith(
            "Articles1_10" if rule["article"] <= 10 else "Articles11_20" if rule["article"] <= 20 else "Articles21_25"
        ))
        writer.writerow(source_exporter.flatten(rule))
    csv_text = "\ufeff" + csv_buffer.getvalue()

    summary = {
        "schema_version": 1,
        "dataset": "rules",
        "act_id": ACT_ID,
        "citation": "Федеральный закон от 10.01.2003 № 20-ФЗ",
        "scope": "Articles 1–25",
        "package_count": len(PACKAGES),
        "article_count": 25,
        **act["actual_totals"],
        "packages": act["packages"],
        "article_summaries": act["article_summaries"],
        "source": {
            "sha256": act["source"]["sha256"],
            "byte_length": act["source"]["byte_length"],
            "html_payload_sha256": act["source"]["html_payload_sha256"],
            "html_payload_byte_length": act["source"]["html_payload_byte_length"],
            "reported_provenance": act["source"]["reported_provenance"],
            "transport_security": act["source"]["transport_security"],
            "server_authenticated_by_tls": act["source"]["server_authenticated_by_tls"],
            "official_raw_response_archived": act["source"]["official_raw_response_archived"],
        },
        "current_text_cross_check": act["edition"],
        "coverage": {
            "stage": "locator_recorded",
            "official_text_artifact": None,
            "structure_artifact": None,
            "lean_module": None,
            "reason": "The preserved MHTML has unknown origin and transport; no authenticated official raw HTTPS response is archived.",
        },
        "limitations": [
            "The 166 records are a structural inventory across the three article packages, not a legal opinion.",
            "Actor and NormKind annotations are provisional navigation hints, not authoritative legal conclusions.",
            "Lean checks inventory completeness and structural validity; it does not prove legal interpretation, practical applicability, facts, or compliance.",
            "SHA-256 fingerprints identify preserved bytes; they do not prove official origin.",
            "The latest edition claim is a secondary-reference cross-check as of 23 May 2025, not a verified official-source capture.",
        ],
    }
    return {
        "results/fz20-gas-vybory-act-rules.jsonl": jsonl,
        "results/fz20-gas-vybory-act-rules.csv": csv_text,
        "results/fz20-gas-vybory-act-summary.json": json.dumps(summary, ensure_ascii=False, indent=2) + "\n",
    }


def write_outputs(root: Path = ROOT) -> dict:
    outputs = render_outputs(root)
    for relative, content in outputs.items():
        path = root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="")
    return {"files": list(outputs), "summary": json.loads(outputs["results/fz20-gas-vybory-act-summary.json"])}


def check_outputs(root: Path = ROOT) -> None:
    for relative, expected in render_outputs(root).items():
        path = root / relative
        if not path.is_file() or path.read_text(encoding="utf-8") != expected:
            raise ValueError(f"{relative} is missing or differs from the deterministic export")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--check", action="store_true", help="verify committed combined exports without writing")
    args = parser.parse_args()
    if args.check:
        check_outputs(args.root)
        print("FZ 20-FZ act inventory is consistent; combined exports are reproducible.")
    else:
        print(json.dumps(write_outputs(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
