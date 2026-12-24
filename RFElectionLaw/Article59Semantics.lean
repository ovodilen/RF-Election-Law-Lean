import RFElectionLaw.Article59
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 59 of Federal Law 67-FZ.

The model separates fund-control rights, purpose-limited spending,
permitted expense categories, contract authority and payment form, third-
party support, party-property use, bank information/document duties,
commission publication, final reports and report publication, unused-fund
refunds, delegated tax/spending rules and donor verification.

ConsultantPlus shows that Federal Law No. 130-FZ of 2 May 2026 amended
paragraphs 8 and 9.1; the appointment-date transition is represented
explicitly for those provisions.

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/056b2cfa471f0b61d0a37265a46813c24ba4308c/

The consolidated repository text remains a user-supplied HTTP copy without
TLS authentication. Spending, contracts, bank responses, voting dates,
publication and donor records are external evidence. Unknowns remain
unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article59Semantics

open RFElectionLaw.Article19Semantics

def article59SemanticProvisionIds : List String :=
  [
    "article-59/paragraph-1",
    "article-59/paragraph-2",
    "article-59/paragraph-3",
    "article-59/paragraph-3.a",
    "article-59/paragraph-3.b",
    "article-59/paragraph-3.v",
    "article-59/paragraph-3.g",
    "article-59/paragraph-3.1",
    "article-59/paragraph-4",
    "article-59/paragraph-5",
    "article-59/paragraph-6",
    "article-59/paragraph-7",
    "article-59/paragraph-8",
    "article-59/paragraph-9",
    "article-59/paragraph-9.1",
    "article-59/paragraph-10",
    "article-59/paragraph-11",
    "article-59/paragraph-12",
    "article-59/paragraph-13"
  ]

theorem article59_semantic_inventory_matches_structural_coverage :
    article59SemanticProvisionIds = RFElectionLaw.article59Coverage.expectedProvisionIds := by
  decide

theorem article59_structural_coverage_is_valid :
    RFElectionLaw.article59Coverage.valid = true := by
  decide

def article59Version130Applies (appointmentAfter2May2026 : Bool) : Bool :=
  appointmentAfter2May2026

/-! Paragraph 1: control over fund money belongs to the candidate,
association or referendum group that created the fund. -/

def article59FundControlAssessment
    (actorCreatedFund : Option Bool)
    (actorControlsFundMoney : Option Bool) : Assessment :=
  match actorCreatedFund with
  | some false => .notApplicable
  | some true => assessmentOf actorControlsFundMoney
  | none => .unresolved

/-! Paragraph 2: fund money is earmarked. Candidate and association funds
cover their election campaign; initiative-group referendum funds cover
initiative promotion, signatures and the intended result; other referendum
groups may spend only for their intended referendum result. -/

inductive Article59FundKind where
  | candidateElectionFund
  | associationElectionFund
  | initiativeGroupReferendumFund
  | otherReferendumGroupFund
  deriving BEq, DecidableEq, Repr

inductive Article59FundPurpose where
  | candidateElectionCampaign
  | associationElectionCampaign
  | referendumInitiativePromotion
  | referendumSignatureCollection
  | referendumIntendedResult
  | unrelatedActivity
  deriving BEq, DecidableEq, Repr

def article59PurposeMatchesFund
    (fund : Article59FundKind)
    (purpose : Article59FundPurpose) : Bool :=
  match fund, purpose with
  | .candidateElectionFund, .candidateElectionCampaign => true
  | .associationElectionFund, .associationElectionCampaign => true
  | .initiativeGroupReferendumFund, .referendumInitiativePromotion => true
  | .initiativeGroupReferendumFund, .referendumSignatureCollection => true
  | .initiativeGroupReferendumFund, .referendumIntendedResult => true
  | .otherReferendumGroupFund, .referendumIntendedResult => true
  | _, _ => false

def article59FundPurposeAssessment
    (fund : Article59FundKind)
    (purpose : Article59FundPurpose) : Assessment :=
  if article59PurposeMatchesFund fund purpose then .satisfied else .violated

