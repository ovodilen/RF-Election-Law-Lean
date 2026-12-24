import RFElectionLaw.Article64
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 64 of Federal Law No. 67-FZ.

The model distinguishes voting hours and advance access, notice deadlines,
early closing at special precincts, empty-box inspection/sealing, personal
voting, ballot issuance/identity, voter-list signatures, marking, secrecy,
spoiled-ballot replacement, assistance, deposit/observer/access duties,
removal and public-order rules, transport prohibition, postal and electronic
voting permissions, out-of-place voting, and the special pre-trial detention
route.

Temporal transitions are explicit:
* Federal Law No. 99-FZ: appointment after 15 May 2024 (paragraph 1);
* Federal Law No. 115-FZ: appointment after 1 January 2026 (paragraph 9);
* Federal Law No. 130-FZ: appointment after 2 May 2026 (paragraph 15).

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/22a78fa701a7800e0ecb87a4097c4de1a1f4e3eb/

The consolidated repository source remains a user-supplied MHTML copy
received over unencrypted HTTP, not an authenticated official archive.
Appointment dates, ballots, lists, notices, voting records and commission
decisions are external evidence. Missing facts remain unresolved. No
coverage stage is advanced.
-/

namespace RFElectionLaw.Article64Semantics

open RFElectionLaw.Article19Semantics

def article64SemanticProvisionIds : List String :=
  [
    "article-64/paragraph-1",
    "article-64/paragraph-2",
    "article-64/paragraph-2.1",
    "article-64/paragraph-3",
    "article-64/paragraph-4",
    "article-64/paragraph-5",
    "article-64/paragraph-6",
    "article-64/paragraph-7",
    "article-64/paragraph-8",
    "article-64/paragraph-9",
    "article-64/paragraph-10",
    "article-64/paragraph-11",
    "article-64/paragraph-11.1",
    "article-64/paragraph-11.2",
    "article-64/paragraph-12",
    "article-64/paragraph-13",
    "article-64/paragraph-14",
    "article-64/paragraph-15",
    "article-64/paragraph-16",
    "article-64/paragraph-17"
  ]

theorem article64_semantic_inventory_matches_structural_coverage :
    article64SemanticProvisionIds = RFElectionLaw.article64Coverage.expectedProvisionIds := by
  decide

theorem article64_structural_coverage_is_valid :
    RFElectionLaw.article64Coverage.valid = true := by
  decide

def article64Version99Applies (appointmentAfter15May2024 : Bool) : Bool :=
  appointmentAfter15May2024

def article64Version115Applies (appointmentAfter1January2026 : Bool) : Bool :=
  appointmentAfter1January2026

def article64Version130Applies (appointmentAfter2May2026 : Bool) : Bool :=
  appointmentAfter2May2026

def article64NoticeDeadlineMet (earlyOrRepeatedVoting : Bool) (daysBeforeVoting : Nat) : Bool :=
  if earlyOrRepeatedVoting then decide (daysBeforeVoting ≥ 5)
  else decide (daysBeforeVoting ≥ 10)

/-! Paragraph 1: voting lasts at least ten hours. A law may allow an earlier
opening by no more than two hours for shift/continuous-operation workers;
outside-Russia precincts follow federal-law timing. Article 30(3) persons
must have access at least one hour before voting starts. -/

structure Article64VotingHoursCase where
  votingDurationHours : Nat
  earlyOpeningForShiftOrContinuousOperationWorkers : Option Bool
  lawAllowsEarlyOpening : Option Bool
  regionalCommissionDecidedEarlyOpening : Option Bool
  earlyOpeningHours : Option Nat
  outsideRussianTerritory : Option Bool
  timingFollowsApplicableFederalLaw : Option Bool
  article30Paragraph3PersonsHaveOneHourAdvanceAccess : Option Bool
  deriving Repr

def article64EarlyOpeningWithinTwoHours (hours : Nat) : Bool :=
  decide (hours ≤ 2)

