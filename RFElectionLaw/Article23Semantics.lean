import RFElectionLaw.Article23
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 23 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus/Контур.Экстерн consolidated edition
of 26 July 2026, Article 23:
https://www.kontur-extern.ru/info/normativ/document/1/507356-federalnyy-zakon-ot-12-06-2002-n-67-fz?rangeId=6715671

The repository's base 67-FZ export remains a user-supplied HTTP copy without
TLS authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article23Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

inductive Article23Provision where
  | p1 | p1_1 | p2 | p3 | p4 | p5 | p6 | p7 | p7a | p7b | p8 | p9 | p91
  | p10 | p10a | p10b | p10v | p10g | p10d | p10d1 | p10e | p10e1
  | p10zh | p10z | p10i | p10k | p10l | p10l1 | p10l2 | p10m
  | p101 | p11 | p111 | p12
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
  | .p91 => "article-23/paragraph-9.1"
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
  | .p101 => "article-23/paragraph-10.1"
  | .p11 => "article-23/paragraph-11"
  | .p111 => "article-23/paragraph-11.1"
  | .p12 => "article-23/paragraph-12"

def semanticProvisionInventory : List Article23Provision :=
  [.p1, .p1_1, .p2, .p3, .p4, .p5, .p6, .p7, .p7a, .p7b, .p8, .p9, .p91,
   .p10, .p10a, .p10b, .p10v, .p10g, .p10d, .p10d1, .p10e, .p10e1,
   .p10zh, .p10z, .p10i, .p10k, .p10l, .p10l1, .p10l2, .p10m,
   .p101, .p11, .p111, .p12]

def semanticProvisionIds : List String := semanticProvisionInventory.map provisionId

theorem article23_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article23Coverage.expectedProvisionIds := by
  decide

theorem article23_structural_inventory_is_valid :
    RFElectionLaw.article23Coverage.valid = true := by
  decide

def article23Paragraph8IsRepealed : Bool := true

theorem article23_p8_is_historical_not_a_current_rule :
    article23Paragraph8IsRepealed = true ∧
    (RFElectionLaw.article23Coverage.provisions.filter
      (fun provision => provision.id == "article-23/paragraph-8")).all
      (fun provision => provision.status == .repealed) = true := by
  decide

/-! Paragraph 1: regional commissions are public authorities of the subject
and act only within powers conferred by federal and regional election law. -/

structure Paragraph1Case where
  isStateBodyOfSubject : Option Bool
  organizesElectionsOrReferenda : Option Bool
  withinCompetenceEstablishedByFederalAndSubjectLaw : Option Bool
  deriving Repr

def article23Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [caseData.isStateBodyOfSubject
    ,caseData.organizesElectionsOrReferenda
    ,caseData.withinCompetenceEstablishedByFederalAndSubjectLaw]

/-! Paragraph 1.1: powers to organize local elections and local referenda in
the subject's administrative center may be vested in the subject commission
only by its decision agreed with the CEC. -/

structure Paragraph1_1Case where
  subjectCommissionAssumesAdministrativeCenterOrganizerPowers : Bool
  territoryIsSubjectAdministrativeCenter : Option Bool
  eventIsLocalElectionOrLocalReferendum : Option Bool
  subjectCommissionDecisionAdopted : Option Bool
  agreedWithCec : Option Bool
  deriving Repr

def article23Paragraph1_1Assessment (caseData : Paragraph1_1Case) : Assessment :=
  if !caseData.subjectCommissionAssumesAdministrativeCenterOrganizerPowers then
    .notApplicable
  else
    allRequired
      [caseData.territoryIsSubjectAdministrativeCenter
      ,caseData.eventIsLocalElectionOrLocalReferendum
      ,caseData.subjectCommissionDecisionAdopted
      ,caseData.agreedWithCec]

/-! Paragraph 2: permanence and legal personality are distinct attributes. -/

structure Paragraph2Case where
  operatesOnPermanentBasis : Option Bool
  isLegalEntity : Option Bool
  deriving Repr

def article23Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  allRequired [caseData.operatesOnPermanentBasis, caseData.isLegalEntity]

/-! Paragraph 3: five-year term with campaign extension. The statutory
exception for repeat and additional elections to the regional legislature
takes precedence over the general extension rule. -/

structure Paragraph3Case where
  termLengthYears : Nat
  electionCampaignInWhichCommissionParticipatesAtExpiry : Option Bool
  referendumCampaignInWhichCommissionParticipatesAtExpiry : Option Bool
  repeatOrAdditionalRegionalLegislatureElection : Option Bool
  termExtendedUntilRelevantCampaignEnd : Option Bool
  deriving Repr

