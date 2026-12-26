import RFElectionLaw.Article21
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 21 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 21:
https://www.consultant.ru/document/cons_doc_LAW_37119/fd0df9a51ab9cef22e50ec0cb752aecec0ed6a05/

Independent permitted-reference cross-check: GARANT:
https://base.garant.ru/57409112/b5dae26bebf2908c0e8dd3b8a66868fe/

The repository's base 67-FZ export remains a user-supplied HTTP copy without
TLS authentication. This module does not authenticate that export or advance
data/coverage.json.
-/

namespace RFElectionLaw.Article21Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- An unknown fact stays unknown; it is not silently treated as false. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

def allBooleans (values : List Bool) : Bool :=
  values.all (fun value => value)

/-! Stable semantic addresses for every paragraph and lettered subparagraph
represented by Article21.article21Coverage. -/

inductive Article21Provision where
  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p8 | p9
  | p9a | p9b | p9v | p9g | p9d | p9e | p9zh | p9z | p9i | p9k | p9l
  | p10 | p10_1 | p11 | p12 | p12_1 | p13 | p14 | p15
  deriving BEq, DecidableEq, Repr

def provisionId : Article21Provision → String
  | .p1 => "article-21/paragraph-1"
  | .p2 => "article-21/paragraph-2"
  | .p3 => "article-21/paragraph-3"
  | .p4 => "article-21/paragraph-4"
  | .p5 => "article-21/paragraph-5"
  | .p6 => "article-21/paragraph-6"
  | .p7 => "article-21/paragraph-7"
  | .p8 => "article-21/paragraph-8"
  | .p9 => "article-21/paragraph-9"
  | .p9a => "article-21/paragraph-9.a"
  | .p9b => "article-21/paragraph-9.b"
  | .p9v => "article-21/paragraph-9.v"
  | .p9g => "article-21/paragraph-9.g"
  | .p9d => "article-21/paragraph-9.d"
  | .p9e => "article-21/paragraph-9.e"
  | .p9zh => "article-21/paragraph-9.zh"
  | .p9z => "article-21/paragraph-9.z"
  | .p9i => "article-21/paragraph-9.i"
  | .p9k => "article-21/paragraph-9.k"
  | .p9l => "article-21/paragraph-9.l"
  | .p10 => "article-21/paragraph-10"
  | .p10_1 => "article-21/paragraph-10.1"
  | .p11 => "article-21/paragraph-11"
  | .p12 => "article-21/paragraph-12"
  | .p12_1 => "article-21/paragraph-12.1"
  | .p13 => "article-21/paragraph-13"
  | .p14 => "article-21/paragraph-14"
  | .p15 => "article-21/paragraph-15"

def semanticProvisionInventory : List Article21Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p6, .p7, .p8, .p9,
   .p9a, .p9b, .p9v, .p9g, .p9d, .p9e, .p9zh, .p9z, .p9i, .p9k, .p9l,
   .p10, .p10_1, .p11, .p12, .p12_1, .p13, .p14, .p15]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article21_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article21Coverage.expectedProvisionIds := by
  decide

theorem article21_structural_inventory_is_valid :
    RFElectionLaw.article21Coverage.valid = true := by
  decide

/-! Paragraphs 1–2: constitutional position, competence source, permanent
operation and legal personality. -/

structure Paragraph1Case where
  isFederalStateBody : Option Bool
  organizesElectionsOrReferenda : Option Bool
  actionWithinCecCompetence : Option Bool
  competenceEstablishedByThisOrAnotherFederalLaw : Option Bool
  deriving Repr

def article21Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [ caseData.isFederalStateBody
    , caseData.organizesElectionsOrReferenda
    , caseData.actionWithinCecCompetence
    , caseData.competenceEstablishedByThisOrAnotherFederalLaw
    ]

structure Paragraph2Case where
  operatesOnPermanentBasis : Option Bool
  isLegalEntity : Option Bool
  deriving Repr

def article21Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  allRequired [caseData.operatesOnPermanentBasis, caseData.isLegalEntity]

/-! Paragraph 3: five-year term; extension is triggered only if the ordinary
term expires during an election campaign or during the statutory referendum
period (from appointment of the Russian Federation referendum to the end of
that campaign), and the CEC organizes that campaign. -/

structure Paragraph3Case where
  termLengthYears : Nat
  electionCampaignActiveAtExpiry : Option Bool
  cecOrganizesElectionCampaign : Option Bool
  referendumPeriodActiveAtExpiry : Option Bool
  cecOrganizesReferendumCampaign : Option Bool
  termExtendedUntilCampaignEnd : Option Bool
  deriving Repr

