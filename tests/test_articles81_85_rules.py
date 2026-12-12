from __future__ import annotations
import csv, json, sys, unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_articles81_85_rules as rules
EXPECTED={"81":(7,6,1),"81.1":(3,3,0),"82":(8,2,6),"83":(1,1,0),"84":(2,2,0),"85":(1,0,1)}
class ArticleTests(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.data=rules.load(ROOT); cls.rows=[(a,x) for a in rules.ARTICLES for x in cls.data["articles"][a]]
 def test_counts(self):
  for a,want in EXPECTED.items():
   xs=self.data["articles"][a]
   self.assertEqual((len(xs),sum(x["status"]=="active" for x in xs),sum(x["status"]=="repealed" for x in xs)),want)
  self.assertEqual((len(self.rows),sum(x["status"]=="active" for _,x in self.rows),sum(x["status"]=="repealed" for _,x in self.rows)),(22,14,8))
 def test_history_rows_have_no_norm(self):
  for a,x in self.rows:
   y=rules.build_rule(a,x,self.data)
   self.assertEqual(y["lean"]["declarations"],[] if x["status"]=="repealed" else [rules.declaration(a,x["provision_id"].split("/paragraph-",1)[1])])
 def test_inserted_and_unnumbered_ids(self):
  ids={x["provision_id"] for _,x in self.rows}
  self.assertTrue({"article-81.1/paragraph-1","article-82/paragraph-6.unmarked-paragraph-1","article-82/paragraph-6.unmarked-paragraph-2","article-83/paragraph-1"}.issubset(ids))
 def test_source_and_crosscheck_provenance(self):
  s=self.data["source"]; self.assertEqual(s["transport_security"],"unencrypted_http"); self.assertFalse(s["server_authenticated_by_tls"])
  for a in rules.ARTICLES:
   x=self.data["current_text_cross_checks"][a]
   self.assertEqual((x["provider"],x["status"],x["edition_date_reported"]),("ConsultantPlus","secondary_reference_cross_check_only","2026-07-26"))
 def test_exported_files(self):
  rules.export(ROOT)
  for a in rules.ARTICLES:
   n=rules.NAMES[a]; xs=self.data["articles"][a]
   lean=(ROOT/"RFElectionLaw"/f"Article{n}.lean").read_text(encoding="utf-8")
   self.assertIn(f"theorem article{n}Coverage_complete",lean)
   data=[json.loads(line) for line in (ROOT/"results"/f"article{n}-rules.jsonl").read_text(encoding="utf-8").splitlines()]
   self.assertEqual([x["provision_id"] for x in data],[x["provision_id"] for x in xs])
   with (ROOT/"results"/f"article{n}-rules.csv").open(encoding="utf-8-sig",newline="") as f:self.assertEqual(len(list(csv.DictReader(f))),len(xs))
 def test_boundary_proofs_and_summary(self):
  self.assertIn("article81_previous_commission_term_maximum_is_five_years",(ROOT/"RFElectionLaw/Article81.lean").read_text(encoding="utf-8"))
  self.assertIn("article82_mandate_adjustment_maximum_is_one_year",(ROOT/"RFElectionLaw/Article82.lean").read_text(encoding="utf-8"))
  a84=(ROOT/"RFElectionLaw/Article84.lean").read_text(encoding="utf-8")
  self.assertIn("article84_ordinary_registration_lead_is_one_year",a84)
  self.assertIn("article84_early_election_registration_lead_is_six_months",a84)
  s=json.loads((ROOT/"results/articles81-85-summary.json").read_text(encoding="utf-8"))
  self.assertEqual((s["structural_provision_count"],s["provisional_rule_count"],s["repealed_provision_count"]),(22,14,8))
  self.assertEqual(s["archived_official_source_file_count"],0)
  self.assertEqual(s["coverage_effect"],"none; 67-FZ remains locator_recorded")
if __name__=="__main__": unittest.main()
