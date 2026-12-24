import RFElectionLaw.Article33
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 33 of Federal Law No. 67-FZ.

Current-text reference: КонсультантПлюс (ConsultantPlus), edition dated 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/54811b1c5c9b41d76ddca1a4f9f3f60b61d2b45c/

Article 33 in the wording of Federal Law No. 99-FZ applies to elections and
referenda appointed after 15 May 2024. The repository base export remains a
user-supplied HTTP copy without TLS authentication. This module does not
authenticate that export or advance data/coverage.json.

Candidate disclosures, external-register checks, court decisions and agency
responses are evidence inputs. The module does not authenticate these facts.
-/

namespace RFElectionLaw.Article33Semantics

open RFElectionLaw.Article19Semantics

def article33SemanticProvisionIds : List String :=
  [ "article-33/paragraph-1"
  , "article-33/paragraph-2"
  , "article-33/paragraph-2.1"
  , "article-33/paragraph-2.2"
  , "article-33/paragraph-2.2.a"
  , "article-33/paragraph-2.2.b"
  , "article-33/paragraph-2.2.v"
  , "article-33/paragraph-3"
  , "article-33/paragraph-3.1"
  , "article-33/paragraph-3.1.a"
  , "article-33/paragraph-3.1.b"
  , "article-33/paragraph-3.2"
  , "article-33/paragraph-3.3"
  , "article-33/paragraph-3.4"
  , "article-33/paragraph-4"
  , "article-33/paragraph-5"
  , "article-33/paragraph-5.1"
  , "article-33/paragraph-6"
  , "article-33/paragraph-6.1"
  , "article-33/paragraph-6.2"
  , "article-33/paragraph-6.3"
  , "article-33/paragraph-6.4"
  , "article-33/paragraph-6.5"
  , "article-33/paragraph-6.6"
  , "article-33/paragraph-6.7"
  , "article-33/paragraph-6.8"
  , "article-33/paragraph-7"
  , "article-33/paragraph-8"
  , "article-33/paragraph-9"
  ]

theorem article33_semantic_inventory_matches_structural_coverage :
    article33SemanticProvisionIds = RFElectionLaw.article33Coverage.expectedProvisionIds := by
  decide

theorem article33_structural_coverage_is_valid :
    RFElectionLaw.article33Coverage.valid = true := by
  decide

/-! The 99-FZ wording is applicable only to elections/referenda appointed
strictly after 15 May 2024. -/

structure Article33CivilDate where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def article33DateAfter (date cutoff : Article33CivilDate) : Bool :=
  if date.year = cutoff.year then
    if date.month = cutoff.month then
      decide (date.day > cutoff.day)
    else
      decide (date.month > cutoff.month)
  else
    decide (date.year > cutoff.year)

def article33FZ99AppliesToAppointment (appointmentDate : Article33CivilDate) : Bool :=
  article33DateAfter appointmentDate { year := 2024, month := 5, day := 15 }

theorem article33_99fz_transition_date_is_strict :
    article33FZ99AppliesToAppointment { year := 2024, month := 5, day := 15 } = false ∧
    article33FZ99AppliesToAppointment { year := 2024, month := 5, day := 16 } = true := by
  decide

/-! Paragraph 1: the initiator must notify the competent election
commission of a candidate/list nomination in the procedure fixed by law. -/

def article33NominationNoticeAssessment
    (commissionNotifiedInStatutoryManner : Option Bool) : Assessment :=
  assessmentOf commissionNotifiedInStatutoryManner

theorem article33_nomination_notice_is_a_separate_procedural_duty :
    article33NominationNoticeAssessment (some true) = .satisfied ∧
    article33NominationNoticeAssessment (some false) = .violated := by
  decide

/-! Paragraph 2: the commission is notified, and the person is treated as
nominated (except the Article 35(14.3) route), only after receipt of a written
consent statement and the undertaking to cease incompatible activity if
elected. Required fields and conditional disclosure fields are checked
separately. -/

structure Article33CandidateStatementCase where
  correctCommissionReceivedStatement : Option Bool
  writtenStatement : Option Bool
  consentToStandInRelevantConstituency : Option Bool
  undertakingToCeaseIncompatibleActivityIfElected : Option Bool
  Article35Paragraph14_3ProcedureApplies : Bool
  surnameGivenNamePatronymicPresent : Option Bool
  dateAndPlaceOfBirthPresent : Option Bool
  residenceAddressPresent : Option Bool
  passportOrSubstituteSeriesNumberIssueDatePresent : Option Bool
  passportIssuingAuthorityPresent : Option Bool
  taxpayerNumberPresentWhenAvailable : Option Bool
  snilsPresent : Option Bool
  citizenshipPresent : Option Bool
  educationDetailsPresentWhenProfessionalEducationExists : Option Bool
  mainWorkOrServiceOrOccupationPresent : Option Bool
  isDeputyOnNonPermanentBasis : Bool
  nonPermanentDeputyStatusAndBodyPresent : Option Bool
  politicalPartyMembershipDisclosed : Bool
  politicalPartyAffiliationDocumentSignedByAuthorizedPerson : Option Bool
  numberOfOtherPublicAssociationsDisclosed : Nat
  otherAssociationRegisteredAtLeastOneYearBeforeVoting : Option Bool
  otherAssociationAffiliationDocumentSignedByAuthorizedPerson : Option Bool
  deriving Repr

