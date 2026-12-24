import RFElectionLaw.Article58
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 58 of Federal Law 67-FZ.

The model covers fund creation, financial representatives, allowed source
categories, the donor prohibitions (including each class of prohibited
non-profit funding), donor identification, repayment of improper donations,
statutory ceilings, special-account routes and remote-account transitions,
public disclosure thresholds and bank duties.

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/9a2ed64f6cfc4a560564cfc3863011661febacb9/

The consolidated repository text remains a user-supplied HTTP copy without
TLS authentication. Donor status, ownership percentages, prior-year funding,
fund transactions, appointment dates and bank records are external facts.
Unknown facts remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article58Semantics

open RFElectionLaw.Article19Semantics

def article58SemanticProvisionIds : List String :=
  [
    "article-58/paragraph-1",
    "article-58/paragraph-2",
    "article-58/paragraph-3",
    "article-58/paragraph-4",
    "article-58/paragraph-5",
    "article-58/paragraph-5.a",
    "article-58/paragraph-5.b",
    "article-58/paragraph-5.v",
    "article-58/paragraph-5.g",
    "article-58/paragraph-5.d",
    "article-58/paragraph-6",
    "article-58/paragraph-6.a",
    "article-58/paragraph-6.b",
    "article-58/paragraph-6.v",
    "article-58/paragraph-6.g",
    "article-58/paragraph-6.d",
    "article-58/paragraph-6.e",
    "article-58/paragraph-6.zh",
    "article-58/paragraph-6.z",
    "article-58/paragraph-6.i",
    "article-58/paragraph-6.k",
    "article-58/paragraph-6.l",
    "article-58/paragraph-6.m",
    "article-58/paragraph-6.n",
    "article-58/paragraph-6.o",
    "article-58/paragraph-6.p",
    "article-58/paragraph-6.p.1",
    "article-58/paragraph-6.p.2",
    "article-58/paragraph-6.p.3",
    "article-58/paragraph-6.p.4",
    "article-58/paragraph-6.p.5",
    "article-58/paragraph-6.p.6",
    "article-58/paragraph-6.1",
    "article-58/paragraph-7",
    "article-58/paragraph-7.repealed",
    "article-58/paragraph-8",
    "article-58/paragraph-9",
    "article-58/paragraph-10",
    "article-58/paragraph-11",
    "article-58/paragraph-12",
    "article-58/paragraph-13",
    "article-58/paragraph-13.a",
    "article-58/paragraph-13.b",
    "article-58/paragraph-13.v",
    "article-58/paragraph-13.g",
    "article-58/paragraph-13.d",
    "article-58/paragraph-14",
    "article-58/paragraph-15"
  ]

theorem article58_semantic_inventory_matches_structural_coverage :
    article58SemanticProvisionIds = RFElectionLaw.article58Coverage.expectedProvisionIds := by
  decide

theorem article58_structural_coverage_is_valid :
    RFElectionLaw.article58Coverage.valid = true := by
  decide

def article58Version99Applies (appointmentAfter15May2024 : Bool) : Bool :=
  appointmentAfter15May2024

def article58Version115Applies (appointmentAfter1January2026 : Bool) : Bool :=
  appointmentAfter1January2026

def article58RemoteAccountTransitionApplies (appointmentAfter1January2028 : Bool) : Bool :=
  appointmentAfter1January2028

def article58Version130Applies (appointmentAfter2May2026 : Bool) : Bool :=
  appointmentAfter2May2026

/-! Paragraph 1: candidate fund creation is the default. The statutory
small-municipal exception is available only where the district has no more
than 5,000 electors and the candidate does not finance the campaign. A
candidate running only in a party list cannot create a personal fund. -/

def article58SmallMunicipalCandidateException
    (localGovernmentElection : Option Bool)
    (electorsAtMost5000 : Option Bool)
    (candidateFinancesCampaign : Option Bool) : Option Bool :=
  andFact localGovernmentElection
    (andFact electorsAtMost5000 (negateFact candidateFinancesCampaign))

