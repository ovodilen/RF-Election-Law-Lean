import RFElectionLaw.Article27
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 27 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 27:
https://www.consultant.ru/document/cons_doc_LAW_37119/c3bc08fafa63fc5fa26145ab3f99cc32d1645846/

Independent permitted-reference cross-check: GARANT:
https://base.garant.ru/184566/3e01a7fa47957b2f627d012fe630f5c6/

Two transition notes are modelled separately:
* Federal Law No. 184-FZ (29 May 2023) applies to election relations
  connected with elections appointed after 29 May 2023.
* Federal Law No. 130-FZ (2 May 2026) applies to election and referendum
  relations connected with events appointed after 2 May 2026.

The repository's base source remains a user-supplied HTTP export without TLS
authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article27Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- A conditional requirement remains inactive only on a known false trigger. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

inductive Article27Provision where
  | p1 | p1_1 | p1_2 | p1_2_1 | p1_3 | p2 | p3 | p3a | p3b | p3v
  | p3_1 | p3_2 | p4 | p5 | p5a | p5b | p5v | p5_1 | p5_2
  | p6 | p6a | p6b | p6v | p6g | p6d | p6e | p6zh | p6z | p6i
  | p6k | p6l | p6m | p6n | p7
  deriving BEq, DecidableEq, Repr

def provisionId : Article27Provision → String
  | .p1 => "article-27/paragraph-1"
  | .p1_1 => "article-27/paragraph-1.1"
  | .p1_2 => "article-27/paragraph-1.2"
  | .p1_2_1 => "article-27/paragraph-1.2-1"
  | .p1_3 => "article-27/paragraph-1.3"
  | .p2 => "article-27/paragraph-2"
  | .p3 => "article-27/paragraph-3"
  | .p3a => "article-27/paragraph-3.a"
  | .p3b => "article-27/paragraph-3.b"
  | .p3v => "article-27/paragraph-3.v"
  | .p3_1 => "article-27/paragraph-3.1"
  | .p3_2 => "article-27/paragraph-3.2"
  | .p4 => "article-27/paragraph-4"
  | .p5 => "article-27/paragraph-5"
  | .p5a => "article-27/paragraph-5.a"
  | .p5b => "article-27/paragraph-5.b"
  | .p5v => "article-27/paragraph-5.v"
  | .p5_1 => "article-27/paragraph-5.1"
  | .p5_2 => "article-27/paragraph-5.2"
  | .p6 => "article-27/paragraph-6"
  | .p6a => "article-27/paragraph-6.a"
  | .p6b => "article-27/paragraph-6.b"
  | .p6v => "article-27/paragraph-6.v"
  | .p6g => "article-27/paragraph-6.g"
  | .p6d => "article-27/paragraph-6.d"
  | .p6e => "article-27/paragraph-6.e"
  | .p6zh => "article-27/paragraph-6.zh"
  | .p6z => "article-27/paragraph-6.z"
  | .p6i => "article-27/paragraph-6.i"
  | .p6k => "article-27/paragraph-6.k"
  | .p6l => "article-27/paragraph-6.l"
  | .p6m => "article-27/paragraph-6.m"
  | .p6n => "article-27/paragraph-6.n"
  | .p7 => "article-27/paragraph-7"

def semanticProvisionInventory : List Article27Provision :=
  [.p1, .p1_1, .p1_2, .p1_2_1, .p1_3, .p2, .p3, .p3a, .p3b, .p3v,
   .p3_1, .p3_2, .p4, .p5, .p5a, .p5b, .p5v, .p5_1, .p5_2,
   .p6, .p6a, .p6b, .p6v, .p6g, .p6d, .p6e, .p6zh, .p6z, .p6i,
   .p6k, .p6l, .p6m, .p6n, .p7]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article27_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article27Coverage.expectedProvisionIds := by
  decide

theorem article27_structural_inventory_is_valid :
    RFElectionLaw.article27Coverage.valid = true := by
  decide

/-! Paragraph 1: the UIK performs voting/counting for precincts and combines
the local tasks of different election/referendum levels. Special precincts
formed under Article 19(2) are formed by the TIK. Subject commission may
delegate municipal organizing-commission powers to a UIK inside that
municipality. -/

structure Paragraph1Case where
  precinctCommissionFormed : Option Bool
  votingAndCountingTasksCovered : Option Bool
  combinesDifferentLevelCampaignPowers : Option Bool
  precinctFormedUnderArticle19Paragraph2 : Option Bool
  formedByTerritorialCommission : Option Bool
  municipalOrganizingPowersAssignedToUik : Bool
  decisionMadeBySubjectElectionCommission : Option Bool
  uikActsWithinMunicipalBoundaries : Option Bool
  deriving Repr

def article27Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [ caseData.precinctCommissionFormed
    , caseData.votingAndCountingTasksCovered
    , caseData.combinesDifferentLevelCampaignPowers
    , requiredWhen caseData.precinctFormedUnderArticle19Paragraph2
        caseData.formedByTerritorialCommission
    , assessmentAsRequiredFact
        (if caseData.municipalOrganizingPowersAssignedToUik then
          allRequired
            [ caseData.decisionMadeBySubjectElectionCommission
            , caseData.uikActsWithinMunicipalBoundaries
            ]
        else
          .satisfied)
    ]

/-! Paragraph 1.1: special precinct categories, the 15-day normal deadline
and one-day exceptional limit, TIK formation from the reserve, and the
special military-unit/ship/polar/shift-worker routes. -/

