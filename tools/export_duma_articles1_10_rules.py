#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Duma Election Law Articles 1–10."""
from __future__ import annotations
import argparse, csv, hashlib, html, json, re
from collections import Counter
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
META="data/duma_articles1_10_metadata.json"
SOURCE="sources/federal/2014-20-FZ/text.md"
ARTICLES=tuple(str(i) for i in range(1,11))
EXPECTED={"1":1,"2":2,"3":4,"4":20,"5":8,"6":4,"7":4,"8":2,"9":4,"10":2}
FAMILY={"1":"general_electoral_principles","2":"normative_sources_and_terminology","3":"mixed_electoral_system","4":"active_and_passive_suffrage","5":"election_calling_and_calendar","6":"candidate_nomination","7":"election_commission_authority","8":"transparency_and_publication","9":"campaign_agitation","10":"election_campaign_financing"}
KINDS={"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}
FIELDS=["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_upstream_commit","source_git_blob_sha1","edition_as_of","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
LIMITS=["Provisional text-based formalization; not a legal opinion.","The archived text is a pinned upstream Git copy, not a byte-for-byte raw official portal response. Its Git blob hash proves identity with that upstream commit, not independent portal authenticity.","The current edition is reported as 02.05.2026 and cross-checked against ConsultantPlus as a secondary source.","The 2026 amendment 130-FZ changes other enumerated articles of this Act; its Article 6(2) appointment-date rule does not apply to Articles 1–10.","Eligibility conditions involving citizenship, residence, court convictions, organizational involvement and administrative status are external facts. Lean proves only declared numeric predicates and structural completeness.","The calendar rule for the third Sunday, election appointment and applicable legal regime require external dates and are not computed by these Lean declarations.","Classification and actor hints are provisional annotations; a rule record is not a finding of a legal violation."]
HEADER=re.compile(r"^Статья\s+(\d+)(?:<sup>(\d+)</sup>)?\.\s+([^\n]+)",re.MULTILINE)
PART=re.compile(r"^(\d+)(?:<sup>(\d+)</sup>)?\.\s+",re.MULTILINE)
def strip_markup(s):
 return " ".join(html.unescape(re.sub(r"<[^>]*>"," ",s)).replace(chr(160)," ").split())
def git_blob_sha1(payload):
 return hashlib.sha1(f"blob {len(payload)}\0".encode("ascii")+payload).hexdigest()
def extract_articles(text):
 matches=list(HEADER.finditer(text)); found={}
 for i,m in enumerate(matches):
  article=m.group(1)
  if article not in ARTICLES or m.group(2): continue
  raw=text[m.start():matches[i+1].start() if i+1<len(matches) else len(text)]
  body=raw[raw.find("\n")+1:].strip()
  note=re.search(r"\n+\(Особенности применения статьи\s+[^)]*\)\s*$",body)
  editorial=note.group(0).strip() if note else ""
  if note: body=body[:note.start()].strip()
  marks=list(PART.finditer(body)); units=[]
  if not marks:
   units.append({"provision_id":f"article-{article}/body","part":"body","what":body,"quote":strip_markup(body)[:125],"technical_id":True})
  else:
   for j,mark in enumerate(marks):
    part=mark.group(1)+(f".{mark.group(2)}" if mark.group(2) else "")
    value=body[mark.start():marks[j+1].start() if j+1<len(marks) else len(body)].strip()
    units.append({"provision_id":f"article-{article}/paragraph-{part}","part":part,"what":value,"quote":strip_markup(value)[:125],"technical_id":bool(mark.group(2))})
  found[article]={"title":m.group(3).strip(),"units":units,"editorial_note":editorial}
 if set(found)!=set(ARTICLES): raise ValueError(f"Articles 1–10 not all found: {sorted(found)}")
 return found
def load_metadata(root):
 d=json.loads((root/META).read_text(encoding="utf-8"))
 if (d.get("schema_version"),d.get("act_id"),d.get("batch"))!=(1,"fz-20-2014-gd","chapter-1-articles-1-10"): raise ValueError("metadata version mismatch")
 payload=(root/SOURCE).read_bytes(); s=d["source"]
 if s["source_path"]!=SOURCE or git_blob_sha1(payload)!=s["upstream_blob_sha1"]: raise ValueError("source differs from pinned upstream Git blob")
 parsed=extract_articles(payload.decode("utf-8"))
 corpus="".join(strip_markup(payload.decode("utf-8")).split())
 total=0
 for a in ARTICLES:
  units=d["articles"].get(a,[]); got=parsed[a]
  if len(units)!=EXPECTED[a] or len(got["units"])!=EXPECTED[a]: raise ValueError(f"Article {a}: inventory mismatch")
  if d["article_titles"][a]!=got["title"]: raise ValueError(f"Article {a}: title mismatch")
  if d.get("article_editorial_notes",{}).get(a,"")!=got["editorial_note"]: raise ValueError(f"Article {a}: editorial note mismatch")
  for supplied,actual in zip(units,got["units"],strict=True):
   for f in ("provision_id","part","what","quote","technical_id"):
    if supplied.get(f)!=actual.get(f): raise ValueError(f"{supplied.get('provision_id')}: {f} differs from source")
   if supplied.get("status")!="active" or supplied.get("rule_kind") not in KINDS: raise ValueError(f"{supplied.get('provision_id')}: invalid status/kind")
   if not supplied.get("actor","").strip() or not supplied.get("what","").strip(): raise ValueError(f"{supplied['provision_id']}: actor/text missing")
   if "".join(strip_markup(supplied["quote"]).split()) not in corpus: raise ValueError(f"{supplied['provision_id']}: quote absent from source")
  x=d["current_text_cross_checks"][a]
  if (x.get("provider"),x.get("status"),x.get("edition_date_reported"))!=("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"): raise ValueError(f"Article {a}: secondary cross-check mismatch")
  total+=len(units)
 if total!=51: raise ValueError(f"expected 51 provisions, got {total}")
 if s.get("official_raw_response_archived") is not False: raise ValueError("must not claim raw official response was archived")
 return d
def decl(a,u):
 suffix=u["provision_id"].split("/")[-1].replace("paragraph-","")
 return f"dumaArticle{a}Norm"+("Body" if suffix=="body" else "P"+re.sub(r"[^A-Za-z0-9_]","_",suffix))
def rule(a,u,d):
 suffix=u["provision_id"].split("/")[-1].replace("paragraph-","")
 return {"schema_version":1,"rule_id":f"duma-2014-art{a}-{suffix.replace('.','_')}","act_id":"fz-20-2014-gd","article":int(a),"provision_id":u["provision_id"],"rule_family":FAMILY[a],"rule_kind":u["rule_kind"],"status":"provisional_formalization","source":d["source"],"current_text_cross_check":d["current_text_cross_checks"][a],"quote":u["quote"],"formal_rule":{"actor":u["actor"],"rule":u["what"],"conditions":[],"exceptions":[],"deadline":""},"lean":{"module":f"RFElectionLaw.Duma.Article{a}","declarations":[decl(a,u)]},"limitations":LIMITS}
def render(a,d):
 units=d["articles"][a]; p=f"dumaArticle{a}"
 out=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw.Duma","open RFElectionLaw.LegalNorm","",f"/-! Provisional text-based formalization of Article {a} of Federal Law No. 20-FZ.",f"Title: {d['article_titles'][a]}.",f"Upstream source commit: {d['source']['upstream_source_commit_sha']}.",f"Upstream Git blob SHA-1: {d['source']['upstream_blob_sha1']}.",f"Edition reported as of {d['source']['edition_as_of']}; secondary cross-check only.","The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.","Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.","Actor hints and classifications are provisional. External facts and legal applicability are not inferred.","-/",""]
 for u in units:
  out.extend([f"def {decl(a,u)} : Norm := {{",f"  kind := .{u['rule_kind']},",f"  who := {json.dumps(u['actor'],ensure_ascii=False)},",f"  what := {json.dumps(u['what'],ensure_ascii=False)},",f"  quote := {json.dumps(u['quote'],ensure_ascii=False)}","}",""])
 proofs=[]
 if a=="3": proofs=["def dumaTotalDeputies : Nat := 450","def dumaSingleMemberDistrictDeputies : Nat := 225","def dumaFederalListDeputies : Nat := 225","theorem duma_seat_allocation_matches_total : dumaSingleMemberDistrictDeputies + dumaFederalListDeputies = dumaTotalDeputies := by decide"]
 if a=="4": proofs=["def dumaActiveSuffrageMinimumAge : Nat := 18","def dumaPassiveSuffrageMinimumAge : Nat := 21","def dumaResidenceRegistrationLeadMonths : Nat := 3","def dumaHeavyCrimeRestrictionYears : Nat := 10","def dumaEspeciallyHeavyCrimeRestrictionYears : Nat := 15","def dumaExtremistCrimeRestrictionYears : Nat := 5","def dumaExtremistLeadershipLookbackYears : Nat := 3","def dumaExtremistParticipantLookbackYears : Nat := 1","def dumaPostLiquidationLeadershipRestrictionYears : Nat := 5","def dumaPostLiquidationParticipantRestrictionYears : Nat := 3","theorem duma_article4_numeric_thresholds : (dumaActiveSuffrageMinimumAge, dumaPassiveSuffrageMinimumAge, dumaResidenceRegistrationLeadMonths, dumaHeavyCrimeRestrictionYears, dumaEspeciallyHeavyCrimeRestrictionYears, dumaExtremistCrimeRestrictionYears, dumaExtremistLeadershipLookbackYears, dumaExtremistParticipantLookbackYears, dumaPostLiquidationLeadershipRestrictionYears, dumaPostLiquidationParticipantRestrictionYears) = (18, 21, 3, 10, 15, 5, 3, 1, 5, 3) := by decide"]
 if a=="5": proofs=["def dumaElectionAppointmentLeadInRange (daysBeforeVoting : Nat) : Bool := decide (90 ≤ daysBeforeVoting ∧ daysBeforeVoting ≤ 110)","def dumaAppointmentDecisionPublicationWithinFiveDays (daysAfterDecision : Nat) : Bool := decide (daysAfterDecision ≤ 5)","def dumaCentralElectionCommissionPublicationWithinSevenDays (daysAfterDeadline : Nat) : Bool := decide (daysAfterDeadline ≤ 7)","def dumaEarlyDissolutionElectionWindowMonths : Nat := 3","def dumaQuarterShortenedDays (days : Nat) : Nat := (3 * days + 2) / 4","theorem duma_appointment_window_includes_both_limits : dumaElectionAppointmentLeadInRange 90 = true ∧ dumaElectionAppointmentLeadInRange 110 = true ∧ dumaElectionAppointmentLeadInRange 89 = false ∧ dumaElectionAppointmentLeadInRange 111 = false := by decide","theorem duma_appointment_publication_deadline_is_five_days : dumaAppointmentDecisionPublicationWithinFiveDays 5 = true ∧ dumaAppointmentDecisionPublicationWithinFiveDays 6 = false := by decide","theorem duma_cec_publication_deadline_is_seven_days : dumaCentralElectionCommissionPublicationWithinSevenDays 7 = true ∧ dumaCentralElectionCommissionPublicationWithinSevenDays 8 = false := by decide","theorem duma_quarter_shortening_rounds_half_up : dumaQuarterShortenedDays 2 = 2 ∧ dumaQuarterShortenedDays 6 = 5 ∧ dumaQuarterShortenedDays 10 = 8 := by decide"]
 if a=="8": proofs=["def dumaCecNormativeActsOnlineWithinFiveDays (daysAfterAdoption : Nat) : Bool := decide (daysAfterAdoption ≤ 5)","theorem duma_cec_online_publication_deadline_is_five_days : dumaCecNormativeActsOnlineWithinFiveDays 5 = true ∧ dumaCecNormativeActsOnlineWithinFiveDays 6 = false := by decide"]
 if proofs: out.extend(proofs); out.append("")
 out.extend([f"def {p}Coverage : ArticleCoverage := {{",f"  articleNumber := {a},","  expectedProvisionIds := ["+", ".join(json.dumps(u["provision_id"],ensure_ascii=False) for u in units)+"],","  provisions := ["])
 for i,u in enumerate(units):
  out.append(f"    {{ id := {json.dumps(u['provision_id'],ensure_ascii=False)}, status := .active, rules := [{decl(a,u)}] }}{',' if i<len(units)-1 else ''}")
 out.extend(["  ]","}","",f"theorem {p}Coverage_complete : {p}Coverage.complete = true := by decide","",f"theorem {p}Coverage_valid : {p}Coverage.valid = true := by decide","","end RFElectionLaw.Duma",""])
 return "\n".join(out)
def flatten(x):
 return {"rule_id":x["rule_id"],"act_id":x["act_id"],"provision_id":x["provision_id"],"article":x["article"],"rule_family":x["rule_family"],"rule_kind":x["rule_kind"],"status":x["status"],"source_upstream_commit":x["source"]["upstream_source_commit_sha"],"source_git_blob_sha1":x["source"]["upstream_blob_sha1"],"edition_as_of":x["source"]["edition_as_of"],"current_text_cross_check":x["current_text_cross_check"]["status"],"quote":x["quote"],"formal_rule":json.dumps(x["formal_rule"],ensure_ascii=False,separators=(",",":")),"lean_module":x["lean"]["module"],"lean_declarations":";".join(x["lean"]["declarations"])}
def export(root):
 d=load_metadata(root); all_rules=[]; summaries={}
 for a in ARTICLES:
  units=d["articles"][a]; rules=[rule(a,u,d) for u in units]; all_rules+=rules; stem=f"duma-article{a}"
  (root/"RFElectionLaw"/"Duma"/f"Article{a}.lean").write_text(render(a,d),encoding="utf-8")
  (root/"results"/f"{stem}-rules.jsonl").write_text("".join(json.dumps(x,ensure_ascii=False,separators=(",",":"))+"\n" for x in rules),encoding="utf-8")
  with (root/"results"/f"{stem}-rules.csv").open("w",encoding="utf-8-sig",newline="") as f:
   w=csv.DictWriter(f,fieldnames=FIELDS,lineterminator="\r\n");w.writeheader();w.writerows(flatten(x) for x in rules)
  kinds=dict(sorted(Counter(x["rule_kind"] for x in rules).items()))
  summary={"schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd","scope":f"Federal Law No. 20-FZ, Article {a}","article_title":d["article_titles"][a],"structural_provision_count":len(units),"rule_count":len(rules),"provisional_rule_count":len(rules),"repealed_provision_count":0,"rule_kind_counts":kinds,"source_upstream_commit":d["source"]["upstream_source_commit_sha"],"source_git_blob_sha1":d["source"]["upstream_blob_sha1"],"edition_as_of":d["source"]["edition_as_of"],"official_raw_response_archived":False,"current_text_cross_check":d["current_text_cross_checks"][a],"coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed","editorial_notes":[d["article_editorial_notes"][a]] if d.get("article_editorial_notes",{}).get(a) else []}
  (root/"results"/f"{stem}-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
  summaries[a]={"structural_provision_count":len(units),"rule_count":len(rules),"provisional_rule_count":len(rules),"repealed_provision_count":0,"rule_kind_counts":kinds,"current_text_cross_check":d["current_text_cross_checks"][a],"editorial_note_count":len(summary["editorial_notes"])}
 final={"schema_version":1,"dataset":"rules","act_id":"fz-20-2014-gd","scope":"Federal Law No. 20-FZ, Chapter 1, Articles 1–10","article_count":10,"structural_provision_count":len(all_rules),"rule_count":len(all_rules),"provisional_rule_count":len(all_rules),"repealed_provision_count":0,"article_summaries":{a:summaries[a] for a in ARTICLES},"source_upstream_commit":d["source"]["upstream_source_commit_sha"],"source_git_blob_sha1":d["source"]["upstream_blob_sha1"],"edition_as_of":d["source"]["edition_as_of"],"official_raw_response_archived":False,"latest_amendment_context":d["latest_consolidation_context"],"coverage_effect":"none; act-level coverage remains text_archived until full-act structure and provenance are completed"}
 (root/"results"/"duma-articles1-10-summary.json").write_text(json.dumps(final,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
 return final
def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument("--root",type=Path,default=ROOT);a=p.parse_args()
 print(json.dumps(export(a.root),ensure_ascii=False,indent=2));return 0
if __name__=="__main__":raise SystemExit(main())