def article33AffiliationDisclosureAssessment (politicalPartyMembershipDisclosed : Bool)
    (partyDocumentSigned : Option Bool) (otherPublicAssociationsDisclosed : Nat)
    (otherAssociationRegisteredAtLeastOneYear : Option Bool)
    (otherAssociationDocumentSigned : Option Bool) : Assessment :=
  if politicalPartyMembershipDisclosed then
    allRequired
      [ partyDocumentSigned
      , some (otherPublicAssociationsDisclosed = 0)
      ]
  else if otherPublicAssociationsDisclosed = 0 then
    .satisfied
  else if otherPublicAssociationsDisclosed = 1 then
    allRequired [otherAssociationRegisteredAtLeastOneYear, otherAssociationDocumentSigned]
  else
    .violated

def article33CandidateStatementAssessment
    (facts : Article33CandidateStatementCase) : Assessment :=
  allRequired
    [ facts.correctCommissionReceivedStatement
    , facts.writtenStatement
    , facts.consentToStandInRelevantConstituency
    , facts.undertakingToCeaseIncompatibleActivityIfElected
    , facts.surnameGivenNamePatronymicPresent
    , facts.dateAndPlaceOfBirthPresent
    , facts.residenceAddressPresent
    , facts.passportOrSubstituteSeriesNumberIssueDatePresent
    , facts.passportIssuingAuthorityPresent
    , facts.taxpayerNumberPresentWhenAvailable
    , facts.snilsPresent
    , facts.citizenshipPresent
    , facts.educationDetailsPresentWhenProfessionalEducationExists
    , facts.mainWorkOrServiceOrOccupationPresent
    , if facts.isDeputyOnNonPermanentBasis then
        facts.nonPermanentDeputyStatusAndBodyPresent
      else
        some true
    , assessmentAsRequiredFact
        (article33AffiliationDisclosureAssessment
          facts.politicalPartyMembershipDisclosed
          facts.politicalPartyAffiliationDocumentSignedByAuthorizedPerson
          facts.numberOfOtherPublicAssociationsDisclosed
          facts.otherAssociationRegisteredAtLeastOneYearBeforeVoting
          facts.otherAssociationAffiliationDocumentSignedByAuthorizedPerson)
    ]

def article33NominationStatusAssessment
    (facts : Article33CandidateStatementCase) : Assessment :=
  if facts.Article35Paragraph14_3ProcedureApplies then
    .notApplicable
  else
    allRequired
      [ facts.correctCommissionReceivedStatement
      , facts.writtenStatement
      , facts.consentToStandInRelevantConstituency
      , facts.undertakingToCeaseIncompatibleActivityIfElected
      ]

theorem article33_statement_allows_party_or_one_other_association_but_not_both :
    article33AffiliationDisclosureAssessment true (some true) 0 none none = .satisfied ∧
    article33AffiliationDisclosureAssessment false none 1 (some true) (some true) = .satisfied ∧
    article33AffiliationDisclosureAssessment true (some true) 1 (some true) (some true) = .violated ∧
    article33AffiliationDisclosureAssessment false none 2 (some true) (some true) = .violated := by
  decide

theorem article33_candidate_acquires_nominated_status_after_written_consent :
    article33NominationStatusAssessment
      { correctCommissionReceivedStatement := some true
        writtenStatement := some true
        consentToStandInRelevantConstituency := some true
        undertakingToCeaseIncompatibleActivityIfElected := some true
        Article35Paragraph14_3ProcedureApplies := false
        surnameGivenNamePatronymicPresent := some true
        dateAndPlaceOfBirthPresent := some true
        residenceAddressPresent := some true
        passportOrSubstituteSeriesNumberIssueDatePresent := some true
        passportIssuingAuthorityPresent := some true
        taxpayerNumberPresentWhenAvailable := some true
        snilsPresent := some true
        citizenshipPresent := some true
        educationDetailsPresentWhenProfessionalEducationExists := some true
        mainWorkOrServiceOrOccupationPresent := some true
        isDeputyOnNonPermanentBasis := false
        nonPermanentDeputyStatusAndBodyPresent := none
        politicalPartyMembershipDisclosed := false
        numberOfOtherPublicAssociationsDisclosed := 0
        otherAssociationRegisteredAtLeastOneYearBeforeVoting := none
        politicalPartyAffiliationDocumentSignedByAuthorizedPerson := none
        otherAssociationAffiliationDocumentSignedByAuthorizedPerson := none } = .satisfied := by
  rfl

theorem article33_candidate_does_not_acquire_status_without_written_statement :
    article33NominationStatusAssessment
      { correctCommissionReceivedStatement := some true
        writtenStatement := some false
        consentToStandInRelevantConstituency := some true
        undertakingToCeaseIncompatibleActivityIfElected := some true
        Article35Paragraph14_3ProcedureApplies := false
        surnameGivenNamePatronymicPresent := some true
        dateAndPlaceOfBirthPresent := some true
        residenceAddressPresent := some true
        passportOrSubstituteSeriesNumberIssueDatePresent := some true
        passportIssuingAuthorityPresent := some true
        taxpayerNumberPresentWhenAvailable := some true
        snilsPresent := some true
        citizenshipPresent := some true
        educationDetailsPresentWhenProfessionalEducationExists := some true
        mainWorkOrServiceOrOccupationPresent := some true
        isDeputyOnNonPermanentBasis := false
        nonPermanentDeputyStatusAndBodyPresent := none
        politicalPartyMembershipDisclosed := false
        numberOfOtherPublicAssociationsDisclosed := 0
        otherAssociationRegisteredAtLeastOneYearBeforeVoting := none
        politicalPartyAffiliationDocumentSignedByAuthorizedPerson := none
        otherAssociationAffiliationDocumentSignedByAuthorizedPerson := none } = .violated := by
  rfl

