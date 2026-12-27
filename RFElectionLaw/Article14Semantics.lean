import RFElectionLaw.Article14
import RFElectionLaw.Semantics.Assessment

/-!
Evidence-aware executable semantics for Article 14 of Federal Law No. 67-FZ.

The existing Article14.lean Bool API remains unchanged. This layer preserves
unknown citizenship, suffrage, registration, charter, authority and submission
facts as unresolved. A right or permission is assessed as exercised only when
the corresponding action is known to have been attempted.
-/

namespace RFElectionLaw.Article14Semantics

open RFElectionLaw.Semantics

abbrev Assessment := RFElectionLaw.Semantics.Assessment

/-! Article 14(1): initiative belongs to Russian citizens who have the right
to participate in the corresponding referendum. -/

structure Paragraph1Evidence where
  initiatorIsCitizenOrGroup : Option Bool
  allInitiatorsAreRussianCitizens : Option Bool
  hasRightToParticipateInReferendum : Option Bool
  initiativeRightClaimed : Option Bool
  deriving Repr

def paragraph1Conditions (facts : Paragraph1Evidence) : Option Bool :=
  andFacts
    [ facts.initiatorIsCitizenOrGroup
    , facts.allInitiatorsAreRussianCitizens
    , facts.hasRightToParticipateInReferendum
    ]

def paragraph1Assessment (facts : Paragraph1Evidence) : Assessment :=
  conditionalPermission (some true) facts.initiativeRightClaimed
    (paragraph1Conditions facts)

theorem article14_p1_unknown_suffrage_is_not_rejected_as_false :
    paragraph1Assessment
      { initiatorIsCitizenOrGroup := some true
        allInitiatorsAreRussianCitizens := some true
        hasRightToParticipateInReferendum := none
        initiativeRightClaimed := some true } = .unresolved := by
  rfl

theorem article14_p1_no_claim_is_not_a_breach :
    paragraph1Assessment
      { initiatorIsCitizenOrGroup := none
        allInitiatorsAreRussianCitizens := none
        hasRightToParticipateInReferendum := none
        initiativeRightClaimed := some false } = .notApplicable := by
  rfl

/-! Article 14(2): an additional subject may initiate only when a federal law
grants this right. The grant's existence is not inferred from absence. -/

structure Paragraph2Evidence where
  otherSubjectClaimsInitiativeRight : Option Bool
  grantedByFederalLaw : Option Bool
  deriving Repr

def paragraph2Assessment (facts : Paragraph2Evidence) : Assessment :=
  conditionalPermission (some true) facts.otherSubjectClaimsInitiativeRight
    facts.grantedByFederalLaw

theorem article14_p2_unidentified_federal_grant_stays_unresolved :
    paragraph2Assessment
      { otherSubjectClaimsInitiativeRight := some true
        grantedByFederalLaw := none } = .unresolved := by
  rfl

theorem article14_p2_other_subject_without_federal_grant_is_violated :
    paragraph2Assessment
      { otherSubjectClaimsInitiativeRight := some true
        grantedByFederalLaw := some false } = .violated := by
  rfl

/-! Article 14(3): citizen initiative groups and association-led initiative
groups are separate routes. Numeric group composition is delegated to the
legislation expressly named by the federal provision. -/

/-- Article 14(3) delegates the minimum group size to a different
instrument depending on referendum level. The source and its applicability
are explicit evidence; the numeric threshold is supplied by that instrument. -/
inductive Article14MembershipThresholdSource where
  | federalConstitutionalLaw
  | subjectLaw
  | other
  deriving BEq, DecidableEq, Repr

def membershipThresholdSourceMatches
    (level : ReferendumLevel)
    (source : Option Article14MembershipThresholdSource) : Option Bool :=
  match level, source with
  | .federal, some .federalConstitutionalLaw => some true
  | .subject, some .subjectLaw => some true
  | .local, some .subjectLaw => some true
  | _, some _ => some false
  | _, none => none

