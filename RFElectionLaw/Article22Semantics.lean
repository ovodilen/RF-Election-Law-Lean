import RFElectionLaw.Article22
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 22 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 22:
https://www.consultant.ru/document/cons_doc_LAW_37119/fd24a4346505fe7fa24ff4805ca399354bafad89/

Independent permitted-reference cross-check: GARANT:
https://base.garant.ru/184566/94f5bf092e8d98af576ee351987de4f0/

Article 22 as amended by Federal Law No. 99-FZ of 15 May 2024 applies to
legal relations connected with elections and referenda appointed after
15 May 2024. The source copy in the repository remains a user-supplied HTTP
export without TLS authentication; this module does not authenticate it or
advance data/coverage.json.
-/

namespace RFElectionLaw.Article22Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- A conditional requirement remains inactive only on a known false trigger. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

/-- Stable semantic address for each separately numbered structural node. -/
inductive Article22Provision where
  | p1 | p2 | p3 | p3_1 | p3_2 | p3_3 | p4 | p5 | p6 | p6_1 | p6_2 | p7 | p8 | p9
  deriving BEq, DecidableEq, Repr

def provisionId : Article22Provision → String
  | .p1 => "article-22/paragraph-1"
  | .p2 => "article-22/paragraph-2"
  | .p3 => "article-22/paragraph-3"
  | .p3_1 => "article-22/paragraph-3.1"
  | .p3_2 => "article-22/paragraph-3.2"
  | .p3_3 => "article-22/paragraph-3.3"
  | .p4 => "article-22/paragraph-4"
  | .p5 => "article-22/paragraph-5"
  | .p6 => "article-22/paragraph-6"
  | .p6_1 => "article-22/paragraph-6.1"
  | .p6_2 => "article-22/paragraph-6.2"
  | .p7 => "article-22/paragraph-7"
  | .p8 => "article-22/paragraph-8"
  | .p9 => "article-22/paragraph-9"

def semanticProvisionInventory : List Article22Provision :=
  [.p1, .p2, .p3, .p3_1, .p3_2, .p3_3, .p4, .p5, .p6,
   .p6_1, .p6_2, .p7, .p8, .p9]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article22_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article22Coverage.expectedProvisionIds := by
  decide

theorem article22_structural_inventory_is_valid :
    RFElectionLaw.article22Coverage.valid = true := by
  decide

/-! Article 22(1)-(2): proposal sources differ for ordinary commissions and
municipal-election commissions. The source list is explicit, so an unknown
or impermissible nominator cannot be silently accepted. -/

inductive CommissionKind where
  | subject
  | district
  | territorial
  | precinct
  deriving BEq, DecidableEq, Repr

inductive ProposalSource where
  | federalParliamentaryParty
  | subjectParliamentaryParty
  | otherPoliticalParty
  | otherPublicAssociation
  | municipalRepresentativeBodyParty
  | other
  deriving BEq, DecidableEq, Repr

def proposalSourceAllowedByParagraph1 : ProposalSource → Bool
  | .federalParliamentaryParty
  | .subjectParliamentaryParty
  | .otherPoliticalParty
  | .otherPublicAssociation => true
  | .municipalRepresentativeBodyParty
  | .other => false

def article22Paragraph1Assessment (proposalSources : List ProposalSource) : Assessment :=
  if proposalSources.isEmpty then
    .unresolved
  else if proposalSources.all proposalSourceAllowedByParagraph1 then
    .satisfied
  else
    .violated

structure Paragraph2Case where
  commission : CommissionKind
  electionIsForLocalGovernment : Bool
  baseProposalSources : List ProposalSource
  municipalPartyProposalReceived : Option Bool
  municipalPartyProposalTakenIntoAccount : Option Bool
  deriving Repr

def article22Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  if !caseData.electionIsForLocalGovernment then
    .notApplicable
  else
    allRequired
      [ some (caseData.commission != .subject)
      , assessmentAsRequiredFact (article22Paragraph1Assessment caseData.baseProposalSources)
      , requiredWhen caseData.municipalPartyProposalReceived
          caseData.municipalPartyProposalTakenIntoAccount
      ]

