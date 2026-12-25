import RFElectionLaw.Duma
import RFElectionLaw.Article19Semantics

/-!
Executable voting, counting and results semantics for State Duma elections,
Federal Law No. 20-FZ, Articles 77–79 and 81–95.

Article 80 is repealed and remains in the historical structural inventory;
it contributes no active rule here. Article 77 is a referral to the control
and audit service provisions of Federal Law No. 67-FZ, so this module records
the referral without duplicating that act's full competence model.

The module covers 238 structural provision IDs across 18 articles. Numerical
rules use integer arithmetic; days-before-voting and days-after-an-event are
kept distinct. External evidence (protocol contents, court decisions,
observer presence and voter-list counts) remains explicit.
-/

namespace RFElectionLaw.DumaVotingResultsSemantics

open RFElectionLaw.Duma
open RFElectionLaw.Article19Semantics

def dumaVotingResultsProvisionIds : List String :=
  dumaArticle77Coverage.expectedProvisionIds ++
  dumaArticle78Coverage.expectedProvisionIds ++
  dumaArticle79Coverage.expectedProvisionIds ++
  dumaArticle80_1Coverage.expectedProvisionIds ++
  dumaArticle81Coverage.expectedProvisionIds ++
  dumaArticle82Coverage.expectedProvisionIds ++
  dumaArticle83Coverage.expectedProvisionIds ++
  dumaArticle84Coverage.expectedProvisionIds ++
  dumaArticle85Coverage.expectedProvisionIds ++
  dumaArticle86Coverage.expectedProvisionIds ++
  dumaArticle87Coverage.expectedProvisionIds ++
  dumaArticle88Coverage.expectedProvisionIds ++
  dumaArticle89Coverage.expectedProvisionIds ++
  dumaArticle90Coverage.expectedProvisionIds ++
  dumaArticle91Coverage.expectedProvisionIds ++
  dumaArticle92Coverage.expectedProvisionIds ++
  dumaArticle93Coverage.expectedProvisionIds ++
  dumaArticle94Coverage.expectedProvisionIds ++
  dumaArticle95Coverage.expectedProvisionIds

theorem duma_voting_results_provision_count_is_exact :
    dumaVotingResultsProvisionIds.length = 244 := by
  decide

theorem duma_voting_results_article_coverages_are_valid :
    dumaArticle77Coverage.valid = true ∧
    dumaArticle78Coverage.valid = true ∧
    dumaArticle79Coverage.valid = true ∧
    dumaArticle80_1Coverage.valid = true ∧
    dumaArticle81Coverage.valid = true ∧
    dumaArticle82Coverage.valid = true ∧
    dumaArticle83Coverage.valid = true ∧
    dumaArticle84Coverage.valid = true ∧
    dumaArticle85Coverage.valid = true ∧
    dumaArticle86Coverage.valid = true ∧
    dumaArticle87Coverage.valid = true ∧
    dumaArticle88Coverage.valid = true ∧
    dumaArticle89Coverage.valid = true ∧
    dumaArticle90Coverage.valid = true ∧
    dumaArticle91Coverage.valid = true ∧
    dumaArticle92Coverage.valid = true ∧
    dumaArticle93Coverage.valid = true ∧
    dumaArticle94Coverage.valid = true ∧
    dumaArticle95Coverage.valid = true ∧
    dumaArticle80Coverage.provisions.all
      (fun p => decide (p.status = .repealed) && p.rules.isEmpty) = true := by
  decide

/-! Article 77 — statutory control/audit services in State Duma elections
are governed by Article 60 of Federal Law No. 67-FZ. The applicable control
service requirements are therefore referred to, not redefined here. -/

def dumaArticle77ControlAuditServiceDelegatesTo67FZ : Bool := true

/-! Article 79 — ballot production, security and approval. The special
paper/mark procedure, ballot forms and ballot quantity decision each have
their own advance deadline. -/

def dumaArticle79ProductionProcedureOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle79BallotProductionProcedureLeadDays)

def dumaArticle79SpecialMarkProcedureOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle79SpecialMarkProcedureLeadDays)

def dumaArticle79FederalBallotFormOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle79FederalBallotFormApprovalLeadDays)

def dumaArticle79SingleMemberBallotTextOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle79SingleMemberBallotTextApprovalLeadDays)

def dumaArticle79BallotQuantityDecisionOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle79BallotQuantityDecisionLeadDays)

def dumaArticle79BookletFormPermitted
    (registeredFederalListCount registeredSmdCandidateCount : Nat) : Bool :=
  registeredFederalListCount > 20 || registeredSmdCandidateCount > 30

def dumaArticle79BallotSecurityAssessment
    (securityPaperOrSpecialMarkUsed : Option Bool)
    (specialMarkProcedureApprovedOnTime : Option Bool)
    (ballotFormApprovedByCompetentCommission : Option Bool) : Assessment :=
  allRequired
    [securityPaperOrSpecialMarkUsed, specialMarkProcedureApprovedOnTime,
     ballotFormApprovedByCompetentCommission]

def dumaArticle79PrintedBallotExcessWithinOnePointFivePercent
    (printedBallots requiredBallots : Nat) : Bool :=
  decide (requiredBallots > 0 ∧ printedBallots ≥ requiredBallots ∧
    (printedBallots - requiredBallots) * 100 ≤ requiredBallots * 15 / 10)

theorem duma_article79_ballot_approval_deadlines :
    dumaArticle79ProductionProcedureOnTime 45 = true ∧
    dumaArticle79ProductionProcedureOnTime 44 = false ∧
    dumaArticle79SpecialMarkProcedureOnTime 60 = true ∧
    dumaArticle79SpecialMarkProcedureOnTime 59 = false ∧
    dumaArticle79FederalBallotFormOnTime 23 = true ∧
    dumaArticle79FederalBallotFormOnTime 22 = false ∧
    dumaArticle79SingleMemberBallotTextOnTime 22 = true ∧
    dumaArticle79SingleMemberBallotTextOnTime 21 = false ∧
    dumaArticle79BallotQuantityDecisionOnTime 24 = true ∧
    dumaArticle79BallotQuantityDecisionOnTime 23 = false := by
  decide

theorem duma_article79_booklet_and_printing_limits :
    dumaArticle79BookletFormPermitted 21 0 = true ∧
    dumaArticle79BookletFormPermitted 20 30 = false ∧
    dumaArticle79BookletFormPermitted 0 31 = true ∧
    dumaArticle79PrintedBallotExcessWithinOnePointFivePercent 1015 1000 = true ∧
    dumaArticle79PrintedBallotExcessWithinOnePointFivePercent 1016 1000 = false ∧
    dumaArticle79PrintedBallotExcessWithinOnePointFivePercent 999 1000 = false := by
  decide

