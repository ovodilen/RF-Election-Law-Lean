#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 11–20."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles11_20_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = tuple(str(i) for i in range(11, 21))
EXPECTED = {"11": 2, "12": 12, "13": 1, "14": 5, "15": 4, "16": 19, "17": 15, "18": 4, "19": 3, "20": 1}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id", "act_id", "provision_id", "article", "rule_family", "rule_kind", "status", "source_upstream_commit", "source_git_blob_sha1", "edition_as_of", "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations"]
HEADER = re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]+)", re.MULTILINE)
PART = re.compile(r"^(\d+)(?:<sup>(\d+)</sup>)?\.\s+", re.MULTILINE)
FAMILY = {
    "11": "foreign_participation_and_observers",
    "12": "single_member_district_formation",
    "13": "federal_electoral_district",
    "14": "polling_station_formation",
    "15": "publication_of_polling_station_information",
    "16": "voter_register_compilation",
    "17": "voter_register_inclusion_and_exclusion",
    "18": "voter_register_inspection_and_correction",
    "19": "election_commission_hierarchy_and_status",
    "20": "formation_of_central_and_regional_commissions",
}
LIMITS = [
    "Provisional text-based formalization; not a legal opinion.",
    "The archived text is a pinned upstream Git copy, not a byte-for-byte raw official portal response. Its Git blob hash proves identity with that upstream commit, not independent portal authenticity.",
    "The current edition is reported as 02.05.2026 and cross-checked against ConsultantPlus as a secondary source.",
    "Article 16 is reproduced in the wording amended by Federal Law No. 130-FZ of 02.05.2026; under Article 6(2) of that law, this wording applies to legal relations connected with elections or referenda appointed after 02.05.2026.",
    "The election appointment date and other external facts are not computed by these Lean declarations; the transition model accepts the post-02.05.2026 condition as an input.",
    "Actor hints and classifications are provisional annotations; a rule record is not a finding of a legal violation.",
    "Nested items inside article parts remain embedded in the full text of the parent provision; they are not separately counted as top-level parts.",
]

