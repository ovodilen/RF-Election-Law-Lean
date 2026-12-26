import RFElectionLaw.Article23
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 23 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 23:
https://www.consultant.ru/document/cons_doc_LAW_37119/cf83a01318313ef3b5cd5dbd48b79003883918b5/

The transition note says the wording introduced by Federal Law No. 184-FZ
of 29 May 2023 applies to legal relations connected with elections appointed
after that date. The note expressly says elections; it does not specify a
referendum transition rule. The repository's base text remains a user-supplied
HTTP export without TLS authentication. This module does not authenticate
the export or advance data/coverage.json.
-/

namespace RFElectionLaw.Article23Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- Conditional duties remain inactive only when their trigger is known false. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

inductive Article23Provision where
  | p1 | p1_1 | p2 | p3 | p4 | p5 | p6 | p7 | p7a | p7b | p8 | p9 | p9_1
  | p10 | p10a | p10b | p10v | p10g | p10d | p10d1 | p10e | p10e1
  | p10zh | p10z | p10i | p10k | p10l | p10l1 | p10l2 | p10m
  | p10_1 | p11 | p11_1 | p12
  deriving BEq, DecidableEq, Repr

def provisionId : Article23Provision → String
  | .p1 => "article-23/paragraph-1"
  | .p1_1 => "article-23/paragraph-1.1"
  | .p2 => "article-23/paragraph-2"
  | .p3 => "article-23/paragraph-3"
  | .p4 => "article-23/paragraph-4"
  | .p5 => "article-23/paragraph-5"
  | .p6 => "article-23/paragraph-6"
  | .p7 => "article-23/paragraph-7"
  | .p7a => "article-23/paragraph-7.a"
  | .p7b => "article-23/paragraph-7.b"
  | .p8 => "article-23/paragraph-8"
  | .p9 => "article-23/paragraph-9"
  | .p9_1 => "article-23/paragraph-9.1"
  | .p10 => "article-23/paragraph-10"
  | .p10a => "article-23/paragraph-10.a"
  | .p10b => "article-23/paragraph-10.b"
  | .p10v => "article-23/paragraph-10.v"
  | .p10g => "article-23/paragraph-10.g"
  | .p10d => "article-23/paragraph-10.d"
  | .p10d1 => "article-23/paragraph-10.d1"
  | .p10e => "article-23/paragraph-10.e"
  | .p10e1 => "article-23/paragraph-10.e1"
  | .p10zh => "article-23/paragraph-10.zh"
  | .p10z => "article-23/paragraph-10.z"
  | .p10i => "article-23/paragraph-10.i"
  | .p10k => "article-23/paragraph-10.k"
  | .p10l => "article-23/paragraph-10.l"
  | .p10l1 => "article-23/paragraph-10.l1"
  | .p10l2 => "article-23/paragraph-10.l2"
  | .p10m => "article-23/paragraph-10.m"
  | .p10_1 => "article-23/paragraph-10.1"
  | .p11 => "article-23/paragraph-11"
  | .p11_1 => "article-23/paragraph-11.1"
  | .p12 => "article-23/paragraph-12"

def semanticProvisionInventory : List Article23Provision :=
  [.p1, .p1_1, .p2, .p3, .p4, .p5, .p6, .p7, .p7a, .p7b, .p8,
   .p9, .p9_1, .p10, .p10a, .p10b, .p10v, .p10g, .p10d, .p10d1,
   .p10e, .p10e1, .p10zh, .p10z, .p10i, .p10k, .p10l, .p10l1,
   .p10l2, .p10m, .p10_1, .p11, .p11_1, .p12]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article23_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article23Coverage.expectedProvisionIds := by
  decide

theorem article23_structural_inventory_is_valid :
    RFElectionLaw.article23Coverage.valid = true := by
  decide

/-! Paragraphs 1–2: legal status and competence, optional transfer of local
organizing powers in the subject's administrative centre, permanent operation
and legal personality. -/

structure Paragraph1Case where
  isStateBodyOfSubject : Option Bool
  organizesElectionsOrReferenda : Option Bool
  withinCompetenceOfFederalAndSubjectLaws : Option Bool
  deriving Repr

def article23Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [ caseData.isStateBodyOfSubject
    , caseData.organizesElectionsOrReferenda
    , caseData.withinCompetenceOfFederalAndSubjectLaws
    ]

structure Paragraph1_1Case where
  transferOfOrganizingPowersMade : Bool
  decisionMadeBySubjectCommission : Option Bool
  centralCommissionAgreementObtained : Option Bool
  territoryIsAdministrativeCentreOfSubject : Option Bool
  concernsMunicipalElectionOrLocalReferendum : Option Bool
  deriving Repr

def article23Paragraph1_1Assessment (caseData : Paragraph1_1Case) : Assessment :=
  if !caseData.transferOfOrganizingPowersMade then
    .notApplicable
  else
    allRequired
      [ caseData.decisionMadeBySubjectCommission
      , caseData.centralCommissionAgreementObtained
      , caseData.territoryIsAdministrativeCentreOfSubject
      , caseData.concernsMunicipalElectionOrLocalReferendum
      ]

structure Paragraph2Case where
  operatesOnPermanentBasis : Option Bool
  isLegalEntity : Option Bool
  deriving Repr