def article21Paragraph3ExtensionTrigger (caseData : Paragraph3Case) : Option Bool :=
  orFact
    (andFact caseData.electionCampaignActiveAtExpiry caseData.cecOrganizesElectionCampaign)
    (andFact caseData.referendumPeriodActiveAtExpiry caseData.cecOrganizesReferendumCampaign)

def article21Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  allRequired
    [ some (caseData.termLengthYears == 5)
    , requiredWhen (article21Paragraph3ExtensionTrigger caseData)
        caseData.termExtendedUntilCampaignEnd
    ]

/-! Paragraph 4: 15 members, five appointed by each constitutional appointing
authority. Duma nominees may be proposed by factions, other deputy groups or
deputies; at most one appointee may represent the same deputy association.
Federation Council nominees must come from the stated regional bodies or
senior regional officials. -/

structure Paragraph4Case where
  dumaAppointmentCount : Nat
  federationCouncilAppointmentCount : Nat
  presidentAppointmentCount : Nat
  dumaNominationSourcesValid : Option Bool
  dumaAssociationIdentifiers : List (Option String)
  federationCouncilNominationSourcesValid : Option Bool
  deriving Repr

def article21Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  allRequired
    [ some (caseData.dumaAppointmentCount == 5)
    , some (caseData.federationCouncilAppointmentCount == 5)
    , some (caseData.presidentAppointmentCount == 5)
    , some (caseData.dumaAppointmentCount +
        caseData.federationCouncilAppointmentCount +
        caseData.presidentAppointmentCount == 15)
    , caseData.dumaNominationSourcesValid
    , some (caseData.dumaAssociationIdentifiers.length == 5)
    , some (decide (caseData.dumaAssociationIdentifiers.filterMap (fun association => association)).Nodup)
    , caseData.federationCouncilNominationSourcesValid
    ]

/-! Paragraph 5: higher education is required for every appointed CEC member. -/

structure Paragraph5Case where
  memberHigherEducationEvidence : List Bool
  deriving Repr

def article21Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  allRequired
    [ some (caseData.memberHigherEducationEvidence.length == 15)
    , some (allBooleans caseData.memberHigherEducationEvidence)
    ]

/-! Paragraph 6: each member's concrete direction is set by the CEC
Regulation, organized by that member, and carries responsibility for results. -/

structure Paragraph6Case where
  directionsDeterminedByCecRegulation : Option Bool
  assignedDirectionsOrganizedByMembers : Option Bool
  membersResponsibleForResults : Option Bool
  deriving Repr

def article21Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  allRequired
    [ caseData.directionsDeterminedByCecRegulation
    , caseData.assignedDirectionsOrganizedByMembers
    , caseData.membersResponsibleForResults
    ]

/-! Paragraph 7: secret election from the CEC membership; the age and
citizenship qualification belongs specifically to the Chair. -/

structure Paragraph7Case where
  chairElectedBySecretBallot : Option Bool
  deputyChairElectedBySecretBallot : Option Bool
  secretaryElectedBySecretBallot : Option Bool
  allThreeElectedFromCecMembership : Option Bool
  chairIsRussianCitizen : Option Bool
  chairAge : Nat
  deriving Repr

def article21Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  allRequired
    [ caseData.chairElectedBySecretBallot
    , caseData.deputyChairElectedBySecretBallot
    , caseData.secretaryElectedBySecretBallot
    , caseData.allThreeElectedFromCecMembership
    , caseData.chairIsRussianCitizen
    , some (decide (30 ≤ caseData.chairAge))
    ]

/-! Paragraph 8: the CEC is the organizing election commission for federal
state bodies and the referendum commission for a Russian Federation referendum. -/

structure Paragraph8Case where
  organizesFederalStateBodyElections : Option Bool
  organizesRussianFederationReferendum : Option Bool
  deriving Repr

def article21Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  allRequired
    [ caseData.organizesFederalStateBodyElections
    , caseData.organizesRussianFederationReferendum
    ]

/-! Paragraph 9(a): control over observance of electoral and referendum rights. -/

structure Paragraph9aCase where
  rightsObservanceControlPerformed : Option Bool
  deriving Repr

def article21Paragraph9aAssessment (caseData : Paragraph9aCase) : Assessment :=
  assessmentOf caseData.rightsObservanceControlPerformed

/-! Paragraph 9(b): development, approval and monitoring of precinct
technological-equipment standards; procurement is conditional on a federal
state-body election or a Russian Federation referendum. -/

structure Paragraph9bCase where
  equipmentStandardsDeveloped : Option Bool
  equipmentStandardsApproved : Option Bool
  complianceWithStandardsControlled : Option Bool
  federalElectionOrRussianReferendum : Option Bool
  equipmentProcurementOrganizedForFederalCampaign : Option Bool
  deriving Repr

