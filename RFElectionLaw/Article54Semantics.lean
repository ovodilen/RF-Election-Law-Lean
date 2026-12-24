import RFElectionLaw.Article54
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 54 of Federal Law 67-FZ.

The model keeps material scope, actor eligibility, disclosure, pre-distribution
filing, manufacture, distribution, special places, private/public property,
service-provider equality, and prohibited locations as separate checks.
The 2 May 2026 amendment (Federal Law No. 130-FZ) has a transition rule:
Article 48 cross-reference facts must be evaluated using the edition that
applies to the appointment date of the particular election or referendum.

Text cross-check (secondary reference): ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/01f8dbc11660bb722dd51556fe593d5855bb69f3/

The base source archive is a user-supplied HTTP copy without TLS
authentication. Lean does not authenticate contracts, publications,
commission filings, ownership records, geography, or campaign facts.
Unknown evidence remains unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article54Semantics

open RFElectionLaw.Article19Semantics

def article54SemanticProvisionIds : List String :=
  [
    "article-54/paragraph-1",
    "article-54/paragraph-1.1",
    "article-54/paragraph-2",
    "article-54/paragraph-3",
    "article-54/paragraph-4",
    "article-54/paragraph-5",
    "article-54/paragraph-6",
    "article-54/paragraph-7",
    "article-54/paragraph-8",
    "article-54/paragraph-9",
    "article-54/paragraph-10",
    "article-54/paragraph-11"
  ]

theorem article54_semantic_inventory_matches_structural_coverage :
    article54SemanticProvisionIds = RFElectionLaw.article54Coverage.expectedProvisionIds := by
  decide

theorem article54_structural_coverage_is_valid :
    RFElectionLaw.article54Coverage.valid = true := by
  decide

/-- A conditional statutory requirement is discharged when its trigger is
known not to apply; an unknown trigger never silently removes the duty. -/
def article54ConditionalRequirement
    (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

def article54DeadlineWithinThirtyDays (daysAfterTrigger : Nat) : Bool :=
  decide (daysAfterTrigger ≤ 30)

def article54SpecialPlacesDeadlineMet (daysBeforeVoting : Nat) : Bool :=
  decide (daysBeforeVoting ≥ 30)

def article54DistanceAtLeastFiftyMeters (distanceMeters : Nat) : Bool :=
  decide (distanceMeters ≥ 50)

/-! Paragraph 1: the listed campaign actors may distribute campaign
materials under the applicable procedure; every such material must be
manufactured in the Russian Federation. -/

structure Article54CampaignMaterialCase where
  materialIsCampaignMaterial : Option Bool
  actorIsStatutorilyEligible : Option Bool
  distributionFollowsApplicableProcedure : Option Bool
  materialManufacturedInRussianFederation : Option Bool
  deriving Repr

def article54CampaignMaterialAssessment
    (facts : Article54CampaignMaterialCase) : Assessment :=
  match facts.materialIsCampaignMaterial with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.actorIsStatutorilyEligible
        , facts.distributionFollowsApplicableProcedure
        , facts.materialManufacturedInRussianFederation
        ]
  | none => .unresolved

theorem article54_paragraph1_requires_eligible_actor_procedure_and_domestic_manufacture :
    article54CampaignMaterialAssessment
      { materialIsCampaignMaterial := some true
        actorIsStatutorilyEligible := some true
        distributionFollowsApplicableProcedure := some true
        materialManufacturedInRussianFederation := some true } = .satisfied ∧
    article54CampaignMaterialAssessment
      { materialIsCampaignMaterial := some true
        actorIsStatutorilyEligible := some true
        distributionFollowsApplicableProcedure := some true
        materialManufacturedInRussianFederation := some false } = .violated ∧
    article54CampaignMaterialAssessment
      { materialIsCampaignMaterial := some false
        actorIsStatutorilyEligible := none
        distributionFollowsApplicableProcedure := none
        materialManufacturedInRussianFederation := none } = .notApplicable := by
  decide

/-! Paragraph 1.1: only organizations and individual entrepreneurs that
manufacture printed campaign materials are in this provider class. Equal
payment conditions, publication of tariffs, filing with the commission,
and the two 30-day limits are independent requirements. -/

