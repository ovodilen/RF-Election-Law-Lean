import RFElectionLaw.Article20
import RFElectionLaw.Article19Semantics

namespace RFElectionLaw.Article20Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

inductive CommissionType where
  | central
  | subject
  | district
  | territorial
  | precinct
  | other
  deriving BEq, DecidableEq, Repr

def currentCommissionTypes : List CommissionType :=
  [.central, .subject, .district, .territorial, .precinct]

theorem article20_p1_current_commission_system_is_exact :
    currentCommissionTypes =
      [.central, .subject, .district, .territorial, .precinct] := by
  rfl

def municipalFormationCommissionIsCurrent : Bool := false

theorem article20_p1_does_not_restore_the_former_municipal_commission :
    municipalFormationCommissionIsCurrent = false := by
  rfl

inductive ReferendumKind where
  | federal
  | subject
  | local
  deriving BEq, DecidableEq, Repr

def article20Paragraph2ReferendumRole
    (commission : CommissionType)
    (correspondingReferendum : Option Bool) : Assessment :=
  match commission with
  | .central | .subject | .territorial | .precinct =>
      assessmentOf correspondingReferendum
  | .district | .other => .notApplicable

theorem article20_p2_district_commission_is_not_in_the_enumerated_list :
    article20Paragraph2ReferendumRole .district none = .notApplicable := by
  rfl

theorem article20_p2_unknown_correspondence_is_not_assumed :
    article20Paragraph2ReferendumRole .territorial none = .unresolved := by
  rfl

structure Paragraph3Case where
  commission : CommissionType
  withinStatutoryCompetence : Option Bool
  protectsElectoralRights : Option Bool
  protectsReferendumParticipationRight : Option Bool
  preparesElections : Option Bool
  conductsElections : Option Bool
  preparesReferenda : Option Bool
  conductsReferenda : Option Bool
  deriving Repr

def article20Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  if caseData.commission = .other then
    .notApplicable
  else
    allRequired
      [ caseData.withinStatutoryCompetence
      , caseData.protectsElectoralRights
      , caseData.protectsReferendumParticipationRight
      , caseData.preparesElections
      , caseData.conductsElections
      , caseData.preparesReferenda
      , caseData.conductsReferenda
      ]

/-! Each separately numbered provision is connected to its typed model. -/

/-! Paragraph 4: complaints during an election/referendum campaign; inquiry
and investigation; written reply within five days but no later than the day
before voting; immediate handling for voting day and the following day;
ten-day final decision where additional verification is needed; immediate
notice and opportunity to explain for the named campaign participants. -/

inductive CommissionReceiptTime where
  | beforeVoting (daysUntilVoting : Nat)
  | votingDay
  | dayAfterVoting
  | ordinaryPeriod
  deriving BEq, DecidableEq, Repr

def complaintReplyDeadlineMet
    (receiptTime : CommissionReceiptTime) (daysElapsed : Nat) : Bool :=
  match receiptTime with
  | .beforeVoting daysUntilVoting =>
      decide (daysElapsed ≤ 5 ∧ daysElapsed + 1 ≤ daysUntilVoting)
  | .votingDay | .dayAfterVoting => decide (daysElapsed = 0)
  | .ordinaryPeriod => decide (daysElapsed ≤ 5)

structure Paragraph4Case where
  commissionWithinCompetence : Option Bool
  campaignOngoing : Option Bool
  complaintAllegesViolationOfLaw : Option Bool
  receiptTime : CommissionReceiptTime
  investigationPerformed : Option Bool
  writtenReplySent : Option Bool
  daysElapsedBeforeWrittenReply : Nat
  additionalVerificationRequired : Option Bool
  decisionMade : Option Bool
  daysElapsedBeforeDecision : Nat
  complaintAllegesViolationByCandidateAssociationOrInitiativeGroup : Option Bool
  respondentIsCandidateAssociationOrInitiativeGroup : Option Bool
  respondentNotifiedImmediately : Option Bool
  opportunityToExplainProvided : Option Bool
  deriving Repr

def article20Paragraph4ReplyAssessment (caseData : Paragraph4Case) : Assessment :=
  assessmentOf
    (andFact caseData.writtenReplySent
      (some (complaintReplyDeadlineMet caseData.receiptTime
        caseData.daysElapsedBeforeWrittenReply)))

def article20Paragraph4DecisionAssessment (caseData : Paragraph4Case) : Assessment :=
  match caseData.additionalVerificationRequired with
  | some true =>
      allRequired
        [ caseData.decisionMade
        , some (decide (caseData.daysElapsedBeforeDecision ≤ 10))
        ]
  | some false => .notApplicable
  | none => .unresolved

def article20Paragraph4RespondentAssessment (caseData : Paragraph4Case) : Assessment :=
  match caseData.complaintAllegesViolationByCandidateAssociationOrInitiativeGroup with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match caseData.respondentIsCandidateAssociationOrInitiativeGroup with
      | some true =>
          allRequired
            [ caseData.respondentNotifiedImmediately
            , caseData.opportunityToExplainProvided
            ]
      | some false => .violated
      | none => .unresolved

def article20Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  match andFact caseData.commissionWithinCompetence
      (andFact caseData.campaignOngoing caseData.complaintAllegesViolationOfLaw) with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ caseData.investigationPerformed
        , assessmentAsRequiredFact (article20Paragraph4ReplyAssessment caseData)
        , assessmentAsRequiredFact (article20Paragraph4DecisionAssessment caseData)
        , assessmentAsRequiredFact (article20Paragraph4RespondentAssessment caseData)
        ]

theorem article20_p4_five_day_reply_is_not_enough_when_vote_is_tomorrow :
    complaintReplyDeadlineMet (.beforeVoting 1) 1 = false := by
  decide

theorem article20_p4_reply_must_be_before_voting_day :
    complaintReplyDeadlineMet (.beforeVoting 2) 1 = true ∧
    complaintReplyDeadlineMet (.beforeVoting 2) 2 = false := by
  decide

theorem article20_p4_voting_day_and_next_day_are_immediate :
    complaintReplyDeadlineMet .votingDay 0 = true ∧
    complaintReplyDeadlineMet .dayAfterVoting 0 = true ∧
    complaintReplyDeadlineMet .votingDay 1 = false ∧
    complaintReplyDeadlineMet .dayAfterVoting 1 = false := by
  decide

theorem article20_p4_additional_check_decision_limit_is_ten_days :
    (article20Paragraph4DecisionAssessment
      { commissionWithinCompetence := some true
        campaignOngoing := some true
        complaintAllegesViolationOfLaw := some true
        receiptTime := .ordinaryPeriod
        investigationPerformed := some true
        writtenReplySent := some true
        daysElapsedBeforeWrittenReply := 5
        additionalVerificationRequired := some true
        decisionMade := some true
        daysElapsedBeforeDecision := 10
        complaintAllegesViolationByCandidateAssociationOrInitiativeGroup := some false
        respondentIsCandidateAssociationOrInitiativeGroup := some false
        respondentNotifiedImmediately := none
        opportunityToExplainProvided := none }) = .satisfied ∧
    (article20Paragraph4DecisionAssessment
      { commissionWithinCompetence := some true
        campaignOngoing := some true
        complaintAllegesViolationOfLaw := some true
        receiptTime := .ordinaryPeriod
        investigationPerformed := some true
        writtenReplySent := some true
        daysElapsedBeforeWrittenReply := 5
        additionalVerificationRequired := some true
        decisionMade := some true
        daysElapsedBeforeDecision := 11
        complaintAllegesViolationByCandidateAssociationOrInitiativeGroup := some false
        respondentIsCandidateAssociationOrInitiativeGroup := some false
        respondentNotifiedImmediately := none
        opportunityToExplainProvided := none }) = .violated := by
  decide