/-! Article 22(3): early dissolution does not erase the proposal right of
electoral associations whose lists were admitted to mandate distribution in
the last convocation. The prescribed appointment procedures remain external
cross-references to Articles 23, 25, 26 and 27. -/

structure Paragraph3Case where
  relevantRepresentativeBodyDissolvedEarly : Option Bool
  partyListAdmittedInLastConvocation : Option Bool
  nominationRightPreserved : Option Bool
  applicableCrossReferencedAppointmentProcedureFollowed : Option Bool
  deriving Repr

def article22Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  match caseData.relevantRepresentativeBodyDissolvedEarly with
  | some false => .notApplicable
  | some true =>
      match caseData.partyListAdmittedInLastConvocation with
      | some false => .notApplicable
      | some true =>
          allRequired
            [ caseData.nominationRightPreserved
            , caseData.applicableCrossReferencedAppointmentProcedureFollowed
            ]
      | none => .unresolved
  | none => .unresolved

/-! Article 22(3.1): when a vacancy concerns a member originally appointed
on a political party's proposal, a timely replacement proposal belongs to
that same party. The statutory three-day boundary is represented explicitly. -/

structure Paragraph3_1Case where
  commissionMemberVacancyExists : Option Bool
  originalMemberWasAppointedOnPoliticalPartyProposal : Option Bool
  replacementCandidateProposedBySameParty : Option Bool
  proposalSubmittedAtLeastThreeDaysBeforeArticle29Deadline : Option Bool
  vacantSeatFilledAccordingToThatProposal : Option Bool
  deriving Repr

def article22Paragraph3_1Trigger (caseData : Paragraph3_1Case) : Option Bool :=
  andFact caseData.commissionMemberVacancyExists
    (andFact caseData.originalMemberWasAppointedOnPoliticalPartyProposal
      (andFact caseData.replacementCandidateProposedBySameParty
        caseData.proposalSubmittedAtLeastThreeDaysBeforeArticle29Deadline))

def article22Paragraph3_1Assessment (caseData : Paragraph3_1Case) : Assessment :=
  match article22Paragraph3_1Trigger caseData with
  | some true => assessmentOf caseData.vacantSeatFilledAccordingToThatProposal
  | some false => .notApplicable
  | none => .unresolved

/-! Article 22(3.2) is repealed. It remains in the structural inventory only
as a historical address and has no current executable prescription. -/

/-! Article 22(3.3): a party may seek early termination of a member appointed
on its proposal only by a reasoned submission accompanied by a replacement
candidate and approved by the competent permanent governing body. Several
statutory blackout periods prohibit filing. -/

structure Paragraph3_3Case where
  representationSubmitted : Bool
  memberWasAppointedOnThisPartyProposal : Option Bool
  representationIsReasoned : Option Bool
  replacementCandidateSubmittedTogether : Option Bool
  partyCompetentPermanentBodyApprovedBoth : Option Bool
  withinOneYearAfterAppointment : Option Bool
  withinLastYearOfCommissionTerm : Option Bool
  withinSixMonthsBeforeRelevantVotingDay : Option Bool
  duringRelevantElectionCampaign : Option Bool
  duringRelevantOtherElectionOrReferendumCampaign : Option Bool
  deriving Repr

def article22Paragraph3_3Assessment (caseData : Paragraph3_3Case) : Assessment :=
  if !caseData.representationSubmitted then
    .notApplicable
  else
    allRequired
      [ caseData.memberWasAppointedOnThisPartyProposal
      , caseData.representationIsReasoned
      , caseData.replacementCandidateSubmittedTogether
      , caseData.partyCompetentPermanentBodyApprovedBoth
      , negateFact caseData.withinOneYearAfterAppointment
      , negateFact caseData.withinLastYearOfCommissionTerm
      , negateFact caseData.withinSixMonthsBeforeRelevantVotingDay
      , negateFact caseData.duringRelevantElectionCampaign
      , negateFact caseData.duringRelevantOtherElectionOrReferendumCampaign
      ]

/-! Article 22(4): at most one voting member may be appointed on the proposal
of each political party, electoral association or other public association.
Several simultaneous candidates are prohibited unless Article 27(4) applies. -/

