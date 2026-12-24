import RFElectionLaw.Article75
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 75 of Federal Law No. 67-FZ.

The model separates judicial and administrative routes, direct access to
court, commission review powers, binding effect of court decisions, and
suspension of a commission complaint where the same matter is already before
a court. The identity of the competent court remains a case input determined
by the statutory jurisdiction rule.
-/

namespace RFElectionLaw.Article75Semantics

open RFElectionLaw.Article19Semantics

def article75SemanticProvisionIds : List String :=
  ["article-75/paragraph-1", "article-75/paragraph-2",
   "article-75/paragraph-3", "article-75/paragraph-4",
   "article-75/paragraph-5", "article-75/paragraph-6",
   "article-75/paragraph-6.a", "article-75/paragraph-6.b",
   "article-75/paragraph-6.v", "article-75/paragraph-7",
   "article-75/paragraph-7.1", "article-75/paragraph-8",
   "article-75/paragraph-9", "article-75/paragraph-9.1",
   "article-75/paragraph-10", "article-75/paragraph-11",
   "article-75/paragraph-12"]

theorem article75_semantic_inventory_matches_structural_coverage :
    article75SemanticProvisionIds = RFElectionLaw.article75Coverage.expectedProvisionIds := by
  decide

theorem article75_structural_coverage_is_valid :
    RFElectionLaw.article75Coverage.valid = true := by
  decide

inductive Article75CommissionReviewResult where
  | leaveWithoutSatisfaction
  | cancelAndDecideOnMerits
  | cancelAndReturnForReconsideration
  deriving BEq, DecidableEq, Repr

def article75CourtAccessAvailableWithoutPriorCommissionReview : Bool :=
  true

def article75CourtDecisionExecutionAssessment
    (courtDecisionIsBinding : Option Bool)
    (commissionExecutedDecision : Option Bool) : Assessment :=
  allRequired [courtDecisionIsBinding, commissionExecutedDecision]

def article75CommissionComplaintRouteAssessment
    (complaintFiledDirectlyOrThroughContestedCommission : Option Bool)
    (competentCommissionSelected : Option Bool) : Assessment :=
  allRequired [complaintFiledDirectlyOrThroughContestedCommission,
    competentCommissionSelected]

/-! Paragraph 9: when the same claimant brings an analogous complaint to
the commission after the court has accepted the matter, commission review
is suspended until the court decision enters into force. -/

def article75ParallelComplaintAssessment
    (courtAcceptedComplaint : Option Bool)
    (sameApplicantFiledAnalogousCommissionComplaint : Option Bool)
    (commissionSuspendedReview : Option Bool) : Assessment :=
  match courtAcceptedComplaint, sameApplicantFiledAnalogousCommissionComplaint with
  | some true, some true => assessmentOf commissionSuspendedReview
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | _, _ => .unresolved

theorem article75_parallel_review_must_be_suspended :
    article75ParallelComplaintAssessment (some true) (some true) (some true) = .satisfied ∧
    article75ParallelComplaintAssessment (some true) (some true) (some false) = .violated ∧
    article75ParallelComplaintAssessment (some false) (some true) none = .notApplicable := by
  decide

def article75CommissionRemedyAssessment
    (complaintGrounded : Option Bool)
    (result : Article75CommissionReviewResult) : Assessment :=
  match complaintGrounded with
  | some false =>
      if result = .leaveWithoutSatisfaction then .satisfied else .violated
  | some true =>
      if result = .leaveWithoutSatisfaction then .violated else .satisfied
  | none => .unresolved

def article75ComplaintReviewAssessment
    (complaintConsidered : Option Bool)
    (reasonedDecisionAdopted : Option Bool)
    (decisionCommunicatedToParties : Option Bool) : Assessment :=
  allRequired [complaintConsidered, reasonedDecisionAdopted,
    decisionCommunicatedToParties]

/-! Paragraphs 10-12: the statute identifies eligible applicants and
requires courts and prosecutors to arrange timely consideration, including
on non-working days; commission hearings on rights violations retain the
procedural safeguards specified by law. -/

def article75CourtAndProsecutorAvailabilityAssessment
    (timelyReviewOrganised : Option Bool)
    (availabilityOnNonWorkingDays : Option Bool) : Assessment :=
  allRequired [timelyReviewOrganised, availabilityOnNonWorkingDays]

def article75ApplicantHasStatutoryStanding
    (voterOrReferendumParticipant candidateAssociationOrAgent
      commissionOrProsecutor : Bool) : Bool :=
  voterOrReferendumParticipant || candidateAssociationOrAgent || commissionOrProsecutor

end RFElectionLaw.Article75Semantics
