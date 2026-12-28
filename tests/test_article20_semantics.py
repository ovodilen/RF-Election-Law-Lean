import csv
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article20SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article20Semantics", root)

    def test_all_twenty_seven_structural_provisions_have_semantic_addresses(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        provision_ids = (
            "article-20/paragraph-1",
            "article-20/paragraph-2",
            "article-20/paragraph-3",
            "article-20/paragraph-4",
            "article-20/paragraph-5",
            "article-20/paragraph-5.1",
            "article-20/paragraph-6",
            "article-20/paragraph-7",
            "article-20/paragraph-8",
            "article-20/paragraph-9",
            "article-20/paragraph-10",
            "article-20/paragraph-11",
            "article-20/paragraph-12",
            "article-20/paragraph-13",
            "article-20/paragraph-14",
            "article-20/paragraph-15",
            "article-20/paragraph-16",
            "article-20/paragraph-16.1",
            "article-20/paragraph-16.1.a",
            "article-20/paragraph-16.1.b",
            "article-20/paragraph-16.2",
            "article-20/paragraph-17",
            "article-20/paragraph-18",
            "article-20/paragraph-19",
            "article-20/paragraph-20",
            "article-20/paragraph-20.1",
            "article-20/paragraph-21",
        )
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article20_semantic_inventory_matches_structural_coverage", source
        )

    def test_each_active_legal_area_has_a_subject_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        declarations = (
            "article20Paragraph1Assessment",
            "article20Paragraph2ReferendumRole",
            "article20Paragraph3Assessment",
            "article20Paragraph4Assessment",
            "article20Paragraph4ReplyAssessment",
            "article20Paragraph4DecisionAssessment",
            "article20Paragraph4RespondentAssessment",
            "article20Paragraph5CommissionMaySubmit",
            "article20Paragraph5AgencyAssessment",
            "article20Paragraph5_1Assessment",
            "article20Paragraph6Assessment",
            "article20Paragraph7Assessment",
            "article20Paragraph8Assessment",
            "article20Paragraph9Status",
            "article20Paragraph10Assessment",
            "article20Paragraph11Assessment",
            "article20Paragraph12Assessment",
            "article20Paragraph13BindingAssessment",
            "article20Paragraph14Assessment",
            "article20Paragraph15Assessment",
            "article20Paragraph16Assessment",
            "article20Paragraph16_1Assessment",
            "article20Paragraph16_1RouteAssessment",
            "article20Paragraph16_1aAssessment",
            "article20Paragraph16_1bAssessment",
            "article20Paragraph16_2Assessment",
            "article20Paragraph17Assessment",
            "article20Paragraph18Assessment",
            "article20Paragraph19Assessment",
            "article20Paragraph19MaterialsAssessment",
            "article20Paragraph19ReplyAssessment",
            "article20Paragraph20Assessment",
            "article20Paragraph20_1Assessment",
            "article20Paragraph21Assessment",
        )
        for declaration in declarations:
            with self.subTest(declaration=declaration):
                self.assertIn(f"def {declaration}", source)

    def test_deadlines_and_temporal_boundaries_have_lean_proofs(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        theorems = (
            "article20_p4_five_day_reply_is_not_enough_when_vote_is_tomorrow",
            "article20_p4_reply_must_be_before_voting_day",
            "article20_p4_voting_day_and_next_day_are_immediate",
            "article20_p4_additional_check_decision_limit_is_ten_days",
            "article20_p16_no_assistance_need_is_not_a_breach",
            "article20_p162_assistance_duty_depends_on_concluded_agreement",
            "article20_p19_no_request_means_no_reply_deadline",
            "article20_p19_no_request_does_not_cancel_material_delivery_duty",
            "article20_p19_no_request_needs_no_reply_when_materials_are_provided",
            "article20_p51_warning_to_unlisted_recipient_is_outside_power",
            "article20_p201_requires_a_passport_or_replacement_document",
            "article20_p5_agency_must_act_immediately_on_voting_day",
            "article20_p5_agency_additional_check_has_ten_day_limit",
            "article20_p9_repeal_cutoff_is_after_may_2_2026",
            "article20_p130_transition_applies_to_referenda_after_cutoff",
            "article20_invalid_appointment_date_is_not_accepted",
            "article20_p161_snapshot_dates_are_january_or_july_first",
            "article20_p161_delivery_must_be_in_the_corresponding_month",
            "article20_p17_exactly_thirty_percent_does_not_trigger_duty",
            "article20_p17_duty_does_not_depend_on_an_individual_request",
            "article20_p17_thirty_point_zero_one_percent_triggers_duty",
            "article20_p201_requires_all_named_identity_fields",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_permissions_are_not_rewritten_as_duties_and_repeal_is_historical(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        for theorem in (
            "article20_p5_commission_power_is_not_a_duty",
            "article20_p5_no_submission_is_not_a_breach",
            "article20_p5_unknown_submission_to_unauthorized_recipient_is_unresolved",
            "article20_p5_submission_to_unauthorized_recipient_is_violated",
            "article20_p5_submission_outside_commission_competence_is_violated",
            "article20_p5_authorized_representation_is_compliant",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)
        self.assertIn("article20_p51_warning_is_discretionary", source)
        self.assertIn("article20_p20_not_using_portal_is_not_a_breach", source)
        self.assertIn("identityDocumentOrReplacementAvailable", source)
        self.assertIn("complaintAllegesViolationByCandidateAssociationOrInitiativeGroup", source)
        self.assertIn("| historicalRepeal", source)
        self.assertIn("article20_p9_repeal_transition_covers_referenda_as_well", source)

    def test_article20_p5_permission_record_matches_its_semantic_evidence(self):
        rules = [
            json.loads(line)
            for line in (ROOT / "results" / "article20-rules.jsonl").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        rule = next(
            item for item in rules
            if item["provision_id"] == "article-20/paragraph-5"
        )
        self.assertEqual(rule["rule_kind"], "power")
        self.assertIn("known non-exercise is not a breach", rule["formal_rule"]["rule"])
        self.assertIn("representationSubmitted", rule["formal_rule"]["inputs"])
        self.assertIn(
            "article20_p5_no_submission_is_not_a_breach",
            rule["lean"]["semantic_declarations"],
        )
        csv_text = (ROOT / "results" / "article20-rules.csv").read_text(
            encoding="utf-8-sig"
        )
        rows = list(csv.DictReader(csv_text.splitlines()))
        csv_rule = next(
            row for row in rows
            if row["provision_id"] == "article-20/paragraph-5"
        )
        self.assertEqual(
            json.loads(csv_rule["formal_rule"]),
            rule["formal_rule"],
        )

    def test_unknown_facts_are_not_silently_assumed_and_no_proof_holes_added(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        self.assertIn("| unresolved", self.read("RFElectionLaw/Semantics/Assessment.lean"))
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_article20_source_and_coverage_claims_are_conservative(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        docs = self.read("docs/ARTICLE20_SEMANTICS.md")
        coverage = self.read("data/coverage.json")
        self.assertIn("КонсультантПлюс", docs)
        self.assertIn("ГАРАНТ", docs)
        self.assertIn("не меняет", docs)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)

    def test_deadline_inputs_are_elapsed_days_not_remaining_days(self):
        source = self.read("RFElectionLaw/Article20Semantics.lean")
        self.assertIn("daysElapsedBeforeWrittenReply", source)
        self.assertIn("daysElapsedBeforeDecision", source)
        self.assertIn("inductive CommissionReceiptTime", source)
        self.assertIn("| ordinaryPeriod", source)
        self.assertNotIn("otherDuringCampaign", source)
        self.assertNotIn("federalElectionOrReferendumWork", source)
        self.assertNotIn("daysUntilWrittenReply", source)
        self.assertNotIn("daysUntilDecision", source)


if __name__ == "__main__":
    unittest.main()