def article21Paragraph9bAssessment (caseData : Paragraph9bCase) : Assessment :=
  allRequired
    [ caseData.equipmentStandardsDeveloped
    , caseData.equipmentStandardsApproved
    , caseData.complianceWithStandardsControlled
    , requiredWhen caseData.federalElectionOrRussianReferendum
        caseData.equipmentProcurementOrganizedForFederalCampaign
    ]

/-! Paragraph 9(cyrillic в): implementation of electoral events, development
of the electoral system, automation, legal culture, training and publications. -/

structure Paragraph9vCase where
  electionPreparationAndConduct : Option Bool
  referendumPreparationAndConduct : Option Bool
  electoralSystemDevelopment : Option Bool
  automationImplementationOperationAndDevelopment : Option Bool
  voterLegalCulture : Option Bool
  participantTraining : Option Bool
  necessaryPrintedPublications : Option Bool
  deriving Repr

def article21Paragraph9vAssessment (caseData : Paragraph9vCase) : Assessment :=
  allRequired
    [ caseData.electionPreparationAndConduct
    , caseData.referendumPreparationAndConduct
    , caseData.electoralSystemDevelopment
    , caseData.automationImplementationOperationAndDevelopment
    , caseData.voterLegalCulture
    , caseData.participantTraining
    , caseData.necessaryPrintedPublications
    ]

/-! Paragraph 9(г): uniform procedures for distributing airtime and print
space, determining voting/election/referendum outcomes and publishing them,
including on the Internet. -/

structure Paragraph9gCase where
  candidateAndAssociationCampaignMediaOrder : Option Bool
  referendumGroupsCampaignMediaOrder : Option Bool
  votingAndElectionReferendumOutcomeOrder : Option Bool
  publicationIncludingInternetOrder : Option Bool
  deriving Repr

def article21Paragraph9gAssessment (caseData : Paragraph9gCase) : Assessment :=
  allRequired
    [ caseData.candidateAndAssociationCampaignMediaOrder
    , caseData.referendumGroupsCampaignMediaOrder
    , caseData.votingAndElectionReferendumOutcomeOrder
    , caseData.publicationIncludingInternetOrder
    ]

/-! Paragraph 9(д): organizing financing, distributing federal funds and
controlling their targeted use. Funding for the special territorial e-voting
commission and Article 27(1.2-1) special precinct commissions is conditional
on those commissions being formed. -/

structure Paragraph9dCase where
  electionAndReferendumFinancingOrganized : Option Bool
  federalBudgetFundsDistributed : Option Bool
  specialTerritorialCommissionForRemoteElectronicVotingFormed : Option Bool
  fundsAllocatedToSpecialTerritorialCommission : Option Bool
  article27_1_2_1SpecialPrecinctCommissionsFormed : Option Bool
  fundsAllocatedToSpecialPrecinctCommissions : Option Bool
  targetedUseOfDistributedFundsControlled : Option Bool
  deriving Repr

def article21Paragraph9dAssessment (caseData : Paragraph9dCase) : Assessment :=
  allRequired
    [ caseData.electionAndReferendumFinancingOrganized
    , caseData.federalBudgetFundsDistributed
    , requiredWhen caseData.specialTerritorialCommissionForRemoteElectronicVotingFormed
        caseData.fundsAllocatedToSpecialTerritorialCommission
    , requiredWhen caseData.article27_1_2_1SpecialPrecinctCommissionsFormed
        caseData.fundsAllocatedToSpecialPrecinctCommissions
    , caseData.targetedUseOfDistributedFundsControlled
    ]

/-! Paragraph 9(e): legal, methodological and organizational-technical
assistance is assessed only when a commission needs that assistance. -/

structure Paragraph9eCase where
  assistanceNeeded : Option Bool
  legalAssistanceProvided : Option Bool
  methodologicalAssistanceProvided : Option Bool
  organizationalTechnicalAssistanceProvided : Option Bool
  deriving Repr

def article21Paragraph9eAssessment (caseData : Paragraph9eCase) : Assessment :=
  match caseData.assistanceNeeded with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.legalAssistanceProvided
        , caseData.methodologicalAssistanceProvided
        , caseData.organizationalTechnicalAssistanceProvided
        ]
  | none => .unresolved

/-! Paragraph 9(ж): international cooperation is a statutory direction of CEC
activity. The concrete-case input states whether circumstances call for
cooperation; lack of an applicable opportunity alone is not a violation. -/

structure Paragraph9zhCase where
  internationalCooperationRequiredInObservedCircumstances : Option Bool
  cooperationActivityPerformed : Option Bool
  activityWithinElectoralSystems : Option Bool
  deriving Repr

def article21Paragraph9zhAssessment (caseData : Paragraph9zhCase) : Assessment :=
  match caseData.internationalCooperationRequiredInObservedCircumstances with
  | some false => .notApplicable
  | some true => allRequired
      [ caseData.cooperationActivityPerformed
      , caseData.activityWithinElectoralSystems
      ]
  | none => .unresolved

