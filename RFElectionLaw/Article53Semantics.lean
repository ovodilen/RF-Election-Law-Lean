import RFElectionLaw.Article53
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 53 of Federal Law 67-FZ.

This initial semantic layer separates the notice procedure, venue duties,
timely publication of the authority's schedule, equal venue access and
statutory refusal grounds. It does not infer a violation solely from the
fact that an event did not occur: an event can be cancelled, withdrawn or
not requested. The legal trigger and the relevant statutory duty are
explicit inputs.

The repository archive is a user-supplied HTTP copy without TLS
authentication. Notifications, responses, venue records, accessibility
and refusal grounds are not authenticated by Lean. Unknown facts remain
unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article53Semantics

open RFElectionLaw.Article19Semantics

def article53SemanticProvisionIds : List String :=
  [
  "article-53/paragraph-1"
  , "article-53/paragraph-2"
  , "article-53/paragraph-3"
  , "article-53/paragraph-4"
  , "article-53/paragraph-4.1"
  , "article-53/paragraph-5"
  , "article-53/paragraph-6"
  , "article-53/paragraph-7"
  , "article-53/paragraph-8"
  ]

theorem article53_semantic_inventory_matches_structural_coverage :
    article53SemanticProvisionIds = RFElectionLaw.article53Coverage.expectedProvisionIds := by
  decide

theorem article53_structural_coverage_is_valid :
    RFElectionLaw.article53Coverage.valid = true := by
  decide

/-! A public campaign event is covered only after the statutory organizer
and event category have been identified. A submitted notice is a procedural
trigger, not itself proof that the authority complied with its duties. -/

structure Article53PublicEventNoticeCase where
  eventFallsWithinStatutoryPublicEventCategory : Option Bool
  noticeSubmittedByEligibleOrganizer : Option Bool
  noticeSubmittedWithinApplicableTerm : Option Bool
  requiredEventInformationComplete : Option Bool
  deriving Repr

def article53PublicEventNoticeAssessment
    (facts : Article53PublicEventNoticeCase) : Assessment :=
  match facts.eventFallsWithinStatutoryPublicEventCategory with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.noticeSubmittedByEligibleOrganizer
        , facts.noticeSubmittedWithinApplicableTerm
        , facts.requiredEventInformationComplete
        ]
  | none => .unresolved

theorem article53_notice_requires_category_organizer_term_and_details :
    article53PublicEventNoticeAssessment
      { eventFallsWithinStatutoryPublicEventCategory := some true
        noticeSubmittedByEligibleOrganizer := some true
        noticeSubmittedWithinApplicableTerm := some true
        requiredEventInformationComplete := some true } = .satisfied ∧
    article53PublicEventNoticeAssessment
      { eventFallsWithinStatutoryPublicEventCategory := some true
        noticeSubmittedByEligibleOrganizer := some true
        noticeSubmittedWithinApplicableTerm := some false
        requiredEventInformationComplete := some true } = .violated ∧
    article53PublicEventNoticeAssessment
      { eventFallsWithinStatutoryPublicEventCategory := some false
        noticeSubmittedByEligibleOrganizer := none
        noticeSubmittedWithinApplicableTerm := none
        requiredEventInformationComplete := none } = .notApplicable ∧
    article53PublicEventNoticeAssessment
      { eventFallsWithinStatutoryPublicEventCategory := some true
        noticeSubmittedByEligibleOrganizer := some true
        noticeSubmittedWithinApplicableTerm := none
        requiredEventInformationComplete := some true } = .unresolved := by
  decide

/-! The competent authority's venue obligations are triggered by a
statutorily compliant notice. The facts about venue suitability, availability,
accessibility and equal access remain separate. -/

structure Article53VenueProvisionCase where
  validNoticeReceived : Option Bool
  competentAuthority : Option Bool
  suitableVenueProvided : Option Bool
  equalAccessForComparableActors : Option Bool
  accessibilityRequirementsSatisfied : Option Bool
  deriving Repr