def strip_markup(value: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def extract_articles(text: str) -> dict:
    matches = list(HEADER.finditer(text))
    found = {}
    for i, match in enumerate(matches):
        article = match.group(1)
        if article not in ARTICLES or match.group(2):
            continue
        raw = text[match.start():matches[i + 1].start() if i + 1 < len(matches) else len(text)]
        body = raw[raw.find("\n") + 1:]
        body = "\n".join(line for line in body.splitlines() if not re.match(r"^Глава\s+\d+\.", line)).strip()
        heading_note = ""
        head = re.match(r"^\((Наименование[^\n]*?)\)\s*", body)
        if head:
            heading_note = f"({head.group(1)})"
            body = body[head.end():].strip()
        editorial = ""
        note = re.search(r"\n+\((Особенности применения статьи\s+[^)]*)\)\s*$", body, re.IGNORECASE)
        if note:
            editorial = f"({note.group(1)})"
            body = body[:note.start()].strip()
        marks = list(PART.finditer(body))
        units = []
        if not marks:
            units.append({
                "provision_id": f"article-{article}/body", "part": "body",
                "status": "active", "rule_kind": "other", "actor": "",
                "what": body, "quote": (strip_markup(body).split(" (В редакции", 1)[0].strip() if article == "13" else strip_markup(body)[:125]), "technical_id": True,
            })
        else:
            for j, mark in enumerate(marks):
                part = mark.group(1) + (f".{mark.group(2)}" if mark.group(2) else "")
                value = body[mark.start():marks[j + 1].start() if j + 1 < len(marks) else len(body)].strip()
                status = "repealed" if "Часть утратила силу" in value else "active"
                units.append({
                    "provision_id": f"article-{article}/paragraph-{part}", "part": part,
                    "status": status, "rule_kind": "other", "actor": "",
                    "what": value, "quote": strip_markup(value)[:125],
                    "technical_id": bool(mark.group(2)),
                })
        found[article] = {"title": match.group(3).strip(), "units": units, "heading_note": heading_note, "editorial_note": editorial}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Articles 11–20 not all found: {sorted(found)}")
    return found

def load_metadata(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-20-2014-gd", "articles-11-20"):
        raise ValueError("metadata version mismatch")
    payload = (root / SOURCE).read_bytes()
    source = data["source"]
    if source["source_path"] != SOURCE or git_blob_sha1(payload) != source["upstream_blob_sha1"]:
        raise ValueError("source differs from pinned upstream Git blob")
    parsed = extract_articles(payload.decode("utf-8"))
    corpus = "".join(strip_markup(payload.decode("utf-8")).split())
    total = active_total = repealed_total = 0
    for article in ARTICLES:
        expected = EXPECTED[article]
        supplied = data["articles"].get(article, [])
        actual = parsed[article]
        if len(supplied) != expected or len(actual["units"]) != expected:
            raise ValueError(f"Article {article}: inventory mismatch")
        if data["article_titles"][article] != actual["title"]:
            raise ValueError(f"Article {article}: title mismatch")
        if data.get("article_heading_notes", {}).get(article, "") != actual["heading_note"]:
            raise ValueError(f"Article {article}: heading note mismatch")
        if data.get("article_editorial_notes", {}).get(article, "") != actual["editorial_note"]:
            raise ValueError(f"Article {article}: editorial note mismatch")
        for supplied_unit, actual_unit in zip(supplied, actual["units"], strict=True):
            for field in ("provision_id", "part", "status", "what", "quote", "technical_id"):
                if supplied_unit.get(field) != actual_unit[field]:
                    raise ValueError(f"{supplied_unit.get('provision_id')}: {field} differs from source")
            if supplied_unit.get("rule_kind") not in KINDS:
                raise ValueError(f"{supplied_unit['provision_id']}: invalid rule kind")
            if supplied_unit["status"] == "active":
                if not supplied_unit.get("actor", "").strip() or not supplied_unit.get("what", "").strip():
                    raise ValueError(f"{supplied_unit['provision_id']}: actor/text missing")
                if "".join(strip_markup(supplied_unit["quote"]).split()) not in corpus:
                    raise ValueError(f"{supplied_unit['provision_id']}: quote absent from source")
            elif supplied_unit.get("status") != "repealed":
                raise ValueError(f"{supplied_unit['provision_id']}: invalid status")
            total += 1
            active_total += supplied_unit["status"] == "active"
            repealed_total += supplied_unit["status"] == "repealed"
        check = data["current_text_cross_checks"][article]
        if (check.get("provider"), check.get("status"), check.get("edition_date_reported")) != ("ConsultantPlus", "secondary_reference_cross_check_only", "2026-05-02"):
            raise ValueError(f"Article {article}: secondary cross-check mismatch")
    if (total, active_total, repealed_total) != (66, 62, 4):
        raise ValueError(f"inventory totals differ: {(total, active_total, repealed_total)}")
    context = data["latest_consolidation_context"]
    if not context.get("affects_this_batch") or context.get("affected_batch_articles") != ["16"]:
        raise ValueError("130-FZ transition scope mismatch")
    if "16" not in context["amended_20_fz_articles"]:
        raise ValueError("Article 16 missing from amendment list")
    if "appointed after 2026-05-02" not in data["current_text_cross_checks"]["16"].get("transitional_applicability", ""):
        raise ValueError("Article 16 transition not documented")
    if source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim raw official response was archived")
    return data

def declaration(article: str, unit: dict) -> str:
    return "dumaArticle" + article + "Norm" + ("Body" if unit["part"] == "body" else "P" + unit["part"].replace(".", "_"))

def rule(article: str, unit: dict, data: dict) -> dict:
    name = declaration(article, unit)
    result = {
        "schema_version": 1,
        "rule_id": f"duma-2014-art{article}-{unit['part'].replace('.', '_')}",
        "act_id": "fz-20-2014-gd",
        "article": int(article),
        "provision_id": unit["provision_id"],
        "rule_family": FAMILY[article],
        "rule_kind": unit["rule_kind"],
        "status": "provisional_formalization",
        "source": data["source"],
        "current_text_cross_check": data["current_text_cross_checks"][article],
        "quote": unit["quote"],
        "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
        "lean": {"module": f"RFElectionLaw.Duma.Article{article}", "declarations": [name]},
        "limitations": LIMITS,
    }
    if article == "16":
        result["transitional_applicability"] = {
            "condition": "election_or_referendum_appointed_after_2026-05-02",
            "legal_source": "Federal Law No. 130-FZ of 02.05.2026, Article 6(2)",
        }
    return result

def render_proofs(article: str) -> list[str]:
    if article == "12":
        return [
            "def dumaArticle12SingleMemberDistrictCount : Nat := 225",
            "def dumaArticle12OrdinaryDeviationLimitPercent : Nat := 10",
            "def dumaArticle12RemoteDeviationLimitPercent : Nat := 15",
            "def dumaArticle12DistrictSchemeTermYears : Nat := 5",
            "def dumaArticle12SchemeSubmissionLeadDays : Nat := 80",
            "def dumaArticle12OldSchemePublicationLeadDays : Nat := 20",
            "theorem duma_article12_numeric_constraints : (dumaArticle12SingleMemberDistrictCount, dumaArticle12OrdinaryDeviationLimitPercent, dumaArticle12RemoteDeviationLimitPercent, dumaArticle12DistrictSchemeTermYears, dumaArticle12SchemeSubmissionLeadDays, dumaArticle12OldSchemePublicationLeadDays) = (225, 10, 15, 5, 80, 20) := by decide",
        ]
    if article == "14":
        return [
            "def dumaArticle14SiteListClarificationDeadlineDays : Nat := 10",
            "def dumaArticle14FallbackSiteFormationDeadlineDays : Nat := 12",
            "def dumaArticle14OrdinarySiteFormationLeadDays : Nat := 30",
            "def dumaArticle14ExceptionalSiteFormationLeadDays : Nat := 3",
            "def dumaArticle14OverseasSiteFormationLeadDays : Nat := 50",
            "def dumaArticle14OverseasNotificationLeadDays : Nat := 40",
            "theorem duma_article14_numeric_deadlines : (dumaArticle14SiteListClarificationDeadlineDays, dumaArticle14FallbackSiteFormationDeadlineDays, dumaArticle14OrdinarySiteFormationLeadDays, dumaArticle14ExceptionalSiteFormationLeadDays, dumaArticle14OverseasSiteFormationLeadDays, dumaArticle14OverseasNotificationLeadDays) = (10, 12, 30, 3, 50, 40) := by decide",
        ]
    if article == "15":
        return [
            "def dumaArticle15PublicationLeadDays : Nat := 45",
            "def dumaArticle15LateSiteInformationDeadlineDays : Nat := 2",
            "theorem duma_article15_publication_deadlines : (dumaArticle15PublicationLeadDays, dumaArticle15LateSiteInformationDeadlineDays) = (45, 2) := by decide",
        ]
    if article == "16":
        return [
            "def dumaArticle16RegularVoterListPreparationLeadDays : Nat := 11",
            "def dumaArticle16EarlyVotingVoterListPreparationLeadDays : Nat := 21",
            "def dumaArticle16VoterInformationSubmissionLeadDays : Nat := 30",
            "def dumaArticle16VoterListTransferLeadDays : Nat := 10",
            "def dumaArticle16FinalReviewHourBeforeVotingDay : Nat := 18",
            "def dumaArticle16CurrentVersionApplicable (electionAppointedAfter2026May2 : Bool) : Bool := electionAppointedAfter2026May2",
            "theorem duma_article16_numeric_deadlines : (dumaArticle16RegularVoterListPreparationLeadDays, dumaArticle16EarlyVotingVoterListPreparationLeadDays, dumaArticle16VoterInformationSubmissionLeadDays, dumaArticle16VoterListTransferLeadDays, dumaArticle16FinalReviewHourBeforeVotingDay) = (11, 21, 30, 10, 18) := by decide",
            "theorem duma_article16_130_fz_transition_condition : dumaArticle16CurrentVersionApplicable true = true ∧ dumaArticle16CurrentVersionApplicable false = false := by decide",
        ]
    if article == "18":
        return [
            "def dumaArticle18RegularInspectionLeadDays : Nat := 10",
            "def dumaArticle18EarlyVotingInspectionLeadDays : Nat := 21",
            "def dumaArticle18ReviewDeadlineHours : Nat := 24",
            "def dumaArticle18VotingDayReviewDeadlineHours : Nat := 2",
            "def dumaArticle18ComplaintDecisionDays : Nat := 3",
            "theorem duma_article18_numeric_deadlines : (dumaArticle18RegularInspectionLeadDays, dumaArticle18EarlyVotingInspectionLeadDays, dumaArticle18ReviewDeadlineHours, dumaArticle18VotingDayReviewDeadlineHours, dumaArticle18ComplaintDecisionDays) = (10, 21, 24, 2, 3) := by decide",
        ]
    return []

def render_lean(article: str, data: dict) -> str:
    units = data["articles"][article]
    active = [u for u in units if u["status"] == "active"]
    title = data["article_titles"][article]
    p = f"dumaArticle{article}"
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.Duma", "open RFElectionLaw.LegalNorm", "",
        f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 20-FZ.",
        f"Title: {title}.",
        f"Upstream source commit: {data['source']['upstream_source_commit_sha']}.",
        f"Upstream Git blob SHA-1: {data['source']['upstream_blob_sha1']}.",
        f"Edition reported as of {data['source']['edition_as_of']}; secondary cross-check only.",
        "The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.",
        "Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.",
        "Actor hints and classifications are provisional. External facts and legal applicability are not inferred.",
    ]
    if article == "13":
        lines += [
            "Article 13's complete operative text was cross-checked against ConsultantPlus, edition 2026-05-02:",
            "https://www.consultant.ru/document/cons_doc_LAW_159349/f47e2721ec8e6441716b6b601f0155f4f979d7ac/",
            "This is a permitted secondary reference, not an archived raw official response.",
            "This article excerpt does not advance the act-level source coverage stage.",
        ]
    if article == "13":
        lines[11] = "Article 13's complete operative text is stored in the Norm quotation."
        lines += [
            "Article 13 was cross-checked against ConsultantPlus, edition 2026-05-02:",
            "https://www.consultant.ru/document/cons_doc_LAW_159349/f47e2721ec8e6441716b6b601f0155f4f979d7ac/",
            "This is a permitted secondary reference, not an archived raw official response.",
            "This article excerpt does not advance the act-level source coverage stage.",
        ]
    if article == "16":
        lines.append("Current Article 16 wording is subject to Federal Law No. 130-FZ Article 6(2)'s appointment-date transition.")
    lines += ["-/", ""]
    for unit in active:
        lines += [
            f"def {declaration(article, unit)} : Norm := {{",
            f"  kind := .{unit['rule_kind']},",
            f"  who := {json.dumps(unit['actor'], ensure_ascii=False)},",
            f"  what := {json.dumps(unit['what'], ensure_ascii=False)},",
            f"  quote := {json.dumps(unit['quote'], ensure_ascii=False)}",
            "}",
            "",
        ]
    proofs = render_proofs(article)
    if proofs:
        lines += proofs + [""]
    lines += [
        f"def {p}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {article},",
        "  expectedProvisionIds := [" + ", ".join(json.dumps(u["provision_id"], ensure_ascii=False) for u in units) + "],",
        "  provisions := [",
    ]
    for index, unit in enumerate(units):
        rules = f"[{declaration(article, unit)}]" if unit["status"] == "active" else "[]"
        comma = "," if index < len(units) - 1 else ""
        lines.append(f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .{unit['status']}, rules := {rules} }}{comma}")
    lines += [
        "  ]", "}", "",
        f"theorem {p}Coverage_complete : {p}Coverage.complete = true := by decide", "",
        f"theorem {p}Coverage_valid : {p}Coverage.valid = true := by decide", "",
        "end RFElectionLaw.Duma", "",
    ]
    return "\n".join(lines)

