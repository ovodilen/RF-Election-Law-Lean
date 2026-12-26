import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article17VotingProcedureLinksTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_link_module_is_imported_and_all_source_modules_are_dependencies(self):
        root = self.read("RFElectionLaw.lean")
        module = self.read("RFElectionLaw/Article17VotingProcedureLinks.lean")
        self.assertIn("import RFElectionLaw.Article17VotingProcedureLinks", root)
        for dependency in (
            "import RFElectionLaw.Article17Semantics",
            "import RFElectionLaw.Article64Semantics",
            "import RFElectionLaw.Article65Semantics",
            "import RFElectionLaw.Article66Semantics",
        ):
            self.assertIn(dependency, module)

    def test_article64_16_is_a_computed_input_to_article17_4_and_17_17(self):
        module = self.read("RFElectionLaw/Article17VotingProcedureLinks.lean")
        for marker in (
            "article64Paragraph16LocationRouteAvailable",
            "article64Paragraph16RouteComplianceFact",
            "article64_invalid_regional_exception_does_not_disable_paragraph16",
            "article17Paragraph4AssessmentWithArticle64",
            "article17Paragraph17FirstBranchAssessmentWithArticle64",
            "article17Paragraph17SecondBranchAssessmentWithArticle64",
            "article17_p4_consumes_the_actual_article64_application_result",
            "article17_p17_branch_choice_is_derived_from_article64_law",
        ):
            self.assertIn(marker, module)
        self.assertIn("applicationSubmitted := some false", module)
        self.assertIn("regionalLawProvidesArticle65Paragraph2EarlyVoting := some false", module)
        self.assertIn("eventAppointedAfter15May2024", module)
        self.assertIn("eventAppointedAfter29May2023 := none", module)
        self.assertIn("special_detention_revision_has_both_transition_boundaries", module)
        self.assertIn("special_detention_revision_date_inputs_are_exhaustive", module)
        self.assertIn("identityDocumentPresented := some false", module)

    def test_all_three_detention_routes_feed_article17_17_2(self):
        module = self.read("RFElectionLaw/Article17VotingProcedureLinks.lean")
        article65 = self.read("RFElectionLaw/Article65Semantics.lean")
        article66 = self.read("RFElectionLaw/Article66Semantics.lean")
        for marker in (
            "article17Article64Paragraph17LinkAssessment",
            "article17Article65Paragraph17LinkAssessment",
            "article17Article66Paragraph19LinkAssessment",
            "article17SpecialDetentionCrossArticleAssessment",
            "article17_p17_2_links_all_three_special_detention_routes",
            "article17_p17_2_is_not_triggered_without_any_special_route",
            "article17_p17_2_unknown_route_facts_remain_unresolved",
            "special_detention_revision_has_both_transition_boundaries",
            "article17_p17_2_respects_the_special_route_transition_dates",
        ):
            self.assertIn(marker, module)
        self.assertIn("article65ScopedDetentionRouteAssessment", article65)
        self.assertIn("article66PreTrialDetentionVotingAssessment", article66)
        self.assertIn("article66_paragraph19_requires_scope_detainee_decision_and_cec_procedure", article66)
        self.assertIn("article65_paragraph17_is_scoped_to_article10_dates_or_regional_referendum", article65)
        for source in (module, article65, article66):
            self.assertNotIn("sorry", source)
            self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