structure Article58CandidateFundCase where
  candidateOnlyOnPartyList : Option Bool
  localGovernmentElection : Option Bool
  electorsAtMost5000 : Option Bool
  candidateFinancesCampaign : Option Bool
  fundCreatedAfterWrittenNominationNoticeAndBeforeRegistrationDocuments : Option Bool
  commissionNotifiedOfSmallElectionNoFundingException : Option Bool
  deriving Repr

def article58CandidateFundAssessment
    (facts : Article58CandidateFundCase) : Assessment :=
  match facts.candidateOnlyOnPartyList with
  | some true => .notApplicable
  | some false =>
      match article58SmallMunicipalCandidateException
          facts.localGovernmentElection facts.electorsAtMost5000
          facts.candidateFinancesCampaign with
      | some true => assessmentOf facts.commissionNotifiedOfSmallElectionNoFundingException
      | some false =>
          assessmentOf facts.fundCreatedAfterWrittenNominationNoticeAndBeforeRegistrationDocuments
      | none => .unresolved
  | none => .unresolved

structure Article58AssociationFundCase where
  nominatedCandidateList : Option Bool
  nominatedOnlyDistrictOrMultimemberCandidates : Option Bool
  financialRepresentativeRegistered : Option Bool
  fundCreatedAfterRepresentativeRegistration : Option Bool
  deriving Repr

def article58AssociationFundAssessment
    (facts : Article58AssociationFundCase) : Assessment :=
  match facts.nominatedCandidateList, facts.nominatedOnlyDistrictOrMultimemberCandidates with
  | some true, _ =>
      allRequired
        [ facts.financialRepresentativeRegistered
        , facts.fundCreatedAfterRepresentativeRegistration
        ]
  | some false, some true => .notApplicable
  | some false, some false => .notApplicable
  | _, _ => .unresolved

theorem article58_candidate_and_association_fund_triggers_are_distinct :
    article58CandidateFundAssessment
      { candidateOnlyOnPartyList := some false
        localGovernmentElection := some true
        electorsAtMost5000 := some true
        candidateFinancesCampaign := some false
        fundCreatedAfterWrittenNominationNoticeAndBeforeRegistrationDocuments := none
        commissionNotifiedOfSmallElectionNoFundingException := some true } = .satisfied ∧
    article58CandidateFundAssessment
      { candidateOnlyOnPartyList := some false
        localGovernmentElection := some true
        electorsAtMost5000 := some true
        candidateFinancesCampaign := some true
        fundCreatedAfterWrittenNominationNoticeAndBeforeRegistrationDocuments := some true
        commissionNotifiedOfSmallElectionNoFundingException := none } = .satisfied ∧
    article58CandidateFundAssessment
      { candidateOnlyOnPartyList := some true
        localGovernmentElection := none
        electorsAtMost5000 := none
        candidateFinancesCampaign := none
        fundCreatedAfterWrittenNominationNoticeAndBeforeRegistrationDocuments := none
        commissionNotifiedOfSmallElectionNoFundingException := none } = .notApplicable ∧
    article58AssociationFundAssessment
      { nominatedCandidateList := some true
        nominatedOnlyDistrictOrMultimemberCandidates := some false
        financialRepresentativeRegistered := some true
        fundCreatedAfterRepresentativeRegistration := some true } = .satisfied := by
  decide

/-! Paragraph 2: the initiative group funds referendum initiative,
signature gathering and the intended referendum result. A regional law may
remove the fund duty for a local referendum with at most 5,000 participants
when the group does not finance the process. -/

def article58SmallLocalReferendumException
    (localReferendum : Option Bool)
    (participantsAtMost5000 : Option Bool)
    (regionalLawProvidesNoFundException : Option Bool)
    (initiativeGroupFinancesPreparation : Option Bool) : Option Bool :=
  andFact localReferendum
    (andFact participantsAtMost5000
      (andFact regionalLawProvidesNoFundException
        (negateFact initiativeGroupFinancesPreparation)))

def article58InitiativeGroupFundAssessment
    (localReferendum : Option Bool)
    (participantsAtMost5000 : Option Bool)
    (regionalLawProvidesNoFundException : Option Bool)
    (initiativeGroupFinancesPreparation : Option Bool)
    (fundCreated : Option Bool) : Assessment :=
  match article58SmallLocalReferendumException localReferendum
      participantsAtMost5000 regionalLawProvidesNoFundException
      initiativeGroupFinancesPreparation with
  | some true => .notApplicable
  | some false => assessmentOf fundCreated
  | none => .unresolved