inductive SpecialUikSite where
  | remoteMilitaryUnit
  | hardToReachOrRemoteArea
  | shipAtSeaOnVotingDay
  | polarStation
  | shiftSettlement
  | temporaryStayPlace
  | votersWithoutRussianResidenceRegistration
  deriving BEq, DecidableEq, Repr

structure Paragraph1_1Case where
  site : SpecialUikSite
  precinctCommissionFormed : Bool
  formedByTerritorialCommissionFromReserve : Option Bool
  daysBeforeVoting : Nat
  exceptionalFormationCase : Bool
  formationByMilitaryUnitCommander : Option Bool
  militaryCompositionFromEligiblePersons : Option Bool
  lawAllowsFormationBySiteOfficials : Option Bool
  formationByShipPolarOrShiftOfficial : Option Bool
  formationFromShipPolarOrShiftPersonnel : Option Bool
  deriving Repr

def article27Paragraph1_1TimeAllowed (caseData : Paragraph1_1Case) : Bool :=
  if caseData.exceptionalFormationCase then
    1 ≤ caseData.daysBeforeVoting
  else
    15 ≤ caseData.daysBeforeVoting

def article27Paragraph1_1FormationRoute (caseData : Paragraph1_1Case) : Option Bool :=
  match caseData.site with
  | .remoteMilitaryUnit =>
      orFact
        (andFact (negateFact caseData.formationByMilitaryUnitCommander)
          caseData.formedByTerritorialCommissionFromReserve)
        (andFact caseData.formationByMilitaryUnitCommander
          caseData.militaryCompositionFromEligiblePersons)
  | .shipAtSeaOnVotingDay | .polarStation | .shiftSettlement =>
      orFact caseData.formedByTerritorialCommissionFromReserve
        (andFact caseData.lawAllowsFormationBySiteOfficials
          (andFact caseData.formationByShipPolarOrShiftOfficial
            caseData.formationFromShipPolarOrShiftPersonnel))
  | _ => caseData.formedByTerritorialCommissionFromReserve

def article27Paragraph1_1Assessment (caseData : Paragraph1_1Case) : Assessment :=
  if !caseData.precinctCommissionFormed then
    .notApplicable
  else
    allRequired
      [ article27Paragraph1_1FormationRoute caseData
      , some (article27Paragraph1_1TimeAllowed caseData)
      ]

/-! Paragraph 1.2: overseas UIK formation is delegated to a separate federal
law; the evaluator requires evidence that that external procedure and timing
were followed. -/

structure Paragraph1_2Case where
  overseasPrecinctExists : Bool
  formationAndTimingComplyWithSeparateFederalLaw : Option Bool
  deriving Repr

def article27Paragraph1_2Assessment (caseData : Paragraph1_2Case) : Assessment :=
  if caseData.overseasPrecinctExists then
    assessmentOf caseData.formationAndTimingComplyWithSeparateFederalLaw
  else
    .notApplicable

/-! Paragraph 1.2-1: the subject commission may form special UIKs for the
three specified voting routes, may include detention-facility employees, or
may assign those powers to another UIK. The creation/assignment is a
permission, not an unconditional formation duty. -/

structure Paragraph1_2_1Case where
  specialCommissionFormed : Bool
  powersAssignedToAnotherUik : Bool
  votingUnderArticle64Paragraph17 : Option Bool
  votingUnderArticle66Paragraph19 : Option Bool
  earlyVotingUnderArticle65Paragraph17 : Option Bool
  formedBySubjectElectionCommission : Option Bool
  detentionFacilityEmployeesIncluded : Bool
  deriving Repr

def article27Paragraph1_2_1Ground (caseData : Paragraph1_2_1Case) : Option Bool :=
  orFact caseData.votingUnderArticle64Paragraph17
    (orFact caseData.votingUnderArticle66Paragraph19
      caseData.earlyVotingUnderArticle65Paragraph17)

def article27Paragraph1_2_1Assessment (caseData : Paragraph1_2_1Case) : Assessment :=
  if !caseData.specialCommissionFormed && !caseData.powersAssignedToAnotherUik then
    .notApplicable
  else
    allRequired
      [ article27Paragraph1_2_1Ground caseData
      , requiredWhen (some caseData.specialCommissionFormed)
          caseData.formedBySubjectElectionCommission
      ]

/-! Paragraph 1.3: newly formed precincts after list correction have two
time routes. The proposal window remains 30 days in both routes. -/

structure Paragraph1_3Case where
  precinctCreatedByArticle19Paragraph2Or2_1Adjustment : Bool
  campaignOrReferendumCampaignActive : Option Bool
  daysFromAdjustmentDecision : Nat
  daysBeforeVoting : Nat
  proposalReceiptPeriodDays : Nat
  deriving Repr

def article27Paragraph1_3Assessment (caseData : Paragraph1_3Case) : Assessment :=
  if !caseData.precinctCreatedByArticle19Paragraph2Or2_1Adjustment then
    .notApplicable
  else
    allRequired
      [ match caseData.campaignOrReferendumCampaignActive with
        | some false => some (caseData.daysFromAdjustmentDecision ≤ 60)
        | some true => some (35 ≤ caseData.daysBeforeVoting)
        | none => none
      , some (caseData.proposalReceiptPeriodDays == 30)
      ]

/-! Paragraph 2: ordinary UIKs and special UIKs have different term regimes.
Ordinary terms are 1–5 years (five by default) and can extend during a
campaign the commission participates in. Special UIKs have a forming-
authority term and the statutory 10-day post-publication floor, appeal
route and early dissolution rule. -/

