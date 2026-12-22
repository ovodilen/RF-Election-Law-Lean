import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT_PATH = ROOT / "data" / "fz67_130fz_amendment_impact_audit.json"
INVENTORY_PATH = ROOT / "data" / "inventory.json"
COVERAGE_PATH = ROOT / "data" / "coverage.json"


class Federal130FZImpactAuditTests(unittest.TestCase):
    def setUp(self):
        self.audit = json.loads(AUDIT_PATH.read_text(encoding="utf-8"))
        self.inventory = json.loads(INVENTORY_PATH.read_text(encoding="utf-8"))
        self.coverage = json.loads(COVERAGE_PATH.read_text(encoding="utf-8"))

    def test_audit_points_to_the_registered_130fz_publication(self):
        amendment = self.audit["amendment"]
        self.assertEqual(amendment["act_id"], "federal-67fz-amendment-130fz-2026")
        self.assertEqual(amendment["publication_number"], "0001202605020015")
        self.assertEqual(
            amendment["official_publication_url"],
            "https://publication.pravo.gov.ru/document/0001202605020015",
        )
        record = next(
            item for item in self.inventory["revision_publications"]
            if item["id"] == amendment["act_id"]
        )
        self.assertEqual(record["parent_act_id"], "fz-67-2002")
        self.assertEqual(record["text_status"], "not_archived")

    def test_all_15_operations_target_the_declared_67fz_articles(self):
        target = self.audit["target_act"]
        operations = self.audit["operations"]
        self.assertEqual(target["act_id"], "fz-67-2002")
        self.assertEqual(target["numbered_amendment_operations"], 15)
        self.assertEqual(len(operations), 15)
        articles = sorted({item["target_article"] for item in operations})
        self.assertEqual(
            articles,
            [17, 20, 27, 30, 35, 48, 50, 54, 58, 59, 63, 64, 67, 68, 69],
        )
        self.assertEqual(articles, target["affected_articles"])
        self.assertEqual([item["item"] for item in operations], list(range(1, 16)))

    def test_approved_consultant_and_garant_texts_are_not_mislabeled_as_official_binary(self):
        consultant = next(
            item for item in self.audit["sources"]
            if item["source_id"] == "consultant-130fz-full-text"
        )
        garant = next(
            item for item in self.audit["sources"]
            if item["source_id"] == "garant-130fz-full-text-crosscheck"
        )
        self.assertEqual(consultant["provider"], "consultant.ru")
        self.assertEqual(consultant["source_kind"], "permitted_legal_text_reference")
        self.assertIs(consultant["authenticated_official_binary"], False)
        self.assertTrue(consultant["limitations"])
        self.assertEqual(garant["provider"], "garant.ru")
        self.assertEqual(garant["source_kind"], "permitted_legal_text_reference")
        self.assertEqual(self.audit["amendment"]["official_binary_archive_status"], "not_archived")
        self.assertIs(self.audit["project_disposition"]["official_pdf_archived"], False)

    def test_transition_rules_distinguish_general_and_2028_effective_dates(self):
        effective = self.audit["effective_date_rules"]
        self.assertEqual(effective["article_6_part_1"]["effective_on"], "2026-05-02")
        self.assertEqual(
            effective["article_6_part_2"]["applies_to_provisions_from_67fz_articles"],
            self.audit["target_act"]["affected_articles"],
        )
        self.assertEqual(
            effective["article_5_part_2"]["delayed_target"],
            "67-FZ Article 58 points 11 and 12",
        )
        self.assertEqual(effective["article_5_part_2"]["application_after"], "2028-01-01")

    def test_impact_audit_does_not_upgrade_67fz_coverage(self):
        disposition = self.audit["project_disposition"]
        self.assertIs(disposition["operations_applied_to_article_modules"], False)
        self.assertIs(disposition["official_pdf_archived"], False)
        self.assertIs(disposition["stage_change"], False)
        self.assertEqual(disposition["coverage_stage_of_67fz"], "locator_recorded")

        coverage = next(
            item for item in self.coverage["acts"]
            if item["act_id"] == "fz-67-2002"
        )
        self.assertEqual(coverage["stage"], "locator_recorded")
        self.assertIsNone(coverage["official_text_artifact"])
        self.assertEqual(
            disposition["latest_known_67fz_amendment_remains"],
            "Федеральный закон от 26.07.2026 № 261-ФЗ",
        )


if __name__ == "__main__":
    unittest.main()