/-! Article 80.1 — multi-day voting. The Central Election Commission
may decide on two or three consecutive days, within ten days after official
publication of the election appointment, and the decision is not reviewable.
All pre/post voting deadlines are anchored to the last voting day. Counting
starts only after the final day's close. Early voting and the Article 83(18)
outside-premises procedure are prohibited in this multi-day regime. -/

def dumaArticle80_1ConsecutiveVotingDaysAllowed (votingDays : Nat) : Bool :=
  decide (votingDays ≥ 2 ∧ votingDays ≤ dumaArticle80_1MaximumConsecutiveVotingDays)

def dumaArticle80_1CECDecisionOnTime (daysAfterAppointmentPublication : Nat) : Bool :=
  decide (daysAfterAppointmentPublication ≤ dumaArticle80_1CikDecisionDeadlineDays)

def dumaArticle80_1DecisionPermitted
    (votingDays daysAfterAppointmentPublication : Nat)
    (decisionWasRevised : Bool) : Bool :=
  dumaArticle80_1ConsecutiveVotingDaysAllowed votingDays &&
    dumaArticle80_1CECDecisionOnTime daysAfterAppointmentPublication &&
    !decisionWasRevised

def dumaArticle80_1DeadlineAnchorIsLastVotingDay
    (actionOccursAfterVoting : Bool)
    (daysAfterLastVotingDay : Nat)
    (statutoryDeadlineDays : Nat) : Bool :=
  !actionOccursAfterVoting || decide (daysAfterLastVotingDay ≤ statutoryDeadlineDays)

def dumaArticle80_1CountingMayStart
    (votingDayIsFinalDay : Bool)
    (finalDayVotingHasClosed : Bool) : Bool :=
  votingDayIsFinalDay && finalDayVotingHasClosed

def dumaArticle80_1EarlyVotingPermitted
    (multiDayDecisionAdopted : Bool) : Bool :=
  !multiDayDecisionAdopted

def dumaArticle80_1Article83OutsideVotingPermitted
    (multiDayDecisionAdopted : Bool) : Bool :=
  !multiDayDecisionAdopted

def dumaArticle80_1AdditionalVotingMethodsPermitted
    (cecDecisionExists : Bool)
    (additionalMethodIncludedInDecision : Bool) : Bool :=
  cecDecisionExists && additionalMethodIncludedInDecision

theorem duma_article80_1_multi_day_limit_and_decision_deadline :
    dumaArticle80_1ConsecutiveVotingDaysAllowed 2 = true ∧
    dumaArticle80_1ConsecutiveVotingDaysAllowed 3 = true ∧
    dumaArticle80_1ConsecutiveVotingDaysAllowed 1 = false ∧
    dumaArticle80_1ConsecutiveVotingDaysAllowed 4 = false ∧
    dumaArticle80_1CECDecisionOnTime 10 = true ∧
    dumaArticle80_1CECDecisionOnTime 11 = false ∧
    dumaArticle80_1DecisionPermitted 3 10 false = true ∧
    dumaArticle80_1DecisionPermitted 3 10 true = false ∧
    dumaArticle80_1DecisionPermitted 4 5 false = false := by
  decide

theorem duma_article80_1_last_day_anchor_and_count_start :
    dumaArticle80_1DeadlineAnchorIsLastVotingDay true 14 14 = true ∧
    dumaArticle80_1DeadlineAnchorIsLastVotingDay true 15 14 = false ∧
    dumaArticle80_1CountingMayStart false true = false ∧
    dumaArticle80_1CountingMayStart true false = false ∧
    dumaArticle80_1CountingMayStart true true = true := by
  decide

theorem duma_article80_1_prevents_conflicting_early_and_mobile_voting :
    dumaArticle80_1EarlyVotingPermitted true = false ∧
    dumaArticle80_1Article83OutsideVotingPermitted true = false ∧
    dumaArticle80_1EarlyVotingPermitted false = true ∧
    dumaArticle80_1Article83OutsideVotingPermitted false = true ∧
    dumaArticle80_1AdditionalVotingMethodsPermitted true true = true ∧
    dumaArticle80_1AdditionalVotingMethodsPermitted false true = false := by
  decide

/-! Article 81 — ordinary voting hours are 08:00 through 20:00 local time.
The 20:00 boundary closes voting; it is not an additional voting hour.
The two notices (voters and observers) are assessed independently. -/

def dumaArticle81PollingRoomOpenAtLocalHour (localHour : Nat) : Bool :=
  decide (localHour ≥ dumaArticle81RegularVotingStartHour ∧
    localHour < dumaArticle81RegularVotingEndHour)

def dumaArticle81VoterNoticeOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle81RegularVotingNoticeDays)

def dumaArticle81ObserverNoticeOnTime (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ dumaArticle81EarlyVotingNoticeDays)

structure DumaArticle81BallotIssueCase where
  voterIdentityVerified : Option Bool
  voterIncludedInCorrectList : Option Bool
  voterSignedBallotReceipt : Option Bool
  ballotTypeMatchesElection : Option Bool
  ballotWasIssuedPersonally : Option Bool
  deriving Repr

def dumaArticle81BallotIssueAssessment
    (facts : DumaArticle81BallotIssueCase) : Assessment :=
  allRequired
    [facts.voterIdentityVerified, facts.voterIncludedInCorrectList,
     facts.voterSignedBallotReceipt, facts.ballotTypeMatchesElection,
     facts.ballotWasIssuedPersonally]

structure DumaArticle81PollingRoomSafeguards where
  emptyBoxesInspectedBeforeVoting : Option Bool
  ballotBoxesSealedBeforeVoting : Option Bool
  votingSecrecyProvided : Option Bool
  observersCanObserveWithoutInterference : Option Bool
  pencilsNotUsedForBallotMarking : Option Bool
  deriving Repr

def dumaArticle81PollingRoomSafeguardsAssessment
    (facts : DumaArticle81PollingRoomSafeguards) : Assessment :=
  allRequired
    [facts.emptyBoxesInspectedBeforeVoting, facts.ballotBoxesSealedBeforeVoting,
     facts.votingSecrecyProvided, facts.observersCanObserveWithoutInterference,
     facts.pencilsNotUsedForBallotMarking]

def dumaArticle81SpoiledBallotReplacementAssessment
    (spoiledBallotReturnedAndCancelled : Option Bool)
    (replacementBallotIssued : Option Bool)
    (secondReplacementAuthorisedByCommissionDecision : Option Bool) : Assessment :=
  allRequired
    [spoiledBallotReturnedAndCancelled, replacementBallotIssued,
     secondReplacementAuthorisedByCommissionDecision]

