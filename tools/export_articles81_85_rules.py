#!/usr/bin/env python3
"""Build Lean and provision-level rule datasets for Articles 81, 81.1, and 82–85."""
from __future__ import annotations
import argparse, csv, hashlib, json, re
from collections import Counter
from email import policy
from email.parser import BytesParser
from html.parser import HTMLParser
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
META="data/articles81_85_metadata.json"
ARTICLES=("81","81.1","82","83","84","85")
NAMES={"81":"81","81.1":"81_1","82":"82","83":"83","84":"84","85":"85"}
NUMBERS={"81":81,"81.1":81,"82":82,"83":83,"84":84,"85":85}
EXPECTED={"81":(7,6,1),"81.1":(3,3,0),"82":(8,2,6),"83":(1,1,0),"84":(2,2,0),"85":(1,0,1)}
REPEALED={"article-81/paragraph-2","article-82/paragraph-1","article-82/paragraph-2","article-82/paragraph-3","article-82/paragraph-4","article-82/paragraph-5","article-82/paragraph-6.unmarked-paragraph-1","article-85/paragraph-1"}
FAMILY={"81":"transition_and_special_election_regimes","81.1":"application_of_article_10_election_date_rules","82":"synchronization_of_legislative_terms","83":"substitution_for_municipal_election_actions","84":"legacy_political_public_associations","85":"repealed_historical_provision"}
FIELDS=["rule_id","act_id","provision_id","article","rule_family","rule_kind","status","source_sha256","source_transport_security","source_server_authenticated_by_tls","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]
LIMITS=["Provisional text-based formalization, not a legal opinion.","The consolidated MHTML is a user-provided copy received over unencrypted HTTP; its SHA-256 identifies bytes but does not authenticate the portal server.","ConsultantPlus is a secondary cross-check as of the edition reported on 26 July 2026, not an official text archive.","No official amendment binary for this batch is archived; official coverage of 67-FZ remains locator_recorded.","Appointment-date transition conditions, election calendars and factual predicates are external inputs; this module does not decide which legal regime applies.","Actor fields are textual role hints; all statutory conditions and exceptions must be assessed against the full provision and case facts.","A rule record is not a finding of a legal violation."]
def norm(x): return " ".join(x.replace(chr(160)," ").split())
def safe(x): return re.sub(r"[^A-Za-z0-9_]","_",x)
def decl(a,s): return f"article{NAMES[a]}NormP{safe(s)}"
def get_text(path):
 raw=path.read_bytes()
 msg=BytesParser(policy=policy.default).parsebytes(raw)
 part=next(p for p in msg.walk() if p.get_content_type()=="text/html")
 html=part.get_payload(decode=True).decode(part.get_content_charset() or "windows-1251",errors="replace")
 class T(HTMLParser):
  def __init__(self): super().__init__(); self.parts=[]
  def handle_data(self,x): self.parts.append(x)
  def handle_endtag(self,t):
   if t.lower() in {"p","div","tr","table","li","br","td","th"}: self.parts.append(" ")
 t=T(); t.feed(html)
 return raw,norm("".join(t.parts))
def load(root):
 d=json.loads((root/META).read_text(encoding="utf-8"))
 if (d.get("schema_version"),d.get("act_id"),d.get("batch"))!=(1,"fz-67-2002","articles-81-85"): raise ValueError("metadata version mismatch")
 s=d["source"]
 if s["sha256"]!="47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba": raise ValueError("source hash mismatch")
 if s["transport_security"]!="unencrypted_http" or s["server_authenticated_by_tls"] is not False: raise ValueError("source transport mislabelled")
 raw,text=get_text(root/s["source_path"])
 if len(raw)!=s["byte_length"] or hashlib.sha256(raw).hexdigest()!=s["sha256"]: raise ValueError("MHTML hash/length mismatch")
 n=a=r=0
 for art in ARTICLES:
  rows=d["articles"].get(art,[]); en,ea,er=EXPECTED[art]
  if len(rows)!=en: raise ValueError(f"{art}: inventory length mismatch")
  ids=[x["provision_id"] for x in rows]
  if len(ids)!=len(set(ids)) or any(not x.startswith(f"article-{art}/") for x in ids): raise ValueError(f"{art}: duplicate or invalid ID")
  c=Counter(x["status"] for x in rows)
  if (c["active"],c["repealed"])!=(ea,er): raise ValueError(f"{art}: status count mismatch")
  ck=d["current_text_cross_checks"][art]
  if (ck["provider"],ck["status"],ck["edition_date_reported"],ck["checked_on"])!=("ConsultantPlus","secondary_reference_cross_check_only","2026-07-26","2026-12-12"): raise ValueError(f"{art}: secondary source data mismatch")
  for x in rows:
   status="repealed" if x["provision_id"] in REPEALED else "active"
   if x["status"]!=status: raise ValueError(f"{x['provision_id']}: expected {status}")
   if not x.get("actor","").strip() or not x.get("what","").strip(): raise ValueError(f"{x['provision_id']}: missing actor or text")
   if status=="repealed" and x["rule_kind"]!="repeal": raise ValueError("repeal marker missing")
   if status=="active" and x["rule_kind"] not in {"duty","prohibition","permission","power","right","procedure","exception","responsibility","effect","delegation","other"}: raise ValueError("unknown NormKind")
   if not "".join(norm(x["quote"]).split()) or "".join(norm(x["quote"]).split()) not in "".join(text.split()): raise ValueError(f"{x['provision_id']}: quote absent from source")
  n+=len(rows); a+=ea; r+=er
 if (n,a,r)!=(22,14,8): raise ValueError("batch totals mismatch")
 got={x["provision_id"] for art in ARTICLES for x in d["articles"][art] if x["status"]=="repealed"}
 if got!=REPEALED: raise ValueError("repealed set mismatch")
 return d
def build_rule(a,x,d):
 gone=x["status"]=="repealed"; suffix=x["provision_id"].split("/paragraph-",1)[1]
 return {"schema_version":1,"rule_id":f"fz-67-2002-art{a.replace('.','_')}-{suffix}","act_id":"fz-67-2002","article":NUMBERS[a],"provision_id":x["provision_id"],"rule_family":FAMILY[a],"rule_kind":x["rule_kind"],"status":"repealed_provision_retained_for_history" if gone else "provisional_formalization","source":{**d["source"],"reported_source_url":d["source"]["reported_url"]},"current_text_cross_check":d["current_text_cross_checks"][a],"quote":x["quote"],"formal_rule":{"actor":x["actor"],"rule":x["what"],"conditions":[],"exceptions":[],"deadline":""},"lean":{"module":f"RFElectionLaw.Article{NAMES[a]}","declarations":[] if gone else [decl(a,suffix)]},"limitations":LIMITS}
def render(a,rows,d):
 n=NAMES[a]; p=f"article{n}"; title=d["article_titles"][a] or "Утратила силу."
 out=["import RFElectionLaw.LegalNorm","","namespace RFElectionLaw","open LegalNorm","",f"/-! Provisional text-based formalization of Article {a.replace('.1','¹')} of Federal Law No. 67-FZ.",f"Title: {title}.",f"Source SHA-256: {d['source']['sha256']}; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.","ConsultantPlus is a secondary cross-check only; no official amendment binary is archived in this batch.","Technical identifiers for unnumbered text are repository identifiers, not statutory numbering.","Norm declarations retain the extracted text of each active structural unit; actor hints and classification are provisional.","The module does not determine facts, the applicable transition regime or legal violations.","Repealed provisions remain visible in coverage but have no active Norm declaration.","-/",""]
 for x in rows:
  if x["status"]!="active": continue
  suffix=x["provision_id"].split("/paragraph-",1)[1]; nm=decl(a,suffix)
  out += [f"def {nm} : Norm := {{",f"  kind := .{x['rule_kind']},",f"  who := {json.dumps(x['actor'],ensure_ascii=False)},",f"  what := {json.dumps(x['what'],ensure_ascii=False)},",f"  quote := {json.dumps(x['quote'],ensure_ascii=False)}","}",""]
 if a=="81": out += ["def article81PreviousCommissionTermAtMostFiveYears (yearsElapsed : Nat) : Bool := decide (yearsElapsed ≤ 5)","theorem article81_previous_commission_term_maximum_is_five_years : article81PreviousCommissionTermAtMostFiveYears 5 = true ∧ article81PreviousCommissionTermAtMostFiveYears 6 = false := by decide",""]
 if a=="82": out += ["def article82MandateAdjustmentAtMostOneYear (years : Nat) : Bool := decide (years ≤ 1)","theorem article82_mandate_adjustment_maximum_is_one_year : article82MandateAdjustmentAtMostOneYear 1 = true ∧ article82MandateAdjustmentAtMostOneYear 2 = false := by decide",""]
 if a=="84": out += ["def article84OrdinaryRegistrationLeadAtLeastTwelveMonths (monthsBeforeVoting : Nat) : Bool := decide (monthsBeforeVoting ≥ 12)","def article84EarlyElectionRegistrationLeadAtLeastSixMonths (monthsBeforeVoting : Nat) : Bool := decide (monthsBeforeVoting ≥ 6)","theorem article84_ordinary_registration_lead_is_one_year : article84OrdinaryRegistrationLeadAtLeastTwelveMonths 12 = true ∧ article84OrdinaryRegistrationLeadAtLeastTwelveMonths 11 = false := by decide","theorem article84_early_election_registration_lead_is_six_months : article84EarlyElectionRegistrationLeadAtLeastSixMonths 6 = true ∧ article84EarlyElectionRegistrationLeadAtLeastSixMonths 5 = false := by decide",""]
 out += [f"def {p}Coverage : ArticleCoverage := {{",f"  articleNumber := {NUMBERS[a]},","  expectedProvisionIds := ["+", ".join(json.dumps(x["provision_id"],ensure_ascii=False) for x in rows)+"],","  provisions := ["]
 for i,x in enumerate(rows):
  suffix=x["provision_id"].split("/paragraph-",1)[1]; st="repealed" if x["status"]=="repealed" else "active"; rs="[]" if st=="repealed" else f"[{decl(a,suffix)}]"
  out.append(f"    {{ id := {json.dumps(x['provision_id'],ensure_ascii=False)}, status := .{st}, rules := {rs} }}{',' if i<len(rows)-1 else ''}")
 out += ["  ]","}","",f"theorem {p}Coverage_complete : {p}Coverage.complete = true := by decide","",f"theorem {p}Coverage_valid : {p}Coverage.valid = true := by decide","","end RFElectionLaw",""]
 return "\n".join(out)
def flatten(x):
 return {"rule_id":x["rule_id"],"act_id":x["act_id"],"provision_id":x["provision_id"],"article":x["article"],"rule_family":x["rule_family"],"rule_kind":x["rule_kind"],"status":x["status"],"source_sha256":x["source"]["sha256"],"source_transport_security":x["source"]["transport_security"],"source_server_authenticated_by_tls":str(x["source"]["server_authenticated_by_tls"]).lower(),"current_text_cross_check":x["current_text_cross_check"]["status"],"quote":x["quote"],"formal_rule":json.dumps(x["formal_rule"],ensure_ascii=False,separators=(",",":")),"lean_module":x["lean"]["module"],"lean_declarations":";".join(x["lean"]["declarations"])}
def export(root):
 d=load(root); all_rules=[]; summaries={}
 for a in ARTICLES:
  rows=d["articles"][a]; rules=[build_rule(a,x,d) for x in rows]; all_rules+=rules; stem=f"article{NAMES[a]}"
  (root/"RFElectionLaw"/f"Article{NAMES[a]}.lean").write_text(render(a,rows,d),encoding="utf-8")
  (root/"results"/f"{stem}-rules.jsonl").write_text("".join(json.dumps(x,ensure_ascii=False,separators=(",",":"))+"\n" for x in rules),encoding="utf-8")
  with (root/"results"/f"{stem}-rules.csv").open("w",encoding="utf-8-sig",newline="") as f:
   w=csv.DictWriter(f,fieldnames=FIELDS,lineterminator="\r\n"); w.writeheader(); w.writerows(flatten(x) for x in rules)
  good=sum(x["status"]=="provisional_formalization" for x in rules); notes=[x for x in d.get("transitional_notes",[]) if x.get("article")==a]
  s={"schema_version":1,"dataset":"rules","scope":f"Federal Law No. 67-FZ, Article {a}","article_title":d["article_titles"][a],"structural_provision_count":len(rows),"rule_count":len(rules),"provisional_rule_count":good,"repealed_provision_count":len(rules)-good,"rule_kind_counts":dict(sorted(Counter(x["rule_kind"] for x in rules).items())),"current_text_cross_check":d["current_text_cross_checks"][a],"source_sha256":[d["source"]["sha256"]],"source_transport":"unencrypted_http","source_authenticated_by_tls":False,"archived_official_source_file_count":0,"repository_user_copy":{"status":"user_supplied_http_copy_archived","path":d["source"]["source_path"],"byte_length":d["source"]["byte_length"],"sha256":d["source"]["sha256"],"transport_security":"unencrypted_http","server_authenticated_by_tls":False},"coverage_effect":"none; 67-FZ remains locator_recorded","interpretive_notes":[],"transitional_notes":notes}
  (root/"results"/f"{stem}-summary.json").write_text(json.dumps(s,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
  summaries[a]={"structural_provision_count":len(rows),"rule_count":len(rules),"provisional_rule_count":good,"repealed_provision_count":len(rows)-good,"rule_kind_counts":s["rule_kind_counts"],"current_text_cross_check":s["current_text_cross_check"],"interpretive_note_count":0,"transitional_note_count":len(notes)}
 final={"schema_version":1,"dataset":"rules","scope":"Federal Law No. 67-FZ, Articles 81, 81.1 and 82–85","article_count":len(ARTICLES),"structural_provision_count":len(all_rules),"rule_count":len(all_rules),"provisional_rule_count":sum(x["status"]=="provisional_formalization" for x in all_rules),"repealed_provision_count":sum(x["status"]=="repealed_provision_retained_for_history" for x in all_rules),"article_summaries":{a:summaries[a] for a in ("81", "82", "83", "84", "85", "81.1")},"source_sha256":d["source"]["sha256"],"source_transport":"unencrypted_http","source_authenticated_by_tls":False,"archived_official_source_file_count":0,"official_amendment_references":d["official_amendment_references"],"transitional_note_count":len(d.get("transitional_notes",[])),"interpretive_note_count":0,"coverage_effect":"none; 67-FZ remains locator_recorded"}
 (root/"results"/"articles81-85-summary.json").write_text(json.dumps(final,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
 return final
def main():
 p=argparse.ArgumentParser(description=__doc__); p.add_argument("--root",type=Path,default=ROOT); x=p.parse_args()
 print(json.dumps(export(x.root),ensure_ascii=False,indent=2)); return 0
if __name__=="__main__": raise SystemExit(main())
