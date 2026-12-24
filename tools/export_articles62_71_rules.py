#!/usr/bin/env python3
"""Build Lean and provision-level result datasets for Articles 62–71 of 67-FZ."""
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
METADATA_PATH = "data/articles62_71_metadata.json"
ARTICLES = ("62", "63", "63.1", "64", "64.1", "65", "66", "67", "68", "69", "70", "71")
ARTICLE_NUMBERS = {"62": 62, "63": 63, "63.1": 631, "64": 64, "64.1": 641,
                   "65": 65, "66": 66, "67": 67, "68": 68, "69": 69, "70": 70, "71": 71}
MODULE_NAMES = {"63.1": "63_1", "64.1": "64_1"}
EXPECTED_COUNTS = {"62": 1, "63": 39, "63.1": 11, "64": 20, "64.1": 21,
                   "65": 17, "66": 29, "67": 20, "68": 63, "69": 11,
                   "70": 25, "71": 29}
REPEALED = {
    "article-62/paragraph-1",
    "article-63/paragraph-5.z", "article-63/paragraph-5.legacy-1",
    "article-63/paragraph-5.legacy-2", "article-63/paragraph-5.2",
    "article-65/paragraph-3",
    *(f"article-67/paragraph-2.legacy-{n}" for n in range(1, 8)),
    "article-68/paragraph-5.d", "article-68/paragraph-5.d.1", "article-68/paragraph-5.e",
    "article-68/paragraph-6.d", "article-68/paragraph-6.e", "article-68/paragraph-6.zh",
    "article-68/paragraph-6.z", "article-68/paragraph-6.i",
    *(f"article-68/paragraph-6.legacy-{n}" for n in range(1, 4)),
    "article-70/paragraph-2.a", "article-70/paragraph-3",
    "article-71/paragraph-1.legacy-1", "article-71/paragraph-4", "article-71/paragraph-11",
}
FAMILIES = {
    "62": "repealed_historical_provision",
    "63": "ballot_content_manufacture_and_transfer",
    "63.1": "multi_day_voting",
    "64": "in_person_voting_procedure",
    "64.1": "remote_electronic_voting",
    "65": "early_voting",
    "66": "voting_outside_voting_premises",
    "67": "precinct_protocol",
    "68": "precinct_vote_counting",
    "69": "higher_commission_tabulation",
    "70": "determination_of_election_and_referendum_results",
    "71": "repeat_and_additional_elections_and_vacant_mandates",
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


def module_name(article: str) -> str:
    return MODULE_NAMES.get(article, article.replace(".", "_"))


def declaration_name(article: str, suffix: str) -> str:
    return f"article{module_name(article)}NormP{safe_name(suffix)}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / METADATA_PATH).read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002" or data["batch"] != "articles-62-71":
        raise ValueError("unsupported metadata schema, act, or batch")

    source = data["source"]
    if source["sha256"] != "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba":
        raise ValueError("source digest mismatch")
    if source["source_path"] != "sources/user-provided/2026-12-11/fz-67-2002.mht":
        raise ValueError("unexpected source path")
    if source["transport_security"] != "unencrypted_http" or source["server_authenticated_by_tls"] is not False:
        raise ValueError("user-provided copy must remain marked as unencrypted HTTP")
    source_bytes = (root / source["source_path"]).read_bytes()
    if len(source_bytes) != source["byte_length"] or hashlib.sha256(source_bytes).hexdigest() != source["sha256"]:
        raise ValueError("archived source byte length or SHA-256 mismatch")

    message = BytesParser(policy=policy.default).parsebytes(source_bytes)
    part = next(p for p in message.walk() if p.get_content_type() == "text/html")
    html = part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251", errors="replace")

    class TextOnly(HTMLParser):
        def __init__(self):
            super().__init__()
            self.parts: list[str] = []
        def handle_data(self, value: str) -> None:
            self.parts.append(value)
        def handle_endtag(self, tag: str) -> None:
            if tag.lower() in {"p", "div", "tr", "table", "li", "br", "td", "th"}:
                self.parts.append("\n")

    parser = TextOnly()
    parser.feed(html)
    corpus = normalize("".join(parser.parts))
    total = 0
    repealed_seen = set()
    for article in ARTICLES:
        rows = data["articles"].get(article, [])
        if len(rows) != EXPECTED_COUNTS[article]:
            raise ValueError(f"Article {article}: expected {EXPECTED_COUNTS[article]} provisions, got {len(rows)}")
        ids = [row["provision_id"] for row in rows]
        if len(ids) != len(set(ids)) or any(not item.startswith(f"article-{article}/paragraph-") for item in ids):
            raise ValueError(f"Article {article}: duplicate or out-of-article provision id")
        check = data["current_text_cross_checks"].get(article, {})
        if check.get("provider") != "ConsultantPlus" or check.get("status") != "secondary_reference_cross_check_only":
            raise ValueError(f"Article {article}: secondary cross-check is mislabeled")
        if check.get("edition_date_reported") != "2026-07-26":
            raise ValueError(f"Article {article}: unexpected cross-check edition")
        for row in rows:
            provision_id = row["provision_id"]
            expected_status = "repealed" if provision_id in REPEALED else "active"
            if row.get("status") != expected_status:
                raise ValueError(f"{provision_id}: expected {expected_status}, got {row.get('status')}")
            if row.get("rule_kind") not in {"duty", "prohibition", "permission", "power", "right", "procedure",
                                           "exception", "responsibility", "effect", "delegation", "other", "repeal"}:
                raise ValueError(f"{provision_id}: unsupported rule kind")
            if (expected_status == "repealed") != (row["rule_kind"] == "repeal"):
                raise ValueError(f"{provision_id}: repeal status/kind mismatch")
            if not row.get("actor", "").strip() or not row.get("what", "").strip():
                raise ValueError(f"{provision_id}: actor and rule text are required")
            quote = normalize(row.get("quote", ""))
            # Superscript article/paragraph numbers may be separate HTML spans.
            # Ignore whitespace-only rendering differences, but preserve every
            # non-whitespace character and the exact character order.
            if not quote or "".join(quote.split()) not in "".join(corpus.split()):
                raise ValueError(f"{provision_id}: quote absent from archived MHTML")
            if expected_status == "repealed":
                repealed_seen.add(provision_id)
        total += len(rows)
    if total != 286 or repealed_seen != REPEALED:
        raise ValueError(f"inventory mismatch: total={total}, repealed={len(repealed_seen)}")

    required_transitions = {
        "article-63/paragraph-1", "article-63/paragraph-13", "article-63.1/paragraph-7",
        "article-64/paragraph-1", "article-64/paragraph-9", "article-64/paragraph-15", "article-65/paragraph-1", "article-66/paragraph-1",
        "article-66/paragraph-19", "article-67/paragraph-1.1", "article-68/paragraph-1",
        "article-69/paragraph-1", "article-70/paragraph-1", "article-71/paragraph-1",
    }
    actual_transitions = {note["provision_id"] for note in data.get("transitional_notes", [])}
    if not required_transitions.issubset(actual_transitions):
        raise ValueError(f"missing transition notes: {required_transitions - actual_transitions}")
    for amendment in data["official_amendment_references"]:
        if not amendment["archive_status"].endswith("text_not_archived"):
            raise ValueError("amendment binary archive status must not be overstated")
    return data


def build_rule(article: str, row: dict, data: dict) -> dict:
    suffix = row["provision_id"].split("/paragraph-")[-1]
    active = row["status"] == "active"
    mod = f"RFElectionLaw.Article{module_name(article)}"
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article.replace('.', '_')}-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "article": ARTICLE_NUMBERS[article],
        "article_label": article,
        "provision_id": row["provision_id"],
        "rule_family": FAMILIES[article],
        "rule_kind": row["rule_kind"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": {**data["source"], "source_basis": "user_supplied_export",
                   "reported_source_url": data["source"]["reported_url"]},
        "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": row["quote"],
        "formal_rule": {"actor": row["actor"], "rule": row["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": mod, "declarations": [declaration_name(article, suffix)] if active else []},
        "limitations": [
            "Provisional text-based formalization, not a legal opinion.",
            "The underlying consolidated MHTML is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check and does not replace an official HTTPS capture.",
            "Official amendment locators and binary archives are tracked separately; no official amendment binary for this batch is archived.",
            "Appointment-date transition conditions are external inputs; this module does not select an applicable edition without the appointment date.",
            "The actor field contains textual role hints; factual predicates, conditions and exceptions must be assessed against the full provision and case facts.",
            "A rule record is not a finding of a legal violation.",
        ],
    }
    for key in ("interpretive_notes", "transitional_notes"):
        notes = [note for note in data.get(key, []) if note.get("provision_id") == row["provision_id"]]
        if notes:
            rule[key] = notes
    return rule


