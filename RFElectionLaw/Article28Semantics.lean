import RFElectionLaw.Article28
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 28 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 28:
https://www.consultant.ru/document/cons_doc_LAW_37119/87b6284088c2159c0a4d8d71ee0432848e088780/

Federal Law No. 184-FZ of 29 May 2023 provides a transition note for
Article 28 wording applying to legal relations connected with elections
appointed after 29 May 2023. The note expressly names elections, not referenda.

The source copy in the repository remains a user-supplied HTTP export without
TLS authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article28Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- Preserve conditional duties without treating an unknown trigger as false. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

inductive Article28Provision where
  | p1 | p2 | p3 | p4 | p5 | p5_1 | p6 | p7 | p8 | p9
  | p10 | p11 | p12 | p13 | p14 | p15 | p16 | p17 | p18 | p19
  deriving BEq, DecidableEq, Repr

def provisionId : Article28Provision → String
  | .p1 => "article-28/paragraph-1"
  | .p2 => "article-28/paragraph-2"
  | .p3 => "article-28/paragraph-3"
  | .p4 => "article-28/paragraph-4"
  | .p5 => "article-28/paragraph-5"
  | .p5_1 => "article-28/paragraph-5.1"
  | .p6 => "article-28/paragraph-6"
  | .p7 => "article-28/paragraph-7"
  | .p8 => "article-28/paragraph-8"
  | .p9 => "article-28/paragraph-9"
  | .p10 => "article-28/paragraph-10"
  | .p11 => "article-28/paragraph-11"
  | .p12 => "article-28/paragraph-12"
  | .p13 => "article-28/paragraph-13"
  | .p14 => "article-28/paragraph-14"
  | .p15 => "article-28/paragraph-15"
  | .p16 => "article-28/paragraph-16"
  | .p17 => "article-28/paragraph-17"
  | .p18 => "article-28/paragraph-18"
  | .p19 => "article-28/paragraph-19"

def semanticProvisionInventory : List Article28Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p5_1, .p6, .p7, .p8, .p9,
   .p10, .p11, .p12, .p13, .p14, .p15, .p16, .p17, .p18, .p19]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article28_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article28Coverage.expectedProvisionIds := by
  decide

theorem article28_structural_inventory_is_valid :
    RFElectionLaw.article28Coverage.valid = true := by
  decide

/-! Paragraph 1: a commission acts collegially. This is evaluated as a
decision-making attribute, not as a requirement that every administrative
action has a separate vote. -/

structure Paragraph1Case where
  commissionActsCollegially : Option Bool
  decisionsWithinCommissionCompetenceMadeCollectively : Option Bool
  deriving Repr

def article28Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [ caseData.commissionActsCollegially
    , caseData.decisionsWithinCommissionCompetenceMadeCollectively
    ]

/-! Paragraph 2: work may begin only once at least two thirds of the
established membership have been appointed. -/

structure Paragraph2Case where
  establishedMembers : Nat
  appointedMembers : Nat
  deriving Repr

def article28TwoThirdsQuorum (appointed total : Nat) : Bool :=
  total > 0 && appointed ≤ total && 3 * appointed ≥ 2 * total

def article28Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  assessmentOf (some
    (article28TwoThirdsQuorum caseData.appointedMembers caseData.establishedMembers))

/-! Paragraph 3: the first meeting is due within 15 days after the appointment
decision, but not before the previous commission's term expires. At least
two thirds of the new membership must already be appointed. The old
commission's powers end on the day of the new first meeting; the new term
starts on that same day. The rule covers permanent commissions and UIKs
formed under Article 27(1), not every temporary/special UIK. -/

structure Paragraph3Case where
  commissionIsPermanent : Bool
  uikFormedUnderArticle27Paragraph1 : Bool
  firstMeetingHeld : Bool
  daysAfterAppointmentDecision : Nat
  firstMeetingNotBeforePreviousTermExpiry : Option Bool
  establishedMembers : Nat
  appointedMembers : Nat
  previousCommissionPowersEndedOnFirstMeetingDay : Option Bool
  newCommissionTermStartsOnFirstMeetingDay : Option Bool
  deriving Repr

