import RFElectionLaw.Article51
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 51 of Federal Law 67-FZ.

Article 51 concerns television/radio campaign conditions. This model
separates free airtime, paid airtime, scheduling, joint campaigning events,
recording/publication and refusal/non-participation. Any quantitative
allocation is an explicit input determined by the law and relevant
commission schedule, rather than a hard-coded universal number.

The repository archive is a user-supplied HTTP copy without TLS
authentication. Schedules, recordings, broadcaster status, contracts and
payment evidence are not authenticated by Lean. Unknown facts remain
unresolved; data/coverage.json is unchanged.
-/

namespace RFElectionLaw.Article51Semantics

open RFElectionLaw.Article19Semantics

def article51SemanticProvisionIds : List String :=
  [
  "article-51/paragraph-1"
  , "article-51/paragraph-2"
  , "article-51/paragraph-3"
  , "article-51/paragraph-4"
  , "article-51/paragraph-4.1"
  , "article-51/paragraph-5"
  , "article-51/paragraph-5.1"
  , "article-51/paragraph-6"
  , "article-51/paragraph-7"
  , "article-51/paragraph-8"
  , "article-51/paragraph-9"
  , "article-51/paragraph-10"
  ]

theorem article51_semantic_inventory_matches_structural_coverage :
    article51SemanticProvisionIds = RFElectionLaw.article51Coverage.expectedProvisionIds := by
  decide

theorem article51_structural_coverage_is_valid :
    RFElectionLaw.article51Coverage.valid = true := by
  decide

/-! The free airtime entitlement depends on the legal category of the
broadcaster and the registered campaign actor. Eligibility and quantity
are separate predicates. -/

structure Article51FreeAirtimeCase where
  broadcasterIsStatutorilyCovered : Option Bool
  campaignActorIsRegisteredAndEligible : Option Bool
  freeAirtimeProvided : Option Bool
  legallyRequiredQuantityProvided : Option Bool
  deriving Repr

def article51FreeAirtimeAssessment
    (facts : Article51FreeAirtimeCase) : Assessment :=
  match facts.broadcasterIsStatutorilyCovered,
        facts.campaignActorIsRegisteredAndEligible with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.freeAirtimeProvided
        , facts.legallyRequiredQuantityProvided
        ]
  | _, _ => .unresolved

theorem article51_free_airtime_entitlement_depends_on_status_and_eligibility :
    article51FreeAirtimeAssessment
      { broadcasterIsStatutorilyCovered := some true
        campaignActorIsRegisteredAndEligible := some true
        freeAirtimeProvided := some true
        legallyRequiredQuantityProvided := some true } = .satisfied ∧
    article51FreeAirtimeAssessment
      { broadcasterIsStatutorilyCovered := some true
        campaignActorIsRegisteredAndEligible := some true
        freeAirtimeProvided := some false
        legallyRequiredQuantityProvided := some true } = .violated ∧
    article51FreeAirtimeAssessment
      { broadcasterIsStatutorilyCovered := some false
        campaignActorIsRegisteredAndEligible := some true
        freeAirtimeProvided := some false
        legallyRequiredQuantityProvided := some false } = .notApplicable ∧
    article51FreeAirtimeAssessment
      { broadcasterIsStatutorilyCovered := some true
        campaignActorIsRegisteredAndEligible := none
        freeAirtimeProvided := some true
        legallyRequiredQuantityProvided := some true } = .unresolved := by
  decide

/-! Scheduling and access rules are separately checked. Equal duration
alone is not the whole legal test: the commission schedule, sequence,
time of broadcast and comparable access conditions remain independent
facts. -/

structure Article51BroadcastScheduleCase where
  scheduleApprovedOrAgreedByCompetentCommission : Option Bool
  schedulePublishedInRequiredManner : Option Bool
  timeOfDayRulesObserved : Option Bool
  accessTermsEqualForComparableActors : Option Bool
  deriving Repr

