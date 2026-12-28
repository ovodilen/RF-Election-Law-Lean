import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article17ExecutableSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article17Semantics", root)

    def test_all_structural_provisions_have_stable_semantic_addresses(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        provision_ids = (
            "article-17/paragraph-1",
            "article-17/paragraph-2",
            "article-17/paragraph-3",
            "article-17/paragraph-4",
            "article-17/paragraph-5",
            "article-17/paragraph-6",
            "article-17/paragraph-7",
            "article-17/paragraph-7.1",
            "article-17/paragraph-8",
            "article-17/paragraph-9",
            "article-17/paragraph-10",
            "article-17/paragraph-11",
            "article-17/paragraph-12",
            "article-17/paragraph-13",
            "article-17/paragraph-14",
            "article-17/paragraph-15",
            "article-17/paragraph-15.1",
            "article-17/paragraph-15.2",
            "article-17/paragraph-16",
            "article-17/paragraph-17",
            "article-17/paragraph-17.1",
            "article-17/paragraph-17.2",
            "article-17/paragraph-18",
            "article-17/paragraph-19",
        )
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn("article17_semantic_inventory_matches_structural_coverage", source)
        self.assertIn("article17_active_semantics_exclude_repealed_paragraph", source)

    def test_each_active_provision_has_a_clause_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        declarations = (
            "article17Paragraph1Assessment",
            "article17Paragraph2Assessment",
            "article17Paragraph3Assessment",
            "article17Paragraph4Assessment",
            "article17Paragraph5Assessment",
            "article17Paragraph6Assessment",
            "article17Paragraph7Assessment",
            "article17Paragraph7_1Assessment",
            "article17Paragraph8Assessment",
            "article17Paragraph9Assessment",
            "article17Paragraph10Assessment",
            "article17Paragraph10DuplicateCorrectionAssessment",
            "article17Paragraph11Assessment",
            "article17Paragraph12Assessment",
            "article17Paragraph13Assessment",
            "article17Paragraph14Assessment",
            "article17Paragraph15Assessment",
            "article17Paragraph15_1Assessment",
            "article17Paragraph15_2Assessment",
            "article17Paragraph16CorrectionAssessment",
            "article17Paragraph16AppealAssessment",
            "article17Paragraph16RemovalAssessment",
            "article17Paragraph16NoticeAssessment",
            "article17Paragraph17FirstBranchAssessment",
            "article17Paragraph17SecondBranchAssessment",
            "article17Paragraph17TransferAssessment",
            "article17Paragraph17NoRegistrationAssessment",
            "article17Paragraph17_2Assessment",
            "article17Paragraph18Assessment",
            "article17Paragraph19Assessment",
        )
        for declaration in declarations:
            with self.subTest(declaration=declaration):
                self.assertIn(f"def {declaration}", source)

    def test_article17_p8_checks_citizenship_suffrage_and_application_mode(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        for declaration in (
            "article17_permission_unknown_action_without_trigger_stays_unresolved",
            "article17_permission_known_nonexercise_is_not_applicable",
            "article17_p8_foreign_citizen_cannot_use_overseas_list_permission",
            "article17_p8_applicant_without_active_right_cannot_use_permission",
            "article17_p8_unknown_citizenship_stays_unresolved",
            "article17_p8_unknown_active_right_stays_unresolved",
            "article17_p8_written_application_before_voting_permits_list",
            "article17_p8_oral_application_on_voting_day_requires_appearance",
            "article17_p8_oral_application_on_voting_day_after_appearance_permits_list",
        ):
            with self.subTest(declaration=declaration):
                self.assertIn(f"theorem {declaration}", source)
        p8_start = source.index("structure Paragraph8Case")
        p8_end = source.index("def article17Paragraph8Assessment", p8_start)
        paragraph8_case = source[p8_start:p8_end]
        self.assertIn("isRussianCitizen : Option Bool", paragraph8_case)
        self.assertIn("hasActiveRight : Option Bool", paragraph8_case)

    def test_article17_p8_rule_record_preserves_citizenship_and_active_suffrage(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article17-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        rule = next(
            item for item in rules
            if item["provision_id"] == "article-17/paragraph-8"
        )
        formal = rule["formal_rule"]
        self.assertIn("isRussianCitizen", formal["inputs"])
        self.assertIn("hasActiveRight", formal["inputs"])
        self.assertIn(
            "applicant is a citizen of the Russian Federation",
            formal["conditions"],
        )
        self.assertIn(
            "applicant has active suffrage on voting day (Article 17(2))",
            formal["conditions"],
        )
        self.assertEqual(
            rule["lean"]["semantic_module"],
            "RFElectionLaw.Article17Semantics",
        )
        self.assertIn(
            "article17_p8_foreign_citizen_cannot_use_overseas_list_permission",
            rule["lean"]["semantic_declarations"],
        )
        self.assertIn("граждан Российской Федерации", rule["quote"])

    def test_numeric_deadlines_and_transition_scope_are_explicit(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        for theorem in (
            "article17_p10_exactly_one_precinct_is_permitted",
            "article17_p10_two_precinct_lists_at_transfer_are_a_breach",
            "article17_p10_detected_duplicate_must_be_corrected_before_transfer",
            "article17_p10_other_campaign_does_not_trigger_duplicate_correction",
            "article17_p11_patronymic_is_an_enumerated_list_field",
            "article17_p13_ten_day_boundary_is_inclusive",
            "article17_p16_voting_day_two_hour_boundary_is_inclusive",
            "article17_p18_prohibits_change_after_both_events",
            "article17_p18_does_not_trigger_before_counting_begins",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)
        self.assertIn("article17Paragraph6CurrentWordingApplies", source)
        self.assertIn("appointedAfter2May2026", source)
        self.assertIn("article17_p16_no_application_does_not_trigger_review_duty", source)
        self.assertIn("article17_p16_ineligible_applicant_may_be_rejected_with_reasons", source)
        self.assertIn("article17_p16_ineligible_applicant_must_not_be_added", source)
        self.assertIn(
            "article17_p17_first_branch_inclusion_requires_commission_decision", source
        )
        self.assertIn(
            "article17_p17_second_branch_inclusion_requires_commission_decision", source
        )

    def test_unknowns_and_permissions_are_not_collapsed_into_duties(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        self.assertIn("| unresolved", source)
        self.assertIn("| notApplicable", source)
        self.assertIn("permissionAssessment", source)
        self.assertIn("usedGasVybory", source)
        self.assertIn("gasVyboryUsedForTransmission", source)
        self.assertIn("routedToTerritorialCommission", source)
        self.assertIn("routedToDistrictCommission", source)
        self.assertIn("routedToPrecinctCommission", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_two_gas_vybory_references_are_not_misread_as_exclusive_requirements(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        self.assertIn(
            "article17_p7_gas_vybory_is_not_a_condition_for_every_list", source
        )
        self.assertIn(
            "article17_p17_gas_vybory_is_a_permitted_channel_not_an_exclusive_condition",
            source,
        )

    def test_source_revision_and_authentication_limits_are_preserved(self):
        source = self.read("RFElectionLaw/Article17Semantics.lean")
        coverage = self.read("data/coverage.json")
        self.assertIn("Federal Law No. 130-FZ of 2 May 2026", source)
        self.assertIn("does not promote data/coverage.json", source)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
