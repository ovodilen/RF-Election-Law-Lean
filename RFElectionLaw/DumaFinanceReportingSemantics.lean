import RFElectionLaw.Duma
import RFElectionLaw.Article19Semantics
import RFElectionLaw.Duma.DeadlineSemantics

/-!
Executable special-account, donation-processing, financial-reporting and
public-budget close-out semantics for State Duma elections, Federal Law
No. 20-FZ, Articles 72–76.

Deadlines are anchored to their statutory event (list certification,
notification of nomination, payment-document receipt, voting day, official
publication of results or presentation of a report). Business-day and
operational-day counts are explicit inputs, not silently equated with
calendar days. Donation and reporting thresholds use strict/inclusive
comparisons exactly as worded in the source provisions.
-/

namespace RFElectionLaw.DumaFinanceReportingSemantics

open RFElectionLaw.Duma
open RFElectionLaw.Article19Semantics

def dumaFinanceReportingProvisionIds : List String :=
  dumaArticle72Coverage.expectedProvisionIds ++
  dumaArticle73Coverage.expectedProvisionIds ++
  dumaArticle74Coverage.expectedProvisionIds ++
  dumaArticle75Coverage.expectedProvisionIds ++
  dumaArticle76Coverage.expectedProvisionIds

theorem duma_finance_reporting_provision_count_is_exact :
    dumaFinanceReportingProvisionIds.length = 43 := by
  decide

theorem duma_finance_reporting_article_coverages_are_valid :
    dumaArticle72Coverage.valid = true ∧
    dumaArticle73Coverage.valid = true ∧
    dumaArticle74Coverage.valid = true ∧
    dumaArticle75Coverage.valid = true ∧
    dumaArticle76Coverage.valid = true := by
  decide

/-! Article 72 — one special election account is opened for each fund.
The supporting document must be issued within three days of its statutory
trigger; the account is frozen on voting day, subject to the express
postponed-credit, unspent-refund and approved pre-freeze performance routes. -/

inductive DumaArticle72AccountHolder where
  | politicalParty
  | regionalPartyBranch
  | singleMemberCandidate
  deriving BEq, DecidableEq, Repr

structure DumaArticle72AccountOpeningCase where
  holder : DumaArticle72AccountHolder
  federalListCertifiedByCEC : Option Bool
  partyFinancialRepresentativesRegistered : Option Bool
  regionalFinancialRepresentativesRegistered : Option Bool
  candidateNominationNotifiedToCommission : Option Bool
  supportingDocumentIssuedWithinThreeDays : Option Bool
  deriving Repr

def dumaArticle72AccountOpeningAssessment
    (facts : DumaArticle72AccountOpeningCase) : Assessment :=
  let trigger :=
    match facts.holder with
    | .politicalParty =>
        allRequired [facts.federalListCertifiedByCEC,
          facts.partyFinancialRepresentativesRegistered]
    | .regionalPartyBranch =>
        assessmentOf facts.regionalFinancialRepresentativesRegistered
    | .singleMemberCandidate =>
        assessmentOf facts.candidateNominationNotifiedToCommission
  match trigger with
  | .satisfied => assessmentOf facts.supportingDocumentIssuedWithinThreeDays
  | .violated => .violated
  | .unresolved => .unresolved
  | .notApplicable => .notApplicable

def dumaArticle72SpecialAccountsPerFundAllowed (accountCount : Nat) : Bool :=
  decide (accountCount ≤ dumaArticle72MaximumSpecialAccountsPerEntity)

structure DumaArticle72AfterVotingOperation where
  votingHasStarted : Bool
  isReturnOfUnspentFunds : Bool
  isCreditTransferredBeforeVotingDay : Bool
  workOrGoodsProvidedBeforeFreeze : Bool
  commissionExtendedPaymentOperations : Bool
  deriving Repr

def dumaArticle72AfterVotingOperationPermitted
    (facts : DumaArticle72AfterVotingOperation) : Bool :=
  !facts.votingHasStarted ||
    facts.isReturnOfUnspentFunds ||
    facts.isCreditTransferredBeforeVotingDay ||
    (facts.workOrGoodsProvidedBeforeFreeze &&
      facts.commissionExtendedPaymentOperations)

def dumaArticle72AccountClosedBeforeFinalReport
    (accountClosed : Option Bool) : Assessment :=
  assessmentOf accountClosed

