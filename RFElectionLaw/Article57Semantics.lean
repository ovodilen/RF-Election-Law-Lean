import RFElectionLaw.Article57
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 57 of Federal Law 67-FZ.

The model separates election and referendum budget sources, the 10-day
financing deadline, special DЭГ commissions, pre-appointment referendum
signature-check spending, budget administrators, reporting, bank-account
governance, transaction-information duties, fee/interest rules, separate
accounting, procurement rules, and year-end carryover.

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/8eead6428d0d7cf470507cf6d65bf12485571645/

The source for the act remains a user-supplied HTTP copy without TLS
authentication. Budgets, appointment/publication dates, financial records,
bank agreements and procurement documents are external evidence. Unknowns
remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article57Semantics

open RFElectionLaw.Article19Semantics

def article57SemanticProvisionIds : List String :=
  [
    "article-57/paragraph-1",
    "article-57/paragraph-1.1",
    "article-57/paragraph-2",
    "article-57/paragraph-3",
    "article-57/paragraph-3.1",
    "article-57/paragraph-4",
    "article-57/paragraph-5",
    "article-57/paragraph-6",
    "article-57/paragraph-7",
    "article-57/paragraph-7.1",
    "article-57/paragraph-8",
    "article-57/paragraph-9",
    "article-57/paragraph-10",
    "article-57/paragraph-11",
    "article-57/paragraph-12"
  ]

theorem article57_semantic_inventory_matches_structural_coverage :
    article57SemanticProvisionIds = RFElectionLaw.article57Coverage.expectedProvisionIds := by
  decide

theorem article57_structural_coverage_is_valid :
    RFElectionLaw.article57Coverage.valid = true := by
  decide

/-! Paragraph 1: election expenditure is paid from the budget appropriate
to the election level and is financed under the budget schedule no later
than ten days from official publication of the appointment decision. -/

def article57FinancingDeadlineMet (daysAfterPublication : Nat) : Bool :=
  decide (daysAfterPublication ≤ 10)

structure Article57ElectionFinancingCase where
  electionAppointmentDecisionOfficiallyPublished : Option Bool
  expendituresRelateToElectionPreparationOrConduct : Option Bool
  financingFromCorrespondingBudget : Option Bool
  followsApprovedBudgetSchedule : Option Bool
  daysFromPublicationToFinancing : Option Nat
  deriving Repr

def article57ElectionFinancingAssessment
    (facts : Article57ElectionFinancingCase) : Assessment :=
  match facts.electionAppointmentDecisionOfficiallyPublished,
        facts.expendituresRelateToElectionPreparationOrConduct with
  | some false, _ => .unresolved
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.financingFromCorrespondingBudget
        , facts.followsApprovedBudgetSchedule
        , facts.daysFromPublicationToFinancing.map article57FinancingDeadlineMet
        ]
  | _, _ => .unresolved

theorem article57_election_financing_checks_source_schedule_and_ten_days :
    article57ElectionFinancingAssessment
      { electionAppointmentDecisionOfficiallyPublished := some true
        expendituresRelateToElectionPreparationOrConduct := some true
        financingFromCorrespondingBudget := some true
        followsApprovedBudgetSchedule := some true
        daysFromPublicationToFinancing := some 10 } = .satisfied ∧
    article57ElectionFinancingAssessment
      { electionAppointmentDecisionOfficiallyPublished := some true
        expendituresRelateToElectionPreparationOrConduct := some true
        financingFromCorrespondingBudget := some true
        followsApprovedBudgetSchedule := some true
        daysFromPublicationToFinancing := some 11 } = .violated ∧
    article57FinancingDeadlineMet 10 = true ∧
    article57FinancingDeadlineMet 11 = false := by
  decide

/-! Paragraph 1.1: the CEC finances the special territorial DE-voting
commission and the statutory special precinct commissions from the federal
budget. The model requires all three facts: commission class, competent
payer, and source. -/