/-! Paragraph 9(з): a report from a listed public authority on federal
elections or the Russian Federation referendum must be heard when received;
a report outside that scope does not activate this duty. -/

structure Paragraph9zCase where
  reportReceived : Option Bool
  reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment : Option Bool
  concernsFederalElectionOrRussianFederationReferendum : Option Bool
  reportHearingHeld : Option Bool
  deriving Repr

def article21Paragraph9zAssessment (caseData : Paragraph9zCase) : Assessment :=
  match caseData.reportReceived with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      match andFact
          caseData.reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment
          caseData.concernsFederalElectionOrRussianFederationReferendum with
      | some false => .notApplicable
      | none => .unresolved
      | some true => assessmentOf caseData.reportHearingHeld

/-! Paragraph 9(и): the subject of any standards issued under this competence
must be the listed electoral/referendum documents. -/

structure Paragraph9iCase where
  standardsIssued : Bool
  standardsConcernVoterOrReferendumParticipantLists : Option Bool
  standardsConcernOtherElectionDocuments : Option Bool
  standardsConcernReferendumPreparationDocuments : Option Bool
  deriving Repr

def article21Paragraph9iAssessment (caseData : Paragraph9iCase) : Assessment :=
  if caseData.standardsIssued then
    allRequired
      [ caseData.standardsConcernVoterOrReferendumParticipantLists
      , caseData.standardsConcernOtherElectionDocuments
      , caseData.standardsConcernReferendumPreparationDocuments
      ]
  else
    .notApplicable

/-! Paragraph 9(к): a complaint to the CEC about a subordinate commission's
decision, action or inaction requires consideration and a reasoned decision. -/

structure Paragraph9kCase where
  complaintReceived : Bool
  concernsSubordinateCommissionDecisionOrActionOrInaction : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article21Paragraph9kAssessment (caseData : Paragraph9kCase) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match assessmentOf caseData.concernsSubordinateCommissionDecisionOrActionOrInaction with
    | .satisfied =>
        allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

/-! Paragraph 9(л): residual CEC powers must have a basis in this or another
federal law. The clause does not itself create an unlimited competence. -/

structure Paragraph9lCase where
  residualPowerExercised : Bool
  basisInThisOrAnotherFederalLaw : Option Bool
  deriving Repr

def article21Paragraph9lAssessment (caseData : Paragraph9lCase) : Assessment :=
  if caseData.residualPowerExercised then
    assessmentOf caseData.basisInThisOrAnotherFederalLaw
  else
    .notApplicable

/-! Paragraph 10: special complaint jurisdiction over subject-commission
decisions/actions of officials during elections to subject state bodies,
subject referenda, local elections and local referenda, applying Article 75(7). -/

structure Paragraph10Case where
  complaintReceived : Bool
  concernsSubjectCommissionOrItsOfficial : Option Bool
  eventIsSubjectElectionSubjectReferendumLocalElectionOrLocalReferendum : Option Bool
  complaintAllegesViolationOfElectoralOrReferendumRight : Option Bool
  article75Paragraph7ProcedureFollowed : Option Bool
  complaintConsidered : Option Bool
  deriving Repr

def article21Paragraph10Assessment (caseData : Paragraph10Case) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match allRequired
      [ caseData.concernsSubjectCommissionOrItsOfficial
      , caseData.eventIsSubjectElectionSubjectReferendumLocalElectionOrLocalReferendum
      , caseData.complaintAllegesViolationOfElectoralOrReferendumRight
      ] with
    | .satisfied => allRequired
        [ caseData.article75Paragraph7ProcedureFollowed
        , caseData.complaintConsidered
        ]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

/-! Paragraph 10.1: optional referral to the federal communications/media
supervisory authority. It is not a duty to file a referral; if exercised,
the statutory campaign, distribution-medium and illegality grounds must exist. -/

structure Paragraph10_1Case where
  referralFiled : Bool
  federalElectionOrRussianFederationReferendum : Option Bool
  informationTelecommunicationNetworkIncludingInternet : Option Bool
  illegalCampaignMaterialsMadeOrDistributed : Option Bool
  illegalElectionOrReferendumInformationDistributed : Option Bool
  addressedToFederalSupervisoryAuthority : Option Bool
  deriving Repr

def article21Paragraph10_1Assessment (caseData : Paragraph10_1Case) : Assessment :=
  if caseData.referralFiled then
    allRequired
      [ caseData.federalElectionOrRussianFederationReferendum
      , caseData.informationTelecommunicationNetworkIncludingInternet
      , orFact caseData.illegalCampaignMaterialsMadeOrDistributed
          caseData.illegalElectionOrReferendumInformationDistributed
      , caseData.addressedToFederalSupervisoryAuthority
      ]
  else
    .notApplicable

