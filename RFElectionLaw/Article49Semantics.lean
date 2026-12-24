import RFElectionLaw.Article49
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 49 of Federal Law 67-FZ.

Article 49 distinguishes the general campaign period from the shorter
period in which campaigning may be conducted through mass media. The
concrete legal start event and the end boundary (local midnight one day
before voting) are supplied explicitly; this module does not perform
calendar arithmetic or infer a time zone.

The repository archive is a user-supplied HTTP copy without TLS
authentication. The module does not authenticate nomination decisions,
referendum-group registration, media schedules or voting calendars.
Unknown facts remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article49Semantics

open RFElectionLaw.Article19Semantics

def article49SemanticProvisionIds : List String :=
  [
  "article-49/paragraph-1"
  , "article-49/paragraph-2"
  , "article-49/paragraph-3"
  , "article-49/paragraph-4"
  , "article-49/paragraph-5"
  ]

theorem article49_semantic_inventory_matches_structural_coverage :
    article49SemanticProvisionIds = RFElectionLaw.article49Coverage.expectedProvisionIds := by
  decide

theorem article49_structural_coverage_is_valid :
    RFElectionLaw.article49Coverage.valid = true := by
  decide

/-! The general campaign period starts on the legally specified nomination
or initiative-group creation event and ends at local midnight one day
before voting. These event and boundary facts are inputs, not inferred dates. -/

structure Article49GeneralPeriodCase where
  campaignTriggerOccurred : Option Bool
  triggerIsStatutoryNominationOrGroupCreation : Option Bool
  campaignEndBoundaryHasNotBeenReached : Option Bool
  deriving Repr

def article49GeneralCampaignPeriodAssessment
    (facts : Article49GeneralPeriodCase) : Assessment :=
  allRequired
    [ facts.campaignTriggerOccurred
    , facts.triggerIsStatutoryNominationOrGroupCreation
    , facts.campaignEndBoundaryHasNotBeenReached
    ]

theorem article49_general_period_has_legal_start_event_and_pre_cutoff_end :
    article49GeneralCampaignPeriodAssessment
      { campaignTriggerOccurred := some true
        triggerIsStatutoryNominationOrGroupCreation := some true
        campaignEndBoundaryHasNotBeenReached := some true } = .satisfied ∧
    article49GeneralCampaignPeriodAssessment
      { campaignTriggerOccurred := some false
        triggerIsStatutoryNominationOrGroupCreation := some true
        campaignEndBoundaryHasNotBeenReached := some true } = .violated ∧
    article49GeneralCampaignPeriodAssessment
      { campaignTriggerOccurred := some true
        triggerIsStatutoryNominationOrGroupCreation := some true
        campaignEndBoundaryHasNotBeenReached := some false } = .violated ∧
    article49GeneralCampaignPeriodAssessment
      { campaignTriggerOccurred := some true
        triggerIsStatutoryNominationOrGroupCreation := none
        campaignEndBoundaryHasNotBeenReached := some true } = .unresolved := by
  decide

/-! Mass-media campaigning has a separate opening event/period. It is not
enough that general campaign activity has begun: the special media period
must also have opened. The same terminal boundary is independently tested. -/

structure Article49MediaPeriodCase where
  generalCampaignPeriodActive : Option Bool
  statutoryMediaPeriodHasBegun : Option Bool
  campaignEndBoundaryHasNotBeenReached : Option Bool
  mediaIsAStatutoryMassMediaChannel : Option Bool
  deriving Repr

def article49MassMediaCampaignPeriodAssessment
    (facts : Article49MediaPeriodCase) : Assessment :=
  allRequired
    [ facts.generalCampaignPeriodActive
    , facts.statutoryMediaPeriodHasBegun
    , facts.campaignEndBoundaryHasNotBeenReached
    , facts.mediaIsAStatutoryMassMediaChannel
    ]

theorem article49_media_campaigning_has_separate_opening_window :
    article49MassMediaCampaignPeriodAssessment
      { generalCampaignPeriodActive := some true
        statutoryMediaPeriodHasBegun := some true
        campaignEndBoundaryHasNotBeenReached := some true
        mediaIsAStatutoryMassMediaChannel := some true } = .satisfied ∧
    article49MassMediaCampaignPeriodAssessment
      { generalCampaignPeriodActive := some true
        statutoryMediaPeriodHasBegun := some false
        campaignEndBoundaryHasNotBeenReached := some true
        mediaIsAStatutoryMassMediaChannel := some true } = .violated ∧
    article49MassMediaCampaignPeriodAssessment
      { generalCampaignPeriodActive := some true
        statutoryMediaPeriodHasBegun := some true
        campaignEndBoundaryHasNotBeenReached := some false
        mediaIsAStatutoryMassMediaChannel := some true } = .violated ∧
    article49MassMediaCampaignPeriodAssessment
      { generalCampaignPeriodActive := some true
        statutoryMediaPeriodHasBegun := some true
        campaignEndBoundaryHasNotBeenReached := some true
        mediaIsAStatutoryMassMediaChannel := some false } = .violated ∧
    article49MassMediaCampaignPeriodAssessment
      { generalCampaignPeriodActive := some true
        statutoryMediaPeriodHasBegun := none
        campaignEndBoundaryHasNotBeenReached := some true
        mediaIsAStatutoryMassMediaChannel := some true } = .unresolved := by
  decide

/-! Different election/referendum contexts may have different legal trigger
events. The event identity is checked by a supplied, explicit classification,
so a generic date cannot silently start a campaign period. -/

inductive Article49CampaignContext where
  | candidateNomination
  | candidateListNomination
  | referendumInitiativeGroupCreation
  | otherReferendumGroupCreation
  deriving BEq, DecidableEq, Repr

def article49ContextTriggerAssessment
    (context : Article49CampaignContext)
    (correspondingStatutoryEventOccurred : Option Bool) : Assessment :=
  assessmentOf correspondingStatutoryEventOccurred

theorem article49_start_triggers_are_context_specific :
    article49ContextTriggerAssessment .candidateNomination (some true) = .satisfied ∧
    article49ContextTriggerAssessment .candidateListNomination (some true) = .satisfied ∧
    article49ContextTriggerAssessment .referendumInitiativeGroupCreation (some false) = .violated ∧
    article49ContextTriggerAssessment .otherReferendumGroupCreation none = .unresolved := by
  decide

/-! The terminal cutoff is local midnight one day before voting. The model
requires the competent source to determine whether the instant is before
the cutoff; it intentionally does not approximate local time by UTC or
by an elapsed 24-hour duration. -/

def article49LocalMidnightCutoffAssessment
    (instantIsBeforeLocalMidnightOneDayBeforeVoting : Option Bool) : Assessment :=
  assessmentOf instantIsBeforeLocalMidnightOneDayBeforeVoting

theorem article49_local_cutoff_is_explicit_and_unknown_is_not_guessed :
    article49LocalMidnightCutoffAssessment (some true) = .satisfied ∧
    article49LocalMidnightCutoffAssessment (some false) = .violated ∧
    article49LocalMidnightCutoffAssessment none = .unresolved := by
  decide

end RFElectionLaw.Article49Semantics