def membershipCountMeetsThreshold
    (actualMembers minimumRequiredMembers : Option Nat) : Option Bool :=
  match actualMembers, minimumRequiredMembers with
  | some actual, some minimum => some (0 < minimum && minimum ≤ actual)
  | _, _ => none

structure Paragraph3CitizenGroupEvidence where
  level : ReferendumLevel
  originatorIsCitizenOrGroup : Option Bool
  allMembersAreRussianCitizens : Option Bool
  allMembersHaveReferendumRight : Option Bool
  thresholdSource : Option Article14MembershipThresholdSource
  thresholdSourceCurrentAndApplicable : Option Bool
  minimumRequiredMembers : Option Nat
  actualMembers : Option Nat
  groupFormationAttempted : Option Bool
  deriving Repr

def paragraph3CitizenGroupConditions
    (facts : Paragraph3CitizenGroupEvidence) : Option Bool :=
  andFacts
    [ facts.originatorIsCitizenOrGroup
    , facts.allMembersAreRussianCitizens
    , facts.allMembersHaveReferendumRight
    , membershipThresholdSourceMatches facts.level facts.thresholdSource
    , facts.thresholdSourceCurrentAndApplicable
    , membershipCountMeetsThreshold facts.actualMembers facts.minimumRequiredMembers
    ]

def paragraph3CitizenGroupAssessment
    (facts : Paragraph3CitizenGroupEvidence) : Assessment :=
  conditionalPermission (some true) facts.groupFormationAttempted
    (paragraph3CitizenGroupConditions facts)

theorem article14_p3_citizen_group_unknown_size_rule_is_unresolved :
    paragraph3CitizenGroupAssessment
      { level := .subject
        originatorIsCitizenOrGroup := some true
        allMembersAreRussianCitizens := some true
        allMembersHaveReferendumRight := some true
        thresholdSource := some .subjectLaw
        thresholdSourceCurrentAndApplicable := some true
        minimumRequiredMembers := none
        actualMembers := some 300
        groupFormationAttempted := some true } = .unresolved := by
  rfl

theorem article14_p3_citizen_group_below_minimum_is_violated :
    paragraph3CitizenGroupAssessment
      { level := .subject
        originatorIsCitizenOrGroup := some true
        allMembersAreRussianCitizens := some true
        allMembersHaveReferendumRight := some true
        thresholdSource := some .subjectLaw
        thresholdSourceCurrentAndApplicable := some true
        minimumRequiredMembers := some 300
        actualMembers := some 299
        groupFormationAttempted := some true } = .violated := by
  decide

theorem article14_p3_citizen_group_exact_minimum_is_satisfied :
    paragraph3CitizenGroupAssessment
      { level := .federal
        originatorIsCitizenOrGroup := some true
        allMembersAreRussianCitizens := some true
        allMembersHaveReferendumRight := some true
        thresholdSource := some .federalConstitutionalLaw
        thresholdSourceCurrentAndApplicable := some true
        minimumRequiredMembers := some 300
        actualMembers := some 300
        groupFormationAttempted := some true } = .satisfied := by
  decide

theorem article14_p3_citizen_group_wrong_threshold_source_is_violated :
    paragraph3CitizenGroupAssessment
      { level := .federal
        originatorIsCitizenOrGroup := some true
        allMembersAreRussianCitizens := some true
        allMembersHaveReferendumRight := some true
        thresholdSource := some .subjectLaw
        thresholdSourceCurrentAndApplicable := some true
        minimumRequiredMembers := some 300
        actualMembers := some 300
        groupFormationAttempted := some true } = .violated := by
  decide

def associationKindAllowed
    (kind : Option Article14AssociationKind)
    (charterProvidesElectionOrReferendumParticipation : Option Bool) :
    Option Bool :=
  match kind with
  | none => none
  | some .electoralAssociation => some true
  | some .otherPublicAssociation => charterProvidesElectionOrReferendumParticipation
  | some .other => some false