theorem duma_article81_voting_hours_and_notices :
    dumaArticle81PollingRoomOpenAtLocalHour 8 = true ∧
    dumaArticle81PollingRoomOpenAtLocalHour 19 = true ∧
    dumaArticle81PollingRoomOpenAtLocalHour 20 = false ∧
    dumaArticle81PollingRoomOpenAtLocalHour 7 = false ∧
    dumaArticle81VoterNoticeOnTime 10 = true ∧
    dumaArticle81VoterNoticeOnTime 9 = false ∧
    dumaArticle81ObserverNoticeOnTime 5 = true ∧
    dumaArticle81ObserverNoticeOnTime 4 = false := by
  decide

theorem duma_article81_ballot_issue_and_room_safeguards :
    dumaArticle81BallotIssueAssessment
      { voterIdentityVerified := some true, voterIncludedInCorrectList := some true,
        voterSignedBallotReceipt := some true, ballotTypeMatchesElection := some true,
        ballotWasIssuedPersonally := some true } = .satisfied ∧
    dumaArticle81BallotIssueAssessment
      { voterIdentityVerified := some true, voterIncludedInCorrectList := some true,
        voterSignedBallotReceipt := some false, ballotTypeMatchesElection := some true,
        ballotWasIssuedPersonally := some true } = .violated ∧
    dumaArticle81PollingRoomSafeguardsAssessment
      { emptyBoxesInspectedBeforeVoting := some true,
        ballotBoxesSealedBeforeVoting := some true, votingSecrecyProvided := some true,
        observersCanObserveWithoutInterference := some true,
        pencilsNotUsedForBallotMarking := some true } = .satisfied ∧
    dumaArticle81SpoiledBallotReplacementAssessment
      (some true) (some true) (some false) = .violated := by
  decide

/-! Article 82 — special early voting for remote/hard-to-reach areas and
foreign polling stations uses a different statutory advance window. -/

def dumaArticle82RemoteAreaEarlyVotingWindowValid (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 1 ∧
    daysBeforeVoting ≤ dumaArticle82RemoteAreaEarlyVotingLeadDays)

def dumaArticle82ForeignStationEarlyVotingWindowValid (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 1 ∧
    daysBeforeVoting ≤ dumaArticle82ForeignPollingStationEarlyVotingLeadDays)

theorem duma_article82_early_voting_windows_are_distinct :
    dumaArticle82RemoteAreaEarlyVotingWindowValid 20 = true ∧
    dumaArticle82RemoteAreaEarlyVotingWindowValid 21 = false ∧
    dumaArticle82RemoteAreaEarlyVotingWindowValid 1 = true ∧
    dumaArticle82RemoteAreaEarlyVotingWindowValid 0 = false ∧
    dumaArticle82ForeignStationEarlyVotingWindowValid 15 = true ∧
    dumaArticle82ForeignStationEarlyVotingWindowValid 16 = false ∧
    dumaArticle82ForeignStationEarlyVotingWindowValid 1 = true ∧
    dumaArticle82ForeignStationEarlyVotingWindowValid 0 = false := by
  decide

/-! Article 83 — voting outside the premises. An application is accepted
during the statutory ten-day period until six hours before voting closes.
Observers receive at least thirty minutes' notice before the mobile group
departs. The portable-box ballot reserve may exceed applications by no more
than five percent, but may never be less than two ballots. -/

def dumaArticle83OutsideVotingApplicationWindowValid
    (daysBeforeVoting : Nat)
    (hoursBeforeVotingClose : Nat) : Bool :=
  decide (daysBeforeVoting ≤ 10 ∧ hoursBeforeVotingClose ≥ 6)

def dumaArticle83ObserverDepartureNoticeValid (minutesNotice : Nat) : Bool :=
  decide (minutesNotice ≥ 30)

def dumaArticle83MobileBallotReserveMaximum
    (applicationsReceived : Nat) : Nat :=
  max 2 ((applicationsReceived * 105 + 99) / 100)

def dumaArticle83MobileBallotReserveValid
    (ballotsIssued applicationsReceived : Nat) : Bool :=
  decide (applicationsReceived > 0 ∧ ballotsIssued ≥ 2 ∧
    ballotsIssued ≤ dumaArticle83MobileBallotReserveMaximum applicationsReceived)

def dumaArticle83MobileVotingSafeguardsAssessment
    (voterIdentityChecked : Option Bool)
    (voterListReceiptSigned : Option Bool)
    (mobileBoxSealedBeforeDeparture : Option Bool)
    (observersCouldFollowMobileVoting : Option Bool)
    (voterChoiceRemainedSecret : Option Bool) : Assessment :=
  allRequired
    [voterIdentityChecked, voterListReceiptSigned,
     mobileBoxSealedBeforeDeparture, observersCouldFollowMobileVoting,
     voterChoiceRemainedSecret]

theorem duma_article83_mobile_voting_deadlines_and_ballot_reserve :
    dumaArticle83OutsideVotingApplicationWindowValid 10 6 = true ∧
    dumaArticle83OutsideVotingApplicationWindowValid 11 6 = false ∧
    dumaArticle83OutsideVotingApplicationWindowValid 10 5 = false ∧
    dumaArticle83ObserverDepartureNoticeValid 30 = true ∧
    dumaArticle83ObserverDepartureNoticeValid 29 = false ∧
    dumaArticle83MobileBallotReserveValid 105 100 = true ∧
    dumaArticle83MobileBallotReserveValid 106 100 = false ∧
    dumaArticle83MobileBallotReserveValid 2 1 = true ∧
    dumaArticle83MobileBallotReserveValid 3 1 = false ∧
    dumaArticle83MobileBallotReserveValid 1 1 = false := by
  decide

theorem duma_article83_mobile_voting_requires_secrecy_and_observation :
    dumaArticle83MobileVotingSafeguardsAssessment
      (some true) (some true) (some true) (some true) (some true) = .satisfied ∧
    dumaArticle83MobileVotingSafeguardsAssessment
      (some true) (some true) (some true) (some false) (some true) = .violated := by
  decide

/-! Article 84 — protocol receipt and observer access. The model requires
the receipt, certification and access facts to be supplied by the
documentary/evidentiary layer; it does not invent the existence of a
particular observer or protocol. -/

structure DumaArticle84ProtocolReceiptCase where
  protocolCopyReceived : Option Bool
  receiptTimeRecorded : Option Bool
  deliveredByAuthorisedCommission : Option Bool
  observersCouldVerifyReceipt : Option Bool
  deriving Repr