structure Article54PrintManufacturerCase where
  isOrganizationOrIndividualEntrepreneur : Option Bool
  manufacturesPrintedCampaignMaterials : Option Bool
  equalPaymentConditionsForEligibleActors : Option Bool
  tariffsAndPaymentTermsPublished : Option Bool
  daysFromRelevantTriggerToPublication : Option Nat
  providerDetailsSubmittedToCommission : Option Bool
  daysFromRelevantTriggerToCommissionFiling : Option Nat
  deriving Repr

def article54WithinThirtyDaysFact (days : Option Nat) : Option Bool :=
  days.map article54DeadlineWithinThirtyDays

def article54PrintManufacturerAssessment
    (facts : Article54PrintManufacturerCase) : Assessment :=
  match facts.isOrganizationOrIndividualEntrepreneur,
        facts.manufacturesPrintedCampaignMaterials with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.equalPaymentConditionsForEligibleActors
        , facts.tariffsAndPaymentTermsPublished
        , article54WithinThirtyDaysFact facts.daysFromRelevantTriggerToPublication
        , facts.providerDetailsSubmittedToCommission
        , article54WithinThirtyDaysFact facts.daysFromRelevantTriggerToCommissionFiling
        ]
  | _, _ => .unresolved

theorem article54_paragraph1_1_checks_both_thirty_day_deadlines :
    article54PrintManufacturerAssessment
      { isOrganizationOrIndividualEntrepreneur := some true
        manufacturesPrintedCampaignMaterials := some true
        equalPaymentConditionsForEligibleActors := some true
        tariffsAndPaymentTermsPublished := some true
        daysFromRelevantTriggerToPublication := some 30
        providerDetailsSubmittedToCommission := some true
        daysFromRelevantTriggerToCommissionFiling := some 30 } = .satisfied ∧
    article54PrintManufacturerAssessment
      { isOrganizationOrIndividualEntrepreneur := some true
        manufacturesPrintedCampaignMaterials := some true
        equalPaymentConditionsForEligibleActors := some true
        tariffsAndPaymentTermsPublished := some true
        daysFromRelevantTriggerToPublication := some 31
        providerDetailsSubmittedToCommission := some true
        daysFromRelevantTriggerToCommissionFiling := some 30 } = .violated ∧
    article54PrintManufacturerAssessment
      { isOrganizationOrIndividualEntrepreneur := some true
        manufacturesPrintedCampaignMaterials := some true
        equalPaymentConditionsForEligibleActors := some true
        tariffsAndPaymentTermsPublished := some true
        daysFromRelevantTriggerToPublication := none
        providerDetailsSubmittedToCommission := some true
        daysFromRelevantTriggerToCommissionFiling := some 30 } = .unresolved := by
  decide

/-! Paragraph 2: basic identification and payment-source data apply to
printed and audiovisual materials. Additional disclosures are conditional:
candidate/association foreign-agent status or affiliation, and use of
statutorily identified statements under Article 48(9.5). -/

structure Article54MarkingCase where
  materialIsCampaignMaterial : Option Bool
  isPrintedOrAudiovisual : Option Bool
  manufacturerIdentificationComplete : Option Bool
  customerIdentificationComplete : Option Bool
  printRunAndManufactureDatePresent : Option Bool
  paymentFromRelevantFundIdentified : Option Bool
  specialForeignAgentOrAffiliationDisclosureApplies : Option Bool
  specialForeignAgentOrAffiliationDisclosurePresent : Option Bool
  article48Paragraph95DisclosureApplies : Option Bool
  article48Paragraph95DisclosurePresent : Option Bool
  deriving Repr

def article54MarkingAssessment (facts : Article54MarkingCase) : Assessment :=
  match facts.materialIsCampaignMaterial with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ article54ConditionalRequirement facts.isPrintedOrAudiovisual
            facts.manufacturerIdentificationComplete
        , article54ConditionalRequirement facts.isPrintedOrAudiovisual
            facts.customerIdentificationComplete
        , article54ConditionalRequirement facts.isPrintedOrAudiovisual
            facts.printRunAndManufactureDatePresent
        , article54ConditionalRequirement facts.isPrintedOrAudiovisual
            facts.paymentFromRelevantFundIdentified
        , article54ConditionalRequirement
            facts.specialForeignAgentOrAffiliationDisclosureApplies
            facts.specialForeignAgentOrAffiliationDisclosurePresent
        , article54ConditionalRequirement facts.article48Paragraph95DisclosureApplies
            facts.article48Paragraph95DisclosurePresent
        ]
  | none => .unresolved