def article28Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  if !caseData.commissionIsPermanent && !caseData.uikFormedUnderArticle27Paragraph1 then
    .notApplicable
  else if !caseData.firstMeetingHeld then
    .violated
  else
    allRequired
      [ some (caseData.daysAfterAppointmentDecision ≤ 15)
      , caseData.firstMeetingNotBeforePreviousTermExpiry
      , some (article28TwoThirdsQuorum caseData.appointedMembers caseData.establishedMembers)
      , caseData.previousCommissionPowersEndedOnFirstMeetingDay
      , caseData.newCommissionTermStartsOnFirstMeetingDay
      ]

/-! Paragraph 4: chair of a subject commission; secret ballot at the first
meeting, selected from decisive-vote members, on the CEC proposal. -/

structure Paragraph4Case where
  commissionIsSubjectCommission : Bool
  firstMeetingHeld : Bool
  chairElected : Bool
  secretBallotUsed : Option Bool
  electedFromDecisiveVoteMembers : Option Bool
  cecProposalExists : Option Bool
  deriving Repr

def article28Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  if !caseData.commissionIsSubjectCommission then
    .notApplicable
  else if !caseData.chairElected then
    .violated
  else
    allRequired
      [ some caseData.firstMeetingHeld
      , caseData.secretBallotUsed
      , caseData.electedFromDecisiveVoteMembers
      , caseData.cecProposalExists
      ]

/-! Paragraphs 5, 5.1 and 6 are repealed; the historical addresses remain
in the structural inventory but have no active semantic evaluator. -/

/-! Paragraph 7: appointing and dismissing chairs uses a different appointing
authority for district, territorial, ordinary precinct and special precinct
commissions formed under Article 27(1.2-1). -/

inductive Article28CommissionKind where
  | district
  | territorial
  | ordinaryPrecinct
  | specialPrecinctUnderArticle27_1_2_1
  deriving BEq, DecidableEq, Repr

inductive Article28AppointingAuthority where
  | higherCommission
  | subjectCommission
  | territorialCommission
  | other
  deriving BEq, DecidableEq, Repr

def article28ExpectedChairAuthority : Article28CommissionKind →
    Article28AppointingAuthority
  | .district => .higherCommission
  | .territorial => .subjectCommission
  | .ordinaryPrecinct => .territorialCommission
  | .specialPrecinctUnderArticle27_1_2_1 => .subjectCommission

structure Paragraph7Case where
  commissionKind : Article28CommissionKind
  chairAppointedOrDismissed : Bool
  personIsDecisiveVoteCommissionMember : Option Bool
  actualAppointingAuthority : Article28AppointingAuthority
  deriving Repr

def article28Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  if !caseData.chairAppointedOrDismissed then
    .notApplicable
  else
    allRequired
      [ caseData.personIsDecisiveVoteCommissionMember
      , some (caseData.actualAppointingAuthority ==
          article28ExpectedChairAuthority caseData.commissionKind)
      ]

/-! Paragraph 8: deputy chair and secretary are elected by secret ballot at
the first meeting from among decisive-vote members. -/

structure Paragraph8Case where
  firstMeetingHeld : Bool
  deputyChairAndSecretaryElected : Bool
  secretBallotUsed : Option Bool
  electedFromDecisiveVoteMembers : Option Bool
  deriving Repr

def article28Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  if !caseData.deputyChairAndSecretaryElected then
    .violated
  else
    allRequired
      [ some caseData.firstMeetingHeld
      , caseData.secretBallotUsed
      , caseData.electedFromDecisiveVoteMembers
      ]

/-! Paragraph 9: chair convenes meetings as necessary; a written/valid demand
from at least one third of the established decisive-vote membership makes
the meeting mandatory. -/

structure Paragraph9Case where
  establishedDecisiveVoteMembers : Nat
  meetingHeld : Bool
  chairConvenedAsNecessary : Option Bool
  membersDemandedMeeting : Nat
  deriving Repr

def article28OneThirdDemand (requesting total : Nat) : Bool :=
  total > 0 && requesting ≤ total && 3 * requesting ≥ total

def article28Paragraph9Assessment (caseData : Paragraph9Case) : Assessment :=
  match some (article28OneThirdDemand
      caseData.membersDemandedMeeting caseData.establishedDecisiveVoteMembers) with
  | some true => if caseData.meetingHeld then .satisfied else .violated
  | some false =>
      if caseData.meetingHeld then
        assessmentOf caseData.chairConvenedAsNecessary
      else
        .satisfied
  | none => .unresolved

/-! Paragraph 10: every decisive-vote member must attend every commission
meeting. -/