theorem article20_p4_candidate_complaint_requires_notice_and_explanation_opportunity :
    article20Paragraph4RespondentAssessment
      { commissionWithinCompetence := some true
        campaignOngoing := some true
        complaintAllegesViolationOfLaw := some true
        receiptTime := .ordinaryPeriod
        investigationPerformed := some true
        writtenReplySent := some true
        daysElapsedBeforeWrittenReply := 1
        additionalVerificationRequired := some false
        decisionMade := none
        daysElapsedBeforeDecision := 0
        complaintAllegesViolationByCandidateAssociationOrInitiativeGroup := some true
        respondentIsCandidateAssociationOrInitiativeGroup := some true
        respondentNotifiedImmediately := some true
        opportunityToExplainProvided := some false } = .violated := by
  rfl

/-! Paragraph 5: commissions have a power to submit representations to law
enforcement and executive bodies. Those bodies then have duties to act and
report back within the statutory time limits. -/

inductive RepresentationRecipient where
  | lawEnforcement
  | executiveAuthority
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph5CommissionCase where
  commissionWithinCompetence : Option Bool
  representationConcernsInspectionOrSuppressionOfViolation : Option Bool
  recipient : RepresentationRecipient
  representationSubmitted : Option Bool
  deriving Repr

def article20Paragraph5CommissionPower (caseData : Paragraph5CommissionCase) : Assessment :=
  match caseData.representationSubmitted with
  | none => .unresolved
  | some false => .notApplicable
  | some true =>
      if caseData.recipient = .other then
        .violated
      else
        allRequired
          [ caseData.commissionWithinCompetence
          , caseData.representationConcernsInspectionOrSuppressionOfViolation
          ]

theorem article20_p5_no_submission_is_not_a_breach :
    article20Paragraph5CommissionPower
      { commissionWithinCompetence := some true
        representationConcernsInspectionOrSuppressionOfViolation := some true
        recipient := .lawEnforcement
        representationSubmitted := some false } = .notApplicable := by
  rfl

theorem article20_p5_unknown_submission_to_unauthorized_recipient_is_unresolved :
    article20Paragraph5CommissionPower
      { commissionWithinCompetence := some false
        representationConcernsInspectionOrSuppressionOfViolation := some false
        recipient := .other
        representationSubmitted := none } = .unresolved := by
  rfl

theorem article20_p5_submission_to_unauthorized_recipient_is_violated :
    article20Paragraph5CommissionPower
      { commissionWithinCompetence := some true
        representationConcernsInspectionOrSuppressionOfViolation := some true
        recipient := .other
        representationSubmitted := some true } = .violated := by
  rfl

theorem article20_p5_submission_outside_commission_competence_is_violated :
    article20Paragraph5CommissionPower
      { commissionWithinCompetence := some false
        representationConcernsInspectionOrSuppressionOfViolation := some true
        recipient := .lawEnforcement
        representationSubmitted := some true } = .violated := by
  rfl

theorem article20_p5_authorized_representation_is_compliant :
    article20Paragraph5CommissionPower
      { commissionWithinCompetence := some true
        representationConcernsInspectionOrSuppressionOfViolation := some true
        recipient := .executiveAuthority
        representationSubmitted := some true } = .satisfied := by
  rfl

def article20Paragraph5CommissionMaySubmit
    (caseData : Paragraph5CommissionCase) : Assessment :=
  if caseData.recipient = .other then
    .notApplicable
  else
    allRequired
      [ caseData.commissionWithinCompetence
      , caseData.representationConcernsInspectionOrSuppressionOfViolation
      ]

structure Paragraph5AgencyCase where
  representationReceived : Option Bool
  recipientIsLawEnforcementOrExecutiveBody : Option Bool
  receiptTime : CommissionReceiptTime
  additionalVerificationRequired : Option Bool
  measuresTaken : Option Bool
  daysElapsedBeforeMeasures : Nat
  commissionInformedImmediatelyOfResults : Option Bool
  deriving Repr

def article20Paragraph5AgencyDeadlineMet (caseData : Paragraph5AgencyCase) : Assessment :=
  match caseData.additionalVerificationRequired with
  | some true =>
      assessmentOf (some (decide (caseData.daysElapsedBeforeMeasures ≤ 10)))
  | some false =>
      assessmentOf (some (complaintReplyDeadlineMet
        caseData.receiptTime caseData.daysElapsedBeforeMeasures))
  | none => .unresolved

def article20Paragraph5AgencyAssessment (caseData : Paragraph5AgencyCase) : Assessment :=
  match andFact caseData.representationReceived
      caseData.recipientIsLawEnforcementOrExecutiveBody with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ caseData.measuresTaken
        , assessmentAsRequiredFact (article20Paragraph5AgencyDeadlineMet caseData)
        , caseData.commissionInformedImmediatelyOfResults
        ]

theorem article20_p5_commission_power_is_not_a_duty :
    article20Paragraph5CommissionMaySubmit
      { commissionWithinCompetence := some true
        representationConcernsInspectionOrSuppressionOfViolation := some true
        recipient := .lawEnforcement
        representationSubmitted := none } = .satisfied := by
  rfl

theorem article20_p5_agency_must_act_immediately_on_voting_day :
    article20Paragraph5AgencyDeadlineMet
      { representationReceived := some true
        recipientIsLawEnforcementOrExecutiveBody := some true
        receiptTime := .votingDay
        additionalVerificationRequired := some false
        measuresTaken := some true
        daysElapsedBeforeMeasures := 1
        commissionInformedImmediatelyOfResults := some true } = .violated := by
  rfl

theorem article20_p5_agency_additional_check_has_ten_day_limit :
    article20Paragraph5AgencyDeadlineMet
      { representationReceived := some true
        recipientIsLawEnforcementOrExecutiveBody := some true
        receiptTime := .votingDay
        additionalVerificationRequired := some true
        measuresTaken := some true
        daysElapsedBeforeMeasures := 10
        commissionInformedImmediatelyOfResults := some true } = .satisfied := by
  rfl

/-! Paragraph 5.1: a commission may warn the candidate, electoral association
or referendum initiative group for a violation of this Federal Law. A warning
that is issued must be communicated to voters/participants through mass media
or another method. -/

inductive WarningRecipient where
  | candidate
  | electoralAssociation
  | referendumInitiativeGroup
  | other
  deriving BEq, DecidableEq, Repr

inductive WarningDisclosureMethod where
  | massMedia
  | otherMethod
  | undisclosed
  deriving BEq, DecidableEq, Repr

structure Paragraph5_1Case where
  commissionWithinCompetence : Option Bool
  actualViolationOfThisFederalLaw : Option Bool
  recipient : WarningRecipient
  commissionElectsToIssueWarning : Bool
  warningIssued : Option Bool
  disclosureMethod : WarningDisclosureMethod
  votersOrParticipantsInformed : Option Bool
  deriving Repr

def article20Paragraph5_1Permission (caseData : Paragraph5_1Case) : Assessment :=
  if caseData.recipient = .other then
    .violated
  else
    allRequired
      [ caseData.commissionWithinCompetence
      , caseData.actualViolationOfThisFederalLaw
      ]

def article20Paragraph5_1Assessment (caseData : Paragraph5_1Case) : Assessment :=
  if !caseData.commissionElectsToIssueWarning then
    .notApplicable
  else
    match article20Paragraph5_1Permission caseData with
    | .satisfied =>
        allRequired
          [ caseData.warningIssued
          , match caseData.disclosureMethod with
            | .massMedia | .otherMethod => caseData.votersOrParticipantsInformed
            | .undisclosed => some false
          ]
    | other => other

theorem article20_p51_warning_is_discretionary :
    article20Paragraph5_1Assessment
      { commissionWithinCompetence := some true
        actualViolationOfThisFederalLaw := some true
        recipient := .candidate
        commissionElectsToIssueWarning := false
        warningIssued := none
        disclosureMethod := .undisclosed
        votersOrParticipantsInformed := none } = .notApplicable := by
  rfl

theorem article20_p51_issued_warning_must_be_disclosed :
    article20Paragraph5_1Assessment
      { commissionWithinCompetence := some true
        actualViolationOfThisFederalLaw := some true
        recipient := .candidate
        commissionElectsToIssueWarning := true
        warningIssued := some true
        disclosureMethod := .undisclosed
        votersOrParticipantsInformed := some false } = .violated := by
  rfl