theorem article33_unknown_statement_fact_stays_unresolved :
    article33NominationStatusAssessment
      { correctCommissionReceivedStatement := some true
        writtenStatement := none
        consentToStandInRelevantConstituency := some true
        undertakingToCeaseIncompatibleActivityIfElected := some true
        Article35Paragraph14_3ProcedureApplies := false
        surnameGivenNamePatronymicPresent := some true
        dateAndPlaceOfBirthPresent := some true
        residenceAddressPresent := some true
        passportOrSubstituteSeriesNumberIssueDatePresent := some true
        passportIssuingAuthorityPresent := some true
        taxpayerNumberPresentWhenAvailable := some true
        snilsPresent := some true
        citizenshipPresent := some true
        educationDetailsPresentWhenProfessionalEducationExists := some true
        mainWorkOrServiceOrOccupationPresent := some true
        isDeputyOnNonPermanentBasis := false
        nonPermanentDeputyStatusAndBodyPresent := none
        politicalPartyMembershipDisclosed := false
        numberOfOtherPublicAssociationsDisclosed := 0
        otherAssociationRegisteredAtLeastOneYearBeforeVoting := none
        politicalPartyAffiliationDocumentSignedByAuthorizedPerson := none
        otherAssociationAffiliationDocumentSignedByAuthorizedPerson := none } = .unresolved := by
  rfl

/-! Paragraph 2.1: criminal-history and foreign-agent statements are
conditional on the relevant status. A removed/expunged conviction requires
the date of removal/expungement as well. -/

structure Article33AdditionalDisclosureCase where
  convictionExistsOrExisted : Bool
  convictionDetailsDisclosed : Option Bool
  convictionRemovedOrExpunged : Bool
  removalOrExpungementDateDisclosed : Option Bool
  isForeignAgentOrAffiliatedWithForeignAgent : Bool
  foreignAgentOrAffiliationDisclosed : Option Bool
  deriving Repr

def article33AdditionalDisclosureAssessment
    (facts : Article33AdditionalDisclosureCase) : Assessment :=
  allRequired
    [ if facts.convictionExistsOrExisted then
        facts.convictionDetailsDisclosed
      else
        some true
    , if facts.convictionExistsOrExisted && facts.convictionRemovedOrExpunged then
        facts.removalOrExpungementDateDisclosed
      else
        some true
    , if facts.isForeignAgentOrAffiliatedWithForeignAgent then
        facts.foreignAgentOrAffiliationDisclosed
      else
        some true
    ]

/-! Paragraph 2.2: document conditions are conditional on facts such as
changed name and the statutory Article 35(14.3) alternative submission time. -/

structure Article33SupportingDocumentsCase where
  passportCopySubmittedOrPassportPresentedForCommissionCopy : Option Bool
  educationWorkPositionDeputyDocumentsRequired : Bool
  educationWorkPositionDeputyCopiesSubmitted : Option Bool
  Article35Paragraph14_3AlternativeDeadlineApplies : Bool
  documentsSubmittedByAlternativeDeadline : Option Bool
  candidateChangedSurnameGivenNameOrPatronymic : Bool
  nameChangeDocumentsSubmitted : Option Bool
  deriving Repr

def article33SupportingDocumentsAssessment
    (facts : Article33SupportingDocumentsCase) : Assessment :=
  allRequired
    [ facts.passportCopySubmittedOrPassportPresentedForCommissionCopy
    , if facts.educationWorkPositionDeputyDocumentsRequired &&
        !facts.Article35Paragraph14_3AlternativeDeadlineApplies then
        facts.educationWorkPositionDeputyCopiesSubmitted
      else if facts.Article35Paragraph14_3AlternativeDeadlineApplies then
        facts.documentsSubmittedByAlternativeDeadline
      else
        some true
    , if facts.candidateChangedSurnameGivenNameOrPatronymic then
        facts.nameChangeDocumentsSubmitted
      else
        some true
    ]

theorem article33_name_change_documents_are_conditional :
    article33SupportingDocumentsAssessment
      { passportCopySubmittedOrPassportPresentedForCommissionCopy := some true
        educationWorkPositionDeputyDocumentsRequired := false
        educationWorkPositionDeputyCopiesSubmitted := none
        Article35Paragraph14_3AlternativeDeadlineApplies := false
        documentsSubmittedByAlternativeDeadline := none
        candidateChangedSurnameGivenNameOrPatronymic := false
        nameChangeDocumentsSubmitted := none } = .satisfied ∧
    article33SupportingDocumentsAssessment
      { passportCopySubmittedOrPassportPresentedForCommissionCopy := some true
        educationWorkPositionDeputyDocumentsRequired := false
        educationWorkPositionDeputyCopiesSubmitted := none
        Article35Paragraph14_3AlternativeDeadlineApplies := false
        documentsSubmittedByAlternativeDeadline := none
        candidateChangedSurnameGivenNameOrPatronymic := true
        nameChangeDocumentsSubmitted := some false } = .violated := by
  decide

/-! Paragraph 3: ordinary income/property disclosures, special family scope
for a candidate for the highest official of a subject, and the final court
decision that some former deputies of a dissolved municipal body must attach.
-/