def dumaArticle84ProtocolReceiptAssessment
    (facts : DumaArticle84ProtocolReceiptCase) : Assessment :=
  allRequired
    [facts.protocolCopyReceived, facts.receiptTimeRecorded,
     facts.deliveredByAuthorisedCommission, facts.observersCouldVerifyReceipt]

/-! Article 85 — public counting begins immediately after voting closes,
proceeds continuously and is not suspended before completion. Unused
ballots are cancelled before counting valid/invalid ballots. -/

structure DumaArticle85CountingCase where
  votingFinished : Option Bool
  countingStartedImmediately : Option Bool
  countingActionsPublicAndObserved : Option Bool
  countingNotSuspended : Option Bool
  unusedBallotsCancelledAndCountedSeparately : Option Bool
  ballotsSortedByPrescribedType : Option Bool
  invalidBallotsSeparated : Option Bool
  votesForEachChoiceCountedSeparately : Option Bool
  deriving Repr

def dumaArticle85CountingAssessment
    (facts : DumaArticle85CountingCase) : Assessment :=
  allRequired
    [facts.votingFinished, facts.countingStartedImmediately,
     facts.countingActionsPublicAndObserved, facts.countingNotSuspended,
     facts.unusedBallotsCancelledAndCountedSeparately,
     facts.ballotsSortedByPrescribedType, facts.invalidBallotsSeparated,
     facts.votesForEachChoiceCountedSeparately]

def dumaArticle85BallotValidForCandidateChoice
    (marksInCandidateSquares : Nat)
    (allRequiredBallotSecurityMarksPresent : Bool)
    (ballotFormValid : Bool) : Bool :=
  allRequired
    [some (decide (marksInCandidateSquares = 1)),
     some allRequiredBallotSecurityMarksPresent,
     some ballotFormValid] == .satisfied

def dumaArticle85BallotInvalidForCandidateChoice
    (marksInCandidateSquares : Nat)
    (ballotFormValid : Bool) : Bool :=
  marksInCandidateSquares = 0 || marksInCandidateSquares > 1 || !ballotFormValid

theorem duma_article85_counting_is_public_continuous_and_sequential :
    dumaArticle85CountingAssessment
      { votingFinished := some true, countingStartedImmediately := some true,
        countingActionsPublicAndObserved := some true, countingNotSuspended := some true,
        unusedBallotsCancelledAndCountedSeparately := some true,
        ballotsSortedByPrescribedType := some true, invalidBallotsSeparated := some true,
        votesForEachChoiceCountedSeparately := some true } = .satisfied ∧
    dumaArticle85CountingAssessment
      { votingFinished := some true, countingStartedImmediately := some true,
        countingActionsPublicAndObserved := some true, countingNotSuspended := some false,
        unusedBallotsCancelledAndCountedSeparately := some true,
        ballotsSortedByPrescribedType := some true, invalidBallotsSeparated := some true,
        votesForEachChoiceCountedSeparately := some true } = .violated := by
  decide

theorem duma_article85_ballot_validity_distinguishes_zero_one_and_multiple_marks :
    dumaArticle85BallotValidForCandidateChoice 1 true true = true ∧
    dumaArticle85BallotValidForCandidateChoice 0 true true = false ∧
    dumaArticle85BallotValidForCandidateChoice 2 true true = false ∧
    dumaArticle85BallotInvalidForCandidateChoice 0 true = true ∧
    dumaArticle85BallotInvalidForCandidateChoice 1 false = true := by
  decide

/-! Article 86 — precinct protocols. Both the protocol and its control
ratios must be complete; two copies and required signatures are not
substituted by an electronic printout. -/

structure DumaArticle86PrecinctProtocolCase where
  prescribedFormUsed : Option Bool
  allMandatoryRowsPresent : Option Bool
  numbersEnteredAsDigitsAndWords : Option Bool
  twoCopiesPrepared : Option Bool
  decisiveMembersSignaturesPresent : Option Bool
  dateAndTimeRecorded : Option Bool
  statutoryControlRatiosSatisfied : Option Bool
  deriving Repr

def dumaArticle86PrecinctProtocolAssessment
    (facts : DumaArticle86PrecinctProtocolCase) : Assessment :=
  allRequired
    [facts.prescribedFormUsed, facts.allMandatoryRowsPresent,
     facts.numbersEnteredAsDigitsAndWords, facts.twoCopiesPrepared,
     facts.decisiveMembersSignaturesPresent, facts.dateAndTimeRecorded,
     facts.statutoryControlRatiosSatisfied]

theorem duma_article86_precinct_protocol_has_cumulative_requirements :
    dumaArticle86PrecinctProtocolAssessment
      { prescribedFormUsed := some true, allMandatoryRowsPresent := some true,
        numbersEnteredAsDigitsAndWords := some true, twoCopiesPrepared := some true,
        decisiveMembersSignaturesPresent := some true, dateAndTimeRecorded := some true,
        statutoryControlRatiosSatisfied := some true } = .satisfied ∧
    dumaArticle86PrecinctProtocolAssessment
      { prescribedFormUsed := some true, allMandatoryRowsPresent := some true,
        numbersEnteredAsDigitsAndWords := some true, twoCopiesPrepared := some false,
        decisiveMembersSignaturesPresent := some true, dateAndTimeRecorded := some true,
        statutoryControlRatiosSatisfied := some true } = .violated := by
  decide

/-! Article 87 — district commission aggregation. A candidate is elected
in a single-member district only if they have strictly more votes than every
other candidate. A tie does not silently yield a winner in this model. -/

def dumaArticle87SingleMemberWinner
    (candidateVotes : Nat) (otherCandidateVotes : List Nat) : Bool :=
  otherCandidateVotes.all (fun votes => candidateVotes > votes)

def dumaArticle87HigherCommissionAggregationAssessment
    (allSubordinateProtocolsReceived : Option Bool)
    (protocolFormsAndControlRatiosVerified : Option Bool)
    (aggregateTablePrepared : Option Bool)
    (aggregateTableSigned : Option Bool)
    (observersCouldObserveAggregation : Option Bool) : Assessment :=
  allRequired
    [allSubordinateProtocolsReceived, protocolFormsAndControlRatiosVerified,
     aggregateTablePrepared, aggregateTableSigned, observersCouldObserveAggregation]

theorem duma_article87_single_member_result_requires_strict_plurality :
    dumaArticle87SingleMemberWinner 51 [50, 49, 20] = true ∧
    dumaArticle87SingleMemberWinner 50 [50, 49] = false ∧
    dumaArticle87SingleMemberWinner 49 [50, 48] = false := by
  decide