def article23Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  allRequired [caseData.operatesOnPermanentBasis, caseData.isLegalEntity]

/-! Paragraph 3: five-year term and extension only for a campaign in which
the subject commission participates. Repeated and additional elections of
regional legislative-body deputies are excluded from the extension rule. -/

structure Paragraph3Case where
  ordinaryTermYears : Nat
  electionCampaignAtExpiry : Option Bool
  subjectCommissionParticipatesInElection : Option Bool
  referendumAppointedAndCampaignOngoingAtExpiry : Option Bool
  subjectCommissionParticipatesInReferendum : Option Bool
  repeatOrAdditionalRegionalLegislatureElection : Option Bool
  termExtendedUntilApplicableCampaignEnd : Option Bool
  deriving Repr

def article23Paragraph3ExtensionTrigger (caseData : Paragraph3Case) : Option Bool :=
  andFact
    (orFact
      (andFact caseData.electionCampaignAtExpiry
        caseData.subjectCommissionParticipatesInElection)
      (andFact caseData.referendumAppointedAndCampaignOngoingAtExpiry
        caseData.subjectCommissionParticipatesInReferendum))
    (negateFact caseData.repeatOrAdditionalRegionalLegislatureElection)

def article23Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  allRequired
    [ some (caseData.ordinaryTermYears == 5)
    , requiredWhen (article23Paragraph3ExtensionTrigger caseData)
        caseData.termExtendedUntilApplicableCampaignEnd
    ]

/-! Paragraph 4: the statutory interval is inclusive at both ends: 10–14
members with the right to cast a deciding vote. -/

structure Paragraph4Case where
  decidingVoteMemberCount : Nat
  deriving Repr

def article23Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  assessmentOf (some (10 ≤ caseData.decidingVoteMemberCount &&
    caseData.decidingVoteMemberCount ≤ 14))

/-! Paragraph 5: both appointing authorities form the commission. Each
available proposal source listed in the clause is considered when received. -/

structure Paragraph5Case where
  formedByRegionalLegislature : Option Bool
  formedByHighestRegionalOfficial : Option Bool
  proposalsUnderArticle22Received : Option Bool
  proposalsUnderArticle22Considered : Option Bool
  municipalRepresentativeBodyProposalsReceived : Option Bool
  municipalRepresentativeBodyProposalsConsidered : Option Bool
  previousCommissionProposalsReceived : Option Bool
  previousCommissionProposalsConsidered : Option Bool
  centralCommissionProposalsReceived : Option Bool
  centralCommissionProposalsConsidered : Option Bool
  deriving Repr

def article23Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  allRequired
    [ caseData.formedByRegionalLegislature
    , caseData.formedByHighestRegionalOfficial
    , requiredWhen caseData.proposalsUnderArticle22Received
        caseData.proposalsUnderArticle22Considered
    , requiredWhen caseData.municipalRepresentativeBodyProposalsReceived
        caseData.municipalRepresentativeBodyProposalsConsidered
    , requiredWhen caseData.previousCommissionProposalsReceived
        caseData.previousCommissionProposalsConsidered
    , requiredWhen caseData.centralCommissionProposalsReceived
        caseData.centralCommissionProposalsConsidered
    ]

/-! Paragraph 6: the legislative body appoints one half and the highest
regional official appoints the other half. This entails an even total. -/

structure Paragraph6Case where
  totalMembers : Nat
  appointedByLegislature : Nat
  appointedByHighestOfficial : Nat
  deriving Repr

def article23Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  assessmentOf (some
    (caseData.totalMembers > 0 &&
      caseData.appointedByLegislature == caseData.appointedByHighestOfficial &&
      caseData.appointedByLegislature + caseData.appointedByHighestOfficial ==
        caseData.totalMembers))

/-! Paragraph 7 and subparagraphs (a), (b): each appointing authority
appoints at least half of its own quota from eligible political-party
proposals. Subparagraphs define the eligible federal and regional lists. -/

structure Paragraph7Case where
  membersAppointedByAuthority : Nat
  membersAppointedOnEligiblePartyProposals : Nat
  deriving Repr

def article23Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  assessmentOf (some
    (caseData.membersAppointedByAuthority > 0 &&
      2 * caseData.membersAppointedOnEligiblePartyProposals ≥
        caseData.membersAppointedByAuthority))

structure Paragraph7aCase where
  nominationUsedForMandatoryPartyShare : Bool
  federalPartyListAdmittedToDumaMandateDistribution : Option Bool
  deriving Repr

def article23Paragraph7aAssessment (caseData : Paragraph7aCase) : Assessment :=
  if !caseData.nominationUsedForMandatoryPartyShare then
    .notApplicable
  else
    assessmentOf caseData.federalPartyListAdmittedToDumaMandateDistribution

structure Paragraph7bCase where
  nominationUsedForMandatoryPartyShare : Bool
  regionalPartyListAdmittedToSubjectLegislatureMandateDistribution : Option Bool
  deriving Repr

def article23Paragraph7bAssessment (caseData : Paragraph7bCase) : Assessment :=
  if !caseData.nominationUsedForMandatoryPartyShare then
    .notApplicable
  else
    assessmentOf caseData.regionalPartyListAdmittedToSubjectLegislatureMandateDistribution

