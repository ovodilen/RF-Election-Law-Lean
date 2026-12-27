import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MODULE = ROOT / "RFElectionLaw" / "Article12EvidenceSemantics.lean"


class Article12EvidenceSemanticsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = MODULE.read_text(encoding="utf-8")
        cls.root_source = (ROOT / "RFElectionLaw.lean").read_text(encoding="utf-8")

    def test_module_is_imported_by_the_root_library(self):
        self.assertIn("import RFElectionLaw.Article12EvidenceSemantics", self.root_source)

    def test_evidence_fields_preserve_missing_values(self):
        for field in (
            "level",
            "competence",
            "regulatedByConstitutionOrFederalLaw",
            "impairsRecognizedRightsOrConstitutionalGuarantees",
            "contradictsRussianLegislation",
            "contradictsSubjectLegislation",
            "admitsMultipleInterpretations",
            "legalConsequencesUncertain",
            "prohibitedTopics",
        ):
            self.assertRegex(self.source, rf"(?m)^  {field} : Option ")

    def test_kernel_theorems_cover_unknowns_and_known_breaches(self):
        required = (
            "paragraph2_missing_competence_is_unresolved",
            "paragraph2_known_competence_breach_dominates_unknown",
            "paragraph5_missing_rights_evidence_is_unresolved",
            "paragraph5_known_rights_impairment_is_violated",
            "paragraph6_known_russian_law_conflict_dominates_unknown",
            "paragraph7_known_ambiguity_dominates_unknown",
            "paragraph8_missing_topic_check_is_unresolved",
            "paragraph8_completed_empty_topic_check_is_satisfied",
            "paragraph8_identified_prohibited_topic_is_violated",
            "paragraph8_every_listed_topic_is_prohibited_for_subject",
            "paragraph8_every_listed_topic_is_prohibited_for_local",
            "federal_question_is_not_approved_by_article12_alone",
            "federal_question_with_known_rights_impairment_is_violated",
        )
        for name in required:
            self.assertRegex(self.source, rf"(?m)^theorem {name}\b")

    def test_mandatory_question_authority_is_separate(self):
        self.assertIn("paragraph4MandatoryQuestionAssessment", self.source)
        self.assertRegex(
            self.source,
            r"(?m)^theorem paragraph4_unknown_authority_is_unresolved\b",
        )
        self.assertRegex(
            self.source,
            r"(?m)^theorem paragraph4_subject_municipal_charter_is_violated\b",
        )
        self.assertRegex(
            self.source,
            r"(?m)^theorem paragraph4_all_named_sources_are_valid_for_local_referendum\b",
        )
        self.assertRegex(
            self.source,
            r"(?m)^theorem paragraph4_only_municipal_charter_is_invalid_for_subject_referendum\b",
        )

    def test_no_admitted_proofs_or_new_axioms(self):
        lean_code = re.sub(r"(?s)/-.*?-/", " ", self.source)
        lean_code = re.sub(r"(?m)--.*$", "", lean_code)
        self.assertNotRegex(lean_code, r"\b(?:sorry|admit|axiom)\b")


if __name__ == "__main__":
    unittest.main()
