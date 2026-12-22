/-!
Provisional formalization of Article 12 of Federal Law No. 67-FZ.

The model separates referendum levels, question competence, statutory
incompatibilities, clarity requirements, mandatory-submission authorities,
and the five prohibited subject-matter categories in paragraph 8.

Facts such as competence, current regulation by the Constitution or federal
law, conflict with applicable legislation, impairment of rights, ambiguity,
and uncertainty of legal consequences are inputs. This module does not
independently determine those legal facts.

Source under analysis: user-provided export recorded in data/source_intake.json,
original-file SHA-256
47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba.

The supplied export was received over unencrypted HTTP. The digest identifies
the bytes supplied for analysis but does not authenticate the portal origin.
The original file is not yet committed as an archive artifact. This module is
therefore a provisional model and does not advance data/coverage.json.
-/

namespace RFElectionLaw

/-- Referendum levels explicitly distinguished by Article 12. -/
inductive ReferendumLevel where
  | federal
  | subject
  | local
  deriving DecidableEq, BEq, Repr

/-- Classification of the subject of a referendum question.
The classification is an explicit input, not a legal conclusion of Lean. -/
inductive QuestionCompetence where
  | subjectExclusive
  | jointFederationAndSubjects
  | localSignificance
  | outsideListedCompetence
  deriving DecidableEq, BEq, Repr

/-- Paragraph 8's five closed categories of questions prohibited at
referenda of a constituent entity and at local referenda. -/
inductive ProhibitedQuestionTopic where
  | termOfOfficeOrEarlyElection
  | personalCompositionOfBodies
  | electionOrAppointmentOfOfficials
  | budgetOrFinancialObligations
  | emergencyOrUrgentSafetyMeasures
  deriving DecidableEq, BEq, Repr

/-- Sources authorized by paragraph 4 to designate mandatory questions. -/
inductive MandatoryQuestionAuthority where
  | federalLaw
  | subjectConstitutionOrCharter
  | subjectLaw
  | municipalCharter
  deriving DecidableEq, BEq, Repr

/-- Facts used by the paragraph 2, 3, 5, 6, 7 and 8 assessments.
The booleans are supplied facts that require legal and evidentiary review. -/
structure Article12QuestionFacts where
  level : ReferendumLevel
  competence : QuestionCompetence
  regulatedByConstitutionOrFederalLaw : Bool
  impairsRecognizedRightsOrConstitutionalGuarantees : Bool
  contradictsRussianLegislation : Bool
  contradictsSubjectLegislation : Bool
  admitsMultipleInterpretations : Bool
  legalConsequencesUncertain : Bool
  prohibitedTopics : List ProhibitedQuestionTopic
  deriving Repr

/-- Paragraph 1 delegates the determination of questions included in and
excluded from a federal referendum to the federal constitutional law. -/
inductive Paragraph1RegulatorySource where
  | federalConstitutionalLaw
  deriving DecidableEq, Repr

def article12Paragraph1Source
    (level : ReferendumLevel) : Option Paragraph1RegulatorySource :=
  match level with
  | .federal => some .federalConstitutionalLaw
  | .subject => none
  | .local => none

theorem article12Paragraph1_federal_questions_are_delegated :
    article12Paragraph1Source .federal =
      some .federalConstitutionalLaw := by
  rfl

theorem article12Paragraph1_does_not_assign_federal_source_to_regional_levels :
    article12Paragraph1Source .subject = none ∧
      article12Paragraph1Source .local = none := by
  constructor <;> rfl

/-- Paragraph 2: subject-level referendum questions must fall within the
exclusive competence of a constituent entity or joint competence and must
not already be regulated by the Constitution or a federal law.
None means the paragraph does not assess this referendum level. -/
def article12Paragraph2Assessment
    (question : Article12QuestionFacts) : Option Bool :=
  if question.level = .subject then
    some (
      decide (question.competence = .subjectExclusive ∨
        question.competence = .jointFederationAndSubjects) &&
      !question.regulatedByConstitutionOrFederalLaw
    )
  else
    none

theorem article12Paragraph2_rejects_local_or_unlisted_competence
    (question : Article12QuestionFacts)
    (hLevel : question.level = .subject)
    (hCompetence :
      question.competence ≠ .subjectExclusive ∧
        question.competence ≠ .jointFederationAndSubjects) :
    article12Paragraph2Assessment question = some false := by
  simp [article12Paragraph2Assessment, hLevel,
    hCompetence.1, hCompetence.2]

