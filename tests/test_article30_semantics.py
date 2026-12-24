import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class Article30SubjectSemanticsTests(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_module_is_imported_by_default_root(self):
        self.assertIn(
            "import RFElectionLaw.Article30Semantics",
            self.read("RFElectionLaw.lean"),
        )

    def test_all_structural_addresses_are_semantically_addressed(self):
        structural = self.read("RFElectionLaw/Article30.lean")
        semantics = self.read("RFElectionLaw/Article30Semantics.lean")
        structural_match = re.search(
            r"expectedProvisionIds := \[(.*?)\],\s*provisions :=",
            structural,
            re.DOTALL,
        )
        semantic_match = re.search(
            r"def article30SemanticProvisionIds\s*:\s*List String :=\s*\[(.*?)\n\s*\]",
            semantics,
            re.DOTALL,
        )
        self.assertIsNotNone(structural_match)
        self.assertIsNotNone(semantic_match)
        structural_ids = re.findall(r'"([^"]+)"', structural_match.group(1))
        semantic_ids = re.findall(r'"([^"]+)"', semantic_match.group(1))
        self.assertEqual(len(structural_ids), 45)
        self.assertEqual(semantic_ids, structural_ids)
        self.assertIn("article30_semantic_inventory_matches_structural_coverage", semantics)

    def test_repealed_media_subparagraphs_are_not_current_rules(self):
        source = self.read("RFElectionLaw/Article30Semantics.lean")
        structural = self.read("RFElectionLaw/Article30.lean")
        self.assertEqual(structural.count("status := .repealed"), 2)
        self.assertIn("article30ProvisionIsRepealed", source)
        self.assertIn("article30ProvisionHasNoRules", source)
        self.assertIn("article30_repealed_subparagraphs_have_no_current_rules", source)

    def test_major_paragraphs_have_executable_assessments(self):
        source = self.read("RFElectionLaw/Article30Semantics.lean")
        evaluators = (
            "article30Paragraph1AccessAssessment",
            "article30Paragraph2DisclosureAssessment",
            "article30Paragraph2_1WebsiteAssessment",
            "article30Paragraph3PresenceAssessment",
            "article30AppointerAssessment",
            "article30ObserverEligibilityAssessment",
            "article30DailyObserverCountsAllowed",
            "article30ObserverDailyLimitAssessment",
            "article30Paragraph5SpecialPrecinctAccessAssessment",
            "article30Paragraph6PresenceAssessment",
            "article30ObserverDirectionAssessment",
            "article30ObserverListAssessment",
            "article30DirectionPresentationAssessment",
            "article30ObserverRightsAssessment",
            "article30ObserverConductAssessment",
            "article30MediaParagraph1_1MeetingAccessAssessment",
            "article30MediaSpecialAccessAssessment",
            "article30MediaProtocolRightAssessment",
            "article30MediaCampaignEventRightAssessment",
            "article30MediaPollingRoomAssessment",
            "article30MediaAccreditationApplicationAssessment",
            "article30CopyCertificationAssessment",
            "article30InternationalObserverAssessment",
            "article30PhotoVideoSafeguardsAssessment",
            "article30MilitaryPrecinctRecordingAssessment",
        )
        for evaluator in evaluators:
            with self.subTest(evaluator=evaluator):
                self.assertIn("def " + evaluator, source)

    def test_130fz_transition_and_constitutional_order_are_explicit(self):
        source = self.read("RFElectionLaw/Article30Semantics.lean")
        self.assertIn("subjectActiveElectoralRight", source)
        self.assertIn("subjectRightToParticipateInReferendum", source)
        self.assertIn("article30_subject_contests_require_both_electoral_and_referendum_rights", source)
        self.assertIn("article30_federal_referendum_has_no_paragraph4_franchise_test", source)
        self.assertIn("article30_130FZAppliesToAppointment", source)
        self.assertIn("article30_130fz_cutoff_is_strict", source)
        self.assertIn("article30ObserverListUses130FZWording", source)
        self.assertIn("article30DuplicateObserverAssessment", source)
        self.assertIn("article30DifferentAppointersResolution", source)
        self.assertIn("article30_multi_day_observer_limit_is_checked_per_day", source)
        self.assertIn("50-P", source)
        self.assertIn("25 December 2025", source)

    def test_unknown_facts_are_not_silently_resolved(self):
        source = self.read("RFElectionLaw/Article30Semantics.lean")
        self.assertIn("| none => .unresolved", source)
        self.assertIn("article30_unknown_disqualification_fact_stays_unresolved", source)
        self.assertIn("article30_duplicate_case_unknown_consent_is_unresolved", source)

    def test_source_limits_are_recorded(self):
        source = self.read("RFElectionLaw/Article30Semantics.lean")
        docs = self.read("docs/ARTICLE30_SEMANTICS.md")
        self.assertIn("не удостоверяет", docs)
        self.assertIn("КонсультантПлюс", docs)
        self.assertIn("ГАРАНТ", docs)
        self.assertNotIn("sorry", source)
        self.assertNotIn("axiom ", source)


if __name__ == "__main__":
    unittest.main()