/-! Paragraph 6: required information covers election/referendum action
deadlines and procedures, campaign progress, candidates and nominating
associations, and candidate lists. -/

structure Paragraph6Case where
  commissionWithinCompetence : Option Bool
  informationConcernsElectionOrReferendum : Option Bool
  informsActionDeadlinesAndProcedure : Option Bool
  informsCampaignProgress : Option Bool
  candidateNominationExists : Option Bool
  informsCandidates : Option Bool
  informsNominatingAssociations : Option Bool
  informsCandidateLists : Option Bool
  deriving Repr

def article20Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  let nominationInformation :=
    match caseData.candidateNominationExists with
    | some true =>
        allRequired
          [ caseData.informsCandidates
          , caseData.informsNominatingAssociations
          , caseData.informsCandidateLists
          ]
    | some false => .satisfied
    | none => .unresolved
  allRequired
    [ caseData.commissionWithinCompetence
    , caseData.informationConcernsElectionOrReferendum
    , caseData.informsActionDeadlinesAndProcedure
    , caseData.informsCampaignProgress
    , assessmentAsRequiredFact nominationInformation
    ]


/-! Paragraph 7: competence and procedure for the CEC and other commissions
in federal elections and the federal referendum are set by federal laws. -/

inductive FederalProcess where
  | federalElection
  | federalReferendum
  deriving BEq, DecidableEq, Repr

structure Paragraph7Case where
  commission : CommissionType
  process : FederalProcess
  competenceSetBy67FZ : Option Bool
  otherFederalLawApplies : Bool
  competenceSetByOtherFederalLaw : Option Bool
  deriving Repr

def article20Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  if caseData.commission = .other then
    .notApplicable
  else
    allRequired
      [ caseData.competenceSetBy67FZ
      , if caseData.otherFederalLawApplies
        then caseData.competenceSetByOtherFederalLaw else some true
      ]

/-! Paragraph 8: competence of subject, district, territorial and precinct
commissions in regional/local elections and referenda is established by
67-FZ together with the applicable regional and municipal instruments. -/

inductive RegionalLocalProcess where
  | subjectElection
  | localElection
  | subjectReferendum
  | localReferendum
  deriving BEq, DecidableEq, Repr

structure Paragraph8Case where
  commission : CommissionType
  process : RegionalLocalProcess
  competenceSetBy67FZ : Option Bool
  subjectConstitutionOrCharterRequired : Bool
  subjectConstitutionOrCharterFollowed : Option Bool
  subjectLawRequired : Bool
  subjectLawFollowed : Option Bool
  municipalCharterRequired : Bool
  municipalCharterFollowed : Option Bool
  deriving Repr

def article20Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  if caseData.commission == .central || caseData.commission == .other then
    .notApplicable
  else
    allRequired
      [ caseData.competenceSetBy67FZ
      , if caseData.subjectConstitutionOrCharterRequired
        then caseData.subjectConstitutionOrCharterFollowed else some true
      , if caseData.subjectLawRequired
        then caseData.subjectLawFollowed else some true
      , if caseData.municipalCharterRequired
        then caseData.municipalCharterFollowed else some true
      ]

/-! Paragraph 9 is repealed by Federal Law No. 130-FZ of 2 May 2026.
The amendment's transition note applies to elections and referenda appointed
after 2 May 2026. A prior appointment requires the previous edition to be
resolved rather than pretending the repealed text still governs. -/

inductive Article20Event where
  | election
  | referendum
  deriving BEq, DecidableEq, Repr

inductive TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | noteDoesNotSpecifyReferendum
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def dateAfterMay2_2026 (date : CivilDate) : Bool :=
  decide (2026 < date.year ∨
    (date.year = 2026 ∧
      (5 < date.month ∨ (date.month = 5 ∧ 2 < date.day))))

def article20Amendment184Transition
    (event : Article20Event) (appointmentDate : CivilDate) : TransitionResult :=
  match event with
  | .referendum => .noteDoesNotSpecifyReferendum
  | .election =>
      if !civilDateValid appointmentDate then
        .invalidAppointmentDate
      else if electionAppointedAfterMay29_2023 appointmentDate then
        .currentWordingApplies
      else
        .earlierWordingMustBeResolved

def article20Amendment130Transition
    (event : Article20Event) (appointmentDate : CivilDate) : TransitionResult :=
  if !civilDateValid appointmentDate then
    .invalidAppointmentDate
  else if dateAfterMay2_2026 appointmentDate then
    .currentWordingApplies
  else
    .earlierWordingMustBeResolved

def article20Paragraph9Status (event : Article20Event) (appointmentDate : CivilDate) : TransitionResult :=
  article20Amendment130Transition event appointmentDate

theorem article20_p9_repeal_cutoff_is_after_may_2_2026 :
    article20Paragraph9Status .election { year := 2026, month := 5, day := 2 } =
      .earlierWordingMustBeResolved ∧
    article20Paragraph9Status .election { year := 2026, month := 5, day := 3 } =
      .currentWordingApplies := by
  decide

theorem article20_p130_transition_applies_to_referenda_after_cutoff :
    article20Amendment130Transition .referendum
      { year := 2026, month := 5, day := 3 } = .currentWordingApplies := by
  decide


theorem article20_p9_repeal_transition_covers_referenda_as_well :
    article20Paragraph9Status .referendum
      { year := 2026, month := 5, day := 3 } = .currentWordingApplies := by
  decide


theorem article20_p184_transition_note_does_not_infer_referendum_rule :
    article20Amendment184Transition .referendum
      { year := 2026, month := 5, day := 3 } =
        .noteDoesNotSpecifyReferendum := by
  rfl

theorem article20_invalid_appointment_date_is_not_accepted :
    article20Amendment130Transition .election
      { year := 2026, month := 2, day := 30 } = .invalidAppointmentDate := by
  decide

/-! Paragraph 10: a decision of a higher commission binds lower commissions
only when the decision is within the higher commission's competence. -/

structure Paragraph10Case where
  issuerIsHigherCommission : Option Bool
  recipientIsLowerCommission : Option Bool
  decisionWithinIssuerCompetence : Option Bool
  decisionIsInForce : Option Bool
  deriving Repr

def article20Paragraph10Assessment (caseData : Paragraph10Case) : Assessment :=
  allRequired
    [ caseData.issuerIsHigherCommission
    , caseData.recipientIsLowerCommission
    , caseData.decisionWithinIssuerCompetence
    , caseData.decisionIsInForce
    ]

theorem article20_p10_outside_competence_does_not_create_binding_duty :
    article20Paragraph10Assessment
      { issuerIsHigherCommission := some true
        recipientIsLowerCommission := some true
        decisionWithinIssuerCompetence := some false
        decisionIsInForce := some true } = .violated := by
  rfl


/-! Paragraph 11: a decision contrary to law or exceeding competence is
subject to cancellation by a higher commission or a court. After cancellation,
the higher commission may decide the merits or return the materials for
reconsideration. If the lower commission does not reconsider, the higher
commission may decide the merits itself. -/

inductive PostCancellationRoute where
  | higherCommissionDecidesMerits
  | remandForReconsideration
  | noDispositionYet
  deriving BEq, DecidableEq, Repr

structure Paragraph11Case where
  decisionContraryToLaw : Option Bool
  decisionExceedsCompetence : Option Bool
  cancelledByHigherCommission : Option Bool
  cancelledByCourt : Option Bool
  route : PostCancellationRoute
  lowerCommissionReconsidered : Option Bool
  higherCommissionDecidedAfterFailureToReconsider : Option Bool
  deriving Repr

def article20Paragraph11CancellationAssessment (caseData : Paragraph11Case) : Assessment :=
  match orFact caseData.decisionContraryToLaw caseData.decisionExceedsCompetence with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      assessmentOf
        (orFact caseData.cancelledByHigherCommission caseData.cancelledByCourt)