def article23Paragraph3CampaignTrigger (caseData : Paragraph3Case) : Option Bool :=
  orFact
    caseData.electionCampaignInWhichCommissionParticipatesAtExpiry
    caseData.referendumCampaignInWhichCommissionParticipatesAtExpiry

def article23Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  allRequired
    [ some (caseData.termLengthYears == 5)
    , match caseData.repeatOrAdditionalRegionalLegislatureElection with
      | some true => some true
      | some false => requiredWhen (article23Paragraph3CampaignTrigger caseData)
          caseData.termExtendedUntilRelevantCampaignEnd
      | none => none
    ]

/-! Paragraph 4: number of decisive-vote members must be fixed by subject
law and lie in the closed interval [10,14]. -/

structure Paragraph4Case where
  numberOfMembers : Nat
  countEstablishedBySubjectConstitutionOrLaw : Option Bool
  deriving Repr

def article23Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  allRequired
    [caseData.countEstablishedBySubjectConstitutionOrLaw
    , some (decide (10 ≤ caseData.numberOfMembers ∧ caseData.numberOfMembers ≤ 14))]

/-! Paragraph 5: both regional appointing authorities participate in
formation, with the full set of statutory proposal sources considered. -/

structure Paragraph5Case where
  legislativeBodyParticipates : Option Bool
  highestRegionalOfficialParticipates : Option Bool
  eligibleArticle22Paragraph1PartyProposalsReceived : Option Bool
  eligibleArticle22Paragraph1PartyProposalsConsidered : Option Bool
  municipalRepresentativeBodyProposalsReceived : Option Bool
  municipalRepresentativeBodyProposalsConsidered : Option Bool
  previousCommissionProposalsReceived : Option Bool
  previousCommissionProposalsConsidered : Option Bool
  cecProposalsReceived : Option Bool
  cecProposalsConsidered : Option Bool
  deriving Repr

def article23Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  allRequired
    [caseData.legislativeBodyParticipates
    ,caseData.highestRegionalOfficialParticipates
    ,requiredWhen caseData.eligibleArticle22Paragraph1PartyProposalsReceived
        caseData.eligibleArticle22Paragraph1PartyProposalsConsidered
    ,requiredWhen caseData.municipalRepresentativeBodyProposalsReceived
        caseData.municipalRepresentativeBodyProposalsConsidered
    ,requiredWhen caseData.previousCommissionProposalsReceived
        caseData.previousCommissionProposalsConsidered
    ,requiredWhen caseData.cecProposalsReceived
        caseData.cecProposalsConsidered]

/-! Paragraph 6: exact parity of appointments between the regional
legislative body and the highest regional official. -/

structure Paragraph6Case where
  appointedByLegislativeBody : Nat
  appointedByHighestOfficial : Nat
  totalMembers : Nat
  deriving Repr

def article23Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  if caseData.appointedByLegislativeBody == caseData.appointedByHighestOfficial &&
      caseData.appointedByLegislativeBody + caseData.appointedByHighestOfficial ==
        caseData.totalMembers then
    .satisfied
  else
    .violated

/-! Paragraph 7: each appointing authority must fill at least one half of
its own quota from eligible political-party proposals. -/

structure Paragraph7Case where
  appointedByLegislativeBody : Nat
  legislativeBodyAppointmentsOnEligiblePartyProposals : Nat
  appointedByHighestOfficial : Nat
  highestOfficialAppointmentsOnEligiblePartyProposals : Nat
  deriving Repr

def article23Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  allRequired
    [ some (decide
        (2 * caseData.legislativeBodyAppointmentsOnEligiblePartyProposals ≥
          caseData.appointedByLegislativeBody))
    , some (decide
        (2 * caseData.highestOfficialAppointmentsOnEligiblePartyProposals ≥
          caseData.appointedByHighestOfficial))
    ]

/-! Paragraphs 7(a) and 7(b): the two distinct eligible political-party
proposal classes are preserved as separate predicates. -/

structure Paragraph7aCase where
  proposalUsedTowardParagraph7Minimum : Bool
  partyFederalListAdmittedToDumaMandateDistribution : Option Bool
  deriving Repr

def article23Paragraph7aAssessment (caseData : Paragraph7aCase) : Assessment :=
  if !caseData.proposalUsedTowardParagraph7Minimum then .notApplicable
  else assessmentOf caseData.partyFederalListAdmittedToDumaMandateDistribution

