import csv
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from export_article16_rules import export_rules, load_rules


class Article16RulesTests(unittest.TestCase):
    def test_all_twelve_paragraphs_and_separate_9_1_are_recorded_in_order(self):
        rules = load_rules()
        expected = (
            [f"article-16/paragraph-{number}" for number in range(1, 10)]
            + ["article-16/paragraph-9.1"]
            + [f"article-16/paragraph-{number}" for number in range(10, 13)]
        )
        self.assertEqual(len(rules), 13)
        self.assertEqual([rule["provision_id"] for rule in rules], expected)
        self.assertTrue(all(rule["quote"].strip() for rule in rules))
        self.assertEqual(rules[9]["rule_id"], "fz-67-2002-art16-p9_1")

    def test_source_identity_and_secondary_cross_check_are_explicit(self):
        rules = load_rules()
        for rule in rules:
            source = rule["source"]
            cross_check = rule["current_text_cross_check"]
            self.assertEqual(
                source["sha256"],
                "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba",
            )
            self.assertEqual(source["edition_date_reported"], "2026-07-26")
            self.assertEqual(source["transport_security"], "unencrypted_http")
            self.assertIs(source["server_authenticated_by_tls"], False)
            self.assertIsNone(source["source_path"])
            self.assertEqual(cross_check["status"], "secondary_reference_cross_check_only")
            self.assertEqual(cross_check["checked_on"], "2026-12-11")

    def test_paragraph_2_preserves_federal_city_authority_exception_and_forced_migrant_basis(self):
        rule = load_rules()[1]
        formal = rule["formal_rule"]
        self.assertIn("only in a case provided for by that federal city's law", formal["authoritySelection"])
        self.assertIn("for a forced migrant, temporary stay", formal["ground"])

    def test_paragraph_5_preserves_monthly_frequency_recipients_and_all_personal_data_fields(self):
        rule = load_rules()[4]
        formal = rule["formal_rule"]
        self.assertIn("submittedAtLeastOncePerMonth", formal["inputs"])
        self.assertEqual(
            len(formal["requiredPersonalData"]),
            13,
        )
        self.assertEqual(
            formal["recipients"],
            [
                "Central Election Commission",
                "head of the local administration",
                "head of the federal-city territorial executive authority only where federal-city law provides that route and the authority corresponds to the reporting body's location",
                "Central Election Commission and head of the local administration",
                "Central Election Commission and the federal-city territorial executive authority subject to both federal-city conditions",
            ],
        )
        self.assertIn(
            "federalCitySubjectLawProvidesTerritorialExecutiveAuthority",
            formal["inputs"],
        )
        self.assertIn(
            "federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation",
            formal["inputs"],
        )
        self.assertEqual(
            formal["recipientConditions"]["federalCityTerritorialExecutiveAuthority"],
            [
                "provided by the law of the federal city",
                "selected for the reporting body's location",
            ],
        )
        self.assertIn("identityDocumentNumber", formal["requiredPersonalData"])

    def test_paragraphs_7_and_9_keep_distinct_three_month_and_one_month_cycles(self):
        p7 = load_rules()[6]["formal_rule"]
        p9 = load_rules()[8]["formal_rule"]
        self.assertIn("submittedAtLeastOnceEveryThreeMonths", p7["inputs"])
        self.assertIn("submittedAtLeastOncePerMonth", p9["inputs"])
        self.assertIn("sentToSubjectElectionCommission", p9["inputs"])

    def test_paragraph_9_1_is_a_separate_delegated_procedure(self):
        rule = load_rules()[9]
        self.assertIn("согласованию", rule["quote"])
        self.assertIn("procedureEstablishedByCentralElectionCommission", rule["formal_rule"]["inputs"])
        self.assertIn("agreedWithFederalExecutiveInteriorPolicyAuthority", rule["formal_rule"]["inputs"])
        self.assertIn("14.03.2022 № 60-ФЗ", rule["source"]["article_specific_revision_notes"][0])

    def test_paragraph_10_preserves_both_snapshot_dates_and_all_four_scopes(self):
        formal = load_rules()[10]["formal_rule"]
        self.assertEqual(formal["snapshotDates"], ["1 January", "1 July"])
        self.assertEqual(
            formal["geographicScopes"],
            [
                "municipality",
                "constituent entity",
                "Russian Federation",
                "outside Russian Federation",
            ],
        )
        self.assertIn("usesGASVybory", formal["inputs"])

    def test_paragraph_12_preserves_all_individual_data_rights(self):
        formal = load_rules()[12]["formal_rule"]
        self.assertEqual(len(formal["rights"]), 5)
        self.assertTrue(any("machine-readable" in right for right in formal["rights"]))
        self.assertTrue(any("correction" in right for right in formal["rights"]))
        self.assertTrue(any("to whom" in right for right in formal["rights"]))

    def test_all_recorded_lean_declarations_exist(self):
        lean = (ROOT / "RFElectionLaw" / "Article16.lean").read_text(
            encoding="utf-8"
        )
        for rule in load_rules():
            for declaration in rule["lean"]["declarations"]:
                self.assertIn(declaration, lean)

    def test_derived_csv_and_summary_match_the_canonical_jsonl(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            (root / "results").mkdir()
            (root / "results" / "article16-rules.jsonl").write_text(
                (ROOT / "results" / "article16-rules.jsonl").read_text(
                    encoding="utf-8"
                ),
                encoding="utf-8",
            )
            summary = export_rules(root)
            with (root / "results" / "article16-rules.csv").open(
                encoding="utf-8-sig", newline=""
            ) as handle:
                rows = list(csv.DictReader(handle))
            self.assertEqual(len(rows), 13)
            self.assertEqual(summary["rule_count"], 13)
            self.assertEqual(
                summary["status_counts"]["provisional_formalization"], 13
            )
            self.assertEqual(summary["lean_declaration_references"], 67)
            self.assertTrue(
                any("federal-city territorial executive recipient" in item
                    for item in summary["limitations"])
            )
            self.assertFalse(summary["source_authenticated_by_tls"])
            self.assertEqual(summary["repository_copy_file_count"], 1)
            self.assertEqual(
                summary["repository_copy"]["path"],
                "sources/user-provided/2026-12-11/fz-67-2002.mht",
            )
            self.assertEqual(
                summary["repository_copy"]["sha256"],
                "47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba",
            )
            self.assertFalse(summary["repository_copy"]["server_authenticated_by_tls"])
            self.assertEqual(summary["archived_source_file_count"], 0)
            self.assertEqual(
                summary["coverage_effect"], "none; 67-FZ remains locator_recorded"
            )


if __name__ == "__main__":
    unittest.main()