/-! Paragraph 11: wage-setting power is bounded by the federal budget
appropriations and the applicable legislation. -/

structure Paragraph11Case where
  institutionsOrOrganizationsCreatedForCecActivityExist : Option Bool
  appropriationsProvidedByFederalBudgetLaw : Option Bool
  complianceWithApplicableLegislation : Option Bool
  wageAmountDetermined : Option Bool
  wagePaymentProcedureEstablished : Option Bool
  deriving Repr

def article21Paragraph11Assessment (caseData : Paragraph11Case) : Assessment :=
  match caseData.institutionsOrOrganizationsCreatedForCecActivityExist with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.appropriationsProvidedByFederalBudgetLaw
        , caseData.complianceWithApplicableLegislation
        , caseData.wageAmountDetermined
        , caseData.wagePaymentProcedureEstablished
        ]
  | none => .unresolved

/-! Paragraph 12: joint organization of the state voter-registration system
with subject commissions and interaction with the listed public bodies. The
CEC's participation includes forming and maintaining the voter register. -/

structure Paragraph12Case where
  systemOrganizedJointlyWithSubjectCommissions : Option Bool
  federalExecutiveInteraction : Option Bool
  subjectExecutiveInteraction : Option Bool
  localGovernmentInteraction : Option Bool
  localGovernmentOfficialsInteraction : Option Bool
  cecParticipatesInVoterRegistration : Option Bool
  voterAndReferendumParticipantRegisterFormedAndMaintained : Option Bool
  deriving Repr

def article21Paragraph12Assessment (caseData : Paragraph12Case) : Assessment :=
  allRequired
    [ caseData.systemOrganizedJointlyWithSubjectCommissions
    , caseData.federalExecutiveInteraction
    , caseData.subjectExecutiveInteraction
    , caseData.localGovernmentInteraction
    , caseData.localGovernmentOfficialsInteraction
    , caseData.cecParticipatesInVoterRegistration
    , caseData.voterAndReferendumParticipantRegisterFormedAndMaintained
    ]

/-! Paragraph 12.1: joint financial-report and receipts/expenses checks of
political parties, control over listed sources and amounts of party property,
and informing citizens about the results. -/

structure Paragraph12_1Case where
  checksPerformedJointlyWithSubjectCommissions : Option Bool
  consolidatedPartyFinancialReportsChecked : Option Bool
  receiptsAndExpensesInformationChecked : Option Bool
  sourcesAndAmountsOfEntryFeesMembershipFeesAndDonationsControlled : Option Bool
  citizensInformedOfCheckResults : Option Bool
  deriving Repr

def article21Paragraph12_1Assessment (caseData : Paragraph12_1Case) : Assessment :=
  allRequired
    [ caseData.checksPerformedJointlyWithSubjectCommissions
    , caseData.consolidatedPartyFinancialReportsChecked
    , caseData.receiptsAndExpensesInformationChecked
    , caseData.sourcesAndAmountsOfEntryFeesMembershipFeesAndDonationsControlled
    , caseData.citizensInformedOfCheckResults
    ]

/-! Paragraph 13: instructions are optional to issue, but an issued
instruction must address uniform application of 67-FZ, remain within CEC
competence and is binding. -/

structure Paragraph13Case where
  instructionIssued : Bool
  withinCecCompetence : Option Bool
  concernsUniformApplicationOf67FZ : Option Bool
  bindingForExecution : Option Bool
  deriving Repr

def article21Paragraph13Assessment (caseData : Paragraph13Case) : Assessment :=
  if caseData.instructionIssued then
    allRequired
      [ caseData.withinCecCompetence
      , caseData.concernsUniformApplicationOf67FZ
      , caseData.bindingForExecution
      ]
  else
    .notApplicable

/-! Paragraph 14: optional legal conclusions are limited to regional laws
and other regional normative acts and to the specified federal election laws. -/

structure Paragraph14Case where
  conclusionIssued : Bool
  actIsLawOrOtherNormativeActOfSubject : Option Bool
  conclusionTestsComplianceWith67FZOrOtherElectoralFederalLaw : Option Bool
  deriving Repr

def article21Paragraph14Assessment (caseData : Paragraph14Case) : Assessment :=
  if caseData.conclusionIssued then
    allRequired
      [ caseData.actIsLawOrOtherNormativeActOfSubject
      , caseData.conclusionTestsComplianceWith67FZOrOtherElectoralFederalLaw
      ]
  else
    .notApplicable

/-! Paragraph 15: both official publication channels are institutional
attributes of the CEC. -/

structure Paragraph15Case where
  hasOfficialPrintedPublication : Option Bool
  hasOfficialOnlinePublication : Option Bool
  deriving Repr

