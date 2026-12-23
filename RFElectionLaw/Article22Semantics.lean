import RFElectionLaw.Article22
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 22 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus/Контур.Экстерн consolidated edition
of 26 July 2026, Article 22:
https://www.kontur-extern.ru/info/normativ/document/1/507356-federalnyy-zakon-ot-12-06-2002-n-67-fz?rangeId=6715671

The repository's base 67-FZ export remains a user-supplied HTTP copy without
TLS authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article22Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

inductive CommissionKind where
  | subject
  | district
  | territorial
  | precinct
  | other
  deriving BEq, DecidableEq, Repr

inductive FallbackAppointer where
  | centralElectionCommission
  | higherCommission
  | other
  deriving BEq, DecidableEq, Repr

/-- Conditional facts never turn an unknown trigger into an inapplicable norm. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

/-- Stable semantic addresses for all 14 structural records, including the
repealed paragraph 3.2 retained only for history. -/
inductive Article22Provision where
  | p1 | p2 | p3 | p31 | p32 | p33 | p4 | p5 | p6 | p61 | p62 | p7 | p8 | p9
  deriving BEq, DecidableEq, Repr

def provisionId : Article22Provision → String
  | .p1 => "article-22/paragraph-1"
  | .p2 => "article-22/paragraph-2"
  | .p3 => "article-22/paragraph-3"
  | .p31 => "article-22/paragraph-3.1"
  | .p32 => "article-22/paragraph-3.2"
  | .p33 => "article-22/paragraph-3.3"
  | .p4 => "article-22/paragraph-4"
  | .p5 => "article-22/paragraph-5"
  | .p6 => "article-22/paragraph-6"
  | .p61 => "article-22/paragraph-6.1"
  | .p62 => "article-22/paragraph-6.2"
  | .p7 => "article-22/paragraph-7"
  | .p8 => "article-22/paragraph-8"
  | .p9 => "article-22/paragraph-9"

def semanticProvisionInventory : List Article22Provision :=
  [.p1, .p2, .p3, .p31, .p32, .p33, .p4, .p5, .p6, .p61, .p62, .p7, .p8, .p9]

def semanticProvisionIds : List String := semanticProvisionInventory.map provisionId

theorem article22_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article22Coverage.expectedProvisionIds := by
  decide

theorem article22_structural_inventory_is_valid :
    RFElectionLaw.article22Coverage.valid = true := by
  decide

def article22Paragraph32IsRepealed : Bool := true

theorem article22_p32_is_historical_not_a_current_rule :
    article22Paragraph32IsRepealed = true ∧
    (RFElectionLaw.article22Coverage.provisions.filter
      (fun provision => provision.id == "article-22/paragraph-3.2")).all
      (fun provision => provision.status == .repealed) = true := by
  decide

/-! Paragraph 1: the source categories on which the listed commissions are
formed. Other parties and public associations are additional eligible sources;
their existence is not presumed in every formation. -/

structure Paragraph1Case where
  commissionIsCovered : Option Bool
  eligibleFederalOrSubjectParliamentaryPartyProposalsExist : Option Bool
  allSuchParliamentaryPartyProposalsConsidered : Option Bool
  proposalsFromOtherPartiesOrPublicAssociationsExist : Option Bool
  allAdditionalEligibleProposalsConsidered : Option Bool
  deriving Repr

def article22Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [ caseData.commissionIsCovered
    , requiredWhen caseData.eligibleFederalOrSubjectParliamentaryPartyProposalsExist
        caseData.allSuchParliamentaryPartyProposalsConsidered
    , requiredWhen caseData.proposalsFromOtherPartiesOrPublicAssociationsExist
        caseData.allAdditionalEligibleProposalsConsidered
    ]

/-! Paragraph 2: municipal-election district, territorial and precinct
commissions also take account of proposals from electoral associations whose
lists were admitted to mandate distribution in the representative body of
the corresponding municipality. -/