def article64VotingHoursAssessment (facts : Article64VotingHoursCase) : Assessment :=
  allRequired
    [ some (decide (facts.votingDurationHours ≥ 10))
    , article64ConditionalRequirement facts.earlyOpeningForShiftOrContinuousOperationWorkers
        (andFact facts.lawAllowsEarlyOpening
          (andFact facts.regionalCommissionDecidedEarlyOpening
            (facts.earlyOpeningHours.map article64EarlyOpeningWithinTwoHours)))
    , article64ConditionalRequirement facts.outsideRussianTerritory
        facts.timingFollowsApplicableFederalLaw
    , facts.article30Paragraph3PersonsHaveOneHourAdvanceAccess
    ]
where
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

theorem article64_voting_duration_and_early_opening_limits_are_exact :
    (decide (10 ≥ 10) : Bool) = true ∧
    (decide (9 ≥ 10) : Bool) = false ∧
    article64EarlyOpeningWithinTwoHours 2 = true ∧
    article64EarlyOpeningWithinTwoHours 3 = false ∧
    article64NoticeDeadlineMet false 10 = true ∧
    article64NoticeDeadlineMet false 9 = false ∧
    article64NoticeDeadlineMet true 5 = true ∧
    article64NoticeDeadlineMet true 4 = false := by
  decide

/-! Paragraph 2: voters are notified of day/time/place at least ten days
before ordinary voting, or at least five days before early/repeated voting. -/

def article64VoterNoticeAssessment
    (earlyOrRepeatedVoting : Bool)
    (daysBeforeVoting : Nat)
    (noticeGiven : Option Bool) : Assessment :=
  if article64NoticeDeadlineMet earlyOrRepeatedVoting daysBeforeVoting then
    assessmentOf noticeGiven
  else .violated

/-! Paragraph 2.1: at the listed special precincts the precinct commission
may end voting early only after every voter on that precinct's list has
voted. -/

def article64EarlyClosureAssessment
    (specialPrecinct : Option Bool)
    (commissionDecidedToCloseEarly : Option Bool)
    (everyVoterOnPrecinctListHasVoted : Option Bool) : Assessment :=
  match specialPrecinct, commissionDecidedToCloseEarly with
  | some false, some true => .violated
  | some false, some false => .notApplicable
  | some true, some false => .satisfied
  | some true, some true => assessmentOf everyVoterOnPrecinctListHasVoted
  | _, _ => .unresolved

/-! Paragraph 3: before voting starts, the chair displays empty ballot
boxes (or empty compartments of a count device) to members and observers,
then seals/seals them. Where out-of-place voting applies, the chair also
reports the relevant inclusion/exclusion/application counts. -/

structure Article64BoxOpeningCase where
  votingIsAboutToStart : Option Bool
  emptyBoxesOrCountingDeviceCompartmentsDisplayed : Option Bool
  displayedToCommissionMembersAndArticle30Persons : Option Bool
  boxesSealedOrPlombedAfterInspection : Option Bool
  outOfPlaceVotingApplicationsUsed : Option Bool
  includedExcludedAndApplicationCountsReported : Option Bool
  deriving Repr

def article64BoxOpeningAssessment
    (facts : Article64BoxOpeningCase) : Assessment :=
  match facts.votingIsAboutToStart with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.emptyBoxesOrCountingDeviceCompartmentsDisplayed
        , facts.displayedToCommissionMembersAndArticle30Persons
        , facts.boxesSealedOrPlombedAfterInspection
        , article64ConditionalRequirement facts.outOfPlaceVotingApplicationsUsed
            facts.includedExcludedAndApplicationCountsReported
        ]
  | none => .unresolved
where
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

/-! Paragraph 4: every voter votes personally; proxy voting for another
voter/referendum participant is prohibited. -/

def article64PersonalVotingAssessment
    (personIsVoterOrReferendumParticipant : Option Bool)
    (votesPersonally : Option Bool)
    (votesOnBehalfOfAnotherPerson : Option Bool) : Assessment :=
  match personIsVoterOrReferendumParticipant with
  | some false => .notApplicable
  | some true =>
      allRequired [votesPersonally, negateFact votesOnBehalfOfAnotherPerson]
  | none => .unresolved