theorem article54_paragraph2_requires_conditional_disclosures :
    article54MarkingAssessment
      { materialIsCampaignMaterial := some true
        isPrintedOrAudiovisual := some true
        manufacturerIdentificationComplete := some true
        customerIdentificationComplete := some true
        printRunAndManufactureDatePresent := some true
        paymentFromRelevantFundIdentified := some true
        specialForeignAgentOrAffiliationDisclosureApplies := some true
        specialForeignAgentOrAffiliationDisclosurePresent := some false
        article48Paragraph95DisclosureApplies := some false
        article48Paragraph95DisclosurePresent := none } = .violated ∧
    article54MarkingAssessment
      { materialIsCampaignMaterial := some true
        isPrintedOrAudiovisual := some false
        manufacturerIdentificationComplete := none
        customerIdentificationComplete := none
        printRunAndManufactureDatePresent := none
        paymentFromRelevantFundIdentified := none
        specialForeignAgentOrAffiliationDisclosureApplies := some false
        specialForeignAgentOrAffiliationDisclosurePresent := none
        article48Paragraph95DisclosureApplies := some true
        article48Paragraph95DisclosurePresent := some true } = .satisfied ∧
    article54MarkingAssessment
      { materialIsCampaignMaterial := some true
        isPrintedOrAudiovisual := some true
        manufacturerIdentificationComplete := some true
        customerIdentificationComplete := some true
        printRunAndManufactureDatePresent := some true
        paymentFromRelevantFundIdentified := some true
        specialForeignAgentOrAffiliationDisclosureApplies := none
        specialForeignAgentOrAffiliationDisclosurePresent := some true
        article48Paragraph95DisclosureApplies := some false
        article48Paragraph95DisclosurePresent := none } = .unresolved := by
  decide

/-! Paragraph 3: filing is a precondition to dissemination. The filing
package includes copies/images, maker and customer address data, proof of
payment, and electronic machine-readable images when required by the type
of election or referendum. -/

structure Article54PreDistributionFilingCase where
  materialIsCampaignMaterial : Option Bool
  disseminationPlanned : Option Bool
  copiesOrPhotographsFiledWithCommission : Option Bool
  makerAndCustomerAddressesFiled : Option Bool
  paymentDocumentCopyFiled : Option Bool
  machineReadableElectronicImagesRequired : Option Bool
  machineReadableElectronicImagesFiled : Option Bool
  filingCompletedBeforeDissemination : Option Bool
  deriving Repr

def article54PreDistributionFilingAssessment
    (facts : Article54PreDistributionFilingCase) : Assessment :=
  match facts.materialIsCampaignMaterial, facts.disseminationPlanned with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.copiesOrPhotographsFiledWithCommission
        , facts.makerAndCustomerAddressesFiled
        , facts.paymentDocumentCopyFiled
        , article54ConditionalRequirement
            facts.machineReadableElectronicImagesRequired
            facts.machineReadableElectronicImagesFiled
        , facts.filingCompletedBeforeDissemination
        ]
  | _, _ => .unresolved

theorem article54_paragraph3_requires_pre_filing_and_conditional_electronic_images :
    article54PreDistributionFilingAssessment
      { materialIsCampaignMaterial := some true
        disseminationPlanned := some true
        copiesOrPhotographsFiledWithCommission := some true
        makerAndCustomerAddressesFiled := some true
        paymentDocumentCopyFiled := some true
        machineReadableElectronicImagesRequired := some true
        machineReadableElectronicImagesFiled := some true
        filingCompletedBeforeDissemination := some true } = .satisfied ∧
    article54PreDistributionFilingAssessment
      { materialIsCampaignMaterial := some true
        disseminationPlanned := some true
        copiesOrPhotographsFiledWithCommission := some true
        makerAndCustomerAddressesFiled := some true
        paymentDocumentCopyFiled := some true
        machineReadableElectronicImagesRequired := some true
        machineReadableElectronicImagesFiled := some false
        filingCompletedBeforeDissemination := some true } = .violated ∧
    article54PreDistributionFilingAssessment
      { materialIsCampaignMaterial := some true
        disseminationPlanned := some true
        copiesOrPhotographsFiledWithCommission := some true
        makerAndCustomerAddressesFiled := some true
        paymentDocumentCopyFiled := some true
        machineReadableElectronicImagesRequired := some false
        machineReadableElectronicImagesFiled := none
        filingCompletedBeforeDissemination := none } = .unresolved := by
  decide

