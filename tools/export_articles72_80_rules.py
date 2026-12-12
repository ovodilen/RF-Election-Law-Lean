#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Articles 72–80 of 67-FZ."""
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
METADATA_PATH = "data/articles72_80_metadata.json"
ARTICLES = ("72", "73", "74", "75", "76", "77", "78", "79", "80")
ARTICLE_NUMBERS = {article: int(article) for article in ARTICLES}
EXPECTED_COUNTS = {"72": 4, "73": 13, "74": 6, "75": 17, "76": 35, "77": 31, "78": 6, "79": 1, "80": 10}
REPEALED = {"article-80/paragraph-6"}
FAMILIES = {
  "72": "publication_of_vote_and_election_results",
  "73": "legal_effect_of_referendum_decisions",
  "74": "state_automated_election_system",
  "75": "appeals_against_violations_of_electoral_rights",
  "76": "cancellation_of_candidate_registration",
  "77": "cancellation_of_vote_totals_and_election_results",
  "78": "complaint_filing_and_review_deadlines",
  "79": "liability_for_electoral_law_violations",
  "80": "commencement_and_historical_transition"
}
FIELDS = ["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_sha256","source_transport_security","source_server_authenticated_by_tls","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]

def normalize(value: str) -> str:
    return " ".join(value.replace(chr(160), " ").split())


def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_]", "_", value)


def declaration_name(article: str, suffix: str) -> str:
    return f"article{article}NormP{safe_name(suffix)}"


def load_metadata(root: Path) -> dict:
    data = json.loads((root / METADATA_PATH).read_text(encoding="utf-8"))
    if data["schema_version"] != 1 or data["act_id"] != "fz-67-2002" or data["batch"] != "articles-72-80":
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
                self.parts.append("\\n")

    parser = TextOnly()
    parser.feed(html)
    corpus = normalize("".join(parser.parts))
    total = 0
    repealed_seen = set()
    required_unmarked = {
        "article-73/paragraph-7.ground-1", "article-73/paragraph-7.ground-2",
        "article-73/paragraph-7.ground-3", "article-80/paragraph-3.item-1",
        "article-80/paragraph-3.item-2", "article-80/paragraph-3.item-3",
    }
    all_ids = set()
    for article in ARTICLES:
        rows = data["articles"].get(article, [])
        if len(rows) != EXPECTED_COUNTS[article]:
            raise ValueError(f"Article {article}: expected {EXPECTED_COUNTS[article]} provisions, got {len(rows)}")
        ids = [row["provision_id"] for row in rows]
        if len(ids) != len(set(ids)) or any(not item.startswith(f"article-{article}/paragraph-") for item in ids):
            raise ValueError(f"Article {article}: duplicate or out-of-article provision id")
        all_ids.update(ids)
        check = data["current_text_cross_checks"].get(article, {})
        if check.get("provider") != "ConsultantPlus" or check.get("status") != "secondary_reference_cross_check_only":
            raise ValueError(f"Article {article}: secondary cross-check is mislabeled")
        if check.get("edition_date_reported") != "2026-07-26" or check.get("checked_on") != "2026-12-12":
            raise ValueError(f"Article {article}: unexpected cross-check metadata")
        for row in rows:
            provision_id = row["provision_id"]
            expected_status = "repealed" if provision_id in REPEALED else "active"
            if row.get("status") != expected_status:
                raise ValueError(f"{provision_id}: expected {expected_status}, got {row.get('status')}")
            allowed = {"duty", "prohibition", "permission", "power", "right", "procedure",
                       "exception", "responsibility", "effect", "delegation", "other", "repeal"}
            if row.get("rule_kind") not in allowed:
                raise ValueError(f"{provision_id}: unsupported rule kind")
            if (expected_status == "repealed") != (row["rule_kind"] == "repeal"):
                raise ValueError(f"{provision_id}: repeal status/kind mismatch")
            if not row.get("actor", "").strip() or not row.get("what", "").strip():
                raise ValueError(f"{provision_id}: actor and rule text are required")
            quote = normalize(row.get("quote", ""))
            # Superscript digits may be separate HTML spans. Ignore whitespace-only
            # presentation differences, but preserve non-whitespace character order.
            if not quote or "".join(quote.split()) not in "".join(corpus.split()):
                raise ValueError(f"{provision_id}: quote absent from archived MHTML")
            if expected_status == "repealed":
                repealed_seen.add(provision_id)
        total += len(rows)

    if total != 123 or repealed_seen != REPEALED:
        raise ValueError(f"inventory mismatch: total={total}, repealed={len(repealed_seen)}")
    if not required_unmarked.issubset(all_ids):
        raise ValueError(f"missing technical IDs for unmarked statutory lists: {required_unmarked - all_ids}")

    required_transitions = {"article-72", "article-76"}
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
    rule = {
        "schema_version": 1,
        "rule_id": f"fz-67-2002-art{article}-p{safe_name(suffix)}",
        "act_id": "fz-67-2002",
        "article": ARTICLE_NUMBERS[article],
        "provision_id": row["provision_id"],
        "rule_family": FAMILIES[article],
        "rule_kind": row["rule_kind"],
        "status": "provisional_formalization" if active else "repealed_provision_retained_for_history",
        "source": {**data["source"], "source_basis": "user_supplied_export",
                   "reported_source_url": data["source"]["reported_url"]},
        "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": row["quote"],
        "formal_rule": {"actor": row["actor"], "rule": row["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {
            "module": f"RFElectionLaw.Article{article}",
            "declarations": [declaration_name(article, suffix)] if active else [],
        },
        "limitations": [
            "Provisional text-based formalization, not a legal opinion.",
            "The consolidated MHTML is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.",
            "ConsultantPlus is a secondary cross-check as of the edition reported on 26 July 2026, not an official text archive.",
            "Official amendment locators and binary archives are tracked separately; no official amendment binary for this batch is archived.",
            "Appointment-date transition conditions are external inputs; this module does not select an applicable edition without the appointment date.",
            "The actor field contains textual role hints; factual predicates, conditions and exceptions must be assessed against the full provision and case facts.",
            "A rule record is not a finding of a legal violation.",
        ],
    }
    for key in ("interpretive_notes", "transitional_notes"):
        notes = [note for note in data.get(key, [])
                 if note.get("provision_id") == row["provision_id"] or
                    (note.get("article") == article and note.get("scope") == "whole_article")]
        if notes:
            rule[key] = notes
    return rule


def lean_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)