def article57SpecialCommissionFinancingAssessment
    (commissionIsStatutorySpecialDEGCommission : Option Bool)
    (financedByCentralElectionCommission : Option Bool)
    (financedFromFederalBudget : Option Bool) : Assessment :=
  match commissionIsStatutorySpecialDEGCommission with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ financedByCentralElectionCommission
        , financedFromFederalBudget
        ]
  | none => .unresolved

theorem article57_special_commission_financing_is_federal_and_cec_responsibility :
    article57SpecialCommissionFinancingAssessment (some true) (some true) (some true) = .satisfied ∧
    article57SpecialCommissionFinancingAssessment (some true) (some true) (some false) = .violated ∧
    article57SpecialCommissionFinancingAssessment (some false) none none = .notApplicable := by
  decide

/-! Paragraph 2: federal referendum expenditures come from the federal
budget; subject and local referenda use their respective budgets. Before
the official appointment decision is published, only signature verification
expenses may be charged. -/

inductive Article57ReferendumLevel where
  | federal
  | subject
  | local
  deriving BEq, DecidableEq, Repr

inductive Article57BudgetLevel where
  | federal
  | subject
  | municipal
  deriving BEq, DecidableEq, Repr

def article57ReferendumBudgetMatches
    (referendum : Article57ReferendumLevel)
    (budget : Article57BudgetLevel) : Bool :=
  match referendum, budget with
  | .federal, .federal => true
  | .subject, .subject => true
  | .local, .municipal => true
  | _, _ => false

structure Article57ReferendumFinancingCase where
  referendum : Article57ReferendumLevel
  budget : Article57BudgetLevel
  appointmentDecisionPublished : Option Bool
  expenseIsSignatureVerification : Option Bool
  deriving Repr

def article57ReferendumFinancingAssessment
    (facts : Article57ReferendumFinancingCase) : Assessment :=
  allRequired
    [ some (article57ReferendumBudgetMatches facts.referendum facts.budget)
    , match facts.appointmentDecisionPublished with
      | some true => some true
      | some false => facts.expenseIsSignatureVerification
      | none => none
    ]

theorem article57_referendum_budget_and_predecision_exception :
    article57ReferendumBudgetMatches .federal .federal = true ∧
    article57ReferendumBudgetMatches .subject .subject = true ∧
    article57ReferendumBudgetMatches .local .municipal = true ∧
    article57ReferendumBudgetMatches .federal .municipal = false ∧
    article57ReferendumFinancingAssessment
      { referendum := .local
        budget := .municipal
        appointmentDecisionPublished := some false
        expenseIsSignatureVerification := some true } = .satisfied ∧
    article57ReferendumFinancingAssessment
      { referendum := .local
        budget := .municipal
        appointmentDecisionPublished := some false
        expenseIsSignatureVerification := some false } = .violated := by
  decide

/-! Paragraph 3: the statutory principal administrators depend on the
budget level. -/

inductive Article57PrincipalAdministrator where
  | centralElectionCommission
  | regionalElectionCommission
  | municipalOrganizingElectionCommission
  | other
  deriving BEq, DecidableEq, Repr

def article57PrincipalAdministratorMatches
    (budget : Article57BudgetLevel)
    (administrator : Article57PrincipalAdministrator) : Bool :=
  match budget, administrator with
  | .federal, .centralElectionCommission => true
  | .subject, .regionalElectionCommission => true
  | .municipal, .municipalOrganizingElectionCommission => true
  | _, _ => false

theorem article57_principal_administrator_depends_on_budget_level :
    article57PrincipalAdministratorMatches .federal .centralElectionCommission = true ∧
    article57PrincipalAdministratorMatches .subject .regionalElectionCommission = true ∧
    article57PrincipalAdministratorMatches .municipal .municipalOrganizingElectionCommission = true ∧
    article57PrincipalAdministratorMatches .federal .regionalElectionCommission = false := by
  decide

/-! Paragraph 3.1: regional/federal-territory/local support for federal
elections is a permission only when another federal law authorizes it and
the expenditure is within the permitted support purposes. -/