structure Article33IncomePropertyCase where
  candidateIncomeSourcesAndPropertyDisclosed : Option Bool
  allCandidatesInListCovered : Option Bool
  federalLawRequiresSpouseDisclosure : Bool
  spouseIncomeSourcesAndPropertyDisclosed : Option Bool
  candidateIsHighestOfficialOfSubject : Bool
  spouseAndMinorChildrenDisclosureForSubjectHeadProvided : Option Bool
  candidateIsFormerDeputyOfDissolvedMunicipalBodyWithNoFaultCourtFinding : Bool
  finalCourtDecisionAttached : Option Bool
  deriving Repr

def article33IncomePropertyAssessment (facts : Article33IncomePropertyCase) :
    Assessment :=
  allRequired
    [ facts.candidateIncomeSourcesAndPropertyDisclosed
    , facts.allCandidatesInListCovered
    , if facts.federalLawRequiresSpouseDisclosure then
        facts.spouseIncomeSourcesAndPropertyDisclosed
      else
        some true
    , if facts.candidateIsHighestOfficialOfSubject then
        facts.spouseAndMinorChildrenDisclosureForSubjectHeadProvided
      else
        some true
    , if facts.candidateIsFormerDeputyOfDissolvedMunicipalBodyWithNoFaultCourtFinding then
        facts.finalCourtDecisionAttached
      else
        some true
    ]

/-! Paragraph 4: a municipality with an average representation norm of at
most 5,000 electors is exempt from paragraph 3 disclosures, unless subject
law provides otherwise. The exception is for municipal representative-body
elections, not a general income-disclosure waiver. -/

structure Article33MunicipalDisclosureExceptionCase where
  municipalRepresentativeBodyElection : Bool
  averageRepresentationNorm : Nat
  subjectLawRequiresParagraph3Disclosures : Bool
  deriving Repr

def article33Paragraph3DisclosureExceptionApplies
    (facts : Article33MunicipalDisclosureExceptionCase) : Bool :=
  facts.municipalRepresentativeBodyElection &&
    facts.averageRepresentationNorm ≤ 5000 &&
    !facts.subjectLawRequiresParagraph3Disclosures

def article33IncomeDisclosureWithMunicipalException
    (exceptionFacts : Article33MunicipalDisclosureExceptionCase)
    (incomeFacts : Article33IncomePropertyCase) : Assessment :=
  if article33Paragraph3DisclosureExceptionApplies exceptionFacts then
    if incomeFacts.candidateIsFormerDeputyOfDissolvedMunicipalBodyWithNoFaultCourtFinding then
      assessmentOf incomeFacts.finalCourtDecisionAttached
    else
      .notApplicable
  else
    article33IncomePropertyAssessment incomeFacts

theorem article33_municipal_disclosure_exception_threshold_is_five_thousand :
    article33Paragraph3DisclosureExceptionApplies
      { municipalRepresentativeBodyElection := true
        averageRepresentationNorm := 5000
        subjectLawRequiresParagraph3Disclosures := false } = true ∧
    article33Paragraph3DisclosureExceptionApplies
      { municipalRepresentativeBodyElection := true
        averageRepresentationNorm := 5001
        subjectLawRequiresParagraph3Disclosures := false } = false ∧
    article33Paragraph3DisclosureExceptionApplies
      { municipalRepresentativeBodyElection := true
        averageRepresentationNorm := 5000
        subjectLawRequiresParagraph3Disclosures := true } = false := by
  decide

/-! Paragraph 3.1: only the election categories listed by law require
overseas real-estate/property obligations and three-year major-acquisition
expense disclosures. A transaction is reportable only when its price is
strictly greater than the candidate-and-spouse income sum for the prior
three years. -/

inductive Article33ElectionScope where
  | federalGovernmentBody
  | subjectGovernmentBody
  | municipalDistrictHead
  | municipalOkrugHead
  | urbanOkrugHead
  | municipalRepresentativeBody
  | otherMunicipalOffice
  | federalTerritoryPublicAuthority
  deriving BEq, DecidableEq, Repr

def article33Paragraph3_1Applies (scope : Article33ElectionScope) : Bool :=
  match scope with
  | .federalGovernmentBody | .subjectGovernmentBody | .municipalDistrictHead
  | .municipalOkrugHead | .urbanOkrugHead => true
  | _ => false

structure Article33OverseasPropertyDisclosureCase where
  foreignRealEstateAndAcquisitionSourcesDisclosed : Option Bool
  foreignPropertyObligationsForCandidateAndFamilyDisclosed : Option Bool
  deriving Repr

def article33OverseasPropertyDisclosureAssessment
    (facts : Article33OverseasPropertyDisclosureCase) : Assessment :=
  allRequired
    [ facts.foreignRealEstateAndAcquisitionSourcesDisclosed
    , facts.foreignPropertyObligationsForCandidateAndFamilyDisclosed
    ]

def article33ReportableThreeYearExpense (dealAmount candidateAndSpousePriorThreeYearIncome : Nat) :
    Bool :=
  dealAmount > candidateAndSpousePriorThreeYearIncome

structure Article33ThreeYearExpenseDisclosureCase where
  transactionWithinPreviousThreeYears : Option Bool
  coveredAssetType : Option Bool
  transactionAmount : Nat
  candidateAndSpouseCombinedIncomeForThreePriorYears : Nat
  transactionAndFundingSourceDisclosed : Option Bool
  deriving Repr