/-! Paragraph 8 is repealed and remains in history only. Paragraph 9 requires
each appointing authority to appoint at least one CEC-proposed member. -/

structure Paragraph9Case where
  appointedByRegionalLegislatureOnCecProposal : Nat
  appointedByHighestOfficialOnCecProposal : Nat
  deriving Repr

def article23Paragraph9Assessment (caseData : Paragraph9Case) : Assessment :=
  assessmentOf (some
    (1 ≤ caseData.appointedByRegionalLegislatureOnCecProposal &&
      1 ≤ caseData.appointedByHighestOfficialOnCecProposal))

/-! Paragraph 9.1: the CEC may seek early termination of a member appointed
on its proposal only by a reasoned submission with a simultaneous replacement
candidate and outside the one-year and campaign blackout periods. -/

structure Paragraph9_1Case where
  representationSubmittedByCec : Bool
  memberWasAppointedOnCecProposal : Option Bool
  representationIsReasoned : Option Bool
  replacementCandidateSubmittedTogether : Option Bool
  withinOneYearAfterAppointment : Option Bool
  duringElectionCampaignInWhichSubjectCommissionParticipates : Option Bool
  duringReferendumCampaignInWhichSubjectCommissionParticipates : Option Bool
  deriving Repr

def article23Paragraph9_1Assessment (caseData : Paragraph9_1Case) : Assessment :=
  if !caseData.representationSubmittedByCec then
    .notApplicable
  else
    allRequired
      [ caseData.memberWasAppointedOnCecProposal
      , caseData.representationIsReasoned
      , caseData.replacementCandidateSubmittedTogether
      , negateFact caseData.withinOneYearAfterAppointment
      , negateFact caseData.duringElectionCampaignInWhichSubjectCommissionParticipates
      , negateFact caseData.duringReferendumCampaignInWhichSubjectCommissionParticipates
      ]

/-! Paragraph 10(a): control over electoral and referendum rights. -/

structure Paragraph10aCase where
  controlOfRightsObservancePerformed : Option Bool
  deriving Repr

def article23Paragraph10aAssessment (caseData : Paragraph10aCase) : Assessment :=
  assessmentOf caseData.controlOfRightsObservancePerformed

/-! Paragraph 10(b): purchase of precinct technological equipment and
control of compliance with the CEC-approved equipment standards. -/

structure Paragraph10bCase where
  procurementRequiredInObservedCircumstances : Option Bool
  procurementForPrecinctCommissionsOrganized : Option Bool
  equipmentStandardsComplianceControlled : Option Bool
  deriving Repr

def article23Paragraph10bAssessment (caseData : Paragraph10bCase) : Assessment :=
  allRequired
    [ requiredWhen caseData.procurementRequiredInObservedCircumstances
        caseData.procurementForPrecinctCommissionsOrganized
    , caseData.equipmentStandardsComplianceControlled
    ]

/-! Paragraph 10(в): regional measures for election/referendum preparation,
system development, automation, legal culture, training and publications. -/

structure Paragraph10vCase where
  electionAndReferendumPreparationMeasures : Option Bool
  electoralSystemDevelopmentMeasures : Option Bool
  automationImplementationOperationDevelopment : Option Bool
  voterLegalCultureMeasures : Option Bool
  organizerAndParticipantTraining : Option Bool
  necessaryPrintedPublications : Option Bool
  deriving Repr

def article23Paragraph10vAssessment (caseData : Paragraph10vCase) : Assessment :=
  allRequired
    [ caseData.electionAndReferendumPreparationMeasures
    , caseData.electoralSystemDevelopmentMeasures
    , caseData.automationImplementationOperationDevelopment
    , caseData.voterLegalCultureMeasures
    , caseData.organizerAndParticipantTraining
    , caseData.necessaryPrintedPublications
    ]

/-! Paragraph 10(г): uniform campaign-media procedures and establishment
and publication of voting/election/referendum outcomes in the subject. -/

structure Paragraph10gCase where
  electionCampaignMediaDistributionOrder : Option Bool
  referendumCampaignMediaDistributionOrder : Option Bool
  outcomeDeterminationOrder : Option Bool
  outcomePublicationOrder : Option Bool
  deriving Repr

def article23Paragraph10gAssessment (caseData : Paragraph10gCase) : Assessment :=
  allRequired
    [ caseData.electionCampaignMediaDistributionOrder
    , caseData.referendumCampaignMediaDistributionOrder
    , caseData.outcomeDeterminationOrder
    , caseData.outcomePublicationOrder
    ]

/-! Paragraph 10(д): separate budget flows for regional elections/referenda
and subject-budget assistance to federal elections are recorded explicitly. -/

structure Paragraph10dCase where
  regionalElectionOrReferendumFinancingRequired : Option Bool
  financingPreparationAndConductOrganized : Option Bool
  federalBudgetFundsAllocatedForRegionalElectionOrReferendum : Option Bool
  federalBudgetFundsDistributed : Option Bool
  subjectBudgetFundsAllocatedForRegionalElectionOrReferendum : Option Bool
  subjectBudgetFundsDistributed : Option Bool
  subjectBudgetFundsAllocatedToAssistFederalElection : Option Bool
  subjectBudgetAssistanceFundsDistributed : Option Bool
  targetedUseOfAllAllocatedFundsControlled : Option Bool
  deriving Repr