theorem duma_article87_higher_commission_must_verify_protocols :
    dumaArticle87HigherCommissionAggregationAssessment
      (some true) (some true) (some true) (some true) (some true) = .satisfied ∧
    dumaArticle87HigherCommissionAggregationAssessment
      (some true) (some false) (some true) (some true) (some true) = .violated := by
  decide

/-! Article 88 — the federal-list threshold and the two-step admission rules
are not interchangeable. An election is not held if no list reaches 5% or
if all votes for lists together do not exceed 50% of participants. Invalidity
also follows where invalidated precincts account for at least 25% of all
district voters, or a court so decides. -/

inductive DumaArticle88ListAdmissionRoute where
  | electionNotHeld
  | barrierListsOnly
  | majorityListAndBestBelowBarrier
  | includeBelowBarrierUntilCombinedShareExceedsHalf
  deriving BEq, DecidableEq, Repr

def dumaArticle88ListMeetsFivePercentBarrier
    (listVotes participatingVotes : Nat) : Bool :=
  decide (participatingVotes > 0 ∧
    listVotes * 100 ≥ participatingVotes *
      dumaArticle88MinimumQualifyingListVotePercent)

def dumaArticle88SumVotes (votes : List Nat) : Nat :=
  votes.foldl (fun total count => total + count) 0

def dumaArticle88BarrierListVotes
    (listVotes : List Nat) (participatingVotes : Nat) : List Nat :=
  listVotes.filter (fun votes =>
    dumaArticle88ListMeetsFivePercentBarrier votes participatingVotes)

def dumaArticle88BelowBarrierListVotes
    (listVotes : List Nat) (participatingVotes : Nat) : List Nat :=
  listVotes.filter (fun votes =>
    !dumaArticle88ListMeetsFivePercentBarrier votes participatingVotes)

def dumaArticle88DistributionRoute
    (listVotes : List Nat) (participatingVotes : Nat) : DumaArticle88ListAdmissionRoute :=
  let barrierVotes := dumaArticle88BarrierListVotes listVotes participatingVotes
  let barrierCount := barrierVotes.length
  let barrierSum := dumaArticle88SumVotes barrierVotes
  let allListVotes := dumaArticle88SumVotes listVotes
  if participatingVotes = 0 || barrierCount = 0 ||
      allListVotes * 2 ≤ participatingVotes then
    .electionNotHeld
  else if barrierCount ≥ dumaArticle88MinimumQualifyingLists &&
      barrierSum * 2 > participatingVotes then
    .barrierListsOnly
  else if barrierCount = 1 && barrierSum * 2 > participatingVotes then
    .majorityListAndBestBelowBarrier
  else
    .includeBelowBarrierUntilCombinedShareExceedsHalf

def dumaArticle88PrecinctInvalidityQuarterReached
    (votersOnInvalidPrecinctLists totalVoters : Nat) : Bool :=
  decide (totalVoters > 0 ∧ votersOnInvalidPrecinctLists * 4 ≥ totalVoters)

def dumaArticle88ResultsInvalidAssessment
    (actualWillCannotBeReliablyDetermined : Option Bool)
    (invalidPrecinctQuarterReached : Option Bool)
    (courtInvalidityDecision : Option Bool) : Assessment :=
  anyGround
    [actualWillCannotBeReliablyDetermined,
     invalidPrecinctQuarterReached, courtInvalidityDecision]

theorem duma_article88_five_percent_and_election_failure_thresholds :
    dumaArticle88ListMeetsFivePercentBarrier 50 1000 = true ∧
    dumaArticle88ListMeetsFivePercentBarrier 49 1000 = false ∧
    dumaArticle88DistributionRoute [300, 250, 450] 1000 =
      .barrierListsOnly ∧
    dumaArticle88DistributionRoute [300, 200, 30, 20] 1000 =
      .includeBelowBarrierUntilCombinedShareExceedsHalf ∧
    dumaArticle88DistributionRoute [600, 40, 30, 30] 1000 =
      .majorityListAndBestBelowBarrier ∧
    dumaArticle88DistributionRoute [40, 30, 30] 1000 =
      .electionNotHeld ∧
    dumaArticle88DistributionRoute [300, 200] 1000 =
      .electionNotHeld := by
  decide

theorem duma_article88_invalidity_quarter_is_inclusive :
    dumaArticle88PrecinctInvalidityQuarterReached 25 100 = true ∧
    dumaArticle88PrecinctInvalidityQuarterReached 24 100 = false ∧
    dumaArticle88PrecinctInvalidityQuarterReached 0 0 = false := by
  decide

/-! Article 89 — proportional distribution of 225 list seats. Initial
entitlements use the integer whole-number part of each list's quota.
Remaining seats are assigned by the largest fractional remainder rounded
to six decimal places, with the higher-vote list breaking an exact tie. -/

def dumaArticle89InitialMandates
    (listVotes totalVotesForAdmittedLists : Nat) : Nat :=
  if totalVotesForAdmittedLists = 0 then 0
  else listVotes * dumaArticle89FederalDistrictMandateCount /
    totalVotesForAdmittedLists

def dumaArticle89RemainderNumerator
    (listVotes totalVotesForAdmittedLists : Nat) : Nat :=
  if totalVotesForAdmittedLists = 0 then 0
  else listVotes * dumaArticle89FederalDistrictMandateCount %
    totalVotesForAdmittedLists

def dumaArticle89RemainderAtSixDecimals
    (listVotes totalVotesForAdmittedLists : Nat) : Nat :=
  if totalVotesForAdmittedLists = 0 then 0
  else dumaArticle89RemainderNumerator listVotes totalVotesForAdmittedLists *
    1000000 / totalVotesForAdmittedLists

def dumaArticle89RemainderPriority
    (leftListVotes rightListVotes totalVotesForAdmittedLists : Nat) : Bool :=
  let leftRemainder :=
    dumaArticle89RemainderAtSixDecimals leftListVotes totalVotesForAdmittedLists
  let rightRemainder :=
    dumaArticle89RemainderAtSixDecimals rightListVotes totalVotesForAdmittedLists
  leftRemainder > rightRemainder ||
    (leftRemainder = rightRemainder && leftListVotes > rightListVotes)

def dumaArticle89UnallocatedSeats
    (initialSeatCounts : List Nat) : Nat :=
  dumaArticle89FederalDistrictMandateCount -
    dumaArticle88SumVotes initialSeatCounts

/-! Part 4: candidates in the federal-wide part of the list receive
mandates first, in their statutory order. Only the remainder is distributed
to regional groups under parts 5–6. -/