structure Paragraph10Case where
  memberHasDecisiveVote : Bool
  meetingHeld : Bool
  memberAttendedMeeting : Option Bool
  deriving Repr

def article28Paragraph10Assessment (caseData : Paragraph10Case) : Assessment :=
  if !caseData.memberHasDecisiveVote || !caseData.meetingHeld then
    .notApplicable
  else
    assessmentOf caseData.memberAttendedMeeting

/-! Paragraph 11: CEC quorum is at least ten; all other commissions require
a strict majority of their established decisive-vote membership. -/

inductive Article28MeetingCommissionKind where
  | central
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph11Case where
  commissionKind : Article28MeetingCommissionKind
  establishedDecisiveVoteMembers : Nat
  presentDecisiveVoteMembers : Nat
  deriving Repr

def article28CecMeetingQuorum (present : Nat) : Bool :=
  present ≤ 15 && 10 ≤ present

def article28OtherMeetingQuorum (present total : Nat) : Bool :=
  total > 0 && present ≤ total && 2 * present > total

def article28Paragraph11Assessment (caseData : Paragraph11Case) : Assessment :=
  match caseData.commissionKind with
  | .central => assessmentOf (some (article28CecMeetingQuorum
      caseData.presentDecisiveVoteMembers))
  | .other => assessmentOf (some (article28OtherMeetingQuorum
      caseData.presentDecisiveVoteMembers caseData.establishedDecisiveVoteMembers))

/-! Paragraph 12: on a member's request, or a request by a member of a
higher commission present at the meeting, the commission must vote on any
competence matter included in the approved agenda. -/

structure Paragraph12Case where
  competenceMatterIncludedInApprovedAgenda : Option Bool
  memberOfThisCommissionRequestedVote : Option Bool
  higherCommissionMemberPresentRequestedVote : Option Bool
  voteConducted : Option Bool
  deriving Repr

def article28Paragraph12Assessment (caseData : Paragraph12Case) : Assessment :=
  match orFact caseData.memberOfThisCommissionRequestedVote
      caseData.higherCommissionMemberPresentRequestedVote with
  | some false => .notApplicable
  | some true =>
      match assessmentOf caseData.competenceMatterIncludedInApprovedAgenda with
      | .satisfied => assessmentOf caseData.voteConducted
      | .violated => .notApplicable
      | .unresolved => .unresolved
      | .notApplicable => .notApplicable
  | none => .unresolved

/-! Paragraph 13: the enumerated high-impact decisions require a majority
of the established number of decisive-vote members. Dismissal of an elected
chair/deputy/secretary requires a secret ballot unless based on a personal
statement; new officers are then elected under paragraphs 4 and 8. -/

inductive Article28QualifiedDecision where
  | electOfficeHolder
  | appointOfficeHolder
  | dismissElectedOfficeHolder
  | proposeCandidatesForCommissionOffice
  | financialSupportForElectionOrReferendum
  | registerCandidateOrList
  | applyToCourtToCancelRegistration
  | establishVotingOutcomesOrElectionReferendumResults
  | declareElectionOrReferendumUnsuccessfulOrInvalid
  | orderRepeatVotingOrRepeatElection
  | cancelDecisionUnderArticle20_11OrArticle75_6_7
  deriving BEq, DecidableEq, Repr

structure Paragraph13Case where
  decisionKind : Article28QualifiedDecision
  yesVotes : Nat
  establishedDecisiveVoteMembers : Nat
  officerDismissalBasedOnPersonalStatement : Bool
  secretBallotUsedForOfficerDismissal : Option Bool
  newOfficersElectedUnderParagraph4Or8 : Option Bool
  deriving Repr

def article28EstablishedMajority (votes total : Nat) : Bool :=
  total > 0 && votes ≤ total && 2 * votes > total

def article28Paragraph13Assessment (caseData : Paragraph13Case) : Assessment :=
  allRequired
    [ some (article28EstablishedMajority
        caseData.yesVotes caseData.establishedDecisiveVoteMembers)
    , assessmentAsRequiredFact
        (match caseData.decisionKind with
        | .dismissElectedOfficeHolder =>
            allRequired
              [ requiredWhen (some (!caseData.officerDismissalBasedOnPersonalStatement))
                  caseData.secretBallotUsedForOfficerDismissal
              , caseData.newOfficersElectedUnderParagraph4Or8
              ]
        | _ => .satisfied)
    ]