/-! Paragraph 4 is repealed and remains in the structural inventory only. -/

/-! Paragraph 5: manufacture is lawful only if none of the statutory
prohibition grounds is established. Article 48 requirements are supplied
as one fact already evaluated under the applicable temporal edition,
including the transition provision of Federal Law No. 130-FZ. -/

structure Article54ManufacturingCase where
  materialIsCampaignMaterial : Option Bool
  manufactureActuallyOccurs : Option Bool
  producerIsOrganizationOrIndividualEntrepreneur : Option Bool
  producerCompliesWithParagraph11 : Option Bool
  contractIsWithNonEntrepreneurIndividual : Option Bool
  prepaidFromRelevantCampaignFund : Option Bool
  applicableArticle48ManufactureRequirementsSatisfied : Option Bool
  paragraph2MarkingRequirementsSatisfied : Option Bool
  deriving Repr

def article54ManufacturingAssessment
    (facts : Article54ManufacturingCase) : Assessment :=
  match facts.materialIsCampaignMaterial, facts.manufactureActuallyOccurs with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ article54ConditionalRequirement
            facts.producerIsOrganizationOrIndividualEntrepreneur
            facts.producerCompliesWithParagraph11
        , negateFact facts.contractIsWithNonEntrepreneurIndividual
        , facts.prepaidFromRelevantCampaignFund
        , facts.applicableArticle48ManufactureRequirementsSatisfied
        , facts.paragraph2MarkingRequirementsSatisfied
        ]
  | _, _ => .unresolved

theorem article54_paragraph5_enforces_each_manufacturing_prohibition_ground :
    article54ManufacturingAssessment
      { materialIsCampaignMaterial := some true
        manufactureActuallyOccurs := some true
        producerIsOrganizationOrIndividualEntrepreneur := some true
        producerCompliesWithParagraph11 := some true
        contractIsWithNonEntrepreneurIndividual := some false
        prepaidFromRelevantCampaignFund := some true
        applicableArticle48ManufactureRequirementsSatisfied := some true
        paragraph2MarkingRequirementsSatisfied := some true } = .satisfied ∧
    article54ManufacturingAssessment
      { materialIsCampaignMaterial := some true
        manufactureActuallyOccurs := some true
        producerIsOrganizationOrIndividualEntrepreneur := some true
        producerCompliesWithParagraph11 := some false
        contractIsWithNonEntrepreneurIndividual := some false
        prepaidFromRelevantCampaignFund := some true
        applicableArticle48ManufactureRequirementsSatisfied := some true
        paragraph2MarkingRequirementsSatisfied := some true } = .violated ∧
    article54ManufacturingAssessment
      { materialIsCampaignMaterial := some true
        manufactureActuallyOccurs := some true
        producerIsOrganizationOrIndividualEntrepreneur := some true
        producerCompliesWithParagraph11 := some true
        contractIsWithNonEntrepreneurIndividual := some true
        prepaidFromRelevantCampaignFund := some true
        applicableArticle48ManufactureRequirementsSatisfied := some true
        paragraph2MarkingRequirementsSatisfied := some true } = .violated ∧
    article54ManufacturingAssessment
      { materialIsCampaignMaterial := some true
        manufactureActuallyOccurs := some true
        producerIsOrganizationOrIndividualEntrepreneur := some true
        producerCompliesWithParagraph11 := some true
        contractIsWithNonEntrepreneurIndividual := some false
        prepaidFromRelevantCampaignFund := some false
        applicableArticle48ManufactureRequirementsSatisfied := some true
        paragraph2MarkingRequirementsSatisfied := some true } = .violated ∧
    article54ManufacturingAssessment
      { materialIsCampaignMaterial := some true
        manufactureActuallyOccurs := some true
        producerIsOrganizationOrIndividualEntrepreneur := some true
        producerCompliesWithParagraph11 := some true
        contractIsWithNonEntrepreneurIndividual := some false
        prepaidFromRelevantCampaignFund := some true
        applicableArticle48ManufactureRequirementsSatisfied := none
        paragraph2MarkingRequirementsSatisfied := some true } = .unresolved := by
  decide