/-! Paragraph 5: a ballot is issued only to a person included on the voter
list, after presentation of a passport or replacement identity document. -/

def article64BallotIssuanceAssessment
    (personIncludedInPrecinctList : Option Bool)
    (identityDocumentPresented : Option Bool)
    (ballotIssued : Option Bool) : Assessment :=
  match ballotIssued with
  | some false => .satisfied
  | some true =>
      allRequired [personIncludedInPrecinctList, identityDocumentPresented]
  | none => .unresolved

/-! Paragraph 6: the list records the identity document data; the voter
checks and signs receipt. A signature is made for each ballot; the member
who issued it also signs. Entry by a commission member or GAS "Vybory" is
conditional on the voter's consent/request or a commission decision, and
an electronic list may use an authorised electronic signature. -/

structure Article64VoterListReceiptCase where
  ballotReceived : Option Bool
  identityDataRecorded : Option Bool
  voterVerifiedRecord : Option Bool
  voterSignedReceipt : Option Bool
  separateSignatureForEachBallot : Option Bool
  issuingCommissionMemberSigned : Option Bool
  identityDataEnteredByMemberOrGas : Option Bool
  voterConsentOrRequestForAssistedEntry : Option Bool
  gasEntryAuthorisedByOrganisingCommission : Option Bool
  listIsElectronic : Option Bool
  electronicSignatureProcedureAuthorised : Option Bool
  deriving Repr

def article64VoterListReceiptAssessment
    (facts : Article64VoterListReceiptCase) : Assessment :=
  match facts.ballotReceived with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.identityDataRecorded
        , facts.voterVerifiedRecord
        , facts.voterSignedReceipt
        , facts.separateSignatureForEachBallot
        , facts.issuingCommissionMemberSigned
        , article64ConditionalRequirement facts.identityDataEnteredByMemberOrGas
            (orFact facts.voterConsentOrRequestForAssistedEntry
              facts.gasEntryAuthorisedByOrganisingCommission)
        , article64ConditionalRequirement facts.listIsElectronic
            facts.electronicSignatureProcedureAuthorised
        ]
  | none => .unresolved
where
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

/-! Paragraph 7: a voter marks the square corresponding to the chosen
candidate/list or referendum answer. A local-government "against all"
option appears only where the applicable regional/local law provides it. -/

structure Article64BallotMarkingCase where
  ballotIssued : Option Bool
  markPlacedInRelevantSquare : Option Bool
  markCorrespondsToVoterChoice : Option Bool
  localGovernmentElection : Option Bool
  againstAllOptionUsed : Option Bool
  regionalLawAllowsAgainstAllOption : Option Bool
  deriving Repr

def article64BallotMarkingAssessment
    (facts : Article64BallotMarkingCase) : Assessment :=
  match facts.ballotIssued with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.markPlacedInRelevantSquare
        , facts.markCorrespondsToVoterChoice
        , article64ConditionalRequirement facts.againstAllOptionUsed
            (andFact facts.localGovernmentElection
              facts.regionalLawAllowsAgainstAllOption)
        ]
  | none => .unresolved
where
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

/-! Paragraph 8: ballot completion occurs alone in a booth or other
specially equipped place; only the statutory helper exception is allowed. -/

def article64SecretVotingPlaceAssessment
    (ballotCompleted : Option Bool)
    (speciallyEquippedSecretPlaceUsed : Option Bool)
    (anotherPersonPresent : Option Bool)
    (statutoryHelperExceptionApplies : Option Bool) : Assessment :=
  match ballotCompleted with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ speciallyEquippedSecretPlaceUsed
        , article64ConditionalRequirement anotherPersonPresent
            (article64HelperPresenceAllowed statutoryHelperExceptionApplies)
        ]
  | none => .unresolved
