import RFElectionLaw.Article50
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 50 of Federal Law 67-FZ.

The structural Article50 module defines the exact provision scope.
This semantic layer keeps the general media-access conditions separate
from the detailed channel-specific rules in Articles 51 and 52. It uses
explicit inputs for the applicable election level, media type, statutory
allocation decision and proof of equal access; no universal airtime or
print-space quota is invented.

The repository archive is a user-supplied HTTP copy without TLS
authentication. Schedules, rates, contracts, payments and actual
publications remain explicit facts. Lean does not authenticate external
evidence. Unknown facts remain unresolved; data/coverage.json is unchanged.
-/

namespace RFElectionLaw.Article50Semantics

open RFElectionLaw.Article19Semantics

def article50SemanticProvisionIds : List String :=
  [
  "article-50/paragraph-1"
  , "article-50/paragraph-1.1"
  , "article-50/paragraph-1.2"
  , "article-50/paragraph-1.3"
  , "article-50/paragraph-1.3.a"
  , "article-50/paragraph-1.3.b"
  , "article-50/paragraph-2"
  , "article-50/paragraph-3"
  , "article-50/paragraph-4"
  , "article-50/paragraph-5"
  , "article-50/paragraph-6"
  , "article-50/paragraph-7"
  , "article-50/paragraph-7.a"
  , "article-50/paragraph-7.b"
  , "article-50/paragraph-7.v"
  , "article-50/paragraph-7.g"
  , "article-50/paragraph-7.d"
  , "article-50/paragraph-8"
  , "article-50/paragraph-9"
  , "article-50/paragraph-10"
  , "article-50/paragraph-11"
  , "article-50/paragraph-11.1"
  , "article-50/paragraph-12"
  ]

theorem article50_semantic_inventory_matches_structural_coverage :
    article50SemanticProvisionIds = RFElectionLaw.article50Coverage.expectedProvisionIds := by
  decide

theorem article50_structural_coverage_is_valid :
    RFElectionLaw.article50Coverage.valid = true := by
  decide

inductive Article50MediaKind where
  | television
  | radio
  | periodicPrint
  deriving BEq, DecidableEq, Repr

inductive Article50CampaignAccessMode where
  | freeStatutoryAllocation
  | paidFromElectionFund
  | noCampaignAccess
  deriving BEq, DecidableEq, Repr

structure Article50MediaAccessCase where
  mediaKind : Article50MediaKind
  campaignPeriodActive : Option Bool
  actorIsLegallyEligible : Option Bool
  mediaOrganizationIsCoveredByArticle50 : Option Bool
  accessMode : Article50CampaignAccessMode
  statutoryFreeAllocationGranted : Option Bool
  paidAccessAuthorizedByApplicableLaw : Option Bool
  paymentMadeFromRelevantElectionFund : Option Bool
  deriving Repr

def article50MediaAccessAssessment
    (facts : Article50MediaAccessCase) : Assessment :=
  match facts.campaignPeriodActive, facts.actorIsLegallyEligible,
        facts.mediaOrganizationIsCoveredByArticle50 with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .violated
  | some true, some true, some false => .notApplicable
  | some true, some true, some true =>
      match facts.accessMode with
      | .freeStatutoryAllocation =>
          assessmentOf facts.statutoryFreeAllocationGranted
      | .paidFromElectionFund =>
          allRequired
            [ facts.paidAccessAuthorizedByApplicableLaw
            , facts.paymentMadeFromRelevantElectionFund
            ]
      | .noCampaignAccess => .notApplicable
  | _, _, _ => .unresolved