def dumaArticle89RegionalMandatesRemainingAfterFederalPart
    (listMandates registeredFederalPartCandidates : Nat) : Nat :=
  listMandates - min listMandates registeredFederalPartCandidates

def dumaArticle89RegionalGroupInitialMandates
    (regionalGroupVotes totalRegionalGroupVotes listMandates
      registeredFederalPartCandidates : Nat) : Nat :=
  let remaining :=
    dumaArticle89RegionalMandatesRemainingAfterFederalPart
      listMandates registeredFederalPartCandidates
  if totalRegionalGroupVotes = 0 then 0
  else regionalGroupVotes * remaining / totalRegionalGroupVotes

def dumaArticle89RegionalGroupRemainderNumerator
    (regionalGroupVotes totalRegionalGroupVotes listMandates
      registeredFederalPartCandidates : Nat) : Nat :=
  let remaining :=
    dumaArticle89RegionalMandatesRemainingAfterFederalPart
      listMandates registeredFederalPartCandidates
  if totalRegionalGroupVotes = 0 then 0
  else regionalGroupVotes * remaining % totalRegionalGroupVotes

def dumaArticle89RegionalGroupRemainderAtSixDecimals
    (regionalGroupVotes totalRegionalGroupVotes listMandates
      registeredFederalPartCandidates : Nat) : Nat :=
  if totalRegionalGroupVotes = 0 then 0
  else
    dumaArticle89RegionalGroupRemainderNumerator regionalGroupVotes
      totalRegionalGroupVotes listMandates registeredFederalPartCandidates *
      1000000 / totalRegionalGroupVotes

def dumaArticle89RegionalGroupRemainderPriority
    (leftGroupVotes rightGroupVotes totalRegionalGroupVotes listMandates
      registeredFederalPartCandidates : Nat) : Bool :=
  let leftRemainder :=
    dumaArticle89RegionalGroupRemainderAtSixDecimals leftGroupVotes
      totalRegionalGroupVotes listMandates registeredFederalPartCandidates
  let rightRemainder :=
    dumaArticle89RegionalGroupRemainderAtSixDecimals rightGroupVotes
      totalRegionalGroupVotes listMandates registeredFederalPartCandidates
  leftRemainder > rightRemainder ||
    (leftRemainder = rightRemainder && leftGroupVotes > rightGroupVotes)

/-! Parts 6–7: after all groups/lists which had no remainder-seat award
but still have unmandated registered candidates are served, further seats
go one by one to the lowest extra-distribution coefficient. Comparisons are
exact cross-products; equal ratios are broken by the higher vote total. -/

def dumaArticle89AdditionalRegionalGroupMandatePriority
    (leftMandates leftVotes rightMandates rightVotes : Nat) : Bool :=
  leftVotes > 0 && rightVotes > 0 &&
    (leftMandates * rightVotes < rightMandates * leftVotes ||
      (leftMandates * rightVotes = rightMandates * leftVotes &&
        leftVotes > rightVotes))

def dumaArticle89AdditionalFederalListMandatePriority
    (leftMandates leftVotes rightMandates rightVotes : Nat) : Bool :=
  dumaArticle89AdditionalRegionalGroupMandatePriority
    leftMandates leftVotes rightMandates rightVotes

def dumaArticle89GroupEligibleForFirstExtraRound
    (groupReceivedNoRemainderMandate : Bool)
    (hasRegisteredCandidateWithoutMandate : Bool) : Bool :=
  groupReceivedNoRemainderMandate && hasRegisteredCandidateWithoutMandate

def dumaArticle89FederalListEligibleForAdditionalDistribution
    (hasRegisteredCandidateWithoutMandate : Bool) : Bool :=
  hasRegisteredCandidateWithoutMandate

/-! Part 8: a vacant mandate first goes to an unmandated candidate in the
same regional group or federal-wide list part. Only when none exists is it
reallocated to another group of the same list under part 6. -/

def dumaArticle89VacantMandateFilledWithinOriginalGroup
    (unmandatedRegisteredCandidateExistsInOriginalGroup : Bool) : Bool :=
  unmandatedRegisteredCandidateExistsInOriginalGroup

def dumaArticle89VacantMandateRequiresSameListRedistribution
    (unmandatedRegisteredCandidateExistsInOriginalGroup : Bool)
    (otherEligibleGroupExistsInSameList : Bool) : Bool :=
  !unmandatedRegisteredCandidateExistsInOriginalGroup &&
    otherEligibleGroupExistsInSameList

/-! Part 9: where a list has no registered candidates who can receive the
remaining mandates, they stay vacant until the next Duma election unless
the unqualified-list restoration rule in part 10 is triggered. -/

def dumaArticle89UnallocatedMandatesRemainVacant
    (noRegisteredCandidatesRemain : Bool)
    (DumaWouldBecomeUnlawfullyIncomplete : Bool) : Bool :=
  noRegisteredCandidatesRemain && !DumaWouldBecomeUnlawfullyIncomplete

/-! Part 10: a non-admitted list can enter only if the Duma would otherwise
be unlawfully incomplete and the list's vote count exceeds the first
electoral quotient. The maximum for each such list is an explicit
counterfactual entitlement supplied by a separate proportional calculation. -/

def dumaArticle89FirstElectoralQuotientExceeded
    (listVotes totalVotesForAdmittedLists : Nat) : Bool :=
  listVotes * dumaArticle89FederalDistrictMandateCount >
    totalVotesForAdmittedLists

def dumaArticle89RestorationEligibilityAssessment
    (DumaWouldBecomeUnlawfullyIncomplete : Option Bool)
    (listVotesExceedFirstQuotient : Option Bool)
    (registeredCandidatesWithoutMandatesExist : Option Bool)
    (counterfactualEntitlementWithinCap : Option Bool) : Assessment :=
  allRequired
    [DumaWouldBecomeUnlawfullyIncomplete,
     listVotesExceedFirstQuotient,
     registeredCandidatesWithoutMandatesExist,
     counterfactualEntitlementWithinCap]

def dumaArticle89CandidateReceivesListSeat
    (candidatePosition listMandates : Nat)
    (candidateAlreadyElectedInSingleMemberDistrict : Bool) : Bool :=
  candidatePosition < listMandates &&
    !candidateAlreadyElectedInSingleMemberDistrict

theorem duma_article89_initial_mandates_and_remainders :
    dumaArticle89InitialMandates 333 1000 = 74 ∧
    dumaArticle89InitialMandates 667 1000 = 150 ∧
    dumaArticle89RemainderNumerator 333 1000 = 925 ∧
    dumaArticle89RemainderNumerator 667 1000 = 75 ∧
    dumaArticle89RemainderPriority 333 667 1000 = true ∧
    dumaArticle89UnallocatedSeats [74, 150] = 1 ∧
    dumaArticle89InitialMandates 0 0 = 0 := by
  decide