def article23Paragraph10dAssessment (caseData : Paragraph10dCase) : Assessment :=
  allRequired
    [ requiredWhen caseData.regionalElectionOrReferendumFinancingRequired
        caseData.financingPreparationAndConductOrganized
    , requiredWhen caseData.federalBudgetFundsAllocatedForRegionalElectionOrReferendum
        caseData.federalBudgetFundsDistributed
    , requiredWhen caseData.subjectBudgetFundsAllocatedForRegionalElectionOrReferendum
        caseData.subjectBudgetFundsDistributed
    , requiredWhen caseData.subjectBudgetFundsAllocatedToAssistFederalElection
        caseData.subjectBudgetAssistanceFundsDistributed
    , requiredWhen
        (orFact caseData.federalBudgetFundsAllocatedForRegionalElectionOrReferendum
          (orFact caseData.subjectBudgetFundsAllocatedForRegionalElectionOrReferendum
            caseData.subjectBudgetFundsAllocatedToAssistFederalElection))
        caseData.targetedUseOfAllAllocatedFundsControlled
    ]

/-! Paragraph 10(д.1): federal funds allocated for special precinct
commissions under Article 27(1.2-1) must be spent for those commissions. -/

structure Paragraph10d1Case where
  federalFundsForArticle27_1_2_1SpecialPrecinctCommissionsAllocated : Option Bool
  fundsSpentToProvideThoseCommissionPowers : Option Bool
  deriving Repr

def article23Paragraph10d1Assessment (caseData : Paragraph10d1Case) : Assessment :=
  match caseData.federalFundsForArticle27_1_2_1SpecialPrecinctCommissionsAllocated with
  | some false => .notApplicable
  | some true => assessmentOf caseData.fundsSpentToProvideThoseCommissionPowers
  | none => .unresolved

/-! Paragraphs 10(e) and 10(e.1): regional territorial-commission register
and uniform precinct numbering. -/

structure Paragraph10eCase where
  territorialCommissionListApproved : Option Bool
  deriving Repr

def article23Paragraph10eAssessment (caseData : Paragraph10eCase) : Assessment :=
  assessmentOf caseData.territorialCommissionListApproved

structure Paragraph10e1Case where
  uniformPrecinctNumberingEstablishedAcrossSubject : Option Bool
  deriving Repr

def article23Paragraph10e1Assessment (caseData : Paragraph10e1Case) : Assessment :=
  assessmentOf caseData.uniformPrecinctNumberingEstablishedAcrossSubject

/-! Paragraph 10(ж): legal, methodological and organizational-technical
assistance to lower commissions. -/

structure Paragraph10zhCase where
  assistanceNeededByLowerCommissions : Option Bool
  legalAssistanceProvided : Option Bool
  methodologicalAssistanceProvided : Option Bool
  organizationalTechnicalAssistanceProvided : Option Bool
  deriving Repr

def article23Paragraph10zhAssessment (caseData : Paragraph10zhCase) : Assessment :=
  match caseData.assistanceNeededByLowerCommissions with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.legalAssistanceProvided
        , caseData.methodologicalAssistanceProvided
        , caseData.organizationalTechnicalAssistanceProvided
        ]
  | none => .unresolved

/-! Paragraph 10(з): hearing of regional and municipal executive reports
within the statutory election/referendum subject matter. -/

structure Paragraph10zCase where
  reportReceived : Option Bool
  reportFromSubjectExecutiveOrLocalGovernment : Option Bool
  concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum : Option Bool
  reportHearingHeld : Option Bool
  deriving Repr

def article23Paragraph10zAssessment (caseData : Paragraph10zCase) : Assessment :=
  match caseData.reportReceived with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match andFact
          caseData.reportFromSubjectExecutiveOrLocalGovernment
          caseData.concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum with
      | some false => .notApplicable
      | none => .unresolved
      | some true => assessmentOf caseData.reportHearingHeld

/-! Paragraph 10(и): document standards are issued under this clause only
when the CEC delegates that task to the subject commission. -/

structure Paragraph10iCase where
  cecAssignmentIssued : Bool
  standardsEstablishedForVoterListsAndElectionReferendumDocuments : Option Bool
  deriving Repr

def article23Paragraph10iAssessment (caseData : Paragraph10iCase) : Assessment :=
  if caseData.cecAssignmentIssued then
    assessmentOf caseData.standardsEstablishedForVoterListsAndElectionReferendumDocuments
  else
    .notApplicable

/-! Paragraph 10(к): a covered complaint against a lower commission triggers
consideration and a reasoned decision. -/

structure Paragraph10kCase where
  complaintReceived : Bool
  concernsLowerCommissionDecisionActionOrInaction : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article23Paragraph10kAssessment (caseData : Paragraph10kCase) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match assessmentOf caseData.concernsLowerCommissionDecisionActionOrInaction with
    | .satisfied => allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

/-! Paragraph 10(л): participation in the state voter-registration system,
registration/record-keeping and the voter/refendum-participant register. -/