theorem duma_article72_opening_documents_and_account_count :
    dumaArticle72AccountOpeningAssessment
      { holder := .politicalParty,
        federalListCertifiedByCEC := some true,
        partyFinancialRepresentativesRegistered := some true,
        regionalFinancialRepresentativesRegistered := none,
        candidateNominationNotifiedToCommission := none,
        supportingDocumentIssuedWithinThreeDays := some true } = .satisfied ∧
    dumaArticle72AccountOpeningAssessment
      { holder := .politicalParty,
        federalListCertifiedByCEC := some true,
        partyFinancialRepresentativesRegistered := some true,
        regionalFinancialRepresentativesRegistered := none,
        candidateNominationNotifiedToCommission := none,
        supportingDocumentIssuedWithinThreeDays := some false } = .violated ∧
    dumaArticle72AccountOpeningAssessment
      { holder := .singleMemberCandidate,
        federalListCertifiedByCEC := none,
        partyFinancialRepresentativesRegistered := none,
        regionalFinancialRepresentativesRegistered := none,
        candidateNominationNotifiedToCommission := none,
        supportingDocumentIssuedWithinThreeDays := some true } = .unresolved ∧
    dumaArticle72SpecialAccountsPerFundAllowed 1 = true ∧
    dumaArticle72SpecialAccountsPerFundAllowed 2 = false := by
  decide

theorem duma_article72_voting_day_freeze_has_only_stated_exceptions :
    dumaArticle72AfterVotingOperationPermitted
      { votingHasStarted := true, isReturnOfUnspentFunds := true,
        isCreditTransferredBeforeVotingDay := false,
        workOrGoodsProvidedBeforeFreeze := false,
        commissionExtendedPaymentOperations := false } = true ∧
    dumaArticle72AfterVotingOperationPermitted
      { votingHasStarted := true, isReturnOfUnspentFunds := false,
        isCreditTransferredBeforeVotingDay := true,
        workOrGoodsProvidedBeforeFreeze := false,
        commissionExtendedPaymentOperations := false } = true ∧
    dumaArticle72AfterVotingOperationPermitted
      { votingHasStarted := true, isReturnOfUnspentFunds := false,
        isCreditTransferredBeforeVotingDay := false,
        workOrGoodsProvidedBeforeFreeze := true,
        commissionExtendedPaymentOperations := true } = true ∧
    dumaArticle72AfterVotingOperationPermitted
      { votingHasStarted := true, isReturnOfUnspentFunds := false,
        isCreditTransferredBeforeVotingDay := false,
        workOrGoodsProvidedBeforeFreeze := true,
        commissionExtendedPaymentOperations := false } = false := by
  decide

/-! Article 73 — payments are credited promptly, invalid donations are
returned within ten days, anonymous donations are transferred to federal
budget revenue within ten days, and election-related support must pass
through the election fund unless it is the citizen's personal voluntary work. -/

def dumaArticle73PaymentDocumentCreditNextOperationalDay
    (operationalDaysAfterReceipt : Nat) : Bool :=
  decide (operationalDaysAfterReceipt ≤ 1)

def dumaArticle73PaymentTransferWithinThreeBusinessDays
    (businessDaysFromDebitOrCashPresentation : Nat) : Bool :=
  decide (businessDaysFromDebitOrCashPresentation ≤
    dumaArticle73MaximumDonationTransferWorkingDays)

