import RFElectionLaw.Article13

namespace RFElectionLaw

/-- Paragraph 1: a citizen or a group of citizens of the Russian Federation
having the right to participate in the relevant referendum owns the initiative
right. -/
structure Article14Paragraph1Facts where
  initiatorIsCitizenOrGroup : Bool
  allInitiatorsAreRussianCitizens : Bool
  hasRightToParticipateInReferendum : Bool
  deriving Repr

def article14Paragraph1HasInitiativeRight
    (facts : Article14Paragraph1Facts) : Bool :=
  facts.initiatorIsCitizenOrGroup &&
    facts.allInitiatorsAreRussianCitizens &&
    facts.hasRightToParticipateInReferendum

theorem article14Paragraph1_grants_right_to_eligible_citizens_or_group
    (facts : Article14Paragraph1Facts)
    (hKind : facts.initiatorIsCitizenOrGroup = true)
    (hCitizenship : facts.allInitiatorsAreRussianCitizens = true)
    (hEligible : facts.hasRightToParticipateInReferendum = true) :
    article14Paragraph1HasInitiativeRight facts = true := by
  simp [article14Paragraph1HasInitiativeRight, hKind, hCitizenship, hEligible]

theorem article14Paragraph1_rejects_person_without_referendum_right
    (facts : Article14Paragraph1Facts)
    (hIneligible : facts.hasRightToParticipateInReferendum = false) :
    article14Paragraph1HasInitiativeRight facts = false := by
  simp [article14Paragraph1HasInitiativeRight, hIneligible]

/-- Paragraph 2 does not name the additional subjects itself; a federal law
must grant the initiative right to the particular subject. -/
def article14Paragraph2AllowsOtherSubject
    (grantedByFederalLaw : Bool) : Bool :=
  grantedByFederalLaw

theorem article14Paragraph2_requires_federal_law_grant
    (grantedByFederalLaw : Bool)
    (hNotGranted : grantedByFederalLaw = false) :
    article14Paragraph2AllowsOtherSubject grantedByFederalLaw = false := by
  simp [article14Paragraph2AllowsOtherSubject, hNotGranted]

theorem article14Paragraph2_accepts_subject_granted_by_federal_law
    (grantedByFederalLaw : Bool)
    (hGranted : grantedByFederalLaw = true) :
    article14Paragraph2AllowsOtherSubject grantedByFederalLaw = true := by
  simp [article14Paragraph2AllowsOtherSubject, hGranted]

/-- Paragraph 3: a citizen or group forming an initiative group under
paragraph 1 must consist of Russian citizens entitled to participate in the
corresponding referendum. -/
structure Article14CitizenInitiativeGroupFacts where
  originatorIsCitizenOrGroup : Bool
  allMembersAreRussianCitizens : Bool
  allMembersHaveReferendumRight : Bool
  deriving Repr

def article14Paragraph3CitizenMayFormInitiativeGroup
    (facts : Article14CitizenInitiativeGroupFacts) : Bool :=
  facts.originatorIsCitizenOrGroup &&
    facts.allMembersAreRussianCitizens &&
    facts.allMembersHaveReferendumRight

theorem article14Paragraph3_eligible_citizen_group_may_be_formed
    (facts : Article14CitizenInitiativeGroupFacts)
    (hKind : facts.originatorIsCitizenOrGroup = true)
    (hCitizenship : facts.allMembersAreRussianCitizens = true)
    (hEligible : facts.allMembersHaveReferendumRight = true) :
    article14Paragraph3CitizenMayFormInitiativeGroup facts = true := by
  simp [article14Paragraph3CitizenMayFormInitiativeGroup,
    hKind, hCitizenship, hEligible]

/-- Paragraph 3 delegates the quantitative composition of a federal
referendum initiative group to federal constitutional law, and the
composition of subject/local groups to subject law in accordance with
Article 36(1). The delegated numeric requirements are not duplicated here. -/
inductive Article14GroupCompositionAuthority where
  | federalConstitutionalLaw
  | subjectLaw
  deriving DecidableEq, Repr