structure Paragraph10lCase where
  participatesInRegistrationSystemOrganization : Option Bool
  participatesInVoterAndReferendumParticipantRegistration : Option Bool
  participatesInRegisterFormationAndMaintenance : Option Bool
  deriving Repr

def article23Paragraph10lAssessment (caseData : Paragraph10lCase) : Assessment :=
  allRequired
    [ caseData.participatesInRegistrationSystemOrganization
    , caseData.participatesInVoterAndReferendumParticipantRegistration
    , caseData.participatesInRegisterFormationAndMaintenance
    ]

/-! Paragraph 10(л.1): joint/assigned checks of party accounts and property
sources, with citizen information about their results. -/

structure Paragraph10l1Case where
  auditOrCheckRequiredForSubjectCommission : Option Bool
  participatesInCheckingConsolidatedPartyReports : Option Bool
  participatesInCheckingPartyReceiptsAndExpenses : Option Bool
  participatesInControlOfMembershipFeesAndDonations : Option Bool
  participatesInInformingCitizensOfResults : Option Bool
  deriving Repr

def article23Paragraph10l1Assessment (caseData : Paragraph10l1Case) : Assessment :=
  match caseData.auditOrCheckRequiredForSubjectCommission with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.participatesInCheckingConsolidatedPartyReports
        , caseData.participatesInCheckingPartyReceiptsAndExpenses
        , caseData.participatesInControlOfMembershipFeesAndDonations
        , caseData.participatesInInformingCitizensOfResults
        ]
  | none => .unresolved

/-! Paragraph 10(л.2): disability-population data is supplied only on a
request from the commission organizing local elections or a local referendum. -/

structure Paragraph10l2Case where
  requestReceivedFromLocalOrganizingCommission : Option Bool
  voterDisabilityHeadcountProvided : Option Bool
  referendumParticipantDisabilityHeadcountProvided : Option Bool
  disabilityGroupsSpecified : Option Bool
  deriving Repr

def article23Paragraph10l2Assessment (caseData : Paragraph10l2Case) : Assessment :=
  match caseData.requestReceivedFromLocalOrganizingCommission with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.voterDisabilityHeadcountProvided
        , caseData.referendumParticipantDisabilityHeadcountProvided
        , caseData.disabilityGroupsSpecified
        ]
  | none => .unresolved

/-! Paragraph 10(м): residual powers must be grounded in federal or regional
legislation or the subject's constitution/charter. -/

structure Paragraph10mCase where
  residualPowerExercised : Bool
  basisInFederalOrSubjectConstitutionOrLaw : Option Bool
  deriving Repr

def article23Paragraph10mAssessment (caseData : Paragraph10mCase) : Assessment :=
  if caseData.residualPowerExercised then
    assessmentOf caseData.basisInFederalOrSubjectConstitutionOrLaw
  else
    .notApplicable

/-! Paragraph 10.1: delegated local-organizing powers in the administrative
centre carry the corresponding territorial-commission powers from Article 26(9.1). -/

structure Paragraph10_1Case where
  subjectCommissionExecutesAdministrativeCentreOrganizingPowers : Bool
  article26Paragraph9_1PowersPerformed : Option Bool
  deriving Repr

def article23Paragraph10_1Assessment (caseData : Paragraph10_1Case) : Assessment :=
  if caseData.subjectCommissionExecutesAdministrativeCentreOrganizingPowers then
    assessmentOf caseData.article26Paragraph9_1PowersPerformed
  else
    .notApplicable

/-! Paragraph 11: special complaint jurisdiction over territorial commissions
organizing local elections or local referenda in the enumerated municipal
territories; procedure is supplied by Article 75(7). -/

structure Paragraph11Case where
  complaintReceived : Bool
  concernsTerritorialCommissionOrItsOfficial : Option Bool
  territorialCommissionOrganizesLocalElectionOrReferendum : Option Bool
  municipalityIsWithinEnumeratedStatutoryCategories : Option Bool
  complaintAllegesViolationOfElectoralOrReferendumRights : Option Bool
  article75Paragraph7ProcedureFollowed : Option Bool
  complaintConsidered : Option Bool
  deriving Repr

def article23Paragraph11Assessment (caseData : Paragraph11Case) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match allRequired
      [ caseData.concernsTerritorialCommissionOrItsOfficial
      , caseData.territorialCommissionOrganizesLocalElectionOrReferendum
      , caseData.municipalityIsWithinEnumeratedStatutoryCategories
      , caseData.complaintAllegesViolationOfElectoralOrReferendumRights
      ] with
    | .satisfied => allRequired
        [ caseData.article75Paragraph7ProcedureFollowed
        , caseData.complaintConsidered
        ]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

/-! Paragraph 11.1: optional referral to federal communications/media
supervision for unlawful campaign materials or unlawful election information.
For local campaigns, the subject commission needs materials from the local
organizing commission; the CEC procedure and Internet/network scope apply. -/

inductive Paragraph11_1CampaignKind where
  | subjectElectionOrSubjectReferendum
  | localElectionOrLocalReferendum
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph11_1Case where
  referralFiled : Bool
  campaignKind : Paragraph11_1CampaignKind
  cecReferralProcedureFollowed : Option Bool
  informationTelecommunicationNetworkIncludingInternet : Option Bool
  illegalCampaignMaterialsMadeOrDistributed : Option Bool
  illegalElectionOrReferendumInformationDistributed : Option Bool
  localOrganizingCommissionMaterialsProvided : Option Bool
  addressedToFederalSupervisoryAuthority : Option Bool
  deriving Repr