structure Paragraph3AssociationEvidence where
  level : ReferendumLevel
  kind : Option Article14AssociationKind
  charterProvidesElectionOrReferendumParticipation : Option Bool
  registeredUnderFederalLaw : Option Bool
  registeredAtSameOrHigherLevel : Option Bool
  registeredAtLeastOneYearBeforeGroupFormation : Option Bool
  nominationAttempted : Option Bool
  deriving Repr

def paragraph3AssociationConditions
    (facts : Paragraph3AssociationEvidence) : Option Bool :=
  andFacts
    [ associationKindAllowed facts.kind
        facts.charterProvidesElectionOrReferendumParticipation
    , facts.registeredUnderFederalLaw
    , facts.registeredAtSameOrHigherLevel
    , facts.registeredAtLeastOneYearBeforeGroupFormation
    ]

def paragraph3AssociationAssessment
    (facts : Paragraph3AssociationEvidence) : Assessment :=
  let levelTrigger :=
    match facts.level with
    | .federal => some false
    | .subject | .local => some true
  conditionalPermission levelTrigger facts.nominationAttempted
    (paragraph3AssociationConditions facts)

theorem article14_p3_federal_association_route_is_not_applicable :
    paragraph3AssociationAssessment
      { level := .federal
        kind := some .electoralAssociation
        charterProvidesElectionOrReferendumParticipation := some true
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := some true
        nominationAttempted := some false } = .notApplicable := by
  rfl

theorem article14_p3_unknown_federal_association_attempt_stays_unresolved :
    paragraph3AssociationAssessment
      { level := .federal
        kind := some .electoralAssociation
        charterProvidesElectionOrReferendumParticipation := some true
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := some true
        nominationAttempted := none } = .unresolved := by
  rfl

theorem article14_p3_missing_registration_date_is_unresolved :
    paragraph3AssociationAssessment
      { level := .subject
        kind := some .electoralAssociation
        charterProvidesElectionOrReferendumParticipation := none
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := none
        nominationAttempted := some true } = .unresolved := by
  rfl

theorem article14_p3_known_short_registration_period_is_violated :
    paragraph3AssociationAssessment
      { level := .local
        kind := some .electoralAssociation
        charterProvidesElectionOrReferendumParticipation := none
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := some false
        nominationAttempted := some true } = .violated := by
  rfl

theorem article14_p3_unknown_association_kind_stays_unresolved :
    paragraph3AssociationAssessment
      { level := .subject
        kind := none
        charterProvidesElectionOrReferendumParticipation := some true
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := some true
        nominationAttempted := some true } = .unresolved := by
  rfl

theorem article14_p3_known_other_association_is_violated :
    paragraph3AssociationAssessment
      { level := .subject
        kind := some .other
        charterProvidesElectionOrReferendumParticipation := some true
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := some true
        nominationAttempted := some true } = .violated := by
  rfl

theorem article14_p3_other_public_association_needs_charter_purpose :
    paragraph3AssociationAssessment
      { level := .subject
        kind := some .otherPublicAssociation
        charterProvidesElectionOrReferendumParticipation := none
        registeredUnderFederalLaw := some true
        registeredAtSameOrHigherLevel := some true
        registeredAtLeastOneYearBeforeGroupFormation := some true
        nominationAttempted := some true } = .unresolved := by
  rfl

structure Paragraph3GoverningUnitEvidence where
  association : Paragraph3AssociationEvidence
  isGoverningBodyOrCorrespondingStructuralUnit : Option Bool
  unitCorrespondsToReferendumLevel : Option Bool
  actsAsInitiativeGroup : Option Bool
  deriving Repr