def article58OtherReferendumGroupsProvidedByRegionalLaw
    (regionalLawProvidesFundsForOtherGroups : Option Bool)
    (suchGroupParticipates : Option Bool)
    (itsFundCreated : Option Bool) : Assessment :=
  match regionalLawProvidesFundsForOtherGroups, suchGroupParticipates with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true => assessmentOf itsFundCreated
  | _, _ => .unresolved

/-! Paragraph 3: financial representatives are optional for candidates
unless a law requires them, but required for electoral associations and
referendum initiative groups. Their registration is performed by the
commission under the applicable law. -/

structure Article58FinancialRepresentativeCase where
  isCandidate : Option Bool
  candidateAppointmentRequiredByLaw : Option Bool
  isAssociationOrInitiativeGroup : Option Bool
  representativeAppointed : Option Bool
  commissionRegisteredRepresentative : Option Bool
  deriving Repr

def article58FinancialRepresentativeAssessment
    (facts : Article58FinancialRepresentativeCase) : Assessment :=
  match facts.isAssociationOrInitiativeGroup, facts.isCandidate with
  | some true, _ =>
      allRequired
        [ facts.representativeAppointed
        , facts.commissionRegisteredRepresentative
        ]
  | some false, some true =>
      match facts.candidateAppointmentRequiredByLaw with
      | some false => .notApplicable
      | some true =>
          allRequired
            [ facts.representativeAppointed
            , facts.commissionRegisteredRepresentative
            ]
      | none => .unresolved
  | some false, some false => .notApplicable
  | _, _ => .unresolved

/-! Paragraph 4: a candidate running only as part of a list nominated by
an electoral association is barred from creating a personal election fund. -/

def article58PersonalFundProhibitionAssessment
    (candidateRunsOnlyOnAssociationList : Option Bool)
    (personalFundCreated : Option Bool) : Assessment :=
  match candidateRunsOnlyOnAssociationList, personalFundCreated with
  | some false, _ => .notApplicable
  | some true, some true => .violated
  | some true, some false => .satisfied
  | _, _ => .unresolved

/-! Paragraph 5: election funds of candidates and associations may be
funded only from the four active statutory source classes. Subparagraph
5(d) remains repealed in the inventory and is not an allowed source. -/

inductive Article58ElectionFundSource where
  | candidateOrAssociationOwnFunds
  | nominatingAssociationAllocationToCandidate
  | voluntaryCitizenDonation
  | voluntaryLegalEntityDonation
  | other
  deriving BEq, DecidableEq, Repr

def article58ElectionFundSourcePermitted
    (source : Article58ElectionFundSource) : Bool :=
  match source with
  | .candidateOrAssociationOwnFunds => true
  | .nominatingAssociationAllocationToCandidate => true
  | .voluntaryCitizenDonation => true
  | .voluntaryLegalEntityDonation => true
  | .other => false

def article58AllElectionFundSourcesPermitted :
    List Article58ElectionFundSource → Bool
  | [] => true
  | source :: rest =>
      article58ElectionFundSourcePermitted source &&
      article58AllElectionFundSourcesPermitted rest

theorem article58_active_election_fund_source_classes_are_closed :
    article58ElectionFundSourcePermitted .candidateOrAssociationOwnFunds = true ∧
    article58ElectionFundSourcePermitted .nominatingAssociationAllocationToCandidate = true ∧
    article58ElectionFundSourcePermitted .voluntaryCitizenDonation = true ∧
    article58ElectionFundSourcePermitted .voluntaryLegalEntityDonation = true ∧
    article58ElectionFundSourcePermitted .other = false ∧
    article58AllElectionFundSourcesPermitted
      [.candidateOrAssociationOwnFunds, .voluntaryCitizenDonation] = true ∧
    article58AllElectionFundSourcesPermitted
      [.candidateOrAssociationOwnFunds, .other] = false := by
  decide

