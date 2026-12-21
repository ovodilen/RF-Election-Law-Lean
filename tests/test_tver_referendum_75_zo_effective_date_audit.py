from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data/tver_referendum_75_zo_effective_date_audit.json"
MANIFEST_PATH = ROOT / "sources/tver/2026-75-ZO.manifest.json"


class TverReferendum75ZOEffectiveDateAuditTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        cls.manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))

    def test_statutory_rule_and_publication_date_derive_effective_date(self):
        rule = self.audit["entry_into_force_rule"]
        publication = self.audit["official_publication"]
        determination = self.audit["determination"]

        self.assertEqual(rule["provision"], "Статья 2, часть 1")
        self.assertEqual(
            rule["text"],
            "Настоящий закон вступает в силу со дня его официального опубликования.",
        )
        self.assertEqual(publication["date"], "2026-12-10")
        self.assertEqual(publication["portal_record_url"], self.manifest["official_publication_url"])
        self.assertEqual(publication["portal_record_url"].rsplit("/", 1)[-1],
                         self.manifest["official_publication_number"])
        self.assertEqual(determination["effective_from"], "2026-12-10")
        self.assertEqual(self.manifest["effective_from"], determination["effective_from"])

    def test_zsto_catalog_conflict_is_preserved_not_silently_overwritten(self):
        conflict = self.audit["catalog_metadata_conflict"]
        self.assertEqual(conflict["catalog_adopted_on"], "2026-12-07")
        self.assertEqual(conflict["catalog_effective_on"], "2026-12-07")
        self.assertEqual(self.manifest["adopted_on"], conflict["catalog_adopted_on"])
        self.assertNotEqual(conflict["catalog_effective_on"], self.manifest["effective_from"])
        self.assertIn("не согласуется", conflict["discrepancy"])

    def test_source_identity_limit_is_explicit(self):
        limits = self.audit["provenance_limits"]
        self.assertTrue(any("побайтно" in item for item in limits))
        self.assertTrue(any("HTTP" in item for item in limits))
        self.assertTrue(any("не удалось открыть" in item for item in limits))
        self.assertEqual(
            self.manifest["effective_date_audit_path"],
            "data/tver_referendum_75_zo_effective_date_audit.json",
        )
        self.assertEqual(
            self.manifest["effective_date_audit_status"],
            "derived_from_article_2_1_and_publication_date_with_source_identity_limit",
        )

    def test_delayed_application_names_parts_10_and_11_of_article_37(self):
        delayed = self.manifest["delayed_application"]
        self.assertIn("частей 10 и 11 статьи 37", delayed)
        self.assertIn("после 01.01.2028", delayed)
        self.assertNotIn("статей 10 и 11 базового закона", delayed)

    def test_publication_date_evidence_is_not_mislabeled_as_official_mirror(self):
        mirrors = self.audit["official_publication"]["secondary_metadata_mirrors"]
        self.assertEqual(len(mirrors), 2)
        self.assertTrue(all(m["records_publication_date"] == "2026-12-10" for m in mirrors))
        self.assertTrue(all(m["records_publication_number"] == "6900202612100005" for m in mirrors))
        self.assertTrue(all(m["is_official_publisher"] is False for m in mirrors))
    def test_garant_catalog_is_only_a_secondary_crosscheck(self):
        source = self.audit["secondary_legal_database_crosscheck"]
        self.assertEqual(source["name"], "ГАРАНТ")
        self.assertFalse(source["is_official_publisher"])
        self.assertEqual(source["amendment_history_records_effective_on"], "2026-12-10")
        self.assertEqual(source["records_transition_base_act_article"], "37")
        self.assertEqual(source["records_transition_base_act_parts"], ["10", "11"])
        self.assertEqual(source["body_revision_header_lists_only_through"], "2017-07-18")
        self.assertTrue(source["not_evidence_of_current_consolidated_parent_text"])


if __name__ == "__main__":
    unittest.main()
