import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article37SemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article37Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article37.lean")
        semantics = self.read("RFElectionLaw/Article37Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article37SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 32)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article37_semantic_inventory_matches_structural_coverage", semantics)

    def test_repealed_paragraph_14_is_history_only(self):
        structural = self.read("RFElectionLaw/Article37.lean")
        source = self.read("RFElectionLaw/Article37Semantics.lean")
        self.assertEqual(structural.count("status := .repealed"), 1)
        self.assertIn("article37ProvisionIsRepealed", source)
        self.assertIn("article37ProvisionHasNoRules", source)
        self.assertIn("article37_repealed_paragraph_14_has_no_current_rule", source)

    def test_quota_formulas_and_thresholds_are_explicit(self):
        source = self.read("RFElectionLaw/Article37Semantics.lean")
        for evaluator in (
            "article37BaseQuotaAssessment",
            "article37SeniorOfficialSelfNominationQuotaAssessment",
            "article37ThreePercentSingleMemberQuotaAssessment",
            "article37ThreePercentMultiMemberQuotaAssessment",
            "article37OtherMultiMemberQuotaAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)
        for theorem in (
            "article37_paragraph_1_quota_rates_and_minima",
            "article37_paragraph_1_1_quota_is_between_half_and_two_percent",
            "article37_paragraph_1_2_three_percent_and_sixty_signature_floor",
            "article37_paragraph_2_half_percent_divided_by_mandates_and_ten_minimum",
        ):
            with self.subTest(theorem=theorem):
                self.assertIn(theorem, source)

    def test_collection_conduct_and_23p_distinction_are_explicit(self):
        source = self.read("RFElectionLaw/Article37Semantics.lean")
        self.assertIn("article37CollectionConductAssessment", source)
        self.assertIn("article37_constitutional_court_23p_same_building_alone_is_not_enough", source)
        self.assertIn("sameBuildingWithoutTargetedUse", source)
        self.assertIn("sameBuildingWithTargetedUse", source)

    def test_collector_voter_and_sheet_certification_rules_are_explicit(self):
        source = self.read("RFElectionLaw/Article37Semantics.lean")
        for evaluator in (
            "article37CollectorAssessment",
            "article37SignatureSheetFrameworkAssessment",
            "article37CandidateDisclosureAssessment",
            "article37SpecialAccountDisclosureAssessment",
            "article37VoterEntryAssessment",
            "article37CollectorCertificationAssessment",
            "article37FinalSheetCertificationAssessment",
            "article37CollectionProtocolAssessment",
            "article37SubmissionPackageAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_portal_and_municipal_support_rules_are_explicit(self):
        source = self.read("RFElectionLaw/Article37Semantics.lean")
        for evaluator in (
            "article37PortalSignatureQuotaAssessment",
            "article37PortalCommonRulesAssessment",
            "article37PortalElectorInformationAssessment",
            "article37PortalSupporterDataAssessment",
            "article37PortalCollectionStartAssessment",
            "article37PortalExclusionAssessment",
            "article37PortalProtocolDisclosureAssessment",
            "article37PortalProcedureAssessment",
            "article37MunicipalSupportApplicabilityAssessment",
            "article37MunicipalSupportSheetAssessment",
            "article37MunicipalSupportSubmissionAssessment",
            "article37MunicipalSupportVerificationAssessment",
        ):
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_unknown_facts_and_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article37Semantics.lean")
        docs = self.read("docs/ARTICLE37_SEMANTICS.md")
        self.assertIn("= .unresolved", source)
        self.assertIn("ConsultantPlus", source)
        self.assertIn("GARANT", source)
        self.assertIn("23-P", source)
        self.assertIn("26 July 2026", docs)
        self.assertIn("rounding", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
