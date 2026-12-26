import RFElectionLaw.Article66
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 66 of Federal Law No. 67-FZ.

The model covers eligibility for voting outside the premises, registration
and timing of applications, advance notice to observers, portable ballot-box
capacity (including a text-level overlap in the supplied statutory interval
at 1,001 voters), authorised additional boxes, ballot reserves, and secrecy.
-/

namespace RFElectionLaw.Article66Semantics

open RFElectionLaw.Article19Semantics

def article66SemanticProvisionIds : List String :=
  ["article-66/paragraph-1", "article-66/paragraph-2",
   "article-66/paragraph-3", "article-66/paragraph-4",
   "article-66/paragraph-5", "article-66/paragraph-5.1",
   "article-66/paragraph-6", "article-66/paragraph-7",
   "article-66/paragraph-8", "article-66/paragraph-8.a",
   "article-66/paragraph-8.b", "article-66/paragraph-8.v",
   "article-66/paragraph-8.1", "article-66/paragraph-8.1.a",
   "article-66/paragraph-8.1.b", "article-66/paragraph-8.1.v",
   "article-66/paragraph-8.1.g", "article-66/paragraph-9",
   "article-66/paragraph-10", "article-66/paragraph-11",
   "article-66/paragraph-11.1", "article-66/paragraph-12",
   "article-66/paragraph-13", "article-66/paragraph-14",
   "article-66/paragraph-15", "article-66/paragraph-16",
   "article-66/paragraph-17", "article-66/paragraph-18",
   "article-66/paragraph-19"]

theorem article66_semantic_inventory_matches_structural_coverage :
    article66SemanticProvisionIds = RFElectionLaw.article66Coverage.expectedProvisionIds := by
  decide

theorem article66_structural_coverage_is_valid :
    RFElectionLaw.article66Coverage.valid = true := by
  decide

structure Article66EligibilityCase where
  voterMayBeIncludedInPrecinctList : Option Bool
  cannotReachVotingPremisesForRespectfulReason : Option Bool
  precinctCommissionCanIdentifyVoter : Option Bool
  deriving Repr

def article66EligibilityAssessment (caseData : Article66EligibilityCase) : Assessment :=
  allRequired [caseData.voterMayBeIncludedInPrecinctList,
    caseData.cannotReachVotingPremisesForRespectfulReason,
    caseData.precinctCommissionCanIdentifyVoter]

def article66ApplicationAssessment
    (daysBeforeVoting : Nat) (hoursBeforeClose : Nat)
    (applicationRegisteredOnReceipt : Option Bool)
    (reasonAndVoterAddressRecorded : Option Bool) : Assessment :=
  if article66OutsideVotingRequestWithinDeadline daysBeforeVoting hoursBeforeClose then
    allRequired [applicationRegisteredOnReceipt, reasonAndVoterAddressRecorded]
  else
    .violated

theorem article66_request_window_has_exact_outer_limits :
    article66OutsideVotingRequestWithinDeadline 10 6 = true ∧
    article66OutsideVotingRequestWithinDeadline 11 6 = false ∧
    article66OutsideVotingRequestWithinDeadline 10 5 = false := by
  decide

def article66ObserverNoticeAssessment
    (minutesBeforeDeparture : Nat)
    (noticeGiven : Option Bool) (observersInvited : Option Bool) : Assessment :=
  if article66DepartureNoticeWithinThirtyMinutes minutesBeforeDeparture then
    allRequired [noticeGiven, observersInvited]
  else
    .violated

theorem article66_observer_notice_boundary_is_thirty_minutes :
    article66DepartureNoticeWithinThirtyMinutes 30 = true ∧
    article66DepartureNoticeWithinThirtyMinutes 29 = false := by
  decide

/-! Paragraph 8 has three base capacity rules as transcribed in the source.
The first interval says up to 501, while the middle interval starts at
501; the middle interval ends at 1,001, while the next rule says more than
1,000. Both boundary overlaps are exposed as candidate values rather than
silently resolved by the model. -/

def article66PortableBoxCountCandidates (voters : Nat) : List Nat :=
  (if voters ≤ 501 then [1] else []) ++
  (if decide (voters ≥ 501 ∧ voters ≤ 1001) then [2] else []) ++
  (if voters > 1000 then [3] else [])

def article66DeterminatePortableBoxCount (voters : Nat) : Option Nat :=
  match article66PortableBoxCountCandidates voters with
  | [count] => some count
  | _ => none

theorem article66_portable_box_thresholds_preserve_source_overlap :
    article66PortableBoxCountCandidates 500 = [1] ∧
    article66PortableBoxCountCandidates 501 = [1, 2] ∧
    article66PortableBoxCountCandidates 502 = [2] ∧
    article66PortableBoxCountCandidates 1000 = [2] ∧
    article66PortableBoxCountCandidates 1001 = [2, 3] ∧
    article66PortableBoxCountCandidates 1002 = [3] ∧
    article66DeterminatePortableBoxCount 501 = none ∧
    article66DeterminatePortableBoxCount 1001 = none := by
  decide

