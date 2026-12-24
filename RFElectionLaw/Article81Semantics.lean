import RFElectionLaw.Article81
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 81 of Federal Law No. 67-FZ.

This is a transition regime, not a timeless general rule. It models the
maximum life of commissions formed before the law, the special territory
trigger and CEC-authorised derogations, documentary alternatives, external
constraints on financial disclosure, shortened voting duration, and the
special treasury-account route. External acts and jurisdictional facts
remain explicit inputs.
-/

namespace RFElectionLaw.Article81Semantics

open RFElectionLaw.Article19Semantics

def article81SemanticProvisionIds : List String :=
  ["article-81/paragraph-1", "article-81/paragraph-2",
   "article-81/paragraph-3", "article-81/paragraph-4",
   "article-81/paragraph-5", "article-81/paragraph-6",
   "article-81/paragraph-7"]

def article81ActiveSemanticProvisionIds : List String :=
  article81SemanticProvisionIds.filter (· != "article-81/paragraph-2")

theorem article81_semantic_inventory_matches_structural_coverage :
    article81SemanticProvisionIds = RFElectionLaw.article81Coverage.expectedProvisionIds := by
  decide

theorem article81_repealed_paragraph_two_is_not_active :
    "article-81/paragraph-2" ∉ article81ActiveSemanticProvisionIds := by
  decide

theorem article81_structural_coverage_is_valid :
    RFElectionLaw.article81Coverage.valid = true := by
  decide

/-! Paragraph 1: a commission formed before the law remains empowered until
its original term expires, but never longer than five years from formation. -/

def article81LegacyCommissionRetentionPermitted
    (yearsSinceFormation : Nat)
    (originalTermStillRunning : Bool) : Bool :=
  article81PreviousCommissionTermAtMostFiveYears yearsSinceFormation &&
    originalTermStillRunning

def article81LegacyCommissionRetentionAssessment
    (commissionFormedBeforeEntryIntoForce originalTermStillRunning : Option Bool)
    (yearsSinceFormation : Nat)
    (vacantSeatsFilledUnderNewLaw : Option Bool) : Assessment :=
  match commissionFormedBeforeEntryIntoForce with
  | some false => .notApplicable
  | some true =>
      match originalTermStillRunning with
      | some true =>
          if article81PreviousCommissionTermAtMostFiveYears yearsSinceFormation then
            assessmentOf vacantSeatsFilledUnderNewLaw
          else
            .violated
      | some false => .violated
      | none => .unresolved
  | none => .unresolved

theorem article81_legacy_commission_maximum_and_original_term_both_apply :
    article81LegacyCommissionRetentionPermitted 5 true = true ∧
    article81LegacyCommissionRetentionPermitted 6 true = false ∧
    article81LegacyCommissionRetentionPermitted 4 false = false := by
  decide

/-! Paragraphs 3-4: exceptional rules require both the relevant territorial
scope and a valid regional legal act; alternative voter-ID documents are
available only when that act expressly provides for them. -/

structure Article81SpecialTerritoryCase where
  territoryCoveredByParagraph3 : Option Bool
  regionalLawOrExecutiveNormativeActExists : Option Bool
  cecProcedureOrDecisionFollowed : Option Bool
  alternativePublicAuthorityIdentityDocumentsUsed : Option Bool
  alternativeDocumentsAllowedByRegionalAct : Option Bool
  deriving Repr

def article81SpecialTerritoryAssessment (facts : Article81SpecialTerritoryCase) : Assessment :=
  match facts.territoryCoveredByParagraph3 with
  | some false => .notApplicable
  | some true =>
      allRequired
        [facts.regionalLawOrExecutiveNormativeActExists,
         facts.cecProcedureOrDecisionFollowed,
         match facts.alternativePublicAuthorityIdentityDocumentsUsed with
         | some false => some true
         | some true => facts.alternativeDocumentsAllowedByRegionalAct
         | none => none]
  | none => .unresolved

/-! Paragraph 5: a non-voluntary foreign restraint does not itself justify
refusal or list removal, where the candidate reports the blocked assets and
the circumstances preventing compliance. -/

def article81CandidateForeignAssetConstraintAssessment
    (specialTerritory : Option Bool)
    (foreignStateRestraintOrOtherExternalObstacle : Option Bool)
    (candidateDisclosedBlockedAssetsAndCircumstances : Option Bool) : Assessment :=
  match specialTerritory, foreignStateRestraintOrOtherExternalObstacle with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      assessmentOf candidateDisclosedBlockedAssetsAndCircumstances
  | _, _ => .unresolved

def article81ExternalObstacleCannotBeRegistrationGround
    (obstacleIndependentOfCandidateWill : Option Bool)
    (candidateMadeRequiredDisclosure : Option Bool) : Assessment :=
  match obstacleIndependentOfCandidateWill with
  | some false => .notApplicable
  | some true => assessmentOf candidateMadeRequiredDisclosure
  | none => .unresolved

/-! Paragraph 6: shortened voting duration is available only through the
specified regional legal act for the protected statutory purpose. -/

def article81ShortenedVotingDurationAssessment
    (specialTerritory : Option Bool)
    (regionalLegalActProvidesShorterDuration : Option Bool)
    (shortenedDurationApplied : Option Bool) : Assessment :=
  match specialTerritory with
  | some false => .notApplicable
  | some true =>
      match regionalLegalActProvidesShorterDuration with
      | some false => .notApplicable
      | some true => assessmentOf shortenedDurationApplied
      | none => .unresolved
  | none => .unresolved

/-! Paragraph 7: the special PSB account route is triggered only if the
territory is in paragraph 3 and no Bank of Russia settlement institution
serves the commission's area. -/

def article81SpecialTreasuryAccountAssessment
    (specialTerritory : Option Bool)
    (bankOfRussiaSettlementInstitutionAbsent : Option Bool)
    (accountOpenedAtPsbBranch : Option Bool)
    (higherCommissionTransactionControlProvided : Option Bool) : Assessment :=
  match specialTerritory, bankOfRussiaSettlementInstitutionAbsent with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      allRequired [accountOpenedAtPsbBranch, higherCommissionTransactionControlProvided]
  | _, _ => .unresolved

end RFElectionLaw.Article81Semantics