structure Paragraph4Case where
  appointingOrganizationIdsForVotingMembers : List String
  simultaneousCandidateProposalCount : Nat
  article27Paragraph4ExceptionApplies : Option Bool
  deriving Repr

def article22Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  allRequired
    [ some (decide caseData.appointingOrganizationIdsForVotingMembers.Nodup)
    , if caseData.simultaneousCandidateProposalCount ≤ 1 then
        some true
      else
        caseData.article27Paragraph4ExceptionApplies
    ]

/-! Article 22(5): public servants may not exceed one half of a covered
commission. The exception is limited to precinct commissions at isolated,
remote military-unit sites or outside the Russian Federation. -/

structure Paragraph5Case where
  commission : CommissionKind
  totalVotingMembers : Nat
  stateAndMunicipalServants : Nat
  specialMilitaryOrForeignPrecinctException : Option Bool
  deriving Repr

def article22Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  if caseData.commission != .precinct then
    assessmentOf (some
      (caseData.totalVotingMembers > 0 &&
        2 * caseData.stateAndMunicipalServants ≤ caseData.totalVotingMembers))
  else
    match caseData.specialMilitaryOrForeignPrecinctException with
    | some true => .notApplicable
    | some false =>
        assessmentOf (some
          (caseData.totalVotingMembers > 0 &&
            2 * caseData.stateAndMunicipalServants ≤ caseData.totalVotingMembers))
    | none => .unresolved

/-! Article 22(6): written consent of the Russian citizen appointed as a
commission member must be obtained by the appointing body. -/

structure Paragraph6Case where
  appointmentDecisionMade : Bool
  appointedPersonIsRussianCitizen : Option Bool
  writtenConsentObtainedBeforeAppointment : Option Bool
  deriving Repr

def article22Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  if !caseData.appointmentDecisionMade then
    .notApplicable
  else
    allRequired
      [ caseData.appointedPersonIsRussianCitizen
      , caseData.writtenConsentObtainedBeforeAppointment
      ]

/-! Article 22(6.1): the internal-affairs check requires both the commission's
representation and the appointing body's request, sent before appointment.
The resulting information covers convictions/prosecution and the specified
administrative responsibility. -/

structure Paragraph6_1Case where
  checkRequested : Bool
  commissionRepresentationSubmitted : Option Bool
  appointingBodyRequestSubmitted : Option Bool
  requestSubmittedBeforeAppointmentDecision : Option Bool
  informationOnConvictionOrCriminalProsecutionProvided : Option Bool
  informationOnUnexpungedOrUnremovedConvictionProvided : Option Bool
  informationOnElectionLawAdministrativeResponsibilityProvided : Option Bool
  informationOnAdministrativeResponsibilityUnderCoAP20_3Or20_29Provided : Option Bool
  deriving Repr

def article22Paragraph6_1Assessment (caseData : Paragraph6_1Case) : Assessment :=
  if !caseData.checkRequested then
    .notApplicable
  else
    allRequired
      [ caseData.commissionRepresentationSubmitted
      , caseData.appointingBodyRequestSubmitted
      , caseData.requestSubmittedBeforeAppointmentDecision
      , caseData.informationOnConvictionOrCriminalProsecutionProvided
      , caseData.informationOnUnexpungedOrUnremovedConvictionProvided
      , caseData.informationOnElectionLawAdministrativeResponsibilityProvided
      , caseData.informationOnAdministrativeResponsibilityUnderCoAP20_3Or20_29Provided
      ]

/-! Article 22(6.2): the justice-authority check has the same request and
timing preconditions and returns information on inclusion in the unified
register of persons involved in extremist or terrorist organizations. -/

structure Paragraph6_2Case where
  checkRequested : Bool
  commissionRepresentationSubmitted : Option Bool
  appointingBodyRequestSubmitted : Option Bool
  requestSubmittedBeforeAppointmentDecision : Option Bool
  informationOnUnifiedRegisterInclusionProvided : Option Bool
  deriving Repr

