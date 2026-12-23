import RFElectionLaw.Article26
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 26 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 26:
https://www.consultant.ru/document/cons_doc_LAW_37119/531adf2c7f0e99b59e0887d8a7a25496949656d/

Independent permitted-reference cross-check: GARANT:
https://base.garant.ru/184566/3ac805f6d87af32d44de92b042d51285/

The Article 26 wording introduced by Federal Law No. 184-FZ of 29 May 2023
applies to legal relations connected with elections and referenda appointed
after 29 May 2023. The repository's base 67-FZ source remains a user-supplied
HTTP export without TLS authentication; this module does not authenticate
that export or advance data/coverage.json.
-/

namespace RFElectionLaw.Article26Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- Conditional requirements do not activate when their trigger is known false. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

inductive Article26Provision where
  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p7a | p7b | p7v
  | p8 | p8_1 | p9 | p9a | p9b | p9v | p9g | p9d | p9e | p9zh
  | p9z | p9z1 | p9i | p9_1 | p9_1a | p9_1b | p9_1v | p9_1g
  | p9_1d | p9_1e | p9_1zh | p9_1z | p9_1i | p9_1k | p9_1l | p10
  deriving BEq, DecidableEq, Repr

def provisionId : Article26Provision → String
  | .p1 => "article-26/paragraph-1"
  | .p2 => "article-26/paragraph-2"
  | .p3 => "article-26/paragraph-3"
  | .p4 => "article-26/paragraph-4"
  | .p5 => "article-26/paragraph-5"
  | .p6 => "article-26/paragraph-6"
  | .p7 => "article-26/paragraph-7"
  | .p7a => "article-26/paragraph-7.a"
  | .p7b => "article-26/paragraph-7.b"
  | .p7v => "article-26/paragraph-7.v"
  | .p8 => "article-26/paragraph-8"
  | .p8_1 => "article-26/paragraph-8.1"
  | .p9 => "article-26/paragraph-9"
  | .p9a => "article-26/paragraph-9.a"
  | .p9b => "article-26/paragraph-9.b"
  | .p9v => "article-26/paragraph-9.v"
  | .p9g => "article-26/paragraph-9.g"
  | .p9d => "article-26/paragraph-9.d"
  | .p9e => "article-26/paragraph-9.e"
  | .p9zh => "article-26/paragraph-9.zh"
  | .p9z => "article-26/paragraph-9.z"
  | .p9z1 => "article-26/paragraph-9.z1"
  | .p9i => "article-26/paragraph-9.i"
  | .p9_1 => "article-26/paragraph-9.1"
  | .p9_1a => "article-26/paragraph-9.1.a"
  | .p9_1b => "article-26/paragraph-9.1.b"
  | .p9_1v => "article-26/paragraph-9.1.v"
  | .p9_1g => "article-26/paragraph-9.1.g"
  | .p9_1d => "article-26/paragraph-9.1.d"
  | .p9_1e => "article-26/paragraph-9.1.e"
  | .p9_1zh => "article-26/paragraph-9.1.zh"
  | .p9_1z => "article-26/paragraph-9.1.z"
  | .p9_1i => "article-26/paragraph-9.1.i"
  | .p9_1k => "article-26/paragraph-9.1.k"
  | .p9_1l => "article-26/paragraph-9.1.l"
  | .p10 => "article-26/paragraph-10"

def semanticProvisionInventory : List Article26Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p6, .p7, .p7a, .p7b, .p7v,
   .p8, .p8_1, .p9, .p9a, .p9b, .p9v, .p9g, .p9d, .p9e, .p9zh,
   .p9z, .p9z1, .p9i, .p9_1, .p9_1a, .p9_1b, .p9_1v, .p9_1g,
   .p9_1d, .p9_1e, .p9_1zh, .p9_1z, .p9_1i, .p9_1k, .p9_1l, .p10]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article26_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article26Coverage.expectedProvisionIds := by
  decide

theorem article26_structural_inventory_is_valid :
    RFElectionLaw.article26Coverage.valid = true := by
  decide

/-! Paragraphs 1–2: subject law determines the institutional place of a TIK;
a TIK is permanent. -/

structure Paragraph1Case where
  subjectLawDeterminesPositionInRegionalPublicAuthoritySystem : Option Bool
  deriving Repr

def article26Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  assessmentOf caseData.subjectLawDeterminesPositionInRegionalPublicAuthoritySystem

structure Paragraph2Case where
  tikOperatesOnPermanentBasis : Option Bool
  deriving Repr

def article26Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  assessmentOf caseData.tikOperatesOnPermanentBasis

/-! Paragraph 3: five-year term; campaign extension applies when the TIK
participates in the relevant election/referendum campaign. Early termination
is a separate permission, available after abolition of the administrative
unit or municipal transformation, by the subject commission in agreement
with the CEC. -/

structure Paragraph3Case where
  ordinaryTermYears : Nat
  electionCampaignAtExpiry : Option Bool
  tikParticipatesInElectionCampaign : Option Bool
  referendumAppointedAndCampaignOngoingAtExpiry : Option Bool
  tikParticipatesInReferendumCampaign : Option Bool
  termExtendedUntilRelevantCampaignEnd : Option Bool
  earlyTerminationRequested : Bool
  administrativeTerritorialUnitAbolished : Option Bool
  municipalityTransformed : Option Bool
  decisionMadeBySubjectElectionCommission : Option Bool
  centralCommissionAgreementObtained : Option Bool
  deriving Repr