where
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none
  article64HelperPresenceAllowed (helperPresent : Option Bool) : Option Bool :=
    helperPresent

/-! Paragraph 9: the voter may request a replacement for a spoiled ballot.
The issuing member records the replacement in the list; the spoiled ballot
is marked and cancelled immediately. A second replacement requires a
decision of the precinct commission. -/

structure Article64SpoiledBallotReplacementCase where
  spoiledBallot : Option Bool
  voterRequestedReplacement : Option Bool
  replacementIssued : Option Bool
  issuingMemberRecordedReplacementInList : Option Bool
  spoiledBallotMarkedAsSpoiled : Option Bool
  spoiledBallotCancelledImmediately : Option Bool
  secondReplacementRequested : Option Bool
  precinctCommissionApprovedSecondReplacement : Option Bool
  deriving Repr

def article64SpoiledBallotReplacementAssessment
    (facts : Article64SpoiledBallotReplacementCase) : Assessment :=
  match facts.spoiledBallot, facts.replacementIssued with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ facts.voterRequestedReplacement
        , facts.issuingMemberRecordedReplacementInList
        , facts.spoiledBallotMarkedAsSpoiled
        , facts.spoiledBallotCancelledImmediately
        , article64ConditionalRequirement facts.secondReplacementRequested
            facts.precinctCommissionApprovedSecondReplacement
        ]
  | _, _ => .unresolved
where
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

/-! Paragraph 10: a voter unable to sign, fill a ballot or use electronic
voting may be assisted by another voter. The helper cannot be a commission
member, candidate, campaign/financial representative, proxy, or observer.
The voter announces the helper orally and the helper's identity is recorded. -/

structure Article64VoterAssistanceCase where
  assistanceNeededBecauseVoterCannotActIndependently : Option Bool
  helperIsAnotherVoterOrReferendumParticipant : Option Bool
  helperIsCommissionMember : Option Bool
  helperIsCandidate : Option Bool
  helperIsCampaignOrFinancialRepresentative : Option Bool
  helperIsProxyOrObserver : Option Bool
  voterAnnouncedHelperOrally : Option Bool
  helperIdentityRecordedInVoterList : Option Bool
  deriving Repr

def article64VoterAssistanceAssessment
    (facts : Article64VoterAssistanceCase) : Assessment :=
  match facts.assistanceNeededBecauseVoterCannotActIndependently with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.helperIsAnotherVoterOrReferendumParticipant
        , negateFact facts.helperIsCommissionMember
        , negateFact facts.helperIsCandidate
        , negateFact facts.helperIsCampaignOrFinancialRepresentative
        , negateFact facts.helperIsProxyOrObserver
        , facts.voterAnnouncedHelperOrally
        , facts.helperIdentityRecordedInVoterList
        ]
  | none => .unresolved

/-! Paragraph 11: the completed ballot goes into a sealed ballot box or a
vote-counting device. If the organising commission has decided to use
envelopes under Article 63(4), the completed ballot is sealed in an envelope
outside the booth and then deposited into the box. -/

structure Article64BallotDepositCase where
  completedBallot : Option Bool
  depositedIntoSealedBoxOrCountingDevice : Option Bool
  envelopeProcedureDecidedUnderArticle63Paragraph4 : Option Bool
  ballotPlacedInEnvelopeOutsideBooth : Option Bool
  envelopeSealedByVoter : Option Bool
  envelopeDepositedIntoBox : Option Bool
  deriving Repr

def article64BallotDepositAssessment
    (facts : Article64BallotDepositCase) : Assessment :=
  match facts.completedBallot, facts.envelopeProcedureDecidedUnderArticle63Paragraph4 with
  | some false, _ => .notApplicable
  | some true, some false => assessmentOf facts.depositedIntoSealedBoxOrCountingDevice
  | some true, some true =>
      allRequired
        [ facts.ballotPlacedInEnvelopeOutsideBooth
        , facts.envelopeSealedByVoter
        , facts.envelopeDepositedIntoBox
        ]
  | _, _ => .unresolved