theorem article59_fund_purpose_is_actor_specific :
    article59PurposeMatchesFund .candidateElectionFund .candidateElectionCampaign = true ∧
    article59PurposeMatchesFund .initiativeGroupReferendumFund .referendumSignatureCollection = true ∧
    article59PurposeMatchesFund .otherReferendumGroupFund .referendumIntendedResult = true ∧
    article59PurposeMatchesFund .otherReferendumGroupFund .referendumSignatureCollection = false ∧
    article59PurposeMatchesFund .candidateElectionFund .unrelatedActivity = false := by
  decide

/-! Paragraph 3 and subparagraphs (a), (b), (v): the listed admissible
expense groups are signature-gathering logistics, agitation/information/
consulting and other directly related and documented work/services or
expenses. Subparagraph (g) is repealed. -/

inductive Article59PermittedExpenseCategory where
  | signatureGatheringOrganisation
  | campaignAgitation
  | informationOrConsulting
  | otherDirectlyRelatedDocumentedExpense
  | other
  deriving BEq, DecidableEq, Repr

def article59ExpenseCategoryPermitted
    (category : Article59PermittedExpenseCategory) : Bool :=
  match category with
  | .signatureGatheringOrganisation => true
  | .campaignAgitation => true
  | .informationOrConsulting => true
  | .otherDirectlyRelatedDocumentedExpense => true
  | .other => false

def article59SpecialPurposeFundAllows
    (specialFundRestrictedToParagraph3bAnd3v : Option Bool)
    (category : Article59PermittedExpenseCategory) : Option Bool :=
  match specialFundRestrictedToParagraph3bAnd3v with
  | some false => some (article59ExpenseCategoryPermitted category)
  | some true =>
      match category with
      | .campaignAgitation => some true
      | .informationOrConsulting => some true
      | .otherDirectlyRelatedDocumentedExpense => some true
      | _ => some false
  | none => none

theorem article59_allowed_expense_and_restricted_fund_categories_are_distinct :
    article59ExpenseCategoryPermitted .signatureGatheringOrganisation = true ∧
    article59ExpenseCategoryPermitted .campaignAgitation = true ∧
    article59ExpenseCategoryPermitted .other = false ∧
    article59SpecialPurposeFundAllows (some true) .campaignAgitation = some true ∧
    article59SpecialPurposeFundAllows (some true) .signatureGatheringOrganisation = some false ∧
    article59SpecialPurposeFundAllows (some false) .signatureGatheringOrganisation = some true := by
  decide

/-! Paragraph 4: campaign-related work/service agreements are concluded
personally by the candidate or the applicable authorised financial
representative. Payments to legal entities are non-cash unless the fund
was lawfully created without a special account under Article 58(11). -/

def article59ContractAndPaymentAssessment
    (agreementSignedByStatutorilyAuthorisedPerson : Option Bool)
    (payeeIsLegalEntity : Option Bool)
    (paymentIsNonCash : Option Bool)
    (fundCreatedWithoutSpecialAccountUnderArticle58Paragraph11 : Option Bool) : Assessment :=
  allRequired
    [ agreementSignedByStatutorilyAuthorisedPerson
    , article59ConditionalPaymentFact payeeIsLegalEntity
        paymentIsNonCash fundCreatedWithoutSpecialAccountUnderArticle58Paragraph11
    ]
where
  article59ConditionalPaymentFact
      (isLegalEntity paidNonCash noSpecialAccountException : Option Bool) : Option Bool :=
    match isLegalEntity with
    | some false => some true
    | some true =>
        match noSpecialAccountException with
        | some true => some true
        | some false => paidNonCash
        | none => none
    | none => none

/-! Paragraph 5: third-party financial support must pass through the
corresponding fund. Paid or materially discounted work by legal entities
must have the documented consent and be paid from the fund. A citizen may
volunteer personally and without involving third parties. -/

structure Article59ThirdPartySupportCase where
  supportRelatedToCampaignResult : Option Bool
  financialSupportTransferredThroughCorrespondingFund : Option Bool
  paidWorkGoodsOrServicesProvided : Option Bool
  writtenOrDocumentedConsentOfAuthorisedCampaignActor : Option Bool
  paidFromCorrespondingFund : Option Bool
  freeOrUnreasonablyPricedSupportByLegalEntity : Option Bool
  volunteerIsCitizenActingPersonally : Option Bool
  volunteerWorkIsFree : Option Bool
  volunteerUsesNoThirdParty : Option Bool
  deriving Repr