structure Paragraph7bCase where
  proposalUsedTowardParagraph7Minimum : Bool
  partyListAdmittedToSubjectLegislatureMandateDistribution : Option Bool
  deriving Repr

def article23Paragraph7bAssessment (caseData : Paragraph7bCase) : Assessment :=
  if !caseData.proposalUsedTowardParagraph7Minimum then .notApplicable
  else assessmentOf caseData.partyListAdmittedToSubjectLegislatureMandateDistribution

/-! Paragraph 9: both appointing authorities must appoint at least one
member on the proposal of the CEC. -/

structure Paragraph9Case where
  legislativeBodyCecProposedAppointments : Nat
  highestOfficialCecProposedAppointments : Nat
  deriving Repr

def article23Paragraph9Assessment (caseData : Paragraph9Case) : Assessment :=
  allRequired
    [some (decide (1 ≤ caseData.legislativeBodyCecProposedAppointments))
    ,some (decide (1 ≤ caseData.highestOfficialCecProposedAppointments))]

/-! Paragraph 9.1: the CEC may submit a motivated early-termination
representation for its proposed member with a replacement proposal; it may
not do so within the first year or during the subject commission's campaigns. -/

structure Paragraph91Case where
  cecRepresentationSubmitted : Bool
  memberWasAppointedOnCecProposal : Option Bool
  representationIsMotivated : Option Bool
  replacementCandidateProposed : Option Bool
  withinFirstYearAfterAppointment : Option Bool
  duringElectionCampaignInWhichSubjectCommissionParticipates : Option Bool
  duringReferendumCampaignInWhichSubjectCommissionParticipates : Option Bool
  deriving Repr

def article23Paragraph91Assessment (caseData : Paragraph91Case) : Assessment :=
  if !caseData.cecRepresentationSubmitted then
    .notApplicable
  else
    allRequired
      [caseData.memberWasAppointedOnCecProposal
      ,caseData.representationIsMotivated
      ,caseData.replacementCandidateProposed
      ,negateFact caseData.withinFirstYearAfterAppointment
      ,negateFact caseData.duringElectionCampaignInWhichSubjectCommissionParticipates
      ,negateFact caseData.duringReferendumCampaignInWhichSubjectCommissionParticipates]

/-- Aggregate the itemized Article 23(10)(a)-(м) powers without treating a
repealed or inapplicable subpower as a failed current duty. -/
def article23Paragraph10Assessment (subpowers : List Assessment) : Assessment :=
  allRequired (subpowers.map assessmentAsRequiredFact)

/-! Paragraph 10(a): territorial control of electoral and referendum rights. -/

structure Paragraph10aCase where
  controlOfRightsPerformedWithinSubjectTerritory : Option Bool
  deriving Repr

def article23Paragraph10aAssessment (caseData : Paragraph10aCase) : Assessment :=
  assessmentOf caseData.controlOfRightsPerformedWithinSubjectTerritory

/-! Paragraph 10(b): purchase of precinct equipment and territorial control
over observance of the approved equipment standards. -/

structure Paragraph10bCase where
  precinctEquipmentProcurementOrganized : Option Bool
  equipmentStandardsComplianceControlledInSubject : Option Bool
  federalElectionProcurementMadeOnCecAssignment : Option Bool
  cecAssignedFederalCampaignProcurement : Option Bool
  deriving Repr

def article23Paragraph10bAssessment (caseData : Paragraph10bCase) : Assessment :=
  allRequired
    [caseData.precinctEquipmentProcurementOrganized
    ,caseData.equipmentStandardsComplianceControlledInSubject
    ,requiredWhen caseData.cecAssignedFederalCampaignProcurement
        caseData.federalElectionProcurementMadeOnCecAssignment]

/-! Paragraph 10(в): activity programme on election/referendum preparation,
system development, automation, legal culture, training and publications. -/

structure Paragraph10vCase where
  electionAndReferendumPreparationMeasures : Option Bool
  electoralSystemDevelopmentMeasures : Option Bool
  automationImplementationAndDevelopment : Option Bool
  legalCultureAndTrainingMeasures : Option Bool
  necessaryPrintedPublicationsIssued : Option Bool
  deriving Repr

def article23Paragraph10vAssessment (caseData : Paragraph10vCase) : Assessment :=
  allRequired
    [caseData.electionAndReferendumPreparationMeasures
    ,caseData.electoralSystemDevelopmentMeasures
    ,caseData.automationImplementationAndDevelopment
    ,caseData.legalCultureAndTrainingMeasures
    ,caseData.necessaryPrintedPublicationsIssued]