inductive UikFormationKind where
  | ordinaryUnderParagraph1
  | specialUnderParagraph1_1
  | overseasUnderParagraph1_2
  | specialUnderParagraph1_2_1
  deriving BEq, DecidableEq, Repr

structure Paragraph2Case where
  formationKind : UikFormationKind
  termYears : Nat
  subjectLawSetsNonDefaultOrdinaryTerm : Bool
  nearestElectionAppointmentWindow : Option Bool
  electionCampaignAtExpiry : Option Bool
  uikParticipatesInElectionCampaign : Option Bool
  referendumAppointedAndCampaignOngoingAtExpiry : Option Bool
  uikParticipatesInReferendumCampaign : Option Bool
  termExtendedUntilRelevantCampaignEnd : Option Bool
  specialTermSetByFormingAuthority : Option Bool
  daysAfterOfficialResultsPublication : Nat
  higherCommissionComplaintAboutVotingOrCountingReceived : Option Bool
  courtProceedingOnThoseFactsPending : Option Bool
  specialPrecinctResultAppealed : Option Bool
  decisionExecutedByUik : Option Bool
  powersCeasedDayAfterExecution : Option Bool
  precinctEliminatedFollowingListCorrection : Option Bool
  terminatedByTerritorialCommission : Option Bool
  deriving Repr

def article27OrdinaryExtensionTrigger (caseData : Paragraph2Case) : Option Bool :=
  orFact
    (orFact
      (andFact caseData.nearestElectionAppointmentWindow
        caseData.uikParticipatesInElectionCampaign)
      (andFact caseData.electionCampaignAtExpiry
        caseData.uikParticipatesInElectionCampaign))
    (andFact caseData.referendumAppointedAndCampaignOngoingAtExpiry
      caseData.uikParticipatesInReferendumCampaign)

def article27SpecialTenDayTrigger (caseData : Paragraph2Case) : Option Bool :=
  orFact
    (negateFact caseData.higherCommissionComplaintAboutVotingOrCountingReceived)
    (negateFact caseData.courtProceedingOnThoseFactsPending)

def article27SpecialAppealAssessment (caseData : Paragraph2Case) : Assessment :=
  match caseData.specialPrecinctResultAppealed with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ requiredWhen caseData.decisionExecutedByUik
            caseData.powersCeasedDayAfterExecution
        ]
  | none => .unresolved

def article27Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  match caseData.formationKind with
  | .ordinaryUnderParagraph1 =>
      allRequired
        [ some (1 ≤ caseData.termYears && caseData.termYears ≤ 5)
        , if caseData.subjectLawSetsNonDefaultOrdinaryTerm then
            some (caseData.termYears != 5)
          else
            some (caseData.termYears == 5)
        , requiredWhen (article27OrdinaryExtensionTrigger caseData)
            caseData.termExtendedUntilRelevantCampaignEnd
        ]
  | .specialUnderParagraph1_1 | .overseasUnderParagraph1_2
  | .specialUnderParagraph1_2_1 =>
      allRequired
        [ caseData.specialTermSetByFormingAuthority
        , match article27SpecialTenDayTrigger caseData with
          | some true => some (10 ≤ caseData.daysAfterOfficialResultsPublication)
          | some false => some true
          | none => none
        , assessmentAsRequiredFact (article27SpecialAppealAssessment caseData)
        , requiredWhen caseData.precinctEliminatedFollowingListCorrection
            caseData.terminatedByTerritorialCommission
        ]

/-! Paragraph 3: the three statutory bands intentionally preserve the exact
textual boundary overlaps. "До 1001" is modelled as strictly fewer than
1001; "от 1001 до 2001" is inclusive; "более 2000" begins at 2001. -/

structure Paragraph3Case where
  registeredVoters : Nat
  appointedDecidingVoteMembers : Nat
  deriving Repr

def article27Paragraph3aAllowed (caseData : Paragraph3Case) : Bool :=
  caseData.registeredVoters < 1001 &&
    3 ≤ caseData.appointedDecidingVoteMembers &&
    caseData.appointedDecidingVoteMembers ≤ 9

def article27Paragraph3bAllowed (caseData : Paragraph3Case) : Bool :=
  1001 ≤ caseData.registeredVoters &&
    caseData.registeredVoters ≤ 2001 &&
    7 ≤ caseData.appointedDecidingVoteMembers &&
    caseData.appointedDecidingVoteMembers ≤ 12

def article27Paragraph3vAllowed (caseData : Paragraph3Case) : Bool :=
  2000 < caseData.registeredVoters &&
    7 ≤ caseData.appointedDecidingVoteMembers &&
    caseData.appointedDecidingVoteMembers ≤ 16

def article27Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  if article27Paragraph3aAllowed caseData ||
      article27Paragraph3bAllowed caseData ||
      article27Paragraph3vAllowed caseData then
    .satisfied
  else
    .violated

/-! Paragraph 3.1: on combined voting days, up to four additional members
may be added from the reserve. Their term, appeal extension and compensation
are separately represented. -/

structure Paragraph3_1Case where
  votingDaysForDifferentLevelsCombined : Bool
  additionalMembersAppointedFromReserve : Nat
  appointmentAuthorizedByTerritorialCommission : Option Bool
  temporaryTermSetByTerritorialCommission : Option Bool
  daysAfterResultsUntilTemporaryTermExpires : Nat
  higherCommissionComplaintReceived : Option Bool
  courtProceedingOnVotingOrCountingFactsPending : Option Bool
  votingOutcomeAppealed : Option Bool
  higherCommissionDecisionAdopted : Option Bool
  uikExecutedDecision : Option Bool
  temporaryMembersRemainUntilStatutoryEndpoint : Option Bool
  additionalRemunerationPaid : Option Bool
  memberReleasedFromMainWork : Option Bool
  compensationForReleasedWorkPaid : Option Bool
  deriving Repr