/-! Paragraph 8.1: no more than two additional boxes may be authorised,
and only where at least one of the statutory grounds is present. -/

def article66AdditionalBoxAuthorizationAssessment
    (additionalBoxes : Nat) (grounds : List (Option Bool)) : Assessment :=
  if decide (additionalBoxes > 2) then .violated
  else
    match anyGround grounds with
    | .satisfied => .satisfied
    | .violated => if additionalBoxes = 0 then .satisfied else .violated
    | .unresolved => if additionalBoxes = 0 then .satisfied else .unresolved
    | .notApplicable => .unresolved

theorem article66_additional_box_limit_is_two :
    article66AdditionalBoxAuthorizationAssessment 2 [some true] = .satisfied ∧
    article66AdditionalBoxAuthorizationAssessment 3 [some true] = .violated ∧
    article66AdditionalBoxAuthorizationAssessment 1 [some false] = .violated := by
  decide

/-! Paragraph 9: issued mobile-voting ballots cannot exceed the number
available at departure by more than five percent. -/

def article66MobileBallotReserveWithinFivePercent
    (ballotsIssued : Nat) (ballotsReceivedBeforeDeparture : Nat) : Bool :=
  decide (ballotsIssued * 100 ≤ ballotsReceivedBeforeDeparture * 105)

theorem article66_mobile_ballot_reserve_five_percent_boundary :
    article66MobileBallotReserveWithinFivePercent 105 100 = true ∧
    article66MobileBallotReserveWithinFivePercent 106 100 = false := by
  decide

structure Article66MobileVotingSafeguards where
  voterIdentityChecked : Option Bool
  voterListReceiptSigned : Option Bool
  ballotBoxesSealedBeforeDeparture : Option Bool
  observersCouldFollowMobileVoting : Option Bool
  ballotsWereNotExposedToOthers : Option Bool
  voterMarkingRemainedSecret : Option Bool
  deriving Repr

def article66MobileVotingSafeguardsAssessment
    (caseData : Article66MobileVotingSafeguards) : Assessment :=
  allRequired
    [caseData.voterIdentityChecked, caseData.voterListReceiptSigned,
     caseData.ballotBoxesSealedBeforeDeparture,
     caseData.observersCouldFollowMobileVoting,
     caseData.ballotsWereNotExposedToOthers,
     caseData.voterMarkingRemainedSecret]

/-! A reason rejected as disrespectful must be the basis of a commission
decision and the voter must be informed; an unknown reason is unresolved. -/

def article66RefusalAssessment
    (reasonIsRespectful : Option Bool)
    (commissionReasonedRefusal : Option Bool)
    (voterInformedOfRefusal : Option Bool) : Assessment :=
  match reasonIsRespectful with
  | some true => .violated
  | some false => allRequired [commissionReasonedRefusal, voterInformedOfRefusal]
  | none => .unresolved


/-! Paragraph 19: outside-premises voting for persons held in pre-trial
detention is a distinct special route. It applies only to the Article 10(2)
and (3) election dates and regional referenda, where the CEC decision names
the relevant regions and elections and the CEC procedure is followed. -/

def article66PreTrialDetentionVotingAssessment
    (electionDateIsWithinArticle10Paragraph2Or3 regionalReferendum : Option Bool)
    (personInPreTrialDetentionOutsideRelevantConstituency : Option Bool)
    (cecDecisionIncludesThisRegionAndElection : Option Bool)
    (votingFollowsCecProcedure : Option Bool) : Assessment :=
  match orFact electionDateIsWithinArticle10Paragraph2Or3 regionalReferendum with
  | some false => .notApplicable
  | some true =>
      match personInPreTrialDetentionOutsideRelevantConstituency with
      | some false => .notApplicable
      | some true =>
          allRequired
            [cecDecisionIncludesThisRegionAndElection, votingFollowsCecProcedure]
      | none => .unresolved
  | none => .unresolved

theorem article66_paragraph19_requires_scope_detainee_decision_and_cec_procedure :
    article66PreTrialDetentionVotingAssessment
      (some true) (some false) (some true) (some true) (some true) = .satisfied ∧
    article66PreTrialDetentionVotingAssessment
      (some false) (some false) (some true) (some true) (some true) = .notApplicable ∧
    article66PreTrialDetentionVotingAssessment
      (some true) (some false) (some true) (some false) (some true) = .violated ∧
    article66PreTrialDetentionVotingAssessment
      (some true) (some false) (some true) (some true) (some false) = .violated ∧
    article66PreTrialDetentionVotingAssessment
      (none) (some false) (some true) (some true) (some true) = .unresolved := by
  decide

end RFElectionLaw.Article66Semantics