theorem duma_article89_full_group_and_additional_distribution_rules :
    dumaArticle89RegionalMandatesRemainingAfterFederalPart 100 10 = 90 ∧
    dumaArticle89RegionalGroupInitialMandates 2500 10000 100 0 = 25 ∧
    dumaArticle89RegionalGroupInitialMandates 2500 10000 100 10 = 22 ∧
    dumaArticle89RegionalGroupRemainderNumerator 2500 10000 100 10 = 5000 ∧
    dumaArticle89RegionalGroupRemainderPriority 2500 2000 10000 100 10 = true ∧
    dumaArticle89GroupEligibleForFirstExtraRound true true = true ∧
    dumaArticle89GroupEligibleForFirstExtraRound false true = false ∧
    dumaArticle89AdditionalRegionalGroupMandatePriority 2 100 3 100 = true ∧
    dumaArticle89AdditionalRegionalGroupMandatePriority 2 150 2 100 = true ∧
    dumaArticle89AdditionalRegionalGroupMandatePriority 2 100 2 150 = false ∧
    dumaArticle89AdditionalRegionalGroupMandatePriority 2 200 1 100 = true ∧
    dumaArticle89AdditionalRegionalGroupMandatePriority 1 100 2 200 = false ∧
    dumaArticle89AdditionalRegionalGroupMandatePriority 1 200 2 100 = true ∧
    dumaArticle89AdditionalFederalListMandatePriority 2 100 3 100 = true ∧
    dumaArticle89VacantMandateFilledWithinOriginalGroup true = true ∧
    dumaArticle89VacantMandateRequiresSameListRedistribution false true = true ∧
    dumaArticle89UnallocatedMandatesRemainVacant true false = true ∧
    dumaArticle89UnallocatedMandatesRemainVacant true true = false ∧
    dumaArticle89FirstElectoralQuotientExceeded 5 1000 = true ∧
    dumaArticle89FirstElectoralQuotientExceeded 4 1000 = false ∧
    dumaArticle89RestorationEligibilityAssessment (some true) (some true)
      (some true) (some true) = .satisfied ∧
    dumaArticle89CandidateReceivesListSeat 0 10 false = true ∧
    dumaArticle89CandidateReceivesListSeat 9 10 false = true ∧
    dumaArticle89CandidateReceivesListSeat 10 10 false = false ∧
    dumaArticle89CandidateReceivesListSeat 0 10 true = false := by
  decide

/-! Article 90 — the CEC determines overall results within two weeks of
voting. A result decision is not replaced by a preliminary data feed. -/

def dumaArticle90OverallResultsOnTime (daysAfterVoting : Nat) : Bool :=
  decide (daysAfterVoting ≤ dumaArticle90OverallResultsDeadlineWeeks * 7)

theorem duma_article90_overall_results_deadline :
    dumaArticle90OverallResultsOnTime 14 = true ∧
    dumaArticle90OverallResultsOnTime 15 = false := by
  decide

/-! Article 91 — repeat elections are appointed within four months in the
specified exceptional case, otherwise within one year; notice is published
within three days, and the campaign period may be shortened by at most one
third. -/

def dumaArticle91RepeatElectionAppointmentOnTime
    (exceptionalCase : Bool)
    (monthsAfterRepeatElectionGround yearsAfterRepeatElectionGround : Nat) : Bool :=
  if exceptionalCase then
    decide (monthsAfterRepeatElectionGround ≤
      dumaArticle91ExceptionalRepeatElectionDeadlineMonths)
  else
    decide (yearsAfterRepeatElectionGround ≤
      dumaArticle91OrdinaryRepeatElectionDeadlineYears)

def dumaArticle91RepeatElectionNoticeOnTime (daysAfterDecision : Nat) : Bool :=
  decide (daysAfterDecision ≤ dumaArticle91RepeatElectionNoticeDeadlineDays)

def dumaArticle91ShortenedCampaignPeriodAllowed
    (originalCampaignDays shortenedCampaignDays : Nat) : Bool :=
  decide (originalCampaignDays > 0 ∧
    shortenedCampaignDays * dumaArticle91MaximumCampaignPeriodReductionDenominator ≥
      originalCampaignDays *
        (dumaArticle91MaximumCampaignPeriodReductionDenominator -
          dumaArticle91MaximumCampaignPeriodReductionNumerator))

theorem duma_article91_repeat_election_deadlines_and_campaign_length :
    dumaArticle91RepeatElectionAppointmentOnTime true 4 0 = true ∧
    dumaArticle91RepeatElectionAppointmentOnTime true 5 0 = false ∧
    dumaArticle91RepeatElectionAppointmentOnTime false 0 1 = true ∧
    dumaArticle91RepeatElectionAppointmentOnTime false 0 2 = false ∧
    dumaArticle91RepeatElectionNoticeOnTime 3 = true ∧
    dumaArticle91RepeatElectionNoticeOnTime 4 = false ∧
    dumaArticle91ShortenedCampaignPeriodAllowed 90 60 = true ∧
    dumaArticle91ShortenedCampaignPeriodAllowed 90 59 = false := by
  decide

/-! Article 92 — elected candidates submit their statutory eligibility
documents within five days; the CEC notifies the candidate within three
days of the relevant decision. -/

def dumaArticle92ElectedCandidateDocumentsOnTime (daysAfterElectionDecision : Nat) : Bool :=
  decide (daysAfterElectionDecision ≤ dumaArticle92ElectedCandidateDocumentDeadlineDays)

def dumaArticle92CandidateNoticeOnTime (daysAfterDecision : Nat) : Bool :=
  decide (daysAfterDecision ≤ dumaArticle92NoticeOfApplicationDeadlineDays)

def dumaArticle92MandateCanBeRegisteredAssessment
    (requiredDocumentsSubmitted : Option Bool)
    (candidateStillMeetsElectionRequirements : Option Bool) : Assessment :=
  allRequired [requiredDocumentsSubmitted, candidateStillMeetsElectionRequirements]

theorem duma_article92_candidate_document_deadlines :
    dumaArticle92ElectedCandidateDocumentsOnTime 5 = true ∧
    dumaArticle92ElectedCandidateDocumentsOnTime 6 = false ∧
    dumaArticle92CandidateNoticeOnTime 3 = true ∧
    dumaArticle92CandidateNoticeOnTime 4 = false ∧
    dumaArticle92MandateCanBeRegisteredAssessment
      (some true) (some true) = .satisfied ∧
    dumaArticle92MandateCanBeRegisteredAssessment
      (some true) (some false) = .violated := by
  decide