/-! Paragraph 6: dissemination is permitted only where manufacture and
pre-distribution filing comply with their respective rules and the
applicable Article 48 dissemination requirements are satisfied. -/

structure Article54DisseminationCase where
  materialIsCampaignMaterial : Option Bool
  disseminationOccurs : Option Bool
  manufactureCompliance : Assessment
  paragraph3FilingCompliance : Assessment
  applicableArticle48DisseminationRequirementsSatisfied : Option Bool
  deriving Repr

def article54DisseminationAssessment
    (facts : Article54DisseminationCase) : Assessment :=
  match facts.materialIsCampaignMaterial, facts.disseminationOccurs with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ assessmentAsRequiredFact facts.manufactureCompliance
        , assessmentAsRequiredFact facts.paragraph3FilingCompliance
        , facts.applicableArticle48DisseminationRequirementsSatisfied
        ]
  | _, _ => .unresolved

theorem article54_paragraph6_prohibits_dissemination_after_manufacture_or_filing_breach :
    article54DisseminationAssessment
      { materialIsCampaignMaterial := some true
        disseminationOccurs := some true
        manufactureCompliance := .satisfied
        paragraph3FilingCompliance := .satisfied
        applicableArticle48DisseminationRequirementsSatisfied := some true } = .satisfied ∧
    article54DisseminationAssessment
      { materialIsCampaignMaterial := some true
        disseminationOccurs := some true
        manufactureCompliance := .violated
        paragraph3FilingCompliance := .satisfied
        applicableArticle48DisseminationRequirementsSatisfied := some true } = .violated ∧
    article54DisseminationAssessment
      { materialIsCampaignMaterial := some true
        disseminationOccurs := some true
        manufactureCompliance := .satisfied
        paragraph3FilingCompliance := .violated
        applicableArticle48DisseminationRequirementsSatisfied := some true } = .violated ∧
    article54DisseminationAssessment
      { materialIsCampaignMaterial := some true
        disseminationOccurs := some true
        manufactureCompliance := .satisfied
        paragraph3FilingCompliance := .satisfied
        applicableArticle48DisseminationRequirementsSatisfied := none } = .unresolved := by
  decide

/-! Paragraph 7: after a commission proposal, local self-government must
allocate special places at every precinct at least 30 days before voting.
Convenience, visibility, sufficient area, equal area, and notice of the
list are independently assessed. -/

structure Article54SpecialPlacesCase where
  commissionProposalReceived : Option Bool
  daysBeforeVotingWhenPlacesAllocated : Option Nat
  placesAllocatedAtEveryPrecinct : Option Bool
  placesConvenientForVisitors : Option Bool
  informationVisibleToVoters : Option Bool
  areaSufficientForCommissionAndCampaignMaterials : Option Bool
  equalAreaForEligibleCampaignActors : Option Bool
  listCommunicatedToCampaignActors : Option Bool
  deriving Repr

def article54SpecialPlacesAssessment
    (facts : Article54SpecialPlacesCase) : Assessment :=
  match facts.commissionProposalReceived with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.daysBeforeVotingWhenPlacesAllocated.map article54SpecialPlacesDeadlineMet
        , facts.placesAllocatedAtEveryPrecinct
        , facts.placesConvenientForVisitors
        , facts.informationVisibleToVoters
        , facts.areaSufficientForCommissionAndCampaignMaterials
        , facts.equalAreaForEligibleCampaignActors
        , facts.listCommunicatedToCampaignActors
        ]
  | none => .unresolved