def article33ThreeYearExpenseDisclosureAssessment
    (facts : Article33ThreeYearExpenseDisclosureCase) : Assessment :=
  match facts.transactionWithinPreviousThreeYears, facts.coveredAssetType with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | none, _ | _, none => .unresolved
  | some true, some true =>
      if article33ReportableThreeYearExpense facts.transactionAmount
          facts.candidateAndSpouseCombinedIncomeForThreePriorYears then
        assessmentOf facts.transactionAndFundingSourceDisclosed
      else
        .notApplicable

theorem article33_three_year_expense_threshold_is_strictly_greater :
    article33ReportableThreeYearExpense 100 99 = true ∧
    article33ReportableThreeYearExpense 100 100 = false ∧
    article33ReportableThreeYearExpense 99 100 = false := by
  decide

/-! Paragraph 3.2: the verification procedure for information under
paragraph 3.1 is established by Presidential decree. This delegated procedure
is distinct from the commission's verification duty under paragraph 6. -/

def article33Paragraph3_2VerificationProcedureAssessment
    (procedureEstablishedByPresidentialDecree : Option Bool) : Assessment :=
  assessmentOf procedureEstablishedByPresidentialDecree

/-! Paragraph 3.3: for the listed election categories, a candidate subject to
the restrictions of Federal Law No. 79-FZ must close covered foreign accounts,
cease covered foreign-bank cash/value storage and/or alienate foreign
financial instruments by the time registration documents are submitted. -/

structure Article33ForeignAssetComplianceCase where
  scope : Article33ElectionScope
  federal79FZRestrictionsApply : Bool
  noCoveredForeignAccountsOrDeposits : Option Bool
  coveredAccountsAndDepositsClosed : Option Bool
  noCoveredForeignCashOrValuables : Option Bool
  foreignCashAndValuablesStorageCeased : Option Bool
  noForeignFinancialInstruments : Option Bool
  foreignFinancialInstrumentsAlienated : Option Bool
  allRequiredActionsCompletedByRegistrationSubmission : Option Bool
  deriving Repr

def article33ForeignAssetComplianceAssessment
    (facts : Article33ForeignAssetComplianceCase) : Assessment :=
  if !facts.federal79FZRestrictionsApply ||
      !(match facts.scope with
        | .federalGovernmentBody | .subjectGovernmentBody | .municipalDistrictHead
        | .municipalOkrugHead | .urbanOkrugHead => true
        | _ => false) then
    .notApplicable
  else
    allRequired
      [ orFact facts.noCoveredForeignAccountsOrDeposits facts.coveredAccountsAndDepositsClosed
      , orFact facts.noCoveredForeignCashOrValuables facts.foreignCashAndValuablesStorageCeased
      , orFact facts.noForeignFinancialInstruments facts.foreignFinancialInstrumentsAlienated
      , facts.allRequiredActionsCompletedByRegistrationSubmission
      ]

/-! Paragraph 3.4: status as a foreign agent must end by submission of
registration documents in federal, subject, federal-territory and local
government elections. -/

def article33ForeignAgentStatusMustEnd (scope : Article33ElectionScope) : Bool :=
  match scope with
  | .federalGovernmentBody | .subjectGovernmentBody | .federalTerritoryPublicAuthority
  | .municipalRepresentativeBody | .otherMunicipalOffice => true
  | .municipalDistrictHead | .municipalOkrugHead | .urbanOkrugHead => true

def article33ForeignAgentStatusComplianceAssessment
    (scope : Article33ElectionScope) (candidateIsForeignAgent : Bool)
    (statusEndedByRegistrationSubmission : Option Bool) : Assessment :=
  if !article33ForeignAgentStatusMustEnd scope || !candidateIsForeignAgent then
    .notApplicable
  else
    assessmentOf statusEndedByRegistrationSubmission

/-! Paragraph 5: a candidate outside a list is normally required to submit
the specified papers personally. Constitutional Court Resolution No. 34-P
of 22 December 2015 supplies a binding home-arrest route in addition to the
express statutory illness/custody and other-federal-law cases. Other-person submission is allowed for
illness, custody or another federal-law ground. For illness/custody the
signature authenticity must be certified by the statutory authority. -/

inductive Article33SubmissionMethod where
  | candidatePersonally
  | representativeAtRequestOfCandidate
  | other
  deriving BEq, DecidableEq, Repr

inductive Article33ProxySubmissionGround where
  | illness
  | custody
  | otherFederalLaw
  | homeArrest
  | none
  deriving BEq, DecidableEq, Repr

structure Article33PersonalSubmissionCase where
  candidateIsOnCandidateList : Bool
  method : Article33SubmissionMethod
  proxyGround : Article33ProxySubmissionGround
  signatureAuthenticityCertifiedWhenRequired : Option Bool
  homeArrestRepresentativeIsCriminalDefenseAdvocate : Option Bool
  homeArrestDefenseAuthorityDocumented : Option Bool
  homeArrestRepresentativeHasNotarizedPowerOfAttorney : Option Bool
  homeArrestJudicialOrderAttached : Option Bool
  candidateStatementSignatureNotarized : Option Bool
  passportCopyRequiredByLaw : Bool
  passportCopyNotarizedWhenRequired : Option Bool
  notarialOpportunityProvidedDespiteHomeArrestRestrictions : Option Bool
  deriving Repr