def article22Paragraph6_2Assessment (caseData : Paragraph6_2Case) : Assessment :=
  if !caseData.checkRequested then
    .notApplicable
  else
    allRequired
      [ caseData.commissionRepresentationSubmitted
      , caseData.appointingBodyRequestSubmitted
      , caseData.requestSubmittedBeforeAppointmentDecision
      , caseData.informationOnUnifiedRegisterInclusionProvided
      ]

/-! Article 22(7): failure/absence/non-formation triggers substitute
appointment. The CEC appoints the subject commission; a higher commission
appoints any other commission. -/

inductive AppointmentTarget where
  | subjectCommission
  | otherCommission
  deriving BEq, DecidableEq, Repr

inductive FallbackAppointingAuthority where
  | centralElectionCommission
  | higherCommission
  | other
  deriving BEq, DecidableEq, Repr

def expectedFallbackAuthority : AppointmentTarget → FallbackAppointingAuthority
  | .subjectCommission => .centralElectionCommission
  | .otherCommission => .higherCommission

structure Paragraph7Case where
  target : AppointmentTarget
  authorizedBodyFailedToAppointInTime : Option Bool
  authorizedPublicAuthorityAbsentOnTerritory : Option Bool
  commissionOrPartOfCommissionNotFormed : Option Bool
  fallbackAuthority : FallbackAppointingAuthority
  statutoryAppointmentRequirementsObserved : Option Bool
  deriving Repr

def article22Paragraph7Trigger (caseData : Paragraph7Case) : Option Bool :=
  orFact
    (orFact caseData.authorizedBodyFailedToAppointInTime
      caseData.authorizedPublicAuthorityAbsentOnTerritory)
    caseData.commissionOrPartOfCommissionNotFormed

def article22Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  match article22Paragraph7Trigger caseData with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ some (caseData.fallbackAuthority == expectedFallbackAuthority caseData.target)
        , caseData.statutoryAppointmentRequirementsObserved
        ]
  | none => .unresolved

/-! Article 22(8): the law sets both commission-formation and proposal-receipt
deadlines. The minimum proposal period is ten days for district commissions
and thirty days for all other commissions covered by this Article. -/

structure Paragraph8Case where
  commission : CommissionKind
  lawEstablishesFormationDeadline : Option Bool
  lawEstablishesProposalReceiptDeadline : Option Bool
  proposalReceiptPeriodDays : Nat
  deriving Repr

def article22MinimumProposalWindow (commission : CommissionKind) : Nat :=
  match commission with
  | .district => 10
  | .subject | .territorial | .precinct => 30

def article22Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  allRequired
    [ caseData.lawEstablishesFormationDeadline
    , caseData.lawEstablishesProposalReceiptDeadline
    , some (article22MinimumProposalWindow caseData.commission ≤
        caseData.proposalReceiptPeriodDays)
    ]

/-! Article 22(9): when a subject, territorial or precinct commission's term
expires during a campaign, its replacement is deferred until official
publication of results. The 30-day proposal window starts no earlier than
publication and ends within 60 days after publication; the new commission's
first meeting follows campaign end within ten days. -/

structure Paragraph9Case where
  commission : CommissionKind
  termExpiresDuringElectionOrReferendumCampaign : Option Bool
  newCompositionFormedBeforeOfficialResultsPublication : Option Bool
  proposalWindowIsThirtyDays : Option Bool
  proposalWindowStartsNoEarlierThanResultsPublication : Option Bool
  proposalWindowEndsWithinSixtyDaysAfterResultsPublication : Option Bool
  firstMeetingWithinTenDaysAfterCampaignEnd : Option Bool
  deriving Repr

def article22Paragraph9Assessment (caseData : Paragraph9Case) : Assessment :=
  if caseData.commission = .district then
    .notApplicable
  else
    match caseData.termExpiresDuringElectionOrReferendumCampaign with
    | some false => .notApplicable
    | some true =>
        allRequired
          [ negateFact caseData.newCompositionFormedBeforeOfficialResultsPublication
          , caseData.proposalWindowIsThirtyDays
          , caseData.proposalWindowStartsNoEarlierThanResultsPublication
          , caseData.proposalWindowEndsWithinSixtyDaysAfterResultsPublication
          , caseData.firstMeetingWithinTenDaysAfterCampaignEnd
          ]
    | none => .unresolved

