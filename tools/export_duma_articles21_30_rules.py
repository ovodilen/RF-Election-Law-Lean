#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 21–30."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles21_30_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = tuple(str(i) for i in range(21, 31))
EXPECTED = {"21": 8, "22": 5, "23": 5, "24": 1, "25": 5, "26": 2, "27": 32, "28": 21, "29": 2, "30": 2}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id", "act_id", "provision_id", "article", "rule_family", "rule_kind", "status", "source_upstream_commit", "source_git_blob_sha1", "edition_as_of", "current_text_cross_check", "quote", "formal_rule", "lean_module", "lean_declarations"]
HEADER = re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]+)", re.MULTILINE)
PART = re.compile(r"^(\d+)(?:<sup>(\d+)</sup>)?\.\s+", re.MULTILINE)
ITEM = re.compile(r"^(\d+)\)\s+", re.MULTILINE)
FAMILY = {
 "21":"district_commission_formation","22":"territorial_commission_formation",
 "23":"precinct_commission_formation","24":"advisory_vote_commission_members",
 "25":"commission_organization_and_assistance","26":"commission_member_status",
 "27":"central_election_commission_powers","28":"regional_election_commission_powers",
 "29":"district_election_commission_powers","30":"territorial_election_commission_powers",
}
LIMITS = ["Provisional text-based formalization; not a legal opinion.","The archived text is a pinned upstream Git copy, not a byte-for-byte raw official portal response. Its Git blob hash proves identity with that upstream commit, not independent portal authenticity.","The current edition is reported as 02.05.2026 and cross-checked against ConsultantPlus as a secondary source.","Federal Law No. 130-FZ of 02.05.2026 does not list Articles 21–30 of Federal Law No. 20-FZ among the provisions subject to its Article 6(2) appointment-date transition.","Federal Law No. 546-FZ of 29.12.2025 amended subparagraph 57 of Article 2 of Federal Law No. 67-FZ, not the text of Articles 21–30 of Federal Law No. 20-FZ.","Actor hints and classifications are provisional annotations; a rule record is not a finding of a legal violation.","Articles 27 and 28 have an unnumbered chapeau and a directly numbered list of powers; those list items are represented as separate provision records. Nested lists inside numbered paragraphs of other articles remain embedded in their parent provision.","Article 30 paragraph 1 item 8 is repealed as a nested item. It is recorded separately in metadata but remains embedded in the exact full text of paragraph 1, consistent with the top-level paragraph inventory used by this dataset."]
def strip_markup(value: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", value)).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
    return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def extract_articles(text: str) -> dict:
    matches = list(HEADER.finditer(text))
    found = {}
    for index, match in enumerate(matches):
        article = match.group(1)
        if article not in ARTICLES or match.group(2):
            continue
        raw = text[match.start():matches[index + 1].start() if index + 1 < len(matches) else len(text)]
        body = raw[raw.find("\n") + 1:]
        body = "\n".join(line for line in body.splitlines() if not re.match(r"^Глава\s+\d+\.", line)).strip()
        head_note = re.match(r"^\((Наименование[^\n]*?)\)\s*", body)
        if head_note:
            heading_note = f"({head_note.group(1)})"
            body = body[head_note.end():].strip()
        else:
            heading_note = ""
        revision_note = re.match(r"^\((?:в ред\.|В редакции)[^\n]*\)\s*", body)
        if revision_note:
            heading_note = revision_note.group(0).strip()
            body = body[revision_note.end():].strip()
        editorial_note = ""
        note = re.search(r"\n+\((Особенности применения статьи\s+[^)]*)\)\s*$", body, re.IGNORECASE)
        if note:
            editorial_note = f"({note.group(1)})"
            body = body[:note.start()].strip()
        units = []
        if article in ("27", "28"):
            items = list(ITEM.finditer(body))
            if not items:
                raise ValueError(f"Article {article}: powers list missing")
            chapeau = body[:items[0].start()].strip()
            if not chapeau:
                raise ValueError(f"Article {article}: chapeau missing")
            units.append({
                "provision_id": f"article-{article}/chapeau", "part": "chapeau", "node_type": "chapeau",
                "status": "active", "rule_kind": "procedure", "actor": "",
                "what": chapeau, "quote": strip_markup(chapeau)[:125], "technical_id": True,
            })
            for item_index, item in enumerate(items):
                number = item.group(1)
                value = body[item.start():items[item_index + 1].start() if item_index + 1 < len(items) else len(body)].strip()
                status = "repealed" if re.search(r"\(\s*Пункт (?:утратил силу|признан утратившим силу)", value, re.IGNORECASE) else "active"
                units.append({
                    "provision_id": f"article-{article}/item-{number}", "part": f"item-{number}", "node_type": "item",
                    "status": status, "rule_kind": "power", "actor": "",
                    "what": value, "quote": strip_markup(value)[:125], "technical_id": False,
                })
        else:
            parts = list(PART.finditer(body))
            if not parts:
                units.append({
                    "provision_id": f"article-{article}/body", "part": "body", "node_type": "body",
                    "status": "active", "rule_kind": "procedure", "actor": "",
                    "what": body, "quote": strip_markup(body)[:125], "technical_id": True,
                })
            else:
                for part_index, part_match in enumerate(parts):
                    number = part_match.group(1) + (f".{part_match.group(2)}" if part_match.group(2) else "")
                    value = body[part_match.start():parts[part_index + 1].start() if part_index + 1 < len(parts) else len(body)].strip()
                    status = "repealed" if re.search(r"\(\s*Часть (?:утратила силу|признана утратившей силу)", value, re.IGNORECASE) else "active"
                    units.append({
                        "provision_id": f"article-{article}/paragraph-{number}", "part": number, "node_type": "paragraph",
                        "status": status, "rule_kind": "procedure", "actor": "",
                        "what": value, "quote": strip_markup(value)[:125], "technical_id": bool(part_match.group(2)),
                    })
        found[article] = {"title": match.group(3).strip(), "units": units, "heading_note": heading_note, "editorial_note": editorial_note}
    if set(found) != set(ARTICLES):
        raise ValueError(f"Articles 21–30 not all found: {sorted(found)}")
    return found

def declaration(article: str, unit: dict) -> str:
    part = unit["part"]
    if part == "body":
        suffix = "Body"
    elif part == "chapeau":
        suffix = "Chapeau"
    elif part.startswith("item-"):
        suffix = "Item" + part[5:]
    else:
        suffix = "P" + part.replace(".", "_")
    return "dumaArticle" + article + "Norm" + suffix

def render_proofs(article: str) -> list[str]:
    if article == "21":
        return [
            "def dumaArticle21CommissionFormationLeadDays : Nat := 80",
            "def dumaArticle21CommissionMemberMinimum : Nat := 8",
            "def dumaArticle21CommissionMemberMaximum : Nat := 14",
            "def dumaArticle21CandidateProposalPublicationLeadDays : Nat := 25",
            "def dumaArticle21CandidateProposalPeriodDays : Nat := 10",
            "def dumaArticle21EarlyElectionDecisionPublicationDays : Nat := 5",
            "def dumaArticle21EarlyElectionCandidateProposalPublicationDays : Nat := 6",
            "theorem duma_article21_numeric_requirements : (dumaArticle21CommissionFormationLeadDays, dumaArticle21CommissionMemberMinimum, dumaArticle21CommissionMemberMaximum, dumaArticle21CandidateProposalPublicationLeadDays, dumaArticle21CandidateProposalPeriodDays, dumaArticle21EarlyElectionDecisionPublicationDays, dumaArticle21EarlyElectionCandidateProposalPublicationDays) = (80, 8, 14, 25, 10, 5, 6) := by decide",
        ]
    if article == "22":
        return [
            "def dumaArticle22CommissionFormationDeadlineDays : Nat := 35",
            "def dumaArticle22CandidateProposalNoticeDeadlineDays : Nat := 3",
            "def dumaArticle22CandidateProposalPeriodDays : Nat := 30",
            "def dumaArticle22ForeignTerritoryCommissionMemberMinimum : Nat := 5",
            "def dumaArticle22ForeignTerritoryCommissionMemberMaximum : Nat := 10",
            "theorem duma_article22_numeric_requirements : (dumaArticle22CommissionFormationDeadlineDays, dumaArticle22CandidateProposalNoticeDeadlineDays, dumaArticle22CandidateProposalPeriodDays, dumaArticle22ForeignTerritoryCommissionMemberMinimum, dumaArticle22ForeignTerritoryCommissionMemberMaximum) = (35, 3, 30, 5, 10) := by decide",
        ]
    if article == "23":
        return [
            "def dumaArticle23CommissionFormationDeadlineDays : Nat := 45",
            "def dumaArticle23CandidateProposalPeriodDays : Nat := 30",
            "def dumaArticle23PollingStationCommissionFormationLeadDays : Nat := 15",
            "def dumaArticle23OverseasCommissionFormationLeadDays : Nat := 23",
            "def dumaArticle23ExceptionalOverseasCommissionFormationLeadDays : Nat := 3",
            "theorem duma_article23_numeric_requirements : (dumaArticle23CommissionFormationDeadlineDays, dumaArticle23CandidateProposalPeriodDays, dumaArticle23PollingStationCommissionFormationLeadDays, dumaArticle23OverseasCommissionFormationLeadDays, dumaArticle23ExceptionalOverseasCommissionFormationLeadDays) = (45, 30, 15, 23, 3) := by decide",
        ]
    if article == "25":
        return [
            "def dumaArticle25BroadcastInformationDeadlineDays : Nat := 5",
            "def dumaArticle25CommissionInformationResponseDeadlineDays : Nat := 5",
            "def dumaArticle25LawEnforcementResponseDeadlineDays : Nat := 5",
            "def dumaArticle25SupplementaryVerificationDeadlineDays : Nat := 10",
            "theorem duma_article25_numeric_deadlines : (dumaArticle25BroadcastInformationDeadlineDays, dumaArticle25CommissionInformationResponseDeadlineDays, dumaArticle25LawEnforcementResponseDeadlineDays, dumaArticle25SupplementaryVerificationDeadlineDays) = (5, 5, 5, 10) := by decide",
        ]
    if article == "27":
        return [
            "def dumaArticle27EnumeratedPowers : Nat := 31",
            "def dumaArticle27ActiveEnumeratedPowers : Nat := 30",
            "theorem duma_article27_power_inventory : dumaArticle27EnumeratedPowers = 31 ∧ dumaArticle27ActiveEnumeratedPowers = 30 := by decide",
        ]
    if article == "28":
        return [
            "def dumaArticle28EnumeratedPowers : Nat := 20",
            "theorem duma_article28_power_inventory : dumaArticle28EnumeratedPowers = 20 := by decide",
        ]
    if article == "29":
        return [
            "def dumaArticle29OrdinaryCommissionTermMonths : Nat := 2",
            "theorem duma_article29_commission_term_is_two_months : dumaArticle29OrdinaryCommissionTermMonths = 2 := by decide",
        ]
    return []

def render_lean(article: str, data: dict) -> str:
    units = data["articles"][article]
    active = [unit for unit in units if unit["status"] == "active"]
    lines = [
        "import RFElectionLaw.LegalNorm", "",
        "namespace RFElectionLaw.Duma", "open RFElectionLaw.LegalNorm", "",
        f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 20-FZ.",
        f"Title: {data['article_titles'][article]}.",
        f"Upstream source commit: {data['source']['upstream_source_commit_sha']}.",
        f"Upstream Git blob SHA-1: {data['source']['upstream_blob_sha1']}.",
        f"Edition reported as of {data['source']['edition_as_of']}; secondary cross-check only.",
        "The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.",
        "Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.",
        "Actor hints and classifications are provisional. External facts and legal applicability are not inferred.",
    ]
    if article in ("27", "28"):
        lines.append("The unnumbered chapeau and each numbered powers-list item are represented separately.")
    lines += ["-/", ""]
    for unit in active:
        lines += [
            f"def {declaration(article, unit)} : Norm := {{",
            "  kind := ." + unit["rule_kind"] + ",",
            "  who := " + json.dumps(unit["actor"], ensure_ascii=False) + ",",
            "  what := " + json.dumps(unit["what"], ensure_ascii=False) + ",",
            "  quote := " + json.dumps(unit["quote"], ensure_ascii=False),
            "}",
            "",
        ]
    proof_lines = render_proofs(article)
    if proof_lines:
        lines += proof_lines + [""]
    lines += [
        f"def dumaArticle{article}Coverage : ArticleCoverage := {{",
        f"  articleNumber := {article},",
        "  expectedProvisionIds := [" + ", ".join(json.dumps(unit["provision_id"], ensure_ascii=False) for unit in units) + "],",
        "  provisions := [",
    ]
    for index, unit in enumerate(units):
        rules = f"[{declaration(article, unit)}]" if unit["status"] == "active" else "[]"
        comma = "," if index < len(units) - 1 else ""
        lines.append(
            f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .{unit['status']}, rules := {rules} }}{comma}"
        )
    lines += [
        "  ]", "}", "",
        f"theorem dumaArticle{article}Coverage_complete : dumaArticle{article}Coverage.complete = true := by decide", "",
        f"theorem dumaArticle{article}Coverage_valid : dumaArticle{article}Coverage.valid = true := by decide", "",
        "end RFElectionLaw.Duma", "",
    ]
    return "\n".join(lines)