def article57SupportForFederalElectionAssessment
    (federalElection : Option Bool)
    (federalLawAuthorizesSupport : Option Bool)
    (supportPurposeIsStatutorilyCovered : Option Bool)
    (fundingFromPermittedSubnationalBudget : Option Bool) : Assessment :=
  match federalElection, federalLawAuthorizesSupport with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ supportPurposeIsStatutorilyCovered
        , fundingFromPermittedSubnationalBudget
        ]
  | _, _ => .unresolved

/-! Paragraphs 4 and 5 are repealed and stay in the structural inventory
without active rules. -/

/-! Paragraph 6: commissions submit spending reports to the corresponding
legislative/representative bodies. Commission chairpersons are accountable
for matching financial documents to commission decisions and for submitting
reports within the legally established time and procedure. No fixed number
of days is invented here. -/

def article57FinancialReportingAssessment
    (reportingDutyApplies : Option Bool)
    (reportSubmittedToCorrectRepresentativeBody : Option Bool)
    (financialDocumentsMatchCommissionDecisions : Option Bool)
    (reportSubmittedWithinLegalTermAndProcedure : Option Bool) : Assessment :=
  match reportingDutyApplies with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ reportSubmittedToCorrectRepresentativeBody
        , financialDocumentsMatchCommissionDecisions
        , reportSubmittedWithinLegalTermAndProcedure
        ]
  | none => .unresolved

/-! Paragraph 7: the authority setting the account/transfer procedure must
obtain the appropriate Central Bank agreement. The choice of bank depends
on commission tier and local availability of a Bank of Russia institution. -/

inductive Article57CommissionTier where
  | other
  | district
  | territorial
  deriving BEq, DecidableEq, Repr

inductive Article57AccountBank where
  | bankOfRussia
  | sberbank
  | other
  deriving BEq, DecidableEq, Repr

def article57AccountProcedureAssessment
    (federalBudgetFunds : Option Bool)
    (procedureSetByCompetentElectionCommission : Option Bool)
    (centralBankAgreementObtained : Option Bool) : Assessment :=
  match federalBudgetFunds with
  | some false =>
      allRequired
        [ procedureSetByCompetentElectionCommission
        , centralBankAgreementObtained
        ]
  | some true =>
      allRequired
        [ procedureSetByCompetentElectionCommission
        , centralBankAgreementObtained
        ]
  | none => .unresolved

def article57AccountBankAllowed
    (tier : Article57CommissionTier)
    (bank : Article57AccountBank)
    (bankOfRussiaInstitutionAvailableLocally : Option Bool) : Option Bool :=
  match tier, bank, bankOfRussiaInstitutionAvailableLocally with
  | .district, .sberbank, _ => some true
  | .territorial, .sberbank, _ => some true
  | .district, _, _ => some false
  | .territorial, _, _ => some false
  | .other, .bankOfRussia, some true => some true
  | .other, .sberbank, some false => some true
  | .other, .bankOfRussia, some false => some false
  | .other, .sberbank, some true => some false
  | .other, .other, _ => some false
  | .other, _, none => none

theorem article57_account_bank_route_observes_commission_tier_and_availability :
    article57AccountBankAllowed .district .sberbank (some true) = some true ∧
    article57AccountBankAllowed .territorial .sberbank (some false) = some true ∧
    article57AccountBankAllowed .other .bankOfRussia (some true) = some true ∧
    article57AccountBankAllowed .other .sberbank (some false) = some true ∧
    article57AccountBankAllowed .other .sberbank (some true) = some false ∧
    article57AccountBankAllowed .other .bankOfRussia none = none := by
  decide

/-! Paragraph 7.1: Sberbank or, in the statutory Article 81(7) case, Bank
PSB provides transaction information to the regional election commission
under the required agreement. -/

def article57BankTransactionReportingAssessment
    (bankIsSberbankOrPermittedPSB : Option Bool)
    (statutoryAgreementExists : Option Bool)
    (transactionsForLowerCommissionAccountsReported : Option Bool) : Assessment :=
  match bankIsSberbankOrPermittedPSB with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ statutoryAgreementExists
        , transactionsForLowerCommissionAccountsReported
        ]
  | none => .unresolved

