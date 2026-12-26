import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article21SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_semantics_module_is_in_default_lean_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article21Semantics", root)

    def test_all_twenty_eight_provisions_have_stable_semantic_addresses(self):
        source = self.read("RFElectionLaw/Article21Semantics.lean")
        provision_ids = (
            "article-21/paragraph-1",
            "article-21/paragraph-2",
            "article-21/paragraph-3",
            "article-21/paragraph-4",
            "article-21/paragraph-5",
            "article-21/paragraph-6",
            "article-21/paragraph-7",
            "article-21/paragraph-8",
            "article-21/paragraph-9",
            "article-21/paragraph-9.a",
            "article-21/paragraph-9.b",
            "article-21/paragraph-9.v",
            "article-21/paragraph-9.g",
            "article-21/paragraph-9.d",
            "article-21/paragraph-9.e",
            "article-21/paragraph-9.zh",
            "article-21/paragraph-9.z",
            "article-21/paragraph-9.i",
            "article-21/paragraph-9.k",
            "article-21/paragraph-9.l",
            "article-21/paragraph-10",
            "article-21/paragraph-10.1",
            "article-21/paragraph-11",
            "article-21/paragraph-12",
            "article-21/paragraph-12.1",
            "article-21/paragraph-13",
            "article-21/paragraph-14",
            "article-21/paragraph-15",
        )
        self.assertEqual(len(provision_ids), 28)
        for provision_id in provision_ids:
            with self.subTest(provision_id=provision_id):
                self.assertIn(provision_id, source)
        self.assertIn(
            "article21_semantic_inventory_matches_structural_coverage", source
        )

    def test_every_provision_has_a_clause_specific_evaluator(self):
        source = self.read("RFElectionLaw/Article21Semantics.lean")
        declarations = (
            "article21Paragraph1Assessment",
            "article21Paragraph2Assessment",
            "article21Paragraph3Assessment",
            "article21Paragraph4Assessment",
            "article21Paragraph5Assessment",
            "article21Paragraph6Assessment",
            "article21Paragraph7Assessment",
            "article21Paragraph8Assessment",
            "article21Paragraph9aAssessment",
            "article21Paragraph9bAssessment",
            "article21Paragraph9vAssessment",
            "article21Paragraph9gAssessment",
            "article21Paragraph9dAssessment",
            "article21Paragraph9eAssessment",
            "article21Paragraph9zhAssessment",
            "article21Paragraph9zAssessment",
            "article21Paragraph9iAssessment",
            "article21Paragraph9kAssessment",
            "article21Paragraph9lAssessment",
            "article21Paragraph10Assessment",
            "article21Paragraph10_1Assessment",
            "article21Paragraph11Assessment",
            "article21Paragraph12Assessment",
            "article21Paragraph12_1Assessment",
            "article21Paragraph13Assessment",
            "article21Paragraph14Assessment",
            "article21Paragraph15Assessment",
        )
        for declaration in declarations:
            with self.subTest(declaration=declaration):
                self.assertIn(f"def {declaration}", source)

    def test_legal_powers_are_not_rewritten_as_unconditional_duties(self):
        source = self.read("RFElectionLaw/Article21Semantics.lean")
        theorems = (
            "article21_p3_five_year_term_is_exact",
            "article21_p3_extension_only_when_cec_organizes_campaign",
            "article21_p4_exact_fifteen_member_composition",
            "article21_p4_rejects_two_duma_representatives_from_one_association",
            "article21_p5_requires_education_for_all_fifteen_members",
            "article21_p7_chair_age_boundary_is_thirty",
            "article21_p9b_procurement_is_limited_to_federal_campaigns",
            "article21_p9d_special_commission_funding_is_conditional",
            "article21_p9zh_international_cooperation_is_not_an_unconditional_duty",
            "article21_p9k_requires_reasoned_decision_on_covered_complaint",
            "article21_p9z_qualifying_report_must_be_heard",
            "article21_p9z_no_report_is_not_applicable",
            "article21_p9z_unrelated_report_does_not_trigger_hearing_duty",
            "article21_p9z_unknown_trigger_or_hearing_stays_unresolved",
            "article21_p10_is_not_triggered_by_unrelated_complaint",
            "article21_p10_requires_article75_paragraph7_procedure",
            "article21_p10_1_is_permission_not_a_duty_to_file",
            "article21_p10_1_illegal_materials_and_information_are_alternatives",
            "article21_p11_wage_powers_require_appropriations",
            "article21_p13_instruction_is_optional_but_binding_when_issued",
            "article21_unknown_facts_remain_unresolved",
        )
        for theorem in theorems:
            with self.subTest(theorem=theorem):
                self.assertIn(f"theorem {theorem}", source)

    def test_all_semantic_nodes_have_force_and_source_anchor(self):
        source = self.read("RFElectionLaw/Article21Semantics.lean")
        self.assertIn("def provisionForces", source)
        self.assertIn("def provisionQuoteAnchor", source)
        self.assertIn("every_article21_provision_has_a_legal_force", source)
        self.assertIn("every_article21_provision_has_a_source_anchor", source)
        self.assertIn("dumaAssociationIdentifiers : List (Option String)", source)
        self.assertIn("illegalCampaignMaterialsMadeOrDistributed", source)
        self.assertIn("illegalElectionOrReferendumInformationDistributed", source)
        self.assertIn("complaintAllegesViolationOfElectoralOrReferendumRight", source)
        self.assertNotIn("violatesElectoralOrReferendumRight", source)
        self.assertIn("| unresolved", self.read("RFElectionLaw/Article19Semantics.lean"))
        self.assertIn("| notApplicable", self.read("RFElectionLaw/Article19Semantics.lean"))
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)

    def test_current_edition_and_source_authentication_limit_are_explicit(self):
        source = self.read("RFElectionLaw/Article21Semantics.lean")
        self.assertIn("edition dated 26 July 2026", source)
        self.assertIn("does not authenticate that export", source)
        coverage = self.read("data/coverage.json")
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)


if __name__ == "__main__":
    unittest.main()
