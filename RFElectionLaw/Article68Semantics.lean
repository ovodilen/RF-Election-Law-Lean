import RFElectionLaw.Article68
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 68 of Federal Law No. 67-FZ.

The model treats vote counting as a sequence of public, observable and
auditable transitions. It covers the voter-list totals, ballot sorting,
counting and control ratios, electronic tabulation safeguards, complaint
review, protocol signature and delivery. Three repealed legacy fragments
are retained in the inventory and excluded from active provisions.
-/

namespace RFElectionLaw.Article68Semantics

open RFElectionLaw.Article19Semantics

def article68SemanticProvisionIds : List String :=
  ["article-68/paragraph-1", "article-68/paragraph-2",
   "article-68/paragraph-3", "article-68/paragraph-4",
   "article-68/paragraph-5", "article-68/paragraph-5.a",
   "article-68/paragraph-5.b", "article-68/paragraph-5.v",
   "article-68/paragraph-5.g", "article-68/paragraph-5.d",
   "article-68/paragraph-5.d.1", "article-68/paragraph-5.e",
   "article-68/paragraph-6", "article-68/paragraph-6.a",
   "article-68/paragraph-6.b", "article-68/paragraph-6.v",
   "article-68/paragraph-6.g", "article-68/paragraph-6.d",
   "article-68/paragraph-6.e", "article-68/paragraph-6.zh",
   "article-68/paragraph-6.z", "article-68/paragraph-6.i",
   "article-68/paragraph-6.legacy-1", "article-68/paragraph-6.legacy-2",
   "article-68/paragraph-6.legacy-3", "article-68/paragraph-6.1",
   "article-68/paragraph-7", "article-68/paragraph-8",
   "article-68/paragraph-9", "article-68/paragraph-10",
   "article-68/paragraph-11", "article-68/paragraph-12",
   "article-68/paragraph-13", "article-68/paragraph-14",
   "article-68/paragraph-15", "article-68/paragraph-16",
   "article-68/paragraph-17", "article-68/paragraph-18",
   "article-68/paragraph-19", "article-68/paragraph-20",
   "article-68/paragraph-21", "article-68/paragraph-22",
   "article-68/paragraph-23", "article-68/paragraph-24",
   "article-68/paragraph-24.a", "article-68/paragraph-24.b",
   "article-68/paragraph-24.v", "article-68/paragraph-24.g",
   "article-68/paragraph-24.d", "article-68/paragraph-24.e",
   "article-68/paragraph-25", "article-68/paragraph-26",
   "article-68/paragraph-27", "article-68/paragraph-28",
   "article-68/paragraph-29", "article-68/paragraph-30",
   "article-68/paragraph-31", "article-68/paragraph-31.1",
   "article-68/paragraph-32", "article-68/paragraph-33",
   "article-68/paragraph-34", "article-68/paragraph-35",
   "article-68/paragraph-36"]

def article68ActiveSemanticProvisionIds : List String :=
  ["article-68/paragraph-1",
   "article-68/paragraph-2",
   "article-68/paragraph-3",
   "article-68/paragraph-4",
   "article-68/paragraph-5",
   "article-68/paragraph-5.a",
   "article-68/paragraph-5.b",
   "article-68/paragraph-5.v",
   "article-68/paragraph-5.g",
   "article-68/paragraph-5.d",
   "article-68/paragraph-5.d.1",
   "article-68/paragraph-5.e",
   "article-68/paragraph-6",
   "article-68/paragraph-6.a",
   "article-68/paragraph-6.b",
   "article-68/paragraph-6.v",
   "article-68/paragraph-6.g",
   "article-68/paragraph-6.d",
   "article-68/paragraph-6.e",
   "article-68/paragraph-6.zh",
   "article-68/paragraph-6.z",
   "article-68/paragraph-6.i",
   "article-68/paragraph-6.1",
   "article-68/paragraph-7",
   "article-68/paragraph-8",
   "article-68/paragraph-9",
   "article-68/paragraph-10",
   "article-68/paragraph-11",
   "article-68/paragraph-12",
   "article-68/paragraph-13",
   "article-68/paragraph-14",
   "article-68/paragraph-15",
   "article-68/paragraph-16",
   "article-68/paragraph-17",
   "article-68/paragraph-18",
   "article-68/paragraph-19",
   "article-68/paragraph-20",
   "article-68/paragraph-21",
   "article-68/paragraph-22",
   "article-68/paragraph-23",
   "article-68/paragraph-24",
   "article-68/paragraph-24.a",
   "article-68/paragraph-24.b",
   "article-68/paragraph-24.v",
   "article-68/paragraph-24.g",
   "article-68/paragraph-24.d",
   "article-68/paragraph-24.e",
   "article-68/paragraph-25",
   "article-68/paragraph-26",
   "article-68/paragraph-27",
   "article-68/paragraph-28",
   "article-68/paragraph-29",
   "article-68/paragraph-30",
   "article-68/paragraph-31",
   "article-68/paragraph-31.1",
   "article-68/paragraph-32",
   "article-68/paragraph-33",
   "article-68/paragraph-34",
   "article-68/paragraph-35",
   "article-68/paragraph-36"]