def article33HomeArrestSubmissionAssessment (facts : Article33PersonalSubmissionCase) :
    Assessment :=
  allRequired
    [ orFact
        (andFact facts.homeArrestRepresentativeIsCriminalDefenseAdvocate
          facts.homeArrestDefenseAuthorityDocumented)
        facts.homeArrestRepresentativeHasNotarizedPowerOfAttorney
    , facts.homeArrestJudicialOrderAttached
    , facts.candidateStatementSignatureNotarized
    , if facts.passportCopyRequiredByLaw then facts.passportCopyNotarizedWhenRequired
      else some true
    , facts.notarialOpportunityProvidedDespiteHomeArrestRestrictions
    ]

def article33PersonalSubmissionAssessment
    (facts : Article33PersonalSubmissionCase) : Assessment :=
  if facts.candidateIsOnCandidateList then
    .notApplicable
  else
    match facts.method with
    | .candidatePersonally => .satisfied
    | .other => .violated
    | .representativeAtRequestOfCandidate =>
        match facts.proxyGround with
        | .illness | .custody =>
            assessmentOf facts.signatureAuthenticityCertifiedWhenRequired
        | .otherFederalLaw => .satisfied
        | .homeArrest => article33HomeArrestSubmissionAssessment facts
        | .none => .violated


theorem article33_home_arrest_attorney_may_submit_with_proven_defense_status :
    article33PersonalSubmissionAssessment
      { candidateIsOnCandidateList := false
        method := .representativeAtRequestOfCandidate
        proxyGround := .homeArrest
        signatureAuthenticityCertifiedWhenRequired := none
        homeArrestRepresentativeIsCriminalDefenseAdvocate := some true
        homeArrestDefenseAuthorityDocumented := some true
        homeArrestRepresentativeHasNotarizedPowerOfAttorney := none
        homeArrestJudicialOrderAttached := some true
        candidateStatementSignatureNotarized := some true
        passportCopyRequiredByLaw := true
        passportCopyNotarizedWhenRequired := some true
        notarialOpportunityProvidedDespiteHomeArrestRestrictions := some true } = .satisfied := by
  rfl

theorem article33_home_arrest_other_representative_requires_notarized_power :
    article33PersonalSubmissionAssessment
      { candidateIsOnCandidateList := false
        method := .representativeAtRequestOfCandidate
        proxyGround := .homeArrest
        signatureAuthenticityCertifiedWhenRequired := none
        homeArrestRepresentativeIsCriminalDefenseAdvocate := some false
        homeArrestDefenseAuthorityDocumented := some false
        homeArrestRepresentativeHasNotarizedPowerOfAttorney := some true
        homeArrestJudicialOrderAttached := some true
        candidateStatementSignatureNotarized := some true
        passportCopyRequiredByLaw := false
        passportCopyNotarizedWhenRequired := none
        notarialOpportunityProvidedDespiteHomeArrestRestrictions := some true } = .satisfied := by
  rfl

theorem article33_home_arrest_requires_copy_of_court_order :
    article33PersonalSubmissionAssessment
      { candidateIsOnCandidateList := false
        method := .representativeAtRequestOfCandidate
        proxyGround := .homeArrest
        signatureAuthenticityCertifiedWhenRequired := none
        homeArrestRepresentativeIsCriminalDefenseAdvocate := some true
        homeArrestDefenseAuthorityDocumented := some true
        homeArrestRepresentativeHasNotarizedPowerOfAttorney := none
        homeArrestJudicialOrderAttached := some false
        candidateStatementSignatureNotarized := some true
        passportCopyRequiredByLaw := true
        passportCopyNotarizedWhenRequired := some true
        notarialOpportunityProvidedDespiteHomeArrestRestrictions := some true } = .violated := by
  rfl

/-! Paragraph 5.1: an individual with a disability who cannot perform the
specified writing/signing/filling tasks may use another person's assistance.
Powers to fill/certify the statutory documents must be notarized. -/

structure Article33DisabilityAssistanceCase where
  disabilityPreventsIndependentCompletion : Bool
  assistanceUsed : Bool
  assistanceConcernsParagraph2_2_3Or3_1Documents : Bool
  helperPowersNotarized : Option Bool
  deriving Repr

def article33DisabilityAssistanceAssessment
    (facts : Article33DisabilityAssistanceCase) : Assessment :=
  if !facts.disabilityPreventsIndependentCompletion || !facts.assistanceUsed ||
      !facts.assistanceConcernsParagraph2_2_3Or3_1Documents then
    .notApplicable
  else
    assessmentOf facts.helperPowersNotarized

/-! Paragraph 6: verification agencies have 10-day and 20-day classes. If
the request is sent no later than ten days before voting, the commission
sets the reply deadline. An electronic-system route may dispense with the
formal submission, but the result must carry the agency's qualified
electronic signature. -/

inductive Article33VerificationClass where
  | statementCriminalStatusAndIdentity
  | incomePropertyAndForeignAssetCompliance
  deriving BEq, DecidableEq, Repr

structure Article33VerificationCase where
  verificationClass : Article33VerificationClass
  daysBeforeVotingWhenRequestSent : Nat
  responseDays : Nat
  commissionDeadlineForLateRequest : Option Nat
  formalRepresentationSent : Option Bool
  verificationThroughInteragencySystemOrGAS : Bool
  resultSignedWithQualifiedElectronicSignature : Option Bool
  deriving Repr