theorem article12Paragraph2_accepts_subject_or_joint_competence_when_unregulated
    (question : Article12QuestionFacts)
    (hLevel : question.level = .subject)
    (hCompetence :
      question.competence = .subjectExclusive ∨
        question.competence = .jointFederationAndSubjects)
    (hRegulated : question.regulatedByConstitutionOrFederalLaw = false) :
    article12Paragraph2Assessment question = some true := by
  rcases hCompetence with hSubject | hJoint
  · simp [article12Paragraph2Assessment, hLevel, hSubject, hRegulated]
  · simp [article12Paragraph2Assessment, hLevel, hJoint, hRegulated]

theorem article12Paragraph2_rejects_already_regulated_question
    (question : Article12QuestionFacts)
    (hLevel : question.level = .subject)
    (hRegulated : question.regulatedByConstitutionOrFederalLaw = true) :
    article12Paragraph2Assessment question = some false := by
  simp [article12Paragraph2Assessment, hLevel, hRegulated]

/-- Paragraph 3: only local-importance questions may be put to a local
referendum. None means the paragraph does not assess this referendum level. -/
def article12Paragraph3Assessment
    (question : Article12QuestionFacts) : Option Bool :=
  if question.level = .local then
    some (decide (question.competence = .localSignificance))
  else
    none

theorem article12Paragraph3_accepts_local_significance
    (question : Article12QuestionFacts)
    (hLevel : question.level = .local)
    (hCompetence : question.competence = .localSignificance) :
    article12Paragraph3Assessment question = some true := by
  simp [article12Paragraph3Assessment, hLevel, hCompetence]

theorem article12Paragraph3_rejects_nonlocal_question
    (question : Article12QuestionFacts)
    (hLevel : question.level = .local)
    (hCompetence : question.competence ≠ .localSignificance) :
    article12Paragraph3Assessment question = some false := by
  simp [article12Paragraph3Assessment, hLevel, hCompetence]

/-- Paragraph 4: a municipal charter is an additional authorized source for
mandatory questions at local referenda, but is not among the sources listed
for mandatory questions at a subject-level referendum. -/
def article12Paragraph4Assessment
    (level : ReferendumLevel)
    (authority : MandatoryQuestionAuthority) : Option Bool :=
  match level with
  | .federal => none
  | .subject =>
      some (authority != .municipalCharter)
  | .local => some true

theorem article12Paragraph4_municipal_charter_cannot_set_subject_mandatory_question :
    article12Paragraph4Assessment .subject .municipalCharter =
      some false := by
  rfl

theorem article12Paragraph4_municipal_charter_can_set_local_mandatory_question :
    article12Paragraph4Assessment .local .municipalCharter =
      some true := by
  rfl

/-- Paragraph 5: a referendum question must not restrict or abolish
recognized rights and freedoms or constitutional guarantees of their
realization. -/
def article12Paragraph5Allows
    (question : Article12QuestionFacts) : Bool :=
  !question.impairsRecognizedRightsOrConstitutionalGuarantees

theorem article12Paragraph5_accepts_question_without_rights_impairment
    (question : Article12QuestionFacts)
    (h : question.impairsRecognizedRightsOrConstitutionalGuarantees = false) :
    article12Paragraph5Allows question = true := by
  simp [article12Paragraph5Allows, h]

theorem article12Paragraph5_rejects_rights_impairment
    (question : Article12QuestionFacts)
    (h : question.impairsRecognizedRightsOrConstitutionalGuarantees = true) :
    article12Paragraph5Allows question = false := by
  simp [article12Paragraph5Allows, h]

/-- Paragraph 6: subject-level questions must not contradict Russian
legislation; local questions must not contradict Russian legislation or
the legislation of the corresponding constituent entity. -/
def article12Paragraph6Assessment
    (question : Article12QuestionFacts) : Option Bool :=
  match question.level with
  | .federal => none
  | .subject => some (!question.contradictsRussianLegislation)
  | .local =>
      some (
        !question.contradictsRussianLegislation &&
        !question.contradictsSubjectLegislation
      )

theorem article12Paragraph6_accepts_local_question_without_conflicts
    (question : Article12QuestionFacts)
    (hLevel : question.level = .local)
    (hRussian : question.contradictsRussianLegislation = false)
    (hSubject : question.contradictsSubjectLegislation = false) :
    article12Paragraph6Assessment question = some true := by
  simp [article12Paragraph6Assessment, hLevel, hRussian, hSubject]