def paragraph3GoverningUnitAssessment
    (facts : Paragraph3GoverningUnitEvidence) : Assessment :=
  conditionalPermission
    (match facts.association.level with
     | .federal => some false
     | .subject | .local => some true)
    facts.actsAsInitiativeGroup
    (andFacts
      [ paragraph3AssociationConditions facts.association
      , facts.isGoverningBodyOrCorrespondingStructuralUnit
      , facts.unitCorrespondsToReferendumLevel
      ])

theorem article14_p3_unknown_governing_unit_status_is_unresolved :
    paragraph3GoverningUnitAssessment
      { association :=
          { level := .local
            kind := some .electoralAssociation
            charterProvidesElectionOrReferendumParticipation := none
            registeredUnderFederalLaw := some true
            registeredAtSameOrHigherLevel := some true
            registeredAtLeastOneYearBeforeGroupFormation := some true
            nominationAttempted := some true }
        isGoverningBodyOrCorrespondingStructuralUnit := none
        unitCorrespondsToReferendumLevel := some true
        actsAsInitiativeGroup := some true } = .unresolved := by
  rfl

/-! Article 14(4): once a paragraph-3 initiative group seeks appointment, it
must submit supporting signatures to the authority established by the
applicable federal constitutional law, subject law or municipal charter.
This module does not infer a signature count or signature validity. -/

structure Paragraph4Evidence where
  level : ReferendumLevel
  receivingAuthority : Option Article14SignatureReceivingAuthority
  initiativeGroupFormedUnderParagraph3 : Option Bool
  appointmentRequested : Option Bool
  supportingSignaturesSubmitted : Option Bool
  deriving Repr

def paragraph4Assessment (facts : Paragraph4Evidence) : Assessment :=
  conditionalDuty
    (andFact facts.initiativeGroupFormedUnderParagraph3 facts.appointmentRequested)
    (andFact
      (facts.receivingAuthority.map (fun authority =>
        article14Paragraph4AuthorityMatchesLevel facts.level authority))
      facts.supportingSignaturesSubmitted)

theorem article14_p4_unknown_group_status_stays_unresolved :
    paragraph4Assessment
      { level := .local
        receivingAuthority := some .municipalCharter
        initiativeGroupFormedUnderParagraph3 := none
        appointmentRequested := some true
        supportingSignaturesSubmitted := some true } = .unresolved := by
  rfl

theorem article14_p4_unknown_receiving_authority_stays_unresolved :
    paragraph4Assessment
      { level := .local
        receivingAuthority := none
        initiativeGroupFormedUnderParagraph3 := some true
        appointmentRequested := some true
        supportingSignaturesSubmitted := some true } = .unresolved := by
  rfl

theorem article14_p4_wrong_receiving_authority_is_violated :
    paragraph4Assessment
      { level := .local
        receivingAuthority := some .subjectLaw
        initiativeGroupFormedUnderParagraph3 := some true
        appointmentRequested := some true
        supportingSignaturesSubmitted := some true } = .violated := by
  rfl

theorem article14_p4_no_signatures_after_group_formation_is_violated :
    paragraph4Assessment
      { level := .federal
        receivingAuthority := some .federalConstitutionalLaw
        initiativeGroupFormedUnderParagraph3 := some true
        appointmentRequested := some true
        supportingSignaturesSubmitted := some false } = .violated := by
  rfl

theorem article14_p4_no_appointment_request_does_not_make_signatures_overdue :
    paragraph4Assessment
      { level := .local
        receivingAuthority := some .municipalCharter
        initiativeGroupFormedUnderParagraph3 := some true
        appointmentRequested := some false
        supportingSignaturesSubmitted := some false } = .notApplicable := by
  rfl

theorem article14_p4_unknown_appointment_request_stays_unresolved :
    paragraph4Assessment
      { level := .local
        receivingAuthority := some .municipalCharter
        initiativeGroupFormedUnderParagraph3 := some true
        appointmentRequested := none
        supportingSignaturesSubmitted := some false } = .unresolved := by
  rfl

end RFElectionLaw.Article14Semantics