def article27Paragraph3_1Assessment (caseData : Paragraph3_1Case) : Assessment :=
  if !caseData.votingDaysForDifferentLevelsCombined then
    .notApplicable
  else
    allRequired
      [ some (caseData.additionalMembersAppointedFromReserve ≤ 4)
      , requiredWhen (some (caseData.additionalMembersAppointedFromReserve > 0))
          caseData.appointmentAuthorizedByTerritorialCommission
      , requiredWhen (some (caseData.additionalMembersAppointedFromReserve > 0))
          caseData.temporaryTermSetByTerritorialCommission
      , match
          (orFact (negateFact caseData.higherCommissionComplaintReceived)
            (negateFact caseData.courtProceedingOnVotingOrCountingFactsPending)) with
        | some true => some (10 ≤ caseData.daysAfterResultsUntilTemporaryTermExpires)
        | some false => some true
        | none => none
      , requiredWhen caseData.votingOutcomeAppealed caseData.higherCommissionDecisionAdopted
      , requiredWhen caseData.higherCommissionDecisionAdopted
          caseData.temporaryMembersRemainUntilStatutoryEndpoint
      , requiredWhen (some (caseData.additionalMembersAppointedFromReserve > 0))
          caseData.additionalRemunerationPaid
      , requiredWhen (andFact (some (caseData.additionalMembersAppointedFromReserve > 0))
          caseData.memberReleasedFromMainWork) caseData.compensationForReleasedWorkPaid
      ]

/-! Paragraph 3.2: overseas precincts with more than 3000 registered voters
are exempt from the maximum count in paragraph 3(c); the lower bound still
applies. -/

structure Paragraph3_2Case where
  precinctIsOutsideRussianFederation : Bool
  registeredVoters : Nat
  appointedDecidingVoteMembers : Nat
  deriving Repr

def article27Paragraph3_2Assessment (caseData : Paragraph3_2Case) : Assessment :=
  if !caseData.precinctIsOutsideRussianFederation ||
      caseData.registeredVoters ≤ 3000 then
    .notApplicable
  else
    assessmentOf (some (7 ≤ caseData.appointedDecidingVoteMembers))

/-! Paragraph 4: candidate proposals come from Article 22(2), municipal
representative bodies and voter assemblies by residence/work/service/study.
There is no statutory numerical cap on the number of submitted proposals. -/

structure Paragraph4Case where
  article22Paragraph2ProposalSourcesApplied : Option Bool
  municipalRepresentativeBodyProposalsConsidered : Option Bool
  voterAssemblyProposalsConsidered : Option Bool
  submittedProposalCount : Nat
  statutoryProposalCountCapApplied : Option Bool
  deriving Repr

def article27Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  allRequired
    [ caseData.article22Paragraph2ProposalSourcesApplied
    , caseData.municipalRepresentativeBodyProposalsConsidered
    , caseData.voterAssemblyProposalsConsidered
    , requiredWhen (some (caseData.submittedProposalCount > 0))
        (negateFact caseData.statutoryProposalCountCapApplied)
    ]

/-! Paragraph 5: at least half the total UIK membership is appointed on
qualifying federal, regional or municipal party/association proposals. -/

structure Paragraph5Case where
  totalMembers : Nat
  membersAppointedOnEligibleProposals : Nat
  deriving Repr

def article27Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  assessmentOf (some
    (caseData.totalMembers > 0 &&
      2 * caseData.membersAppointedOnEligibleProposals ≥ caseData.totalMembers))

structure Paragraph5aCase where
  nominationUsedForMandatoryShare : Bool
  federalPartyListAdmittedToDumaMandateDistribution : Option Bool
  deriving Repr

