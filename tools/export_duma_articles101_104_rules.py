#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 101–104."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
META = "data/duma_articles101_104_metadata.json"
SOURCE = "sources/federal/2014-20-FZ/text.md"
ARTICLES = ("101", "102", "103", "104")
EXPECTED = {"101": 1, "102": 4, "103": 30, "104": 3}
KINDS = {"duty", "prohibition", "permission", "power", "right", "procedure", "exception", "responsibility", "effect", "delegation", "other"}
FIELDS = ["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
FAMILY = {"101":"liability_for_duma_election_law_violations","102":"final_and_transitional_election_provisions","103":"repeal_of_previous_election_legislation","104":"commencement_and_temporal_scope"}
ACTORS = {"101":"Федеральный законодатель; лица, нарушившие законодательство Российской Федерации о выборах депутатов Государственной Думы","102":"Высшее должностное лицо субъекта Российской Федерации; иные должностные лица по его поручению; Центральная избирательная комиссия Российской Федерации; Государственная Дума","103":"Российская Федерация; федеральный законодатель; органы и лица, применяющие законодательство Российской Федерации","104":"Российская Федерация; Президент Российской Федерации; Государственная Дума; избирательные комиссии"}
PROOFS = {
 "102": [
 "def dumaArticle102SchemeSubmissionDeadlineYear : Nat := 2015",
 "def dumaArticle102SchemeSubmissionDeadlineMonth : Nat := 9",
 "def dumaArticle102SchemeSubmissionDeadlineDay : Nat := 5",
 "def dumaArticle102SchemePublicationDeadlineYear : Nat := 2015",
 "def dumaArticle102SchemePublicationDeadlineMonth : Nat := 12",
 "def dumaArticle102SchemePublicationDeadlineDay : Nat := 5",
 "def dumaArticle102FallbackApprovalPeriodMonths : Nat := 1",
 "def dumaArticle102DissolutionFallbackPeriodDays : Nat := 10",
 "def dumaArticle102SeventhConvocationElectionYear : Nat := 2016",
 "def dumaArticle102FirstSessionMaximumDelayDays : Nat := 30",
 "theorem duma_article102_transitional_values : (dumaArticle102SchemeSubmissionDeadlineYear, dumaArticle102SchemeSubmissionDeadlineMonth, dumaArticle102SchemeSubmissionDeadlineDay, dumaArticle102SchemePublicationDeadlineYear, dumaArticle102SchemePublicationDeadlineMonth, dumaArticle102SchemePublicationDeadlineDay, dumaArticle102FallbackApprovalPeriodMonths, dumaArticle102DissolutionFallbackPeriodDays, dumaArticle102SeventhConvocationElectionYear, dumaArticle102FirstSessionMaximumDelayDays) = (2015, 9, 5, 2015, 12, 5, 1, 10, 2016, 30) := by rfl"
 ]
}
HEADER = re.compile(r"^Статья\s+(101|102|103|104)\.\s*([^\r\n]*)", re.MULTILINE)
PART = re.compile(r"^(\d+)\.[ \t]+", re.MULTILINE)
ITEM = re.compile(r"^[ \t]*(\d+)\)[ \t]+", re.MULTILINE)

def strip_markup(value: str) -> str:
 value = value.replace("<sup>", ".").replace("</sup>", "")
 value = re.sub(r"<[^>]*>", " ", value)
 return " ".join(html.unescape(value).replace(chr(160), " ").split())

def git_blob_sha1(payload: bytes) -> str:
 return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii") + payload).hexdigest()

def make_unit(article: str, provision_id: str, part: str | None, node_type: str, kind: str, raw: str) -> dict:
 what = strip_markup(raw)
 return {"provision_id": provision_id, "part": part, "node_type": node_type, "status": "active",
         "rule_kind": kind, "actor": ACTORS[article], "what": what, "quote": what, "technical_id": False}

def extract_articles(text: str) -> dict:
 matches = list(HEADER.finditer(text))
 found = {}
 for i, match in enumerate(matches):
  article = match.group(1)
  end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
  raw = text[match.start():end]
  body = raw[raw.find("\n") + 1:].strip()
  title = match.group(2).strip()
  units = []
  if article == "101":
   body = re.split(r"\n\s*Глава\s+\d+\.", body)[0].strip()
   units.append(make_unit(article, "article-101/body", None, "article_body", "responsibility", body))
  elif article in ("102", "104"):
   if article == "104":
    body = re.split(r"\n\s*Президент Российской Федерации", body)[0].strip()
   parts = list(PART.finditer(body))
   expected = 4 if article == "102" else 3
   if len(parts) != expected:
    raise ValueError(f"Article {article}: expected {expected} parts, got {len(parts)}")
   for j, part_match in enumerate(parts):
    number = part_match.group(1)
    part_text = body[part_match.start():parts[j + 1].start() if j + 1 < len(parts) else len(body)].strip()
    kind = ({"1": "delegation", "2": "procedure", "3": "effect", "4": "effect"} if article == "102"
            else {"1": "procedure", "2": "effect", "3": "effect"})[number]
    units.append(make_unit(article, f"article-{article}/paragraph-{number}", number, "paragraph", kind, part_text))
  else:
   items = list(ITEM.finditer(body))
   if len(items) != 29:
    raise ValueError(f"Article 103: expected 29 repeal-list items, got {len(items)}")
   units.append(make_unit(article, "article-103/chapeau", None, "chapeau", "effect", body[:items[0].start()]))
   for j, item_match in enumerate(items):
    number = item_match.group(1)
    item_text = body[item_match.start():items[j + 1].start() if j + 1 < len(items) else len(body)].strip()
    units.append(make_unit(article, f"article-103/item-{number}", number, "list_item", "effect", item_text))
  found[article] = {"title": title, "units": units}
 if set(found) != set(ARTICLES):
  raise ValueError(f"Article extraction failed: {sorted(found)}")
 return found

def declaration(article: str, unit: dict) -> str:
 suffix = "Body" if unit["part"] is None else "P" + unit["part"].replace(".", "_").replace("-", "_")
 return "dumaArticle" + article + "Norm" + suffix

def render_lean(article: str, data: dict) -> str:
 units, title = data["articles"][article], data["article_titles"][article]
 lines = ["import RFElectionLaw.LegalNorm", "", "namespace RFElectionLaw.Duma", "open RFElectionLaw.LegalNorm", "",
  f"/-! Provisional text-based formalization of Article {article} of Federal Law No. 20-FZ.",
  f"Title: {title}.", f"Upstream source commit: {data['source']['upstream_source_commit_sha']}.",
  f"Upstream Git blob SHA-1: {data['source']['upstream_blob_sha1']}.",
  f"Edition reported as of {data['source']['edition_as_of']}; secondary cross-check only.",
  "The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.",
  "Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.",
  "Actor hints and classifications are provisional. External facts and legal applicability are not inferred.",
  "Nested lists within paragraphs remain part of their parent provision."]
 special = {"101": "This article has no numbered parts and is represented by one article-body node.",
  "102": "Parts 2–4 are retained as historical/transitional text; numeric constants are literal values and do not compute current deadlines.",
  "103": "The introductory chapeau and each of the 29 repeal-list items are represented separately; the list items are not numbered paragraphs.",
  "104": "The three commencement and temporal-scope provisions are kept separate; the enactment signature is not modeled as a Norm."}
 lines += [special[article], "-/", ""]
 for unit in units:
  lines += [f"def {declaration(article, unit)} : Norm := " + "{", f"  kind := .{unit['rule_kind']},",
   "  who := " + json.dumps(unit["actor"], ensure_ascii=False) + ",",
   "  what := " + json.dumps(unit["what"], ensure_ascii=False) + ",",
   "  quote := " + json.dumps(unit["quote"], ensure_ascii=False), "}", ""]
 lines += PROOFS.get(article, [])
 if PROOFS.get(article):
  lines.append("")
 lines += [f"def dumaArticle{article}Coverage : ArticleCoverage := " + "{", f"  articleNumber := {int(article)},",
  "  expectedProvisionIds := [" + ", ".join(json.dumps(u["provision_id"], ensure_ascii=False) for u in units) + "],",
  "  provisions := ["]
 for i, unit in enumerate(units):
  lines.append(f"    {{ id := {json.dumps(unit['provision_id'], ensure_ascii=False)}, status := .active, rules := [{declaration(article, unit)}] }}{',' if i < len(units)-1 else ''}")
 lines += ["  ]", "}", "", f"theorem dumaArticle{article}Coverage_complete : dumaArticle{article}Coverage.complete = true := by decide", "",
  f"theorem dumaArticle{article}Coverage_valid : dumaArticle{article}Coverage.valid = true := by decide", "",
  "end RFElectionLaw.Duma", ""]
 return "\n".join(lines)

def make_rule(article: str, unit: dict, data: dict) -> dict:
 part = "body" if unit["part"] is None else unit["part"].replace(".", "_").replace("-", "_")
 return {"schema_version": 1, "rule_id": f"duma-2014-art{article}-{part}", "act_id": "fz-20-2014-gd",
  "article": int(article), "provision_id": unit["provision_id"], "rule_family": FAMILY[article],
  "rule_kind": unit["rule_kind"], "status": "provisional_formalization", "source": data["source"],
  "current_text_cross_check": data["current_text_cross_checks"][article], "quote": unit["quote"],
  "formal_rule": {"actor": unit["actor"], "rule": unit["what"], "conditions": [], "exceptions": [], "deadline": ""},
  "lean": {"module": f"RFElectionLaw.Duma.Article{article}", "declarations": [declaration(article, unit)]},
  "limitations": data["limits"]}

def flatten_rule(value: dict) -> dict:
 return {"rule_id": value["rule_id"], "act_id": value["act_id"], "provision_id": value["provision_id"],
  "article": value["article"], "rule_family": value["rule_family"], "rule_kind": value["rule_kind"],
  "status": value["status"], "source_upstream_commit": value["source"]["upstream_source_commit_sha"],
  "source_git_blob_sha1": value["source"]["upstream_blob_sha1"], "edition_as_of": value["source"]["edition_as_of"],
  "current_text_cross_check": value["current_text_cross_check"]["status"], "quote": value["quote"],
  "formal_rule": json.dumps(value["formal_rule"], ensure_ascii=False, separators=(",", ":")),
  "lean_module": value["lean"]["module"], "lean_declarations": ";".join(value["lean"]["declarations"])}

def load_metadata(root: Path) -> dict:
 data = json.loads((root / META).read_text(encoding="utf-8"))
 if (data.get("schema_version"), data.get("act_id"), data.get("batch")) != (1, "fz-20-2014-gd", "articles-101-104"):
  raise ValueError("metadata version mismatch")
 payload = (root / SOURCE).read_bytes()
 source = data["source"]
 if source.get("source_path") != SOURCE or git_blob_sha1(payload) != source.get("upstream_blob_sha1"):
  raise ValueError("source differs from pinned upstream Git blob")
 parsed = extract_articles(payload.decode("utf-8"))
 total = active_total = repealed_total = 0
 for article in ARTICLES:
  actual, supplied = parsed[article], data["articles"].get(article, [])
  if len(supplied) != EXPECTED[article] or len(actual["units"]) != EXPECTED[article]:
   raise ValueError(f"Article {article}: inventory mismatch")
  if data["article_titles"].get(article) != actual["title"]:
   raise ValueError(f"Article {article}: title mismatch")
  for given, found in zip(supplied, actual["units"], strict=True):
   for field in ("provision_id", "part", "status", "node_type", "what", "quote", "technical_id", "rule_kind", "actor"):
    if given.get(field) != found[field]:
     raise ValueError(f"{given.get('provision_id')}: {field} differs from source/parser")
   if given["rule_kind"] not in KINDS or given["status"] not in ("active", "repealed"):
    raise ValueError(f"{given['provision_id']}: invalid classification/status")
   total += 1
   active_total += given["status"] == "active"
   repealed_total += given["status"] == "repealed"
  check = data["current_text_cross_checks"][article]
  if (check.get("provider"), check.get("status"), check.get("edition_date_reported")) != ("ConsultantPlus", "secondary_reference_pointer_only", "2026-05-02"):
   raise ValueError(f"Article {article}: secondary reference metadata mismatch")
 if (total, active_total, repealed_total) != (38, 38, 0):
  raise ValueError(f"inventory totals differ: {(total, active_total, repealed_total)}")
 if len(data["articles"]["103"]) != 30 or data["articles"]["103"][0]["provision_id"] != "article-103/chapeau":
  raise ValueError("Article 103 chapeau/list structure mismatch")
 if data["articles"]["103"][-1]["provision_id"] != "article-103/item-29":
  raise ValueError("Article 103 final item mismatch")
 if source.get("official_raw_response_archived") is not False:
  raise ValueError("must not claim an official raw response was archived")
 return data

def export(root: Path) -> None:
 data = load_metadata(root)
 rules, per_article = [], {}
 for article in ARTICLES:
  units = data["articles"][article]
  rules.extend(make_rule(article, unit, data) for unit in units if unit["status"] == "active")
  (root / "RFElectionLaw" / "Duma" / f"Article{article}.lean").write_text(render_lean(article, data), encoding="utf-8")
  per_article[article] = {"structural_provision_count": len(units), "active_provision_count": len(units),
   "rule_count": len(units), "repealed_provision_count": 0,
   "rule_kind_counts": dict(sorted(Counter(u["rule_kind"] for u in units).items()))}
 (root / "results/duma-articles101-104-rules.jsonl").write_text(
  "".join(json.dumps(rule, ensure_ascii=False, separators=(",", ":")) + "\n" for rule in rules), encoding="utf-8")
 with (root / "results/duma-articles101-104-rules.csv").open("w", encoding="utf-8-sig", newline="") as stream:
  writer = csv.DictWriter(stream, fieldnames=FIELDS, lineterminator="\r\n")
  writer.writeheader()
  writer.writerows(flatten_rule(rule) for rule in rules)
 summary = {"schema_version": 1, "dataset": "rules", "act_id": "fz-20-2014-gd",
  "scope": "Federal Law No. 20-FZ, Articles 101–104", "article_count": 4,
  "structural_provision_count": 38, "active_provision_count": 38, "rule_count": 38,
  "provisional_rule_count": 38, "repealed_provision_count": 0, "articles": per_article,
  "source": data["source"], "current_text_cross_checks": data["current_text_cross_checks"],
  "latest_consolidation_context": data["latest_consolidation_context"],
  "interpretive_notes": data["interpretive_notes"], "limits": data["limits"],
  "official_raw_response_archived": False,
  "coverage_effect": "none; act-level coverage remains text_archived because the pinned mirror is not a byte-for-byte authenticated official portal response"}
 (root / "results/duma-articles101-104-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

def main() -> None:
 parser = argparse.ArgumentParser(description=__doc__)
 parser.add_argument("--root", type=Path, default=ROOT)
 export(parser.parse_args().root)

if __name__ == "__main__":
 main()