/-! Paragraph 6 and subparagraphs (a)–(p): donors are checked individually.
The foreign-citizen exception in Article 4(10) is explicit. The NPO rule in
subparagraph (p), read with paragraph 6.1, turns on a prior-year receipt
from any one of the six enumerated source classes and whether the NPO
returned those funds or remitted them to the Russian budget before donation.
-/

structure Article58DonationEligibilityFacts where
  foreignStateOrForeignOrganization : Option Bool
  foreignCitizen : Option Bool
  foreignCitizenArticle4ExceptionApplies : Option Bool
  statelessPerson : Option Bool
  under18OnRelevantDate : Option Bool
  russianEntityForeignParticipationOver30Percent : Option Bool
  internationalOrganizationOrMovement : Option Bool
  publicAuthority : Option Bool
  publicInstitutionOrUnitaryEnterprise : Option Bool
  publicParticipationOver30Percent : Option Bool
  prohibitedPublicOrCorporateFoundedOrControlledEntity : Option Bool
  militaryOrLawEnforcementOrganization : Option Bool
  charityOrReligiousOrganization : Option Bool
  anonymousDonor : Option Bool
  legalEntityRegisteredLessThanOneYear : Option Bool
  foreignAgentIndividualOrLegalEntity : Option Bool
  russianEntityFoundedByForeignAgent : Option Bool
  personInExtremistOrTerroristRegister : Option Bool
  donorIsNonProfitOrganization : Option Bool
  ngoReceivedFromForeignOrListedDonorsWithinPriorYear : Option Bool
  ngoReceivedFromForeignOwnedRussianEntityWithinPriorYear : Option Bool
  ngoReceivedFromPublicOwnedEntityWithinPriorYear : Option Bool
  ngoReceivedFromPubliclyFoundedEntityWithinPriorYear : Option Bool
  ngoReceivedFromEntityFoundedByListedCompaniesWithinPriorYear : Option Bool
  ngoReceivedFromEntityWithProhibitedOwnershipShareWithinPriorYear : Option Bool
  ngoReturnedFundsOrRemittedToRussianBudgetBeforeDonation : Option Bool
  deriving Repr

def article58ForeignCitizenAllowed
    (foreignCitizen article4ExceptionApplies : Option Bool) : Option Bool :=
  match foreignCitizen, article4ExceptionApplies with
  | some false, _ => some true
  | some true, some true => some true
  | some true, some false => some false
  | _, _ => none

def article58NpoPriorYearRestrictedSourceExists
    (foreignOrListed : Option Bool)
    (foreignOwnedRussianEntity : Option Bool)
    (publicOwnedEntity : Option Bool)
    (publiclyFoundedEntity : Option Bool)
    (entityFoundedByListedCompanies : Option Bool)
    (entityWithProhibitedOwnershipShare : Option Bool) : Option Bool :=
  orFact foreignOrListed
    (orFact foreignOwnedRussianEntity
      (orFact publicOwnedEntity
        (orFact publiclyFoundedEntity
          (orFact entityFoundedByListedCompanies
            entityWithProhibitedOwnershipShare))))

def article58NpoDonationAllowed
    (isNonProfit : Option Bool)
    (receivedRestrictedSourceWithinYear : Option Bool)
    (returnedFundsOrRemittedToBudgetBeforeDonation : Option Bool) : Option Bool :=
  match isNonProfit with
  | some false => some true
  | some true =>
      match receivedRestrictedSourceWithinYear with
      | some false => some true
      | some true => returnedFundsOrRemittedToBudgetBeforeDonation
      | none => none
  | none => none

