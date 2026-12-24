import RFElectionLaw.Article42
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 42 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/d80c797bffdb35d9d9a3d58e4b7c3c426d24c022/

Paragraph 2 makes additional referendum participant groups conditional on
regional/federal law; it does not create such groups universally. The six-month
registration rule applies to public associations eligible to operate as
groups. The law must also provide the corresponding opportunity to political
party governing bodies.

The archived source is a user-supplied HTTP copy without TLS authentication.
This module checks predicates and supplied facts; it does not authenticate
the association's charter, registration record, referendum level or law.
It does not update data/coverage.json.
-/

namespace RFElectionLaw.Article42Semantics

open RFElectionLaw.Article19Semantics

def article42SemanticProvisionIds : List String :=
  [ "article-42/paragraph-1"
  , "article-42/paragraph-2"
  ]

theorem article42_semantic_inventory_matches_structural_coverage :
    article42SemanticProvisionIds = RFElectionLaw.article42Coverage.expectedProvisionIds := by
  decide

theorem article42_structural_coverage_is_valid :
    RFElectionLaw.article42Coverage.valid = true := by
  decide

/-! Paragraph 1: members and authorized representatives of a registered
referendum initiative group may not use their official/service advantages
to advance or support the initiative or to obtain a particular answer to
the referendum question. -/

def article42InitiativeGroupAdvantageAssessment
    (actorIsInitiativeGroupMemberOrAuthorizedRepresentative : Option Bool)
    (officialOrServiceAdvantageUsed : Option Bool)
    (usedForReferendumInitiativeOrAnswerPurpose : Option Bool) : Assessment :=
  match actorIsInitiativeGroupMemberOrAuthorizedRepresentative,
        officialOrServiceAdvantageUsed,
        usedForReferendumInitiativeOrAnswerPurpose with
  | some false, _, _ => .notApplicable
  | some true, some true, some true => .violated
  | some true, some true, some true => .violated
  | some true, some false, _ => .satisfied
  | some true, _, some false => .satisfied
  | some true, _, some true => .unresolved
  | some true, _, none => .unresolved
  | none, _, _ => .unresolved

theorem article42_paragraph_1_bans_official_advantage_for_referendum_purposes :
    article42InitiativeGroupAdvantageAssessment (some true) (some true) (some true) = .violated ∧
    article42InitiativeGroupAdvantageAssessment (some true) (some false) (some true) = .satisfied ∧
    article42InitiativeGroupAdvantageAssessment (some true) (some true) (some false) = .satisfied ∧
    article42InitiativeGroupAdvantageAssessment (some false) (some true) (some true) = .notApplicable ∧
    article42InitiativeGroupAdvantageAssessment (some true) (some true) none = .unresolved := by
  decide

/-! Paragraph 2: other participant groups are not created automatically.
Their existence depends on the applicable law and registration by the
referendum commission after the initiative group has been registered. -/

structure Article42OtherGroupCreationCase where
  creationAttempted : Option Bool
  applicableLawProvidesForOtherGroups : Option Bool
  initiativeGroupAlreadyRegistered : Option Bool
  otherGroupCreatedAfterInitiativeGroupRegistration : Option Bool
  referendumCommissionRegisteredOtherGroup : Option Bool
  deriving Repr

def article42OtherGroupCreationAssessment
    (facts : Article42OtherGroupCreationCase) : Assessment :=
  match facts.creationAttempted with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.applicableLawProvidesForOtherGroups
        , facts.initiativeGroupAlreadyRegistered
        , facts.otherGroupCreatedAfterInitiativeGroupRegistration
        , facts.referendumCommissionRegisteredOtherGroup
        ]
  | none => .unresolved

/-! A public association's governing body or structural unit may act as
such a group only where its charter provides for participation in elections
and/or referenda, it is registered at the referendum level or higher, and
its registration predates the initiative application by at least six months.
Political party governing bodies have a distinct statutory guarantee:
the applicable law must provide for their ability to act as such a group. -/

inductive Article42OtherGroupSource where
  | publicAssociation
  | politicalParty
  | other
  deriving BEq, DecidableEq, Repr

structure Article42OtherGroupSourceCase where
  source : Article42OtherGroupSource
  charterProvidesElectionOrReferendumParticipation : Option Bool
  registrationAtReferendumLevelOrHigher : Option Bool
  registeredAtLeastSixMonthsBeforeInitiativeApplication : Option Bool
  applicableLawAllowsPartyGoverningBodies : Option Bool
  partyGoverningBodyCorrespondsToReferendumLevel : Option Bool
  deriving Repr