/-! Paragraph 8: banks charge no account-opening/transaction fees and pay
no interest on funds held in the commission accounts. -/

def article57BankChargesAssessment
    (accountOpeningOrTransactionFeeCharged : Option Bool)
    (interestPaidToCommissionOnAccountBalance : Option Bool) : Assessment :=
  allRequired
    [ negateFact accountOpeningOrTransactionFeeCharged
    , negateFact interestPaidToCommissionOnAccountBalance
    ]

/-! Paragraph 9: money received from different budget levels is accounted
for separately in bookkeeping, cash accounting and reporting. -/

def article57SeparateBudgetAccountingAssessment
    (fundsReceivedFromMultipleBudgetLevels : Option Bool)
    (bookkeepingSeparatedBySource : Option Bool)
    (cashAccountingSeparatedBySource : Option Bool)
    (reportsSeparatedBySource : Option Bool) : Assessment :=
  match fundsReceivedFromMultipleBudgetLevels with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ bookkeepingSeparatedBySource
        , cashAccountingSeparatedBySource
        , reportsSeparatedBySource
        ]
  | none => .unresolved

/-! Paragraph 10: procurements are governed by Federal Law 44-FZ where it
applies; the Civil Code governs the residual relations to which 44-FZ does
not apply. -/

def article57ProcurementAssessment
    (procurementOccurs : Option Bool)
    (law44Applies : Option Bool)
    (compliesWithLaw44 : Option Bool)
    (compliesWithCivilCode : Option Bool) : Assessment :=
  match procurementOccurs, law44Applies with
  | some false, _ => .notApplicable
  | some true, some true => assessmentOf compliesWithLaw44
  | some true, some false => assessmentOf compliesWithCivilCode
  | _, _ => .unresolved

/-! Paragraph 11: before the appointment decision is officially published,
the commission may procure campaign-related goods/services only within the
approved budget schedule. This is a limited permission, not an unrestricted
spending power. -/

def article57PreAppointmentProcurementAssessment
    (procurementBeforeAppointmentPublication : Option Bool)
    (followsApprovedBudgetSchedule : Option Bool)
    (purposeIsElectionOrReferendumPreparation : Option Bool) : Assessment :=
  match procurementBeforeAppointmentPublication with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ followsApprovedBudgetSchedule
        , purposeIsElectionOrReferendumPreparation
        ]
  | none => .unresolved

/-! Paragraph 12: balances on commission accounts at year-end remain
earmarked for the same election/referendum until that campaign is complete;
they are not returned to the unified budget account in that period. -/

def article57YearEndCarryoverAssessment
    (campaignContinuesAfterFinancialYearEnd : Option Bool)
    (relevantBudgetBalanceRemainsOnCommissionAccount : Option Bool)
    (transferredToUnifiedBudgetAccount : Option Bool)
    (usedForSameStatutoryCampaignPurpose : Option Bool) : Assessment :=
  match campaignContinuesAfterFinancialYearEnd,
        relevantBudgetBalanceRemainsOnCommissionAccount with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ negateFact transferredToUnifiedBudgetAccount
        , usedForSameStatutoryCampaignPurpose
        ]
  | _, _ => .unresolved

theorem article57_budget_controls_are_separate_and_executable :
    article57BankChargesAssessment (some false) (some false) = .satisfied ∧
    article57BankChargesAssessment (some true) (some false) = .violated ∧
    article57SeparateBudgetAccountingAssessment (some true) (some true)
      (some true) (some true) = .satisfied ∧
    article57SeparateBudgetAccountingAssessment (some true) (some true)
      (some false) (some true) = .violated ∧
    article57ProcurementAssessment (some true) (some true)
      (some true) (some false) = .satisfied ∧
    article57ProcurementAssessment (some true) (some false)
      (some false) (some true) = .satisfied ∧
    article57YearEndCarryoverAssessment (some true) (some true)
      (some false) (some true) = .satisfied ∧
    article57YearEndCarryoverAssessment (some true) (some true)
      (some true) (some true) = .violated := by
  decide

end RFElectionLaw.Article57Semantics
