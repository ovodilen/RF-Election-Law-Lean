from __future__ import annotations
import sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles81_90_rules as exporter
EXPECTED={"81":19,"82":15,"83":19,"84":8,"85":33,"86":20,"87":23,"88":18,"89":10,"90":2}
class DumaArticles81To90Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]
    def test_inventory_and_repeal_status(self):
        for article,count in EXPECTED.items(): self.assertEqual(len(self.data["articles"][article]),count)
        self.assertEqual((len(self.rows),sum(u["status"]=="active" for _,u in self.rows)),(167,166))
        self.assertEqual({u["provision_id"] for _,u in self.rows if u["status"]=="repealed"},{"article-85/paragraph-7"})
    def test_repealed_part_85_7_is_not_an_active_norm(self):
        part=next(u for u in self.data["articles"]["85"] if u["provision_id"]=="article-85/paragraph-7")
        self.assertEqual(part["status"],"repealed");self.assertRegex(part["what"],r"утратила силу")
        self.assertEqual(part["quote"],part["what"][:125])
    def test_inserted_parts_are_separate_structural_ids(self):
        expected={"article-81/paragraph-1.1":"1.1.","article-82/paragraph-2.1":"2.1.",
            "article-84/paragraph-1.1":"1.1.","article-86/paragraph-7.1":"7.1.","article-87/paragraph-10.1":"10.1."}
        rows={u["provision_id"]:u for _,u in self.rows}
        self.assertTrue(set(expected).issubset(rows))
        for pid,prefix in expected.items():
            self.assertTrue(rows[pid]["technical_id"],pid);self.assertTrue(rows[pid]["what"].startswith(prefix),pid)
    def test_editorial_application_notes_are_preserved(self):
        for article in ("81","82","83","84","85","86","87","88"): self.assertTrue(self.data["article_editorial_notes"][article],article)
        self.assertIn("после 02.05.2026",self.data["current_text_cross_checks"]["84"]["transitional_applicability"])
    def test_source_pinning_and_archive_limitation(self):
        source=self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"],"9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"],"baa28df216fee02db3d4354144b52a96210e4494")
        self.assertFalse(source["official_raw_response_archived"])
        self.assertTrue(all(x["status"]=="secondary_reference_pointer_only" for x in self.data["current_text_cross_checks"].values()))
    def test_quote_prefixes_and_machine_families(self):
        for article,unit in self.rows: self.assertEqual(unit["quote"],unit["what"][:125],unit["provision_id"])
        self.assertTrue(all("_" in exporter.FAMILY[a] for a in exporter.ARTICLES))
    def test_numeric_models_are_documented(self):
        self.assertEqual(exporter.PROOFS["81"][0],"def dumaArticle81RegularVotingStartHour : Nat := 8")
        self.assertIn("225",exporter.PROOFS["89"][0]);self.assertIn("2",exporter.PROOFS["90"][0])
if __name__=="__main__": unittest.main()