def article42OtherGroupSourceEligibilityAssessment
    (facts : Article42OtherGroupSourceCase) : Assessment :=
  match facts.source with
  | .publicAssociation =>
      allRequired
        [ facts.charterProvidesElectionOrReferendumParticipation
        , facts.registrationAtReferendumLevelOrHigher
        , facts.registeredAtLeastSixMonthsBeforeInitiativeApplication
        ]
  | .politicalParty =>
      allRequired
        [ facts.applicableLawAllowsPartyGoverningBodies
        , facts.partyGoverningBodyCorrespondsToReferendumLevel
        ]
  | .other => .unresolved

theorem article42_paragraph_2_public_association_six_month_rule_and_party_guarantee :
    article42OtherGroupSourceEligibilityAssessment
      { source := .publicAssociation
        charterProvidesElectionOrReferendumParticipation := some true
        registrationAtReferendumLevelOrHigher := some true
        registeredAtLeastSixMonthsBeforeInitiativeApplication := some true
        applicableLawAllowsPartyGoverningBodies := none
        partyGoverningBodyCorrespondsToReferendumLevel := none } = .satisfied ∧
    article42OtherGroupSourceEligibilityAssessment
      { source := .publicAssociation
        charterProvidesElectionOrReferendumParticipation := some true
        registrationAtReferendumLevelOrHigher := some true
        registeredAtLeastSixMonthsBeforeInitiativeApplication := some false
        applicableLawAllowsPartyGoverningBodies := none
        partyGoverningBodyCorrespondsToReferendumLevel := none } = .violated ∧
    article42OtherGroupSourceEligibilityAssessment
      { source := .politicalParty
        charterProvidesElectionOrReferendumParticipation := none
        registrationAtReferendumLevelOrHigher := none
        registeredAtLeastSixMonthsBeforeInitiativeApplication := none
        applicableLawAllowsPartyGoverningBodies := some true
        partyGoverningBodyCorrespondsToReferendumLevel := some true } = .satisfied ∧
    article42OtherGroupSourceEligibilityAssessment
      { source := .politicalParty
        charterProvidesElectionOrReferendumParticipation := none
        registrationAtReferendumLevelOrHigher := none
        registeredAtLeastSixMonthsBeforeInitiativeApplication := none
        applicableLawAllowsPartyGoverningBodies := some false
        partyGoverningBodyCorrespondsToReferendumLevel := some true } = .violated ∧
    article42OtherGroupSourceEligibilityAssessment
      { source := .other
        charterProvidesElectionOrReferendumParticipation := none
        registrationAtReferendumLevelOrHigher := none
        registeredAtLeastSixMonthsBeforeInitiativeApplication := none
        applicableLawAllowsPartyGoverningBodies := none
        partyGoverningBodyCorrespondsToReferendumLevel := none } = .unresolved := by
  decide

/-! Once another group has been registered, the legal provisions governing
the registered initiative group, its members and authorized representatives
also apply unless the Federal Law itself provides otherwise. -/

def article42InitiativeGroupRulesExtensionAssessment
    (otherGroupRegistered : Option Bool)
    (federalLawProvidesDifferentRule : Option Bool)
    (initiativeGroupPostRegistrationRulesApplied : Option Bool) : Assessment :=
  match otherGroupRegistered with
  | some false => .notApplicable
  | some true =>
      match federalLawProvidesDifferentRule with
      | some true => .satisfied
      | some false => assessmentOf initiativeGroupPostRegistrationRulesApplied
      | none => .unresolved
  | none => .unresolved

theorem article42_paragraph_2_initiative_group_rules_extend_unless_federal_law_says_otherwise :
    article42InitiativeGroupRulesExtensionAssessment (some true) (some false) (some true) = .satisfied ∧
    article42InitiativeGroupRulesExtensionAssessment (some true) (some false) (some false) = .violated ∧
    article42InitiativeGroupRulesExtensionAssessment (some true) (some true) none = .satisfied ∧
    article42InitiativeGroupRulesExtensionAssessment (some false) none none = .notApplicable ∧
    article42InitiativeGroupRulesExtensionAssessment (some true) none (some true) = .unresolved := by
  decide

end RFElectionLaw.Article42Semantics