def article14Paragraph3GroupCompositionAuthority
    (level : ReferendumLevel) : Article14GroupCompositionAuthority :=
  match level with
  | .federal => .federalConstitutionalLaw
  | .subject | .local => .subjectLaw

theorem article14Paragraph3_federal_group_composition_is_delegated_to_federal_constitutional_law :
    article14Paragraph3GroupCompositionAuthority .federal =
      .federalConstitutionalLaw := by
  rfl

theorem article14Paragraph3_subject_and_local_group_composition_is_delegated_to_subject_law :
    article14Paragraph3GroupCompositionAuthority .subject = .subjectLaw ∧
      article14Paragraph3GroupCompositionAuthority .local = .subjectLaw := by
  constructor <;> rfl

/-- The two association classes named in paragraph 3. The charter
participation condition is relevant to an "other public association"; an
electoral association is a separate statutory category. -/
inductive Article14AssociationKind where
  | electoralAssociation
  | otherPublicAssociation
  | other
  deriving DecidableEq, Repr

/-- Facts used to assess whether an association can nominate an initiative
for a subject-level or local referendum. Registration level, registration
procedure, charter purpose and the one-year threshold are external legal facts. -/
structure Article14AssociationInitiativeFacts where
  level : ReferendumLevel
  kind : Article14AssociationKind
  charterProvidesElectionOrReferendumParticipation : Bool
  registeredUnderFederalLaw : Bool
  registeredAtSameOrHigherLevel : Bool
  registeredAtLeastOneYearBeforeGroupFormation : Bool
  deriving Repr

def article14Paragraph3AssociationMayNominate
    (facts : Article14AssociationInitiativeFacts) : Bool :=
  match facts.level with
  | .federal => false
  | .subject | .local =>
      (facts.kind == .electoralAssociation ||
        (facts.kind == .otherPublicAssociation &&
          facts.charterProvidesElectionOrReferendumParticipation)) &&
      facts.registeredUnderFederalLaw &&
      facts.registeredAtSameOrHigherLevel &&
      facts.registeredAtLeastOneYearBeforeGroupFormation

theorem article14Paragraph3_association_cannot_initiate_federal_referendum
    (facts : Article14AssociationInitiativeFacts)
    (hFederal : facts.level = .federal) :
    article14Paragraph3AssociationMayNominate facts = false := by
  simp [article14Paragraph3AssociationMayNominate, hFederal]

theorem article14Paragraph3_association_requires_one_year_prior_registration
    (facts : Article14AssociationInitiativeFacts)
    (hTooLate : facts.registeredAtLeastOneYearBeforeGroupFormation = false) :
    article14Paragraph3AssociationMayNominate facts = false := by
  cases h : facts.level <;>
    simp [article14Paragraph3AssociationMayNominate, h, hTooLate]

theorem article14Paragraph3_other_public_association_requires_charter_purpose
    (facts : Article14AssociationInitiativeFacts)
    (hKind : facts.kind = .otherPublicAssociation)
    (hNoCharterPurpose :
      facts.charterProvidesElectionOrReferendumParticipation = false) :
    article14Paragraph3AssociationMayNominate facts = false := by
  cases h : facts.level <;>
    simp [article14Paragraph3AssociationMayNominate, h, hKind,
      hNoCharterPurpose]

theorem article14Paragraph3_association_requires_federal_registration_and_matching_level
    (facts : Article14AssociationInitiativeFacts)
    (hNotRegistered : facts.registeredUnderFederalLaw = false) :
    article14Paragraph3AssociationMayNominate facts = false := by
  cases h : facts.level <;>
    simp [article14Paragraph3AssociationMayNominate, h, hNotRegistered]

