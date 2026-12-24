import RFElectionLaw.Article78
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 78 of Federal Law No. 67-FZ.

The model separates filing windows from decision deadlines and anchors them
to the event specified by law: adoption of a precinct result, publication
of an election result, or the first voting day. Immediate review on voting
day and the special registration-cancellation deadlines are modelled
separately.
-/

namespace RFElectionLaw.Article78Semantics

open RFElectionLaw.Article19Semantics

def article78SemanticProvisionIds : List String :=
  ["article-78/paragraph-1", "article-78/paragraph-2",
   "article-78/paragraph-2.1", "article-78/paragraph-3",
   "article-78/paragraph-4", "article-78/paragraph-5"]

theorem article78_semantic_inventory_matches_structural_coverage :
    article78SemanticProvisionIds = RFElectionLaw.article78Coverage.expectedProvisionIds := by
  decide

theorem article78_structural_coverage_is_valid :
    RFElectionLaw.article78Coverage.valid = true := by
  decide

def article78PrecinctResultCourtFilingAssessment
    (daysAfterDecision : Nat) (filed : Option Bool) : Assessment :=
  if article78CourtComplaintWithinTenDays daysAfterDecision then
    assessmentOf filed else .violated

def article78ElectionResultCourtFilingWithinThreeMonths
    (monthsAfterOfficialPublication : Nat) : Bool :=
  decide (monthsAfterOfficialPublication ≤ 3)

def article78CommissionComplaintDecisionAssessment
    (daysAfterReceipt : Nat) (decisionAdopted : Option Bool) : Assessment :=
  if article78CommissionComplaintWithinFiveDays daysAfterReceipt then
    assessmentOf decisionAdopted else .violated

def article78VotingDayComplaintDecisionAssessment
    (receivedOnVotingDayOrFollowingDay : Bool)
    (decisionMadeImmediately : Option Bool) : Assessment :=
  if receivedOnVotingDayOrFollowingDay then
    assessmentOf decisionMadeImmediately
  else
    .notApplicable

def article78RegistrationCancellationFilingPermitted
    (daysBeforeFirstVotingDay : Nat) : Bool :=
  decide (daysBeforeFirstVotingDay ≥ 8)

def article78RegistrationCancellationDecisionOnTime
    (daysBeforeFirstVotingDay : Nat) : Bool :=
  decide (daysBeforeFirstVotingDay ≥ 5)

theorem article78_filing_and_decision_deadlines_are_distinct :
    article78CourtComplaintWithinTenDays 10 = true ∧
    article78CourtComplaintWithinTenDays 11 = false ∧
    article78ElectionResultCourtFilingWithinThreeMonths 3 = true ∧
    article78ElectionResultCourtFilingWithinThreeMonths 4 = false ∧
    article78RegistrationCancellationFilingPermitted 8 = true ∧
    article78RegistrationCancellationFilingPermitted 7 = false ∧
    article78RegistrationCancellationDecisionOnTime 5 = true ∧
    article78RegistrationCancellationDecisionOnTime 4 = false := by
  decide

def article78AdditionalInvestigationDecisionWithinTenDays
    (daysAfterReceipt : Nat) : Bool :=
  decide (daysAfterReceipt ≤ 10)

def article78ComplaintReviewAssessment
    (courtMustAcceptComplaint : Option Bool)
    (competentReviewBody : Option Bool)
    (decisionReasoned : Option Bool) : Assessment :=
  allRequired [courtMustAcceptComplaint, competentReviewBody, decisionReasoned]

end RFElectionLaw.Article78Semantics