structure Paragraph2Case where
  commission : CommissionKind
  electionIsToLocalGovernment : Option Bool
  municipalAssociationProposalsExist : Option Bool
  allEligibleMunicipalAssociationProposalsConsidered : Option Bool
  deriving Repr

def article22Paragraph2Applies (caseData : Paragraph2Case) : Option Bool :=
  match caseData.commission with
  | .district | .territorial | .precinct => caseData.electionIsToLocalGovernment
  | .subject | .other => some false

def article22Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  match article22Paragraph2Applies caseData with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ requiredWhen caseData.municipalAssociationProposalsExist
            caseData.allEligibleMunicipalAssociationProposalsConsidered ]
  | none => .unresolved

/-! Paragraph 3: early dissolution of the relevant representative body does
not extinguish the proposal right of electoral associations whose lists were
admitted to mandate distribution in the last convocation. -/

structure Paragraph3Case where
  representativeBodyDissolvedEarly : Bool
  associationListAdmittedInLastConvocation : Option Bool
  proposalRightPreservedForThatAssociation : Option Bool
  statutoryCrossReferenceProcedureFollowed : Option Bool
  deriving Repr

def article22Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  if !caseData.representativeBodyDissolvedEarly then
    .notApplicable
  else
    allRequired
      [ caseData.associationListAdmittedInLastConvocation
      , caseData.proposalRightPreservedForThatAssociation
      , caseData.statutoryCrossReferenceProcedureFollowed
      ]

/-! Paragraph 3.1: when a party-appointed member's powers end early, the
vacancy is filled on the proposal of the same party, provided the replacement
candidate is submitted no later than three days before the Article 29(11)
deadline. -/

structure Paragraph31Case where
  powersTerminatedEarly : Bool
  memberWasAppointedOnParliamentaryPartyProposal : Option Bool
  partyListWasEligibleAtRelevantConvocation : Option Bool
  replacementProposedBySameParty : Option Bool
  daysBeforeArticle29Paragraph11Deadline : Option Nat
  deriving Repr

def article22Paragraph31Assessment (caseData : Paragraph31Case) : Assessment :=
  if !caseData.powersTerminatedEarly then
    .notApplicable
  else
    match caseData.memberWasAppointedOnParliamentaryPartyProposal with
    | some false => .notApplicable
    | none => .unresolved
    | some true =>
        allRequired
          [ caseData.partyListWasEligibleAtRelevantConvocation
          , caseData.replacementProposedBySameParty
          , (caseData.daysBeforeArticle29Paragraph11Deadline.map
              (fun days => decide (3 ≤ days))) ]

/-! Paragraph 3.3: an initiating party may request early termination only
with a motivated submission and a replacement proposal adopted by the
authorized party body. The statutory blackout periods are separate facts. -/

structure Paragraph33Case where
  partyRequestSubmitted : Bool
  requestIsMotivated : Option Bool
  replacementCandidateProposed : Option Bool
  approvedByAuthorizedPermanentPartyBody : Option Bool
  withinFirstYearAfterMemberAppointment : Option Bool
  withinLastYearOfCommissionTerm : Option Bool
  withinSixMonthsBeforeRelevantVotingDay : Option Bool
  duringRelevantElectionCampaign : Option Bool
  duringOtherElectionOrReferendumCampaignInWhichCommissionParticipates : Option Bool
  deriving Repr

def article22Paragraph33Assessment (caseData : Paragraph33Case) : Assessment :=
  if !caseData.partyRequestSubmitted then
    .notApplicable
  else
    allRequired
      [ caseData.requestIsMotivated
      , caseData.replacementCandidateProposed
      , caseData.approvedByAuthorizedPermanentPartyBody
      , negateFact caseData.withinFirstYearAfterMemberAppointment
      , negateFact caseData.withinLastYearOfCommissionTerm
      , negateFact caseData.withinSixMonthsBeforeRelevantVotingDay
      , negateFact caseData.duringRelevantElectionCampaign
      , negateFact caseData.duringOtherElectionOrReferendumCampaignInWhichCommissionParticipates
      ]

