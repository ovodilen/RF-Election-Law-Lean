import RFElectionLaw.Article12

/-!
Executable aggregation of the Article 12 restriction checks already modelled
in Article12. Each check preserves its paragraph number. A check that does not
apply to the referendum level is omitted rather than treated as satisfied.

Federal referendum questions are returned as delegated to the federal
constitutional law under Article 12(1); this module does not invent a federal
eligibility rule from the regional/local provisions.

Paragraph 4 (authority for mandatory questions) is evaluated separately,
because it is not a general restriction on the subject matter of every question.
Paragraph 9 enumerates the permitted grounds and is not an additional test.
-/

namespace RFElectionLaw.Article12Semantics

structure RestrictionCheck where
  paragraph : Nat
  passed : Bool
  deriving DecidableEq, Repr

structure QuestionAssessment where
  checks : List RestrictionCheck
  deriving DecidableEq, Repr

namespace QuestionAssessment

def checkedParagraphs (assessment : QuestionAssessment) : List Nat :=
  assessment.checks.map (fun check => check.paragraph)

def failedParagraphs (assessment : QuestionAssessment) : List Nat :=
  (assessment.checks.filter (fun check => !check.passed)).map
    (fun check => check.paragraph)

def isPermitted (assessment : QuestionAssessment) : Bool :=
  assessment.failedParagraphs.isEmpty

end QuestionAssessment

inductive QuestionAssessmentResult where
  | delegatedToFederalConstitutionalLaw (commonChecks : QuestionAssessment)
  | evaluated (assessment : QuestionAssessment)
  deriving Repr

namespace QuestionAssessmentResult

/-- None means that Article 12(1) delegates the federal question to the FKZ. -/
def eligibility (result : QuestionAssessmentResult) : Option Bool :=
  match result with
  | .delegatedToFederalConstitutionalLaw _ => none
  | .evaluated assessment => some assessment.isPermitted

def checkedParagraphs (result : QuestionAssessmentResult) : List Nat :=
  match result with
  | .delegatedToFederalConstitutionalLaw checks => checks.checkedParagraphs
  | .evaluated assessment => assessment.checkedParagraphs

def failedParagraphs (result : QuestionAssessmentResult) : List Nat :=
  match result with
  | .delegatedToFederalConstitutionalLaw checks => checks.failedParagraphs
  | .evaluated assessment => assessment.failedParagraphs

end QuestionAssessmentResult

/-- Applicable checks from paragraphs 2, 3, 5, 6, 7 and 8. -/
def restrictionChecks (question : Article12QuestionFacts) : List RestrictionCheck :=
  let results : List (Nat × Option Bool) := [
    (2, article12Paragraph2Assessment question),
    (3, article12Paragraph3Assessment question),
    (5, some (article12Paragraph5Allows question)),
    (6, article12Paragraph6Assessment question),
    (7, some (article12Paragraph7Allows question)),
    (8, article12Paragraph8Assessment question)
  ]
  results.filterMap fun item =>
    match item.2 with
    | none => none
    | some passed => some { paragraph := item.1, passed := passed }

/-- Evaluate the restrictions applicable to this referendum level. -/
def assess (question : Article12QuestionFacts) : QuestionAssessmentResult :=
  match question.level with
  | .federal =>
      .delegatedToFederalConstitutionalLaw { checks := restrictionChecks question }
  | .subject | .local => .evaluated { checks := restrictionChecks question }

/-- Paragraph 4 remains a separate executable test for mandatory-question sources. -/
def mandatoryQuestionAuthorityAllowed
    (level : ReferendumLevel) (authority : MandatoryQuestionAuthority) : Option Bool :=
  article12Paragraph4Assessment level authority

def validSubjectQuestion : Article12QuestionFacts :=
  {
    level := .subject
    competence := .subjectExclusive
    regulatedByConstitutionOrFederalLaw := false
    impairsRecognizedRightsOrConstitutionalGuarantees := false
    contradictsRussianLegislation := false
    contradictsSubjectLegislation := false
    admitsMultipleInterpretations := false
    legalConsequencesUncertain := false
    prohibitedTopics := []
  }

def subjectQuestionWithProhibitedTopic : Article12QuestionFacts :=
  { validSubjectQuestion with prohibitedTopics := [.budgetOrFinancialObligations] }

def validLocalQuestion : Article12QuestionFacts :=
  {
    level := .local
    competence := .localSignificance
    regulatedByConstitutionOrFederalLaw := false
    impairsRecognizedRightsOrConstitutionalGuarantees := false
    contradictsRussianLegislation := false
    contradictsSubjectLegislation := false
    admitsMultipleInterpretations := false
    legalConsequencesUncertain := false
    prohibitedTopics := []
  }

theorem valid_subject_question_passes_applicable_restrictions :
    (assess validSubjectQuestion).eligibility = some true := by
  decide

theorem subject_question_fails_paragraph_8_for_prohibited_topic :
    (assess subjectQuestionWithProhibitedTopic).failedParagraphs = [8] := by
  decide

theorem valid_local_question_passes_applicable_restrictions :
    (assess validLocalQuestion).eligibility = some true := by
  decide

theorem federal_question_is_delegated_not_approved :
    (assess { validSubjectQuestion with level := .federal }).eligibility = none := by
  decide

theorem federal_question_still_checks_universal_paragraphs :
    (assess { validSubjectQuestion with level := .federal }).checkedParagraphs = [5, 7] := by
  decide

theorem federal_question_still_fails_universal_rights_rule :
    (assess {
      validSubjectQuestion with
      level := .federal
      impairsRecognizedRightsOrConstitutionalGuarantees := true
    }).failedParagraphs = [5] := by
  decide

theorem municipal_charter_is_not_a_subject_level_mandatory_question_source :
    mandatoryQuestionAuthorityAllowed .subject .municipalCharter = some false := by
  rfl

theorem municipal_charter_is_a_local_level_mandatory_question_source :
    mandatoryQuestionAuthorityAllowed .local .municipalCharter = some true := by
  rfl

end RFElectionLaw.Article12Semantics