theorem article68_semantic_inventory_matches_structural_coverage :
    article68SemanticProvisionIds = RFElectionLaw.article68Coverage.expectedProvisionIds := by
  decide

theorem article68_repealed_legacy_fragments_are_not_active :
    article68ActiveSemanticProvisionIds.length = 60 := by
  decide

theorem article68_structural_coverage_is_valid :
    RFElectionLaw.article68Coverage.valid = true := by
  decide

structure Article68PublicCountCase where
  votingFinished : Option Bool
  countStartedAfterVoting : Option Bool
  allCountActionsAnnounced : Option Bool
  countingVisibleToObservers : Option Bool
  countNotSuspendedBeforeCompletion : Option Bool
  resultsEnteredOnEnlargedProtocol : Option Bool
  deriving Repr

def article68PublicCountAssessment (caseData : Article68PublicCountCase) : Assessment :=
  allRequired
    [caseData.votingFinished, caseData.countStartedAfterVoting,
     caseData.allCountActionsAnnounced, caseData.countingVisibleToObservers,
     caseData.countNotSuspendedBeforeCompletion,
     caseData.resultsEnteredOnEnlargedProtocol]

/-! Article 68(32): random manual control counting covers at least five
percent of the selected precincts, but never fewer than three. The second
threshold applies even where five percent is less than three precincts. -/

def article68ManualControlSampleMeetsMinimum
    (selectedPrecincts totalPrecincts : Nat) : Bool :=
  decide (totalPrecincts > 0 ∧ selectedPrecincts ≥ 3 ∧
    selectedPrecincts * 100 ≥ totalPrecincts * 5)

theorem article68_manual_control_sample_has_five_percent_and_three_minimum :
    article68ManualControlSampleMeetsMinimum 3 40 = true ∧
    article68ManualControlSampleMeetsMinimum 2 40 = false ∧
    article68ManualControlSampleMeetsMinimum 3 100 = false ∧
    article68ManualControlSampleMeetsMinimum 5 100 = true ∧
    article68ManualControlSampleMeetsMinimum 0 0 = false := by
  decide

/-! Article 68(32): a repeat protocol is required for a difference on line
10 or a later line only when it is both greater than one percent of the
larger count and at least three votes. -/

def article68ManualCountDiscrepancyRequiresRepeatProtocol
    (protocolLine difference largerCount : Nat) : Bool :=
  decide (protocolLine ≥ 10 ∧ largerCount > 0 ∧
    difference * 100 > largerCount ∧ difference ≥ 3)

theorem article68_repeat_protocol_discrepancy_threshold_is_conjunctive :
    article68ManualCountDiscrepancyRequiresRepeatProtocol 10 3 200 = true ∧
    article68ManualCountDiscrepancyRequiresRepeatProtocol 10 2 100 = false ∧
    article68ManualCountDiscrepancyRequiresRepeatProtocol 10 3 300 = false ∧
    article68ManualCountDiscrepancyRequiresRepeatProtocol 9 10 100 = false := by
  decide

structure Article68VoterListTotals where
  votersOnListAtClose : Nat
  ballotsIssuedInside : Nat
  ballotsIssuedOutside : Nat
  earlyVotersRecorded : Nat
  signaturesForReceipt : Nat
  deriving Repr