/-! Paragraph 4: no more than one decisive-vote member may be appointed on
the proposal of one party/association; simultaneous multiple nominations are
barred except for the express Article 27(4) case. -/

structure Paragraph4Case where
  membersAppointedOnSameProposerProposal : Nat
  multipleCandidatesProposedSimultaneously : Bool
  article27Paragraph4ExceptionApplies : Option Bool
  deriving Repr

def article22Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  allRequired
    [ some (decide (caseData.membersAppointedOnSameProposerProposal ≤ 1))
    , if caseData.multipleCandidatesProposedSimultaneously then
        caseData.article27Paragraph4ExceptionApplies
      else
        some true
    ]

/-! Paragraph 5: public and municipal servants may not exceed one half of
the commission, except that this cap may be disapplied for the specified
precinct commissions at remote military-unit locations or outside Russia. -/

structure Paragraph5Case where
  publicAndMunicipalServants : Nat
  totalCommissionMembers : Nat
  usesSpecialPrecinctException : Bool
  specialMilitaryOrForeignPrecinctGround : Option Bool
  deriving Repr

def article22Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  if caseData.usesSpecialPrecinctException then
    assessmentOf caseData.specialMilitaryOrForeignPrecinctGround
  else
    assessmentOf (some (decide
      (2 * caseData.publicAndMunicipalServants ≤ caseData.totalCommissionMembers)))

/-! Paragraph 6: the appointing body must obtain the candidate's written
consent to membership before appointment. -/

structure Paragraph6Case where
  memberAppointmentMade : Bool
  writtenConsentObtained : Option Bool
  deriving Repr

def article22Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  if !caseData.memberAppointmentMade then .notApplicable
  else assessmentOf caseData.writtenConsentObtained

/-! Paragraphs 6.1 and 6.2: checks by the federal interior and justice
authorities are request-driven. A check is assessed only when both the
commission's submission and the appointing authority's pre-decision request
are present. -/

structure Paragraph61Case where
  appointingAuthorityRequestedCheck : Bool
  commissionSubmittedRepresentation : Option Bool
  requestSentBeforeAppointmentDecision : Option Bool
  checkPerformedByInteriorAuthority : Option Bool
  informationReturnedOnConvictionsProsecutionAndElectionOffences : Option Bool
  deriving Repr

def article22Paragraph61Assessment (caseData : Paragraph61Case) : Assessment :=
  if !caseData.appointingAuthorityRequestedCheck then
    .notApplicable
  else
    allRequired
      [ caseData.commissionSubmittedRepresentation
      , caseData.requestSentBeforeAppointmentDecision
      , caseData.checkPerformedByInteriorAuthority
      , caseData.informationReturnedOnConvictionsProsecutionAndElectionOffences
      ]

structure Paragraph62Case where
  appointingAuthorityRequestedCheck : Bool
  commissionSubmittedRepresentation : Option Bool
  requestSentBeforeAppointmentDecision : Option Bool
  checkPerformedByJusticeAuthority : Option Bool
  informationReturnedOnExtremistOrTerroristRegisterInclusion : Option Bool
  deriving Repr

def article22Paragraph62Assessment (caseData : Paragraph62Case) : Assessment :=
  if !caseData.appointingAuthorityRequestedCheck then
    .notApplicable
  else
    allRequired
      [ caseData.commissionSubmittedRepresentation
      , caseData.requestSentBeforeAppointmentDecision
      , caseData.checkPerformedByJusticeAuthority
      , caseData.informationReturnedOnExtremistOrTerroristRegisterInclusion
      ]

/-! Paragraph 7: where the statutory appointing authority fails, is absent,
or the commission remains unformed, the power to appoint defaults to the CEC
for a subject commission and to a higher commission for other commissions. -/