def article20Paragraph11RemedyAssessment (caseData : Paragraph11Case) : Assessment :=
  match caseData.route with
  | .higherCommissionDecidesMerits => .satisfied
  | .noDispositionYet => .unresolved
  | .remandForReconsideration =>
      match caseData.lowerCommissionReconsidered with
      | some true => .satisfied
      | some false => assessmentOf caseData.higherCommissionDecidedAfterFailureToReconsider
      | none => .unresolved

def article20Paragraph11Assessment (caseData : Paragraph11Case) : Assessment :=
  match article20Paragraph11CancellationAssessment caseData with
  | .notApplicable => .notApplicable
  | .satisfied => article20Paragraph11RemedyAssessment caseData
  | other => other

theorem article20_p11_illegal_decision_requires_cancellation :
    article20Paragraph11CancellationAssessment
      { decisionContraryToLaw := some true
        decisionExceedsCompetence := some false
        cancelledByHigherCommission := some false
        cancelledByCourt := some false
        route := .noDispositionYet
        lowerCommissionReconsidered := none
        higherCommissionDecidedAfterFailureToReconsider := none } = .violated := by
  rfl

theorem article20_p11_remand_followed_by_lower_commission_inactivity_allows_higher_decision :
    article20Paragraph11RemedyAssessment
      { decisionContraryToLaw := some true
        decisionExceedsCompetence := some false
        cancelledByHigherCommission := some true
        cancelledByCourt := some false
        route := .remandForReconsideration
        lowerCommissionReconsidered := some false
        higherCommissionDecidedAfterFailureToReconsider := some true } = .satisfied := by
  rfl

/-! Paragraph 12: commissions are independent of state and local government
bodies within their statutory competence. This module checks the scope and
the fact of independent decision-making; it does not infer general immunity
from judicial review or statutory hierarchy. -/

structure Paragraph12Case where
  commissionWithinCompetence : Option Bool
  decisionMadeIndependently : Option Bool
  decisionControlledByStateOrLocalExecutive : Option Bool
  deriving Repr

def article20Paragraph12Assessment (caseData : Paragraph12Case) : Assessment :=
  allRequired
    [ caseData.commissionWithinCompetence
    , caseData.decisionMadeIndependently
    , negateFact caseData.decisionControlledByStateOrLocalExecutive
    ]

theorem article20_p12_independence_is_scoped_to_competence :
    article20Paragraph12Assessment
      { commissionWithinCompetence := some true
        decisionMadeIndependently := some true
        decisionControlledByStateOrLocalExecutive := some false } = .satisfied := by
  rfl

theorem article20_p12_external_executive_control_is_incompatible_with_independence :
    article20Paragraph12Assessment
      { commissionWithinCompetence := some true
        decisionMadeIndependently := some false
        decisionControlledByStateOrLocalExecutive := some true } = .violated := by
  rfl

/-! Paragraph 13: acts adopted within competence bind the enumerated public
bodies and participants. Commission decisions and other acts do not require
state registration. -/

inductive Paragraph13Recipient where
  | federalExecutiveBody
  | subjectExecutiveBody
  | stateInstitution
  | localGovernmentBody
  | candidate
  | electoralAssociation
  | publicAssociation
  | organization
  | official
  | voter
  | referendumParticipant
  | other
  deriving BEq, DecidableEq, Repr

def article20Paragraph13RecipientListed (recipient : Paragraph13Recipient) : Bool :=
  match recipient with
  | .other => false
  | _ => true

structure Paragraph13Case where
  actAdoptedByCommission : Option Bool
  actWithinCommissionCompetence : Option Bool
  recipient : Paragraph13Recipient
  recipientIsBoundByAct : Option Bool
  deriving Repr

def article20Paragraph13BindingAssessment (caseData : Paragraph13Case) : Assessment :=
  if !article20Paragraph13RecipientListed caseData.recipient then
    .notApplicable
  else
    allRequired
      [ caseData.actAdoptedByCommission
      , caseData.actWithinCommissionCompetence
      , caseData.recipientIsBoundByAct
      ]

def article20Paragraph13StateRegistrationRequired
    (actAdoptedByCommission actWithinCommissionCompetence : Bool) : Bool :=
  false

theorem article20_p13_in_competence_act_binds_listed_voter :
    article20Paragraph13BindingAssessment
      { actAdoptedByCommission := some true
        actWithinCommissionCompetence := some true
        recipient := .voter
        recipientIsBoundByAct := some true } = .satisfied := by
  rfl

theorem article20_p13_commission_act_does_not_require_state_registration :
    article20Paragraph13StateRegistrationRequired true true = false := by
  rfl

/-! Paragraph 14: funding routes depend on commission type and legal status. -/

inductive FundingCommissionType where
  | centralCommission
  | subjectCommission
  | permanentTerritorialCommissionLegalEntity
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph14Case where
  commission : FundingCommissionType
  federalBudgetAppropriationExists : Option Bool
  subjectBudgetAppropriationExists : Option Bool
  cecDeterminedFederalTransferProcedureAndAmount : Option Bool
  federalTransferWithinFederalAppropriations : Option Bool
  deriving Repr

def article20Paragraph14Assessment (caseData : Paragraph14Case) : Assessment :=
  match caseData.commission with
  | .centralCommission =>
      assessmentOf caseData.federalBudgetAppropriationExists
  | .subjectCommission =>
      allRequired
        [ caseData.subjectBudgetAppropriationExists
        , caseData.federalBudgetAppropriationExists
        , caseData.cecDeterminedFederalTransferProcedureAndAmount
        , caseData.federalTransferWithinFederalAppropriations
        ]
  | .permanentTerritorialCommissionLegalEntity =>
      assessmentOf caseData.subjectBudgetAppropriationExists
  | .other => .notApplicable

theorem article20_p14_subject_commission_needs_both_budget_routes :
    article20Paragraph14Assessment
      { commission := .subjectCommission
        federalBudgetAppropriationExists := some true
        subjectBudgetAppropriationExists := some false
        cecDeterminedFederalTransferProcedureAndAmount := some true
        federalTransferWithinFederalAppropriations := some true } = .violated := by
  rfl



theorem article20_p14_permanent_tik_funding_is_from_subject_budget :
    article20Paragraph14Assessment
      { commission := .permanentTerritorialCommissionLegalEntity
        federalBudgetAppropriationExists := none
        subjectBudgetAppropriationExists := some true
        cecDeterminedFederalTransferProcedureAndAmount := none
        federalTransferWithinFederalAppropriations := none } = .satisfied := by
  rfl

/-! Paragraph 15: the CEC, subject election commissions and territorial
commissions report use of the corresponding budget funds in the procedure
established by Russian legislation. -/

inductive ReportingCommissionType where
  | central
  | subject
  | territorial
  | district
  | precinct
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph15Case where
  commission : ReportingCommissionType
  reportSubmitted : Option Bool
  reportCoversCommissionActivity : Option Bool
  reportCoversElectionAndReferendumExpenditure : Option Bool
  reportFollowsProcedureEstablishedByLaw : Option Bool
  deriving Repr

def article20Paragraph15Assessment (caseData : Paragraph15Case) : Assessment :=
  match caseData.commission with
  | .central | .subject | .territorial =>
      allRequired
        [ caseData.reportSubmitted
        , caseData.reportCoversCommissionActivity
        , caseData.reportCoversElectionAndReferendumExpenditure
        , caseData.reportFollowsProcedureEstablishedByLaw
        ]
  | .district | .precinct | .other => .notApplicable



/-- The paragraph 16 wording changed by Federal Law No. 184-FZ follows the
separate transition note for elections appointed after 29 May 2023. -/
def article20CurrentEdition184Transition
    (event : Article20Event) (appointmentDate : CivilDate) : TransitionResult :=
  article20Amendment184Transition event appointmentDate

theorem article20_p184_transition_is_election_specific :
    article20CurrentEdition184Transition .election
      { year := 2023, month := 5, day := 30 } = .currentWordingApplies ∧
    article20CurrentEdition184Transition .referendum
      { year := 2023, month := 5, day := 30 } =
        .noteDoesNotSpecifyReferendum := by
  decide