def article21Paragraph15Assessment (caseData : Paragraph15Case) : Assessment :=
  allRequired
    [ caseData.hasOfficialPrintedPublication
    , caseData.hasOfficialOnlinePublication
    ]

/-! Legal force and source anchors are retained separately from case
evaluation. Permissions and powers are not converted into unconditional
duties. -/

def provisionForces : Article21Provision → List PrescriptionForce
  | .p1 => [.duty, .delegation]
  | .p2 => [.ground]
  | .p3 => [.procedure, .exception]
  | .p4 => [.procedure, .duty]
  | .p5 => [.duty]
  | .p6 => [.duty]
  | .p7 => [.procedure, .ground]
  | .p8 => [.ground, .delegation]
  | .p9 => [.power]
  | .p9a => [.power]
  | .p9b => [.power, .duty, .procedure]
  | .p9v => [.duty]
  | .p9g => [.power, .procedure]
  | .p9d => [.power, .duty, .procedure]
  | .p9e => [.duty]
  | .p9zh => [.duty]
  | .p9z => [.power]
  | .p9i => [.power]
  | .p9k => [.duty, .procedure]
  | .p9l => [.delegation]
  | .p10 => [.duty, .procedure]
  | .p10_1 => [.permission, .power]
  | .p11 => [.power, .procedure]
  | .p12 => [.duty]
  | .p12_1 => [.duty, .power]
  | .p13 => [.permission, .power, .duty]
  | .p14 => [.permission, .power]
  | .p15 => [.ground]

def provisionQuoteAnchor : Article21Provision → String
  | .p1 => "является федеральным государственным органом"
  | .p2 => "действует на постоянной основе и является юридическим лицом"
  | .p3 => "составляет пять лет"
  | .p4 => "состоит из 15 членов"
  | .p5 => "должны иметь высшее образование"
  | .p6 => "организуют работу по конкретным направлениям"
  | .p7 => "избирают из своего состава тайным голосованием"
  | .p8 => "организующей выборы в федеральные органы государственной власти"
  | .p9 => "Центральная избирательная комиссия Российской Федерации:"
  | .p9a => "осуществляет контроль за соблюдением избирательных прав"
  | .p9b => "нормативов технологического оборудования"
  | .p9v => "обеспечивает реализацию мероприятий"
  | .p9g => "единого порядка распределения эфирного времени и печатной площади"
  | .p9d => "распределяет выделенные из федерального бюджета средства"
  | .p9e => "оказывает правовую, методическую, организационно-техническую помощь"
  | .p9zh => "осуществляет международное сотрудничество"
  | .p9z => "заслушивает сообщения федеральных органов исполнительной власти"
  | .p9i => "устанавливает нормативы, в соответствии с которыми изготавливаются списки"
  | .p9k => "принимает по указанным жалобам мотивированные решения"
  | .p9l => "осуществляет иные полномочия"
  | .p10 => "рассматривает жалобы на решения и действия"
  | .p10_1 => "вправе обращаться в федеральный орган исполнительной власти"
  | .p11 => "в пределах ассигнований"
  | .p12 => "формирует и ведет регистр избирателей"
  | .p12_1 => "проверку сводных финансовых отчетов"
  | .p13 => "вправе издавать инструкции"
  | .p14 => "вправе давать заключения о соответствии законов"
  | .p15 => "имеет официальный печатный орган и официальное сетевое издание"