structure Paragraph7Case where
  commission : CommissionKind
  appointingAuthorityMissedStatutoryDeadline : Option Bool
  appointingAuthorityAbsent : Option Bool
  commissionNotFormed : Option Bool
  fallbackAppointer : Option FallbackAppointer
  fallbackAppointmentCompliesWithOtherStatutoryRequirements : Option Bool
  deriving Repr

def article22Paragraph7Trigger (caseData : Paragraph7Case) : Option Bool :=
  orFact caseData.appointingAuthorityMissedStatutoryDeadline
    (orFact caseData.appointingAuthorityAbsent caseData.commissionNotFormed)

def expectedFallbackAppointer (commission : CommissionKind) : Option FallbackAppointer :=
  match commission with
  | .subject => some .centralElectionCommission
  | .district | .territorial | .precinct => some .higherCommission
  | .other => none

def article22Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  match article22Paragraph7Trigger caseData with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      let correctAppointer :=
        match expectedFallbackAppointer caseData.commission, caseData.fallbackAppointer with
        | some expected, some actual => some (expected == actual)
        | none, _ => none
        | _, none => none
      allRequired
        [ correctAppointer
        , caseData.fallbackAppointmentCompliesWithOtherStatutoryRequirements
        ]

/-! Paragraph 8: the legally established proposal-acceptance period is at
least ten days for district commissions and at least thirty days for all
other commission types covered by this paragraph. -/

structure Paragraph8Case where
  commission : CommissionKind
  proposalAcceptancePeriodDays : Nat
  deriving Repr

def article22Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  match caseData.commission with
  | .district =>
      if 10 ≤ caseData.proposalAcceptancePeriodDays then .satisfied else .violated
  | .subject | .territorial | .precinct =>
      if 30 ≤ caseData.proposalAcceptancePeriodDays then .satisfied else .violated
  | .other => .notApplicable

/-! Paragraph 9: when a subject, territorial or precinct commission's term
expires during a campaign, its new composition is formed only after official
publication of results. The proposal window is 30 days, starts no earlier
than publication and ends no later than 60 days after publication; the new
commission holds its first meeting within ten days after the campaign ends. -/

structure Paragraph9Case where
  commission : CommissionKind
  termExpiresDuringElectionOrReferendumCampaign : Bool
  newCompositionFormedBeforeOfficialResultsPublished : Option Bool
  proposalWindowStartsDaysAfterOfficialResults : Option Nat
  proposalWindowDurationDays : Option Nat
  proposalWindowEndsDaysAfterOfficialResults : Option Nat
  firstMeetingDaysAfterCampaignEnd : Option Nat
  deriving Repr

def article22Paragraph9Assessment (caseData : Paragraph9Case) : Assessment :=
  if !caseData.termExpiresDuringElectionOrReferendumCampaign then
    .notApplicable
  else
    let coveredCommission :=
      match caseData.commission with
      | .subject | .territorial | .precinct => some true
      | .district | .other => some false
    let proposalWindowConsistent :=
      match caseData.proposalWindowStartsDaysAfterOfficialResults,
        caseData.proposalWindowDurationDays,
        caseData.proposalWindowEndsDaysAfterOfficialResults with
      | some startDay, some durationDays, some endDay =>
          some (durationDays == 30 && endDay == startDay + durationDays && endDay ≤ 60)
      | _, _, _ => none
    allRequired
      [ coveredCommission
      , negateFact caseData.newCompositionFormedBeforeOfficialResultsPublished
      , proposalWindowConsistent
      , caseData.firstMeetingDaysAfterCampaignEnd.map
          (fun days => decide (days ≤ 10))
      ]

/-! Transitional note: the Article 22(6.1) and 22(6.2) versions introduced
by Federal Law No. 99-FZ apply to elections and referenda appointed after
15 May 2024. The cutoff is strict. -/