/-- A corresponding governing body or structural unit of an eligible
association may act as the initiative group for the relevant level. The
sentence of paragraph 3 expressly makes this independent of the unit's size. -/
structure Article14AssociationGoverningUnitFacts where
  association : Article14AssociationInitiativeFacts
  isGoverningBodyOrCorrespondingStructuralUnit : Bool
  unitCorrespondsToReferendumLevel : Bool
  deriving Repr

def article14Paragraph3GoverningUnitIsInitiativeGroup
    (facts : Article14AssociationGoverningUnitFacts) : Bool :=
  article14Paragraph3AssociationMayNominate facts.association &&
    facts.isGoverningBodyOrCorrespondingStructuralUnit &&
    facts.unitCorrespondsToReferendumLevel

theorem article14Paragraph3_eligible_association_governing_unit_is_initiative_group
    (facts : Article14AssociationGoverningUnitFacts)
    (hAssociation :
      article14Paragraph3AssociationMayNominate facts.association = true)
    (hGoverning :
      facts.isGoverningBodyOrCorrespondingStructuralUnit = true)
    (hLevel : facts.unitCorrespondsToReferendumLevel = true) :
    article14Paragraph3GoverningUnitIsInitiativeGroup facts = true := by
  simp [article14Paragraph3GoverningUnitIsInitiativeGroup,
    hAssociation, hGoverning, hLevel]

/-- Paragraph 4 names the legal instruments that identify the body receiving
supporting signatures. Their mapping to referendum level is kept explicit. -/
inductive Article14SignatureReceivingAuthority where
  | federalConstitutionalLaw
  | subjectLaw
  | municipalCharter
  | other
  deriving DecidableEq, Repr

def article14Paragraph4AuthorityMatchesLevel
    (level : ReferendumLevel)
    (authority : Article14SignatureReceivingAuthority) : Bool :=
  match level, authority with
  | .federal, .federalConstitutionalLaw => true
  | .subject, .subjectLaw => true
  | .local, .municipalCharter => true
  | _, _ => false

structure Article14Paragraph4Facts where
  level : ReferendumLevel
  receivingAuthority : Article14SignatureReceivingAuthority
  initiativeGroupFormedUnderParagraph3 : Bool
  supportingSignaturesSubmitted : Bool
  deriving Repr

/-- Paragraph 4 requires a paragraph-3 initiative group to submit participants'
supporting signatures to the body designated by the applicable legal instrument.
This does not assess the number or validity of signatures. -/
def article14Paragraph4SubmissionAssessment
    (facts : Article14Paragraph4Facts) : Bool :=
  article14Paragraph4AuthorityMatchesLevel
    facts.level facts.receivingAuthority &&
    facts.initiativeGroupFormedUnderParagraph3 &&
    facts.supportingSignaturesSubmitted

theorem article14Paragraph4_rejects_missing_supporting_signatures
    (facts : Article14Paragraph4Facts)
    (hMissing : facts.supportingSignaturesSubmitted = false) :
    article14Paragraph4SubmissionAssessment facts = false := by
  simp [article14Paragraph4SubmissionAssessment, hMissing]

theorem article14Paragraph4_rejects_wrong_receiving_authority
    (facts : Article14Paragraph4Facts)
    (hWrong :
      article14Paragraph4AuthorityMatchesLevel
        facts.level facts.receivingAuthority = false) :
    article14Paragraph4SubmissionAssessment facts = false := by
  simp [article14Paragraph4SubmissionAssessment, hWrong]

theorem article14Paragraph4_accepts_submission_by_group_to_level_authority
    (facts : Article14Paragraph4Facts)
    (hAuthority :
      article14Paragraph4AuthorityMatchesLevel
        facts.level facts.receivingAuthority = true)
    (hGroup : facts.initiativeGroupFormedUnderParagraph3 = true)
    (hSignatures : facts.supportingSignaturesSubmitted = true) :
    article14Paragraph4SubmissionAssessment facts = true := by
  simp [article14Paragraph4SubmissionAssessment,
    hAuthority, hGroup, hSignatures]

end RFElectionLaw