def article68VoterListTotalsConsistent (facts : Article68VoterListTotals) : Bool :=
  decide (facts.ballotsIssuedInside + facts.ballotsIssuedOutside ≤
    facts.signaturesForReceipt + facts.earlyVotersRecorded ∧
    facts.votersOnListAtClose ≥ facts.signaturesForReceipt)

structure Article68BallotCountCase where
  allBallotsSortedByForm : Option Bool
  invalidBallotsSeparated : Option Bool
  eachValidBallotAssignedToOneChoice : Option Bool
  observersCanSeeSortingAndCounting : Option Bool
  finalCountsAnnounced : Option Bool
  deriving Repr

def article68BallotCountAssessment (caseData : Article68BallotCountCase) : Assessment :=
  allRequired
    [caseData.allBallotsSortedByForm, caseData.invalidBallotsSeparated,
     caseData.eachValidBallotAssignedToOneChoice,
     caseData.observersCanSeeSortingAndCounting, caseData.finalCountsAnnounced]

/-! Electronic-counting results remain subject to the same legal checks.
Before voting ends, only the total number of participants may be disclosed;
control-ratio failure requires an additional count and a recorded decision. -/

/-! Federal Law No. 130-FZ removed references to electronic-voting
complexes from Article 68(32) and (35). The transition rule in its Article 6
keeps the previous wording for election relations appointed before the
amendment entered into force. This flag concerns the text applicable to a
case; it does not by itself establish that any equipment is prohibited. -/

def article68Amendment130FZApplies
    (electionAppointedAfter130FZEntryIntoForce : Option Bool) : Assessment :=
  assessmentOf electionAppointedAfter130FZEntryIntoForce

def article68ElectronicVotingComplexNamedInApplicableArticle68Text
    (electionAppointedAfter130FZEntryIntoForce : Bool) : Bool :=
  !electionAppointedAfter130FZEntryIntoForce

theorem article68_130fz_transition_keeps_old_text_only_for_prior_appointments :
    article68Amendment130FZApplies (some true) = .satisfied ∧
    article68Amendment130FZApplies (some false) = .violated ∧
    article68Amendment130FZApplies none = .unresolved ∧
    article68ElectronicVotingComplexNamedInApplicableArticle68Text false = true ∧
    article68ElectronicVotingComplexNamedInApplicableArticle68Text true = false := by
  decide

def article68ElectronicDisclosureAssessment
    (votingFinished : Bool) (disclosedOnlyTurnout : Bool) : Assessment :=
  if votingFinished then .satisfied
  else if disclosedOnlyTurnout then .satisfied else .violated

def article68ControlRatiosAssessment
    (ratiosHold : Option Bool)
    (additionalCountOrdered : Option Bool)
    (discrepancyDecisionAttached : Option Bool) : Assessment :=
  match ratiosHold with
  | some true => .satisfied
  | some false => allRequired [additionalCountOrdered, discrepancyDecisionAttached]
  | none => .unresolved

structure Article68ProtocolCompletionCase where
  finalCommissionMeetingHeld : Option Bool
  complaintsReviewed : Option Bool
  protocolSignedByRequiredMembers : Option Bool
  exceptionalAbsencesRecorded : Option Bool
  copiesIssuedToEligibleRequesters : Option Bool
  firstCopySentToHigherCommission : Option Bool
  secondCopyMadeAvailableForInspection : Option Bool
  deriving Repr

def article68ProtocolCompletionAssessment
    (facts : Article68ProtocolCompletionCase) : Assessment :=
  allRequired
    [facts.finalCommissionMeetingHeld, facts.complaintsReviewed,
     facts.protocolSignedByRequiredMembers, facts.exceptionalAbsencesRecorded,
     facts.copiesIssuedToEligibleRequesters,
     facts.firstCopySentToHigherCommission,
     facts.secondCopyMadeAvailableForInspection]

theorem article68_electronic_disclosure_is_limited_before_close :
    article68ElectronicDisclosureAssessment false true = .satisfied ∧
    article68ElectronicDisclosureAssessment false false = .violated ∧
    article68ElectronicDisclosureAssessment true false = .satisfied := by
  decide

end RFElectionLaw.Article68Semantics
