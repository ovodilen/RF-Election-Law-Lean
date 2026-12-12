from __future__ import annotations
import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import export_presidential_articles31_40_rules as exporter

EXPECTED = {"31":5,"32":8,"33":1,"34":33,"35":34,"36":16,"37":12,"38":37,"39":23,"40":3}


class PresidentialArticles31To40Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = exporter.validate(ROOT)
        cls.rows = [(a, u) for a in exporter.ARTICLES for u in cls.data["articles"][a]]

    def test_exact_inventory_and_repealed_nodes(self):
        for article, count in EXPECTED.items():
            self.assertEqual(len(self.data["articles"][article]), count, article)
        self.assertEqual(len(self.rows), 172)
        self.assertEqual(sum(u["status"] == "active" for _, u in self.rows), 162)
        self.assertEqual({u["provision_id"] for _,u in self.rows if u["status"]=="repealed"}, exporter.EXPECTED_REPEALED)

    def test_nested_lists_preserve_parent_ids(self):
        for (article,parent),expected in exporter.EXPECTED_CHILDREN.items():
            children=[u for u in self.data["articles"][article] if u["node_type"]=="list_item" and u["parent_provision_id"]==f"article-{article}/paragraph-{parent}"]
            self.assertEqual([u["part"] for u in children],expected,(article,parent))

    def test_inserted_superscripted_numbering_is_preserved(self):
        for article,expected in exporter.EXPECTED_TOP_LEVEL_PARTS.items():
            actual=[u["part"] for u in self.data["articles"][article] if u["node_type"]=="paragraph"]
            self.assertEqual(actual,expected,article)
        self.assertIn("article-34/paragraph-6/item-3¹",{u["provision_id"] for u in self.data["articles"]["34"]})
        self.assertIn("article-37/paragraph-1/item-2¹",{u["provision_id"] for u in self.data["articles"]["37"]})
        self.assertIn("article-39/paragraph-2/item-2²",{u["provision_id"] for u in self.data["articles"]["39"]})

    def test_article33_is_preserved_as_an_unnumbered_body(self):
        unit=self.data["articles"]["33"][0]
        self.assertEqual((unit["provision_id"],unit["node_type"],unit["status"]),("article-33/body","article_body","active"))
        self.assertIn("на равных основаниях",unit["what"])

    def test_editorial_and_heading_notes_are_separate(self):
        self.assertTrue(self.data["article_heading_notes"]["31"].startswith("(Наименование в редакции"))
        self.assertTrue(any("Статья в редакции" in n for n in self.data["article_editorial_notes"]["33"]))
        self.assertTrue(any("Дополнение пунктом" in n for n in self.data["article_editorial_notes"]["34"]))

    def test_numeric_models_are_literal(self):
        self.assertEqual(self.data["numeric_models"],exporter.EXPECTED_NUMERIC_MODELS)
        self.assertEqual(self.data["numeric_models"]["34"]["support_group_minimum_electors"],500)
        self.assertEqual(self.data["numeric_models"]["35"]["party_nomination_decision_submission_deadline_days"],25)
        self.assertEqual(self.data["numeric_models"]["36"]["self_nomination_minimum_signatures"],300000)
        self.assertEqual(self.data["numeric_models"]["36"]["party_nomination_minimum_signatures"],100000)
        self.assertEqual(self.data["numeric_models"]["38"]["initial_signature_verification_minimum_percent"],20)
        self.assertEqual(self.data["numeric_models"]["38"]["additional_signature_verification_minimum_percent"],10)
        self.assertEqual(self.data["numeric_models"]["39"]["registration_decision_deadline_days"],10)
        self.assertEqual(self.data["numeric_models"]["39"]["additional_nomination_postponement_maximum_days"],60)

    def test_source_hash_transport_and_secondary_edition_are_not_overstated(self):
        source=self.data["source"]
        self.assertEqual(source["sha256"],"5063ac7e95c625cd16d7427f863c3b690546e450c56bb2ca10cd4074e9282f4e")
        self.assertEqual(source["html_payload_sha256"],"d34307d6af1e909e9981f4b7d055f57e0d33369917bbf5743959a5696745128d")
        self.assertEqual(source["transport_security"],"unknown")
        self.assertIsNone(source["server_authenticated_by_tls"])
        self.assertFalse(source["official_raw_response_archived"])
        self.assertEqual(self.data["latest_consolidation_context"]["edition_date_reported"],"2024-08-08")
        self.assertFalse(self.data["latest_consolidation_context"]["affects_this_batch"])

    def test_all_active_units_have_lean_declarations(self):
        lean=(ROOT/"RFElectionLaw/PresidentialElection/Articles31_40.lean").read_text(encoding="utf-8")
        for article,unit in self.rows:
            name=exporter.declaration(article,unit)
            if unit["status"]=="active": self.assertIn(f"def {name} : Norm",lean,unit["provision_id"])
            else: self.assertNotIn(f"def {name} : Norm",lean,unit["provision_id"])

    def test_exports_are_reproducible(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root=Path(temp_dir)
            for relative in (
                "data/presidential_articles31_40_metadata.json",
                "sources/user-provided/2026-12-11/fz-19-2003.mht",
                "sources/user-provided/2026-12-11/fz-19-2003.manifest.json",
            ):
                target=root/relative
                target.parent.mkdir(parents=True,exist_ok=True)
                target.write_bytes((ROOT/relative).read_bytes())
            (root/"RFElectionLaw/PresidentialElection").mkdir(parents=True)
            (root/"results").mkdir()
            summary=exporter.export(root)
            self.assertEqual(summary["rule_count"],162)
            for relative in (
                "RFElectionLaw/PresidentialElection/Articles31_40.lean",
                "results/presidential-articles31-40-rules.jsonl",
                "results/presidential-articles31-40-rules.csv",
                "results/presidential-articles31-40-summary.json",
            ):
                self.assertEqual((root/relative).read_bytes(),(ROOT/relative).read_bytes(),relative)
            with (root/"results/presidential-articles31-40-rules.csv").open(encoding="utf-8-sig",newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))),172)

    def test_combined_summary_does_not_advance_act_level_coverage(self):
        exporter.export(ROOT)
        summary=json.loads((ROOT/"results/presidential-articles31-40-summary.json").read_text(encoding="utf-8"))
        self.assertEqual((summary["article_count"],summary["structural_provision_count"],summary["active_provision_count"],summary["repealed_provision_count"]),(10,172,162,10))
        self.assertFalse(summary["official_raw_response_archived"])
        self.assertIn("locator_recorded",summary["coverage_effect"])


if __name__=="__main__":
    unittest.main()