def article59VolunteerExceptionApplies
    (facts : Article59ThirdPartySupportCase) : Option Bool :=
  andFact facts.volunteerIsCitizenActingPersonally
    (andFact facts.volunteerWorkIsFree facts.volunteerUsesNoThirdParty)

def article59ThirdPartySupportAssessment
    (facts : Article59ThirdPartySupportCase) : Assessment :=
  match facts.supportRelatedToCampaignResult with
  | some false => .notApplicable
  | some true =>
      match negateFact facts.freeOrUnreasonablyPricedSupportByLegalEntity with
      | some false => .violated
      | some true =>
          match article59VolunteerExceptionApplies facts with
          | some true => .satisfied
          | some false =>
              allRequired
                [ facts.financialSupportTransferredThroughCorrespondingFund
                , article59PaidSupportCondition facts
                ]
          | none => .unresolved
      | none => .unresolved
  | none => .unresolved
where
  article59PaidSupportCondition (facts : Article59ThirdPartySupportCase) : Option Bool :=
    match facts.paidWorkGoodsOrServicesProvided with
    | some false => some true
    | some true =>
        andFact facts.writtenOrDocumentedConsentOfAuthorisedCampaignActor
          facts.paidFromCorrespondingFund
    | none => none

theorem article59_volunteer_exception_is_personal_and_unfunded :
    article59VolunteerExceptionApplies
      { supportRelatedToCampaignResult := some true
        financialSupportTransferredThroughCorrespondingFund := some false
        paidWorkGoodsOrServicesProvided := some false
        writtenOrDocumentedConsentOfAuthorisedCampaignActor := none
        paidFromCorrespondingFund := none
        freeOrUnreasonablyPricedSupportByLegalEntity := some false
        volunteerIsCitizenActingPersonally := some true
        volunteerWorkIsFree := some true
        volunteerUsesNoThirdParty := some true } = some true ∧
    article59VolunteerExceptionApplies
      { supportRelatedToCampaignResult := some true
        financialSupportTransferredThroughCorrespondingFund := some false
        paidWorkGoodsOrServicesProvided := some false
        writtenOrDocumentedConsentOfAuthorisedCampaignActor := none
        paidFromCorrespondingFund := none
        freeOrUnreasonablyPricedSupportByLegalEntity := some false
        volunteerIsCitizenActingPersonally := some true
        volunteerWorkIsFree := some true
        volunteerUsesNoThirdParty := some false } = some false ∧
    article59ThirdPartySupportAssessment
      { supportRelatedToCampaignResult := some true
        financialSupportTransferredThroughCorrespondingFund := some false
        paidWorkGoodsOrServicesProvided := some false
        writtenOrDocumentedConsentOfAuthorisedCampaignActor := none
        paidFromCorrespondingFund := none
        freeOrUnreasonablyPricedSupportByLegalEntity := some false
        volunteerIsCitizenActingPersonally := some true
        volunteerWorkIsFree := some true
        volunteerUsesNoThirdParty := some true } = .satisfied ∧
    article59ThirdPartySupportAssessment
      { supportRelatedToCampaignResult := some true
        financialSupportTransferredThroughCorrespondingFund := some false
        paidWorkGoodsOrServicesProvided := some false
        writtenOrDocumentedConsentOfAuthorisedCampaignActor := none
        paidFromCorrespondingFund := none
        freeOrUnreasonablyPricedSupportByLegalEntity := some false
        volunteerIsCitizenActingPersonally := some true
        volunteerWorkIsFree := some true
        volunteerUsesNoThirdParty := some false } = .violated := by
  decide

/-! Paragraph 6: only money lawfully credited to the relevant fund is used
for campaigning and other result-oriented campaign activity. The separate
exception permits an association that nominated a list to use qualifying
movable/immovable property already in its possession on the appointment-
decision publication date, excluding securities, printed products and
consumables. -/