def article33VerificationAssessment (facts : Article33VerificationCase) : Assessment :=
  let responseWithinDeadline :=
    if facts.daysBeforeVotingWhenRequestSent ≤ 10 then
      facts.commissionDeadlineForLateRequest.map (fun days => decide (facts.responseDays ≤ days))
    else
      some (decide (facts.responseDays ≤
        match facts.verificationClass with
        | .statementCriminalStatusAndIdentity => 10
        | .incomePropertyAndForeignAssetCompliance => 20))
  if facts.verificationThroughInteragencySystemOrGAS then
    allRequired
      [ responseWithinDeadline
      , facts.resultSignedWithQualifiedElectronicSignature
      ]
  else
    allRequired
      [ facts.formalRepresentationSent
      , responseWithinDeadline
      ]

theorem article33_verification_periods_are_ten_and_twenty_days :
    article33VerificationAssessment
      { verificationClass := .statementCriminalStatusAndIdentity
        daysBeforeVotingWhenRequestSent := 11
        responseDays := 10
        commissionDeadlineForLateRequest := none
        formalRepresentationSent := some true
        verificationThroughInteragencySystemOrGAS := false
        resultSignedWithQualifiedElectronicSignature := none } = .satisfied ∧
    article33VerificationAssessment
      { verificationClass := .incomePropertyAndForeignAssetCompliance
        daysBeforeVotingWhenRequestSent := 11
        responseDays := 20
        commissionDeadlineForLateRequest := none
        formalRepresentationSent := some true
        verificationThroughInteragencySystemOrGAS := false
        resultSignedWithQualifiedElectronicSignature := none } = .satisfied ∧
    article33VerificationAssessment
      { verificationClass := .incomePropertyAndForeignAssetCompliance
        daysBeforeVotingWhenRequestSent := 11
        responseDays := 21
        commissionDeadlineForLateRequest := none
        formalRepresentationSent := some true
        verificationThroughInteragencySystemOrGAS := false
        resultSignedWithQualifiedElectronicSignature := none } = .violated := by
  decide

theorem article33_late_request_uses_commission_set_deadline :
    article33VerificationAssessment
      { verificationClass := .incomePropertyAndForeignAssetCompliance
        daysBeforeVotingWhenRequestSent := 10
        responseDays := 3
        commissionDeadlineForLateRequest := some 3
        formalRepresentationSent := some true
        verificationThroughInteragencySystemOrGAS := false
        resultSignedWithQualifiedElectronicSignature := none } = .satisfied ∧
    article33VerificationAssessment
      { verificationClass := .incomePropertyAndForeignAssetCompliance
        daysBeforeVotingWhenRequestSent := 10
        responseDays := 4
        commissionDeadlineForLateRequest := some 3
        formalRepresentationSent := some true
        verificationThroughInteragencySystemOrGAS := false
        resultSignedWithQualifiedElectronicSignature := none } = .violated := by
  decide

theorem article33_interagency_check_requires_qualified_signature :
    article33VerificationAssessment
      { verificationClass := .statementCriminalStatusAndIdentity
        daysBeforeVotingWhenRequestSent := 11
        responseDays := 0
        commissionDeadlineForLateRequest := none
        formalRepresentationSent := none
        verificationThroughInteragencySystemOrGAS := true
        resultSignedWithQualifiedElectronicSignature := some true } = .satisfied ∧
    article33VerificationAssessment
      { verificationClass := .statementCriminalStatusAndIdentity
        daysBeforeVotingWhenRequestSent := 11
        responseDays := 0
        commissionDeadlineForLateRequest := none
        formalRepresentationSent := none
        verificationThroughInteragencySystemOrGAS := true
        resultSignedWithQualifiedElectronicSignature := some false } = .violated := by
  decide

/-! Paragraph 6.1: verification of Federal Law No. 79-FZ compliance is based
on its own statutory grounds, candidate disclosure under paragraph 3, or
foreign assets found during the financial checks under paragraphs 6.3–6.7. -/

structure Article33ForeignAssetCheckGrounds where
  groundUnderFederal79FZ : Option Bool
  candidateDisclosedForeignAssets : Option Bool
  foreignAssetsFoundBySecuritiesAndFinancialChecks : Option Bool
  deriving Repr

def article33ForeignAssetCheckGroundsAssessment
    (facts : Article33ForeignAssetCheckGrounds) : Assessment :=
  anyGround
    [ facts.groundUnderFederal79FZ
    , facts.candidateDisclosedForeignAssets
    , facts.foreignAssetsFoundBySecuritiesAndFinancialChecks
    ]

/-! Paragraphs 6.2–6.7: financial-data requests, request identifiers,
electronic transmission through Bank of Russia resources, CBR/CEC procedure,
and return of results to the commission that supplied the data. -/

inductive Article33FinancialRequestKind where
  | bankAccountsAndDeposits
  | securitiesRegistersAndDepositories
  deriving BEq, DecidableEq, Repr

structure Article33FinancialRequestCase where
  requestKind : Article33FinancialRequestKind
  sentByCECOrSubjectCommission : Option Bool
  candidateIdentityIncluded : Option Bool
  spouseOrMinorIdentityIncludedWhenFederalLawRequires : Option Bool
  transmittedAndReceivedThroughBankOfRussiaResources : Option Bool
  procedureSetByCBRInAgreementWithCEC : Option Bool
  resultsTransferredToCommissionThatProvidedCandidateData : Option Bool
  deriving Repr