def article53VenueProvisionAssessment
    (facts : Article53VenueProvisionCase) : Assessment :=
  match facts.validNoticeReceived with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.competentAuthority
        , facts.suitableVenueProvided
        , facts.equalAccessForComparableActors
        , facts.accessibilityRequirementsSatisfied
        ]
  | none => .unresolved

theorem article53_venue_provision_requires_competence_suitability_and_equality :
    article53VenueProvisionAssessment
      { validNoticeReceived := some true
        competentAuthority := some true
        suitableVenueProvided := some true
        equalAccessForComparableActors := some true
        accessibilityRequirementsSatisfied := some true } = .satisfied ∧
    article53VenueProvisionAssessment
      { validNoticeReceived := some true
        competentAuthority := some true
        suitableVenueProvided := some false
        equalAccessForComparableActors := some true
        accessibilityRequirementsSatisfied := some true } = .violated ∧
    article53VenueProvisionAssessment
      { validNoticeReceived := some true
        competentAuthority := some true
        suitableVenueProvided := some true
        equalAccessForComparableActors := none
        accessibilityRequirementsSatisfied := some true } = .unresolved ∧
    article53VenueProvisionAssessment
      { validNoticeReceived := some false
        competentAuthority := none
        suitableVenueProvided := none
        equalAccessForComparableActors := none
        accessibilityRequirementsSatisfied := none } = .notApplicable := by
  decide

/-! Any refusal must be based on a ground authorized by federal law and
must be communicated using the statutory procedure. The model requires
an identified legal ground; it does not allow an unclassified allegation
to become a lawful refusal. -/

structure Article53VenueRefusalCase where
  validNoticeReceived : Option Bool
  refusalIssued : Option Bool
  statutoryRefusalGroundEstablished : Option Bool
  reasonedNoticeDeliveredAsRequired : Option Bool
  deriving Repr

def article53VenueRefusalAssessment
    (facts : Article53VenueRefusalCase) : Assessment :=
  match facts.validNoticeReceived, facts.refusalIssued with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ facts.statutoryRefusalGroundEstablished
        , facts.reasonedNoticeDeliveredAsRequired
        ]
  | _, _ => .unresolved

theorem article53_refusal_requires_statutory_ground_and_reasoned_notice :
    article53VenueRefusalAssessment
      { validNoticeReceived := some true
        refusalIssued := some true
        statutoryRefusalGroundEstablished := some true
        reasonedNoticeDeliveredAsRequired := some true } = .satisfied ∧
    article53VenueRefusalAssessment
      { validNoticeReceived := some true
        refusalIssued := some true
        statutoryRefusalGroundEstablished := some false
        reasonedNoticeDeliveredAsRequired := some true } = .violated ∧
    article53VenueRefusalAssessment
      { validNoticeReceived := some true
        refusalIssued := some true
        statutoryRefusalGroundEstablished := none
        reasonedNoticeDeliveredAsRequired := some true } = .unresolved ∧
    article53VenueRefusalAssessment
      { validNoticeReceived := some true
        refusalIssued := some false
        statutoryRefusalGroundEstablished := none
        reasonedNoticeDeliveredAsRequired := none } = .satisfied := by
  decide

/-! The authority's schedule is a separate legal act. The schedule must
be communicated/published in the required manner and must preserve equal
opportunities; an absent schedule is unresolved until the applicable
statutory trigger and deadline facts are established. -/

def article53PublicEventScheduleAssessment
    (statutoryScheduleDutyTriggered : Option Bool)
    (scheduleAdoptedOrPublishedAsRequired : Option Bool)
    (schedulePreservesEqualAccess : Option Bool) : Assessment :=
  match statutoryScheduleDutyTriggered with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ scheduleAdoptedOrPublishedAsRequired
        , schedulePreservesEqualAccess
        ]
  | none => .unresolved

theorem article53_schedule_is_conditional_on_statutory_trigger :
    article53PublicEventScheduleAssessment (some true) (some true) (some true) = .satisfied ∧
    article53PublicEventScheduleAssessment (some true) (some false) (some true) = .violated ∧
    article53PublicEventScheduleAssessment (some false) none none = .notApplicable ∧
    article53PublicEventScheduleAssessment none none none = .unresolved := by
  decide

end RFElectionLaw.Article53Semantics