def article58DonationEligibilityAssessment
    (facts : Article58DonationEligibilityFacts) : Assessment :=
  allRequired
    [ negateFact facts.foreignStateOrForeignOrganization
    , article58ForeignCitizenAllowed facts.foreignCitizen
        facts.foreignCitizenArticle4ExceptionApplies
    , negateFact facts.statelessPerson
    , negateFact facts.under18OnRelevantDate
    , negateFact facts.russianEntityForeignParticipationOver30Percent
    , negateFact facts.internationalOrganizationOrMovement
    , negateFact facts.publicAuthority
    , negateFact facts.publicInstitutionOrUnitaryEnterprise
    , negateFact facts.publicParticipationOver30Percent
    , negateFact facts.prohibitedPublicOrCorporateFoundedOrControlledEntity
    , negateFact facts.militaryOrLawEnforcementOrganization
    , negateFact facts.charityOrReligiousOrganization
    , negateFact facts.anonymousDonor
    , negateFact facts.legalEntityRegisteredLessThanOneYear
    , negateFact facts.foreignAgentIndividualOrLegalEntity
    , negateFact facts.russianEntityFoundedByForeignAgent
    , negateFact facts.personInExtremistOrTerroristRegister
    , article58NpoDonationAllowed facts.donorIsNonProfitOrganization
        (article58NpoPriorYearRestrictedSourceExists
          facts.ngoReceivedFromForeignOrListedDonorsWithinPriorYear
          facts.ngoReceivedFromForeignOwnedRussianEntityWithinPriorYear
          facts.ngoReceivedFromPublicOwnedEntityWithinPriorYear
          facts.ngoReceivedFromPubliclyFoundedEntityWithinPriorYear
          facts.ngoReceivedFromEntityFoundedByListedCompaniesWithinPriorYear
          facts.ngoReceivedFromEntityWithProhibitedOwnershipShareWithinPriorYear)
        facts.ngoReturnedFundsOrRemittedToRussianBudgetBeforeDonation
    ]

theorem article58_donor_prohibitions_and_npo_return_condition_are_separate :
    article58ForeignCitizenAllowed (some true) (some true) = some true ∧
    article58ForeignCitizenAllowed (some true) (some false) = some false ∧
    article58NpoPriorYearRestrictedSourceExists (some false) (some true)
      (some false) (some false) (some false) (some false) = some true ∧
    article58NpoDonationAllowed (some true) (some true) (some false) = some false ∧
    article58NpoDonationAllowed (some true) (some true) (some true) = some true ∧
    article58NpoDonationAllowed (some true) (some false) none = some true := by
  decide

/-! Paragraph 7: an individual donation by a Russian citizen must be made
personally, from that citizen's own funds, through a post-office branch or
credit institution, with an identity document and all statutory details. -/

structure Article58CitizenDonationCase where
  donorIsRussianCitizen : Option Bool
  donationIsVoluntary : Option Bool
  donorActsPersonally : Option Bool
  moneyBelongsToDonor : Option Bool
  paidThroughPostOfficeOrCreditInstitution : Option Bool
  passportOrReplacementDocumentPresented : Option Bool
  fullIdentityAndCitizenshipDetailsRecorded : Option Bool
  deriving Repr

def article58CitizenDonationAssessment
    (facts : Article58CitizenDonationCase) : Assessment :=
  match facts.donorIsRussianCitizen with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.donationIsVoluntary
        , facts.donorActsPersonally
        , facts.moneyBelongsToDonor
        , facts.paidThroughPostOfficeOrCreditInstitution
        , facts.passportOrReplacementDocumentPresented
        , facts.fullIdentityAndCitizenshipDetailsRecorded
        ]
  | none => .unresolved

/-! Paragraph 8: a legal-entity payment order must contain the entity's
tax ID, name, registration date, bank details and confirmation that no
paragraph 6 donation prohibition applies. -/

structure Article58LegalEntityDonationCase where
  donorIsLegalEntity : Option Bool
  taxIdRecorded : Option Bool
  nameRecorded : Option Bool
  registrationDateRecorded : Option Bool
  bankDetailsRecorded : Option Bool
  paragraph6RestrictionsAbsent : Option Bool
  deriving Repr

def article58LegalEntityDonationAssessment
    (facts : Article58LegalEntityDonationCase) : Assessment :=
  match facts.donorIsLegalEntity with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.taxIdRecorded
        , facts.nameRecorded
        , facts.registrationDateRecorded
        , facts.bankDetailsRecorded
        , facts.paragraph6RestrictionsAbsent
        ]
  | none => .unresolved

/-! Paragraph 9: an ineligible or improperly documented donation is
returned in full; an excess above the statutory maximum is returned to the
extent of the excess; an anonymous donation is transferred to the relevant
budget instead of being returned to the donor. -/

inductive Article58DonationDisposition where
  | retained
  | returnedInFull
  | returnedExcess
  | transferredToBudget
  deriving BEq, DecidableEq, Repr