def article59FundMoneyLegitimatelyReceivedAssessment
    (campaignExpensePaid : Option Bool)
    (moneyWasCreditedToCorrespondingFund : Option Bool) : Assessment :=
  match campaignExpensePaid with
  | some false => .notApplicable
  | some true => assessmentOf moneyWasCreditedToCorrespondingFund
  | none => .unresolved

def article59AssociationPropertyExceptionAssessment
    (associationNominatedCandidateList : Option Bool)
    (propertyWasInAssociationUseOnAppointmentPublicationDate : Option Bool)
    (propertyIsSecuritiesPrintedProductsOrConsumables : Option Bool) : Assessment :=
  match associationNominatedCandidateList with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ propertyWasInAssociationUseOnAppointmentPublicationDate
        , negateFact propertyIsSecuritiesPrintedProductsOrConsumables
        ]
  | none => .unresolved

/-! Paragraph 7: the bank supplies periodic account inflow/outflow
information on request. Certified primary documents are due within three
days, or immediately when the request occurs three days before voting. -/

def article59PrimaryDocumentsDeadlineMet
    (daysAfterRequest : Nat)
    (requestWithinThreeDaysBeforeVoting : Bool)
    (documentsProvidedImmediately : Bool) : Bool :=
  if requestWithinThreeDaysBeforeVoting then documentsProvidedImmediately
  else decide (daysAfterRequest ≤ 3)

def article59BankInformationDutyAssessment
    (validRequestFromCommissionOrCampaignActor : Option Bool)
    (periodicAccountInformationProvided : Option Bool)
    (primaryDocumentsRequested : Option Bool)
    (daysAfterDocumentsRequest : Option Nat)
    (requestWithinThreeDaysBeforeVoting : Option Bool)
    (documentsProvidedImmediately : Option Bool) : Assessment :=
  match validRequestFromCommissionOrCampaignActor with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ periodicAccountInformationProvided
        , article59DocumentsRequestRequirement primaryDocumentsRequested
            daysAfterDocumentsRequest requestWithinThreeDaysBeforeVoting
            documentsProvidedImmediately
        ]
  | none => .unresolved
where
  article59DocumentsRequestRequirement
      (requested : Option Bool) (days : Option Nat)
      (withinThreeDays : Option Bool) (immediate : Option Bool) : Option Bool :=
    match requested with
    | some false => some true
    | some true =>
        match days, withinThreeDays, immediate with
        | some elapsed, some urgent, some immediatelyProvided =>
            some (article59PrimaryDocumentsDeadlineMet elapsed urgent immediatelyProvided)
        | _, _, _ => none
    | none => none

theorem article59_bank_documents_deadline_has_urgent_exception :
    article59PrimaryDocumentsDeadlineMet 3 false false = true ∧
    article59PrimaryDocumentsDeadlineMet 4 false false = false ∧
    article59PrimaryDocumentsDeadlineMet 0 true true = true ∧
    article59PrimaryDocumentsDeadlineMet 0 true false = false := by
  decide

/-! Paragraph 8: the commission periodically publishes fund receipt and
spending information on its official site before voting, or on the regional
commission's site if it has no site. The 130-FZ appointment-date transition
applies to the amended publication rule. -/

def article59CommissionPublicationSiteCondition
    (commissionOwnOfficialSiteAvailable : Option Bool)
    (publishedOnOwnOfficialSite : Option Bool)
    (publishedOnRegionalCommissionOfficialSite : Option Bool) : Option Bool :=
  match commissionOwnOfficialSiteAvailable with
  | some true => publishedOnOwnOfficialSite
  | some false => publishedOnRegionalCommissionOfficialSite
  | none => none

def article59CommissionPublicationAssessment
    (campaignHasNotReachedVotingDay : Option Bool)
    (commissionOwnOfficialSiteAvailable : Option Bool)
    (publishedOnOwnOfficialSite : Option Bool)
    (publishedOnRegionalCommissionOfficialSite : Option Bool)
    (publicationIsPeriodic : Option Bool)
    (includesFundInflowsAndOutflows : Option Bool) : Assessment :=
  match campaignHasNotReachedVotingDay with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ article59CommissionPublicationSiteCondition
            commissionOwnOfficialSiteAvailable publishedOnOwnOfficialSite
            publishedOnRegionalCommissionOfficialSite
        , publicationIsPeriodic
        , includesFundInflowsAndOutflows
        ]
  | none => .unresolved