def article23Paragraph11_1Assessment (caseData : Paragraph11_1Case) : Assessment :=
  if !caseData.referralFiled then
    .notApplicable
  else
    let campaignScope :=
      match caseData.campaignKind with
      | .subjectElectionOrSubjectReferendum => some true
      | .localElectionOrLocalReferendum => caseData.localOrganizingCommissionMaterialsProvided
      | .other => some false
    allRequired
      [ campaignScope
      , caseData.cecReferralProcedureFollowed
      , caseData.informationTelecommunicationNetworkIncludingInternet
      , orFact caseData.illegalCampaignMaterialsMadeOrDistributed
          caseData.illegalElectionOrReferendumInformationDistributed
      , caseData.addressedToFederalSupervisoryAuthority
      ]

/-! Paragraph 12: an official printed publication is permitted, not mandatory. -/

structure Paragraph12Case where
  officialPrintedPublicationExists : Option Bool
  deriving Repr

def article23Paragraph12Assessment (caseData : Paragraph12Case) : Assessment :=
  match caseData.officialPrintedPublicationExists with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

/-! Paragraph 10 is the aggregate entry for the sixteen listed competencies.
An aggregate can only be evaluated when all sixteen subpoint results are
provided; it never replaces their separate evaluators. -/

def article23Paragraph10Assessment (subpointAssessments : List Assessment) : Assessment :=
  if subpointAssessments.length != 16 then
    .unresolved
  else
    allRequired (subpointAssessments.map assessmentAsRequiredFact)

/-! Legal force and source anchors. Paragraph 8 remains repealed and has no
current legal force. -/

def provisionForces : Article23Provision → List PrescriptionForce
  | .p1 => [.ground, .delegation]
  | .p1_1 => [.permission, .procedure]
  | .p2 => [.ground]
  | .p3 => [.procedure, .exception]
  | .p4 => [.procedure]
  | .p5 => [.procedure, .duty]
  | .p6 => [.procedure, .duty]
  | .p7 => [.duty, .procedure]
  | .p7a | .p7b => [.ground]
  | .p8 => []
  | .p9 => [.duty]
  | .p9_1 => [.permission, .procedure, .prohibition]
  | .p10 => [.delegation]
  | .p10a => [.power]
  | .p10b => [.duty, .power]
  | .p10v => [.duty]
  | .p10g => [.power, .procedure]
  | .p10d => [.duty, .power]
  | .p10d1 => [.duty]
  | .p10e | .p10e1 => [.power]
  | .p10zh => [.duty]
  | .p10z => [.power]
  | .p10i => [.delegation]
  | .p10k => [.duty, .procedure]
  | .p10l => [.duty]
  | .p10l1 => [.power, .duty]
  | .p10l2 => [.duty]
  | .p10m => [.delegation]
  | .p10_1 => [.delegation]
  | .p11 => [.power, .procedure]
  | .p11_1 => [.permission, .power]
  | .p12 => [.permission]

def activeSemanticProvisionInventory : List Article23Provision :=
  semanticProvisionInventory.filter (fun provision => provision != .p8)

def provisionQuoteAnchor : Article23Provision → String
  | .p1 => "являются государственными органами субъектов Российской Федерации"
  | .p1_1 => "решению ... согласованному с Центральной избирательной комиссией"
  | .p2 => "действуют на постоянной основе и являются юридическими лицами"
  | .p3 => "составляет пять лет"
  | .p4 => "не может быть менее 10 и более 14"
  | .p5 => "осуществляется законодательным органом субъекта"
  | .p6 => "Половина членов ... назначается законодательным органом"
  | .p7 => "обязаны назначить не менее одной второй"
  | .p7a => "федеральные списки кандидатов ... допущенные к распределению"
  | .p7b => "списки кандидатов ... в законодательном органе субъекта"
  | .p8 => "Утратил силу"
  | .p9 => "не менее одного члена ... по предложению Центральной избирательной комиссии"
  | .p9_1 => "по ее мотивированному представлению"
  | .p10 => "Избирательная комиссия субъекта Российской Федерации:"
  | .p10a => "контроль за соблюдением избирательных прав"
  | .p10b => "организует закупку технологического оборудования"
  | .p10v => "обеспечивает ... мероприятия, связанные с подготовкой и проведением выборов"
  | .p10g => "единого порядка распределения эфирного времени и печатной площади"
  | .p10d => "меры по организации финансирования подготовки и проведения выборов"
  | .p10d1 => "расходование ... средств ... специальных участковых комиссий"
  | .p10e => "утверждает перечень территориальных комиссий"
  | .p10e1 => "устанавливает единую нумерацию избирательных участков"
  | .p10zh => "правовую, методическую, организационно-техническую помощь"
  | .p10z => "заслушивает сообщения исполнительных органов субъектов"
  | .p10i => "по поручению Центральной избирательной комиссии устанавливает нормативы"
  | .p10k => "принимает ... мотивированные решения"
  | .p10l => "формировании и ведении регистра избирателей"
  | .p10l1 => "проверки сводных финансовых отчетов"
  | .p10l2 => "сведения о численности ... являющихся инвалидами"
  | .p10m => "осуществляет иные полномочия"
  | .p10_1 => "исполнения полномочий комиссии, организующей подготовку"
  | .p11 => "рассматривает жалобы на решения и действия территориальных комиссий"
  | .p11_1 => "вправе обращаться ... с представлением о пресечении распространения"
  | .p12 => "может иметь официальный печатный орган"

