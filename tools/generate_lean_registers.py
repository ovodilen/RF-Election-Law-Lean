#!/usr/bin/env python3
"""Generate the Lean act inventory and coverage list from canonical JSON data."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INVENTORY_PATH = ROOT / "data" / "inventory.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"
INVENTORY_LEAN_PATH = ROOT / "RFElectionLaw" / "Inventory.lean"
COVERAGE_LEAN_PATH = ROOT / "RFElectionLaw" / "Coverage.lean"

ACT_NAMES = {
    "fz-67-2002": "guarantees67",
    "fz-19-2003": "presidentialElections19",
    "fz-20-2014-gd": "dumaElections20",
    "fkz-5-2004-referendum": "referendum5",
    "fz-20-2003-gas-vybory": "gasElections20",
    "fz-414-2021": "publicPower414",
    "fz-33-2025": "localGovernment33",
    "tver-code-20-zo-2003": "tverElectoralCode",
    "tver-referendum-law-26-zo-2007": "tverRegionalReferendum",
    "tver-local-referendum-law-70-zo-2018": "tverLocalReferendum",
}
JURISDICTIONS = {"federal": "federal", "tver": "tver"}
LOCATOR_STATUSES = {
    "direct_locator": "directLocator",
    "exact_document_locator_pending": "exactDocumentLocatorPending",
    "latest_amendment_locator": "latestAmendmentLocator",
}
COVERAGE_STAGES = {
    "locator_pending": "locatorPending",
    "locator_recorded": "locatorRecorded",
    "text_archived": "textArchived",
    "structure_parsed": "structureParsed",
    "norms_formalized": "normsFormalized",
    "proofs_checked": "proofsChecked",
}


def lean_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def render_inventory(data: dict) -> str:
    acts = data["acts"]
    unknown_ids = sorted({act["id"] for act in acts} - set(ACT_NAMES))
    missing_ids = sorted(set(ACT_NAMES) - {act["id"] for act in acts})
    if unknown_ids or missing_ids:
        raise ValueError(f"inventory act IDs differ from generator map: unknown={unknown_ids}, missing={missing_ids}")

    lines = [
        "/-!",
        "Generated from data/inventory.json by tools/generate_lean_registers.py.",
        "Edit the JSON source of truth, then regenerate this module.",
        "-/",
        "",
        "namespace RFElectionLaw",
        "",
        "inductive Jurisdiction where",
        "  | federal",
        "  | tver",
        "  deriving DecidableEq, Repr",
        "",
        "inductive LocatorStatus where",
        "  | directLocator",
        "  | exactDocumentLocatorPending",
        "  | latestAmendmentLocator",
        "  deriving DecidableEq, Repr",
        "",
        "structure ActRecord where",
        "  id : String",
        "  jurisdiction : Jurisdiction",
        "  citation : String",
        "  title : String",
        "  adoptedOn : String",
        "  officialPortalUrl : Option String",
        "  locatorStatus : LocatorStatus",
        "  deriving Repr",
        "",
    ]
    for act in acts:
        locator = act["official_portal_locator"]
        status = locator["status"]
        if status not in LOCATOR_STATUSES:
            raise ValueError(f"unsupported locator status for {act['id']}: {status}")
        jurisdiction = act["jurisdiction"]
        if jurisdiction not in JURISDICTIONS:
            raise ValueError(f"unsupported jurisdiction for {act['id']}: {jurisdiction}")
        # A portal search page is not an exact document locator.
        url = None if status == "exact_document_locator_pending" else locator["url"]
        url_expr = "none" if url is None else f"some {lean_string(url)}"
        lines.extend([
            f"def {ACT_NAMES[act['id']]} : ActRecord :=",
            "  {",
            f"    id := {lean_string(act['id'])}",
            f"    jurisdiction := .{JURISDICTIONS[jurisdiction]}",
            f"    citation := {lean_string(act['citation'])}",
            f"    title := {lean_string(act['title'])}",
            f"    adoptedOn := {lean_string(act['adopted_on'])}",
            f"    officialPortalUrl := {url_expr}",
            f"    locatorStatus := .{LOCATOR_STATUSES[status]}",
            "  }",
            "",
        ])
    names = [ACT_NAMES[act["id"]] for act in acts]
    lines.extend([
        "def currentLaws : List ActRecord :=",
        "  [" + ", ".join(names) + "]",
        "",
        "def idsUnique : List ActRecord → Bool",
        "  | [] => true",
        "  | item :: rest =>",
        "      !(rest.any (fun other => other.id == item.id)) && idsUnique rest",
        "",
        "theorem currentLaws_have_unique_ids :",
        "    idsUnique currentLaws = true := by",
        "  decide",
        "",
        f"theorem currentLaws_have_{len(acts)}_records :",
        f"    currentLaws.length = {len(acts)} := by",
        "  decide",
        "",
        "theorem currentLaws_contain_both_jurisdictions :",
        "    currentLaws.any (fun item => item.jurisdiction == .federal) = true ∧",
        "    currentLaws.any (fun item => item.jurisdiction == .tver) = true := by",
        "  decide",
        "",
        "end RFElectionLaw",
        "",
    ])
    return "\n".join(lines)


def render_coverage(data: dict) -> str:
    acts = data["acts"]
    if len({item["act_id"] for item in acts}) != len(acts):
        raise ValueError("coverage act IDs must be unique")
    lines = [
        "/-!",
        "Generated from data/coverage.json by tools/generate_lean_registers.py.",
        "Edit the JSON source of truth, then regenerate this module.",
        "-/",
        "",
        "namespace RFElectionLaw",
        "",
        "inductive CoverageStage where",
        "  | locatorPending",
        "  | locatorRecorded",
        "  | textArchived",
        "  | structureParsed",
        "  | normsFormalized",
        "  | proofsChecked",
        "  deriving DecidableEq, BEq, Repr",
        "",
        "structure CoverageRecord where",
        "  actId : String",
        "  stage : CoverageStage",
        "  deriving Repr",
        "",
        "def currentCoverage : List CoverageRecord :=",
        "  [",
    ]
    for index, record in enumerate(acts):
        stage = COVERAGE_STAGES.get(record["stage"])
        if stage is None:
            raise ValueError(f"unsupported coverage stage: {record['stage']}")
        comma = "," if index < len(acts) - 1 else ""
        lines.append(
            f"    {{ actId := {lean_string(record['act_id'])}, stage := .{stage} }}{comma}"
        )
    lines.extend([
        "  ]",
        "",
        "def coverageCount (target : CoverageStage) : Nat :=",
        "  (currentCoverage.filter (fun record => record.stage == target)).length",
        "",
        "def coverageIdsUnique : List CoverageRecord → Bool",
        "  | [] => true",
        "  | record :: rest =>",
        "      !(rest.any (fun other => other.actId == record.actId)) &&",
        "      coverageIdsUnique rest",
        "",
        "theorem currentCoverage_has_unique_ids :",
        "    coverageIdsUnique currentCoverage = true := by",
        "  decide",
        "",
        f"theorem currentCoverage_has_{len(acts)}_records :",
        f"    currentCoverage.length = {len(acts)} := by",
        "  decide",
        "",
    ])
    for source_stage, lean_stage in COVERAGE_STAGES.items():
        count = sum(record["stage"] == source_stage for record in acts)
        lines.extend([
            f"theorem coverageCount_{lean_stage}_is_{count} :",
            f"    coverageCount .{lean_stage} = {count} := by",
            "  decide",
            "",
        ])
    lines.extend(["end RFElectionLaw", ""])
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if generated Lean files are stale")
    args = parser.parse_args()
    inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
    coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))
    outputs = {
        INVENTORY_LEAN_PATH: render_inventory(inventory),
        COVERAGE_LEAN_PATH: render_coverage(coverage),
    }
    stale = []
    for path, expected in outputs.items():
        if args.check:
            if not path.is_file() or path.read_text(encoding="utf-8") != expected:
                stale.append(path.relative_to(ROOT).as_posix())
        else:
            path.write_text(expected, encoding="utf-8")
    if stale:
        print("Generated Lean registers are stale: " + ", ".join(stale), file=sys.stderr)
        print("Run: python tools/generate_lean_registers.py", file=sys.stderr)
        return 1
    print("Lean inventory and coverage match their canonical JSON registers.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