/-! Paragraph 10(г): uniform territorial procedures for campaign media,
voting results and publication of results. -/

structure Paragraph10gCase where
  candidateAndAssociationMediaAllocationOrder : Option Bool
  referendumCampaignGroupsMediaAllocationOrder : Option Bool
  votingAndElectionReferendumOutcomeOrder : Option Bool
  publicationOfVotingAndElectionReferendumResultsOrder : Option Bool
  deriving Repr

def article23Paragraph10gAssessment (caseData : Paragraph10gCase) : Assessment :=
  allRequired
    [caseData.candidateAndAssociationMediaAllocationOrder
    ,caseData.referendumCampaignGroupsMediaAllocationOrder
    ,caseData.votingAndElectionReferendumOutcomeOrder
    ,caseData.publicationOfVotingAndElectionReferendumResultsOrder]

/-! Paragraph 10(д): regional election/referendum financing, allocation of
federal and subject funds, subject-budget support for federal campaigns, and
control of targeted spending. -/

structure Paragraph10dCase where
  regionalElectionAndReferendumFinancingOrganized : Option Bool
  federalBudgetFundsDistributedForRegionalCampaigns : Option Bool
  subjectBudgetFundsDistributedForRegionalCampaigns : Option Bool
  subjectBudgetSupportForFederalCampaignsDistributed : Option Bool
  targetedUseOfAllAllocatedFundsControlled : Option Bool
  deriving Repr

def article23Paragraph10dAssessment (caseData : Paragraph10dCase) : Assessment :=
  allRequired
    [caseData.regionalElectionAndReferendumFinancingOrganized
    ,caseData.federalBudgetFundsDistributedForRegionalCampaigns
    ,caseData.subjectBudgetFundsDistributedForRegionalCampaigns
    ,caseData.subjectBudgetSupportForFederalCampaignsDistributed
    ,caseData.targetedUseOfAllAllocatedFundsControlled]

/-! Paragraph 10(д.1): expenditure of federal funds for the special precinct
commissions described in Article 27(1.2-1), conditional on their formation. -/

structure Paragraph10d1Case where
  specialPrecinctCommissionsUnderArticle27Formed : Option Bool
  federalFundsForTheirPowersSpent : Option Bool
  deriving Repr

def article23Paragraph10d1Assessment (caseData : Paragraph10d1Case) : Assessment :=
  match caseData.specialPrecinctCommissionsUnderArticle27Formed with
  | some false => .notApplicable
  | some true => assessmentOf caseData.federalFundsForTheirPowersSpent
  | none => .unresolved

/-! Paragraphs 10(е) and 10(е.1): territorial commission list and precinct
numbering are separate regional functions. -/

structure Paragraph10eCase where
  territorialCommissionListApproved : Option Bool
  deriving Repr

def article23Paragraph10eAssessment (caseData : Paragraph10eCase) : Assessment :=
  assessmentOf caseData.territorialCommissionListApproved

structure Paragraph10e1Case where
  unifiedPrecinctNumberingEstablishedAcrossSubject : Option Bool
  deriving Repr

def article23Paragraph10e1Assessment (caseData : Paragraph10e1Case) : Assessment :=
  assessmentOf caseData.unifiedPrecinctNumberingEstablishedAcrossSubject

/-- Paragraph 10(ж): lower-commission assistance. -/
structure Paragraph10zhCase where
  legalAssistanceProvided : Option Bool
  methodologicalAssistanceProvided : Option Bool
  organizationalTechnicalAssistanceProvided : Option Bool
  deriving Repr

def article23Paragraph10zhAssessment (caseData : Paragraph10zhCase) : Assessment :=
  allRequired
    [caseData.legalAssistanceProvided
    ,caseData.methodologicalAssistanceProvided
    ,caseData.organizationalTechnicalAssistanceProvided]

/-! Paragraph 10(з): hearing of subject executive and local-government
reports about the specified subject and municipal elections/referenda. -/

structure Paragraph10zCase where
  reportHearingHeld : Bool
  reportFromSubjectExecutiveOrLocalGovernment : Option Bool
  concernsSubjectOrLocalElectionOrReferendum : Option Bool
  deriving Repr

def article23Paragraph10zAssessment (caseData : Paragraph10zCase) : Assessment :=
  if !caseData.reportHearingHeld then .notApplicable
  else
    allRequired
      [caseData.reportFromSubjectExecutiveOrLocalGovernment
      ,caseData.concernsSubjectOrLocalElectionOrReferendum]