def article33FinancialRequestAssessment (facts : Article33FinancialRequestCase) :
    Assessment :=
  allRequired
    [ facts.sentByCECOrSubjectCommission
    , facts.candidateIdentityIncluded
    , facts.spouseOrMinorIdentityIncludedWhenFederalLawRequires
    , facts.transmittedAndReceivedThroughBankOfRussiaResources
    , facts.procedureSetByCBRInAgreementWithCEC
    , facts.resultsTransferredToCommissionThatProvidedCandidateData
    ]

/-! Paragraph 6.5 request identity fields: the request has a separate required
field for every person whose accounts/securities are queried. -/

structure Article33FinancialRequestIdentityCase where
  surnameGivenNameAndPatronymicWhenPresent : Option Bool
  passportSeriesAndNumber : Option Bool
  dateOfBirth : Option Bool
  placeOfBirth : Option Bool
  residenceAddress : Option Bool
  deriving Repr

def article33FinancialRequestIdentityAssessment
    (facts : Article33FinancialRequestIdentityCase) : Assessment :=
  allRequired
    [ facts.surnameGivenNameAndPatronymicWhenPresent
    , facts.passportSeriesAndNumber
    , facts.dateOfBirth
    , facts.placeOfBirth
    , facts.residenceAddress
    ]

/-! Paragraph 6.8: the commission verifies foreign-agent/affiliation status
through the authorized federal executive body; ordinary response deadline is
10 days, with a commission-set deadline when the request is sent 10 days or
less before voting. -/

structure Article33ForeignAgentVerificationCase where
  commissionRequestedAuthorizedFederalBody : Option Bool
  daysBeforeVotingWhenRequested : Nat
  responseDays : Nat
  commissionDeadlineForLateRequest : Option Nat
  deriving Repr

def article33ForeignAgentVerificationAssessment
    (facts : Article33ForeignAgentVerificationCase) : Assessment :=
  allRequired
    [ facts.commissionRequestedAuthorizedFederalBody
    , if facts.daysBeforeVotingWhenRequested ≤ 10 then
        facts.commissionDeadlineForLateRequest.map (fun days => facts.responseDays ≤ days)
      else
        some (facts.responseDays ≤ 10)
    ]

/-! Paragraphs 7 and 8: the organizing commission determines the volume of
candidate information published to voters; foreign-agent/affiliation status
is specifically included. Proven false data are transmitted to mass media. -/

structure Article33PublicationCase where
  organizingCommissionSetPublicationScope : Option Bool
  candidateInformationPublishedWithinThatScope : Option Bool
  candidateIsForeignAgentOrAffiliated : Bool
  foreignAgentOrAffiliationStatusIncluded : Option Bool
  deriving Repr

def article33CandidatePublicationAssessment (facts : Article33PublicationCase) :
    Assessment :=
  allRequired
    [ facts.organizingCommissionSetPublicationScope
    , facts.candidateInformationPublishedWithinThatScope
    , if facts.candidateIsForeignAgentOrAffiliated then
        facts.foreignAgentOrAffiliationStatusIncluded
      else
        some true
    ]

def article33FalseInformationMediaNoticeAssessment
    (falseCandidateInformationDetected : Bool)
    (mediaWereNotified : Option Bool) : Assessment :=
  if !falseCandidateInformationDetected then .notApplicable else assessmentOf mediaWereNotified

/-! Paragraph 9: minimum nomination/support periods and cutoff time. The
existing Article33 helpers are reused rather than duplicated. -/

inductive Article33PeriodScope where
  | federal
  | earlyFederal
  | subject
  | municipal
  deriving BEq, DecidableEq, Repr

def article33NominationPeriodMinimum (scope : Article33PeriodScope)
    (days : Nat) : Bool :=
  match scope with
  | .federal => RFElectionLaw.article33FederalNominationPeriodLongEnough days
  | .earlyFederal => RFElectionLaw.article33EarlyFederalNominationPeriodLongEnough days
  | .subject => RFElectionLaw.article33RegionalNominationPeriodLongEnough days
  | .municipal => RFElectionLaw.article33MunicipalNominationPeriodLongEnough days

def article33NominationPeriodEndTimeAssessment
    (scope : Article33PeriodScope) (minuteOfDay : Nat)
    (federalStatutoryCutoffSatisfied : Option Bool) : Assessment :=
  match scope with
  | .federal => assessmentOf federalStatutoryCutoffSatisfied
  | .earlyFederal => assessmentOf federalStatutoryCutoffSatisfied
  | .subject | .municipal =>
      assessmentOf (some (RFElectionLaw.article33RegionalOrMunicipalPeriodEndsAt18Local minuteOfDay))

theorem article33_nomination_period_minima_are_40_30_20_days :
    article33NominationPeriodMinimum .federal 40 = true ∧
    article33NominationPeriodMinimum .federal 39 = false ∧
    article33NominationPeriodMinimum .earlyFederal 30 = true ∧
    article33NominationPeriodMinimum .earlyFederal 29 = false ∧
    article33NominationPeriodMinimum .subject 30 = true ∧
    article33NominationPeriodMinimum .subject 29 = false ∧
    article33NominationPeriodMinimum .municipal 20 = true ∧
    article33NominationPeriodMinimum .municipal 19 = false := by
  decide

theorem article33_subject_and_municipal_periods_end_at_six_pm_local :
    article33NominationPeriodEndTimeAssessment .subject 1080 none = .satisfied ∧
    article33NominationPeriodEndTimeAssessment .municipal 1079 none = .violated := by
  decide

end RFElectionLaw.Article33Semantics
