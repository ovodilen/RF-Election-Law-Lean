import RFElectionLaw.Article12
import RFElectionLaw.Semantics.Assessment

/-!
Evidence-aware evaluation of Article 12 of Federal Law No. 67-FZ.

The legacy Bool model remains available in Article12. This layer represents
missing evidence with Option and evaluates the paragraph conditions using
the shared four-valued semantics. A missing fact is unresolved; it is never
silently treated as false.

The factual inputs (competence, conflicts, rights impairment, ambiguity and
topic classification) still require legal and evidentiary assessment outside
Lean. This module proves consequences only from the values supplied here.
-/

namespace RFElectionLaw.Article12EvidenceSemantics

open RFElectionLaw.Semantics

/--
Evidence for one referendum question. Each Option field distinguishes a
confirmed value from a fact that has not yet been established. In particular,
`prohibitedTopics = some []` means the complete paragraph-8 topic check found
no prohibited category; `none` means that check is still unknown.
-/
structure QuestionEvidence where
  level : Option ReferendumLevel := none
  competence : Option QuestionCompetence := none
  regulatedByConstitutionOrFederalLaw : Option Bool := none
  impairsRecognizedRightsOrConstitutionalGuarantees : Option Bool := none
  contradictsRussianLegislation : Option Bool := none
  contradictsSubjectLegislation : Option Bool := none
  admitsMultipleInterpretations : Option Bool := none
  legalConsequencesUncertain : Option Bool := none
  prohibitedTopics : Option (List ProhibitedQuestionTopic) := none
  deriving BEq, DecidableEq, Repr

/--
Paragraph 1 delegates the content of federal referendum questions to the
federal constitutional law. A missing level does not establish delegation.
-/
def paragraph1RegulatorySource
    (level : Option ReferendumLevel) : Option Paragraph1RegulatorySource :=
  match level with
  | some .federal => some .federalConstitutionalLaw
  | none | some .subject | some .local => none

/--
Paragraph 2: subject-level questions must be within exclusive or joint
competence and must not already be regulated by the Constitution or federal
law. Incomplete evidence remains unresolved; a known failed condition
dominates another unknown condition.
-/
def paragraph2Assessment (facts : QuestionEvidence) : Assessment :=
  match facts.level with
  | none => .unresolved
  | some .federal | some .local => .notApplicable
  | some .subject =>
      allRequired [
        facts.competence.map (fun competence =>
          decide (competence = .subjectExclusive ||
            competence = .jointFederationAndSubjects)),
        facts.regulatedByConstitutionOrFederalLaw.map (fun regulated =>
          !regulated)
      ]

/--
Paragraph 3: a local referendum question must concern an issue of local
significance. It is not a subject- or federal-level restriction.
-/
def paragraph3Assessment (facts : QuestionEvidence) : Assessment :=
  match facts.level with
  | none => .unresolved
  | some .federal | some .subject => .notApplicable
  | some .local =>
      assessmentOf (facts.competence.map (fun competence =>
        decide (competence = .localSignificance)))

/-- Paragraph 5: a referendum question must not impair recognized rights or
constitutional guarantees. This restriction is assessed for every level. -/
def paragraph5Assessment (facts : QuestionEvidence) : Assessment :=
  assessmentOf (negateFact
    facts.impairsRecognizedRightsOrConstitutionalGuarantees)

/--
Paragraph 6: subject-level questions must not conflict with Russian
legislation; local questions must not conflict with either Russian or
constituent-entity legislation. Federal questions are outside this paragraph.
-/
def paragraph6Assessment (facts : QuestionEvidence) : Assessment :=
  match facts.level with
  | none => .unresolved
  | some .federal => .notApplicable
  | some .subject =>
      assessmentOf (negateFact facts.contradictsRussianLegislation)
  | some .local =>
      allRequired [
        negateFact facts.contradictsRussianLegislation,
        negateFact facts.contradictsSubjectLegislation
      ]

/--
Paragraph 7: the wording must not admit multiple interpretations and the
legal consequences of the decision must be certain.
-/
def paragraph7Assessment (facts : QuestionEvidence) : Assessment :=
  allRequired [
    negateFact facts.admitsMultipleInterpretations,
    negateFact facts.legalConsequencesUncertain
  ]

/--
Paragraph 8 applies only to subject-level and local referenda. An absent
topic-check result is unresolved; an explicitly completed check with no
prohibited topics is satisfied; any identified prohibited topic is violated.
-/
def paragraph8Assessment (facts : QuestionEvidence) : Assessment :=
  match facts.level with
  | none => .unresolved
  | some .federal => .notApplicable
  | some .subject | some .local =>
      match facts.prohibitedTopics with
      | none => .unresolved
      | some [] => .satisfied
      | some (_ :: _) => .violated