/-! Paragraph 10(и): the subject commission sets document-production
standards only when so instructed by the CEC. -/

structure Paragraph10iCase where
  cecAssignmentIssued : Bool
  standardsForVoterListsAndElectionReferendumDocumentsEstablished : Option Bool
  deriving Repr

def article23Paragraph10iAssessment (caseData : Paragraph10iCase) : Assessment :=
  if !caseData.cecAssignmentIssued then .notApplicable
  else assessmentOf caseData.standardsForVoterListsAndElectionReferendumDocumentsEstablished

/-! Paragraph 10(к): complaints about decisions/actions/inaction of lower
commissions entail consideration and a reasoned decision. -/

structure Paragraph10kCase where
  complaintReceived : Bool
  concernsLowerCommissionDecisionOrActionOrInaction : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article23Paragraph10kAssessment (caseData : Paragraph10kCase) : Assessment :=
  if !caseData.complaintReceived then .notApplicable
  else
    match assessmentOf caseData.concernsLowerCommissionDecisionOrActionOrInaction with
    | .satisfied => allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

/-! Paragraph 10(л): participation in state voter registration and in
formation/maintenance of the register. -/

structure Paragraph10lCase where
  participatesInStateRegistrationSystem : Option Bool
  participatesInRegistrationOfVotersAndReferendumParticipants : Option Bool
  participatesInFormationAndMaintenanceOfRegister : Option Bool
  deriving Repr

def article23Paragraph10lAssessment (caseData : Paragraph10lCase) : Assessment :=
  allRequired
    [caseData.participatesInStateRegistrationSystem
    ,caseData.participatesInRegistrationOfVotersAndReferendumParticipants
    ,caseData.participatesInFormationAndMaintenanceOfRegister]

/-! Paragraph 10(л.1): participation in political-party financial checks. -/

structure Paragraph10l1Case where
  participatesInCheckingConsolidatedPartyReports : Option Bool
  participatesInCheckingReceiptsAndExpenses : Option Bool
  participatesInControllingSourcesAndAmountsOfProperty : Option Bool
  participatesInInformingCitizensOfResults : Option Bool
  deriving Repr

def article23Paragraph10l1Assessment (caseData : Paragraph10l1Case) : Assessment :=
  allRequired
    [caseData.participatesInCheckingConsolidatedPartyReports
    ,caseData.participatesInCheckingReceiptsAndExpenses
    ,caseData.participatesInControllingSourcesAndAmountsOfProperty
    ,caseData.participatesInInformingCitizensOfResults]

/-! Paragraph 10(л.2): disability-population data is supplied only upon a
request from the commission organizing the relevant municipal election or
local referendum. -/

structure Paragraph10l2Case where
  requestFromLocalOrganizerReceived : Bool
  disabilityVoterAndReferendumParticipantCountsProvided : Option Bool
  disabilityGroupsSpecified : Option Bool
  deriving Repr

def article23Paragraph10l2Assessment (caseData : Paragraph10l2Case) : Assessment :=
  if !caseData.requestFromLocalOrganizerReceived then .notApplicable
  else
    allRequired
      [caseData.disabilityVoterAndReferendumParticipantCountsProvided
      ,caseData.disabilityGroupsSpecified]

/-! Paragraph 10(м): residual powers must be grounded in federal or subject
constitutional/statutory law. -/

structure Paragraph10mCase where
  residualPowerExercised : Bool
  basisInFederalOrSubjectConstitutionOrLaw : Option Bool
  deriving Repr

def article23Paragraph10mAssessment (caseData : Paragraph10mCase) : Assessment :=
  if !caseData.residualPowerExercised then .notApplicable
  else assessmentOf caseData.basisInFederalOrSubjectConstitutionOrLaw

/-! Paragraph 10.1: additional powers under Article 26(9.1) apply only when
the subject commission has assumed organizer functions for the administrative
center election or local referendum. -/

structure Paragraph101Case where
  subjectCommissionActsAsAdministrativeCenterOrganizer : Bool
  article26Paragraph9_1PowersPerformed : Option Bool
  deriving Repr

def article23Paragraph101Assessment (caseData : Paragraph101Case) : Assessment :=
  if !caseData.subjectCommissionActsAsAdministrativeCenterOrganizer then
    .notApplicable
  else
    assessmentOf caseData.article26Paragraph9_1PowersPerformed

/-! Paragraph 11: special complaint jurisdiction over local TIK decisions
and conduct in the listed municipal formations and for local elections or
referenda. The input describes a complaint alleging a rights violation; the
model does not assume that the allegation is already proven. -/