def rule(article: str, unit: dict, data: dict) -> dict:
    name = declaration(article, unit)
    return {
        "schema_version": 1,
        "rule_id": f"duma-2014-art{article}-{unit['part'].replace('.', '_').replace('item-', 'item_')}",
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

def load_metadata(root: Path) -> dict:
    data = json.loads((root / META).read_text(encoding="utf-8"))
    if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-20-2014-gd", "articles-21-30"):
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
        if data.get("article_editorial_notes", {}).get(article, "") != actual["editorial_note"]:
            raise ValueError(f"Article {article}: editorial note mismatch")
        for supplied_unit, actual_unit in zip(supplied, actual["units"], strict=True):
            for field in ("provision_id", "part", "status", "node_type", "what", "quote", "technical_id"):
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
    if (total, active_total, repealed_total) != (83, 82, 1):
        raise ValueError(f"inventory totals differ: {(total, active_total, repealed_total)}")
    if "article-27/item-7" not in {u["provision_id"] for u in data["articles"]["27"] if u["status"] == "repealed"}:
        raise ValueError("Article 27 repealed item 7 missing")
    nested = data["nested_provision_notes"]["30"][0]
    parent = next(u for u in data["articles"]["30"] if u["provision_id"] == nested["parent_provision_id"])
    if nested["status"] != "repealed_nested_item" or nested["text"] not in parent["what"]:
        raise ValueError("Article 30 nested repealed item note mismatch")
    if data["latest_consolidation_context"]["federal_law_130_fz"]["affects_this_batch"]:
        raise ValueError("130-FZ should not alter Articles 21–30")
    if data["latest_consolidation_context"]["federal_law_546_fz_2025"]["affects_text_of_this_batch"]:
        raise ValueError("2025 law 546-FZ should not alter text of Articles 21–30")
    if source.get("official_raw_response_archived") is not False:
        raise ValueError("must not claim raw official response was archived")
    return data

def export(root: Path) -> None:
    data = load_metadata(root)
    summaries = {}
    for article in ARTICLES:
        units = data["articles"][article]
        active = [unit for unit in units if unit["status"] == "active"]
        rules = [rule(article, unit, data) for unit in active]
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
            "source_git_blob_sha1": data["source"]["upstream_blob_sha1"], "edition_as_of": data["source"]["edition_as_of"],
            "official_raw_response_archived": False, "current_text_cross_check": data["current_text_cross_checks"][article],
            "editorial_notes": [data.get("article_editorial_notes", {}).get(article)] if data.get("article_editorial_notes", {}).get(article) else [],
            "article_revision_note": data.get("article_revision_notes", {}).get(article),
            "nested_repealed_items": data.get("nested_provision_notes", {}).get(article, []),
        }
        (root / "results" / f"{stem}-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        summaries[article] = {
            "structural_provision_count": len(units),
            "active_provision_count": len(active),
            "rule_count": len(rules),
            "repealed_provision_count": len(units) - len(active),
            "rule_kind_counts": kinds,
            "current_text_cross_check": data["current_text_cross_checks"][article]["status"],
        }
    final = {
        "schema_version": 1, "dataset": "rules", "act_id": "fz-20-2014-gd",
        "scope": "Federal Law No. 20-FZ, Articles 21–30", "article_count": len(ARTICLES),
        "structural_provision_count": 83, "active_provision_count": 82,
        "rule_count": 82, "provisional_rule_count": 82, "repealed_provision_count": 1,
        "article_summaries": summaries,
        "source_upstream_commit": data["source"]["upstream_source_commit_sha"],
        "source_git_blob_sha1": data["source"]["upstream_blob_sha1"], "edition_as_of": data["source"]["edition_as_of"],
        "official_raw_response_archived": False, "latest_consolidation_context": data["latest_consolidation_context"],
        "coverage_effect": "none; act-level coverage remains text_archived until full-act structure and provenance are completed",
    }
    (root / "results" / "duma-articles21-30-summary.json").write_text(json.dumps(final, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    export(args.root)

if __name__ == "__main__":
    main()