/--
Paragraph 4's authority to designate mandatory questions is assessed
separately from general question admissibility. A municipal charter is not
a source for mandatory questions at a subject-level referendum; it is valid
for a local referendum.
-/
def paragraph4MandatoryQuestionAssessment
    (level : Option ReferendumLevel)
    (authority : Option MandatoryQuestionAuthority) : Assessment :=
  match level with
  | none => .unresolved
  | some .federal => .notApplicable
  | some .subject =>
      match authority with
      | none => .unresolved
      | some .municipalCharter => .violated
      | some _ => .satisfied
  | some .local =>
      match authority with
      | none => .unresolved
      | some _ => .satisfied

/-- Every source named in Article 12(4) is valid for mandatory local
referendum questions, including the municipal charter. -/
theorem paragraph4_all_named_sources_are_valid_for_local_referendum
    (authority : MandatoryQuestionAuthority) :
    paragraph4MandatoryQuestionAssessment (some .local) (some authority) =
      .satisfied := by
  cases authority <;> rfl

/-- At subject level the three federal/subject sources are valid; a municipal
charter is the sole source excluded by the statutory list. -/
theorem paragraph4_only_municipal_charter_is_invalid_for_subject_referendum
    (authority : MandatoryQuestionAuthority) :
    paragraph4MandatoryQuestionAssessment (some .subject) (some authority) =
      match authority with
      | .municipalCharter => .violated
      | _ => .satisfied := by
  cases authority <;> rfl

/-- Paragraph 9 enumerates the restriction grounds; it adds no further test. -/
def restrictionAssessments (facts : QuestionEvidence) : List Assessment :=
  [ paragraph2Assessment facts
  , paragraph3Assessment facts
  , paragraph5Assessment facts
  , paragraph6Assessment facts
  , paragraph7Assessment facts
  , paragraph8Assessment facts
  ]

/-- Combine cumulative restrictions using the shared unknown-preserving logic. -/
def restrictionsAssessment (facts : QuestionEvidence) : Assessment :=
  allRequired (restrictionAssessments facts |>.map assessmentAsRequiredFact)

/--
The general 67-FZ model cannot affirm a federal referendum question: paragraph
1 delegates its substantive inclusion/exclusion rules to the federal
constitutional law. A proven universal paragraph-5 or paragraph-7 breach
still yields `violated`; otherwise the result remains unresolved pending the
delegated federal-law assessment. An unknown referendum level is treated
similarly: proven breaches remain decisive, but absence of a known breach
cannot produce approval.
-/
def questionAssessment (facts : QuestionEvidence) : Assessment :=
  match facts.level with
  | some .subject | some .local => restrictionsAssessment facts
  | none | some .federal =>
      match restrictionsAssessment facts with
      | .violated => .violated
      | _ => .unresolved

/-- Fully supplied example used to state a positive subject-level result. -/
def fullyKnownSubjectEvidence : QuestionEvidence :=
  { level := some .subject
    competence := some .subjectExclusive
    regulatedByConstitutionOrFederalLaw := some false
    impairsRecognizedRightsOrConstitutionalGuarantees := some false
    contradictsRussianLegislation := some false
    admitsMultipleInterpretations := some false
    legalConsequencesUncertain := some false
    prohibitedTopics := some [] }

/-- Fully supplied example used to state a positive local-level result. -/
def fullyKnownLocalEvidence : QuestionEvidence :=
  { level := some .local
    competence := some .localSignificance
    impairsRecognizedRightsOrConstitutionalGuarantees := some false
    contradictsRussianLegislation := some false
    contradictsSubjectLegislation := some false
    admitsMultipleInterpretations := some false
    legalConsequencesUncertain := some false
    prohibitedTopics := some [] }

/-- Missing competence evidence is not treated as an invalid competence. -/
theorem paragraph2_missing_competence_is_unresolved :
    paragraph2Assessment
      { fullyKnownSubjectEvidence with competence := none } = .unresolved := by
  rfl

/-- A known invalid competence is decisive even if the second fact is unknown. -/
theorem paragraph2_known_competence_breach_dominates_unknown :
    paragraph2Assessment
      { fullyKnownSubjectEvidence with
        competence := some .localSignificance
        regulatedByConstitutionOrFederalLaw := none } = .violated := by
  rfl

/-- A local question with unknown competence cannot be approved. -/
theorem paragraph3_missing_competence_is_unresolved :
    paragraph3Assessment
      { fullyKnownLocalEvidence with competence := none } = .unresolved := by
  rfl

/-- Missing rights evidence remains unresolved. -/
theorem paragraph5_missing_rights_evidence_is_unresolved :
    paragraph5Assessment
      { fullyKnownSubjectEvidence with
        impairsRecognizedRightsOrConstitutionalGuarantees := none } =
      .unresolved := by
  rfl