def article27Paragraph5aAssessment (caseData : Paragraph5aCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.federalPartyListAdmittedToDumaMandateDistribution
  else
    .notApplicable

structure Paragraph5bCase where
  nominationUsedForMandatoryShare : Bool
  regionalPartyListAdmittedToSubjectLegislatureMandateDistribution : Option Bool
  deriving Repr

def article27Paragraph5bAssessment (caseData : Paragraph5bCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.regionalPartyListAdmittedToSubjectLegislatureMandateDistribution
  else
    .notApplicable

structure Paragraph5vCase where
  nominationUsedForMandatoryShare : Bool
  municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution : Option Bool
  deriving Repr

def article27Paragraph5vAssessment (caseData : Paragraph5vCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution
  else
    .notApplicable

/-! Paragraph 5.1: unappointed candidates from paragraph 4 proposals are
placed into the UIK composition reserve. The subject commission maintains
the reserve, or delegates it to TIK, under the procedure set by CEC. -/

structure Paragraph5_1Case where
  candidateProposedUnderParagraph4 : Bool
  candidateNotAppointed : Bool
  reserveFormationBySubjectCommissionOrAuthorizedTik : Option Bool
  cecReserveProcedureFollowed : Option Bool
  deriving Repr

def article27Paragraph5_1Assessment (caseData : Paragraph5_1Case) : Assessment :=
  if !caseData.candidateProposedUnderParagraph4 || !caseData.candidateNotAppointed then
    .notApplicable
  else
    allRequired
      [ caseData.reserveFormationBySubjectCommissionOrAuthorizedTik
      , caseData.cecReserveProcedureFollowed
      ]

/-! Paragraph 5.2: TIK issues deciding-vote UIK members certificates in the
form established by the CEC. -/

structure Paragraph5_2Case where
  decidingVoteUikMemberExists : Bool
  certificateIssuedByTerritorialCommission : Option Bool
  certificateUsesCecApprovedForm : Option Bool
  deriving Repr

def article27Paragraph5_2Assessment (caseData : Paragraph5_2Case) : Assessment :=
  if !caseData.decidingVoteUikMemberExists then
    .notApplicable
  else
    allRequired
      [ caseData.certificateIssuedByTerritorialCommission
      , caseData.certificateUsesCecApprovedForm
      ]

/-! Paragraph 6(a)-(n): each substantive duty has its own evaluator. Repealed
subpoints (e) and (l) are retained only in the historical inventory. -/

structure Paragraph6aCase where
  addressAndTelephonePublished : Option Bool
  commissionWorkingHoursPublished : Option Bool
  votingDayTimeAndPlacePublished : Option Bool
  deriving Repr

def article27Paragraph6aAssessment (caseData : Paragraph6aCase) : Assessment :=
  allRequired
    [ caseData.addressAndTelephonePublished
    , caseData.commissionWorkingHoursPublished
    , caseData.votingDayTimeAndPlacePublished
    ]

structure Paragraph6bCase where
  voterAndReferendumListsUpdated : Option Bool
  votersGivenOpportunityToReviewLists : Option Bool
  errorAndInaccuracyApplicationsConsidered : Option Bool
  listChangesMadeWhereGrounded : Option Bool
  deriving Repr

def article27Paragraph6bAssessment (caseData : Paragraph6bCase) : Assessment :=
  allRequired
    [ caseData.voterAndReferendumListsUpdated
    , caseData.votersGivenOpportunityToReviewLists
    , caseData.errorAndInaccuracyApplicationsConsidered
    , caseData.listChangesMadeWhereGrounded
    ]

structure Paragraph6vCase where
  votingPremisesPrepared : Option Bool
  ballotBoxesPrepared : Option Bool
  otherEquipmentPrepared : Option Bool
  deriving Repr

def article27Paragraph6vAssessment (caseData : Paragraph6vCase) : Assessment :=
  allRequired
    [ caseData.votingPremisesPrepared
    , caseData.ballotBoxesPrepared
    , caseData.otherEquipmentPrepared
    ]

structure Paragraph6gCase where
  registeredCandidatesInformationProvided : Option Bool
  registeredAssociationsInformationProvided : Option Bool
  referendumQuestionInformationProvided : Option Bool
  informationBasedOnHigherCommissionData : Option Bool
  deriving Repr

def article27Paragraph6gAssessment (caseData : Paragraph6gCase) : Assessment :=
  allRequired
    [ caseData.registeredCandidatesInformationProvided
    , caseData.registeredAssociationsInformationProvided
    , caseData.referendumQuestionInformationProvided
    , caseData.informationBasedOnHigherCommissionData
    ]

structure Paragraph6dCase where
  campaignOrderComplianceControlled : Option Bool
  deriving Repr

def article27Paragraph6dAssessment (caseData : Paragraph6dCase) : Assessment :=
  assessmentOf caseData.campaignOrderComplianceControlled

structure Paragraph6zhCase where
  votingOnVotingDayOrganized : Option Bool
  earlyVotingApplicable : Option Bool
  earlyVotingOrganized : Option Bool
  deriving Repr

def article27Paragraph6zhAssessment (caseData : Paragraph6zhCase) : Assessment :=
  allRequired
    [ caseData.votingOnVotingDayOrganized
    , requiredWhen caseData.earlyVotingApplicable caseData.earlyVotingOrganized
    ]

structure Paragraph6zCase where
  votesCounted : Option Bool
  precinctVotingOutcomeEstablished : Option Bool
  protocolPrepared : Option Bool
  protocolTransferredToTerritorialCommission : Option Bool
  deriving Repr

def article27Paragraph6zAssessment (caseData : Paragraph6zCase) : Assessment :=
  allRequired
    [ caseData.votesCounted
    , caseData.precinctVotingOutcomeEstablished
    , caseData.protocolPrepared
    , caseData.protocolTransferredToTerritorialCommission
    ]

structure Paragraph6iCase where
  votingResultsAnnounced : Option Bool
  certifiedProtocolCopiesIssuedToObservers : Option Bool
  deriving Repr

def article27Paragraph6iAssessment (caseData : Paragraph6iCase) : Assessment :=
  allRequired
    [ caseData.votingResultsAnnounced
    , caseData.certifiedProtocolCopiesIssuedToObservers
    ]

structure Paragraph6kCase where
  complaintReceived : Bool
  complaintWithinUikCompetence : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article27Paragraph6kAssessment (caseData : Paragraph6kCase) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match assessmentOf caseData.complaintWithinUikCompetence with
    | .satisfied => allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

structure Paragraph6mCase where
  electionAndReferendumDocumentsStored : Option Bool
  relevantDocumentsTransferredToHigherCommission : Option Bool
  deriving Repr

def article27Paragraph6mAssessment (caseData : Paragraph6mCase) : Assessment :=
  allRequired
    [ caseData.electionAndReferendumDocumentsStored
    , caseData.relevantDocumentsTransferredToHigherCommission
    ]

structure Paragraph6nCase where
  residualPowerExercised : Bool
  legalBasisInApplicableLaw : Option Bool
  deriving Repr

def article27Paragraph6nAssessment (caseData : Paragraph6nCase) : Assessment :=
  if caseData.residualPowerExercised then
    assessmentOf caseData.legalBasisInApplicableLaw
  else
    .notApplicable

/-! Paragraph 7: where a UIK is vested with municipal organizing-commission
powers, it performs the eleven special territorial-commission powers from
Article 26(9.1). The evaluator accepts that external bundle as a single
evidence-backed fact; Article 26(9.1) owns the detailed decomposition. -/

structure Paragraph7Case where
  municipalOrganizingCommissionPowersAssignedToUik : Bool
  article26Paragraph9_1PowersPerformed : Option Bool
  deriving Repr

def article27Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  if caseData.municipalOrganizingCommissionPowersAssignedToUik then
    assessmentOf caseData.article26Paragraph9_1PowersPerformed
  else
    .notApplicable

/-! Parent aggregate: Article 27(6) has eleven active subpoints after the
repealed (e) and (l) are removed. A missing subpoint cannot be mistaken for
a completed statutory checklist. -/

def article27Paragraph6Assessment (subpointAssessments : List Assessment) : Assessment :=
  if subpointAssessments.length != 11 then
    .unresolved
  else
    allRequired (subpointAssessments.map assessmentAsRequiredFact)

/-! Legal force and source anchors. The repealed subpoints (e) and (l) have
no current legal force. -/

def provisionForces : Article27Provision → List PrescriptionForce
  | .p1 => [.duty, .procedure, .permission]
  | .p1_1 => [.permission, .procedure, .exception]
  | .p1_2 => [.delegation, .procedure]
  | .p1_2_1 => [.permission, .procedure]
  | .p1_3 => [.procedure, .duty]
  | .p2 => [.procedure, .exception]
  | .p3 => [.procedure]
  | .p3a | .p3b | .p3v => [.ground]
  | .p3_1 => [.permission, .procedure]
  | .p3_2 => [.exception]
  | .p4 => [.procedure]
  | .p5 => [.duty, .procedure]
  | .p5a | .p5b | .p5v => [.ground]
  | .p5_1 => [.procedure, .duty]
  | .p5_2 => [.duty]
  | .p6 => [.delegation]
  | .p6a | .p6b | .p6v | .p6g | .p6d | .p6zh | .p6z | .p6i | .p6k | .p6m => [.duty]
  | .p6e | .p6l => []
  | .p6n => [.delegation]
  | .p7 => [.delegation]

def activeSemanticProvisionInventory : List Article27Provision :=
  semanticProvisionInventory.filter
    (fun provision => provision != .p6e && provision != .p6l)

def provisionQuoteAnchor : Article27Provision → String
  | .p1 => "формируются участковые комиссии"
  | .p1_1 => "формируется территориальной комиссией из резерва составов"
  | .p1_2 => "за пределами территории Российской Федерации"
  | .p1_2_1 => "могут быть сформированы специальные участковые комиссии"
  | .p1_3 => "в течение 60 дней ... не позднее чем за 35 дней"
  | .p2 => "составляет пять лет"
  | .p3 => "определяется ... в следующих пределах"
  | .p3a => "до 1001 избирателя - 3 - 9 членов"
  | .p3b => "от 1001 до 2001 избирателя - 7 - 12 членов"
  | .p3v => "более 2000 избирателей - 7 - 16 членов"
  | .p3_1 => "может быть увеличено, но не более чем на четыре"
  | .p3_2 => "более 3000 избирателей"
  | .p4 => "Количество вносимых предложений не ограничивается"
  | .p5 => "не менее одной второй от общего числа членов"
  | .p5a => "федеральные списки кандидатов ... Государственной Думе"
  | .p5b => "списки кандидатов ... законодательном органе субъекта"
  | .p5v => "списки кандидатов ... представительном органе муниципального образования"
  | .p5_1 => "кандидатуры ... но не назначенные членами комиссии, зачисляются в резерв"
  | .p5_2 => "территориальная комиссия выдает удостоверения"
  | .p6 => "Участковая комиссия:"
  | .p6a => "информирует население об адресе и о номере телефона"
  | .p6b => "уточняет список избирателей"
  | .p6v => "обеспечивает подготовку помещений для голосования"
  | .p6g => "обеспечивает информирование избирателей о зарегистрированных кандидатах"
  | .p6d => "контролирует ... порядок проведения предвыборной агитации"
  | .p6e => "утратил силу"
  | .p6zh => "организует ... голосование ... а также досрочное голосование"
  | .p6z => "проводит подсчет голосов, устанавливает итоги голосования"
  | .p6i => "объявляет итоги голосования ... выдает заверенные копии протокола"
  | .p6k => "рассматривает ... жалобы ... принимает ... мотивированные решения"
  | .p6l => "утратил силу"
  | .p6m => "обеспечивает хранение и передачу ... документов"
  | .p6n => "осуществляет иные полномочия"
  | .p7 => "осуществляет полномочия территориальной избирательной комиссии"

theorem every_active_article27_provision_has_a_legal_force :
    activeSemanticProvisionInventory.all
      (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article27_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Transition notes are independent: the 2023 note explicitly names
elections only; the 2026 note explicitly names elections and referenda. -/

inductive Article27TransitionEvent where
  | election
  | referendum
  deriving BEq, DecidableEq, Repr

inductive Article27TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | noteDoesNotSpecifyReferendum
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

structure Article27TransitionAssessment where
  amendment184 : Article27TransitionResult
  amendment130 : Article27TransitionResult
  deriving BEq, DecidableEq, Repr

def article27ElectionAppointedAfterMay29_2023 (date : CivilDate) : Bool :=
  decide (2023 < date.year ||
    (date.year = 2023 &&
      (5 < date.month || (date.month = 5 && 29 < date.day))))

def article27AppointedAfterMay2_2026 (date : CivilDate) : Bool :=
  decide (2026 < date.year ||
    (date.year = 2026 &&
      (5 < date.month || (date.month = 5 && 2 < date.day))))

def article27TransitionAssessment
    (event : Article27TransitionEvent) (date : CivilDate) :
    Article27TransitionAssessment :=
  if !civilDateValid date then
    { amendment184 := .invalidAppointmentDate
      amendment130 := .invalidAppointmentDate }
  else
    { amendment184 :=
        match event with
        | .election =>
            if article27ElectionAppointedAfterMay29_2023 date then
              .currentWordingApplies
            else
              .earlierWordingMustBeResolved
        | .referendum => .noteDoesNotSpecifyReferendum
      amendment130 :=
        if article27AppointedAfterMay2_2026 date then
          .currentWordingApplies
        else
          .earlierWordingMustBeResolved }

/-! Boundary proofs: statutory voter ranges including the 1001/2001 overlap,
special precinct timing, the five-year/subject-law term range, the special
10-day minimum, four-member increase, and two independent transitions. -/

theorem article27_p3_under_1001_boundary :
    article27Paragraph3Assessment
      { registeredVoters := 1000, appointedDecidingVoteMembers := 9 } = .satisfied ∧
    article27Paragraph3Assessment
      { registeredVoters := 1001, appointedDecidingVoteMembers := 7 } = .satisfied := by
  decide

theorem article27_p3_2001_overlap_is_preserved :
    article27Paragraph3bAllowed
      { registeredVoters := 2001, appointedDecidingVoteMembers := 12 } = true ∧
    article27Paragraph3vAllowed
      { registeredVoters := 2001, appointedDecidingVoteMembers := 16 } = true := by
  decide

theorem article27_p3_1_overlap_at_1001_is_not_created :
    article27Paragraph3aAllowed
      { registeredVoters := 1001, appointedDecidingVoteMembers := 9 } = false := by
  decide

theorem article27_p1_1_normal_and_exceptional_deadlines_are_distinct :
    article27Paragraph1_1TimeAllowed
      { site := .hardToReachOrRemoteArea
        precinctCommissionFormed := true
        formedByTerritorialCommissionFromReserve := some true
        daysBeforeVoting := 15
        exceptionalFormationCase := false
        formationByMilitaryUnitCommander := none
        militaryCompositionFromEligiblePersons := none
        lawAllowsFormationBySiteOfficials := none
        formationByShipPolarOrShiftOfficial := none
        formationFromShipPolarOrShiftPersonnel := none } = true ∧
    article27Paragraph1_1TimeAllowed
      { site := .hardToReachOrRemoteArea
        precinctCommissionFormed := true
        formedByTerritorialCommissionFromReserve := some true
        daysBeforeVoting := 0
        exceptionalFormationCase := true
        formationByMilitaryUnitCommander := none
        militaryCompositionFromEligiblePersons := none
        lawAllowsFormationBySiteOfficials := none
        formationByShipPolarOrShiftOfficial := none
        formationFromShipPolarOrShiftPersonnel := none } = false ∧
    article27Paragraph1_1TimeAllowed
      { site := .hardToReachOrRemoteArea
        precinctCommissionFormed := true
        formedByTerritorialCommissionFromReserve := some true
        daysBeforeVoting := 1
        exceptionalFormationCase := true
        formationByMilitaryUnitCommander := none
        militaryCompositionFromEligiblePersons := none
        lawAllowsFormationBySiteOfficials := none
        formationByShipPolarOrShiftOfficial := none
        formationFromShipPolarOrShiftPersonnel := none } = true ∧
    article27Paragraph1_1TimeAllowed
      { site := .hardToReachOrRemoteArea
        precinctCommissionFormed := true
        formedByTerritorialCommissionFromReserve := some true
        daysBeforeVoting := 2
        exceptionalFormationCase := true
        formationByMilitaryUnitCommander := none
        militaryCompositionFromEligiblePersons := none
        lawAllowsFormationBySiteOfficials := none
        formationByShipPolarOrShiftOfficial := none
        formationFromShipPolarOrShiftPersonnel := none } = true := by
  decide

theorem article27_p2_term_range_is_one_to_five_years :
    article27Paragraph2Assessment
      { formationKind := .ordinaryUnderParagraph1
        termYears := 1
        subjectLawSetsNonDefaultOrdinaryTerm := true
        nearestElectionAppointmentWindow := some false
        electionCampaignAtExpiry := some false
        uikParticipatesInElectionCampaign := some true
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        uikParticipatesInReferendumCampaign := some true
        termExtendedUntilRelevantCampaignEnd := none
        specialTermSetByFormingAuthority := none
        daysAfterOfficialResultsPublication := 0
        higherCommissionComplaintAboutVotingOrCountingReceived := none
        courtProceedingOnThoseFactsPending := none
        specialPrecinctResultAppealed := none
        decisionExecutedByUik := none
        powersCeasedDayAfterExecution := none
        precinctEliminatedFollowingListCorrection := none
        terminatedByTerritorialCommission := none } = .satisfied ∧
    article27Paragraph2Assessment
      { formationKind := .ordinaryUnderParagraph1
        termYears := 0
        subjectLawSetsNonDefaultOrdinaryTerm := true
        nearestElectionAppointmentWindow := some false
        electionCampaignAtExpiry := some false
        uikParticipatesInElectionCampaign := some false
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        uikParticipatesInReferendumCampaign := some false
        termExtendedUntilRelevantCampaignEnd := none
        specialTermSetByFormingAuthority := none
        daysAfterOfficialResultsPublication := 0
        higherCommissionComplaintAboutVotingOrCountingReceived := none
        courtProceedingOnThoseFactsPending := none
        specialPrecinctResultAppealed := none
        decisionExecutedByUik := none
        powersCeasedDayAfterExecution := none
        precinctEliminatedFollowingListCorrection := none
        terminatedByTerritorialCommission := none } = .violated := by
  decide

theorem article27_p2_special_uik_requires_ten_day_minimum_when_triggered :
    article27Paragraph2Assessment
      { formationKind := .specialUnderParagraph1_1
        termYears := 0
        subjectLawSetsNonDefaultOrdinaryTerm := false
        nearestElectionAppointmentWindow := none
        electionCampaignAtExpiry := none
        uikParticipatesInElectionCampaign := none
        referendumAppointedAndCampaignOngoingAtExpiry := none
        uikParticipatesInReferendumCampaign := none
        termExtendedUntilRelevantCampaignEnd := none
        specialTermSetByFormingAuthority := some true
        daysAfterOfficialResultsPublication := 9
        higherCommissionComplaintAboutVotingOrCountingReceived := some false
        courtProceedingOnThoseFactsPending := some false
        specialPrecinctResultAppealed := some false
        decisionExecutedByUik := none
        powersCeasedDayAfterExecution := none
        precinctEliminatedFollowingListCorrection := some false
        terminatedByTerritorialCommission := none } = .violated := by
  rfl

theorem article27_p3_1_additional_members_are_capped_at_four :
    article27AdditionalMembersAllowed 4 = true ∧
    article27AdditionalMembersAllowed 5 = false := by
  decide

theorem article27_p3_2_overseas_large_precinct_exempts_maximum :
    article27Paragraph3_2Assessment
      { precinctIsOutsideRussianFederation := true
        registeredVoters := 3001
        appointedDecidingVoteMembers := 18 } = .satisfied ∧
    article27Paragraph3_2Assessment
      { precinctIsOutsideRussianFederation := false
        registeredVoters := 3001
        appointedDecidingVoteMembers := 18 } = .notApplicable := by
  decide

theorem article27_p5_half_of_uik_members_is_inclusive :
    article27Paragraph5Assessment
      { totalMembers := 10, membersAppointedOnEligibleProposals := 5 } = .satisfied ∧
    article27Paragraph5Assessment
      { totalMembers := 10, membersAppointedOnEligibleProposals := 4 } = .violated := by
  decide

theorem article27_p6_requires_eleven_active_subpoint_assessments :
    article27Paragraph6Assessment
      [.satisfied, .satisfied, .satisfied, .satisfied, .satisfied, .satisfied,
       .satisfied, .satisfied, .satisfied, .satisfied, .satisfied] = .satisfied ∧
    article27Paragraph6Assessment [.satisfied, .satisfied] = .unresolved := by
  decide

theorem article27_p6_repealed_e_and_l_have_no_current_force :
    provisionForces .p6e = [] ∧ provisionForces .p6l = [] ∧
    RFElectionLaw.article27Coverage.provisions.all
      (fun provision =>
        if provision.id == provisionId .p6e || provision.id == provisionId .p6l then
          provision.status == .repealed
        else
          true) = true := by
  decide

theorem article27_p7_municipal_tik_powers_are_conditional :
    article27Paragraph7Assessment
      { municipalOrganizingCommissionPowersAssignedToUik := false
        article26Paragraph9_1PowersPerformed := none } = .notApplicable ∧
    article27Paragraph7Assessment
      { municipalOrganizingCommissionPowersAssignedToUik := true
        article26Paragraph9_1PowersPerformed := some false } = .violated := by
  decide

theorem article27_transition_notes_are_independent :
    (article27TransitionAssessment .election
      { year := 2023, month := 5, day := 30 }).amendment184 =
        .currentWordingApplies ∧
    (article27TransitionAssessment .referendum
      { year := 2023, month := 5, day := 30 }).amendment184 =
        .noteDoesNotSpecifyReferendum ∧
    (article27TransitionAssessment .referendum
      { year := 2026, month := 5, day := 3 }).amendment130 =
        .currentWordingApplies := by
  decide

theorem article27_transition_rejects_invalid_date :
    article27TransitionAssessment .election
      { year := 2026, month := 2, day := 30 } =
        { amendment184 := .invalidAppointmentDate
          amendment130 := .invalidAppointmentDate } := by
  decide

theorem article27_unknown_special_site_deadline_remains_unresolved :
    article27Paragraph1_1Assessment
      { site := .hardToReachOrRemoteArea
        precinctCommissionFormed := true
        formedByTerritorialCommissionFromReserve := none
        daysBeforeVoting := 15
        exceptionalFormationCase := false
        formationByMilitaryUnitCommander := none
        militaryCompositionFromEligiblePersons := none
        lawAllowsFormationBySiteOfficials := none
        formationByShipPolarOrShiftOfficial := none
        formationFromShipPolarOrShiftPersonnel := none } = .unresolved := by
  rfl

end RFElectionLaw.Article27Semantics