def appointedAfterMay15_2024 (date : CivilDate) : Bool :=
  decide (2024 < date.year ∨
    (date.year = 2024 ∧
      (5 < date.month ∨ (date.month = 5 ∧ 15 < date.day))))

inductive Article22TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def article22TransitionAssessment (date : CivilDate) : Article22TransitionResult :=
  if !civilDateValid date then .invalidAppointmentDate
  else if appointedAfterMay15_2024 date then .currentWordingApplies
  else .earlierWordingMustBeResolved

/-! Legal force and source anchors are machine-checked for every current and
historical structural node. -/

def provisionForces : Article22Provision → List PrescriptionForce
  | .p1 | .p2 => [.procedure, .ground]
  | .p3 => [.permission, .procedure]
  | .p31 => [.duty, .procedure]
  | .p32 => [.exception]
  | .p33 => [.permission, .procedure, .prohibition]
  | .p4 | .p5 => [.prohibition, .exception]
  | .p6 => [.duty]
  | .p61 | .p62 => [.procedure, .power]
  | .p7 => [.power, .procedure]
  | .p8 | .p9 => [.duty, .procedure]

def provisionQuoteAnchor : Article22Provision → String
  | .p1 => "формируются на основе предложений политических партий"
  | .p2 => "выдвинувших списки кандидатов, допущенные к распределению депутатских мандатов"
  | .p3 => "право внесения предложений по кандидатурам в составы комиссий сохраняется"
  | .p31 => "вакантное место замещается по представлению той же политической партии"
  | .p32 => "Пункт утратил силу"
  | .p33 => "вправе внести ... мотивированное представление о досрочном прекращении полномочий"
  | .p4 => "не более одного члена комиссии с правом решающего голоса"
  | .p5 => "не могут составлять более одной второй"
  | .p6 => "обязан получить письменное согласие"
  | .p61 => "орган, осуществляющий функции ... в сфере внутренних дел"
  | .p62 => "единый реестр сведений о лицах, причастных"
  | .p7 => "состав ... назначается Центральной избирательной комиссией"
  | .p8 => "не менее 10 дней ... не менее 30 дней"
  | .p9 => "не позднее чем через 60 дней"

