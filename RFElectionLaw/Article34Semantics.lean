import RFElectionLaw.Article34
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 34 of Federal Law No. 67-FZ.

Current-text reference: ГАРАНТ (GARANT), Article 34:
https://base.garant.ru/184566/caed1f338455c425853a4f32b00aa739/

Cross-check of the current consolidated text (edition 26 July 2026):
https://actrf.ru/262301-ob-osnovnyh-garantiyah-izbiratelnyh-prav-i-prava-na-uchastie-statya-34

The repository base export remains a user-supplied HTTP copy without TLS
authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article34Semantics

open RFElectionLaw.Article19Semantics

def article34SemanticProvisionIds : List String :=
  [ "article-34/paragraph-1"
  , "article-34/paragraph-2"
  ]

theorem article34_semantic_inventory_matches_structural_coverage :
    article34SemanticProvisionIds = RFElectionLaw.article34Coverage.expectedProvisionIds := by
  decide

theorem article34_structural_coverage_is_valid :
    RFElectionLaw.article34Coverage.valid = true := by
  decide

/-! Paragraph 1: a self-nominated candidate notifies the election commission
where registration will take place and then collects signatures in support,
unless the specific Article 38(17) exception applies. -/

structure Article34SelfNominationCase where
  commissionWhereRegistrationOccursNotified : Option Bool
  notificationMadeInStatutoryProcedure : Option Bool
  Article38Paragraph17ExceptionApplies : Bool
  signaturesCollectedInSupport : Option Bool
  deriving Repr

def article34SelfNominationAssessment
    (facts : Article34SelfNominationCase) : Assessment :=
  allRequired
    [ facts.commissionWhereRegistrationOccursNotified
    , facts.notificationMadeInStatutoryProcedure
    , if facts.Article38Paragraph17ExceptionApplies then
        some true
      else
        facts.signaturesCollectedInSupport
    ]

theorem article34_self_nomination_requires_prior_commission_notice :
    article34SelfNominationAssessment
      { commissionWhereRegistrationOccursNotified := some true
        notificationMadeInStatutoryProcedure := some true
        Article38Paragraph17ExceptionApplies := false
        signaturesCollectedInSupport := some true } = .satisfied ∧
    article34SelfNominationAssessment
      { commissionWhereRegistrationOccursNotified := some false
        notificationMadeInStatutoryProcedure := some true
        Article38Paragraph17ExceptionApplies := false
        signaturesCollectedInSupport := some true } = .violated := by
  decide

theorem article34_article38_paragraph17_is_a_signature_collection_exception :
    article34SelfNominationAssessment
      { commissionWhereRegistrationOccursNotified := some true
        notificationMadeInStatutoryProcedure := some true
        Article38Paragraph17ExceptionApplies := true
        signaturesCollectedInSupport := some false } = .satisfied := by
  rfl

/-! Paragraph 2: the requirement to create a voter group is not automatic.
It exists only where a federal law provides it, and the required membership
threshold is the threshold fixed by that federal law. -/

structure Article34VoterGroupCase where
  federalLawRequiresVoterGroup : Bool
  groupCreated : Option Bool
  actualParticipants : Nat
  minimumParticipantsUnderFederalLaw : Nat
  groupFormedAccordingToFederalLaw : Option Bool
  deriving Repr

def article34VoterGroupAssessment (facts : Article34VoterGroupCase) : Assessment :=
  if !facts.federalLawRequiresVoterGroup then
    .notApplicable
  else
    allRequired
      [ facts.groupCreated
      , some (facts.actualParticipants ≥ facts.minimumParticipantsUnderFederalLaw)
      , facts.groupFormedAccordingToFederalLaw
      ]

theorem article34_voter_group_is_not_universal :
    article34VoterGroupAssessment
      { federalLawRequiresVoterGroup := false
        groupCreated := none
        actualParticipants := 0
        minimumParticipantsUnderFederalLaw := 500
        groupFormedAccordingToFederalLaw := none } = .notApplicable := by
  rfl

theorem article34_federal_group_membership_threshold_is_inclusive :
    article34VoterGroupAssessment
      { federalLawRequiresVoterGroup := true
        groupCreated := some true
        actualParticipants := 500
        minimumParticipantsUnderFederalLaw := 500
        groupFormedAccordingToFederalLaw := some true } = .satisfied ∧
    article34VoterGroupAssessment
      { federalLawRequiresVoterGroup := true
        groupCreated := some true
        actualParticipants := 499
        minimumParticipantsUnderFederalLaw := 500
        groupFormedAccordingToFederalLaw := some true } = .violated := by
  decide

theorem article34_missing_required_voter_group_prevents_support_route :
    article34VoterGroupAssessment
      { federalLawRequiresVoterGroup := true
        groupCreated := some false
        actualParticipants := 0
        minimumParticipantsUnderFederalLaw := 500
        groupFormedAccordingToFederalLaw := some false } = .violated := by
  rfl

end RFElectionLaw.Article34Semantics