theorem every_active_article23_provision_has_a_legal_force :
    activeSemanticProvisionInventory.all
      (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article23_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Transition note for wording introduced by Federal Law No. 184-FZ of
29 May 2023. It expressly covers elections appointed after that date and
does not state a referendum transition rule. -/

inductive Article23TransitionEvent where
  | election
  | referendum
  deriving BEq, DecidableEq, Repr

inductive Article23TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | noteDoesNotSpecifyReferendum
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def article23ElectionAppointedAfterMay29_2023 (date : CivilDate) : Bool :=
  decide (2023 < date.year ||
    (date.year = 2023 &&
      (5 < date.month || (date.month = 5 && 29 < date.day))))

def article23TransitionAssessment
    (event : Article23TransitionEvent) (appointmentDate : CivilDate) :
    Article23TransitionResult :=
  match event with
  | .referendum => .noteDoesNotSpecifyReferendum
  | .election =>
      if !civilDateValid appointmentDate then
        .invalidAppointmentDate
      else if article23ElectionAppointedAfterMay29_2023 appointmentDate then
        .currentWordingApplies
      else
        .earlierWordingMustBeResolved

/-! Proofs of legal limits, conditional powers and transitions. -/

theorem article23_p3_five_year_term_and_campaign_extension :
    article23Paragraph3Assessment
      { ordinaryTermYears := 5
        electionCampaignAtExpiry := some true
        subjectCommissionParticipatesInElection := some true
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        subjectCommissionParticipatesInReferendum := some false
        repeatOrAdditionalRegionalLegislatureElection := some false
        termExtendedUntilApplicableCampaignEnd := some true } = .satisfied ∧
    article23Paragraph3Assessment
      { ordinaryTermYears := 5
        electionCampaignAtExpiry := some true
        subjectCommissionParticipatesInElection := some true
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        subjectCommissionParticipatesInReferendum := some false
        repeatOrAdditionalRegionalLegislatureElection := some false
        termExtendedUntilApplicableCampaignEnd := some false } = .violated := by
  decide

theorem article23_p3_repeated_and_additional_regional_elections_are_excluded :
    article23Paragraph3Assessment
      { ordinaryTermYears := 5
        electionCampaignAtExpiry := some true
        subjectCommissionParticipatesInElection := some true
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        subjectCommissionParticipatesInReferendum := some false
        repeatOrAdditionalRegionalLegislatureElection := some true
        termExtendedUntilApplicableCampaignEnd := none } = .satisfied := by
  rfl

theorem article23_p4_member_count_has_inclusive_ten_and_fourteen_bounds :
    article23Paragraph4Assessment { decidingVoteMemberCount := 10 } = .satisfied ∧
    article23Paragraph4Assessment { decidingVoteMemberCount := 14 } = .satisfied ∧
    article23Paragraph4Assessment { decidingVoteMemberCount := 9 } = .violated ∧
    article23Paragraph4Assessment { decidingVoteMemberCount := 15 } = .violated := by
  decide

theorem article23_p6_requires_equal_appointing_quotas :
    article23Paragraph6Assessment
      { totalMembers := 12
        appointedByLegislature := 6
        appointedByHighestOfficial := 6 } = .satisfied ∧
    article23Paragraph6Assessment
      { totalMembers := 12
        appointedByLegislature := 7
        appointedByHighestOfficial := 5 } = .violated := by
  decide

theorem article23_p7_each_appointing_authority_must_reach_half :
    article23Paragraph7Assessment
      { membersAppointedByAuthority := 6
        membersAppointedOnEligiblePartyProposals := 3 } = .satisfied ∧
    article23Paragraph7Assessment
      { membersAppointedByAuthority := 6
        membersAppointedOnEligiblePartyProposals := 2 } = .violated := by
  decide

theorem article23_p9_requires_a_cec_proposed_member_from_each_authority :
    article23Paragraph9Assessment
      { appointedByRegionalLegislatureOnCecProposal := 1
        appointedByHighestOfficialOnCecProposal := 1 } = .satisfied ∧
    article23Paragraph9Assessment
      { appointedByRegionalLegislatureOnCecProposal := 1
        appointedByHighestOfficialOnCecProposal := 0 } = .violated := by
  decide

theorem article23_p9_1_requires_a_replacement_candidate_and_respects_one_year :
    article23Paragraph9_1Assessment
      { representationSubmittedByCec := true
        memberWasAppointedOnCecProposal := some true
        representationIsReasoned := some true
        replacementCandidateSubmittedTogether := some false
        withinOneYearAfterAppointment := some false
        duringElectionCampaignInWhichSubjectCommissionParticipates := some false
        duringReferendumCampaignInWhichSubjectCommissionParticipates := some false } = .violated ∧
    article23Paragraph9_1Assessment
      { representationSubmittedByCec := true
        memberWasAppointedOnCecProposal := some true
        representationIsReasoned := some true
        replacementCandidateSubmittedTogether := some true
        withinOneYearAfterAppointment := some true
        duringElectionCampaignInWhichSubjectCommissionParticipates := some false
        duringReferendumCampaignInWhichSubjectCommissionParticipates := some false } = .violated := by
  decide

theorem article23_p10z_qualifying_report_must_be_heard :
    article23Paragraph10zAssessment
      { reportReceived := some true
        reportFromSubjectExecutiveOrLocalGovernment := some true
        concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum := some true
        reportHearingHeld := some false } = .violated := by
  rfl

theorem article23_p10z_no_report_is_not_applicable :
    article23Paragraph10zAssessment
      { reportReceived := some false
        reportFromSubjectExecutiveOrLocalGovernment := none
        concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum := none
        reportHearingHeld := none } = .notApplicable := by
  rfl

theorem article23_p10z_unrelated_report_does_not_trigger_hearing_duty :
    article23Paragraph10zAssessment
      { reportReceived := some true
        reportFromSubjectExecutiveOrLocalGovernment := some true
        concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum := some false
        reportHearingHeld := some false } = .notApplicable ∧
    article23Paragraph10zAssessment
      { reportReceived := some true
        reportFromSubjectExecutiveOrLocalGovernment := some false
        concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum := some true
        reportHearingHeld := some false } = .notApplicable := by
  decide

theorem article23_p10z_unknown_trigger_or_hearing_stays_unresolved :
    article23Paragraph10zAssessment
      { reportReceived := none
        reportFromSubjectExecutiveOrLocalGovernment := some true
        concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum := some true
        reportHearingHeld := some false } = .unresolved ∧
    article23Paragraph10zAssessment
      { reportReceived := some true
        reportFromSubjectExecutiveOrLocalGovernment := some true
        concernsSubjectElectionLocalElectionSubjectReferendumOrLocalReferendum := some true
        reportHearingHeld := none } = .unresolved := by
  decide


theorem article23_p10d1_is_conditional_on_allocated_special_commission_funds :
    article23Paragraph10d1Assessment
      { federalFundsForArticle27_1_2_1SpecialPrecinctCommissionsAllocated := some false
        fundsSpentToProvideThoseCommissionPowers := none } = .notApplicable ∧
    article23Paragraph10d1Assessment
      { federalFundsForArticle27_1_2_1SpecialPrecinctCommissionsAllocated := some true
        fundsSpentToProvideThoseCommissionPowers := some false } = .violated := by
  decide

theorem article23_p10i_requires_a_cec_assignment :
    article23Paragraph10iAssessment
      { cecAssignmentIssued := false
        standardsEstablishedForVoterListsAndElectionReferendumDocuments := none } = .notApplicable := by
  rfl

theorem article23_p10l2_data_is_only_due_after_a_local_commission_request :
    article23Paragraph10l2Assessment
      { requestReceivedFromLocalOrganizingCommission := some false
        voterDisabilityHeadcountProvided := none
        referendumParticipantDisabilityHeadcountProvided := none
        disabilityGroupsSpecified := none } = .notApplicable := by
  rfl

theorem article23_p11_1_local_referral_requires_materials_from_local_organizer :
    article23Paragraph11_1Assessment
      { referralFiled := true
        campaignKind := .localElectionOrLocalReferendum
        cecReferralProcedureFollowed := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some true
        illegalElectionOrReferendumInformationDistributed := some false
        localOrganizingCommissionMaterialsProvided := some false
        addressedToFederalSupervisoryAuthority := some true } = .violated := by
  rfl

theorem article23_p12_official_printed_publication_is_optional :
    article23Paragraph12Assessment
      { officialPrintedPublicationExists := some false } = .notApplicable := by
  rfl

theorem article23_transition_cutoff_is_strict :
    article23TransitionAssessment .election
      { year := 2023, month := 5, day := 29 } =
        .earlierWordingMustBeResolved ∧
    article23TransitionAssessment .election
      { year := 2023, month := 5, day := 30 } =
        .currentWordingApplies := by
  decide

theorem article23_transition_note_does_not_infer_referendum_rule :
    article23TransitionAssessment .referendum
      { year := 2023, month := 5, day := 30 } =
        .noteDoesNotSpecifyReferendum := by
  rfl

theorem article23_unknown_facts_remain_unresolved :
    article23Paragraph1_1Assessment
      { transferOfOrganizingPowersMade := true
        decisionMadeBySubjectCommission := some true
        centralCommissionAgreementObtained := none
        territoryIsAdministrativeCentreOfSubject := some true
        concernsMunicipalElectionOrLocalReferendum := some true } = .unresolved := by
  rfl

theorem article23_repealed_paragraph_8_has_no_active_legal_force :
    provisionForces .p8 = [] ∧
    RFElectionLaw.article23Coverage.provisions.any
      (fun provision => provision.id == provisionId .p8 &&
        provision.status == .repealed) = true := by
  decide

end RFElectionLaw.Article23Semantics
