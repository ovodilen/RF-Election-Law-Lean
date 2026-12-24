import RFElectionLaw.Article76
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 76 of Federal Law No. 67-FZ.

The model distinguishes cancellation of candidate registration, cancellation
of a list, removal of an individual list candidate, and cancellation of a
referendum initiative-group registration. Strict percentage thresholds are
reused from the structural module and checked at equality boundaries.
-/

namespace RFElectionLaw.Article76Semantics

open RFElectionLaw.Article19Semantics

def article76SemanticProvisionIds : List String :=
  ["article-76/paragraph-1", "article-76/paragraph-2",
   "article-76/paragraph-3", "article-76/paragraph-4",
   "article-76/paragraph-5", "article-76/paragraph-6",
   "article-76/paragraph-6.1", "article-76/paragraph-7",
   "article-76/paragraph-7.a", "article-76/paragraph-7.b",
   "article-76/paragraph-7.v", "article-76/paragraph-7.g",
   "article-76/paragraph-7.d", "article-76/paragraph-7.e",
   "article-76/paragraph-7.zh", "article-76/paragraph-7.z",
   "article-76/paragraph-7.i", "article-76/paragraph-7.l",
   "article-76/paragraph-8", "article-76/paragraph-8.a",
   "article-76/paragraph-8.b", "article-76/paragraph-8.v",
   "article-76/paragraph-8.g", "article-76/paragraph-8.d",
   "article-76/paragraph-8.e", "article-76/paragraph-8.zh",
   "article-76/paragraph-9", "article-76/paragraph-10",
   "article-76/paragraph-10.a", "article-76/paragraph-10.b",
   "article-76/paragraph-10.v", "article-76/paragraph-10.g",
   "article-76/paragraph-10.d", "article-76/paragraph-11",
   "article-76/paragraph-12"]

theorem article76_semantic_inventory_matches_structural_coverage :
    article76SemanticProvisionIds = RFElectionLaw.article76Coverage.expectedProvisionIds := by
  decide

theorem article76_structural_coverage_is_valid :
    RFElectionLaw.article76Coverage.valid = true := by
  decide

/-! Candidate registration grounds: absence of passive suffrage, valid
withdrawal, death, statutory restrictions, prohibited funding, and the
other grounds explicitly enumerated by paragraphs 1-7. -/

def article76CandidateRegistrationCancellationAssessment
    (passiveSuffrageAbsent voluntaryWithdrawal deathOrCourtStatus
      seriousStatutoryViolation : List (Option Bool)) : Assessment :=
  anyGround (passiveSuffrageAbsent ++ voluntaryWithdrawal ++ deathOrCourtStatus ++
    seriousStatutoryViolation)

def article76CandidateAdditionalFundsCancellationGround
    (additionalFunds statutoryLimit : Nat) : Bool :=
  article76AdditionalCampaignFundsExceedFivePercent additionalFunds statutoryLimit

/-! List cancellation uses different removal thresholds for federal and
regional/local lists. They are strict: equality at 25 or 50 percent alone
does not satisfy the threshold. -/

def article76FederalListCancellationThreshold
    (removedCandidates totalCandidates : Nat) : Bool :=
  article76FederalListRemovalExceedsTwentyFivePercent removedCandidates totalCandidates

def article76RegionalOrLocalListCancellationThreshold
    (removedCandidates totalCandidates : Nat) : Bool :=
  article76RegionalAndLocalListRemovalExceedsFiftyPercent removedCandidates totalCandidates

theorem article76_candidate_and_list_thresholds_are_strict :
    article76CandidateAdditionalFundsCancellationGround 6 100 = true ∧
    article76CandidateAdditionalFundsCancellationGround 5 100 = false ∧
    article76FederalListCancellationThreshold 26 100 = true ∧
    article76FederalListCancellationThreshold 25 100 = false ∧
    article76RegionalOrLocalListCancellationThreshold 51 100 = true ∧
    article76RegionalOrLocalListCancellationThreshold 50 100 = false := by
  decide

/-! Paragraphs 7-9: the court route depends on a statutory ground and
proper applicant standing; the model does not turn a mere allegation into
an established ground. -/

def article76JudicialCandidateCancellationAssessment
    (statutoryGroundEstablished : Option Bool)
    (applicantHasStanding : Option Bool)
    (courtCancelledRegistration : Option Bool) : Assessment :=
  match statutoryGroundEstablished with
  | some false => .notApplicable
  | some true => allRequired [applicantHasStanding, courtCancelledRegistration]
  | none => .unresolved

def article76ListCancellationAssessment
    (listGroundEstablished : Option Bool)
    (appropriateRemovalThresholdExceeded : Option Bool)
    (courtOrCommissionDecisionExists : Option Bool) : Assessment :=
  match listGroundEstablished with
  | some false => .notApplicable
  | some true => allRequired [appropriateRemovalThresholdExceeded,
      courtOrCommissionDecisionExists]
  | none => .unresolved

/-! Paragraph 10: a referendum initiative-group registration may be
cancelled only on one or more listed grounds, and no later than the
statutory three-day cutoff before voting. -/

def article76InitiativeGroupCancellationAssessment
    (daysBeforeVoting : Nat)
    (statutoryGrounds : List (Option Bool))
    (courtOrderExists : Option Bool) : Assessment :=
  if decide (daysBeforeVoting < 3) then .violated
  else
    match anyGround statutoryGrounds with
    | .satisfied => assessmentOf courtOrderExists
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

theorem article76_referendum_group_cancellation_three_day_cutoff :
    article76InitiativeGroupCancellationAssessment 3 [some true] (some true) = .satisfied ∧
    article76InitiativeGroupCancellationAssessment 2 [some true] (some true) = .violated ∧
    article76InitiativeGroupCancellationAssessment 4 [some false] (some true) = .notApplicable := by
  decide

end RFElectionLaw.Article76Semantics