def flatten(value: dict) -> dict:
    return {
        "rule_id": value["rule_id"], "act_id": value["act_id"], "provision_id": value["provision_id"],
        "article": value["article"], "rule_family": value["rule_family"], "rule_kind": value["rule_kind"],
        "status": value["status"], "source_upstream_commit": value["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1": value["source"]["upstream_blob_sha1"], "edition_as_of": value["source"]["edition_as_of"],
        "current_text_cross_check": value["current_text_cross_check"]["status"], "quote": value["quote"],
        "formal_rule": json.dumps(value["formal_rule"], ensure_ascii=False, separators=(",", ":")),
        "lean_module": value["lean"]["module"], "lean_declarations": ";".join(value["lean"]["declarations"]),
    }

def export(root: Path) -> None:
    data = load_metadata(root)
    combined_rules = []
    summaries = {}
    for article in ARTICLES:
        units = data["articles"][article]
        active = [u for u in units if u["status"] == "active"]
        rules = [rule(article, unit, data) for unit in active]
        combined_rules.extend(rules)
        stem = f"duma-article{article}"
        (root / "RFElectionLaw" / "Duma" / f"Article{article}.lean").write_text(render_lean(article, data), encoding="utf-8")
        (root / "results" / f"{stem}-rules.jsonl").write_text(
            "".join(json.dumps(item, ensure_ascii=False, separators=(",", ":")) + "\n" for item in rules),
            encoding="utf-8",
        )
        with (root / "results" / f"{stem}-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
            writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
            writer.writeheader()
            writer.writerows(flatten(item) for item in rules)
        kinds = dict(sorted(Counter(item["rule_kind"] for item in rules).items()))
        summary = {
            "schema_version": 1, "dataset": "rules", "act_id": "fz-20-2014-gd",
            "scope": f"Federal Law No. 20-FZ, Article {article}", "article_title": data["article_titles"][article],
            "structural_provision_count": len(units), "active_provision_count": len(active),
            "rule_count": len(rules), "provisional_rule_count": len(rules),
            "repealed_provision_count": len(units) - len(active), "rule_kind_counts": kinds,
            "source_upstream_commit": data["source"]["upstream_source_commit_sha"],
            "source_git_blob_sha1": data["source"]["upstream_blob_sha1"],
            "edition_as_of": data["source"]["edition_as_of"], "official_raw_response_archived": False,
            "current_text_cross_check": data["current_text_cross_checks"][article],
            "temporal_applicability": data["current_text_cross_checks"][article].get("transitional_applicability"),
            "editorial_notes": [data.get("article_editorial_notes", {}).get(article)] if data.get("article_editorial_notes", {}).get(article) else [],
            "heading_notes": [data.get("article_heading_notes", {}).get(article)] if data.get("article_heading_notes", {}).get(article) else [],
        }
        (root / "results" / f"{stem}-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        summaries[article] = {
            "structural_provision_count": len(units), "active_provision_count": len(active),
            "rule_count": len(rules), "repealed_provision_count": len(units) - len(active),
            "rule_kind_counts": kinds, "current_text_cross_check": data["current_text_cross_checks"][article]["status"],
            "temporal_applicability": data["current_text_cross_checks"][article].get("transitional_applicability"),
        }
    final = {
        "schema_version": 1, "dataset": "rules", "act_id": "fz-20-2014-gd",
        "scope": "Federal Law No. 20-FZ, Articles 11–20", "article_count": len(ARTICLES),
        "structural_provision_count": 66, "active_provision_count": 62,
        "rule_count": 62, "provisional_rule_count": 62, "repealed_provision_count": 4,
        "article_summaries": summaries,
        "source_upstream_commit": data["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1": data["source"]["upstream_blob_sha1"], "edition_as_of": data["source"]["edition_as_of"],
        "official_raw_response_archived": False, "latest_consolidation_context": data["latest_consolidation_context"],
        "coverage_effect": "none; act-level coverage remains text_archived until full-act structure and provenance are completed",
    }
    (root / "results" / "duma-articles11-20-summary.json").write_text(json.dumps(final, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    export(args.root)

if __name__ == "__main__":
    main()