def render_lean(article: str, rows: list[dict], data: dict) -> str:
    prefix = f"article{article}"
    lines = [
        "import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw", "open LegalNorm", "",
        f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 67-FZ.",
        f"Title: {data['article_titles'][article]}.",
        f"Source SHA-256: {data['source']['sha256']}; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.",
        "ConsultantPlus is a secondary cross-check only; official amendment locators and binary archive status are recorded separately.",
        "Technical IDs for unnumbered grounds/list items are repository identifiers, not statutory numbering.",
        "Norm declarations retain the full extracted text of each structural unit; classification and actor hints are provisional.",
        "The module does not determine facts, the applicable transition regime or legal violations.",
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
        "72": [
            "def article72SummaryToMediaWithinOneDay (days : Nat) : Bool := decide (days ≤ 1)",
            "def article72OfficialResultPublicationWithinOneMonth (months : Nat) : Bool := decide (months ≤ 1)",
            "def article72FullFederalResultsPublicationWithinThreeMonths (months : Nat) : Bool := decide (months ≤ 3)",
            "theorem article72_media_summary_deadline_is_one_day : article72SummaryToMediaWithinOneDay 1 = true ∧ article72SummaryToMediaWithinOneDay 2 = false := by decide",
            "theorem article72_official_result_publication_deadline_is_one_month : article72OfficialResultPublicationWithinOneMonth 1 = true ∧ article72OfficialResultPublicationWithinOneMonth 2 = false := by decide",
            "theorem article72_full_federal_results_publication_deadline_is_three_months : article72FullFederalResultsPublicationWithinThreeMonths 3 = true ∧ article72FullFederalResultsPublicationWithinThreeMonths 4 = false := by decide",
        ],
        "73": [
            "def article73ReferendumDecisionChangeNotEarlierThanTwoYears (yearsElapsed : Nat) : Bool := decide (yearsElapsed ≥ 2)",
            "def article73NormativeActChangeNotEarlierThanFiveYears (yearsElapsed : Nat) : Bool := decide (yearsElapsed ≥ 5)",
            "def article73ImplementationDeadlineSetWithinFifteenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)",
            "def article73ImplementationActDeadlineWithinThreeMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 3)",
            "theorem article73_decision_change_wait_is_two_years : article73ReferendumDecisionChangeNotEarlierThanTwoYears 2 = true ∧ article73ReferendumDecisionChangeNotEarlierThanTwoYears 1 = false := by decide",
            "theorem article73_normative_act_change_wait_is_five_years : article73NormativeActChangeNotEarlierThanFiveYears 5 = true ∧ article73NormativeActChangeNotEarlierThanFiveYears 4 = false := by decide",
            "theorem article73_implementation_schedule_must_be_set_within_fifteen_days : article73ImplementationDeadlineSetWithinFifteenDays 15 = true ∧ article73ImplementationDeadlineSetWithinFifteenDays 16 = false := by decide",
            "theorem article73_implementing_act_deadline_is_at_most_three_months : article73ImplementationActDeadlineWithinThreeMonths 3 = true ∧ article73ImplementationActDeadlineWithinThreeMonths 4 = false := by decide",
        ],
        "76": [
            "def article76FederalListRemovalExceedsTwentyFivePercent (removed total : Nat) : Bool := decide (removed * 100 > total * 25)",
            "def article76RegionalAndLocalListRemovalExceedsFiftyPercent (removed total : Nat) : Bool := decide (removed * 100 > total * 50)",
            "def article76AdditionalCampaignFundsExceedFivePercent (additional limit : Nat) : Bool := decide (additional * 100 > limit * 5)",
            "theorem article76_federal_list_removal_threshold_is_strictly_over_twenty_five_percent : article76FederalListRemovalExceedsTwentyFivePercent 26 100 = true ∧ article76FederalListRemovalExceedsTwentyFivePercent 25 100 = false := by decide",
            "theorem article76_regional_list_removal_threshold_is_strictly_over_fifty_percent : article76RegionalAndLocalListRemovalExceedsFiftyPercent 51 100 = true ∧ article76RegionalAndLocalListRemovalExceedsFiftyPercent 50 100 = false := by decide",
            "theorem article76_extra_campaign_funds_threshold_is_strictly_over_five_percent : article76AdditionalCampaignFundsExceedFivePercent 6 100 = true ∧ article76AdditionalCampaignFundsExceedFivePercent 5 100 = false := by decide",
        ],
        "77": [
            "def article77AdditionalCampaignFundsExceedTenPercent (additional limit : Nat) : Bool := decide (additional * 100 > limit * 10)",
            "theorem article77_extra_campaign_funds_threshold_is_strictly_over_ten_percent : article77AdditionalCampaignFundsExceedTenPercent 11 100 = true ∧ article77AdditionalCampaignFundsExceedTenPercent 10 100 = false := by decide",
        ],
        "78": [
            "def article78CourtComplaintWithinTenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)",
            "def article78CommissionComplaintWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)",
            "def article78GeneralComplaintWithinFifteenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)",
            "def article78PostCampaignComplaintWithinThirtyDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 30)",
            "theorem article78_court_complaint_deadline_is_ten_days : article78CourtComplaintWithinTenDays 10 = true ∧ article78CourtComplaintWithinTenDays 11 = false := by decide",
            "theorem article78_commission_complaint_deadline_is_five_days : article78CommissionComplaintWithinFiveDays 5 = true ∧ article78CommissionComplaintWithinFiveDays 6 = false := by decide",
            "theorem article78_general_campaign_complaint_deadline_is_fifteen_days : article78GeneralComplaintWithinFifteenDays 15 = true ∧ article78GeneralComplaintWithinFifteenDays 16 = false := by decide",
            "theorem article78_post_campaign_complaint_deadline_is_thirty_days : article78PostCampaignComplaintWithinThirtyDays 30 = true ∧ article78PostCampaignComplaintWithinThirtyDays 31 = false := by decide",
        ],
        "80": [
            "def article80EntryIntoForceWaitAtLeastTenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≥ 10)",
            "def article80HistoricalRepealTakesEffectAfterSixMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≥ 6)",
            "theorem article80_entry_into_force_wait_is_ten_days : article80EntryIntoForceWaitAtLeastTenDays 10 = true ∧ article80EntryIntoForceWaitAtLeastTenDays 9 = false := by decide",
            "theorem article80_historical_repeal_wait_is_six_months : article80HistoricalRepealTakesEffectAfterSixMonths 6 = true ∧ article80HistoricalRepealTakesEffectAfterSixMonths 5 = false := by decide",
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
    return "\\n".join(lines)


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
        (root / "RFElectionLaw" / f"Article{article}.lean").write_text(render_lean(article, rows, data), encoding="utf-8")
        stem = f"article{article}"
        (root / "results" / f"{stem}-rules.jsonl").write_text(
            "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\\n" for rule in rules),
            encoding="utf-8")
        with (root / "results" / f"{stem}-rules.csv").open("w", encoding="utf-8-sig", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=FIELDS, lineterminator="\\r\\n")
            writer.writeheader()
            writer.writerows(flatten(rule) for rule in rules)

        provisional = sum(rule["status"] == "provisional_formalization" for rule in rules)
        interpretive = [n for n in data.get("interpretive_notes", []) if n.get("article") == article]
        transitional = [n for n in data.get("transitional_notes", []) if n.get("article") == article]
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
        (root / "results" / f"{stem}-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\\n", encoding="utf-8")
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
        "schema_version": 1, "dataset": "rules", "scope": "Federal Law No. 67-FZ, Articles 72–80",
        "article_count": len(ARTICLES), "structural_provision_count": len(all_rules), "rule_count": len(all_rules),
        "provisional_rule_count": sum(r["status"] == "provisional_formalization" for r in all_rules),
        "repealed_provision_count": sum(r["status"] == "repealed_provision_retained_for_history" for r in all_rules),
        "article_summaries": {article: summaries[article] for article in ARTICLES},
        "source_sha256": data["source"]["sha256"], "source_transport": "unencrypted_http",
        "source_authenticated_by_tls": False, "archived_official_source_file_count": 0,
        "official_amendment_references": data["official_amendment_references"],
        "related_amendment_context": data.get("related_amendment_context", []),
        "transitional_note_count": len(data.get("transitional_notes", [])),
        "interpretive_note_count": len(data.get("interpretive_notes", [])),
        "coverage_effect": "none; 67-FZ remains locator_recorded",
    }
    (root / "results" / "articles72-80-summary.json").write_text(json.dumps(combined, ensure_ascii=False, indent=2) + "\\n", encoding="utf-8")
    return combined


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    print(json.dumps(export(args.root), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
