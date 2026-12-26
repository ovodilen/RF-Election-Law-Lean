import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article18SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article18Semantics", root)

    def test_semantic_inventory_matches_all_structural_provisions(self):
        source = self.read("RFElectionLaw/Article18Semantics.lean")
        expected = (
            "article-18/paragraph-1",
            "article-18/paragraph-2",
            "article-18/paragraph-3",
            "article-18/paragraph-3.1",
            "article-18/paragraph-4",
            "article-18/paragraph-4.a",
            "article-18/paragraph-4.b",
            "article-18/paragraph-4.c",
            "article-18/paragraph-5",
            "article-18/paragraph-6",
            "article-18/paragraph-7",
            "article-18/paragraph-7.1",
            "article-18/paragraph-7.2",
            "article-18/paragraph-8",
        )
        for provision_id in expected:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn("article18_semantic_inventory_matches_structural_coverage", source)
        self.assertIn("| .p6 => .repealed", source)

    def test_each_active_operational_rule_has_an_executable_assessment(self):
        source = self.read("RFElectionLaw/Article18Semantics.lean")
        declarations = (
            "article18Paragraph1Assessment",
            "article18Paragraph2Assessment",
            "article18Paragraph3Assessment",
            "article18Paragraph3_1Assessment",
            "article18Paragraph4aSingleMemberAssessment",
            "article18Paragraph4aMultiMemberAssessment",
            "article18Paragraph4bAssessment",
            "article18Paragraph4cAssessment",
            "article18Paragraph5Assessment",
            "article18Paragraph7Assessment",
            "article18Paragraph7_1Assessment",
            "article18Paragraph7_2Assessment",
            "article18Paragraph8Assessment",
        )
        for declaration in declarations:
            with self.subTest(declaration=declaration):
                self.assertIn(f"def {declaration}", source)

    def test_exact_arithmetic_and_statutory_exceptions_are_explicit(self):
        source = self.read("RFElectionLaw/Article18Semantics.lean")
        for marker in (
            "100 * article18NatDistance",
            "averageNorm * allowedPercent",
            "averageNorm * mandates",
            "remoteAreaQualifiesUnderSubjectLaw",
            "compactIndigenousTerritoryDesignatedBySubjectLaw",
            "subjectLawAuthorizesFortyPercentIndigenousDeviation",
            "subjectLawAuthorizesDeviationAboveGeneralLimit",
            "municipalFragmentTwentyPercentExceptionApplies",
            "autonomousOkrugWholeTerritoryExceptionApplies",
            "federalElectionHasStatutoryOneDistrictPerSubjectRequirement",
            "article18_p4a_multi_member_tolerance_is_based_on_one_average_norm",
        ):
            with self.subTest(marker=marker):
                self.assertIn(marker, source)
        self.assertNotIn("Float", source)
        self.assertNotIn("toFloat", source)

    def test_calendar_month_deadlines_are_not_replaced_by_fixed_day_counts(self):
        source = self.read("RFElectionLaw/Article18Semantics.lean")
        self.assertIn("organizingCommissionApprovedWithinOneCalendarMonthAfterDeadline", source)
        self.assertIn("representativeBodyCompletedChangesAtLeastNineCalendarMonthsBeforeVoting", source)
        self.assertIn("commissionCompletedChangesWithin30DaysAfterMissedDeadline", source)
        self.assertIn("rather than 270 days", source)
        self.assertNotIn("270 *", source)
        self.assertNotIn("days := 270", source)

    def test_strict_thresholds_and_unknown_facts_have_lean_regressions(self):
        source = self.read("RFElectionLaw/Article18Semantics.lean")
        theorems = (
            "article18_p2_default_scheme_term_is_ten_years",
            "article18_p2_requires_commission_determination_and_competent_body_approval",
            "article18_p3_missing_failure_fact_is_unresolved",
            "article18_p4a_single_member_ten_percent_boundary_is_exact",
            "article18_p4a_municipal_fragment_exception_is_twenty_percent",
            "article18_p4a_multi_member_tolerance_is_based_on_one_average_norm",
            "article18_p4a_forty_percent_exception_requires_designation",
            "article18_p4b_forty_percent_cap_requires_both_territory_and_authorizing_law",
            "article18_p4a_unknown_exception_is_not_assumed",
            "article18_p4c_noncontiguous_non_enclave_is_prohibited",
            "article18_p72_twenty_percent_threshold_is_strict",
            "article18_p72_remote_threshold_is_strictly_forty_percent",
            "article18_p71_representative_body_approval_requires_commission_proposal",
            "article18_p72_more_than_half_districts_test_is_strict",
            "article18_p72_neighbouring_district_changes_must_be_caused_and_compliant",
            "article18_p72_new_scheme_is_required_when_more_than_half_need_change",
            "article18_p8_five_mandate_boundary_and_both_exceptions",
            "article18_unknown_legal_facts_remain_unresolved",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_source_and_coverage_claims_remain_conservative(self):
        source = self.read("RFElectionLaw/Article18Semantics.lean")
        docs = self.read("docs/ARTICLE18_SEMANTICS.md")
        coverage = self.read("data/coverage.json")
        self.assertIn("ConsultantPlus", docs)
        self.assertIn("ГАРАНТ", docs)
        self.assertIn("does not authenticate", docs)
        self.assertIn("does not advance", docs)
        self.assertIn("unauthenticated HTTP copy", source)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
