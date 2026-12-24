import RFElectionLaw.Article52
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 52 of Federal Law 67-FZ.

This initial semantic layer separates free print space from paid
publication, candidate eligibility from the publisher's status, equal
access from the rate ceiling, and actual payment from contractual
authorization. Exact print-area quotas, category thresholds and schedule
conditions remain explicit legal facts until they are attached to the
corresponding clause-specific inventory nodes.

The repository archive is a user-supplied HTTP copy without TLS
authentication. Contracts, invoices, schedules and actual publications
are not authenticated by Lean. Unknown facts remain unresolved.
No data/coverage.json changes.
-/

namespace RFElectionLaw.Article52Semantics

open RFElectionLaw.Article19Semantics

def article52SemanticProvisionIds : List String :=
  [
  "article-52/paragraph-1"
  , "article-52/paragraph-2"
  , "article-52/paragraph-3"
  , "article-52/paragraph-4"
  , "article-52/paragraph-5"
  , "article-52/paragraph-6"
  , "article-52/paragraph-7"
  , "article-52/paragraph-8"
  ]

theorem article52_semantic_inventory_matches_structural_coverage :
    article52SemanticProvisionIds = RFElectionLaw.article52Coverage.expectedProvisionIds := by
  decide

theorem article52_structural_coverage_is_valid :
    RFElectionLaw.article52Coverage.valid = true := by
  decide

inductive Article52PrintAccessMode where
  | freeAllocation
  | paidPlacement
  | noPlacement
  deriving BEq, DecidableEq, Repr

structure Article52PrintAccessCase where
  periodicalIsStatutorilyCovered : Option Bool
  campaignActorIsRegisteredAndEligible : Option Bool
  campaignPeriodActive : Option Bool
  mode : Article52PrintAccessMode
  freeSpaceAllocatedAccordingToLaw : Option Bool
  paymentAuthorizedUnderApplicableLaw : Option Bool
  paymentMadeFromRelevantFund : Option Bool
  deriving Repr

def article52PrintAccessAssessment
    (facts : Article52PrintAccessCase) : Assessment :=
  match facts.periodicalIsStatutorilyCovered,
        facts.campaignActorIsRegisteredAndEligible,
        facts.campaignPeriodActive with
  | some false, _, _ => .notApplicable
  | _, some false, _ => .notApplicable
  | _, _, some false => .notApplicable
  | some true, some true, some true =>
      match facts.mode with
      | .freeAllocation => assessmentOf facts.freeSpaceAllocatedAccordingToLaw
      | .paidPlacement =>
          allRequired
            [ facts.paymentAuthorizedUnderApplicableLaw
            , facts.paymentMadeFromRelevantFund
            ]
      | .noPlacement => .notApplicable
  | _, _, _ => .unresolved

theorem article52_free_and_paid_print_placement_are_distinct :
    article52PrintAccessAssessment
      { periodicalIsStatutorilyCovered := some true
        campaignActorIsRegisteredAndEligible := some true
        campaignPeriodActive := some true
        mode := .freeAllocation
        freeSpaceAllocatedAccordingToLaw := some true
        paymentAuthorizedUnderApplicableLaw := none
        paymentMadeFromRelevantFund := none } = .satisfied ∧
    article52PrintAccessAssessment
      { periodicalIsStatutorilyCovered := some true
        campaignActorIsRegisteredAndEligible := some true
        campaignPeriodActive := some true
        mode := .paidPlacement
        freeSpaceAllocatedAccordingToLaw := none
        paymentAuthorizedUnderApplicableLaw := some true
        paymentMadeFromRelevantFund := some true } = .satisfied ∧
    article52PrintAccessAssessment
      { periodicalIsStatutorilyCovered := some true
        campaignActorIsRegisteredAndEligible := some true
        campaignPeriodActive := some true
        mode := .paidPlacement
        freeSpaceAllocatedAccordingToLaw := none
        paymentAuthorizedUnderApplicableLaw := some true
        paymentMadeFromRelevantFund := some false } = .violated := by
  decide

/-! All comparable participants must have access under equal conditions;
advertising prices must remain within the statutory ceiling and be
published in the required manner. These are independent conditions. -/

def article52PrintEqualConditionsAssessment
    (conditionsEqualAcrossComparableActors : Option Bool)
    (rateWithinStatutoryCeiling : Option Bool)
    (priceAndTermsPublishedAsRequired : Option Bool) : Assessment :=
  allRequired
    [ conditionsEqualAcrossComparableActors
    , rateWithinStatutoryCeiling
    , priceAndTermsPublishedAsRequired
    ]

theorem article52_print_rates_and_equal_access_are_independent :
    article52PrintEqualConditionsAssessment (some true) (some true) (some true) = .satisfied ∧
    article52PrintEqualConditionsAssessment (some false) (some true) (some true) = .violated ∧
    article52PrintEqualConditionsAssessment (some true) (some false) (some true) = .violated ∧
    article52PrintEqualConditionsAssessment (some true) none (some true) = .unresolved := by
  decide

/-! A free print-space allotment needs both the legally competent decision
and the proper distribution process. The exact mandatory area/share is
supplied as a separately verified proposition. -/

structure Article52FreeSpaceCase where
  competentCommissionDecisionExists : Option Bool
  distributionProcedureCompliesWithLaw : Option Bool
  requiredAreaOrShareProvided : Option Bool
  publicationTimingCompliesWithLaw : Option Bool
  deriving Repr

def article52FreeSpaceAssessment (facts : Article52FreeSpaceCase) : Assessment :=
  allRequired
    [ facts.competentCommissionDecisionExists
    , facts.distributionProcedureCompliesWithLaw
    , facts.requiredAreaOrShareProvided
    , facts.publicationTimingCompliesWithLaw
    ]

theorem article52_free_space_needs_decision_distribution_quota_and_timing :
    article52FreeSpaceAssessment
      { competentCommissionDecisionExists := some true
        distributionProcedureCompliesWithLaw := some true
        requiredAreaOrShareProvided := some true
        publicationTimingCompliesWithLaw := some true } = .satisfied ∧
    article52FreeSpaceAssessment
      { competentCommissionDecisionExists := some true
        distributionProcedureCompliesWithLaw := some true
        requiredAreaOrShareProvided := some false
        publicationTimingCompliesWithLaw := some true } = .violated ∧
    article52FreeSpaceAssessment
      { competentCommissionDecisionExists := some true
        distributionProcedureCompliesWithLaw := some true
        requiredAreaOrShareProvided := none
        publicationTimingCompliesWithLaw := some true } = .unresolved := by
  decide

end RFElectionLaw.Article52Semantics