/-! Paragraph 9: candidates and associations file a final report within
30 days after official publication of election results. The initiative-
group deadline is set by the relevant law. Primary documents are attached;
a law may require an earlier first report with registration/signature
documents. A candidate who lawfully did not create a fund has no report
duty under this paragraph. -/

def article59FinalReportDeadlineMet (daysAfterOfficialResults : Nat) : Bool :=
  decide (daysAfterOfficialResults ≤ 30)

structure Article59FinalReportCase where
  actorIsCandidate : Option Bool
  actorIsAssociation : Option Bool
  actorIsInitiativeGroup : Option Bool
  candidateCreatedFund : Option Bool
  reportSubmitted : Option Bool
  daysAfterOfficialPublicationOfResults : Option Nat
  initiativeGroupReportWithinLawSetTerm : Option Bool
  primaryFinancialDocumentsAttached : Option Bool
  legallyRequiredFirstReportSubmittedWithRegistrationOrSignatureDocuments : Option Bool
  firstReportRequiredByApplicableLaw : Option Bool
  deriving Repr

def article59FinalReportAssessment
    (facts : Article59FinalReportCase) : Assessment :=
  match facts.actorIsCandidate, facts.actorIsAssociation, facts.actorIsInitiativeGroup with
  | some true, _, _ =>
      match facts.candidateCreatedFund with
      | some false => .notApplicable
      | some true =>
          allRequired
            [ facts.reportSubmitted
            , facts.daysAfterOfficialPublicationOfResults.map article59FinalReportDeadlineMet
            , facts.primaryFinancialDocumentsAttached
            , article59ConditionalReportFact facts.firstReportRequiredByApplicableLaw
                facts.legallyRequiredFirstReportSubmittedWithRegistrationOrSignatureDocuments
            ]
      | none => .unresolved
  | some false, some true, _ =>
      allRequired
        [ facts.reportSubmitted
        , facts.daysAfterOfficialPublicationOfResults.map article59FinalReportDeadlineMet
        , facts.primaryFinancialDocumentsAttached
        , article59ConditionalReportFact facts.firstReportRequiredByApplicableLaw
            facts.legallyRequiredFirstReportSubmittedWithRegistrationOrSignatureDocuments
        ]
  | some false, some false, some true =>
      allRequired
        [ facts.reportSubmitted
        , facts.initiativeGroupReportWithinLawSetTerm
        , facts.primaryFinancialDocumentsAttached
        , article59ConditionalReportFact facts.firstReportRequiredByApplicableLaw
            facts.legallyRequiredFirstReportSubmittedWithRegistrationOrSignatureDocuments
        ]
  | some false, some false, some false => .notApplicable
  | _, _, _ => .unresolved
where
  article59ConditionalReportFact (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

theorem article59_final_report_deadline_and_no_fund_exception :
    article59FinalReportDeadlineMet 30 = true ∧
    article59FinalReportDeadlineMet 31 = false ∧
    article59FinalReportAssessment
      { actorIsCandidate := some true
        actorIsAssociation := some false
        actorIsInitiativeGroup := some false
        candidateCreatedFund := some false
        reportSubmitted := none
        daysAfterOfficialPublicationOfResults := none
        initiativeGroupReportWithinLawSetTerm := none
        primaryFinancialDocumentsAttached := none
        legallyRequiredFirstReportSubmittedWithRegistrationOrSignatureDocuments := none
        firstReportRequiredByApplicableLaw := none } = .notApplicable := by
  decide

/-! Paragraph 9.1: copies of reports are placed on a permitted official
website no later than five days after receipt by the commission. -/

def article59ReportCopyPublicationWithinFiveDays (daysAfterReceipt : Nat) : Bool :=
  decide (daysAfterReceipt ≤ 5)

def article59ReportCopyPublicationAssessment
    (reportCopyReceivedByCommission : Option Bool)
    (daysAfterReceipt : Option Nat)
    (publishedOnPermittedOfficialSite : Option Bool) : Assessment :=
  match reportCopyReceivedByCommission with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ daysAfterReceipt.map article59ReportCopyPublicationWithinFiveDays
        , publishedOnPermittedOfficialSite
        ]
  | none => .unresolved