def article26Paragraph3ExtensionTrigger (caseData : Paragraph3Case) : Option Bool :=
  orFact
    (andFact caseData.electionCampaignAtExpiry
      caseData.tikParticipatesInElectionCampaign)
    (andFact caseData.referendumAppointedAndCampaignOngoingAtExpiry
      caseData.tikParticipatesInReferendumCampaign)

def article26Paragraph3EarlyTerminationAssessment (caseData : Paragraph3Case) : Assessment :=
  if !caseData.earlyTerminationRequested then
    .notApplicable
  else
    allRequired
      [ orFact caseData.administrativeTerritorialUnitAbolished
          caseData.municipalityTransformed
      , caseData.decisionMadeBySubjectElectionCommission
      , caseData.centralCommissionAgreementObtained
      ]

def article26Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  allRequired
    [ some (caseData.ordinaryTermYears == 5)
    , requiredWhen (article26Paragraph3ExtensionTrigger caseData)
        caseData.termExtendedUntilRelevantCampaignEnd
    , assessmentAsRequiredFact (article26Paragraph3EarlyTerminationAssessment caseData)
    ]

/-! Paragraph 4: legal-person status is permissive and must have been granted
by subject law; the federal statute does not make every TIK a legal person. -/

structure Paragraph4Case where
  subjectLawGrantsLegalPersonStatus : Option Bool
  tikHasLegalPersonStatus : Option Bool
  deriving Repr

def article26Paragraph4Assessment (caseData : Paragraph4Case) : Assessment :=
  match caseData.subjectLawGrantsLegalPersonStatus with
  | some false => .notApplicable
  | some true => assessmentOf caseData.tikHasLegalPersonStatus
  | none => .unresolved

/-! Paragraph 5: five to fourteen deciding-vote members, inclusive. -/

structure Paragraph5Case where
  decidingVoteMemberCount : Nat
  deriving Repr

def article26Paragraph5Assessment (caseData : Paragraph5Case) : Assessment :=
  assessmentOf (some
    (5 ≤ caseData.decidingVoteMemberCount &&
      caseData.decidingVoteMemberCount ≤ 14))

/-! Paragraph 6: the subject election commission forms TIKs using the
proposal categories cross-referenced by Article 22(2), municipal bodies,
voter assemblies and the previous TIK. -/

structure Paragraph6Case where
  formedBySubjectElectionCommission : Option Bool
  article22Paragraph2ProposalsConsidered : Option Bool
  municipalRepresentativeBodyProposalsReceived : Option Bool
  municipalRepresentativeBodyProposalsConsidered : Option Bool
  voterAssemblyProposalsReceived : Option Bool
  voterAssemblyProposalsConsidered : Option Bool
  previousTikProposalsReceived : Option Bool
  previousTikProposalsConsidered : Option Bool
  deriving Repr

def article26Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  allRequired
    [ caseData.formedBySubjectElectionCommission
    , caseData.article22Paragraph2ProposalsConsidered
    , requiredWhen caseData.municipalRepresentativeBodyProposalsReceived
        caseData.municipalRepresentativeBodyProposalsConsidered
    , requiredWhen caseData.voterAssemblyProposalsReceived
        caseData.voterAssemblyProposalsConsidered
    , requiredWhen caseData.previousTikProposalsReceived
        caseData.previousTikProposalsConsidered
    ]

/-! Paragraph 7 and subparagraphs: at least half the total members must be
appointed on the three specified classes of political-party/electoral-
association proposals. Each class remains independently represented. -/

structure Paragraph7Case where
  totalMembers : Nat
  appointedOnEligibleProposal : Nat
  deriving Repr

def article26Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  assessmentOf (some
    (caseData.totalMembers > 0 &&
      2 * caseData.appointedOnEligibleProposal ≥ caseData.totalMembers))

structure Paragraph7aCase where
  nominationUsedForMandatoryShare : Bool
  federalPartyListAdmittedToDumaMandateDistribution : Option Bool
  deriving Repr