/-! Paragraph 16: public authorities, local-government bodies, state and
municipal institutions and their officials must assist commissions. The
listed forms are non-exhaustive. Assistance is free; for territorial,
district and precinct commissions the use of premises and utilities is also
not reimbursed or paid by the commission. -/

inductive AssistanceProvider where
  | stateAuthority
  | localGovernmentBody
  | stateInstitution
  | municipalInstitution
  | officialOfSuchBodyOrInstitution
  | other
  deriving BEq, DecidableEq, Repr

inductive AssistanceKind where
  | premises
  | documentationStorage
  | premisesAndEquipmentProtection
  | transport
  | communications
  | technicalEquipment
  | otherAssistance
  deriving BEq, DecidableEq, Repr

structure Paragraph16Case where
  provider : AssistanceProvider
  commission : CommissionType
  assistanceNeededForCommissionPowers : Option Bool
  kind : AssistanceKind
  assistanceProvided : Option Bool
  providedFreeOfCharge : Option Bool
  commissionPaysForPremisesUseOrUtilities : Option Bool
  documentationStoredUntilLawfulTransferOrDestruction : Option Bool
  deriving Repr

def article20Paragraph16Assessment (caseData : Paragraph16Case) : Assessment :=
  if caseData.provider = .other then
    .notApplicable
  else
    match caseData.assistanceNeededForCommissionPowers with
    | some false => .notApplicable
    | none => .unresolved
    | some true =>
        allRequired
          [ caseData.assistanceProvided
          , caseData.providedFreeOfCharge
          , if caseData.kind == .premises &&
              (caseData.commission == .territorial ||
                caseData.commission == .district ||
                caseData.commission == .precinct)
            then negateFact caseData.commissionPaysForPremisesUseOrUtilities
            else some true
          , if caseData.kind = .documentationStorage
            then caseData.documentationStoredUntilLawfulTransferOrDestruction
            else some true
          ]

theorem article20_p16_premises_and_utilities_are_not_paid_by_tik :
    article20Paragraph16Assessment
      { provider := .stateInstitution
        commission := .territorial
        assistanceNeededForCommissionPowers := some true
        kind := .premises
        assistanceProvided := some true
        providedFreeOfCharge := some true
        commissionPaysForPremisesUseOrUtilities := some true
        documentationStoredUntilLawfulTransferOrDestruction := none } = .violated := by
  rfl

theorem article20_p16_documentation_storage_must_follow_legal_retention :
    article20Paragraph16Assessment
      { provider := .municipalInstitution
        commission := .precinct
        assistanceNeededForCommissionPowers := some true
        kind := .documentationStorage
        assistanceProvided := some true
        providedFreeOfCharge := some true
        commissionPaysForPremisesUseOrUtilities := none
        documentationStoredUntilLawfulTransferOrDestruction := some false } = .violated := by
  rfl

/-! Paragraph 16.1: twice-yearly disability information from the Social
Fund, based on the single social digital platform, as of 1 January and
1 July, supplied during the corresponding month. Separate routing rules
apply to subject-level and municipal data. -/

inductive DisabilityDataTerritory where
  | subject
  | municipality
  deriving BEq, DecidableEq, Repr

inductive DisabilityDataRecipient where
  | centralElectionCommission
  | subjectElectionCommission
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph16_1Case where
  senderIsSocialFund : Option Bool
  sourceIsUnifiedSocialDigitalPlatform : Option Bool
  snapshotDate : CivilDate
  deliveryDate : CivilDate
  includesVotersAndReferendumParticipantsWithDisabilities : Option Bool
  includesWheelchairUsers : Option Bool
  includesGuideDogUsers : Option Bool
  includesBlindAndLowVisionCounts : Option Bool
  includesDeafCounts : Option Bool
  includesMarkedUpperOrLowerLimbImpairmentCounts : Option Bool
  derivesGroupsByDisabilityAndPersistentFunctionDisorder : Option Bool
  deriving Repr

def article20Paragraph16_1ScheduleValid
    (snapshotDate deliveryDate : CivilDate) : Bool :=
  civilDateValid snapshotDate &&
  civilDateValid deliveryDate &&
  decide (snapshotDate.day = 1) &&
  decide (snapshotDate.month = 1 ∨ snapshotDate.month = 7) &&
  decide (deliveryDate.year = snapshotDate.year) &&
  decide (deliveryDate.month = snapshotDate.month)

def article20Paragraph16_1Assessment (caseData : Paragraph16_1Case) : Assessment :=
  allRequired
    [ caseData.senderIsSocialFund
    , caseData.sourceIsUnifiedSocialDigitalPlatform
    , some (article20Paragraph16_1ScheduleValid
        caseData.snapshotDate caseData.deliveryDate)
    , caseData.includesVotersAndReferendumParticipantsWithDisabilities
    , caseData.includesWheelchairUsers
    , caseData.includesGuideDogUsers
    , caseData.includesBlindAndLowVisionCounts
    , caseData.includesDeafCounts
    , caseData.includesMarkedUpperOrLowerLimbImpairmentCounts
    , caseData.derivesGroupsByDisabilityAndPersistentFunctionDisorder
    ]

def article20Paragraph16_1Recipient
    (territory : DisabilityDataTerritory) : DisabilityDataRecipient :=
  match territory with
  | .subject => .centralElectionCommission
  | .municipality => .subjectElectionCommission

def article20Paragraph16_1RouteAssessment
    (territory : DisabilityDataTerritory)
    (recipient : DisabilityDataRecipient) : Assessment :=
  assessmentOf (some (recipient = article20Paragraph16_1Recipient territory))

def article20Paragraph16_1aAssessment
    (recipient : DisabilityDataRecipient) : Assessment :=
  article20Paragraph16_1RouteAssessment .subject recipient

def article20Paragraph16_1bAssessment
    (recipient : DisabilityDataRecipient) : Assessment :=
  article20Paragraph16_1RouteAssessment .municipality recipient

theorem article20_p161_snapshot_dates_are_january_or_july_first :
    article20Paragraph16_1ScheduleValid
      { year := 2026, month := 1, day := 1 }
      { year := 2026, month := 1, day := 31 } = true ∧
    article20Paragraph16_1ScheduleValid
      { year := 2026, month := 7, day := 1 }
      { year := 2026, month := 7, day := 15 } = true ∧
    article20Paragraph16_1ScheduleValid
      { year := 2026, month := 2, day := 1 }
      { year := 2026, month := 2, day := 15 } = false := by
  decide

theorem article20_p161_delivery_must_be_in_the_corresponding_month :
    article20Paragraph16_1ScheduleValid
      { year := 2026, month := 1, day := 1 }
      { year := 2026, month := 2, day := 1 } = false := by
  decide

theorem article20_p161_subject_data_goes_to_central_commission :
    article20Paragraph16_1RouteAssessment .subject .centralElectionCommission =
      .satisfied := by
  rfl

theorem article20_p161_municipal_data_goes_to_subject_commission :
    article20Paragraph16_1RouteAssessment .municipality .subjectElectionCommission =
      .satisfied := by
  rfl


theorem article20_p161a_rejects_non_cec_recipient :
    article20Paragraph16_1aAssessment .subjectElectionCommission = .violated := by
  rfl

theorem article20_p161b_rejects_non_subject_recipient :
    article20Paragraph16_1bAssessment .centralElectionCommission = .violated := by
  rfl


/-! Paragraph 16.2: regional executive bodies responsible for social
protection/support must help commissions and citizens with disabilities,
taking account of persistent functional disorders, on the basis of an
agreement between the relevant bodies. -/

structure Paragraph16_2Case where
  bodyIsRegionalSocialProtectionExecutive : Option Bool
  agreementConcluded : Option Bool
  assistsCommissions : Option Bool
  assistsCitizensWithDisabilities : Option Bool
  assistanceAccountsForPersistentFunctionalDisorders : Option Bool
  deriving Repr





