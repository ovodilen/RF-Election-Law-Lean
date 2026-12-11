#!/usr/bin/env python3
"""Validate and export the Article 17-19 rule batches from canonical JSONL."""
from __future__ import annotations
import argparse, csv, json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE_SHA256 = "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba"
ARTICLES = {
  17: ["1","2","3","4","5","6","7","7.1","8","9","10","11","12","13","14","15","15.1","15.2","16","17","17.1","17.2","18","19"],
  18: ["1","2","3","3.1","4","4.a","4.b","4.c","5","6","7","7.1","7.2","8"],
  19: ["1","2","2.1","2.1.a","2.1.b","2.1.c","2.1.d","2.1.e","2.2","2.3","2.4","3","4","5","5.1","6","7"],
}
FIELDS = ["rule_id","act_id","provision_id","rule_family","rule_kind","status","source_sha256","source_transport_security","source_server_authenticated_by_tls","current_text_cross_check","quote","formal_rule","lean_module","lean_declarations"]

def load_rules(root: Path, article: int) -> list[dict]:
    path = root / "results" / f"article{article}-rules.jsonl"
    rules = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
    expected = [f"article-{article}/paragraph-{p}" for p in ARTICLES[article]]
    if [r.get("provision_id") for r in rules] != expected:
        raise ValueError(f"article {article}: provision inventory/order mismatch")
    seen: set[str] = set()
    for r in rules:
        for key in ("schema_version","rule_id","act_id","provision_id","status","source","current_text_cross_check","quote","formal_rule","lean","limitations"):
            if key not in r: raise ValueError(f"{r.get('rule_id')}: missing {key}")
        if r["schema_version"] != 1 or r["act_id"] != "fz-67-2002": raise ValueError(f"{r['rule_id']}: unsupported schema or act")
        if r["rule_id"] in seen: raise ValueError(f"duplicate rule_id: {r['rule_id']}")
        seen.add(r["rule_id"])
        src = r["source"]
        if src.get("sha256") != SOURCE_SHA256: raise ValueError(f"{r['rule_id']}: unexpected source digest")
        if src.get("transport_security") != "unencrypted_http" or src.get("server_authenticated_by_tls") is not False: raise ValueError(f"{r['rule_id']}: HTTP provenance must remain explicit")
        if src.get("source_path") is not None: raise ValueError(f"{r['rule_id']}: user export must not be labelled an official text capture")
        if not r["quote"].strip() or len(r["formal_rule"].get("rule","")) < 10: raise ValueError(f"{r['rule_id']}: missing quote or formal rule")
        if not r["limitations"]: raise ValueError(f"{r['rule_id']}: limitations are required")
        cross = r["current_text_cross_check"]
        if cross.get("status") != "secondary_reference_cross_check_only" or cross.get("url") is None: raise ValueError(f"{r['rule_id']}: secondary check must be clearly labelled")
        if r["lean"].get("module") != f"RFElectionLaw.Article{article}" or not r["lean"].get("declarations"): raise ValueError(f"{r['rule_id']}: Lean reference missing")
    return rules

def flatten(r: dict) -> dict:
    src=r["source"]
    return {"rule_id":r["rule_id"],"act_id":r["act_id"],"provision_id":r["provision_id"],"rule_family":r["rule_family"],"rule_kind":r["rule_kind"],"status":r["status"],"source_sha256":src["sha256"],"source_transport_security":src["transport_security"],"source_server_authenticated_by_tls":str(src["server_authenticated_by_tls"]).lower(),"current_text_cross_check":r["current_text_cross_check"]["status"],"quote":r["quote"],"formal_rule":json.dumps(r["formal_rule"],ensure_ascii=False,separators=(",",":")),"lean_module":r["lean"]["module"],"lean_declarations":";".join(r["lean"]["declarations"])}

def export(root: Path) -> dict:
    combined=[]; summaries={}
    for article in ARTICLES:
        rules=load_rules(root,article); combined.extend(rules)
        with (root/"results"/f"article{article}-rules.csv").open("w",encoding="utf-8-sig",newline="") as h:
            w=csv.DictWriter(h,fieldnames=FIELDS,lineterminator="\r\n"); w.writeheader(); w.writerows(flatten(r) for r in rules)
        active=sum(r["status"]=="provisional_formalization" for r in rules)
        summaries[str(article)]={"rule_count":len(rules),"provisional_rule_count":active,"repealed_provision_count":len(rules)-active,"rule_kind_counts":dict(sorted(Counter(r["rule_kind"] for r in rules).items())),"cross_check":{"provider":"ConsultantPlus","edition_date_reported":"2026-07-26","checked_on":"2026-12-11","status":"secondary_reference_cross_check_only"}}
        summary={"schema_version":1,"dataset":"rules","scope":f"Federal Law No. 67-FZ, Article {article}",**summaries[str(article)],"source_document_count":1,"source_sha256":[SOURCE_SHA256],"source_transport":"unencrypted_http","source_authenticated_by_tls":False,"archived_official_source_file_count":0,"repository_user_copy":{"status":"user_supplied_http_copy_archived","path":"sources/user-provided/2026-12-11/fz-67-2002.mht","byte_length":1147641,"sha256":SOURCE_SHA256,"transport_security":"unencrypted_http","server_authenticated_by_tls":False},"coverage_effect":"none; 67-FZ remains locator_recorded","limitations":["Provisional formalization, not a legal opinion.","The supplied source is a user-provided HTTP copy; its digest does not authenticate the portal server.","ConsultantPlus is a secondary cross-check, not an official source capture.","Legal and factual predicates not derivable from the text remain explicit inputs.","Rule records are not findings of legal defects."]}
        (root/"results"/f"article{article}-summary.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    out={"schema_version":1,"dataset":"rules","scope":"Federal Law No. 67-FZ, Articles 17-19","rule_count":len(combined),"provisional_rule_count":sum(r["status"]=="provisional_formalization" for r in combined),"repealed_provision_count":sum(r["status"]=="repealed_provision_retained_for_history" for r in combined),"article_summaries":summaries,"source_sha256":SOURCE_SHA256,"source_transport":"unencrypted_http","source_authenticated_by_tls":False,"coverage_effect":"none; 67-FZ remains locator_recorded"}
    (root/"results"/"articles17-19-summary.json").write_text(json.dumps(out,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    return out

def main() -> int:
    p=argparse.ArgumentParser(description=__doc__); p.add_argument("--root",type=Path,default=ROOT); a=p.parse_args()
    print(json.dumps(export(a.root),ensure_ascii=False,indent=2)); return 0
if __name__=="__main__": raise SystemExit(main())