/-! Paragraph 11.1: the chair controls order and lawful instructions are
binding. In the chair's absence the deputy acts; if absent, the secretary
or another authorised decisive-vote member performs the chair's powers. -/

structure Article64ChairOrderCase where
  chairPresent : Option Bool
  deputyPresent : Option Bool
  secretaryOrAuthorisedMemberPresent : Option Bool
  orderGivenWithinChairCompetence : Option Bool
  orderObservedByPersonsPresent : Option Bool
  deriving Repr

def article64ChairOrderAssessment
    (facts : Article64ChairOrderCase) : Assessment :=
  match facts.chairPresent, facts.deputyPresent,
        facts.secretaryOrAuthorisedMemberPresent with
  | some true, _, _ =>
      article64ChairInstructionAssessment facts.orderGivenWithinChairCompetence
        facts.orderObservedByPersonsPresent
  | some false, some true, _ =>
      article64ChairInstructionAssessment facts.orderGivenWithinChairCompetence
        facts.orderObservedByPersonsPresent
  | some false, some false, some true =>
      article64ChairInstructionAssessment facts.orderGivenWithinChairCompetence
        facts.orderObservedByPersonsPresent
  | some false, some false, some false => .violated
  | _, _, _ => .unresolved
where
  article64ChairInstructionAssessment (withinCompetence observed : Option Bool) : Assessment :=
    match withinCompetence with
    | some false => .notApplicable
    | some true => assessmentOf observed
    | none => .unresolved

/-! Paragraph 11.2: persons in Article 30(3) may observe voting, counting
and protocol preparation, continuously or for freely chosen intervals.
They must have free access; the precinct commission compiles their list. -/

structure Article64ObservationCase where
  statutoryObserver : Option Bool
  observationDuringVotingOrCountingOrProtocol : Option Bool
  freeAccessProvided : Option Bool
  continuousOrChosenIntervalObservationAllowed : Option Bool
  observerListCompiledFromSubmittedDocuments : Option Bool
  deriving Repr

def article64ObservationAssessment
    (facts : Article64ObservationCase) : Assessment :=
  match facts.statutoryObserver with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.observationDuringVotingOrCountingOrProtocol
        , facts.freeAccessProvided
        , facts.continuousOrChosenIntervalObservationAllowed
        , facts.observerListCompiledFromSubmittedDocuments
        ]
  | none => .unresolved

/-! Paragraph 12: a violating precinct commission member is suspended and
removed; an observer/other person is removed under a court decision. At
polling stations outside Russia the precinct commission makes a written
decision to remove the observer/other person. Law enforcement executes
court orders and protects public order. -/

structure Article64RemovalCase where
  electionLawViolationEstablished : Option Bool
  personIsPrecinctCommissionMember : Option Bool
  personIsObserverOrOtherPerson : Option Bool
  pollingStationOutsideRussianTerritory : Option Bool
  commissionMemberSuspendedAndRemoved : Option Bool
  courtRemovalDecisionExists : Option Bool
  foreignPrecinctWrittenCommissionDecisionExists : Option Bool
  removalExecuted : Option Bool
  lawEnforcementEnsuresPublicOrderWhenRequired : Option Bool
  deriving Repr

def article64RemovalAssessment (facts : Article64RemovalCase) : Assessment :=
  match facts.electionLawViolationEstablished,
        facts.personIsPrecinctCommissionMember,
        facts.personIsObserverOrOtherPerson,
        facts.pollingStationOutsideRussianTerritory with
  | some false, _, _, _ => .notApplicable
  | some true, some true, _, _ =>
      allRequired [facts.commissionMemberSuspendedAndRemoved, facts.removalExecuted]
  | some true, some false, some true, some true =>
      allRequired
        [ facts.foreignPrecinctWrittenCommissionDecisionExists
        , facts.removalExecuted
        , facts.lawEnforcementEnsuresPublicOrderWhenRequired
        ]
  | some true, some false, some true, some false =>
      allRequired
        [ facts.courtRemovalDecisionExists
        , facts.removalExecuted
        , facts.lawEnforcementEnsuresPublicOrderWhenRequired
        ]
  | some true, some false, some false, _ => .notApplicable
  | _, _, _, _ => .unresolved