/-! Article 93 — the subject commission publishes territorial data within
two weeks, corrected data within one week, the CEC publishes overall
results within three weeks, detailed data within two months, and web data
within seven days after the detailed publication; web availability lasts
at least one year. -/

def dumaArticle93RegionalResultsOnTime (daysAfterVoting : Nat) : Bool :=
  decide (daysAfterVoting ≤ dumaArticle93RegionalResultsPublicationDeadlineWeeks * 7)

def dumaArticle93CorrectedDataOnTime (daysAfterCorrectionDecision : Nat) : Bool :=
  decide (daysAfterCorrectionDecision ≤ dumaArticle93CorrectionPublicationDeadlineWeeks * 7)

def dumaArticle93OverallResultsOnTime (daysAfterVoting : Nat) : Bool :=
  decide (daysAfterVoting ≤ dumaArticle93OverallResultsPublicationDeadlineWeeks * 7)

def dumaArticle93DetailedResultsOnTime (monthsAfterVoting : Nat) : Bool :=
  decide (monthsAfterVoting ≤ dumaArticle93DetailedPublicationDeadlineMonths)

def dumaArticle93OnlinePostingOnTime (daysAfterDetailedPublication : Nat) : Bool :=
  decide (daysAfterDetailedPublication ≤ dumaArticle93OnlinePostingDeadlineDays)

def dumaArticle93OnlineRetentionComplies (yearsAvailable : Nat) : Bool :=
  decide (yearsAvailable ≥ dumaArticle93OnlineRetentionMinimumYears)

theorem duma_article93_publication_and_retention_deadlines :
    dumaArticle93RegionalResultsOnTime 14 = true ∧
    dumaArticle93RegionalResultsOnTime 15 = false ∧
    dumaArticle93CorrectedDataOnTime 7 = true ∧
    dumaArticle93CorrectedDataOnTime 8 = false ∧
    dumaArticle93OverallResultsOnTime 21 = true ∧
    dumaArticle93OverallResultsOnTime 22 = false ∧
    dumaArticle93DetailedResultsOnTime 2 = true ∧
    dumaArticle93DetailedResultsOnTime 3 = false ∧
    dumaArticle93OnlinePostingOnTime 7 = true ∧
    dumaArticle93OnlinePostingOnTime 8 = false ∧
    dumaArticle93OnlineRetentionComplies 1 = true ∧
    dumaArticle93OnlineRetentionComplies 0 = false := by
  decide

/-! Article 94 — GAS "Vybory" data is preliminary until the legally
authoritative protocol stage, must be available to observers/read-only
Internet subscribers, and must not flow downwards while voting is underway. -/

def dumaArticle94GASVyboryMandatoryForOperationalElectionData : Bool := true

def dumaArticle94ProtocolDataTransmissionOnTime
    (protocolSigned : Bool)
    (technicalEquipmentAvailable : Bool)
    (transmittedImmediatelyAfterSignature : Bool) : Bool :=
  !technicalEquipmentAvailable ||
    (protocolSigned && transmittedImmediatelyAfterSignature)

def dumaArticle94DownwardTransferProhibited
    (votingStarted protocolSignedByLowerCommission : Bool) : Bool :=
  votingStarted && !protocolSignedByLowerCommission

def dumaArticle94InternetAccessReadOnlyAssessment
    (publicAccessAvailable : Option Bool)
    (readOnlyModeEnforced : Option Bool)
    (preliminaryDataClearlyDistinguishedFromLegalResult : Option Bool) : Assessment :=
  allRequired
    [publicAccessAvailable, readOnlyModeEnforced,
     preliminaryDataClearlyDistinguishedFromLegalResult]

theorem duma_article94_gas_transfer_and_read_only_access :
    dumaArticle94ProtocolDataTransmissionOnTime true true true = true ∧
    dumaArticle94ProtocolDataTransmissionOnTime true true false = false ∧
    dumaArticle94ProtocolDataTransmissionOnTime false false false = true ∧
    dumaArticle94DownwardTransferProhibited true false = true ∧
    dumaArticle94DownwardTransferProhibited true true = false ∧
    dumaArticle94InternetAccessReadOnlyAssessment
      (some true) (some true) (some true) = .satisfied ∧
    dumaArticle94InternetAccessReadOnlyAssessment
      (some true) (some false) (some true) = .violated := by
  decide

/-! Article 95 — voter lists and ballots remain for one year; first protocol
copies and financial reports remain for five years. Litigation or a criminal
case suspends the ordinary destruction deadline until the relevant legal
proceeding is finally resolved. -/

inductive DumaArticle95DocumentClass where
  | ballotsVoterListsAndSignatureSheets
  | firstProtocolCopiesAndFinancialReports
  deriving BEq, DecidableEq, Repr

def dumaArticle95RetentionMinimumYears
    (documentClass : DumaArticle95DocumentClass) : Nat :=
  match documentClass with
  | .ballotsVoterListsAndSignatureSheets =>
      dumaArticle95BallotAndVoterListRetentionMinimumYears
  | .firstProtocolCopiesAndFinancialReports =>
      dumaArticle95ElectionProtocolAndFinancialReportRetentionMinimumYears

def dumaArticle95DocumentMayBeDestroyed
    (documentClass : DumaArticle95DocumentClass)
    (yearsSinceOfficialPublication : Nat)
    (courtProceedingsPending : Bool)
    (relatedCriminalCasePending : Bool) : Bool :=
  !courtProceedingsPending && !relatedCriminalCasePending &&
    decide (yearsSinceOfficialPublication ≥
      dumaArticle95RetentionMinimumYears documentClass)

theorem duma_article95_retention_and_litigation_extension :
    dumaArticle95RetentionMinimumYears .ballotsVoterListsAndSignatureSheets = 1 ∧
    dumaArticle95RetentionMinimumYears .firstProtocolCopiesAndFinancialReports = 5 ∧
    dumaArticle95DocumentMayBeDestroyed
      .ballotsVoterListsAndSignatureSheets 1 false false = true ∧
    dumaArticle95DocumentMayBeDestroyed
      .firstProtocolCopiesAndFinancialReports 4 false false = false ∧
    dumaArticle95DocumentMayBeDestroyed
      .firstProtocolCopiesAndFinancialReports 5 true false = false ∧
    dumaArticle95DocumentMayBeDestroyed
      .firstProtocolCopiesAndFinancialReports 5 false true = false := by
  decide

end RFElectionLaw.DumaVotingResultsSemantics