/-! Legal force and source anchors. The repealed paragraph 3.2 has no current
force, but retains a historical anchor for structural completeness. -/

def provisionForces : Article22Provision → List PrescriptionForce
  | .p1 => [.procedure, .ground]
  | .p2 => [.procedure, .ground]
  | .p3 => [.ground, .procedure]
  | .p3_1 => [.duty, .procedure]
  | .p3_2 => []
  | .p3_3 => [.permission, .procedure, .prohibition]
  | .p4 => [.prohibition]
  | .p5 => [.prohibition, .exception]
  | .p6 => [.duty]
  | .p6_1 => [.procedure, .permission]
  | .p6_2 => [.procedure, .permission]
  | .p7 => [.power, .procedure]
  | .p8 => [.duty, .procedure]
  | .p9 => [.duty, .prohibition, .procedure]

def activeSemanticProvisionInventory : List Article22Provision :=
  semanticProvisionInventory.filter (fun provision => provision != .p3_2)

def provisionQuoteAnchor : Article22Provision → String
  | .p1 => "формируются на основе предложений политических партий"
  | .p2 => "по выборам в органы местного самоуправления"
  | .p3 => "в случае досрочного прекращения полномочий"
  | .p3_1 => "вакантное место замещается по представлению той же политической партии"
  | .p3_2 => "Утратил силу"
  | .p3_3 => "вправе внести ... мотивированное представление о досрочном прекращении полномочий"
  | .p4 => "не более одного члена комиссии"
  | .p5 => "не могут составлять более одной второй"
  | .p6 => "обязан получить письменное согласие"
  | .p6_1 => "представляют по ним сведения об осуждении"
  | .p6_2 => "единый реестр сведений о лицах"
  | .p7 => "состав ... назначается Центральной избирательной комиссией"
  | .p8 => "не менее 10 дней ... не менее 30 дней"
  | .p9 => "срок приема предложений ... составляет 30 дней"