theorem every_article21_provision_has_a_legal_force :
    semanticProvisionInventory.all (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article21_provision_has_a_source_anchor :
    semanticProvisionInventory.all (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Boundary and non-collapse theorems. -/

theorem article21_p3_five_year_term_is_exact :
    article21Paragraph3Assessment
      { termLengthYears := 5
        electionCampaignActiveAtExpiry := some false
        cecOrganizesElectionCampaign := some true
        referendumPeriodActiveAtExpiry := some false
        cecOrganizesReferendumCampaign := some true
        termExtendedUntilCampaignEnd := none } = .satisfied ∧
    article21Paragraph3Assessment
      { termLengthYears := 4
        electionCampaignActiveAtExpiry := some false
        cecOrganizesElectionCampaign := some true
        referendumPeriodActiveAtExpiry := some false
        cecOrganizesReferendumCampaign := some true
        termExtendedUntilCampaignEnd := none } = .violated := by
  decide

theorem article21_p3_extension_only_when_cec_organizes_campaign :
    article21Paragraph3Assessment
      { termLengthYears := 5
        electionCampaignActiveAtExpiry := some true
        cecOrganizesElectionCampaign := some false
        referendumPeriodActiveAtExpiry := some false
        cecOrganizesReferendumCampaign := some false
        termExtendedUntilCampaignEnd := some false } = .satisfied ∧
    article21Paragraph3Assessment
      { termLengthYears := 5
        electionCampaignActiveAtExpiry := some true
        cecOrganizesElectionCampaign := some true
        referendumPeriodActiveAtExpiry := some false
        cecOrganizesReferendumCampaign := some false
        termExtendedUntilCampaignEnd := some false } = .violated := by
  decide

theorem article21_p4_exact_fifteen_member_composition :
    article21Paragraph4Assessment
      { dumaAppointmentCount := 5
        federationCouncilAppointmentCount := 5
        presidentAppointmentCount := 5
        dumaNominationSourcesValid := some true
        dumaAssociationIdentifiers := [some "faction-a", some "faction-b", none, none, none]
        federationCouncilNominationSourcesValid := some true } = .satisfied := by
  decide

theorem article21_p4_rejects_two_duma_representatives_from_one_association :
    article21Paragraph4Assessment
      { dumaAppointmentCount := 5
        federationCouncilAppointmentCount := 5
        presidentAppointmentCount := 5
        dumaNominationSourcesValid := some true
        dumaAssociationIdentifiers := [some "faction-a", some "faction-a", none, none, none]
        federationCouncilNominationSourcesValid := some true } = .violated := by
  decide

theorem article21_p5_requires_education_for_all_fifteen_members :
    article21Paragraph5Assessment
      { memberHigherEducationEvidence := [true, true, true, true, true,
          true, true, true, true, true, true, true, true, true, false] } = .violated := by
  decide

theorem article21_p7_chair_age_boundary_is_thirty :
    article21Paragraph7Assessment
      { chairElectedBySecretBallot := some true
        deputyChairElectedBySecretBallot := some true
        secretaryElectedBySecretBallot := some true
        allThreeElectedFromCecMembership := some true
        chairIsRussianCitizen := some true
        chairAge := 29 } = .violated ∧
    article21Paragraph7Assessment
      { chairElectedBySecretBallot := some true
        deputyChairElectedBySecretBallot := some true
        secretaryElectedBySecretBallot := some true
        allThreeElectedFromCecMembership := some true
        chairIsRussianCitizen := some true
        chairAge := 30 } = .satisfied := by
  decide

theorem article21_p9b_procurement_is_limited_to_federal_campaigns :
    article21Paragraph9bAssessment
      { equipmentStandardsDeveloped := some true
        equipmentStandardsApproved := some true
        complianceWithStandardsControlled := some true
        federalElectionOrRussianReferendum := some false
        equipmentProcurementOrganizedForFederalCampaign := some false } = .satisfied ∧
    article21Paragraph9bAssessment
      { equipmentStandardsDeveloped := some true
        equipmentStandardsApproved := some true
        complianceWithStandardsControlled := some true
        federalElectionOrRussianReferendum := some true
        equipmentProcurementOrganizedForFederalCampaign := some false } = .violated := by
  decide

theorem article21_p9d_special_commission_funding_is_conditional :
    article21Paragraph9dAssessment
      { electionAndReferendumFinancingOrganized := some true
        federalBudgetFundsDistributed := some true
        specialTerritorialCommissionForRemoteElectronicVotingFormed := some false
        fundsAllocatedToSpecialTerritorialCommission := none
        article27_1_2_1SpecialPrecinctCommissionsFormed := some false
        fundsAllocatedToSpecialPrecinctCommissions := none
        targetedUseOfDistributedFundsControlled := some true } = .satisfied ∧
    article21Paragraph9dAssessment
      { electionAndReferendumFinancingOrganized := some true
        federalBudgetFundsDistributed := some true
        specialTerritorialCommissionForRemoteElectronicVotingFormed := some true
        fundsAllocatedToSpecialTerritorialCommission := some false
        article27_1_2_1SpecialPrecinctCommissionsFormed := some false
        fundsAllocatedToSpecialPrecinctCommissions := none
        targetedUseOfDistributedFundsControlled := some true } = .violated := by
  decide

theorem article21_p9zh_international_cooperation_is_not_an_unconditional_duty :
    article21Paragraph9zhAssessment
      { internationalCooperationRequiredInObservedCircumstances := some false
        cooperationActivityPerformed := none
        activityWithinElectoralSystems := none } = .notApplicable ∧
    article21Paragraph9zhAssessment
      { internationalCooperationRequiredInObservedCircumstances := some true
        cooperationActivityPerformed := some false
        activityWithinElectoralSystems := some true } = .violated := by
  decide

theorem article21_p9z_qualifying_report_must_be_heard :
    article21Paragraph9zAssessment
      { reportReceived := some true
        reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment := some true
        concernsFederalElectionOrRussianFederationReferendum := some true
        reportHearingHeld := some false } = .violated := by
  rfl

theorem article21_p9z_no_report_is_not_applicable :
    article21Paragraph9zAssessment
      { reportReceived := some false
        reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment := none
        concernsFederalElectionOrRussianFederationReferendum := none
        reportHearingHeld := none } = .notApplicable := by
  rfl

theorem article21_p9z_unrelated_report_does_not_trigger_hearing_duty :
    article21Paragraph9zAssessment
      { reportReceived := some true
        reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment := some true
        concernsFederalElectionOrRussianFederationReferendum := some false
        reportHearingHeld := some false } = .notApplicable := by
  rfl

theorem article21_p9z_unknown_trigger_or_hearing_stays_unresolved :
    article21Paragraph9zAssessment
      { reportReceived := none
        reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment := some true
        concernsFederalElectionOrRussianFederationReferendum := some true
        reportHearingHeld := some false } = .unresolved ∧
    article21Paragraph9zAssessment
      { reportReceived := some true
        reportFromFederalExecutiveRegionalExecutiveOrLocalGovernment := some true
        concernsFederalElectionOrRussianFederationReferendum := some true
        reportHearingHeld := none } = .unresolved := by
  decide


theorem article21_p9k_requires_reasoned_decision_on_covered_complaint :
    article21Paragraph9kAssessment
      { complaintReceived := true
        concernsSubordinateCommissionDecisionOrActionOrInaction := some true
        complaintConsidered := some true
        reasonedDecisionAdopted := some false } = .violated := by
  rfl

theorem article21_p10_is_not_triggered_by_unrelated_complaint :
    article21Paragraph10Assessment
      { complaintReceived := true
        concernsSubjectCommissionOrItsOfficial := some false
        eventIsSubjectElectionSubjectReferendumLocalElectionOrLocalReferendum := some true
        complaintAllegesViolationOfElectoralOrReferendumRight := some true
        article75Paragraph7ProcedureFollowed := none
        complaintConsidered := none } = .notApplicable := by
  rfl

theorem article21_p10_requires_article75_paragraph7_procedure :
    article21Paragraph10Assessment
      { complaintReceived := true
        concernsSubjectCommissionOrItsOfficial := some true
        eventIsSubjectElectionSubjectReferendumLocalElectionOrLocalReferendum := some true
        complaintAllegesViolationOfElectoralOrReferendumRight := some true
        article75Paragraph7ProcedureFollowed := some false
        complaintConsidered := some true } = .violated := by
  rfl

theorem article21_p10_1_is_permission_not_a_duty_to_file :
    article21Paragraph10_1Assessment
      { referralFiled := false
        federalElectionOrRussianFederationReferendum := none
        informationTelecommunicationNetworkIncludingInternet := none
        illegalCampaignMaterialsMadeOrDistributed := none
        illegalElectionOrReferendumInformationDistributed := none
        addressedToFederalSupervisoryAuthority := none } = .notApplicable := by
  rfl

theorem article21_p10_1_illegal_materials_and_information_are_alternatives :
    article21Paragraph10_1Assessment
      { referralFiled := true
        federalElectionOrRussianFederationReferendum := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some true
        illegalElectionOrReferendumInformationDistributed := some false
        addressedToFederalSupervisoryAuthority := some true } = .satisfied ∧
    article21Paragraph10_1Assessment
      { referralFiled := true
        federalElectionOrRussianFederationReferendum := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some false
        illegalElectionOrReferendumInformationDistributed := some true
        addressedToFederalSupervisoryAuthority := some true } = .satisfied ∧
    article21Paragraph10_1Assessment
      { referralFiled := true
        federalElectionOrRussianFederationReferendum := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some false
        illegalElectionOrReferendumInformationDistributed := some false
        addressedToFederalSupervisoryAuthority := some true } = .violated := by
  decide

theorem article21_p11_wage_powers_require_appropriations :
    article21Paragraph11Assessment
      { institutionsOrOrganizationsCreatedForCecActivityExist := some true
        appropriationsProvidedByFederalBudgetLaw := some false
        complianceWithApplicableLegislation := some true
        wageAmountDetermined := some true
        wagePaymentProcedureEstablished := some true } = .violated := by
  rfl

theorem article21_p13_instruction_is_optional_but_binding_when_issued :
    article21Paragraph13Assessment
      { instructionIssued := false
        withinCecCompetence := none
        concernsUniformApplicationOf67FZ := none
        bindingForExecution := none } = .notApplicable ∧
    article21Paragraph13Assessment
      { instructionIssued := true
        withinCecCompetence := some true
        concernsUniformApplicationOf67FZ := some true
        bindingForExecution := some false } = .violated := by
  decide

theorem article21_unknown_facts_remain_unresolved :
    article21Paragraph2Assessment
      { operatesOnPermanentBasis := none
        isLegalEntity := some true } = .unresolved := by
  rfl

end RFElectionLaw.Article21Semantics
