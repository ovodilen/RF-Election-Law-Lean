import RFElectionLaw.Article69
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 69 of Federal Law No. 67-FZ.

The model formalises the hand-off and aggregation of precinct protocols,
verification of subordinate records, visibility of the aggregation process,
the two-copy protocol package, correction of clerical mistakes, and a
reasoned decision for a repeat count. External evidence (protocols, delivery
times, complaints and commission decisions) is supplied as case facts.
-/

namespace RFElectionLaw.Article69Semantics

open RFElectionLaw.Article19Semantics

def article69SemanticProvisionIds : List String :=
  ["article-69/paragraph-1", "article-69/paragraph-2",
   "article-69/paragraph-3", "article-69/paragraph-3.1",
   "article-69/paragraph-4", "article-69/paragraph-5",
   "article-69/paragraph-6", "article-69/paragraph-7",
   "article-69/paragraph-8", "article-69/paragraph-9",
   "article-69/paragraph-10"]

theorem article69_semantic_inventory_matches_structural_coverage :
    article69SemanticProvisionIds = RFElectionLaw.article69Coverage.expectedProvisionIds := by
  decide

theorem article69_structural_coverage_is_valid :
    RFElectionLaw.article69Coverage.valid = true := by
  decide

structure Article69ProtocolReceiptCase where
  firstCopyDelivered : Option Bool
  signedByDecisiveMembers : Option Bool
  certifiedCopiesProvidedToEligiblePersons : Option Bool
  accompanyingDocumentsComplete : Option Bool
  receiptTimeRecorded : Option Bool
  deriving Repr

def article69ProtocolReceiptAssessment (facts : Article69ProtocolReceiptCase) : Assessment :=
  allRequired [facts.firstCopyDelivered, facts.signedByDecisiveMembers,
    facts.certifiedCopiesProvidedToEligiblePersons,
    facts.accompanyingDocumentsComplete, facts.receiptTimeRecorded]

structure Article69AggregationCase where
  lowerProtocolsReceived : Option Bool
  protocolFormAndControlRatiosVerified : Option Bool
  aggregationConductedByDecisiveMembers : Option Bool
  actionsVisibleToObservers : Option Bool
  summaryTableUpdatedOnArrival : Option Bool
  dataEnteredOnlyAfterVerification : Option Bool
  deriving Repr

def article69AggregationAssessment (facts : Article69AggregationCase) : Assessment :=
  allRequired
    [facts.lowerProtocolsReceived, facts.protocolFormAndControlRatiosVerified,
     facts.aggregationConductedByDecisiveMembers, facts.actionsVisibleToObservers,
     facts.summaryTableUpdatedOnArrival, facts.dataEnteredOnlyAfterVerification]

/-! A defective lower-level protocol is not silently accepted: the lower
commission must prepare a corrected/repeat protocol under the statutory
procedure, while the original remains with the higher commission. -/

def article69DefectiveProtocolHandlingAssessment
    (protocolHasLegalDefect : Option Bool)
    (repeatProtocolPrepared : Option Bool)
    (originalRetainedByHigherCommission : Option Bool) : Assessment :=
  match protocolHasLegalDefect with
  | some false => .notApplicable
  | some true => allRequired [repeatProtocolPrepared, originalRetainedByHigherCommission]
  | none => .unresolved

structure Article69FinalProtocolCase where
  summaryTablePrepared : Option Bool
  twoProtocolCopiesPrepared : Option Bool
  allRequiredDecisiveMembersSigned : Option Bool
  dateAndMinuteRecorded : Option Bool
  finalMeetingAndComplaintsReviewed : Option Bool
  copiesIssuedToEligiblePersons : Option Bool
  deriving Repr

def article69FinalProtocolAssessment (facts : Article69FinalProtocolCase) : Assessment :=
  allRequired
    [facts.summaryTablePrepared, facts.twoProtocolCopiesPrepared,
     facts.allRequiredDecisiveMembersSigned, facts.dateAndMinuteRecorded,
     facts.finalMeetingAndComplaintsReviewed, facts.copiesIssuedToEligiblePersons]

def article69RepeatCountMayBeOrdered
    (errorsOrInconsistenciesFound : Option Bool)
    (higherCommissionDecisionReasoned : Option Bool) : Assessment :=
  match errorsOrInconsistenciesFound with
  | some false => .notApplicable
  | some true => assessmentOf higherCommissionDecisionReasoned
  | none => .unresolved

theorem article69_repeat_count_requires_error_and_reasoned_decision :
    article69RepeatCountMayBeOrdered (some false) none = .notApplicable ∧
    article69RepeatCountMayBeOrdered (some true) (some true) = .satisfied ∧
    article69RepeatCountMayBeOrdered (some true) (some false) = .violated ∧
    article69RepeatCountMayBeOrdered none (some true) = .unresolved := by
  decide

end RFElectionLaw.Article69Semantics