theorem every_active_article22_provision_has_a_legal_force :
    activeSemanticProvisionInventory.all
      (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article22_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Transition note introduced by Federal Law No. 99-FZ of 15 May 2024.
The amended Article 22 applies to legal relations connected with elections
and referenda appointed after 15 May 2024. The cutoff is strict. -/

def article22RelationsAfterMay15_2024 (date : CivilDate) : Bool :=
  decide (2024 < date.year ||
    (date.year = 2024 &&
      (5 < date.month || (date.month = 5 && 15 < date.day))))

inductive Article22TransitionResult where
  | amendedWordingApplies
  | earlierWordingMustBeResolved
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def article22TransitionAssessment (appointmentDate : CivilDate) : Article22TransitionResult :=
  if !civilDateValid appointmentDate then
    .invalidAppointmentDate
  else if article22RelationsAfterMay15_2024 appointmentDate then
    .amendedWordingApplies
  else
    .earlierWordingMustBeResolved

/-! Proofs for exact numerical boundaries, procedural triggers and
the separation between current and repealed wording. -/

theorem article22_p5_exactly_half_public_servants_is_allowed :
    article22Paragraph5Assessment
      { commission := .territorial
        totalVotingMembers := 10
        stateAndMunicipalServants := 5
        specialMilitaryOrForeignPrecinctException := some false } = .satisfied := by
  decide

theorem article22_p5_more_than_half_public_servants_is_prohibited :
    article22Paragraph5Assessment
      { commission := .territorial
        totalVotingMembers := 10
        stateAndMunicipalServants := 6
        specialMilitaryOrForeignPrecinctException := some false } = .violated := by
  decide

theorem article22_p5_exception_is_limited_to_precinct_commissions :
    article22Paragraph5Assessment
      { commission := .territorial
        totalVotingMembers := 10
        stateAndMunicipalServants := 8
        specialMilitaryOrForeignPrecinctException := some true } = .violated ∧
    article22Paragraph5Assessment
      { commission := .precinct
        totalVotingMembers := 10
        stateAndMunicipalServants := 8
        specialMilitaryOrForeignPrecinctException := some true } = .notApplicable := by
  decide

theorem article22_p5_precinct_exception_does_not_change_other_commission_rules :
    article22Paragraph5Assessment
      { commission := .subject
        totalVotingMembers := 10
        stateAndMunicipalServants := 5
        specialMilitaryOrForeignPrecinctException := some true } = .satisfied ∧
    article22Paragraph5Assessment
      { commission := .territorial
        totalVotingMembers := 10
        stateAndMunicipalServants := 5
        specialMilitaryOrForeignPrecinctException := none } = .satisfied ∧
    article22Paragraph5Assessment
      { commission := .district
        totalVotingMembers := 10
        stateAndMunicipalServants := 6
        specialMilitaryOrForeignPrecinctException := some true } = .violated := by
  decide

theorem article22_p5_unknown_precinct_exception_remains_unresolved :
    article22Paragraph5Assessment
      { commission := .precinct
        totalVotingMembers := 10
        stateAndMunicipalServants := 4
        specialMilitaryOrForeignPrecinctException := none } = .unresolved := by
  rfl

theorem article22_p3_1_three_day_replacement_boundary_is_inclusive :
    article22Paragraph3_1Assessment
      { commissionMemberVacancyExists := some true
        originalMemberWasAppointedOnPoliticalPartyProposal := some true
        replacementCandidateProposedBySameParty := some true
        proposalSubmittedAtLeastThreeDaysBeforeArticle29Deadline := some true
        vacantSeatFilledAccordingToThatProposal := some true } = .satisfied ∧
    article22Paragraph3_1Assessment
      { commissionMemberVacancyExists := some true
        originalMemberWasAppointedOnPoliticalPartyProposal := some true
        replacementCandidateProposedBySameParty := some true
        proposalSubmittedAtLeastThreeDaysBeforeArticle29Deadline := some false
        vacantSeatFilledAccordingToThatProposal := some false } = .notApplicable := by
  decide

theorem article22_p3_3_replacement_candidate_is_mandatory_with_party_request :
    article22Paragraph3_3Assessment
      { representationSubmitted := true
        memberWasAppointedOnThisPartyProposal := some true
        representationIsReasoned := some true
        replacementCandidateSubmittedTogether := some false
        partyCompetentPermanentBodyApprovedBoth := some true
        withinOneYearAfterAppointment := some false
        withinLastYearOfCommissionTerm := some false
        withinSixMonthsBeforeRelevantVotingDay := some false
        duringRelevantElectionCampaign := some false
        duringRelevantOtherElectionOrReferendumCampaign := some false } = .violated := by
  rfl

theorem article22_p3_3_blackout_period_blocks_submission :
    article22Paragraph3_3Assessment
      { representationSubmitted := true
        memberWasAppointedOnThisPartyProposal := some true
        representationIsReasoned := some true
        replacementCandidateSubmittedTogether := some true
        partyCompetentPermanentBodyApprovedBoth := some true
        withinOneYearAfterAppointment := some true
        withinLastYearOfCommissionTerm := some false
        withinSixMonthsBeforeRelevantVotingDay := some false
        duringRelevantElectionCampaign := some false
        duringRelevantOtherElectionOrReferendumCampaign := some false } = .violated := by
  rfl

theorem article22_p4_duplicate_nominating_organization_is_prohibited :
    article22Paragraph4Assessment
      { appointingOrganizationIdsForVotingMembers := ["party-a", "party-b", "party-a"]
        simultaneousCandidateProposalCount := 1
        article27Paragraph4ExceptionApplies := none } = .violated := by
  decide

theorem article22_p4_multiple_candidates_need_article27_exception :
    article22Paragraph4Assessment
      { appointingOrganizationIdsForVotingMembers := ["party-a"]
        simultaneousCandidateProposalCount := 2
        article27Paragraph4ExceptionApplies := some false } = .violated ∧
    article22Paragraph4Assessment
      { appointingOrganizationIdsForVotingMembers := ["party-a"]
        simultaneousCandidateProposalCount := 2
        article27Paragraph4ExceptionApplies := some true } = .satisfied := by
  decide

theorem article22_p6_written_consent_is_required_for_appointment :
    article22Paragraph6Assessment
      { appointmentDecisionMade := true
        appointedPersonIsRussianCitizen := some true
        writtenConsentObtainedBeforeAppointment := some false } = .violated := by
  rfl

theorem article22_p7_subject_commission_fallback_belongs_to_cec :
    article22Paragraph7Assessment
      { target := .subjectCommission
        authorizedBodyFailedToAppointInTime := some true
        authorizedPublicAuthorityAbsentOnTerritory := some false
        commissionOrPartOfCommissionNotFormed := some false
        fallbackAuthority := .higherCommission
        statutoryAppointmentRequirementsObserved := some true } = .violated := by
  rfl

theorem article22_p7_other_commission_fallback_belongs_to_higher_commission :
    article22Paragraph7Assessment
      { target := .otherCommission
        authorizedBodyFailedToAppointInTime := some true
        authorizedPublicAuthorityAbsentOnTerritory := some false
        commissionOrPartOfCommissionNotFormed := some false
        fallbackAuthority := .higherCommission
        statutoryAppointmentRequirementsObserved := some true } = .satisfied := by
  rfl

theorem article22_p8_district_and_other_commission_windows_are_distinct :
    article22Paragraph8Assessment
      { commission := .district
        lawEstablishesFormationDeadline := some true
        lawEstablishesProposalReceiptDeadline := some true
        proposalReceiptPeriodDays := 10 } = .satisfied ∧
    article22Paragraph8Assessment
      { commission := .territorial
        lawEstablishesFormationDeadline := some true
        lawEstablishesProposalReceiptDeadline := some true
        proposalReceiptPeriodDays := 29 } = .violated ∧
    article22Paragraph8Assessment
      { commission := .territorial
        lawEstablishesFormationDeadline := some true
        lawEstablishesProposalReceiptDeadline := some true
        proposalReceiptPeriodDays := 30 } = .satisfied := by
  decide

theorem article22_p9_campaign_holdback_and_deadlines_are_all_required :
    article22Paragraph9Assessment
      { commission := .territorial
        termExpiresDuringElectionOrReferendumCampaign := some true
        newCompositionFormedBeforeOfficialResultsPublication := some false
        proposalWindowIsThirtyDays := some true
        proposalWindowStartsNoEarlierThanResultsPublication := some true
        proposalWindowEndsWithinSixtyDaysAfterResultsPublication := some true
        firstMeetingWithinTenDaysAfterCampaignEnd := some true } = .satisfied ∧
    article22Paragraph9Assessment
      { commission := .territorial
        termExpiresDuringElectionOrReferendumCampaign := some true
        newCompositionFormedBeforeOfficialResultsPublication := some false
        proposalWindowIsThirtyDays := some true
        proposalWindowStartsNoEarlierThanResultsPublication := some true
        proposalWindowEndsWithinSixtyDaysAfterResultsPublication := some false
        firstMeetingWithinTenDaysAfterCampaignEnd := some true } = .violated := by
  decide

theorem article22_transition_cutoff_is_strict :
    article22TransitionAssessment
      { year := 2024, month := 5, day := 15 } = .earlierWordingMustBeResolved ∧
    article22TransitionAssessment
      { year := 2024, month := 5, day := 16 } = .amendedWordingApplies := by
  decide

theorem article22_transition_rejects_invalid_calendar_date :
    article22TransitionAssessment
      { year := 2024, month := 2, day := 30 } = .invalidAppointmentDate := by
  decide

theorem article22_unknown_facts_remain_unresolved :
    article22Paragraph6Assessment
      { appointmentDecisionMade := true
        appointedPersonIsRussianCitizen := some true
        writtenConsentObtainedBeforeAppointment := none } = .unresolved := by
  rfl

theorem article22_repealed_paragraph_3_2_has_no_active_legal_force :
    provisionForces .p3_2 = [] ∧
    RFElectionLaw.article22Coverage.provisions.any
      (fun provision => provision.id == provisionId .p3_2 &&
        provision.status == .repealed) = true := by
  decide

end RFElectionLaw.Article22Semantics