/-- A known impairment of rights is a violation. -/
theorem paragraph5_known_rights_impairment_is_violated :
    paragraph5Assessment
      { fullyKnownSubjectEvidence with
        impairsRecognizedRightsOrConstitutionalGuarantees := some true } =
      .violated := by
  rfl

/-- A known Russian-law conflict dominates an unknown local-law conflict. -/
theorem paragraph6_known_russian_law_conflict_dominates_unknown :
    paragraph6Assessment
      { fullyKnownLocalEvidence with
        contradictsRussianLegislation := some true
        contradictsSubjectLegislation := none } = .violated := by
  rfl

/-- A missing local-law conflict check remains unresolved when no breach is known. -/
theorem paragraph6_missing_local_law_check_is_unresolved :
    paragraph6Assessment
      { fullyKnownLocalEvidence with
        contradictsSubjectLegislation := none } = .unresolved := by
  rfl

/-- One established ambiguity is decisive even if legal consequences are unknown. -/
theorem paragraph7_known_ambiguity_dominates_unknown :
    paragraph7Assessment
      { fullyKnownSubjectEvidence with
        admitsMultipleInterpretations := some true
        legalConsequencesUncertain := none } = .violated := by
  rfl

/-- No topic-check evidence is not the same as a completed empty topic check. -/
theorem paragraph8_missing_topic_check_is_unresolved :
    paragraph8Assessment
      { fullyKnownSubjectEvidence with prohibitedTopics := none } =
      .unresolved := by
  rfl

theorem paragraph8_completed_empty_topic_check_is_satisfied :
    paragraph8Assessment
      { fullyKnownSubjectEvidence with prohibitedTopics := some [] } =
      .satisfied := by
  rfl

theorem paragraph8_identified_prohibited_topic_is_violated :
    paragraph8Assessment
      { fullyKnownSubjectEvidence with
        prohibitedTopics := some [.budgetOrFinancialObligations] } =
      .violated := by
  rfl

/-- Each of the five closed statutory categories is prohibited at a
subject-level referendum. -/
theorem paragraph8_every_listed_topic_is_prohibited_for_subject
    (topic : ProhibitedQuestionTopic) :
    paragraph8Assessment
      { fullyKnownSubjectEvidence with prohibitedTopics := some [topic] } =
      .violated := by
  cases topic <;> rfl

/-- Each of the same five closed statutory categories is prohibited at a
local referendum. -/
theorem paragraph8_every_listed_topic_is_prohibited_for_local
    (topic : ProhibitedQuestionTopic) :
    paragraph8Assessment
      { fullyKnownLocalEvidence with prohibitedTopics := some [topic] } =
      .violated := by
  cases topic <;> rfl

/-- A fully evidenced subject-level question passes the modelled restrictions. -/
theorem fully_evidenced_subject_question_is_satisfied :
    questionAssessment fullyKnownSubjectEvidence = .satisfied := by
  rfl

/-- A fully evidenced local question passes the modelled restrictions. -/
theorem fully_evidenced_local_question_is_satisfied :
    questionAssessment fullyKnownLocalEvidence = .satisfied := by
  rfl

/-- Federal questions remain unresolved under 67-FZ without the delegated FKZ test. -/
theorem federal_question_is_not_approved_by_article12_alone :
    questionAssessment
      { fullyKnownSubjectEvidence with level := some .federal } =
      .unresolved := by
  rfl

/-- A universal rights violation remains decisive for a federal question. -/
theorem federal_question_with_known_rights_impairment_is_violated :
    questionAssessment
      { fullyKnownSubjectEvidence with
        level := some .federal
        impairsRecognizedRightsOrConstitutionalGuarantees := some true } =
      .violated := by
  rfl

/-- Unknown referendum level does not hide a proven universal violation. -/
theorem unknown_level_does_not_hide_known_rights_impairment :
    questionAssessment
      { fullyKnownSubjectEvidence with
        level := none
        impairsRecognizedRightsOrConstitutionalGuarantees := some true } =
      .violated := by
  rfl

theorem paragraph4_unknown_authority_is_unresolved :
    paragraph4MandatoryQuestionAssessment
      (some .subject) none = .unresolved := by
  rfl

theorem paragraph4_subject_municipal_charter_is_violated :
    paragraph4MandatoryQuestionAssessment
      (some .subject) (some .municipalCharter) = .violated := by
  rfl

theorem paragraph4_local_municipal_charter_is_satisfied :
    paragraph4MandatoryQuestionAssessment
      (some .local) (some .municipalCharter) = .satisfied := by
  rfl

theorem paragraph1_federal_question_delegates_to_federal_constitutional_law :
    paragraph1RegulatorySource (some .federal) =
      some .federalConstitutionalLaw := by
  rfl

end RFElectionLaw.Article12EvidenceSemantics