theorem article54_paragraph7_checks_deadline_access_area_equality_and_notice :
    article54SpecialPlacesAssessment
      { commissionProposalReceived := some true
        daysBeforeVotingWhenPlacesAllocated := some 30
        placesAllocatedAtEveryPrecinct := some true
        placesConvenientForVisitors := some true
        informationVisibleToVoters := some true
        areaSufficientForCommissionAndCampaignMaterials := some true
        equalAreaForEligibleCampaignActors := some true
        listCommunicatedToCampaignActors := some true } = .satisfied ∧
    article54SpecialPlacesAssessment
      { commissionProposalReceived := some true
        daysBeforeVotingWhenPlacesAllocated := some 29
        placesAllocatedAtEveryPrecinct := some true
        placesConvenientForVisitors := some true
        informationVisibleToVoters := some true
        areaSufficientForCommissionAndCampaignMaterials := some true
        equalAreaForEligibleCampaignActors := some true
        listCommunicatedToCampaignActors := some true } = .violated ∧
    article54SpecialPlacesAssessment
      { commissionProposalReceived := some false
        daysBeforeVotingWhenPlacesAllocated := none
        placesAllocatedAtEveryPrecinct := none
        placesConvenientForVisitors := none
        informationVisibleToVoters := none
        areaSufficientForCommissionAndCampaignMaterials := none
        equalAreaForEligibleCampaignActors := none
        listCommunicatedToCampaignActors := none } = .notApplicable := by
  decide

/-! Paragraph 8: sites allocated under paragraph 7 are excluded. Other
objects require the owner's consent and conditions. Public or qualifying
mixed-ownership objects require equal conditions; state/municipal property
must be provided without a placement fee. -/

structure Article54ObjectPlacementCase where
  placementOnParagraph7SpecialPlace : Option Bool
  ownerConsentObtained : Option Bool
  ownerConditionsObserved : Option Bool
  objectIsStateOrMunicipalProperty : Option Bool
  publicShareExceedsThirtyPercent : Option Bool
  equalConditionsForEligibleCampaignActors : Option Bool
  placementFeeCharged : Option Bool
  deriving Repr

def article54ObjectPlacementAssessment
    (facts : Article54ObjectPlacementCase) : Assessment :=
  match facts.placementOnParagraph7SpecialPlace with
  | some true => .notApplicable
  | some false =>
      allRequired
        [ facts.ownerConsentObtained
        , facts.ownerConditionsObserved
        , article54ConditionalRequirement
            (orFact facts.objectIsStateOrMunicipalProperty facts.publicShareExceedsThirtyPercent)
            facts.equalConditionsForEligibleCampaignActors
        , article54ConditionalRequirement
            facts.objectIsStateOrMunicipalProperty
            (negateFact facts.placementFeeCharged)
        ]
  | none => .unresolved

theorem article54_paragraph8_distinguishes_private_public_and_special_sites :
    article54ObjectPlacementAssessment
      { placementOnParagraph7SpecialPlace := some false
        ownerConsentObtained := some true
        ownerConditionsObserved := some true
        objectIsStateOrMunicipalProperty := some true
        publicShareExceedsThirtyPercent := some false
        equalConditionsForEligibleCampaignActors := some true
        placementFeeCharged := some false } = .satisfied ∧
    article54ObjectPlacementAssessment
      { placementOnParagraph7SpecialPlace := some false
        ownerConsentObtained := some true
        ownerConditionsObserved := some true
        objectIsStateOrMunicipalProperty := some true
        publicShareExceedsThirtyPercent := some false
        equalConditionsForEligibleCampaignActors := some true
        placementFeeCharged := some true } = .violated ∧
    article54ObjectPlacementAssessment
      { placementOnParagraph7SpecialPlace := some false
        ownerConsentObtained := some true
        ownerConditionsObserved := some true
        objectIsStateOrMunicipalProperty := some false
        publicShareExceedsThirtyPercent := some true
        equalConditionsForEligibleCampaignActors := some false
        placementFeeCharged := some true } = .violated ∧
    article54ObjectPlacementAssessment
      { placementOnParagraph7SpecialPlace := some true
        ownerConsentObtained := none
        ownerConditionsObserved := none
        objectIsStateOrMunicipalProperty := none
        publicShareExceedsThirtyPercent := none
        equalConditionsForEligibleCampaignActors := none
        placementFeeCharged := none } = .notApplicable := by
  decide