/-! Paragraph 14: all non-enumerated matters are decided by a majority of
the decisive-vote members present, not by a majority of the established
membership. -/

structure Paragraph14Case where
  presentDecisiveVoteMembers : Nat
  yesVotes : Nat
  deriving Repr

def article28Paragraph14Assessment (caseData : Paragraph14Case) : Assessment :=
  assessmentOf (some
    (caseData.presentDecisiveVoteMembers > 0 &&
      article28EstablishedMajority caseData.yesVotes
        caseData.presentDecisiveVoteMembers))

/-! Paragraph 15: if affirmative and negative votes are equal, the chair's
vote decides. This does not alter the voting threshold in paragraphs 13–14. -/

structure Paragraph15Case where
  yesVotes : Nat
  noVotes : Nat
  chairVotedFor : Option Bool
  recordedOutcomeMatchesChairVote : Option Bool
  deriving Repr

def article28Paragraph15Assessment (caseData : Paragraph15Case) : Assessment :=
  if caseData.yesVotes != caseData.noVotes then
    .notApplicable
  else
    allRequired
      [ caseData.chairVotedFor
      , caseData.recordedOutcomeMatchesChairVote
      ]

/-! Paragraph 16: decisions are signed by the chair and secretary, or by
the presiding officer and meeting secretary. -/

structure Paragraph16Case where
  signedByChairAndCommissionSecretary : Option Bool
  signedByPresidingOfficerAndMeetingSecretary : Option Bool
  deriving Repr

def article28Paragraph16Assessment (caseData : Paragraph16Case) : Assessment :=
  assessmentOf (orFact caseData.signedByChairAndCommissionSecretary
    caseData.signedByPresidingOfficerAndMeetingSecretary)

/-! Paragraph 17: a dissenting decisive-vote member may exercise a right to
a written separate opinion. If exercised, it is included in the protocol,
attached to the decision and published together with it where publication is
legally required. -/

structure Paragraph17Case where
  memberVotedAgainstDecision : Bool
  separateOpinionSubmitted : Bool
  opinionInWriting : Option Bool
  includedInCommissionProtocol : Option Bool
  attachedToRelevantDecision : Option Bool
  decisionMustBePublished : Option Bool
  opinionPublishedWithDecision : Option Bool
  deriving Repr

def article28Paragraph17Assessment (caseData : Paragraph17Case) : Assessment :=
  if !caseData.memberVotedAgainstDecision || !caseData.separateOpinionSubmitted then
    .notApplicable
  else
    allRequired
      [ caseData.opinionInWriting
      , caseData.includedInCommissionProtocol
      , caseData.attachedToRelevantDecision
      , requiredWhen caseData.decisionMustBePublished
          caseData.opinionPublishedWithDecision
      ]

/-! Paragraph 18: the apparatus is required for CEC, subject commissions and
permanent territorial commissions that are legal entities. The employees'
public-service status and material/social provision follow the relevant
federal or subject law. -/

inductive Article28ApparatusCommissionKind where
  | central
  | subject
  | permanentTerritorialLegalEntity
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph18Case where
  commissionKind : Article28ApparatusCommissionKind
  apparatusExists : Option Bool
  apparatusStructureAndStaffSetByCommission : Option Bool
  employeeStatusCompliesWithApplicableLaw : Option Bool
  materialAndSocialMeasuresTakenByRelevantAuthorities : Option Bool
  deriving Repr

def article28Paragraph18Assessment (caseData : Paragraph18Case) : Assessment :=
  match caseData.commissionKind with
  | .other => .notApplicable
  | .central | .subject | .permanentTerritorialLegalEntity =>
      allRequired
        [ caseData.apparatusExists
        , caseData.apparatusStructureAndStaffSetByCommission
        , caseData.employeeStatusCompliesWithApplicableLaw
        , caseData.materialAndSocialMeasuresTakenByRelevantAuthorities
        ]

/-! Paragraph 19: commissions may use civil contracts for election,
referendum or commission-support work. This is permission, not a duty to
hire contractors. -/

structure Paragraph19Case where
  civilContractUsed : Bool
  workRelatedToElectionReferendumOrCommissionPowers : Option Bool
  deriving Repr

def article28Paragraph19Assessment (caseData : Paragraph19Case) : Assessment :=
  if !caseData.civilContractUsed then
    .notApplicable
  else
    assessmentOf caseData.workRelatedToElectionReferendumOrCommissionPowers