/-! Paragraph 13: the listed campaign actors and persons/organisations
acting on their request or behalf may not organise voter transport to
participate in voting. -/

def article64VoterTransportProhibitionAssessment
    (actorIsCoveredByParagraph13 : Option Bool)
    (organisesDeliveryOfVotersToVoting : Option Bool)
    (actsOnRequestOrOnBehalfOfCoveredActor : Option Bool) : Assessment :=
  match actorIsCoveredByParagraph13, actsOnRequestOrOnBehalfOfCoveredActor,
        organisesDeliveryOfVotersToVoting with
  | some false, _, _ => .notApplicable
  | _, some false, _ => .notApplicable
  | some true, some true, some true => .violated
  | some true, some true, some false => .satisfied
  | _, _, _ => .unresolved

/-! Paragraph 14: postal voting is optional and available only for the
specified elections/referenda in cases and under procedure set by the CEC. -/

def article64PostalVotingPermissionAssessment
    (electionOrReferendumWithinParagraph14Scope : Option Bool)
    (cecEstablishedPostalVotingProcedure : Option Bool)
    (postalVotingImplementedUnderThatProcedure : Option Bool) : Assessment :=
  match electionOrReferendumWithinParagraph14Scope,
        cecEstablishedPostalVotingProcedure with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true => assessmentOf postalVotingImplementedUnderThatProcedure
  | _, _ => .unresolved

/-! Paragraph 15: electronic voting may be used by a competent decision.
Paper ballot voting must remain available within the voter's active-right
constituency. Procedure and result integration are set by the competent
commission. The Federal Law No. 130-FZ transition is explicit. -/

structure Article64ElectronicVotingCase where
  electronicVotingConducted : Option Bool
  decisionMadeByCentralOrDelegatedRegionalCommission : Option Bool
  paperBallotOptionAvailableWithinRelevantConstituency : Option Bool
  procedureEstablishedByCompetentCommission : Option Bool
  resultsIntegratedUnderEstablishedProcedure : Option Bool
  deriving Repr

def article64ElectronicVotingAssessment
    (facts : Article64ElectronicVotingCase) : Assessment :=
  match facts.electronicVotingConducted with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.decisionMadeByCentralOrDelegatedRegionalCommission
        , facts.paperBallotOptionAvailableWithinRelevantConstituency
        , facts.procedureEstablishedByCompetentCommission
        , facts.resultsIntegratedUnderEstablishedProcedure
        ]
  | none => .unresolved

/-! Paragraph 16: out-of-place voting requires an eligible election,
a personal application within the CEC-set interval ending at 14:00 on the
preceding day, ID verification, allowed portal/MFC routes, application
protection, removal from the home list, at most one destination precinct,
verified restoration to the home list, GAS/commission information flow,
online publication of application counts and the early-voting exclusion.
A regional law may disapply this procedure only if it provides Article
65(2) early voting instead. -/

def article64OutOfPlaceApplicationWindowValid
    (daysBeforeFirstVotingDay hoursBeforePreviousDayCutoff : Nat) : Bool :=
  decide (daysBeforeFirstVotingDay ≤ 45 ∧ hoursBeforePreviousDayCutoff ≤ 14)