def article20Paragraph16_2Assessment (caseData : Paragraph16_2Case) : Assessment :=
  match caseData.bodyIsRegionalSocialProtectionExecutive with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match caseData.agreementConcluded with
      | some false => .notApplicable
      | none => .unresolved
      | some true =>
          allRequired
            [ caseData.assistsCommissions
            , caseData.assistsCitizensWithDisabilities
            , caseData.assistanceAccountsForPersistentFunctionalDisorders
            ]

/-! Paragraph 17: organizations with aggregate public participation strictly
above 30 percent, measured on the official publication date of the decision
appointing the election/referendum, and their officials must assist commissions. -/

structure Paragraph17Case where
  publicCapitalShareBasisPoints : Nat
  shareMeasuredOnOfficialAppointmentPublicationDate : Option Bool
  appointmentDecisionOfficiallyPublished : Option Bool
  dutyExtendsToOrganizationOfficials : Option Bool
  transportProvided : Option Bool
  communicationsProvided : Option Bool
  technicalEquipmentProvided : Option Bool
  premisesProvided : Option Bool
  deriving Repr

def article20Paragraph17ThresholdMet (shareBasisPoints : Nat) : Bool :=
  decide (3000 < shareBasisPoints)

def article20Paragraph17Assessment (caseData : Paragraph17Case) : Assessment :=
  if !article20Paragraph17ThresholdMet caseData.publicCapitalShareBasisPoints then
    .notApplicable
  else
    allRequired
      [ caseData.shareMeasuredOnOfficialAppointmentPublicationDate
      , caseData.appointmentDecisionOfficiallyPublished
      , caseData.dutyExtendsToOrganizationOfficials
      , caseData.transportProvided
      , caseData.communicationsProvided
      , caseData.technicalEquipmentProvided
      , caseData.premisesProvided
      ]


theorem article20_p17_duty_does_not_depend_on_an_individual_request :
    article20Paragraph17Assessment
      { publicCapitalShareBasisPoints := 3001
        shareMeasuredOnOfficialAppointmentPublicationDate := some true
        appointmentDecisionOfficiallyPublished := some true
        dutyExtendsToOrganizationOfficials := some true
        transportProvided := some true
        communicationsProvided := some true
        technicalEquipmentProvided := some true
        premisesProvided := some true } = .satisfied := by
  rfl


theorem article20_p17_exactly_thirty_percent_does_not_trigger_duty :
    article20Paragraph17ThresholdMet 3000 = false := by
  decide

theorem article20_p17_thirty_point_zero_one_percent_triggers_duty :
    article20Paragraph17ThresholdMet 3001 = true := by
  decide


/-! Paragraph 18: state and municipal broadcasters provide free airtime for
voter/referendum participant information; state and municipal periodicals
provide free space for commission decisions and other information. The
expense route is delegated to Article 50(10). -/

inductive PublicMediaType where
  | stateBroadcaster
  | municipalBroadcaster
  | statePeriodical
  | municipalPeriodical
  | privateMedia
  deriving BEq, DecidableEq, Repr

structure Paragraph18Case where
  mediaType : PublicMediaType
  commissionIsRecipient : Option Bool
  freeAirtimeForInformation : Option Bool
  freePrintSpaceForCommissionActsAndInformation : Option Bool
  followsProcedureInElectionLaws : Option Bool
  expensesHandledUnderArticle50Paragraph10 : Option Bool
  deriving Repr

def article20Paragraph18Assessment (caseData : Paragraph18Case) : Assessment :=
  match caseData.mediaType with
  | .stateBroadcaster | .municipalBroadcaster =>
      allRequired
        [ caseData.commissionIsRecipient
        , caseData.freeAirtimeForInformation
        , caseData.followsProcedureInElectionLaws
        , caseData.expensesHandledUnderArticle50Paragraph10
        ]
  | .statePeriodical | .municipalPeriodical =>
      allRequired
        [ caseData.commissionIsRecipient
        , caseData.freePrintSpaceForCommissionActsAndInformation
        , caseData.followsProcedureInElectionLaws
        , caseData.expensesHandledUnderArticle50Paragraph10
        ]
  | .privateMedia => .notApplicable

theorem article20_p18_private_media_is_not_in_the_enumerated_category :
    article20Paragraph18Assessment
      { mediaType := .privateMedia
        commissionIsRecipient := some true
        freeAirtimeForInformation := none
        freePrintSpaceForCommissionActsAndInformation := none
        followsProcedureInElectionLaws := some true
        expensesHandledUnderArticle50Paragraph10 := none } = .notApplicable := by
  rfl

/-! Paragraph 19: public bodies, public associations, organizations of every
ownership form, broadcasters, periodical editors and their officials supply
necessary information/materials and respond within five days, subject to
the pre-voting and immediate-response rules. Delivery is free of charge. -/

inductive Paragraph19Addressee where
  | stateBody
  | localGovernmentBody
  | publicAssociation
  | organizationAnyOwnership
  | broadcaster
  | periodicalEditorialOffice
  | officialOfNamedAddressee
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph19Case where
  addressee : Paragraph19Addressee
  requestMadeByCommission : Option Bool
  materialsAreNecessaryForCommissionPowers : Option Bool
  necessaryInformationAndMaterialsProvided : Option Bool
  replySent : Option Bool
  receiptTime : CommissionReceiptTime
  daysElapsedBeforeReply : Nat
  informationProvidedFreeOfCharge : Option Bool
  deriving Repr

/-- The duty to provide information and materials necessary for commission
powers is a separate limb of paragraph 19; it does not depend on a request
having already been made. -/
def article20Paragraph19MaterialsAssessment (caseData : Paragraph19Case) : Assessment :=
  if caseData.addressee = .other then
    .notApplicable
  else
    match caseData.materialsAreNecessaryForCommissionPowers with
    | some false => .notApplicable
    | none => .unresolved
    | some true =>
        allRequired
          [ caseData.necessaryInformationAndMaterialsProvided
          , caseData.informationProvidedFreeOfCharge
          ]

/-- The five-day / pre-voting / immediate-response clock applies only to
answers to an actual commission request. -/
def article20Paragraph19ReplyAssessment (caseData : Paragraph19Case) : Assessment :=
  if caseData.addressee = .other then
    .notApplicable
  else
    match andFact caseData.requestMadeByCommission
        caseData.materialsAreNecessaryForCommissionPowers with
    | some false => .notApplicable
    | none => .unresolved
    | some true =>
        allRequired
          [ caseData.replySent
          , some (complaintReplyDeadlineMet caseData.receiptTime caseData.daysElapsedBeforeReply)
          ]

/-- Both independent duties are evaluated; an inapplicable reply deadline
does not erase a separately established duty to supply necessary materials. -/
def article20Paragraph19Assessment (caseData : Paragraph19Case) : Assessment :=
  if caseData.addressee = .other then
    .notApplicable
  else
    allRequired
      [ assessmentAsRequiredFact (article20Paragraph19MaterialsAssessment caseData)
      , assessmentAsRequiredFact (article20Paragraph19ReplyAssessment caseData)
      ]

theorem article20_p19_reply_deadline_has_pre_voting_cutoff :
    complaintReplyDeadlineMet (.beforeVoting 3) 2 = true ∧
    complaintReplyDeadlineMet (.beforeVoting 3) 3 = false := by
  decide

theorem article20_p19_information_is_free :
    article20Paragraph19Assessment
      { addressee := .organizationAnyOwnership
        requestMadeByCommission := some true
        materialsAreNecessaryForCommissionPowers := some true
        necessaryInformationAndMaterialsProvided := some true
        replySent := some true
        receiptTime := .ordinaryPeriod
        daysElapsedBeforeReply := 5
        informationProvidedFreeOfCharge := some false } = .violated := by
  rfl

/-! Paragraph 20: use of the federal Unified Portal is permissive, not a
condition that every commission or voter must use the portal. -/