structure Paragraph11Case where
  complaintReceived : Bool
  concernsTerritorialCommissionOrItsOfficial : Option Bool
  territorialCommissionOrganizesCoveredMunicipalElectionOrReferendum : Option Bool
  complaintAllegesViolationOfElectoralOrReferendumRight : Option Bool
  article75Paragraph7ProcedureFollowed : Option Bool
  complaintConsidered : Option Bool
  deriving Repr

def article23Paragraph11Assessment (caseData : Paragraph11Case) : Assessment :=
  if !caseData.complaintReceived then .notApplicable
  else
    match allRequired
      [caseData.concernsTerritorialCommissionOrItsOfficial
      ,caseData.territorialCommissionOrganizesCoveredMunicipalElectionOrReferendum
      ,caseData.complaintAllegesViolationOfElectoralOrReferendumRight] with
    | .satisfied =>
        allRequired [caseData.article75Paragraph7ProcedureFollowed, caseData.complaintConsidered]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

/-! Paragraph 11.1: referral to the federal communications/media supervisory
authority is permissive. For municipal contests it must be based on material
sent by the commission organizing that local contest. -/

structure Paragraph111Case where
  referralFiled : Bool
  eventIsSubjectElectionOrReferendum : Option Bool
  eventIsLocalElectionOrReferendum : Option Bool
  cecProcedureFollowed : Option Bool
  informationTelecommunicationNetworkIncludingInternet : Option Bool
  illegalCampaignMaterialsMadeOrDistributed : Option Bool
  illegalElectionOrReferendumInformationDistributed : Option Bool
  organizingLocalCommissionForwardedMaterials : Option Bool
  addressedToFederalSupervisoryAuthority : Option Bool
  deriving Repr

def article23Paragraph111Assessment (caseData : Paragraph111Case) : Assessment :=
  if !caseData.referralFiled then .notApplicable
  else
    let coveredContest := orFact caseData.eventIsSubjectElectionOrReferendum
      caseData.eventIsLocalElectionOrReferendum
    let municipalMaterialBasis :=
      requiredWhen caseData.eventIsLocalElectionOrReferendum
        caseData.organizingLocalCommissionForwardedMaterials
    allRequired
      [coveredContest
      ,caseData.cecProcedureFollowed
      ,caseData.informationTelecommunicationNetworkIncludingInternet
      ,orFact caseData.illegalCampaignMaterialsMadeOrDistributed
          caseData.illegalElectionOrReferendumInformationDistributed
      ,municipalMaterialBasis
      ,caseData.addressedToFederalSupervisoryAuthority]

/-! Paragraph 12: an official printed publication is permitted, not mandatory. -/

structure Paragraph12Case where
  officialPrintedPublicationExists : Bool
  publicationIsOfficial : Option Bool
  deriving Repr

def article23Paragraph12Assessment (caseData : Paragraph12Case) : Assessment :=
  if !caseData.officialPrintedPublicationExists then .notApplicable
  else assessmentOf caseData.publicationIsOfficial

/-! Transition note for the wording of Article 23 introduced by Federal Law
No. 184-FZ: it applies to elections and referenda appointed after 29 May 2023. -/

def appointedAfterMay29_2023 (date : CivilDate) : Bool :=
  decide (2023 < date.year ∨
    (date.year = 2023 ∧
      (5 < date.month ∨ (date.month = 5 ∧ 29 < date.day))))

inductive Article23TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def article23TransitionAssessment (date : CivilDate) : Article23TransitionResult :=
  if !civilDateValid date then .invalidAppointmentDate
  else if appointedAfterMay29_2023 date then .currentWordingApplies
  else .earlierWordingMustBeResolved

/-! Legal force and source anchors are explicit for each structural node. -/

def provisionForces : Article23Provision → List PrescriptionForce
  | .p1 | .p2 | .p4 => [.ground, .procedure]
  | .p1_1 => [.permission, .delegation, .procedure]
  | .p3 => [.procedure, .exception]
  | .p5 | .p6 | .p7 | .p7a | .p7b => [.duty, .procedure]
  | .p8 => [.exception]
  | .p9 => [.duty]
  | .p91 => [.permission, .procedure, .prohibition]
  | .p10 => [.delegation]
  | .p10a | .p10b | .p10e | .p10e1 | .p10z | .p10k => [.power]
  | .p10v | .p10g | .p10d | .p10d1 | .p10zh | .p10l | .p10l1 | .p10l2 => [.duty, .power]
  | .p10i | .p10m | .p101 => [.delegation, .power]
  | .p11 => [.duty, .procedure]
  | .p111 | .p12 => [.permission, .power]