theorem article59_report_copy_publication_deadline_is_five_days :
    article59ReportCopyPublicationWithinFiveDays 5 = true ∧
    article59ReportCopyPublicationWithinFiveDays 6 = false := by
  decide

/-! Paragraph 10 is repealed and remains in the structural inventory only. -/

/-! Paragraph 11: after voting, unused funds are returned to donors in
proportion to their contributions. Any money left after 60 days is sent by
the bank to the corresponding budget and the account is closed. -/

def article59ResidualFundsTransferThresholdReached (daysAfterVoting : Nat) : Bool :=
  decide (daysAfterVoting ≥ 60)

def article59UnusedFundsSettlementAssessment
    (votingCompleted : Option Bool)
    (unusedFundsRemain : Option Bool)
    (returnedProportionallyToDonors : Option Bool)
    (daysAfterVoting : Option Nat)
    (remainingBalanceTransferredToBudget : Option Bool)
    (specialAccountClosed : Option Bool) : Assessment :=
  match votingCompleted, unusedFundsRemain with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ returnedProportionallyToDonors
        , match daysAfterVoting with
          | some days =>
              if article59ResidualFundsTransferThresholdReached days then
                andFact remainingBalanceTransferredToBudget specialAccountClosed
              else some true
          | none => none
        ]
  | _, _ => .unresolved

theorem article59_unused_funds_have_proportional_and_sixty_day_stages :
    article59ResidualFundsTransferThresholdReached 59 = false ∧
    article59ResidualFundsTransferThresholdReached 60 = true ∧
    article59UnusedFundsSettlementAssessment
      (some true) (some true) (some true) (some 59) (some false) (some false) = .satisfied ∧
    article59UnusedFundsSettlementAssessment
      (some true) (some true) (some true) (some 60) (some true) (some true) = .satisfied ∧
    article59UnusedFundsSettlementAssessment
      (some true) (some true) (some true) (some 60) (some false) (some true) = .violated := by
  decide

/-! Paragraph 12 delegates the detailed taxation and expenditure regime
for election/referendum funds, donations and transfers to federal laws. -/

def article59TaxAndExpenditureDelegationAssessment
    (applicableFederalTaxAndExpenditureRulesExist : Option Bool) : Assessment :=
  assessmentOf applicableFederalTaxAndExpenditureRulesExist

/-! Paragraph 13: commissions control fund formation and expenditure.
Registration and legal-entity authorities must check donor information
free of charge and report results to the commission within five days after
receiving its submission. -/

def article59DonorInformationVerificationDeadlineMet (daysAfterSubmission : Nat) : Bool :=
  decide (daysAfterSubmission ≤ 5)

def article59DonorVerificationAssessment
    (commissionControlPerformed : Option Bool)
    (authorityReceivedCommissionSubmission : Option Bool)
    (donorInformationCheckedFreeOfCharge : Option Bool)
    (verificationResultsSentToCommission : Option Bool)
    (daysAfterSubmission : Option Nat) : Assessment :=
  match authorityReceivedCommissionSubmission with
  | some false =>
      assessmentOf commissionControlPerformed
  | some true =>
      allRequired
        [ commissionControlPerformed
        , donorInformationCheckedFreeOfCharge
        , verificationResultsSentToCommission
        , daysAfterSubmission.map article59DonorInformationVerificationDeadlineMet
        ]
  | none => .unresolved

theorem article59_donor_verification_deadline_is_five_days :
    article59DonorInformationVerificationDeadlineMet 5 = true ∧
    article59DonorInformationVerificationDeadlineMet 6 = false ∧
    article59DonorVerificationAssessment (some true) (some true) (some true)
      (some true) (some 5) = .satisfied ∧
    article59DonorVerificationAssessment (some true) (some true) (some true)
      (some true) (some 6) = .violated := by
  decide

end RFElectionLaw.Article59Semantics