structure Paragraph20Case where
  portalUsed : Bool
  portalIsUnifiedFederalStateServicesPortal : Option Bool
  useSupportsElectoralOrReferendumRightsOrCommissionPowers : Option Bool
  deriving Repr

def article20Paragraph20Assessment (caseData : Paragraph20Case) : Assessment :=
  if !caseData.portalUsed then
    .notApplicable
  else
    allRequired
      [ caseData.portalIsUnifiedFederalStateServicesPortal
      , caseData.useSupportsElectoralOrReferendumRightsOrCommissionPowers
      ]

theorem article20_p20_not_using_portal_is_not_a_breach :
    article20Paragraph20Assessment
      { portalUsed := false
        portalIsUnifiedFederalStateServicesPortal := none
        useSupportsElectoralOrReferendumRightsOrCommissionPowers := none } =
      .notApplicable := by
  rfl

/-! Paragraph 20.1: after the 2 May 2026 transition date, the ESIA operator
provides specified identity fields to the CEC for matching with and updating
GAS Vybory. The agreement between operator and CEC sets the procedure and
composition of the data. -/

inductive ESIADataField where
  | surname
  | firstName
  | patronymic
  | dateOfBirth
  | placeOfResidence
  | identityDocumentSeries
  | identityDocumentNumber
  | identityDocumentIssueDate
  | snils
  deriving BEq, DecidableEq, Repr

def article20Paragraph20_1RequiredFields (hasPatronymic : Bool) : List ESIADataField :=
  [ .surname, .firstName ] ++
  (if hasPatronymic then [.patronymic] else []) ++
  [ .dateOfBirth, .placeOfResidence, .identityDocumentSeries, .identityDocumentNumber,
    .identityDocumentIssueDate, .snils ]

def article20Paragraph20_1FieldsComplete
    (hasPatronymic : Bool) (providedFields : List ESIADataField) : Bool :=
  (article20Paragraph20_1RequiredFields hasPatronymic).all
    (fun field => providedFields.contains field)

structure Paragraph20_1Case where
  event : Article20Event
  appointmentDate : CivilDate
  esiaOperatorProvidesData : Option Bool
  recipientIsCentralElectionCommission : Option Bool
  agreementBetweenOperatorAndCecExists : Option Bool
  agreementSetsProcedureAndComposition : Option Bool
  identityDocumentOrReplacementAvailable : Option Bool
  dataUsedToCompareWithGasVyboryAndUpdateIt : Option Bool
  personHasPatronymic : Bool
  fieldsProvided : List ESIADataField
  deriving Repr

def article20Paragraph20_1Assessment (caseData : Paragraph20_1Case) : Assessment :=
  match article20Amendment130Transition caseData.event caseData.appointmentDate with
  | .currentWordingApplies =>
      allRequired
        [ caseData.esiaOperatorProvidesData
        , caseData.recipientIsCentralElectionCommission
        , caseData.agreementBetweenOperatorAndCecExists
        , caseData.agreementSetsProcedureAndComposition
        , caseData.identityDocumentOrReplacementAvailable
        , caseData.dataUsedToCompareWithGasVyboryAndUpdateIt
        , some (article20Paragraph20_1FieldsComplete
            caseData.personHasPatronymic caseData.fieldsProvided)
        ]
  | .earlierWordingMustBeResolved => .notApplicable
  | .noteDoesNotSpecifyReferendum => .unresolved
  | .invalidAppointmentDate => .unresolved

theorem article20_p201_requires_all_named_identity_fields :
    article20Paragraph20_1FieldsComplete true
      [.surname, .firstName, .patronymic, .dateOfBirth, .placeOfResidence,
       .identityDocumentSeries, .identityDocumentNumber, .identityDocumentIssueDate, .snils] = true ∧
    article20Paragraph20_1FieldsComplete true
      [.surname, .firstName, .dateOfBirth, .placeOfResidence,
       .identityDocumentSeries, .identityDocumentNumber, .identityDocumentIssueDate, .snils] = false := by
  decide

theorem article20_p201_optional_patronymic_is_not_required_when_absent :
    article20Paragraph20_1FieldsComplete false
      [.surname, .firstName, .dateOfBirth, .placeOfResidence,
       .identityDocumentSeries, .identityDocumentNumber, .identityDocumentIssueDate, .snils] = true := by
  decide

theorem article20_p201_not_applied_to_pre_transition_appointment :
    article20Paragraph20_1Assessment
      { event := .referendum
        appointmentDate := { year := 2026, month := 5, day := 2 }
        esiaOperatorProvidesData := some true
        recipientIsCentralElectionCommission := some true
        agreementBetweenOperatorAndCecExists := some true
        agreementSetsProcedureAndComposition := some true
        identityDocumentOrReplacementAvailable := some true
        dataUsedToCompareWithGasVyboryAndUpdateIt := some true
        personHasPatronymic := false
        fieldsProvided := article20Paragraph20_1RequiredFields false } =
      .notApplicable := by
  decide

theorem article20_p201_applies_after_transition_to_elections_and_referenda :
    article20Amendment130Transition .election
      { year := 2026, month := 5, day := 3 } = .currentWordingApplies ∧
    article20Amendment130Transition .referendum
      { year := 2026, month := 5, day := 3 } = .currentWordingApplies := by
  decide

/-! Paragraph 21: data in the unified federal population register under
Federal Law No. 168-FZ is provided to commissions for use in exercising
powers under election and referendum legislation. The separate law governs
the register; this paragraph is not a source for inventing new data fields. -/

structure Paragraph21Case where
  dataComesFromUnifiedFederalPopulationRegister : Option Bool
  registerOperatesUnderFederalLaw168 : Option Bool
  dataProvidedToElectionOrReferendumCommission : Option Bool
  useLimitedToCommissionPowersUnderElectionAndReferendumLaw : Option Bool
  deriving Repr

def article20Paragraph21Assessment (caseData : Paragraph21Case) : Assessment :=
  allRequired
    [ caseData.dataComesFromUnifiedFederalPopulationRegister
    , caseData.registerOperatesUnderFederalLaw168
    , caseData.dataProvidedToElectionOrReferendumCommission
    , caseData.useLimitedToCommissionPowersUnderElectionAndReferendumLaw
    ]


/-! Paragraph 1 executable inventory. The current commission system is a
closed list; the former municipal-formation commission category is retained
only as historical information, not as a current commission type. -/

def article20Paragraph1Assessment (actualCommissionTypes : List CommissionType) : Assessment :=
  assessmentOf (some (actualCommissionTypes == currentCommissionTypes))

/-! Stable semantic addresses for all 27 structural entries in Article 20. -/

inductive Article20Provision where
  | p1 | p2 | p3 | p4 | p5 | p51 | p6 | p7 | p8 | p9
  | p10 | p11 | p12 | p13 | p14 | p15 | p16 | p161 | p161a | p161b
  | p162 | p17 | p18 | p19 | p20 | p201 | p21
  deriving BEq, DecidableEq, Repr

def provisionId : Article20Provision → String
  | .p1 => "article-20/paragraph-1"
  | .p2 => "article-20/paragraph-2"
  | .p3 => "article-20/paragraph-3"
  | .p4 => "article-20/paragraph-4"
  | .p5 => "article-20/paragraph-5"
  | .p51 => "article-20/paragraph-5.1"
  | .p6 => "article-20/paragraph-6"
  | .p7 => "article-20/paragraph-7"
  | .p8 => "article-20/paragraph-8"
  | .p9 => "article-20/paragraph-9"
  | .p10 => "article-20/paragraph-10"
  | .p11 => "article-20/paragraph-11"
  | .p12 => "article-20/paragraph-12"
  | .p13 => "article-20/paragraph-13"
  | .p14 => "article-20/paragraph-14"
  | .p15 => "article-20/paragraph-15"
  | .p16 => "article-20/paragraph-16"
  | .p161 => "article-20/paragraph-16.1"
  | .p161a => "article-20/paragraph-16.1.a"
  | .p161b => "article-20/paragraph-16.1.b"
  | .p162 => "article-20/paragraph-16.2"
  | .p17 => "article-20/paragraph-17"
  | .p18 => "article-20/paragraph-18"
  | .p19 => "article-20/paragraph-19"
  | .p20 => "article-20/paragraph-20"
  | .p201 => "article-20/paragraph-20.1"
  | .p21 => "article-20/paragraph-21"