def dumaArticle73InvalidDonationReturnOnTime (daysAfterCredit : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterCredit dumaArticle73InvalidDonationReturnDeadlineDays

def dumaArticle73AnonymousDonationBudgetTransferOnTime
    (daysAfterCredit : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterCredit dumaArticle73InvalidDonationReturnDeadlineDays

def dumaArticle73ThirdPartyPaidSupportAssessment
    (supportIsElectionRelated : Bool)
    (writtenFinancialRepresentativeConsent : Option Bool)
    (paymentMadeFromElectionFund : Option Bool)
    (settlementWasNonCash : Option Bool) : Assessment :=
  if !supportIsElectionRelated then
    .notApplicable
  else
    allRequired
      [writtenFinancialRepresentativeConsent,
       paymentMadeFromElectionFund, settlementWasNonCash]

def dumaArticle73VolunteerPersonalWorkAssessment
    (workPerformedPersonallyByCitizen : Option Bool)
    (thirdPartiesWereNotEngaged : Option Bool) : Assessment :=
  allRequired [workPerformedPersonallyByCitizen,
    thirdPartiesWereNotEngaged]

theorem duma_article73_donation_processing_deadlines :
    dumaArticle73PaymentDocumentCreditNextOperationalDay 1 = true ∧
    dumaArticle73PaymentDocumentCreditNextOperationalDay 2 = false ∧
    dumaArticle73PaymentTransferWithinThreeBusinessDays 3 = true ∧
    dumaArticle73PaymentTransferWithinThreeBusinessDays 4 = false ∧
    dumaArticle73InvalidDonationReturnOnTime 0 = false ∧
    dumaArticle73InvalidDonationReturnOnTime 1 = true ∧
    dumaArticle73InvalidDonationReturnOnTime 10 = true ∧
    dumaArticle73InvalidDonationReturnOnTime 11 = true ∧
    dumaArticle73InvalidDonationReturnOnTime 12 = false ∧
    dumaArticle73AnonymousDonationBudgetTransferOnTime 0 = false ∧
    dumaArticle73AnonymousDonationBudgetTransferOnTime 1 = true ∧
    dumaArticle73AnonymousDonationBudgetTransferOnTime 10 = true ∧
    dumaArticle73AnonymousDonationBudgetTransferOnTime 11 = true ∧
    dumaArticle73AnonymousDonationBudgetTransferOnTime 12 = false := by
  decide

theorem duma_article73_support_must_use_fund_or_citizen_volunteer_exception :
    dumaArticle73ThirdPartyPaidSupportAssessment true (some true)
      (some true) (some true) = .satisfied ∧
    dumaArticle73ThirdPartyPaidSupportAssessment true (some true)
      (some false) (some true) = .violated ∧
    dumaArticle73ThirdPartyPaidSupportAssessment false none none none =
      .notApplicable ∧
    dumaArticle73VolunteerPersonalWorkAssessment (some true) (some true) =
      .satisfied ∧
    dumaArticle73VolunteerPersonalWorkAssessment (some true) (some false) =
      .violated := by
  decide

/-! Article 74 — final reports, online publication and periodic bank
disclosure. Larger party transactions use a 400,000-ruble threshold, while
regional-branch and candidate transactions use 100,000 rubles. The word
"exceeds" is strict. -/

def dumaArticle74FinalFinancialReportOnTime
    (daysAfterOfficialPublicationOfGeneralResults : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterOfficialPublicationOfGeneralResults dumaArticle74FinalFinancialReportDeadlineDays

def dumaArticle74ReportCopyPublicationOnTime
    (daysAfterReportReceived : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterReportReceived 5

def dumaArticle74BankInformationPeriodicIntervalAllowed
    (daysBeforeVoting : Nat)
    (operationalDaysSinceLastInformation : Nat) : Bool :=
  if daysBeforeVoting < 10 then
    decide (operationalDaysSinceLastInformation ≤ 3)
  else
    decide (operationalDaysSinceLastInformation ≤ 7)

inductive DumaArticle74FundType where
  | politicalParty
  | regionalBranch
  | candidate
  deriving BEq, DecidableEq, Repr

def dumaArticle74PublicDisclosureTransactionThresholdRubles
    (fundType : DumaArticle74FundType) : Nat :=
  match fundType with
  | .politicalParty => 400000
  | .regionalBranch | .candidate => 100000

def dumaArticle74PublicDisclosureTransactionRequired
    (fundType : DumaArticle74FundType) (expenseRubles : Nat) : Bool :=
  decide (expenseRubles >
    dumaArticle74PublicDisclosureTransactionThresholdRubles fundType)

def dumaArticle74PublicDisclosureLegalEntityDonationRequired
    (fundType : DumaArticle74FundType) (donationRubles : Nat) : Bool :=
  decide (donationRubles >
    (match fundType with
     | .politicalParty => 200000
     | .regionalBranch | .candidate => 50000))

def dumaArticle74PublicDisclosureCitizenDonationCountRequired
    (citizenDonationRubles : Nat) : Bool :=
  decide (citizenDonationRubles > 20000)

def dumaArticle74BankResponseWithinThreeDays
    (daysAfterCommissionRequest : Nat)
    (withinThreeDaysBeforeVoting : Bool)
    (responseMadeImmediately : Bool) : Bool :=
  if withinThreeDaysBeforeVoting then
    responseMadeImmediately
  else
    RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
      daysAfterCommissionRequest 3

theorem duma_article74_financial_reporting_and_periodic_disclosure :
    dumaArticle74FinalFinancialReportOnTime 0 = false ∧
    dumaArticle74FinalFinancialReportOnTime 1 = true ∧
    dumaArticle74FinalFinancialReportOnTime 30 = true ∧
    dumaArticle74FinalFinancialReportOnTime 31 = true ∧
    dumaArticle74FinalFinancialReportOnTime 32 = false ∧
    dumaArticle74ReportCopyPublicationOnTime 0 = false ∧
    dumaArticle74ReportCopyPublicationOnTime 1 = true ∧
    dumaArticle74ReportCopyPublicationOnTime 5 = true ∧
    dumaArticle74ReportCopyPublicationOnTime 6 = true ∧
    dumaArticle74ReportCopyPublicationOnTime 7 = false ∧
    dumaArticle74BankInformationPeriodicIntervalAllowed 10 7 = true ∧
    dumaArticle74BankInformationPeriodicIntervalAllowed 10 8 = false ∧
    dumaArticle74BankInformationPeriodicIntervalAllowed 9 3 = true ∧
    dumaArticle74BankInformationPeriodicIntervalAllowed 9 4 = false ∧
    dumaArticle74BankResponseWithinThreeDays 0 false false = false ∧
    dumaArticle74BankResponseWithinThreeDays 1 false false = true ∧
    dumaArticle74BankResponseWithinThreeDays 3 false false = true ∧
    dumaArticle74BankResponseWithinThreeDays 4 false false = true ∧
    dumaArticle74BankResponseWithinThreeDays 5 false false = false ∧
    dumaArticle74BankResponseWithinThreeDays 0 true true = true ∧
    dumaArticle74BankResponseWithinThreeDays 0 true false = false := by
  decide

theorem duma_article74_mandatory_public_disclosure_uses_strict_exceedance :
    dumaArticle74PublicDisclosureTransactionRequired .politicalParty 400000 = false ∧
    dumaArticle74PublicDisclosureTransactionRequired .politicalParty 400001 = true ∧
    dumaArticle74PublicDisclosureTransactionRequired .candidate 100000 = false ∧
    dumaArticle74PublicDisclosureTransactionRequired .candidate 100001 = true ∧
    dumaArticle74PublicDisclosureLegalEntityDonationRequired
      .politicalParty 200000 = false ∧
    dumaArticle74PublicDisclosureLegalEntityDonationRequired
      .politicalParty 200001 = true ∧
    dumaArticle74PublicDisclosureLegalEntityDonationRequired
      .candidate 50000 = false ∧
    dumaArticle74PublicDisclosureLegalEntityDonationRequired
      .candidate 50001 = true ∧
    dumaArticle74PublicDisclosureCitizenDonationCountRequired 20000 = false ∧
    dumaArticle74PublicDisclosureCitizenDonationCountRequired 20001 = true := by
  decide

/-! Article 75 — the remainder of an election fund is returned to donors
proportionally after lawful post-vote costs; any balance not returnable to
donors is transferred to federal budget revenue. Banks transfer an account's
remaining balance after the sixty-day post-voting period. -/

def dumaArticle75UnspentFundsMustBeDistributedToDonors
    (postVotingOrRegistrationTerminationEventOccurred : Bool)
    (unspentBalanceExists : Bool)
    (finalFinancialReportNotYetSubmitted : Bool) : Bool :=
  postVotingOrRegistrationTerminationEventOccurred &&
    unspentBalanceExists && finalFinancialReportNotYetSubmitted

def dumaArticle75NonReturnableRemainderToBudgetRequired
    (unspentBalanceNotReturnableToDonors : Bool) : Bool :=
  unspentBalanceNotReturnableToDonors

/-- Article 75(2): the bank transfer and account closure are required
after expiry of the 60-day period from voting day. Voting day is day 0;
the first day after the complete period is day 61. -/
def dumaArticle75BankMustTransferAndCloseRemainingAccount
    (daysAfterLastVotingDay : Nat)
    (remainingBalanceExists : Bool) : Bool :=
  decide (daysAfterLastVotingDay > dumaArticle75RemainingFundsTransferDeadlineDays) &&
    remainingBalanceExists

/-- Absolute-date Article 75(2) evaluation. Under Article 80.1(2), a
multi-day election's post-voting period begins from the last voting day. -/
def dumaArticle75BankTransferForVotingPeriod
    (period : RFElectionLaw.Duma.Deadlines.DumaVotingPeriod)
    (bankTransferDay : Nat)
    (remainingBalanceExists : Bool) : Option Bool :=
  if !period.valid then none
  else
    some (decide (bankTransferDay >
      period.lastVotingDay + dumaArticle75RemainingFundsTransferDeadlineDays) &&
      remainingBalanceExists)

theorem duma_article75_unspent_funds_and_bank_transfer :
    dumaArticle75UnspentFundsMustBeDistributedToDonors true true true = true ∧
    dumaArticle75UnspentFundsMustBeDistributedToDonors false true true = false ∧
    dumaArticle75UnspentFundsMustBeDistributedToDonors true false true = false ∧
    dumaArticle75UnspentFundsMustBeDistributedToDonors true true false = false ∧
    dumaArticle75NonReturnableRemainderToBudgetRequired true = true ∧
    dumaArticle75BankMustTransferAndCloseRemainingAccount 59 true = false ∧
    dumaArticle75BankMustTransferAndCloseRemainingAccount 60 true = false ∧
    dumaArticle75BankMustTransferAndCloseRemainingAccount 61 true = true ∧
    dumaArticle75BankMustTransferAndCloseRemainingAccount 62 true = true ∧
    dumaArticle75BankMustTransferAndCloseRemainingAccount 61 false = false ∧
    dumaArticle75BankTransferForVotingPeriod
      { firstVotingDay := 100, lastVotingDay := 102 } 162 true = some false ∧
    dumaArticle75BankTransferForVotingPeriod
      { firstVotingDay := 100, lastVotingDay := 102 } 163 true = some true ∧
    dumaArticle75BankTransferForVotingPeriod
      { firstVotingDay := 100, lastVotingDay := 102 } 163 false = some false ∧
    dumaArticle75BankTransferForVotingPeriod
      { firstVotingDay := 100, lastVotingDay := 103 } 164 true = none := by
  decide

/-! Article 76 — financial accountability of commissions. The precinct,
territorial, single-member district, subject-level and CEC reports use
different event anchors and deadlines. The CEC has three months to report
to both chambers and one month to publish that report. -/

inductive DumaArticle76CommissionLevel where
  | precinct
  | territorial
  | district
  | subject
  deriving BEq, DecidableEq, Repr

def dumaArticle76CommissionReportDeadlineDays
    (level : DumaArticle76CommissionLevel) : Nat :=
  match level with
  | .precinct => dumaArticle76PrecinctCommissionReportDeadlineDays
  | .territorial => dumaArticle76TerritorialCommissionReportDeadlineDays
  | .district => dumaArticle76DistrictCommissionReportDeadlineDays
  | .subject => dumaArticle76RegionalCommissionReportDeadlineDays

def dumaArticle76CommissionReportOnTime
    (level : DumaArticle76CommissionLevel)
    (daysAfterRelevantEvent : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent
    daysAfterRelevantEvent (dumaArticle76CommissionReportDeadlineDays level)

def dumaArticle76CECReportToParliamentOnTime
    (monthsAfterOfficialPublicationOfGeneralResults : Nat) : Bool :=
  decide (monthsAfterOfficialPublicationOfGeneralResults ≤ 3)

def dumaArticle76CECReportPublicationOnTime
    (monthsAfterSubmissionToParliament : Nat) : Bool :=
  decide (monthsAfterSubmissionToParliament ≤ 1)

theorem duma_article76_commission_reports_have_distinct_deadlines :
    dumaArticle76CommissionReportDeadlineDays .precinct = 10 ∧
    dumaArticle76CommissionReportDeadlineDays .territorial = 20 ∧
    dumaArticle76CommissionReportDeadlineDays .district = 35 ∧
    dumaArticle76CommissionReportDeadlineDays .subject = 50 ∧
    dumaArticle76CommissionReportOnTime .precinct 0 = false ∧
    dumaArticle76CommissionReportOnTime .precinct 1 = true ∧
    dumaArticle76CommissionReportOnTime .precinct 10 = true ∧
    dumaArticle76CommissionReportOnTime .precinct 11 = true ∧
    dumaArticle76CommissionReportOnTime .precinct 12 = false ∧
    dumaArticle76CommissionReportOnTime .territorial 20 = true ∧
    dumaArticle76CommissionReportOnTime .territorial 21 = true ∧
    dumaArticle76CommissionReportOnTime .territorial 22 = false ∧
    dumaArticle76CommissionReportOnTime .district 35 = true ∧
    dumaArticle76CommissionReportOnTime .district 36 = true ∧
    dumaArticle76CommissionReportOnTime .district 37 = false ∧
    dumaArticle76CommissionReportOnTime .subject 50 = true ∧
    dumaArticle76CommissionReportOnTime .subject 51 = true ∧
    dumaArticle76CommissionReportOnTime .subject 52 = false := by
  decide

theorem duma_article76_cec_parliament_report_and_publication_deadlines :
    dumaArticle76CECReportToParliamentOnTime 3 = true ∧
    dumaArticle76CECReportToParliamentOnTime 4 = false ∧
    dumaArticle76CECReportPublicationOnTime 1 = true ∧
    dumaArticle76CECReportPublicationOnTime 2 = false := by
  decide

end RFElectionLaw.DumaFinanceReportingSemantics