theorem article50_free_and_paid_access_are_separate_legal_routes :
    article50MediaAccessAssessment
      { mediaKind := .television
        campaignPeriodActive := some true
        actorIsLegallyEligible := some true
        mediaOrganizationIsCoveredByArticle50 := some true
        accessMode := .freeStatutoryAllocation
        statutoryFreeAllocationGranted := some true
        paidAccessAuthorizedByApplicableLaw := none
        paymentMadeFromRelevantElectionFund := none } = .satisfied ∧
    article50MediaAccessAssessment
      { mediaKind := .radio
        campaignPeriodActive := some true
        actorIsLegallyEligible := some true
        mediaOrganizationIsCoveredByArticle50 := some true
        accessMode := .paidFromElectionFund
        statutoryFreeAllocationGranted := none
        paidAccessAuthorizedByApplicableLaw := some true
        paymentMadeFromRelevantElectionFund := some true } = .satisfied ∧
    article50MediaAccessAssessment
      { mediaKind := .periodicPrint
        campaignPeriodActive := some true
        actorIsLegallyEligible := some true
        mediaOrganizationIsCoveredByArticle50 := some true
        accessMode := .paidFromElectionFund
        statutoryFreeAllocationGranted := none
        paidAccessAuthorizedByApplicableLaw := some true
        paymentMadeFromRelevantElectionFund := some false } = .violated ∧
    article50MediaAccessAssessment
      { mediaKind := .television
        campaignPeriodActive := some true
        actorIsLegallyEligible := some true
        mediaOrganizationIsCoveredByArticle50 := some true
        accessMode := .paidFromElectionFund
        statutoryFreeAllocationGranted := none
        paidAccessAuthorizedByApplicableLaw := some true
        paymentMadeFromRelevantElectionFund := none } = .unresolved := by
  decide

/-! Any media organization's special rate and access conditions must be
assessed by comparing all similarly situated campaign actors. The actual
rate and equal-access findings are explicit facts; the model does not
assume that equal nominal prices alone prove non-discrimination. -/

def article50EqualAccessConditionsAssessment
    (sameConditionsForAllRelevantActors : Option Bool)
    (ratesDoNotExceedStatutoryCeiling : Option Bool)
    (requiredPriceAndPublicationConditionsPublished : Option Bool) : Assessment :=
  allRequired
    [ sameConditionsForAllRelevantActors
    , ratesDoNotExceedStatutoryCeiling
    , requiredPriceAndPublicationConditionsPublished
    ]

theorem article50_equal_access_rate_and_publication_conditions :
    article50EqualAccessConditionsAssessment (some true) (some true) (some true) = .satisfied ∧
    article50EqualAccessConditionsAssessment (some false) (some true) (some true) = .violated ∧
    article50EqualAccessConditionsAssessment (some true) (some false) (some true) = .violated ∧
    article50EqualAccessConditionsAssessment (some true) none (some true) = .unresolved := by
  decide

/-! Free allocation, any statutory minimum/maximum and the procedure for
distribution must be assessed against the applicable election level and
decision of the competent commission. -/

structure Article50FreeAllocationCase where
  commissionDecisionExists : Option Bool
  allocationProcedureCompliesWithApplicableLaw : Option Bool
  legallyRequiredQuantitySatisfied : Option Bool
  timingAndScheduleRequirementsSatisfied : Option Bool
  deriving Repr

def article50FreeAllocationAssessment
    (facts : Article50FreeAllocationCase) : Assessment :=
  match facts.commissionDecisionExists with
  | some false => .violated
  | some true =>
      allRequired
        [ facts.allocationProcedureCompliesWithApplicableLaw
        , facts.legallyRequiredQuantitySatisfied
        , facts.timingAndScheduleRequirementsSatisfied
        ]
  | none => .unresolved

theorem article50_free_allocation_requires_procedure_quantity_and_schedule :
    article50FreeAllocationAssessment
      { commissionDecisionExists := some true
        allocationProcedureCompliesWithApplicableLaw := some true
        legallyRequiredQuantitySatisfied := some true
        timingAndScheduleRequirementsSatisfied := some true } = .satisfied ∧
    article50FreeAllocationAssessment
      { commissionDecisionExists := some true
        allocationProcedureCompliesWithApplicableLaw := some true
        legallyRequiredQuantitySatisfied := some false
        timingAndScheduleRequirementsSatisfied := some true } = .violated ∧
    article50FreeAllocationAssessment
      { commissionDecisionExists := some true
        allocationProcedureCompliesWithApplicableLaw := some true
        legallyRequiredQuantitySatisfied := none
        timingAndScheduleRequirementsSatisfied := some true } = .unresolved := by
  decide

end RFElectionLaw.Article50Semantics
