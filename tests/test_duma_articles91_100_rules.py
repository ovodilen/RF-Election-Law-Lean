from __future__ import annotations
import sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
import export_duma_articles91_100_rules as exporter
EXPECTED={"91":3,"92":6,"93":5,"94":9,"95":6,"96":6,"97":6,"98":3,"99":16,"100":13}
class DumaArticles91To100Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=exporter.load_metadata(ROOT)
        cls.rows=[(a,u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]
    def test_inventory_and_all_active_statuses(self):
        for article,count in EXPECTED.items(): self.assertEqual(len(self.data["articles"][article]),count)
        self.assertEqual((len(self.rows),sum(u["status"]=="active" for _,u in self.rows),sum(u["status"]=="repealed" for _,u in self.rows)),(73,73,0))
    def test_article99_editorial_note_is_preserved(self):
        self.assertEqual(self.data["article_editorial_notes"]["99"],"(Особенности применения статьи 99 - федеральные законы от 31.07.2020 № 267-ФЗ, от 15.05.2024 № 99-ФЗ)")
        self.assertEqual(len(self.data["articles"]["99"]),16)
        self.assertIn("не позднее чем за восемь дней",self.data["articles"]["99"][-1]["what"])
    def test_no_inserted_decimal_parts_are_invented(self):
        self.assertTrue(all(not u["technical_id"] for _,u in self.rows))
        for article in exporter.ARTICLES:
            self.assertEqual([u["part"] for u in self.data["articles"][article]],[str(i) for i in range(1,EXPECTED[article]+1)])
    def test_source_pinning_and_archive_limitation(self):
        source=self.data["source"]
        self.assertEqual(source["upstream_source_commit_sha"],"9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194")
        self.assertEqual(source["upstream_blob_sha1"],"baa28df216fee02db3d4354144b52a96210e4494")
        self.assertFalse(source["official_raw_response_archived"])
        self.assertTrue(all(x["status"]=="secondary_reference_pointer_only" for x in self.data["current_text_cross_checks"].values()))
    def test_quote_prefixes_and_machine_families(self):
        for article,unit in self.rows: self.assertEqual(unit["quote"],unit["what"][:125],unit["provision_id"])
        self.assertTrue(all("_" in exporter.FAMILY[a] for a in exporter.ARTICLES))
    def test_numeric_models_match_documented_values(self):
        self.assertEqual(exporter.PROOFS["91"][0],"def dumaArticle91ExceptionalRepeatElectionDeadlineMonths : Nat := 4")
        self.assertIn("225",exporter.PROOFS.get("100",["not applicable"])[0] if "100" in exporter.PROOFS else "")
        self.assertIn("10",exporter.PROOFS["100"][0])
        self.assertIn("85",exporter.PROOFS["97"][0])
if __name__=="__main__": unittest.main()