theorem every_article22_provision_has_a_legal_force :
    semanticProvisionInventory.all (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article22_provision_has_a_source_anchor :
    semanticProvisionInventory.all (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Proofs of statutory boundaries and conditional triggers. -/

theorem article22_p31_replacement_requires_same_party_and_three_day_cutoff :
    article22Paragraph31Assessment
      { powersTerminatedEarly := true
        memberWasAppointedOnParliamentaryPartyProposal := some true
        partyListWasEligibleAtRelevantConvocation := some true
        replacementProposedBySameParty := some true
        daysBeforeArticle29Paragraph11Deadline := some 2 } = .violated := by
  rfl

theorem article22_p33_party_request_is_blocked_in_first_year :
    article22Paragraph33Assessment
      { partyRequestSubmitted := true
        requestIsMotivated := some true
        replacementCandidateProposed := some true
        approvedByAuthorizedPermanentPartyBody := some true
        withinFirstYearAfterMemberAppointment := some true
        withinLastYearOfCommissionTerm := some false
        withinSixMonthsBeforeRelevantVotingDay := some false
        duringRelevantElectionCampaign := some false
        duringOtherElectionOrReferendumCampaignInWhichCommissionParticipates := some false } = .violated := by
  rfl

theorem article22_p4_one_member_per_proposer :
    article22Paragraph4Assessment
      { membersAppointedOnSameProposerProposal := 2
        multipleCandidatesProposedSimultaneously := false
        article27Paragraph4ExceptionApplies := none } = .violated := by
  rfl

theorem article22_p5_exact_half_is_allowed :
    article22Paragraph5Assessment
      { publicAndMunicipalServants := 5
        totalCommissionMembers := 10
        usesSpecialPrecinctException := false
        specialMilitaryOrForeignPrecinctGround := none } = .satisfied := by
  rfl

theorem article22_p5_more_than_half_is_prohibited :
    article22Paragraph5Assessment
      { publicAndMunicipalServants := 6
        totalCommissionMembers := 10
        usesSpecialPrecinctException := false
        specialMilitaryOrForeignPrecinctGround := none } = .violated := by
  rfl

theorem article22_p61_request_without_prior_timing_is_invalid :
    article22Paragraph61Assessment
      { appointingAuthorityRequestedCheck := true
        commissionSubmittedRepresentation := some true
        requestSentBeforeAppointmentDecision := some false
        checkPerformedByInteriorAuthority := some true
        informationReturnedOnConvictionsProsecutionAndElectionOffences := some true } = .violated := by
  rfl

theorem article22_p7_default_for_subject_commission_is_ceb :
    article22Paragraph7Assessment
      { commission := .subject
        appointingAuthorityMissedStatutoryDeadline := some true
        appointingAuthorityAbsent := some false
        commissionNotFormed := some false
        fallbackAppointer := some .centralElectionCommission
        fallbackAppointmentCompliesWithOtherStatutoryRequirements := some true } = .satisfied := by
  rfl

theorem article22_p8_district_and_other_deadlines_differ :
    article22Paragraph8Assessment
      { commission := .district, proposalAcceptancePeriodDays := 10 } = .satisfied ∧
    article22Paragraph8Assessment
      { commission := .territorial, proposalAcceptancePeriodDays := 29 } = .violated := by
  decide

theorem article22_p9_delays_new_composition_and_caps_proposal_window :
    article22Paragraph9Assessment
      { commission := .territorial
        termExpiresDuringElectionOrReferendumCampaign := true
        newCompositionFormedBeforeOfficialResultsPublished := some true
        proposalWindowStartsDaysAfterOfficialResults := some 0
        proposalWindowDurationDays := some 30
        proposalWindowEndsDaysAfterOfficialResults := some 30
        firstMeetingDaysAfterCampaignEnd := some 10 } = .violated := by
  rfl

theorem article22_p9_proposal_window_must_be_contiguous_and_thirty_days :
    article22Paragraph9Assessment
      { commission := .territorial
        termExpiresDuringElectionOrReferendumCampaign := true
        newCompositionFormedBeforeOfficialResultsPublished := some false
        proposalWindowStartsDaysAfterOfficialResults := some 10
        proposalWindowDurationDays := some 30
        proposalWindowEndsDaysAfterOfficialResults := some 40
        firstMeetingDaysAfterCampaignEnd := some 10 } = .satisfied ∧
    article22Paragraph9Assessment
      { commission := .territorial
        termExpiresDuringElectionOrReferendumCampaign := true
        newCompositionFormedBeforeOfficialResultsPublished := some false
        proposalWindowStartsDaysAfterOfficialResults := some 10
        proposalWindowDurationDays := some 30
        proposalWindowEndsDaysAfterOfficialResults := some 41
        firstMeetingDaysAfterCampaignEnd := some 10 } = .violated := by
  decide

theorem article22_transition_cutoff_is_strict :
    article22TransitionAssessment { year := 2024, month := 5, day := 15 } =
      .earlierWordingMustBeResolved ∧
    article22TransitionAssessment { year := 2024, month := 5, day := 16 } =
      .currentWordingApplies := by
  decide

theorem article22_unknown_trigger_is_unresolved :
    article22Paragraph61Assessment
      { appointingAuthorityRequestedCheck := true
        commissionSubmittedRepresentation := none
        requestSentBeforeAppointmentDecision := some true
        checkPerformedByInteriorAuthority := some true
        informationReturnedOnConvictionsProsecutionAndElectionOffences := some true } = .unresolved := by
  rfl

end RFElectionLaw.Article22Semantics