def article58DonationDispositionAssessment
    (anonymousDonation : Option Bool)
    (donorIneligibleOrDocumentationDefective : Option Bool)
    (amountExceedsMaximum : Option Bool)
    (disposition : Article58DonationDisposition) : Assessment :=
  match anonymousDonation with
  | some true =>
      if disposition == .transferredToBudget then .satisfied else .violated
  | some false =>
      match donorIneligibleOrDocumentationDefective, amountExceedsMaximum with
      | some true, _ =>
          if disposition == .returnedInFull then .satisfied else .violated
      | some false, some true =>
          if disposition == .returnedExcess then .satisfied else .violated
      | some false, some false =>
          if disposition == .retained then .satisfied else .violated
      | _, _ => .unresolved
  | none => .unresolved

theorem article58_improper_anonymous_and_excess_donations_have_distinct_dispositions :
    article58DonationDispositionAssessment (some true) (some true)
      (some true) .transferredToBudget = .satisfied ∧
    article58DonationDispositionAssessment (some false) (some true)
      (some false) .returnedInFull = .satisfied ∧
    article58DonationDispositionAssessment (some false) (some false)
      (some true) .returnedExcess = .satisfied ∧
    article58DonationDispositionAssessment (some false) (some false)
      (some false) .retained = .satisfied ∧
    article58DonationDispositionAssessment none (some false)
      (some false) .retained = .unresolved := by
  decide

/-! Paragraph 10: limits are established by law. For regional, federal
territory and municipal elections, pre-registration spending may not exceed
30 percent of the relevant statutory fund ceiling. A minimum donation may
not exceed three percent of the all-Russia per-capita subsistence minimum;
runoff increases may be up to 20 percent. -/

def article58PreRegistrationSpendingWithinThirtyPercent
    (spentKopecks statutoryFundLimitKopecks : Nat) : Bool :=
  decide (spentKopecks * 100 ≤ statutoryFundLimitKopecks * 30)

def article58MinimumDonationWithinThreePercent
    (minimumDonationKopecks allRussiaSubsistenceMinimumKopecks : Nat) : Bool :=
  decide (minimumDonationKopecks * 100 ≤ allRussiaSubsistenceMinimumKopecks * 3)

def article58RunoffIncreaseWithinTwentyPercent (increasePercent : Nat) : Bool :=
  decide (increasePercent ≤ 20)

def article58RuralNoSpecialAccountSpendingWithinFifteenThousand
    (spendingRubles : Nat) : Bool :=
  decide (spendingRubles ≤ 15000)

theorem article58_financial_thresholds_have_exact_boundaries :
    article58PreRegistrationSpendingWithinThirtyPercent 3000 10000 = true ∧
    article58PreRegistrationSpendingWithinThirtyPercent 3001 10000 = false ∧
    article58MinimumDonationWithinThreePercent 300 10000 = true ∧
    article58MinimumDonationWithinThreePercent 301 10000 = false ∧
    article58RunoffIncreaseWithinTwentyPercent 20 = true ∧
    article58RunoffIncreaseWithinTwentyPercent 21 = false ∧
    article58RuralNoSpecialAccountSpendingWithinFifteenThousand 15000 = true ∧
    article58RuralNoSpecialAccountSpendingWithinFifteenThousand 15001 = false := by
  decide

/-! Paragraph 11: funds use a commission-authorised special account. The
normal route is Sberbank; if it has no branch in the territory, another
local credit institution is used; if none exists, the institution is
selected in agreement with the commission. A rural-settlement exception
allows no special account only under the regional-law, 15,000-ruble and
own-funds conditions. Remote opening has a separate 2028 transition. -/

structure Article58RuralNoAccountCase where
  ruralSettlementMunicipalElection : Option Bool
  regionalLawProvidesException : Option Bool
  spendingAtMost15000Rubles : Option Bool
  fundContainsOnlyCandidateOwnFunds : Option Bool
  deriving Repr

def article58RuralNoAccountExceptionApplies
    (facts : Article58RuralNoAccountCase) : Option Bool :=
  andFact facts.ruralSettlementMunicipalElection
    (andFact facts.regionalLawProvidesException
      (andFact facts.spendingAtMost15000Rubles
        facts.fundContainsOnlyCandidateOwnFunds))