structure Article64OutOfPlaceVotingCase where
  electionOrReferendumWithinParagraph16Scope : Option Bool
  regionalLawDisappliesParagraph16 : Option Bool
  regionalLawProvidesArticle65Paragraph2EarlyVoting : Option Bool
  applicationSubmitted : Option Bool
  daysBeforeFirstVotingDay : Option Nat
  hoursBeforePreviousDayCutoff : Option Nat
  applicationSubmittedPersonally : Option Bool
  identityDocumentPresented : Option Bool
  electronicPortalOrMfcUsed : Option Bool
  portalOrMfcAllowedByCecProcedure : Option Bool
  applicationProtectedAgainstForgery : Option Bool
  specialMarkRequiredByProcedure : Option Bool
  requiredSpecialMarkAccountedFor : Option Bool
  removedFromHomePrecinctList : Option Bool
  includedInOnlyOneDestinationPrecinct : Option Bool
  returnedToHomeListAfterVerifiedNoVoteAtDestination : Option Bool
  commissionInformationProcessedAndCommunicated : Option Bool
  gasVyboryUsedWhenRequired : Option Bool
  applicationCountsPublishedOnline : Option Bool
  earlyVotingUnderArticle65Paragraph2NotConducted : Option Bool
  deriving Repr

def article64OutOfPlaceVotingAssessment
    (facts : Article64OutOfPlaceVotingCase) : Assessment :=
  match facts.electionOrReferendumWithinParagraph16Scope,
        facts.regionalLawDisappliesParagraph16 with
  | some false, _ => .notApplicable
  | some true, some true =>
      assessmentOf facts.regionalLawProvidesArticle65Paragraph2EarlyVoting
  | some true, some false =>
      match facts.applicationSubmitted with
      | some false => .satisfied
      | some true =>
          allRequired
            [ facts.daysBeforeFirstVotingDay.map (fun days => decide (days ≤ 45))
            , facts.hoursBeforePreviousDayCutoff.map (fun hours => decide (hours ≤ 14))
            , facts.applicationSubmittedPersonally
            , facts.identityDocumentPresented
            , article64OptionalElectronicSubmissionRequirement
                facts.electronicPortalOrMfcUsed facts.portalOrMfcAllowedByCecProcedure
            , facts.applicationProtectedAgainstForgery
            , article64ConditionalRequirement facts.specialMarkRequiredByProcedure
                facts.requiredSpecialMarkAccountedFor
            , facts.removedFromHomePrecinctList
            , facts.includedInOnlyOneDestinationPrecinct
            , facts.returnedToHomeListAfterVerifiedNoVoteAtDestination
            , facts.commissionInformationProcessedAndCommunicated
            , facts.gasVyboryUsedWhenRequired
            , facts.applicationCountsPublishedOnline
            , facts.earlyVotingUnderArticle65Paragraph2NotConducted
            ]
      | none => .unresolved
  | _, _ => .unresolved
where
  article64OptionalElectronicSubmissionRequirement
      (used allowedByProcedure : Option Bool) : Option Bool :=
    match used with
    | some false => some true
    | some true => allowedByProcedure
    | none => none
  article64ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

theorem article64_out_of_place_window_is_bounded :
    article64OutOfPlaceApplicationWindowValid 45 14 = true ∧
    article64OutOfPlaceApplicationWindowValid 46 14 = false ∧
    article64OutOfPlaceApplicationWindowValid 45 15 = false := by
  decide

/-! Paragraph 17: for the specified federal election dates and a regional
referendum, voters held in pre-trial detention outside their constituency
may vote under the CEC procedure in those regions/elections identified by
a CEC decision. This is a conditional special route, not a general rule for
all detention facilities. -/

def article64PreTrialDetentionVotingAssessment
    (electionDateIsWithinArticle10Paragraph2Or3 : Option Bool)
    (regionalReferendum : Option Bool)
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
            [ cecDecisionIncludesThisRegionAndElection
            , votingFollowsCecProcedure
            ]
      | none => .unresolved
  | none => .unresolved

theorem article64_pretrial_detention_route_requires_eligibility_and_cec_decision :
    article64PreTrialDetentionVotingAssessment
      (some true) (some false) (some true) (some true) (some true) = .satisfied ∧
    article64PreTrialDetentionVotingAssessment
      (some true) (some false) (some true) (some false) (some true) = .violated ∧
    article64PreTrialDetentionVotingAssessment
      (some false) (some false) (some true) (none) (none) = .notApplicable := by
  decide

end RFElectionLaw.Article64Semantics