/-! Legal force and source anchors. Repealed paragraphs 5, 5.1 and 6 remain
in the historical inventory without active legal force. -/

def provisionForces : Article28Provision → List PrescriptionForce
  | .p1 => [.procedure, .duty]
  | .p2 => [.procedure, .ground]
  | .p3 => [.procedure, .duty, .effect]
  | .p4 => [.procedure]
  | .p5 | .p5_1 | .p6 => []
  | .p7 | .p8 => [.procedure, .duty]
  | .p9 => [.duty, .procedure]
  | .p10 => [.duty]
  | .p11 => [.procedure, .ground]
  | .p12 => [.duty, .procedure]
  | .p13 | .p14 => [.procedure]
  | .p15 => [.procedure, .ground]
  | .p16 => [.procedure, .duty]
  | .p17 => [.permission, .procedure]
  | .p18 => [.duty, .procedure]
  | .p19 => [.permission]

def activeSemanticProvisionInventory : List Article28Provision :=
  semanticProvisionInventory.filter
    (fun provision => provision != .p5 && provision != .p5_1 && provision != .p6)

def provisionQuoteAnchor : Article28Provision → String
  | .p1 => "Деятельность комиссий осуществляется коллегиально"
  | .p2 => "не менее чем на две трети от установленного состава"
  | .p3 => "не позднее чем на пятнадцатый день"
  | .p4 => "Председатель избирательной комиссии субъекта Российской Федерации избирается тайным голосованием"
  | .p5 => "Утратили силу"
  | .p5_1 => "Утратили силу"
  | .p6 => "Утратил силу"
  | .p7 => "Председатель окружной избирательной комиссии назначается на должность"
  | .p8 => "Заместитель председателя и секретарь комиссии избираются тайным голосованием"
  | .p9 => "не менее одной трети от установленного числа членов"
  | .p10 => "обязан присутствовать на всех заседаниях комиссии"
  | .p11 => "не менее десяти членов Центральной избирательной комиссии"
  | .p12 => "по требованию любого ее члена ... обязана проводить голосование"
  | .p13 => "принимаются на заседании комиссии большинством голосов от установленного числа членов"
  | .p14 => "большинством голосов от числа присутствующих членов"
  | .p15 => "голос председателя комиссии ... является решающим"
  | .p16 => "Решения комиссии подписываются председателем и секретарем"
  | .p17 => "вправе изложить в письменной форме особое мнение"
  | .p18 => "имеют аппараты, структура и штаты которых устанавливаются"
  | .p19 => "могут привлекать граждан к выполнению работ и оказанию услуг"