def article58PermittedBankRoute
    (sberbankBranchAvailableOnTerritory : Option Bool)
    (anotherCreditInstitutionAvailableOnTerritory : Option Bool)
    (selectedSberbank : Option Bool)
    (selectedOtherCreditInstitutionOnTerritory : Option Bool)
    (noCreditInstitutionAvailableOnTerritory : Option Bool)
    (otherInstitutionAgreedWithCommission : Option Bool) : Option Bool :=
  match sberbankBranchAvailableOnTerritory with
  | some true => selectedSberbank
  | some false =>
      match anotherCreditInstitutionAvailableOnTerritory with
      | some true => selectedOtherCreditInstitutionOnTerritory
      | some false =>
          andFact noCreditInstitutionAvailableOnTerritory
            otherInstitutionAgreedWithCommission
      | none => none
  | none => none

structure Article58SpecialAccountCase where
  commissionPermissionObtained : Option Bool
  ruralExceptionFacts : Article58RuralNoAccountCase
  sberbankBranchAvailableOnTerritory : Option Bool
  anotherCreditInstitutionAvailableOnTerritory : Option Bool
  selectedSberbank : Option Bool
  selectedOtherCreditInstitutionOnTerritory : Option Bool
  noCreditInstitutionAvailableOnTerritory : Option Bool
  otherInstitutionAgreedWithCommission : Option Bool
  accountOpenedRemotely : Option Bool
  appointmentAfter1January2028 : Option Bool
  deriving Repr

def article58SpecialAccountAssessment
    (facts : Article58SpecialAccountCase) : Assessment :=
  match article58RuralNoAccountExceptionApplies facts.ruralExceptionFacts with
  | some true => .notApplicable
  | some false =>
      allRequired
        [ facts.commissionPermissionObtained
        , article58PermittedBankRoute
            facts.sberbankBranchAvailableOnTerritory
            facts.anotherCreditInstitutionAvailableOnTerritory
            facts.selectedSberbank
            facts.selectedOtherCreditInstitutionOnTerritory
            facts.noCreditInstitutionAvailableOnTerritory
            facts.otherInstitutionAgreedWithCommission
        , match facts.accountOpenedRemotely with
          | some false => some true
          | some true => facts.appointmentAfter1January2028
          | none => none
        ]
  | none => .unresolved

theorem article58_special_account_routes_and_rural_exception_are_conditional :
    article58RuralNoAccountExceptionApplies
      { ruralSettlementMunicipalElection := some true
        regionalLawProvidesException := some true
        spendingAtMost15000Rubles := some true
        fundContainsOnlyCandidateOwnFunds := some true } = some true ∧
    article58PermittedBankRoute (some true) (some true)
      (some true) (some false) (some false) (some false) = some true ∧
    article58PermittedBankRoute (some false) (some true)
      none (some true) (some false) none = some true ∧
    article58PermittedBankRoute (some false) (some false)
      none none (some true) (some true) = some true ∧
    article58RemoteAccountTransitionApplies false = false ∧
    article58RemoteAccountTransitionApplies true = true := by
  decide

/-! Paragraph 12: for federal elections and the federal referendum, CEC
sets account rules with the Central Bank's agreement. For regional and
municipal elections/referenda, the regional commission agrees with the
territorial Central Bank institution. Remote-account rules additionally
require agreement with the competent AML/CFT authority. The corresponding
commission sets accounting and reporting forms. -/

inductive Article58ElectionLevel where
  | federal
  | regionalOrMunicipal
  deriving BEq, DecidableEq, Repr

inductive Article58AccountRuleAuthority where
  | centralElectionCommission
  | regionalElectionCommission
  | other
  deriving BEq, DecidableEq, Repr

def article58AccountRuleAuthorityMatches
    (level : Article58ElectionLevel)
    (authority : Article58AccountRuleAuthority) : Bool :=
  match level, authority with
  | .federal, .centralElectionCommission => true
  | .regionalOrMunicipal, .regionalElectionCommission => true
  | _, _ => false