def lean_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def render_lean(article: str, rows: list[dict], data: dict) -> str:
    mn = module_name(article)
    prefix = f"article{mn}"
    lines = [
        "import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw", "open LegalNorm", "",
        f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 67-FZ.",
        f"Title: {data['article_titles'][article]}.",
        f"Source SHA-256: {data['source']['sha256']}; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.",
        "ConsultantPlus is a secondary cross-check only; official amendment locators and binary archive status are recorded separately.",
        "Every separately numbered paragraph, inserted paragraph, lettered subparagraph, and preserved repealed fragment has a coverage entry.",
        "Norm declarations retain the complete extracted provision text; classification and actor hints are provisional and do not determine facts, legal applicability or violations.",
        "Repealed provisions remain visible in coverage but have no active Norm declaration.", "-/", ""
    ]
    for row in rows:
        if row["status"] == "repealed":
            continue
        suffix = row["provision_id"].split("/paragraph-")[-1]
        name = declaration_name(article, suffix)
        lines.extend([
            f"def {name} : Norm := {{",
            f"  kind := .{row['rule_kind']},",
            f"  who := {lean_string(row['actor'])},",
            f"  what := {lean_string(row['what'])},",
            f"  quote := {lean_string(row['quote'])}",
            "}", ""
        ])

    extras = {
        "63": [
            "def article63BallotManufactureWithinOneAndHalfPercent (registered manufactured : Nat) : Bool := decide (manufactured * 200 ≤ registered * 203)",
            "theorem article63_ballot_manufacture_limit_is_one_and_half_percent : article63BallotManufactureWithinOneAndHalfPercent 200 203 = true ∧ article63BallotManufactureWithinOneAndHalfPercent 200 204 = false := by decide",
        ],
        "63.1": [
            "def article63_1VotingDaysWithinThree (days : Nat) : Bool := decide (days ≤ 3)",
            "def article63_1DecisionWithinTenDays (daysAfterPublication : Nat) : Bool := decide (daysAfterPublication ≤ 10)",
            "theorem article63_1_voting_period_maximum_is_three_days : article63_1VotingDaysWithinThree 3 = true ∧ article63_1VotingDaysWithinThree 4 = false := by decide",
            "theorem article63_1_decision_deadline_is_ten_days : article63_1DecisionWithinTenDays 10 = true ∧ article63_1DecisionWithinTenDays 11 = false := by decide",
        ],
        "64": [
            "def article64VotingDurationAtLeastTenHours (hours : Nat) : Bool := decide (hours ≥ 10)",
            "def article64EarlyStartWithinTwoHours (hoursEarlier : Nat) : Bool := decide (hoursEarlier ≤ 2)",
            "theorem article64_minimum_voting_duration_is_ten_hours : article64VotingDurationAtLeastTenHours 10 = true ∧ article64VotingDurationAtLeastTenHours 9 = false := by decide",
            "theorem article64_early_start_shift_is_capped_at_two_hours : article64EarlyStartWithinTwoHours 2 = true ∧ article64EarlyStartWithinTwoHours 3 = false := by decide",
        ],
        "65": [
            "def article65EarlyVotingNotEarlierThanTwentyDays (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≥ 20)",
            "def article65ForeignPrecinctVotingNotEarlierThanFifteenDays (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≥ 15)",
            "theorem article65_general_early_voting_boundary_is_twenty_days : article65EarlyVotingNotEarlierThanTwentyDays 20 = true ∧ article65EarlyVotingNotEarlierThanTwentyDays 19 = false := by decide",
            "theorem article65_foreign_precinct_early_voting_boundary_is_fifteen_days : article65ForeignPrecinctVotingNotEarlierThanFifteenDays 15 = true ∧ article65ForeignPrecinctVotingNotEarlierThanFifteenDays 14 = false := by decide",
        ],
        "66": [
            "def article66OutsideVotingRequestWithinDeadline (daysBeforeVoting hoursBeforeClose : Nat) : Bool := decide (daysBeforeVoting ≤ 10 ∧ hoursBeforeClose ≥ 6)",
            "def article66DepartureNoticeWithinThirtyMinutes (minutesBeforeDeparture : Nat) : Bool := decide (minutesBeforeDeparture ≥ 30)",
            "theorem article66_outside_voting_request_boundaries : article66OutsideVotingRequestWithinDeadline 10 6 = true ∧ article66OutsideVotingRequestWithinDeadline 11 6 = false ∧ article66OutsideVotingRequestWithinDeadline 10 5 = false := by decide",
            "theorem article66_observer_notice_boundary_is_thirty_minutes : article66DepartureNoticeWithinThirtyMinutes 30 = true ∧ article66DepartureNoticeWithinThirtyMinutes 29 = false := by decide",
        ],
        "70": [
            "def article70SingleCandidateFailureThreshold (votesForCandidate turnout : Nat) : Bool := decide (votesForCandidate * 2 < turnout)",
            "def article70ReferendumParticipationMustExceedHalf (participants registered : Nat) : Bool := decide (participants * 2 > registered)",
            "theorem article70_single_candidate_failure_threshold_is_below_fifty_percent : article70SingleCandidateFailureThreshold 49 100 = true ∧ article70SingleCandidateFailureThreshold 50 100 = false := by decide",
            "theorem article70_referendum_participation_must_exceed_half : article70ReferendumParticipationMustExceedHalf 51 100 = true ∧ article70ReferendumParticipationMustExceedHalf 50 100 = false := by decide",
        ],
        "71": [
            "def article71VacantMandateCandidateProposalWithinFourteenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 14)",
            "theorem article71_candidate_proposal_deadline_is_fourteen_days : article71VacantMandateCandidateProposalWithinFourteenDays 14 = true ∧ article71VacantMandateCandidateProposalWithinFourteenDays 15 = false := by decide",
        ],
    }
    if article in extras:
        lines.extend(extras[article])
        lines.append("")

    ids = [row["provision_id"] for row in rows]
    lines.extend([
        f"def {prefix}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {ARTICLE_NUMBERS[article]},",
        "  expectedProvisionIds := [" + ", ".join(lean_string(value) for value in ids) + "],",
        "  provisions := [",
    ])
    for index, row in enumerate(rows):
        suffix = row["provision_id"].split("/paragraph-")[-1]
        status = "repealed" if row["status"] == "repealed" else "active"
        rules = "[]" if status == "repealed" else f"[{declaration_name(article, suffix)}]"
        comma = "," if index < len(rows) - 1 else ""
        lines.append(f"    {{ id := {lean_string(row['provision_id'])}, status := .{status}, rules := {rules} }}{comma}")
    lines.extend([
        "  ]", "}", "", f"theorem {prefix}Coverage_complete : {prefix}Coverage.complete = true := by decide",
        "", f"theorem {prefix}Coverage_valid : {prefix}Coverage.valid = true := by decide",
        "", "end RFElectionLaw", ""
    ])
    return "\n".join(lines)