theorem article12Paragraph6_rejects_subject_question_conflicting_with_russian_legislation
    (question : Article12QuestionFacts)
    (hLevel : question.level = .subject)
    (hConflict : question.contradictsRussianLegislation = true) :
    article12Paragraph6Assessment question = some false := by
  simp [article12Paragraph6Assessment, hLevel, hConflict]

theorem article12Paragraph6_rejects_local_question_conflicting_with_subject_legislation
    (question : Article12QuestionFacts)
    (hLevel : question.level = .local)
    (hConflict : question.contradictsSubjectLegislation = true) :
    article12Paragraph6Assessment question = some false := by
  simp [article12Paragraph6Assessment, hLevel, hConflict]

/-- Paragraph 7: wording must exclude multiple interpretations and
uncertainty about the legal consequences of the adopted decision. -/
def article12Paragraph7Allows
    (question : Article12QuestionFacts) : Bool :=
  !question.admitsMultipleInterpretations &&
    !question.legalConsequencesUncertain

theorem article12Paragraph7_accepts_unambiguous_question_with_certain_consequences
    (question : Article12QuestionFacts)
    (hAmbiguous : question.admitsMultipleInterpretations = false)
    (hUncertain : question.legalConsequencesUncertain = false) :
    article12Paragraph7Allows question = true := by
  simp [article12Paragraph7Allows, hAmbiguous, hUncertain]

theorem article12Paragraph7_rejects_multiple_interpretations
    (question : Article12QuestionFacts)
    (h : question.admitsMultipleInterpretations = true) :
    article12Paragraph7Allows question = false := by
  simp [article12Paragraph7Allows, h]

theorem article12Paragraph7_rejects_uncertain_legal_consequences
    (question : Article12QuestionFacts)
    (h : question.legalConsequencesUncertain = true) :
    article12Paragraph7Allows question = false := by
  simp [article12Paragraph7Allows, h]

/-- Paragraph 8 applies only to subject-level and local referenda.
A prohibited topic makes the assessment false; no such topic passes this
specific paragraph, without thereby establishing overall lawfulness. -/
def article12Paragraph8Assessment
    (question : Article12QuestionFacts) : Option Bool :=
  match question.level with
  | .federal => none
  | .subject | .local =>
      if question.prohibitedTopics.isEmpty then some true else some false

theorem article12Paragraph8_rejects_prohibited_subject_question
    (question : Article12QuestionFacts)
    (hLevel : question.level = .subject)
    (topic : ProhibitedQuestionTopic)
    (hTopic : question.prohibitedTopics = [topic]) :
    article12Paragraph8Assessment question = some false := by
  simp [article12Paragraph8Assessment, hLevel, hTopic]

theorem article12Paragraph8_rejects_prohibited_local_question
    (question : Article12QuestionFacts)
    (hLevel : question.level = .local)
    (topic : ProhibitedQuestionTopic)
    (hTopic : question.prohibitedTopics = [topic]) :
    article12Paragraph8Assessment question = some false := by
  simp [article12Paragraph8Assessment, hLevel, hTopic]

theorem article12Paragraph8_does_not_extend_its_list_to_federal_referendum
    (question : Article12QuestionFacts)
    (hLevel : question.level = .federal) :
    article12Paragraph8Assessment question = none := by
  simp [article12Paragraph8Assessment, hLevel]

/-- The restriction grounds expressible under paragraphs 2, 3, 5, 6, 7
and 8. This closed type does not infer a ground from case facts; it prevents
the formal rule registry from inventing an additional Article 12 ground. -/
inductive Article12RestrictionGround where
  | subjectCompetence
  | localQuestionSignificance
  | rightsAndConstitutionalGuarantees
  | consistencyWithApplicableLegislation
  | unambiguousQuestionAndCertainConsequences
  | enumeratedProhibitedQuestionTopic
  deriving DecidableEq, Repr

theorem article12Paragraph9_restriction_grounds_are_exhaustively_enumerated
    (ground : Article12RestrictionGround) :
    ground = .subjectCompetence ∨
      ground = .localQuestionSignificance ∨
      ground = .rightsAndConstitutionalGuarantees ∨
      ground = .consistencyWithApplicableLegislation ∨
      ground = .unambiguousQuestionAndCertainConsequences ∨
      ground = .enumeratedProhibitedQuestionTopic := by
  cases ground <;> simp

end RFElectionLaw