/-! Paragraph 9: service providers preparing or placing campaign materials
must offer equal payment conditions to all actors listed by the statute. -/

def article54PlacementServiceProviderAssessment
    (isCoveredServiceProvider : Option Bool)
    (equalPaymentConditions : Option Bool) : Assessment :=
  match isCoveredServiceProvider with
  | some false => .notApplicable
  | some true => assessmentOf equalPaymentConditions
  | none => .unresolved

theorem article54_paragraph9_requires_equal_payment_conditions :
    article54PlacementServiceProviderAssessment (some true) (some true) = .satisfied ∧
    article54PlacementServiceProviderAssessment (some true) (some false) = .violated ∧
    article54PlacementServiceProviderAssessment (some true) none = .unresolved ∧
    article54PlacementServiceProviderAssessment (some false) none = .notApplicable := by
  decide

/-! Paragraph 10: placement on protected historic/cultural/architectural
objects or in commission/voting buildings is prohibited; the 50-metre
restriction is assessed from the entrance of the relevant building. -/

structure Article54ProhibitedLocationCase where
  materialIsCampaignMaterial : Option Bool
  placementOccurs : Option Bool
  onProtectedHistoricCulturalOrArchitecturalObject : Option Bool
  insideCommissionOrVotingBuilding : Option Bool
  relevantCommissionOrVotingBuildingExists : Option Bool
  distanceFromRelevantBuildingEntranceMeters : Option Nat
  deriving Repr

def article54DistanceRequirement (buildingExists : Option Bool)
    (distanceMeters : Option Nat) : Option Bool :=
  match buildingExists with
  | some false => some true
  | some true => distanceMeters.map article54DistanceAtLeastFiftyMeters
  | none => none

def article54ProhibitedLocationAssessment
    (facts : Article54ProhibitedLocationCase) : Assessment :=
  match facts.materialIsCampaignMaterial, facts.placementOccurs with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ negateFact facts.onProtectedHistoricCulturalOrArchitecturalObject
        , negateFact facts.insideCommissionOrVotingBuilding
        , article54DistanceRequirement
            facts.relevantCommissionOrVotingBuildingExists
            facts.distanceFromRelevantBuildingEntranceMeters
        ]
  | _, _ => .unresolved

theorem article54_paragraph10_applies_fifty_meter_boundary :
    article54DistanceAtLeastFiftyMeters 50 = true ∧
    article54DistanceAtLeastFiftyMeters 49 = false ∧
    article54ProhibitedLocationAssessment
      { materialIsCampaignMaterial := some true
        placementOccurs := some true
        onProtectedHistoricCulturalOrArchitecturalObject := some false
        insideCommissionOrVotingBuilding := some false
        relevantCommissionOrVotingBuildingExists := some true
        distanceFromRelevantBuildingEntranceMeters := some 50 } = .satisfied ∧
    article54ProhibitedLocationAssessment
      { materialIsCampaignMaterial := some true
        placementOccurs := some true
        onProtectedHistoricCulturalOrArchitecturalObject := some false
        insideCommissionOrVotingBuilding := some false
        relevantCommissionOrVotingBuildingExists := some true
        distanceFromRelevantBuildingEntranceMeters := some 49 } = .violated := by
  decide

/-! Paragraph 11: the article covers the listed material and network
formats, except materials disseminated under Articles 51 and 52. -/

def article54ScopeAssessment
    (materialIsCampaignMaterial : Option Bool)
    (disseminatedUnderArticle51Or52 : Option Bool) : Assessment :=
  match materialIsCampaignMaterial, disseminatedUnderArticle51Or52 with
  | some false, _ => .notApplicable
  | some true, some true => .notApplicable
  | some true, some false => .satisfied
  | _, _ => .unresolved

theorem article54_paragraph11_excludes_articles51_and52 :
    article54ScopeAssessment (some true) (some false) = .satisfied ∧
    article54ScopeAssessment (some true) (some true) = .notApplicable ∧
    article54ScopeAssessment (some true) none = .unresolved := by
  decide

end RFElectionLaw.Article54Semantics