theorem every_active_article28_provision_has_a_legal_force :
    activeSemanticProvisionInventory.all
      (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article28_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Transition note introduced by Federal Law No. 184-FZ of 29 May 2023.
It explicitly covers elections appointed after that date, not referenda. -/

inductive Article28TransitionEvent where
  | election
  | referendum
  deriving BEq, DecidableEq, Repr

inductive Article28TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | noteDoesNotSpecifyReferendum
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def article28ElectionAppointedAfterMay29_2023 (date : CivilDate) : Bool :=
  decide (2023 < date.year ||
    (date.year = 2023 &&
      (5 < date.month || (date.month = 5 && 29 < date.day))))

def article28TransitionAssessment
    (event : Article28TransitionEvent) (date : CivilDate) : Article28TransitionResult :=
  match event with
  | .referendum => .noteDoesNotSpecifyReferendum
  | .election =>
      if !civilDateValid date then
        .invalidAppointmentDate
      else if article28ElectionAppointedAfterMay29_2023 date then
        .currentWordingApplies
      else
        .earlierWordingMustBeResolved

/-! Proofs of precise quorum and voting thresholds. -/

theorem article28_two_thirds_composition_is_sufficient :
    article28TwoThirdsQuorum 10 15 = true := by
  decide

theorem article28_less_than_two_thirds_is_insufficient :
    article28TwoThirdsQuorum 9 15 = false := by
  decide

theorem article28_one_third_request_requires_meeting :
    article28OneThirdDemand 5 15 = true ∧
    article28OneThirdDemand 4 15 = false := by
  decide

theorem article28_cec_meeting_requires_ten_members :
    article28CecMeetingQuorum 9 = false ∧
    article28CecMeetingQuorum 10 = true := by
  decide

theorem article28_other_commission_meeting_requires_strict_majority :
    article28OtherMeetingQuorum 7 14 = false ∧
    article28OtherMeetingQuorum 8 14 = true := by
  decide

theorem article28_special_uik_chair_appointed_by_subject_commission :
    article28Paragraph7Assessment
      { commissionKind := .specialPrecinctUnderArticle27_1_2_1
        chairAppointedOrDismissed := true
        personIsDecisiveVoteCommissionMember := some true
        actualAppointingAuthority := .subjectCommission } = .satisfied := by
  rfl

theorem article28_p13_majority_is_from_established_membership :
    article28Paragraph13Assessment
      { decisionKind := .financialSupportForElectionOrReferendum
        yesVotes := 7
        establishedDecisiveVoteMembers := 14
        officerDismissalBasedOnPersonalStatement := false
        secretBallotUsedForOfficerDismissal := none
        newOfficersElectedUnderParagraph4Or8 := none } = .violated ∧
    article28Paragraph13Assessment
      { decisionKind := .financialSupportForElectionOrReferendum
        yesVotes := 8
        establishedDecisiveVoteMembers := 14
        officerDismissalBasedOnPersonalStatement := false
        secretBallotUsedForOfficerDismissal := none
        newOfficersElectedUnderParagraph4Or8 := none } = .satisfied := by
  decide

theorem article28_p13_officer_dismissal_secret_ballot_has_personal_request_exception :
    article28Paragraph13Assessment
      { decisionKind := .dismissElectedOfficeHolder
        yesVotes := 8
        establishedDecisiveVoteMembers := 14
        officerDismissalBasedOnPersonalStatement := false
        secretBallotUsedForOfficerDismissal := some false
        newOfficersElectedUnderParagraph4Or8 := some true } = .violated ∧
    article28Paragraph13Assessment
      { decisionKind := .dismissElectedOfficeHolder
        yesVotes := 8
        establishedDecisiveVoteMembers := 14
        officerDismissalBasedOnPersonalStatement := true
        secretBallotUsedForOfficerDismissal := none
        newOfficersElectedUnderParagraph4Or8 := some true } = .satisfied := by
  decide

theorem article28_p14_majority_is_from_present_members :
    article28Paragraph14Assessment
      { presentDecisiveVoteMembers := 8, yesVotes := 5 } = .satisfied ∧
    article28Paragraph14Assessment
      { presentDecisiveVoteMembers := 8, yesVotes := 4 } = .violated := by
  decide

theorem article28_p15_tie_is_decided_by_chair :
    article28Paragraph15Assessment
      { yesVotes := 5
        noVotes := 5
        chairVotedFor := some true
        recordedOutcomeMatchesChairVote := some true } = .satisfied := by
  rfl

theorem article28_p17_publication_requirement_is_conditional :
    article28Paragraph17Assessment
      { memberVotedAgainstDecision := true
        separateOpinionSubmitted := true
        opinionInWriting := some true
        includedInCommissionProtocol := some true
        attachedToRelevantDecision := some true
        decisionMustBePublished := some false
        opinionPublishedWithDecision := none } = .satisfied := by
  rfl

theorem article28_transition_cutoff_is_strict :
    article28TransitionAssessment .election
      { year := 2023, month := 5, day := 29 } =
        .earlierWordingMustBeResolved ∧
    article28TransitionAssessment .election
      { year := 2023, month := 5, day := 30 } =
        .currentWordingApplies := by
  decide

theorem article28_transition_note_does_not_infer_referendum_rule :
    article28TransitionAssessment .referendum
      { year := 2023, month := 5, day := 30 } =
        .noteDoesNotSpecifyReferendum := by
  rfl

theorem article28_unknown_first_meeting_date_remains_unresolved :
    article28Paragraph3Assessment
      { commissionIsPermanent := true
        uikFormedUnderArticle27Paragraph1 := false
        firstMeetingHeld := true
        daysAfterAppointmentDecision := 15
        firstMeetingNotBeforePreviousTermExpiry := none
        establishedMembers := 15
        appointedMembers := 10
        previousCommissionPowersEndedOnFirstMeetingDay := some true
        newCommissionTermStartsOnFirstMeetingDay := some true } = .unresolved := by
  rfl

end RFElectionLaw.Article28Semantics
