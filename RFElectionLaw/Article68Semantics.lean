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
  article68SemanticProvisionIds.filter fun id =>
    !id.startsWith "article-68/paragraph-6.legacy-"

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
