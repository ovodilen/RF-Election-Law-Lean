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

inductive ComplaintReceiptTime where
  | beforeVoting (daysUntilVoting : Nat)
  | votingDay
  | dayAfterVoting
  | otherDuringCampaign
  deriving BEq, DecidableEq, Repr

def complaintReplyDeadlineMet
    (receiptTime : ComplaintReceiptTime) (daysElapsed : Nat) : Bool :=
  match receiptTime with
  | .beforeVoting daysUntilVoting =>
      decide (daysElapsed ≤ 5 ∧ daysElapsed + 1 ≤ daysUntilVoting)
  | .votingDay | .dayAfterVoting => decide (daysElapsed = 0)
  | .otherDuringCampaign => decide (daysElapsed ≤ 5)

structure Paragraph4Case where
  commissionWithinCompetence : Option Bool
  campaignOngoing : Option Bool
  complaintAllegesViolationOfLaw : Option Bool
  receiptTime : ComplaintReceiptTime
  investigationPerformed : Option Bool
  writtenReplySent : Option Bool
  daysUntilWrittenReply : Nat
  additionalVerificationRequired : Option Bool
  decisionMade : Option Bool
  daysUntilDecision : Nat
  respondentIsCandidateAssociationOrInitiativeGroup : Option Bool
  respondentNotifiedImmediately : Option Bool
  opportunityToExplainProvided : Option Bool
  deriving Repr

def article20Paragraph4ReplyAssessment (caseData : Paragraph4Case) : Assessment :=
  assessmentOf
    (andFact caseData.writtenReplySent
      (some (complaintReplyDeadlineMet caseData.receiptTime
        caseData.daysUntilWrittenReply)))

def article20Paragraph4DecisionAssessment (caseData : Paragraph4Case) : Assessment :=
  match caseData.additionalVerificationRequired with
  | some true =>
      allRequired
        [ caseData.decisionMade
        , some (decide (caseData.daysUntilDecision ≤ 10))
        ]
  | some false => .notApplicable
  | none => .unresolved

def article20Paragraph4RespondentAssessment (caseData : Paragraph4Case) : Assessment :=
  match caseData.respondentIsCandidateAssociationOrInitiativeGroup with
  | some true =>
      allRequired
        [ caseData.respondentNotifiedImmediately
        , caseData.opportunityToExplainProvided
        ]
  | some false => .notApplicable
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
        receiptTime := .otherDuringCampaign
        investigationPerformed := some true
        writtenReplySent := some true
        daysUntilWrittenReply := 5
        additionalVerificationRequired := some true
        decisionMade := some true
        daysUntilDecision := 10
        respondentIsCandidateAssociationOrInitiativeGroup := some false
        respondentNotifiedImmediately := none
        opportunityToExplainProvided := none }) = .satisfied ∧
    (article20Paragraph4DecisionAssessment
      { commissionWithinCompetence := some true
        campaignOngoing := some true
        complaintAllegesViolationOfLaw := some true
        receiptTime := .otherDuringCampaign
        investigationPerformed := some true
        writtenReplySent := some true
        daysUntilWrittenReply := 5
        additionalVerificationRequired := some true
        decisionMade := some true
        daysUntilDecision := 11
        respondentIsCandidateAssociationOrInitiativeGroup := some false
        respondentNotifiedImmediately := none
        opportunityToExplainProvided := none }) = .violated := by
  decide

theorem article20_p4_candidate_complaint_requires_notice_and_explanation_opportunity :
    article20Paragraph4RespondentAssessment
      { commissionWithinCompetence := some true
        campaignOngoing := some true
        complaintAllegesViolationOfLaw := some true
        receiptTime := .otherDuringCampaign
        investigationPerformed := some true
        writtenReplySent := some true
        daysUntilWrittenReply := 1
        additionalVerificationRequired := some false
        decisionMade := none
        daysUntilDecision := 0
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
  if caseData.recipient = .other then
    .violated
  else
    allRequired
      [ caseData.commissionWithinCompetence
      , caseData.representationConcernsInspectionOrSuppressionOfViolation
      , caseData.representationSubmitted
      ]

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
  receiptTime : ComplaintReceiptTime
  additionalVerificationRequired : Option Bool
  measuresTaken : Option Bool
  daysUntilMeasures : Nat
  commissionInformedImmediatelyOfResults : Option Bool
  deriving Repr

def article20Paragraph5AgencyDeadlineMet (caseData : Paragraph5AgencyCase) : Assessment :=
  match caseData.additionalVerificationRequired with
  | some true =>
      assessmentOf (some (decide (caseData.daysUntilMeasures ≤ 10)))
  | some false =>
      assessmentOf (some (complaintReplyDeadlineMet
        caseData.receiptTime caseData.daysUntilMeasures))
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
        daysUntilMeasures := 1
        commissionInformedImmediatelyOfResults := some true } = .violated := by
  rfl

theorem article20_p5_agency_additional_check_has_ten_day_limit :
    article20Paragraph5AgencyDeadlineMet
      { representationReceived := some true
        recipientIsLawEnforcementOrExecutiveBody := some true
        receiptTime := .votingDay
        additionalVerificationRequired := some true
        measuresTaken := some true
        daysUntilMeasures := 10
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
    .notApplicable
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
  informsCandidates : Option Bool
  informsNominatingAssociations : Option Bool
  informsCandidateLists : Option Bool
  deriving Repr

def article20Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  allRequired
    [ caseData.commissionWithinCompetence
    , caseData.informationConcernsElectionOrReferendum
    , caseData.informsActionDeadlinesAndProcedure
    , caseData.informsCampaignProgress
    , caseData.informsCandidates
    , caseData.informsNominatingAssociations
    , caseData.informsCandidateLists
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
  competenceSetByOtherFederalLaw : Option Bool
  deriving Repr

def article20Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  if caseData.commission = .other then
    .notApplicable
  else
    allRequired
      [ caseData.competenceSetBy67FZ
      , caseData.competenceSetByOtherFederalLaw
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
  if caseData.commission = .central || caseData.commission = .other then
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
  decide (2026 < date.year ||
    (date.year = 2026 &&
      (5 < date.month || (date.month = 5 && 2 < date.day))))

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

def article20Paragraph9Status (appointmentDate : CivilDate) : TransitionResult :=
  article20Amendment130Transition .election appointmentDate

theorem article20_p9_repeal_cutoff_is_after_may_2_2026 :
    article20Paragraph9Status { year := 2026, month := 5, day := 2 } =
      .earlierWordingMustBeResolved ∧
    article20Paragraph9Status { year := 2026, month := 5, day := 3 } =
      .currentWordingApplies := by
  decide

theorem article20_p130_transition_applies_to_referenda_after_cutoff :
    article20Amendment130Transition .referendum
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