def semanticProvisionInventory : List Article20Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p51, .p6, .p7, .p8, .p9, .p10, .p11,
   .p12, .p13, .p14, .p15, .p16, .p161, .p161a, .p161b, .p162, .p17,
   .p18, .p19, .p20, .p201, .p21]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article20_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = article20Coverage.expectedProvisionIds := by
  decide

theorem article20_structural_inventory_is_valid :
    article20Coverage.valid = true := by
  decide

inductive PrescriptionForce where
  | status
  | duty
  | prohibition
  | permission
  | power
  | procedure
  | delegation
  | effect
  | remedy
  | independence
  | funding
  | reporting
  | dataTransfer
  | historicalRepeal
  deriving BEq, DecidableEq, Repr

def provisionForce : Article20Provision → PrescriptionForce
  | .p1 => .status
  | .p2 => .status
  | .p3 => .duty
  | .p4 => .duty
  | .p5 => .power
  | .p51 => .power
  | .p6 => .duty
  | .p7 => .delegation
  | .p8 => .delegation
  | .p9 => .historicalRepeal
  | .p10 => .effect
  | .p11 => .remedy
  | .p12 => .independence
  | .p13 => .effect
  | .p14 => .funding
  | .p15 => .reporting
  | .p16 => .duty
  | .p161 => .dataTransfer
  | .p161a => .dataTransfer
  | .p161b => .dataTransfer
  | .p162 => .duty
  | .p17 => .duty
  | .p18 => .duty
  | .p19 => .duty
  | .p20 => .permission
  | .p201 => .dataTransfer
  | .p21 => .dataTransfer

def provisionQuoteAnchor : Article20Provision → String
  | .p1 => "В Российской Федерации действуют следующие избирательные комиссии"
  | .p2 => "действуют в качестве комиссий референдума"
  | .p3 => "обеспечивают реализацию и защиту избирательных прав"
  | .p4 => "рассматривать поступившие к ним в период избирательной кампании обращения"
  | .p5 => "обращаться с представлениями о проведении соответствующих проверок"
  | .p51 => "комиссия вправе вынести предупреждение"
  | .p6 => "обеспечивают информирование избирателей, участников референдума"
  | .p7 => "Компетенция, полномочия и порядок деятельности Центральной избирательной комиссии"
  | .p8 => "Компетенция, полномочия и порядок деятельности избирательных комиссий субъектов"
  | .p9 => "Утратил силу"
  | .p10 => "Решения вышестоящей комиссии, принятые в пределах ее компетенции"
  | .p11 => "Решение комиссии, противоречащее закону либо принятое с превышением"
  | .p12 => "Комиссии в пределах своей компетенции независимы"
  | .p13 => "Решения и иные акты комиссий, принятые в пределах их компетенции"
  | .p14 => "Финансовое обеспечение деятельности Центральной избирательной комиссии"
  | .p15 => "представляют отчеты об использовании средств соответствующих бюджетов"
  | .p16 => "обязаны оказывать комиссиям содействие в реализации их полномочий"
  | .p161 => "представляются по состоянию на 1 января и 1 июля каждого года"
  | .p161a => "по субъектам Российской Федерации - в Центральную избирательную комиссию"
  | .p161b => "по муниципальным образованиям - в избирательные комиссии субъектов"
  | .p162 => "обязаны содействовать избирательным комиссиям, комиссиям референдума"
  | .p17 => "превышает 30 процентов на день официального опубликования"
  | .p18 => "обязаны безвозмездно предоставлять комиссиям эфирное время"
  | .p19 => "обязаны предоставлять комиссиям необходимые сведения и материалы"
  | .p20 => "может быть использована федеральная государственная информационная система"
  | .p201 => "предоставляются оператором указанной информационной системы Центральной избирательной комиссии"
  | .p21 => "сведения, содержащиеся в едином федеральном информационном регистре"

theorem every_article20_provision_has_a_legal_force :
    semanticProvisionInventory.all
      (fun provision => (provisionForce provision) != .historicalRepeal ||
        provision == .p9) = true := by
  decide

theorem every_article20_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

theorem article20_p1_exact_commission_inventory_is_enforced :
    article20Paragraph1Assessment currentCommissionTypes = .satisfied ∧
    article20Paragraph1Assessment
      [.central, .subject, .district, .territorial, .precinct, .other] =
        .violated := by
  decide


theorem article20_p16_no_assistance_need_is_not_a_breach :
    article20Paragraph16Assessment
      { provider := .stateAuthority
        commission := .subject
        assistanceNeededForCommissionPowers := some false
        kind := .premises
        assistanceProvided := some false
        providedFreeOfCharge := some false
        commissionPaysForPremisesUseOrUtilities := some true
        documentationStoredUntilLawfulTransferOrDestruction := none } =
      .notApplicable := by
  rfl

theorem article20_p162_assistance_duty_depends_on_concluded_agreement :
    article20Paragraph16_2Assessment
      { bodyIsRegionalSocialProtectionExecutive := some true
        agreementConcluded := some false
        assistsCommissions := some false
        assistsCitizensWithDisabilities := some false
        assistanceAccountsForPersistentFunctionalDisorders := some false } =
      .notApplicable := by
  rfl

theorem article20_p19_no_request_means_no_reply_deadline :
    article20Paragraph19ReplyAssessment
      { addressee := .stateBody
        requestMadeByCommission := some false
        materialsAreNecessaryForCommissionPowers := some true
        necessaryInformationAndMaterialsProvided := some false
        replySent := some false
        receiptTime := .ordinaryPeriod
        daysElapsedBeforeReply := 100
        informationProvidedFreeOfCharge := some false } =
      .notApplicable := by
  rfl

theorem article20_p19_no_request_does_not_cancel_material_delivery_duty :
    article20Paragraph19Assessment
      { addressee := .stateBody
        requestMadeByCommission := some false
        materialsAreNecessaryForCommissionPowers := some true
        necessaryInformationAndMaterialsProvided := some false
        replySent := some false
        receiptTime := .ordinaryPeriod
        daysElapsedBeforeReply := 100
        informationProvidedFreeOfCharge := some false } = .violated := by
  rfl

theorem article20_p19_no_request_needs_no_reply_when_materials_are_provided :
    article20Paragraph19Assessment
      { addressee := .organizationAnyOwnership
        requestMadeByCommission := some false
        materialsAreNecessaryForCommissionPowers := some true
        necessaryInformationAndMaterialsProvided := some true
        replySent := some false
        receiptTime := .ordinaryPeriod
        daysElapsedBeforeReply := 100
        informationProvidedFreeOfCharge := some true } = .satisfied := by
  rfl

theorem article20_p51_warning_to_unlisted_recipient_is_outside_power :
    article20Paragraph5_1Assessment
      { commissionWithinCompetence := some true
        actualViolationOfThisFederalLaw := some true
        recipient := .other
        commissionElectsToIssueWarning := true
        warningIssued := some true
        disclosureMethod := .massMedia
        votersOrParticipantsInformed := some true } = .violated := by
  rfl

theorem article20_p201_requires_a_passport_or_replacement_document :
    article20Paragraph20_1Assessment
      { event := .election
        appointmentDate := { year := 2026, month := 5, day := 3 }
        esiaOperatorProvidesData := some true
        recipientIsCentralElectionCommission := some true
        agreementBetweenOperatorAndCecExists := some true
        agreementSetsProcedureAndComposition := some true
        identityDocumentOrReplacementAvailable := some false
        dataUsedToCompareWithGasVyboryAndUpdateIt := some true
        personHasPatronymic := false
        fieldsProvided := article20Paragraph20_1RequiredFields false } = .violated := by
  rfl

end RFElectionLaw.Article20Semantics
