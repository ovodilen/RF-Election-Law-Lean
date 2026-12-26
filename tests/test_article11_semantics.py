import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article11EvidenceSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_reachable_from_default_root(self):
        root = self.read("RFElectionLaw.lean")
        self.assertIn("import RFElectionLaw.Article11Semantics", root)
        self.assertIn("import RFElectionLaw.Article11_1Executable", root)

    def test_paragraphs_1_and_2_keep_separate_source_inventories(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        for declaration in (
            "sourceCategoryAssessment",
            "sourceCategoryIsEnumerated",
            "article11Paragraph1ElectionSourceCategories",
            "article11Paragraph2ReferendumSourceCategories",
            "article11_p1_named_election_source_is_recognized",
            "article11_p2_named_referendum_source_is_recognized",
            "article11_p1_does_not_confuse_referendum_specific_source",
            "article11_p2_does_not_confuse_election_specific_source",
            "article11_p1_p2_unknown_source_classification_stays_unresolved",
        ):
            self.assertIn(declaration, source)

    def test_source_inventory_exclusion_is_not_reported_as_a_legal_breach(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        self.assertIn("else\n        .notApplicable", source)
        self.assertNotIn(
            "sourceCategoryAssessment (some .elections) "
            "(some .federalConstitutionalLawOnFederalReferendum) = .violated",
            source,
        )

    def test_paragraph_3_checks_campaign_scope_and_strict_effective_date(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        for declaration in (
            "paragraph3Assessment",
            "article11_p3_change_effective_before_election_appointment_applies",
            "article11_p3_change_effective_on_appointment_day_does_not_apply",
            "article11_p3_change_not_adopted_during_campaign_does_not_apply",
            "article11_p3_mismatched_campaign_type_does_not_apply",
            "article11_p3_federal_referendum_is_outside_paragraph_3",
            "article11_p3_unknown_adoption_or_effective_day_stays_unresolved",
            "article11_p3_unknown_event_or_basis_stays_unresolved",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_4_trigger_is_conditional_on_the_enumerated_body_mandate_and_law_gap(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        for declaration in (
            "Article11Paragraph4BodyKind",
            "paragraph4BodyIsCovered",
            "mandateHasEnded",
            "regionalLawNeedsFallback",
            "paragraph4Trigger",
            "article11_p4_subject_body_expired_mandate_and_absent_law_satisfy_fallback",
            "article11_p4_still_active_mandate_is_not_applicable",
            "article11_p4_unlisted_body_is_not_applicable",
            "article11_p4_existing_regional_law_defeats_fallback",
            "article11_p4_unknown_body_mandate_or_regional_law_stays_unresolved",
        ):
            self.assertIn(declaration, source)

    def test_paragraph_5_is_limited_to_subject_and_local_referenda(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        for declaration in (
            "paragraph5LevelIsCovered",
            "paragraph5Trigger",
            "article11_p5_subject_referendum_fallback_is_satisfied",
            "article11_p5_local_referendum_fallback_is_satisfied",
            "article11_p5_domain_contains_only_subject_and_local_referenda",
            "article11_p5_regional_law_that_still_applies_is_not_applicable",
            "article11_p5_unknown_referendum_level_or_law_stays_unresolved",
        ):
            self.assertIn(declaration, source)

    def test_judicial_fallback_is_limited_to_the_exact_invalidated_provisions(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        for declaration in (
            "sameNonEmptyProvisionSet",
            "fallbackScopeMatches",
            "courtInapplicableProvisionIds",
            "fallbackAppliedProvisionIds",
            "article11_p4_court_fallback_cannot_extend_to_other_regional_provisions",
            "article11_p4_court_fallback_requires_the_precise_court_invalidated_set",
            "article11_p5_court_fallback_cannot_extend_to_other_regional_provisions",
            "article11_p5_court_fallback_matches_the_exact_invalidated_set",
        ):
            self.assertIn(declaration, source)

    def test_presidential_decree_is_only_a_supplement_when_the_existing_basis_is_insufficient(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        self.assertIn("presidentialDecreeSupplementCondition", source)
        self.assertIn(
            "article11_p4_insufficient_basis_requires_decree_supplement_for_unregulated_part",
            source,
        )

    def test_old_bool_apis_and_article_11_1_engine_remain_separate(self):
        root = self.read("RFElectionLaw.lean")
        structural = self.read("RFElectionLaw/Article11.lean")
        fallback = self.read("RFElectionLaw/Article11Fallback.lean")
        article_11_1 = self.read("RFElectionLaw/Article11_1Executable.lean")
        self.assertIn("def article11Paragraph3Applies", structural)
        self.assertIn("def article11Paragraph4Applies", fallback)
        self.assertIn("def article11Paragraph5Applies", fallback)
        self.assertIn("namespace RFElectionLaw.Article11_1Executable", article_11_1)
        self.assertIn("import RFElectionLaw.Article11_1Executable", root)

    def test_source_authentication_and_coverage_limits_are_preserved(self):
        source = self.read("RFElectionLaw/Article11Semantics.lean")
        docs = self.read("docs/ARTICLE11_SEMANTICS.md")
        coverage = self.read("data/coverage.json")
        self.assertIn("ConsultantPlus", source)
        self.assertIn("HTTP", docs)
        self.assertIn("не удостоверяет", docs)
        self.assertIn('"act_id": "fz-67-2002"', coverage)
        self.assertIn('"stage": "locator_recorded"', coverage)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
