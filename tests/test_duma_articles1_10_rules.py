from __future__ import annotations
import csv,json,sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles1_10_rules as exporter
EXPECTED={"1":1,"2":2,"3":4,"4":20,"5":8,"6":4,"7":4,"8":2,"9":4,"10":2}
class DumaArticles1To10Tests(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.data=exporter.load_metadata(ROOT);cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]
 def test_exact_inventory(self):
  for a,n in EXPECTED.items():self.assertEqual(len(self.data["articles"][a]),n,a)
  self.assertEqual((len(self.rows),sum(u["status"]=="active" for _,u in self.rows)),(51,51))
 def test_inserted_part_numbers_and_unnumbered_article_one(self):
  ids={u["provision_id"] for _,u in self.rows}
  self.assertIn("article-1/body",ids)
  self.assertTrue({"article-4/paragraph-8.1","article-4/paragraph-8.2","article-4/paragraph-8.3","article-4/paragraph-8.4","article-4/paragraph-13.1"}.issubset(ids))
  self.assertTrue(next(u for _,u in self.rows if u["provision_id"]=="article-1/body")["technical_id"])
 def test_editorial_note_is_not_part_of_part15(self):
  u=next(u for u in self.data["articles"]["4"] if u["part"]=="15")
  self.assertNotIn("Особенности применения статьи 4",u["what"])
  self.assertIn("Особенности применения статьи 4",self.data["article_editorial_notes"]["4"])
 def test_source_is_pinned_and_not_mislabeled(self):
  s=self.data["source"]
  self.assertEqual(s["upstream_source_commit_sha"],"9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
  self.assertEqual(s["upstream_blob_sha1"],"baa28df216fee02db3d4354144b52a96210e4494")
  self.assertFalse(s["official_raw_response_archived"])
  self.assertEqual(s["edition_as_of"],"2026-05-02")
 def test_secondary_check_and_130fz_scope(self):
  for a in exporter.ARTICLES:
   x=self.data["current_text_cross_checks"][a]
   self.assertEqual((x["provider"],x["status"],x["edition_date_reported"]),("ConsultantPlus","secondary_reference_cross_check_only","2026-05-02"))
  x=self.data["latest_consolidation_context"]
  self.assertFalse(x["affects_this_batch"])
  self.assertTrue({"16","37","41","42","62","64","68","72","74","79","84","86","87","88"}.issubset(set(x["amended_20_fz_articles"])))
 def test_numeric_theorems_present(self):
  checks={"3":"duma_seat_allocation_matches_total","4":"duma_article4_numeric_thresholds","5":"duma_appointment_window_includes_both_limits","8":"duma_cec_online_publication_deadline_is_five_days"}
  for a,n in checks.items():
   f=(ROOT/"RFElectionLaw"/"Duma"/f"Article{a}.lean").read_text(encoding="utf-8")
   self.assertIn(f"theorem {n}",f)
  self.assertIn("duma_quarter_shortening_rounds_half_up",(ROOT/"RFElectionLaw/Duma/Article5.lean").read_text(encoding="utf-8"))
 def test_exports_match_metadata(self):
  exporter.export(ROOT)
  for a in exporter.ARTICLES:
   units=self.data["articles"][a];stem=f"duma-article{a}"
   lean=(ROOT/"RFElectionLaw"/"Duma"/f"Article{a}.lean").read_text(encoding="utf-8")
   self.assertIn(f"theorem dumaArticle{a}Coverage_complete",lean)
   self.assertIn(f"theorem dumaArticle{a}Coverage_valid",lean)
   rows=[json.loads(line) for line in (ROOT/"results"/f"{stem}-rules.jsonl").read_text(encoding="utf-8").splitlines()]
   self.assertEqual([x["provision_id"] for x in rows],[x["provision_id"] for x in units])
   with (ROOT/"results"/f"{stem}-rules.csv").open(encoding="utf-8-sig",newline="") as f:self.assertEqual(len(list(csv.DictReader(f))),len(units))
   summary=json.loads((ROOT/"results"/f"{stem}-summary.json").read_text(encoding="utf-8"))
   self.assertEqual(summary["structural_provision_count"],len(units))
   self.assertFalse(summary["official_raw_response_archived"])
 def test_combined_summary_does_not_upgrade_act_level_coverage(self):
  exporter.export(ROOT)
  s=json.loads((ROOT/"results/duma-articles1-10-summary.json").read_text(encoding="utf-8"))
  self.assertEqual((s["article_count"],s["structural_provision_count"],s["provisional_rule_count"]),(10,51,51))
  self.assertFalse(s["official_raw_response_archived"])
  self.assertEqual(s["coverage_effect"],"none; act-level coverage remains text_archived until full-act structure and provenance are completed")
if __name__=="__main__":unittest.main()