def flatten(rule: dict) -> dict:
    return {
        "rule_id": rule["rule_id"], "act_id": rule["act_id"], "provision_id": rule["provision_id"],
        "article": rule["article"], "rule_family": rule["rule_family"], "rule_kind": rule["rule_kind"],
        "status": rule["status"], "source_sha256": rule["source"]["sha256"],
        "source_transport_security": rule["source"]["transport_security"],
        "source_server_authenticated_by_tls": str(rule["source"]["server_authenticated_by_tls"]).lower(),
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
        module = root / "RFElectionLaw" / f"Article{module_name(article)}.lean"
        module.write_text(render_lean(article, rows, data), encoding="utf-8")
        stem = f"article{article.replace('.', '_')}"
        jsonl = root / "results" / f"{stem}-rules.jsonl"
        jsonl.write_text("".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules), encoding="utf-8")
        with (root / "results" / f"{stem}-rules.csv").open("w", encoding="utf-8-sig", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\r\n")
            writer.writeheader()
            writer.writerows(flatten(rule) for rule in rules)
        provisional = sum(rule["status"] == "provisional_formalization" for rule in rules)
        interpretive = [n for n in data.get("interpretive_notes", []) if n["provision_id"].startswith(f"article-{article}/")]
        transitional = [n for n in data.get("transitional_notes", []) if n["provision_id"].startswith(f"article-{article}/")]
        summary = {
            "schema_version": 1, "dataset": "rules", "scope": f"Federal Law No. 67-FZ, Article {article}",
            "article_title": data["article_titles"][article], "structural_provision_count": len(rows),
            "rule_count": len(rules), "provisional_rule_count": provisional,
            "repealed_provision_count": len(rules) - provisional,
            "rule_kind_counts": dict(sorted(Counter(rule["rule_kind"] for rule in rules).items())),
            "current_text_cross_check": data["current_text_cross_checks"][article],
            "source_sha256": [data["source"]["sha256"]], "source_transport": "unencrypted_http",
            "source_authenticated_by_tls": False, "archived_official_source_file_count": 0,
            "repository_user_copy": {"status": "user_supplied_http_copy_archived", "path": data["source"]["source_path"],
                "byte_length": data["source"]["byte_length"], "sha256": data["source"]["sha256"],
                "transport_security": "unencrypted_http", "server_authenticated_by_tls": False},
            "coverage_effect": "none; 67-FZ remains locator_recorded",
            "interpretive_notes": interpretive, "transitional_notes": transitional,
        }
        (root / "results" / f"{stem}-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        summaries[article] = {
            "structural_provision_count": summary["structural_provision_count"],
            "rule_count": summary["rule_count"],
            "provisional_rule_count": summary["provisional_rule_count"],
            "repealed_provision_count": summary["repealed_provision_count"],
            "rule_kind_counts": summary["rule_kind_counts"],
            "current_text_cross_check": summary["current_text_cross_check"],
            "interpretive_note_count": len(interpretive),
            "transitional_note_count": len(transitional),
        }

    combined = {
        "schema_version": 1, "dataset": "rules", "scope": "Federal Law No. 67-FZ, Articles 62–71",
        "article_count": len(ARTICLES), "structural_provision_count": len(all_rules), "rule_count": len(all_rules),
        "provisional_rule_count": sum(r["status"] == "provisional_formalization" for r in all_rules),
        "repealed_provision_count": sum(r["status"] == "repealed_provision_retained_for_history" for r in all_rules),
        # JSON object keys that look like integers are serialized before decimal
        # article labels; keep exporter output stable with JavaScript tooling.
        "article_summaries": {
            article: summaries[article]
            for article in sorted(summaries, key=lambda value: (1, value) if "." in value else (0, int(value)))
        },
        "source_sha256": data["source"]["sha256"],
        "source_transport": "unencrypted_http", "source_authenticated_by_tls": False,
        "archived_official_source_file_count": 0, "official_amendment_references": data["official_amendment_references"],
        "transitional_note_count": len(data.get("transitional_notes", [])),
        "interpretive_note_count": len(data.get("interpretive_notes", [])),
        "coverage_effect": "none; 67-FZ remains locator_recorded",
    }
    (root / "results" / "articles62-71-summary.json").write_text(json.dumps(combined, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return combined


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    print(json.dumps(export(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