def provisionQuoteAnchor : Article23Provision → String
  | .p1 => "являются государственными органами субъектов Российской Федерации"
  | .p1_1 => "по решению ... согласованному с Центральной избирательной комиссией"
  | .p2 => "действуют на постоянной основе и являются юридическими лицами"
  | .p3 => "составляет пять лет"
  | .p4 => "не может быть менее 10 и более 14"
  | .p5 => "формирование ... осуществляется законодательным органом"
  | .p6 => "Половина членов ... назначается законодательным органом"
  | .p7 => "не менее одной второй от назначаемого ими числа членов"
  | .p7a => "федеральные списки кандидатов, допущенные к распределению депутатских мандатов"
  | .p7b => "списки кандидатов, допущенные к распределению депутатских мандатов в законодательном органе субъекта"
  | .p8 => "Пункт утратил силу"
  | .p9 => "не менее одного члена ... на основе ... предложений Центральной избирательной комиссии"
  | .p91 => "по ее мотивированному представлению"
  | .p10 => "Избирательная комиссия субъекта Российской Федерации:"
  | .p10a => "осуществляет ... контроль за соблюдением избирательных прав"
  | .p10b => "организует закупку технологического оборудования"
  | .p10v => "обеспечивает ... реализацию мероприятий"
  | .p10g => "единого порядка распределения эфирного времени и печатной площади"
  | .p10d => "организации финансирования подготовки и проведения выборов"
  | .p10d1 => "осуществляет расходование выделенных из федерального бюджета средств"
  | .p10e => "утверждает перечень территориальных комиссий"
  | .p10e1 => "устанавливает единую нумерацию избирательных участков"
  | .p10zh => "оказывает правовую, методическую, организационно-техническую помощь"
  | .p10z => "заслушивает сообщения исполнительных органов субъектов"
  | .p10i => "по поручению Центральной избирательной комиссии"
  | .p10k => "принимает ... мотивированные решения"
  | .p10l => "участвует в организации государственной системы регистрации"
  | .p10l1 => "проверки сводных финансовых отчетов"
  | .p10l2 => "по запросу ... сведения о численности"
  | .p10m => "осуществляет иные полномочия"
  | .p101 => "осуществляет полномочия, предусмотренные пунктом 9.1 статьи 26"
  | .p11 => "рассматривает жалобы на решения и действия"
  | .p111 => "вправе обращаться ... с представлением о пресечении распространения"
  | .p12 => "может иметь официальный печатный орган"