def article58AccountRuleGovernanceAssessment
    (level : Article58ElectionLevel)
    (authority : Article58AccountRuleAuthority)
    (centralBankAgreementObtained : Option Bool)
    (remoteOpeningRules : Option Bool)
    (amlAuthorityAgreementObtained : Option Bool)
    (commissionSetsTransactionAccountingAndReportForms : Option Bool) : Assessment :=
  allRequired
    [ some (article58AccountRuleAuthorityMatches level authority)
    , centralBankAgreementObtained
    , article58ConditionalRequirement remoteOpeningRules amlAuthorityAgreementObtained
    , commissionSetsTransactionAccountingAndReportForms
    ]
where
  article58ConditionalRequirement (trigger requirement : Option Bool) : Option Bool :=
    match trigger with
    | some false => some true
    | some true => requirement
    | none => none

/-! Paragraph 13: the CEC and regional commissions publish fund inflow
and outflow data. In regional/municipal elections and referenda, statutory
disclosure thresholds are strictly greater than 50,000, 25,000 and 20,000
rubles respectively. -/

def article58ExpenseDisclosureThresholdExceeded (amountRubles : Nat) : Bool :=
  decide (amountRubles > 50000)

def article58LegalEntityDonationDisclosureThresholdExceeded (amountRubles : Nat) : Bool :=
  decide (amountRubles > 25000)

def article58CitizenDonationDisclosureThresholdExceeded (amountRubles : Nat) : Bool :=
  decide (amountRubles > 20000)

def article58DisclosureThresholdsAssessment
    (expenseAmountRubles legalEntityDonationRubles citizenDonationRubles : Nat)
    (expensePublished legalEntityPublished citizenCountPublished : Option Bool) : Assessment :=
  allRequired
    [ if article58ExpenseDisclosureThresholdExceeded expenseAmountRubles
      then expensePublished else some true
    , if article58LegalEntityDonationDisclosureThresholdExceeded legalEntityDonationRubles
      then legalEntityPublished else some true
    , if article58CitizenDonationDisclosureThresholdExceeded citizenDonationRubles
      then citizenCountPublished else some true
    ]

theorem article58_disclosure_thresholds_are_strict :
    article58ExpenseDisclosureThresholdExceeded 50000 = false ∧
    article58ExpenseDisclosureThresholdExceeded 50001 = true ∧
    article58LegalEntityDonationDisclosureThresholdExceeded 25000 = false ∧
    article58LegalEntityDonationDisclosureThresholdExceeded 25001 = true ∧
    article58CitizenDonationDisclosureThresholdExceeded 20000 = false ∧
    article58CitizenDonationDisclosureThresholdExceeded 20001 = true := by
  decide

/-! Paragraph 14: the disclosure volume is set by CEC for federal
elections and by the regional election commission for regional/municipal
elections and referenda. -/

def article58DisclosureAuthorityMatches
    (level : Article58ElectionLevel)
    (authority : Article58AccountRuleAuthority) : Bool :=
  article58AccountRuleAuthorityMatches level authority

/-! Paragraph 15: the bank opens the account immediately after receiving
the documents prescribed by law; it charges no opening/transaction fee,
pays no interest and credits funds in Russian currency. -/

def article58BankOpeningAndServiceAssessment
    (requiredDocumentsPresented : Option Bool)
    (accountOpenedImmediately : Option Bool)
    (openingOrTransactionFeeCharged : Option Bool)
    (interestPaid : Option Bool)
    (creditedInRussianRubles : Option Bool) : Assessment :=
  allRequired
    [ requiredDocumentsPresented
    , accountOpenedImmediately
    , negateFact openingOrTransactionFeeCharged
    , negateFact interestPaid
    , creditedInRussianRubles
    ]

theorem article58_bank_account_duty_contains_all_service_conditions :
    article58BankOpeningAndServiceAssessment
      (some true) (some true) (some false) (some false) (some true) = .satisfied ∧
    article58BankOpeningAndServiceAssessment
      (some true) (some true) (some true) (some false) (some true) = .violated ∧
    article58BankOpeningAndServiceAssessment
      (some true) none (some false) (some false) (some true) = .unresolved := by
  decide

end RFElectionLaw.Article58Semantics