def article26Paragraph7aAssessment (caseData : Paragraph7aCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.federalPartyListAdmittedToDumaMandateDistribution
  else
    .notApplicable

structure Paragraph7bCase where
  nominationUsedForMandatoryShare : Bool
  regionalPartyListAdmittedToSubjectLegislatureMandateDistribution : Option Bool
  deriving Repr

def article26Paragraph7bAssessment (caseData : Paragraph7bCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.regionalPartyListAdmittedToSubjectLegislatureMandateDistribution
  else
    .notApplicable

structure Paragraph7vCase where
  nominationUsedForMandatoryShare : Bool
  municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution : Option Bool
  deriving Repr

def article26Paragraph7vAssessment (caseData : Paragraph7vCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution
  else
    .notApplicable

/-! Paragraph 8: four distinct formation routes are kept separate:
multiple TIKs in a populous administrative unit; TIKs directing ship/polar
station precinct commissions; TIKs directing overseas precinct commissions;
and special TIKs for remote electronic voting. -/

structure Paragraph8Case where
  multipleTiksFormedInOneAdministrativeUnit : Bool
  numberOfVotersLarge : Option Bool
  decisionMadeBySubjectCommission : Option Bool
  centralCommissionAgreementForMultipleTiks : Option Bool
  tikForShipOrPolarPrecinctsFormed : Bool
  shipOrPolarPrecinctsExist : Option Bool
  formedBySubjectCommissionForShipOrPolarPrecincts : Option Bool
  tikForOverseasPrecinctsFormed : Bool
  overseasPrecinctsExist : Option Bool
  overseasFormationAllowedByFederalLaw : Option Bool
  formedByCecForOverseasPrecincts : Option Bool
  specialTikForRemoteElectronicVotingFormed : Bool
  remoteVotingTikFormedByCec : Option Bool
  remoteVotingTikFormedBySubjectCommission : Option Bool
  cecAgreementForSubjectCommissionRemoteVotingTik : Option Bool
  deriving Repr

def article26Paragraph8MultipleTikAssessment (caseData : Paragraph8Case) : Assessment :=
  if !caseData.multipleTiksFormedInOneAdministrativeUnit then
    .notApplicable
  else
    allRequired
      [ caseData.numberOfVotersLarge
      , caseData.decisionMadeBySubjectCommission
      , caseData.centralCommissionAgreementForMultipleTiks
      ]

def article26Paragraph8ShipAndPolarAssessment (caseData : Paragraph8Case) : Assessment :=
  if !caseData.tikForShipOrPolarPrecinctsFormed then
    .notApplicable
  else
    allRequired
      [ caseData.shipOrPolarPrecinctsExist
      , caseData.formedBySubjectCommissionForShipOrPolarPrecincts
      ]

def article26Paragraph8OverseasAssessment (caseData : Paragraph8Case) : Assessment :=
  if !caseData.tikForOverseasPrecinctsFormed then
    .notApplicable
  else
    allRequired
      [ caseData.overseasPrecinctsExist
      , caseData.overseasFormationAllowedByFederalLaw
      , caseData.formedByCecForOverseasPrecincts
      ]

def article26Paragraph8RemoteVotingAssessment (caseData : Paragraph8Case) : Assessment :=
  if !caseData.specialTikForRemoteElectronicVotingFormed then
    .notApplicable
  else
    allRequired
      [ orFact caseData.remoteVotingTikFormedByCec
          (andFact caseData.remoteVotingTikFormedBySubjectCommission
            caseData.cecAgreementForSubjectCommissionRemoteVotingTik)
      ]

def article26Paragraph8Assessment (caseData : Paragraph8Case) : Assessment :=
  allRequired
    [ assessmentAsRequiredFact (article26Paragraph8MultipleTikAssessment caseData)
    , assessmentAsRequiredFact (article26Paragraph8ShipAndPolarAssessment caseData)
    , assessmentAsRequiredFact (article26Paragraph8OverseasAssessment caseData)
    , assessmentAsRequiredFact (article26Paragraph8RemoteVotingAssessment caseData)
    ]

/-! Paragraph 8.1: CEC forms the separate TIK for a federal territory. Its
hierarchical status depends on the type of election/referendum being held. -/

inductive FederalTerritoryCommissionRole where
  | organizerOfFederalTerritoryPublicAuthorityElection
  | higherThanOtherFederalTerritoryCommissions
  | lowerThanSubjectCommission
  | lowerThanDistrictCommission
  deriving BEq, DecidableEq, Repr

structure Paragraph8_1Case where
  separateFederalTerritoryTikFormedByCec : Option Bool
  publicAuthorityElectionInFederalTerritory : Option Bool
  higherThanOtherCommissionsOnFederalTerritory : Option Bool
  subjectElectionOrReferendum : Option Bool
  lowerThanSubjectCommissionOrDistrictCommission : Option Bool
  deriving Repr

def article26Paragraph8_1Assessment (caseData : Paragraph8_1Case) : Assessment :=
  allRequired
    [ caseData.separateFederalTerritoryTikFormedByCec
    , requiredWhen caseData.publicAuthorityElectionInFederalTerritory
        caseData.higherThanOtherCommissionsOnFederalTerritory
    , requiredWhen caseData.subjectElectionOrReferendum
        caseData.lowerThanSubjectCommissionOrDistrictCommission
    ]

/-! Paragraph 9(a)-(i), with the distinct local-election complaint jurisdiction
in subparagraph (з.1). -/

structure Paragraph9aCase where
  electoralAndReferendumRightsControlPerformed : Option Bool
  deriving Repr

def article26Paragraph9aAssessment (caseData : Paragraph9aCase) : Assessment :=
  assessmentOf caseData.electoralAndReferendumRightsControlPerformed

structure Paragraph9bCase where
  precinctEquipmentStandardsComplianceEnsured : Option Bool
  deriving Repr

def article26Paragraph9bAssessment (caseData : Paragraph9bCase) : Assessment :=
  assessmentOf caseData.precinctEquipmentStandardsComplianceEnsured

structure Paragraph9vCase where
  electionAndReferendumPreparationMeasures : Option Bool
  electoralSystemDevelopment : Option Bool
  automationImplementationOperationAndDevelopment : Option Bool
  voterLegalCultureAndParticipantTraining : Option Bool
  necessaryPrintedPublicationsProvided : Option Bool
  deriving Repr

def article26Paragraph9vAssessment (caseData : Paragraph9vCase) : Assessment :=
  allRequired
    [ caseData.electionAndReferendumPreparationMeasures
    , caseData.electoralSystemDevelopment
    , caseData.automationImplementationOperationAndDevelopment
    , caseData.voterLegalCultureAndParticipantTraining
    , caseData.necessaryPrintedPublicationsProvided
    ]

structure Paragraph9gCase where
  uniformOutcomeDeterminationOrderEnsured : Option Bool
  deriving Repr

def article26Paragraph9gAssessment (caseData : Paragraph9gCase) : Assessment :=
  assessmentOf caseData.uniformOutcomeDeterminationOrderEnsured

structure Paragraph9dCase where
  federalFundsAllocatedForElectionOrReferendum : Option Bool
  federalFundsDistributedByTik : Option Bool
  subjectBudgetFundsAllocatedForElectionOrReferendum : Option Bool
  subjectBudgetFundsDistributedByTik : Option Bool
  subjectOrFederalTerritoryBudgetFundsForFederalElection : Option Bool
  assistanceFundsDistributedByTik : Option Bool
  targetedUseOfAllAllocatedFundsControlled : Option Bool
  deriving Repr

def article26Paragraph9dAssessment (caseData : Paragraph9dCase) : Assessment :=
  allRequired
    [ requiredWhen caseData.federalFundsAllocatedForElectionOrReferendum
        caseData.federalFundsDistributedByTik
    , requiredWhen caseData.subjectBudgetFundsAllocatedForElectionOrReferendum
        caseData.subjectBudgetFundsDistributedByTik
    , requiredWhen caseData.subjectOrFederalTerritoryBudgetFundsForFederalElection
        caseData.assistanceFundsDistributedByTik
    , requiredWhen
        (orFact caseData.federalFundsAllocatedForElectionOrReferendum
          (orFact caseData.subjectBudgetFundsAllocatedForElectionOrReferendum
            caseData.subjectOrFederalTerritoryBudgetFundsForFederalElection))
        caseData.targetedUseOfAllAllocatedFundsControlled
    ]

structure Paragraph9eCase where
  lowerCommissionNeedsMethodologicalOrTechnicalAssistance : Option Bool
  methodologicalAssistanceProvided : Option Bool
  organizationalTechnicalAssistanceProvided : Option Bool
  deriving Repr

def article26Paragraph9eAssessment (caseData : Paragraph9eCase) : Assessment :=
  match caseData.lowerCommissionNeedsMethodologicalOrTechnicalAssistance with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.methodologicalAssistanceProvided
        , caseData.organizationalTechnicalAssistanceProvided
        ]
  | none => .unresolved

structure Paragraph9zhCase where
  reportHearingHeld : Bool
  reportFromSubjectExecutiveOrLocalGovernment : Option Bool
  concernsPreparationOrConductOfElectionOrReferendum : Option Bool
  deriving Repr

def article26Paragraph9zhAssessment (caseData : Paragraph9zhCase) : Assessment :=
  if caseData.reportHearingHeld then
    allRequired
      [ caseData.reportFromSubjectExecutiveOrLocalGovernment
      , caseData.concernsPreparationOrConductOfElectionOrReferendum
      ]
  else
    .notApplicable

structure Paragraph9zCase where
  complaintReceived : Bool
  concernsLowerCommissionDecisionActionOrInaction : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article26Paragraph9zAssessment (caseData : Paragraph9zCase) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match assessmentOf caseData.concernsLowerCommissionDecisionActionOrInaction with
    | .satisfied =>
        allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

structure Paragraph9z1Case where
  complaintReceived : Bool
  concernsMunicipalOrganizingCommissionOrItsOfficial : Option Bool
  concernsMunicipalElectionOrLocalReferendum : Option Bool
  complaintAllegesViolationOfElectoralOrReferendumRights : Option Bool
  article75Paragraph7ProcedureFollowed : Option Bool
  complaintConsidered : Option Bool
  deriving Repr

def article26Paragraph9z1Assessment (caseData : Paragraph9z1Case) : Assessment :=
  if !caseData.complaintReceived then
    .notApplicable
  else
    match allRequired
      [ caseData.concernsMunicipalOrganizingCommissionOrItsOfficial
      , caseData.concernsMunicipalElectionOrLocalReferendum
      , caseData.complaintAllegesViolationOfElectoralOrReferendumRights
      ] with
    | .satisfied =>
        allRequired [caseData.article75Paragraph7ProcedureFollowed, caseData.complaintConsidered]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

structure Paragraph9iCase where
  residualPowerExercised : Bool
  basisInThisOrAnotherFederalLawOrSubjectLawOrCharter : Option Bool
  deriving Repr

def article26Paragraph9iAssessment (caseData : Paragraph9iCase) : Assessment :=
  if caseData.residualPowerExercised then
    assessmentOf caseData.basisInThisOrAnotherFederalLawOrSubjectLawOrCharter
  else
    .notApplicable

/-! Paragraph 9.1(a)-(l): additional powers of a TIK which organizes municipal
elections/local referendum. They are separate from the general p. 9 powers. -/

structure Paragraph9_1Case where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  deriving Repr

def article26Paragraph9_1Trigger (caseData : Paragraph9_1Case) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    .satisfied
  else
    .notApplicable

structure Paragraph9_1aCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  organizationAndPreparationPerformed : Option Bool
  deriving Repr

def article26Paragraph9_1aAssessment (caseData : Paragraph9_1aCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    assessmentOf caseData.organizationAndPreparationPerformed
  else
    .notApplicable

structure Paragraph9_1bCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  electoralAndReferendumRightsControlPerformed : Option Bool
  deriving Repr

def article26Paragraph9_1bAssessment (caseData : Paragraph9_1bCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    assessmentOf caseData.electoralAndReferendumRightsControlPerformed
  else
    .notApplicable

structure Paragraph9_1vCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  electionAndReferendumPreparationMeasures : Option Bool
  necessaryPrintedPublicationsProvided : Option Bool
  deriving Repr

def article26Paragraph9_1vAssessment (caseData : Paragraph9_1vCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    allRequired
      [ caseData.electionAndReferendumPreparationMeasures
      , caseData.necessaryPrintedPublicationsProvided
      ]
  else
    .notApplicable

structure Paragraph9_1gCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  candidateAndAssociationMediaDistributionOrder : Option Bool
  referendumGroupMediaDistributionOrder : Option Bool
  deriving Repr

def article26Paragraph9_1gAssessment (caseData : Paragraph9_1gCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    allRequired
      [ caseData.candidateAndAssociationMediaDistributionOrder
      , caseData.referendumGroupMediaDistributionOrder
      ]
  else
    .notApplicable

structure Paragraph9_1dCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  uniformOutcomeDeterminationOrderEnsured : Option Bool
  deriving Repr

def article26Paragraph9_1dAssessment (caseData : Paragraph9_1dCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    assessmentOf caseData.uniformOutcomeDeterminationOrderEnsured
  else
    .notApplicable

structure Paragraph9_1eCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  uniformOutcomePublicationOrderEnsured : Option Bool
  deriving Repr

def article26Paragraph9_1eAssessment (caseData : Paragraph9_1eCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    assessmentOf caseData.uniformOutcomePublicationOrderEnsured
  else
    .notApplicable

structure Paragraph9_1zhCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  localElectionOrReferendumFinancingRequired : Option Bool
  financingOrganized : Option Bool
  localBudgetFundsAllocated : Option Bool
  localBudgetFundsDistributed : Option Bool
  subjectBudgetFundsAllocated : Option Bool
  subjectBudgetFundsDistributed : Option Bool
  targetedUseControlled : Option Bool
  deriving Repr

def article26Paragraph9_1zhAssessment (caseData : Paragraph9_1zhCase) : Assessment :=
  if caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    allRequired
      [ requiredWhen caseData.localElectionOrReferendumFinancingRequired
          caseData.financingOrganized
      , requiredWhen caseData.localBudgetFundsAllocated caseData.localBudgetFundsDistributed
      , requiredWhen caseData.subjectBudgetFundsAllocated caseData.subjectBudgetFundsDistributed
      , requiredWhen
          (orFact caseData.localBudgetFundsAllocated caseData.subjectBudgetFundsAllocated)
          caseData.targetedUseControlled
      ]
  else
    .notApplicable

structure Paragraph9_1zCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  lowerCommissionNeedsAssistance : Option Bool
  legalAssistanceProvided : Option Bool
  methodologicalAssistanceProvided : Option Bool
  organizationalTechnicalAssistanceProvided : Option Bool
  deriving Repr

def article26Paragraph9_1zAssessment (caseData : Paragraph9_1zCase) : Assessment :=
  if !caseData.tikOrganizesMunicipalElectionOrLocalReferendum then
    .notApplicable
  else
    match caseData.lowerCommissionNeedsAssistance with
    | some false => .satisfied
    | some true =>
        allRequired
          [ caseData.legalAssistanceProvided
          , caseData.methodologicalAssistanceProvided
          , caseData.organizationalTechnicalAssistanceProvided
          ]
    | none => .unresolved

structure Paragraph9_1iCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  reportHearingHeld : Bool
  reportFromLocalGovernment : Option Bool
  concernsPreparationOrConductOfMunicipalElectionOrLocalReferendum : Option Bool
  deriving Repr

def article26Paragraph9_1iAssessment (caseData : Paragraph9_1iCase) : Assessment :=
  if !caseData.tikOrganizesMunicipalElectionOrLocalReferendum ||
      !caseData.reportHearingHeld then
    .notApplicable
  else
    allRequired
      [ caseData.reportFromLocalGovernment
      , caseData.concernsPreparationOrConductOfMunicipalElectionOrLocalReferendum
      ]

structure Paragraph9_1kCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  complaintReceived : Bool
  concernsLowerCommissionDecisionActionOrInaction : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article26Paragraph9_1kAssessment (caseData : Paragraph9_1kCase) : Assessment :=
  if !caseData.tikOrganizesMunicipalElectionOrLocalReferendum ||
      !caseData.complaintReceived then
    .notApplicable
  else
    match assessmentOf caseData.concernsLowerCommissionDecisionActionOrInaction with
    | .satisfied =>
        allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

structure Paragraph9_1lCase where
  tikOrganizesMunicipalElectionOrLocalReferendum : Bool
  residualPowerExercised : Bool
  legalBasisExists : Option Bool
  deriving Repr

def article26Paragraph9_1lAssessment (caseData : Paragraph9_1lCase) : Assessment :=
  if !caseData.tikOrganizesMunicipalElectionOrLocalReferendum ||
      !caseData.residualPowerExercised then
    .notApplicable
  else
    assessmentOf caseData.legalBasisExists

/-! Paragraph 10: special TIK for a federal territory may make a referral
to the federal supervisory authority; this is a permission, not a duty.
Illegal campaign materials and other illegal election information are
alternative grounds. -/

structure Paragraph10Case where
  tikOrganizesFederalTerritoryPublicAuthorityElection : Bool
  referralFiled : Bool
  cecReferralProcedureFollowed : Option Bool
  informationTelecommunicationNetworkIncludingInternet : Option Bool
  illegalCampaignMaterialsMadeOrDistributed : Option Bool
  illegalElectionInformationDistributed : Option Bool
  addressedToFederalSupervisoryAuthority : Option Bool
  deriving Repr

def article26Paragraph10Assessment (caseData : Paragraph10Case) : Assessment :=
  if !caseData.tikOrganizesFederalTerritoryPublicAuthorityElection ||
      !caseData.referralFiled then
    .notApplicable
  else
    allRequired
      [ caseData.cecReferralProcedureFollowed
      , caseData.informationTelecommunicationNetworkIncludingInternet
      , orFact caseData.illegalCampaignMaterialsMadeOrDistributed
          caseData.illegalElectionInformationDistributed
      , caseData.addressedToFederalSupervisoryAuthority
      ]

/-! Article 26(9) parent has ten listed powers: (a),(b),(в),(г),(д),(е),
(ж),(з),(з.1),(и). The special local-election parent 9.1 has eleven
subpoints: (a),(б),(в),(г),(д),(е),(ж),(з),(и),(к),(л). -/

def article26Paragraph9Assessment (subpointAssessments : List Assessment) : Assessment :=
  if subpointAssessments.length != 10 then
    .unresolved
  else
    allRequired (subpointAssessments.map assessmentAsRequiredFact)

def article26Paragraph9_1Assessment (subpointAssessments : List Assessment) : Assessment :=
  if subpointAssessments.length != 11 then
    .unresolved
  else
    allRequired (subpointAssessments.map assessmentAsRequiredFact)

/-! Legal force and source anchors. The parent entries are delegating
headings; legal force is classified on each substantive nested clause. -/

def provisionForces : Article26Provision → List PrescriptionForce
  | .p1 => [.delegation]
  | .p2 => [.duty]
  | .p3 => [.procedure, .exception, .permission]
  | .p4 => [.permission]
  | .p5 => [.procedure]
  | .p6 => [.procedure, .duty]
  | .p7 => [.duty]
  | .p7a | .p7b | .p7v => [.ground]
  | .p8 => [.permission, .procedure]
  | .p8_1 => [.procedure, .ground]
  | .p9 => [.delegation]
  | .p9a | .p9b | .p9v | .p9g | .p9d | .p9e => [.duty]
  | .p9zh | .p9z | .p9z1 => [.power, .procedure]
  | .p9i => [.delegation]
  | .p9_1 => [.delegation]
  | .p9_1a | .p9_1b | .p9_1v | .p9_1g | .p9_1d | .p9_1e | .p9_1zh | .p9_1z => [.duty]
  | .p9_1i | .p9_1k => [.power, .procedure]
  | .p9_1l => [.delegation]
  | .p10 => [.permission, .power]

def provisionQuoteAnchor : Article26Provision → String
  | .p1 => "определяется законами субъекта Российской Федерации"
  | .p2 => "действуют на постоянной основе"
  | .p3 => "составляет пять лет"
  | .p4 => "может быть придан статус юридического лица"
  | .p5 => "в количестве пяти - четырнадцати членов"
  | .p6 => "формирование территориальной комиссии осуществляется"
  | .p7 => "не менее одной второй от общего числа членов"
  | .p7a => "федеральные списки кандидатов ... Государственной Думе"
  | .p7b => "списки кандидатов ... законодательном органе субъекта"
  | .p7v => "избирательных объединений ... представительном органе муниципального образования"
  | .p8 => "может формироваться несколько территориальных комиссий; комиссии для судов и полярных станций; комиссии за пределами РФ; специальные ТИК для ДЭГ"
  | .p8_1 => "Для федеральной территории Центральной избирательной комиссией формируется отдельная территориальная избирательная комиссия"
  | .p9 => "Территориальная комиссия:"
  | .p9a => "контроль за соблюдением избирательных прав"
  | .p9b => "нормативов технологического оборудования"
  | .p9v => "реализацию мероприятий, связанных с подготовкой и проведением выборов; печатные публикации"
  | .p9g => "соблюдению единого порядка установления итогов голосования"
  | .p9d => "распределяет выделенные ей из федерального бюджета, бюджета субъекта"
  | .p9e => "методическую, организационно-техническую помощь нижестоящим комиссиям"
  | .p9zh => "заслушивает сообщения исполнительных органов субъекта Российской Федерации"
  | .p9z => "рассматривает жалобы ... нижестоящих комиссий"
  | .p9z1 => "рассматривает ... жалобы ... комиссий, организующих выборы в органы местного самоуправления"
  | .p9i => "осуществляет иные полномочия"
  | .p9_1 => "Территориальная комиссия при организации подготовки"
  | .p9_1a => "организует подготовку и проведение выборов в органы местного самоуправления"
  | .p9_1b => "контроль за соблюдением избирательных прав"
  | .p9_1v => "реализацию мероприятий, связанных с подготовкой"
  | .p9_1g => "единого порядка распределения эфирного времени и печатной площади"
  | .p9_1d => "единого порядка установления итогов голосования"
  | .p9_1e => "порядка опубликования итогов голосования и результатов выборов"
  | .p9_1zh => "финансирование из местного бюджета и (или) бюджета субъекта"
  | .p9_1z => "правовую, методическую, организационно-техническую помощь"
  | .p9_1i => "заслушивает сообщения органов местного самоуправления"
  | .p9_1k => "принимает ... мотивированные решения"
  | .p9_1l => "осуществляет иные полномочия"
  | .p10 => "вправе обращаться ... с представлением о пресечении распространения"

theorem every_article26_provision_has_a_legal_force :
    semanticProvisionInventory.all (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article26_provision_has_a_source_anchor :
    semanticProvisionInventory.all (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! The current consolidated Article 26 text identifies specific
amendments (including 115-FZ of 23 May 2025 and 531-FZ of 14 November 2023).
No separate Article 26 transition note is encoded here; the module does not
infer a transition date from amendment dates alone. -/

/-! Proofs of term, formation, quorum and competence boundaries. -/

theorem article26_p3_five_year_term_is_exact_and_campaign_extension_is_triggered :
    article26Paragraph3Assessment
      { ordinaryTermYears := 5
        electionCampaignAtExpiry := some true
        tikParticipatesInElectionCampaign := some true
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        tikParticipatesInReferendumCampaign := some false
        termExtendedUntilRelevantCampaignEnd := some true
        earlyTerminationRequested := false
        administrativeTerritorialUnitAbolished := none
        municipalityTransformed := none
        decisionMadeBySubjectElectionCommission := none
        centralCommissionAgreementObtained := none } = .satisfied ∧
    article26Paragraph3Assessment
      { ordinaryTermYears := 5
        electionCampaignAtExpiry := some true
        tikParticipatesInElectionCampaign := some true
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        tikParticipatesInReferendumCampaign := some false
        termExtendedUntilRelevantCampaignEnd := some false
        earlyTerminationRequested := false
        administrativeTerritorialUnitAbolished := none
        municipalityTransformed := none
        decisionMadeBySubjectElectionCommission := none
        centralCommissionAgreementObtained := none } = .violated := by
  decide

theorem article26_p3_early_termination_requires_change_and_cec_consent :
    article26Paragraph3EarlyTerminationAssessment
      { ordinaryTermYears := 5
        electionCampaignAtExpiry := some false
        tikParticipatesInElectionCampaign := some false
        referendumAppointedAndCampaignOngoingAtExpiry := some false
        tikParticipatesInReferendumCampaign := some false
        termExtendedUntilRelevantCampaignEnd := none
        earlyTerminationRequested := true
        administrativeTerritorialUnitAbolished := some true
        municipalityTransformed := some false
        decisionMadeBySubjectElectionCommission := some true
        centralCommissionAgreementObtained := some false } = .violated := by
  rfl

theorem article26_p4_legal_person_status_is_subject_law_dependent :
    article26Paragraph4Assessment
      { subjectLawGrantsLegalPersonStatus := some false
        tikHasLegalPersonStatus := some true } = .notApplicable ∧
    article26Paragraph4Assessment
      { subjectLawGrantsLegalPersonStatus := some true
        tikHasLegalPersonStatus := some false } = .violated := by
  decide

theorem article26_p5_member_count_is_between_five_and_fourteen :
    article26Paragraph5Assessment { decidingVoteMemberCount := 5 } = .satisfied ∧
    article26Paragraph5Assessment { decidingVoteMemberCount := 14 } = .satisfied ∧
    article26Paragraph5Assessment { decidingVoteMemberCount := 4 } = .violated ∧
    article26Paragraph5Assessment { decidingVoteMemberCount := 15 } = .violated := by
  decide

theorem article26_p7_at_least_half_party_proposals_is_inclusive :
    article26Paragraph7Assessment
      { totalMembers := 8, appointedOnEligibleProposal := 4 } = .satisfied ∧
    article26Paragraph7Assessment
      { totalMembers := 8, appointedOnEligibleProposal := 3 } = .violated := by
  decide

theorem article26_p8_multiple_tiks_require_cec_agreement :
    article26Paragraph8Assessment
      { multipleTiksFormedInOneAdministrativeUnit := true
        numberOfVotersLarge := some true
        decisionMadeBySubjectCommission := some true
        centralCommissionAgreementForMultipleTiks := some false
        tikForShipOrPolarPrecinctsFormed := false
        shipOrPolarPrecinctsExist := none
        formedBySubjectCommissionForShipOrPolarPrecincts := none
        tikForOverseasPrecinctsFormed := false
        overseasPrecinctsExist := none
        overseasFormationAllowedByFederalLaw := none
        formedByCecForOverseasPrecincts := none
        specialTikForRemoteElectronicVotingFormed := false
        remoteVotingTikFormedByCec := none
        remoteVotingTikFormedBySubjectCommission := none
        cecAgreementForSubjectCommissionRemoteVotingTik := none } = .violated := by
  decide

theorem article26_p8_ship_and_polar_tiks_may_be_formed_by_subject_commission :
    article26Paragraph8ShipAndPolarAssessment
      { multipleTiksFormedInOneAdministrativeUnit := false
        numberOfVotersLarge := none
        decisionMadeBySubjectCommission := none
        centralCommissionAgreementForMultipleTiks := none
        tikForShipOrPolarPrecinctsFormed := true
        shipOrPolarPrecinctsExist := some true
        formedBySubjectCommissionForShipOrPolarPrecincts := some true
        tikForOverseasPrecinctsFormed := false
        overseasPrecinctsExist := none
        overseasFormationAllowedByFederalLaw := none
        formedByCecForOverseasPrecincts := none
        specialTikForRemoteElectronicVotingFormed := false
        remoteVotingTikFormedByCec := none
        remoteVotingTikFormedBySubjectCommission := none
        cecAgreementForSubjectCommissionRemoteVotingTik := none } = .satisfied := by
  rfl

theorem article26_p8_overseas_tik_requires_federal_law_and_cec :
    article26Paragraph8OverseasAssessment
      { multipleTiksFormedInOneAdministrativeUnit := false
        numberOfVotersLarge := none
        decisionMadeBySubjectCommission := none
        centralCommissionAgreementForMultipleTiks := none
        tikForShipOrPolarPrecinctsFormed := false
        shipOrPolarPrecinctsExist := none
        formedBySubjectCommissionForShipOrPolarPrecincts := none
        tikForOverseasPrecinctsFormed := true
        overseasPrecinctsExist := some true
        overseasFormationAllowedByFederalLaw := some true
        formedByCecForOverseasPrecincts := some true
        specialTikForRemoteElectronicVotingFormed := false
        remoteVotingTikFormedByCec := none
        remoteVotingTikFormedBySubjectCommission := none
        cecAgreementForSubjectCommissionRemoteVotingTik := none } = .satisfied := by
  rfl

theorem article26_p8_subject_commission_remote_voting_tik_needs_cec_agreement :
    article26Paragraph8RemoteVotingAssessment
      { multipleTiksFormedInOneAdministrativeUnit := false
        numberOfVotersLarge := none
        decisionMadeBySubjectCommission := none
        centralCommissionAgreementForMultipleTiks := none
        tikForShipOrPolarPrecinctsFormed := false
        shipOrPolarPrecinctsExist := none
        formedBySubjectCommissionForShipOrPolarPrecincts := none
        tikForOverseasPrecinctsFormed := false
        overseasPrecinctsExist := none
        overseasFormationAllowedByFederalLaw := none
        formedByCecForOverseasPrecincts := none
        specialTikForRemoteElectronicVotingFormed := true
        remoteVotingTikFormedByCec := some false
        remoteVotingTikFormedBySubjectCommission := some true
        cecAgreementForSubjectCommissionRemoteVotingTik := some false } = .violated := by
  rfl

theorem article26_p8_1_has_distinct_federal_territory_hierarchy_routes :
    article26Paragraph8_1Assessment
      { separateFederalTerritoryTikFormedByCec := some true
        publicAuthorityElectionInFederalTerritory := some true
        higherThanOtherCommissionsOnFederalTerritory := some true
        subjectElectionOrReferendum := some false
        lowerThanSubjectCommissionOrDistrictCommission := none } = .satisfied ∧
    article26Paragraph8_1Assessment
      { separateFederalTerritoryTikFormedByCec := some true
        publicAuthorityElectionInFederalTerritory := some false
        higherThanOtherCommissionsOnFederalTerritory := some true
        subjectElectionOrReferendum := some true
        lowerThanSubjectCommissionOrDistrictCommission := some true } = .satisfied := by
  decide

theorem article26_p9_aggregate_requires_ten_separate_results :
    article26Paragraph9Assessment
      [.satisfied, .satisfied, .satisfied, .satisfied, .satisfied,
       .satisfied, .satisfied, .satisfied, .satisfied, .satisfied] = .satisfied ∧
    article26Paragraph9Assessment [.satisfied, .satisfied] = .unresolved := by
  decide

theorem article26_p9_z1_is_separate_municipal_complaint_jurisdiction :
    article26Paragraph9z1Assessment
      { complaintReceived := true
        concernsMunicipalOrganizingCommissionOrItsOfficial := some false
        concernsMunicipalElectionOrLocalReferendum := some true
        complaintAllegesViolationOfElectoralOrReferendumRights := some true
        article75Paragraph7ProcedureFollowed := none
        complaintConsidered := none } = .notApplicable := by
  rfl

theorem article26_p9_1_local_powers_are_not_applicable_to_other_tiks :
    article26Paragraph9_1aAssessment
      { tikOrganizesMunicipalElectionOrLocalReferendum := false
        organizationAndPreparationPerformed := none } = .notApplicable := by
  rfl

theorem article26_p9_1_parent_requires_eleven_separate_results :
    article26Paragraph9_1Assessment
      [.satisfied, .satisfied, .satisfied, .satisfied, .satisfied, .satisfied,
       .satisfied, .satisfied, .satisfied, .satisfied, .satisfied] = .satisfied ∧
    article26Paragraph9_1Assessment [.satisfied] = .unresolved := by
  decide

theorem article26_p10_is_optional_and_has_alternative_illegal_information_grounds :
    article26Paragraph10Assessment
      { tikOrganizesFederalTerritoryPublicAuthorityElection := true
        referralFiled := false
        cecReferralProcedureFollowed := none
        informationTelecommunicationNetworkIncludingInternet := none
        illegalCampaignMaterialsMadeOrDistributed := none
        illegalElectionInformationDistributed := none
        addressedToFederalSupervisoryAuthority := none } = .notApplicable ∧
    article26Paragraph10Assessment
      { tikOrganizesFederalTerritoryPublicAuthorityElection := true
        referralFiled := true
        cecReferralProcedureFollowed := some true
        informationTelecommunicationNetworkIncludingInternet := some true
        illegalCampaignMaterialsMadeOrDistributed := some true
        illegalElectionInformationDistributed := some false
        addressedToFederalSupervisoryAuthority := some true } = .satisfied := by
  decide

theorem article26_unknown_powers_remain_unresolved :
    article26Paragraph8Assessment
      { multipleTiksFormedInOneAdministrativeUnit := true
        numberOfVotersLarge := none
        decisionMadeBySubjectCommission := some true
        centralCommissionAgreementForMultipleTiks := some true
        tikForShipOrPolarPrecinctsFormed := false
        shipOrPolarPrecinctsExist := none
        formedBySubjectCommissionForShipOrPolarPrecincts := none
        tikForOverseasPrecinctsFormed := false
        overseasPrecinctsExist := none
        overseasFormationAllowedByFederalLaw := none
        formedByCecForOverseasPrecincts := none
        specialTikForRemoteElectronicVotingFormed := false
        remoteVotingTikFormedByCec := none
        remoteVotingTikFormedBySubjectCommission := none
        cecAgreementForSubjectCommissionRemoteVotingTik := none } = .unresolved := by
  rfl

end RFElectionLaw.Article26Semantics