theorem every_article23_provision_has_a_legal_force :
    semanticProvisionInventory.all (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article23_provision_has_a_source_anchor :
    semanticProvisionInventory.all (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

theorem article23_p3_five_year_term_and_exception :
    article23Paragraph3Assessment
      { termLengthYears := 5
        electionCampaignInWhichCommissionParticipatesAtExpiry := some true
        referendumCampaignInWhichCommissionParticipatesAtExpiry := some false
        repeatOrAdditionalRegionalLegislatureElection := some true
        termExtendedUntilRelevantCampaignEnd := some false } = .satisfied ∧
    article23Paragraph3Assessment
      { termLengthYears := 4
        electionCampaignInWhichCommissionParticipatesAtExpiry := some false
        referendumCampaignInWhichCommissionParticipatesAtExpiry := some false
        repeatOrAdditionalRegionalLegislatureElection := some false
        termExtendedUntilRelevantCampaignEnd := none } = .violated := by
  decide

theorem article23_p4_member_count_closed_interval :
    article23Paragraph4Assessment
      { numberOfMembers := 10
        countEstablishedBySubjectConstitutionOrLaw := some true } = .satisfied ∧
    article23Paragraph4Assessment
      { numberOfMembers := 14
        countEstablishedBySubjectConstitutionOrLaw := some true } = .satisfied ∧
    article23Paragraph4Assessment
      { numberOfMembers := 15
        countEstablishedBySubjectConstitutionOrLaw := some true } = .violated := by
  decide

theorem article23_p6_appointments_must_be_equal :
    article23Paragraph6Assessment
      { appointedByLegislativeBody := 6
        appointedByHighestOfficial := 5
        totalMembers := 11 } = .violated := by
  rfl

theorem article23_p7_each_authority_has_its_own_half_quota :
    article23Paragraph7Assessment
      { appointedByLegislativeBody := 6
        legislativeBodyAppointmentsOnEligiblePartyProposals := 3
        appointedByHighestOfficial := 6
        highestOfficialAppointmentsOnEligiblePartyProposals := 2 } = .violated := by
  rfl

theorem article23_p9_cec_proposals_required_for_both_appointing_authorities :
    article23Paragraph9Assessment
      { legislativeBodyCecProposedAppointments := 1
        highestOfficialCecProposedAppointments := 0 } = .violated := by
  rfl

theorem article23_p10d1_funding_is_conditional_on_special_commission :
    article23Paragraph10d1Assessment
      { specialPrecinctCommissionsUnderArticle27Formed := some false
        federalFundsForTheirPowersSpent := none } = .notApplicable := by
  rfl

theorem article23_p10i_document_standards_require_cec_assignment :
    article23Paragraph10iAssessment
      { cecAssignmentIssued := false
        standardsForVoterListsAndElectionReferendumDocumentsEstablished := some false } =
        .notApplicable := by
  rfl

theorem article23_p10l2_data_is_request_driven :
    article23Paragraph10l2Assessment
      { requestFromLocalOrganizerReceived := false
        disabilityVoterAndReferendumParticipantCountsProvided := none
        disabilityGroupsSpecified := none } = .notApplicable := by
  rfl

theorem article23_p11_unrelated_complaint_does_not_trigger_special_jurisdiction :
    article23Paragraph11Assessment
      { complaintReceived := true
        concernsTerritorialCommissionOrItsOfficial := some false
        territorialCommissionOrganizesCoveredMunicipalElectionOrReferendum := some true
        complaintAllegesViolationOfElectoralOrReferendumRight := some true
        article75Paragraph7ProcedureFollowed := none
        complaintConsidered := none } = .notApplicable := by
  rfl

theorem article23_p111_referral_is_optional_and_information_grounds_are_alternative :
    article23Paragraph111Assessment
      { referralFiled := false
        eventIsSubjectElectionOrReferendum := none
        eventIsLocalElectionOrReferendum := none
        cecProcedureFollowed := none
        informationTelecommunicationNetworkIncludingInternet := none
        illegalCampaignMaterialsMadeOrDistributed := none
        illegalElectionOrReferendumInformationDistributed := none
        organizingLocalCommissionForwardedMaterials := none
        addressedToFederalSupervisoryAuthority := none } = .notApplicable ∧
    article23Paragraph111Assessment
      { referralFiled := true
        eventIsSubjectElectionOrReferendum := some true
        eventIsLocalElectionOrReferendum := some false
        cecProcedureFollowed := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some true
        illegalElectionOrReferendumInformationDistributed := some false
        organizingLocalCommissionForwardedMaterials := none
        addressedToFederalSupervisoryAuthority := some true } = .satisfied ∧
    article23Paragraph111Assessment
      { referralFiled := true
        eventIsSubjectElectionOrReferendum := some true
        eventIsLocalElectionOrReferendum := some false
        cecProcedureFollowed := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some false
        illegalElectionOrReferendumInformationDistributed := some false
        organizingLocalCommissionForwardedMaterials := none
        addressedToFederalSupervisoryAuthority := some true } = .violated := by
  decide

theorem article23_p111_local_referral_requires_organizer_material :
    article23Paragraph111Assessment
      { referralFiled := true
        eventIsSubjectElectionOrReferendum := some false
        eventIsLocalElectionOrReferendum := some true
        cecProcedureFollowed := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some true
        illegalElectionOrReferendumInformationDistributed := some false
        organizingLocalCommissionForwardedMaterials := some false
        addressedToFederalSupervisoryAuthority := some true } = .violated ∧
    article23Paragraph111Assessment
      { referralFiled := true
        eventIsSubjectElectionOrReferendum := some false
        eventIsLocalElectionOrReferendum := some true
        cecProcedureFollowed := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some true
        illegalElectionOrReferendumInformationDistributed := some false
        organizingLocalCommissionForwardedMaterials := some true
        addressedToFederalSupervisoryAuthority := some true } = .satisfied := by
  decide

theorem article23_transition_cutoff_is_strict :
    article23TransitionAssessment { year := 2023, month := 5, day := 29 } =
      .earlierWordingMustBeResolved ∧
    article23TransitionAssessment { year := 2023, month := 5, day := 30 } =
      .currentWordingApplies := by
  decide

theorem article23_unknown_facts_remain_unresolved :
    article23Paragraph2Assessment
      { operatesOnPermanentBasis := none, isLegalEntity := some true } =
        .unresolved := by
  rfl

end RFElectionLaw.Article23Semantics