def article51BroadcastScheduleAssessment
    (facts : Article51BroadcastScheduleCase) : Assessment :=
  allRequired
    [ facts.scheduleApprovedOrAgreedByCompetentCommission
    , facts.schedulePublishedInRequiredManner
    , facts.timeOfDayRulesObserved
    , facts.accessTermsEqualForComparableActors
    ]

theorem article51_broadcast_schedule_checks_each_independent_condition :
    article51BroadcastScheduleAssessment
      { scheduleApprovedOrAgreedByCompetentCommission := some true
        schedulePublishedInRequiredManner := some true
        timeOfDayRulesObserved := some true
        accessTermsEqualForComparableActors := some true } = .satisfied ∧
    article51BroadcastScheduleAssessment
      { scheduleApprovedOrAgreedByCompetentCommission := some true
        schedulePublishedInRequiredManner := some true
        timeOfDayRulesObserved := some false
        accessTermsEqualForComparableActors := some true } = .violated ∧
    article51BroadcastScheduleAssessment
      { scheduleApprovedOrAgreedByCompetentCommission := some true
        schedulePublishedInRequiredManner := none
        timeOfDayRulesObserved := some true
        accessTermsEqualForComparableActors := some true } = .unresolved := by
  decide

/-! Joint campaigning events and candidate debates are treated as a
distinct broadcast mode. The model tests equal participation opportunities,
proper notice, record preservation and any statutory consequence of a
candidate's refusal as separate facts. -/

structure Article51JointEventCase where
  jointEventAdvertisedAndNotifiedAsRequired : Option Bool
  equalParticipationOpportunityOffered : Option Bool
  eventConductedUnderPublishedRules : Option Bool
  eventRecordedWhenRequired : Option Bool
  refusalConsequenceAppliedOnlyAsStatuteAllows : Option Bool
  deriving Repr

def article51JointEventAssessment
    (facts : Article51JointEventCase) : Assessment :=
  allRequired
    [ facts.jointEventAdvertisedAndNotifiedAsRequired
    , facts.equalParticipationOpportunityOffered
    , facts.eventConductedUnderPublishedRules
    , facts.eventRecordedWhenRequired
    , facts.refusalConsequenceAppliedOnlyAsStatuteAllows
    ]

theorem article51_joint_event_observes_notice_equal_access_and_record :
    article51JointEventAssessment
      { jointEventAdvertisedAndNotifiedAsRequired := some true
        equalParticipationOpportunityOffered := some true
        eventConductedUnderPublishedRules := some true
        eventRecordedWhenRequired := some true
        refusalConsequenceAppliedOnlyAsStatuteAllows := some true } = .satisfied ∧
    article51JointEventAssessment
      { jointEventAdvertisedAndNotifiedAsRequired := some true
        equalParticipationOpportunityOffered := some false
        eventConductedUnderPublishedRules := some true
        eventRecordedWhenRequired := some true
        refusalConsequenceAppliedOnlyAsStatuteAllows := some true } = .violated ∧
    article51JointEventAssessment
      { jointEventAdvertisedAndNotifiedAsRequired := some true
        equalParticipationOpportunityOffered := some true
        eventConductedUnderPublishedRules := some true
        eventRecordedWhenRequired := none
        refusalConsequenceAppliedOnlyAsStatuteAllows := some true } = .unresolved := by
  decide

/-! Paid airtime must be lawful and paid from the relevant election/
referendum fund. The model keeps proof of the payment source independent
from publication price and access terms. -/

def article51PaidAirtimeAssessment
    (paidPlacementAuthorized : Option Bool)
    (paymentMadeFromRelevantFund : Option Bool)
    (publishedRateAndConditionsWereLawful : Option Bool) : Assessment :=
  allRequired
    [ paidPlacementAuthorized
    , paymentMadeFromRelevantFund
    , publishedRateAndConditionsWereLawful
    ]

theorem article51_paid_airtime_requires_authorization_fund_and_rate :
    article51PaidAirtimeAssessment (some true) (some true) (some true) = .satisfied ∧
    article51PaidAirtimeAssessment (some true) (some false) (some true) = .violated ∧
    article51PaidAirtimeAssessment (some true) (some true) none = .unresolved := by
  decide

end RFElectionLaw.Article51Semantics
