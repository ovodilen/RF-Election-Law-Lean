/-!
Provisional formalization of all paragraphs of Article 16 of Federal Law No. 67-FZ.

The source is the user-supplied MHTML export recorded in data/source_intake.json,
SHA-256:
47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba.

The export was received over unencrypted HTTP. The byte-identical MHTML copy is
now stored in the repository, but its digest does not authenticate the portal
server by TLS. This module is a provisional model and does not advance the
official-text coverage stage.

The model keeps factual matters (residence, military-unit location, court
decisions, submitted data, calendar periods and authority) as explicit inputs.
It does not decide personal eligibility, resolve factual disputes, inspect
personal data, or implement Federal Law No. 143-FZ or CEC regulations.
-/


namespace RFElectionLaw

/-- Paragraph 1: the registration duty applies to every elector and referendum participant. -/
def article16Paragraph1RequiresRegistration
    (isElectorOrReferendumParticipant : Bool) : Bool :=
  isElectorOrReferendumParticipant

theorem article16Paragraph1_covers_every_elector_or_referendum_participant
    (personIsCovered : Bool)
    (hCovered : personIsCovered = true) :
    article16Paragraph1RequiresRegistration personIsCovered = true := by
  simp [article16Paragraph1RequiresRegistration, hCovered]


/-- The two statutory authorities and a marker for a known different actor. -/
inductive Article16MunicipalRegistrationAuthority where
  | localAdministrationHead
  | federalCityTerritorialExecutiveHead
  | other
  deriving DecidableEq, BEq, Repr

/--
A federal-city territorial executive head is the alternative authority only
in a case provided for by the law of that federal city. Otherwise the default
authority is the head of the corresponding local administration.
-/
def article16Paragraph2Authority
    (isFederalCityTerritory : Bool)
    (subjectLawProvidesTerritorialExecutiveAuthority : Bool) :
    Article16MunicipalRegistrationAuthority :=
  if isFederalCityTerritory && subjectLawProvidesTerritorialExecutiveAuthority then
    .federalCityTerritorialExecutiveHead
  else
    .localAdministrationHead

structure Article16Paragraph2Facts where
  isFederalCityTerritory : Bool
  subjectLawProvidesTerritorialExecutiveAuthority : Bool
  authority : Article16MunicipalRegistrationAuthority
  isForcedMigrant : Bool
  residenceWithinMunicipality : Bool
  temporaryStayWithinMunicipality : Bool
  factEstablishedByRegistrationAuthorityInformation : Bool
  deriving Repr

/--
Paragraph 2: registration follows the place of residence within the relevant
municipality, except that a forced migrant's relevant fact is temporary stay.
The location fact must be established from information supplied by the
registration authorities.
-/
def article16Paragraph2RegistrationAssessment
    (facts : Article16Paragraph2Facts) : Bool :=
  (facts.authority ==
    article16Paragraph2Authority facts.isFederalCityTerritory
      facts.subjectLawProvidesTerritorialExecutiveAuthority) &&
    (if facts.isForcedMigrant then
      facts.temporaryStayWithinMunicipality
    else
      facts.residenceWithinMunicipality) &&
    facts.factEstablishedByRegistrationAuthorityInformation

theorem article16Paragraph2_uses_federal_city_alternative_only_when_provided_by_subject_law :
    article16Paragraph2Authority true true =
      .federalCityTerritorialExecutiveHead := by
  rfl

theorem article16Paragraph2_uses_local_administration_when_no_alternative_is_provided :
    article16Paragraph2Authority true false =
      .localAdministrationHead := by
  rfl

theorem article16Paragraph2_forced_migrant_uses_temporary_stay
    (facts : Article16Paragraph2Facts)
    (hForcedMigrant : facts.isForcedMigrant = true)
    (hNoTemporaryStay : facts.temporaryStayWithinMunicipality = false) :
    article16Paragraph2RegistrationAssessment facts = false := by
  simp [article16Paragraph2RegistrationAssessment, hForcedMigrant,
    hNoTemporaryStay]

theorem article16Paragraph2_requires_registration_authority_information
    (facts : Article16Paragraph2Facts)
    (hNoInformation :
      facts.factEstablishedByRegistrationAuthorityInformation = false) :
    article16Paragraph2RegistrationAssessment facts = false := by
  simp [article16Paragraph2RegistrationAssessment, hNoInformation]


/-- Paragraph 3: categories registered by the commander of the military unit. -/
structure Article16Paragraph3Facts where
  belongsToEnumeratedMilitaryUnitCategory : Bool
  residenceWithinMilitaryUnit : Bool
  factEstablishedByMilitaryUnitServiceInformation : Bool
  deriving Repr

def article16Paragraph3RegistrationAssessment
    (facts : Article16Paragraph3Facts) : Bool :=
  facts.belongsToEnumeratedMilitaryUnitCategory &&
    facts.residenceWithinMilitaryUnit &&
    facts.factEstablishedByMilitaryUnitServiceInformation

theorem article16Paragraph3_requires_residence_within_military_unit
    (facts : Article16Paragraph3Facts)
    (hOutside : facts.residenceWithinMilitaryUnit = false) :
    article16Paragraph3RegistrationAssessment facts = false := by
  simp [article16Paragraph3RegistrationAssessment, hOutside]

theorem article16Paragraph3_requires_unit_service_information
    (facts : Article16Paragraph3Facts)
    (hNoInformation :
      facts.factEstablishedByMilitaryUnitServiceInformation = false) :
    article16Paragraph3RegistrationAssessment facts = false := by
  simp [article16Paragraph3RegistrationAssessment, hNoInformation]


/-- Paragraph 4: the two categories registered through a diplomatic or consular institution. -/
structure Article16Paragraph4Facts where
  permanentlyResidesAbroad : Bool
  onLongTermForeignBusinessTrip : Bool
  factEstablishedByDiplomaticOrConsularInstitution : Bool
  authorityIsHeadOfRelevantDiplomaticOrConsularInstitution : Bool
  deriving Repr

def article16Paragraph4RegistrationAssessment
    (facts : Article16Paragraph4Facts) : Bool :=
  (facts.permanentlyResidesAbroad || facts.onLongTermForeignBusinessTrip) &&
    facts.factEstablishedByDiplomaticOrConsularInstitution &&
    facts.authorityIsHeadOfRelevantDiplomaticOrConsularInstitution

theorem article16Paragraph4_accepts_permanent_residence_abroad
    (facts : Article16Paragraph4Facts)
    (hResidence : facts.permanentlyResidesAbroad = true)
    (hFact : facts.factEstablishedByDiplomaticOrConsularInstitution = true)
    (hAuthority :
      facts.authorityIsHeadOfRelevantDiplomaticOrConsularInstitution = true) :
    article16Paragraph4RegistrationAssessment facts = true := by
  simp [article16Paragraph4RegistrationAssessment, hResidence, hFact,
    hAuthority]

theorem article16Paragraph4_rejects_person_outside_both_named_categories
    (facts : Article16Paragraph4Facts)
    (hNoResidence : facts.permanentlyResidesAbroad = false)
    (hNoTrip : facts.onLongTermForeignBusinessTrip = false) :
    article16Paragraph4RegistrationAssessment facts = false := by
  simp [article16Paragraph4RegistrationAssessment, hNoResidence, hNoTrip]


/-- The event classes for which paragraph 5 requires information to be sent. -/
inductive Article16Paragraph5Event where
  | passportIssued
  | passportReplaced
  | residenceRegistered
  | residenceRegistrationRemoved
  | passportIssuedInViolationOfProcedure
  deriving DecidableEq, BEq, Repr

/-- Paragraph 5's exhaustive personal-data fields. -/
structure Article16Paragraph5PersonalData where
  surname : Bool
  givenName : Bool
  patronymic : Bool
  dateOfBirth : Bool
  placeOfBirth : Bool
  sex : Bool
  citizenship : Bool
  residenceAddressOrTemporaryStayAddress : Bool
  identityDocumentKind : Bool
  identityDocumentSeries : Bool
  identityDocumentNumber : Bool
  issuingAuthorityNameOrCode : Bool
  documentIssueDate : Bool
  deriving Repr

def article16Paragraph5PersonalDataComplete
    (data : Article16Paragraph5PersonalData) : Bool :=
  data.surname &&
    data.givenName &&
    data.patronymic &&
    data.dateOfBirth &&
    data.placeOfBirth &&
    data.sex &&
    data.citizenship &&
    data.residenceAddressOrTemporaryStayAddress &&
    data.identityDocumentKind &&
    data.identityDocumentSeries &&
    data.identityDocumentNumber &&
    data.issuingAuthorityNameOrCode &&
    data.documentIssueDate

/-- Paragraph 5 distinguishes the ordinary local-administration recipient
from the federal-city territorial executive authority provided for by city
law. The latter is a separate statutory route, not an alias for .localAuthority. -/
inductive Article16Paragraph5Recipient where
  | none
  | centralElectionCommission
  | localAuthority
  | both
  | federalCityTerritorialExecutiveAuthority
  | centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority
  deriving DecidableEq, BEq, Repr

structure Article16Paragraph5Facts where
  events : List Article16Paragraph5Event
  recipient : Article16Paragraph5Recipient
  submittedAtLeastOncePerMonth : Bool
  personalData : Article16Paragraph5PersonalData
  federalCitySubjectLawProvidesTerritorialExecutiveAuthority : Bool := false
  federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation : Bool := false
  deriving Repr

/-- The city-specific recipient is valid only where subject law provides the
territorial executive authority and that authority corresponds to the
sending body's location. The ordinary local-administration and CEC routes
do not inherit these city-specific conditions. -/
def article16Paragraph5RecipientComplies
    (facts : Article16Paragraph5Facts) : Bool :=
  match facts.recipient with
  | .none => false
  | .federalCityTerritorialExecutiveAuthority
  | .centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority =>
      facts.federalCitySubjectLawProvidesTerritorialExecutiveAuthority &&
        facts.federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation
  | _ => true

def article16Paragraph5ReportComplies
    (facts : Article16Paragraph5Facts) : Bool :=
  !facts.events.isEmpty &&
    article16Paragraph5RecipientComplies facts &&
    facts.submittedAtLeastOncePerMonth &&
    article16Paragraph5PersonalDataComplete facts.personalData

theorem article16Paragraph5_requires_at_least_monthly_reporting
    (facts : Article16Paragraph5Facts)
    (hLate : facts.submittedAtLeastOncePerMonth = false) :
    article16Paragraph5ReportComplies facts = false := by
  simp [article16Paragraph5ReportComplies, hLate]

theorem article16Paragraph5_rejects_incomplete_personal_data
    (facts : Article16Paragraph5Facts)
    (hNoDocumentNumber :
      facts.personalData.identityDocumentNumber = false) :
    article16Paragraph5ReportComplies facts = false := by
  simp [article16Paragraph5ReportComplies,
    article16Paragraph5PersonalDataComplete, hNoDocumentNumber]

theorem article16Paragraph5_requires_city_law_for_federal_city_recipient
    (facts : Article16Paragraph5Facts)
    (hRecipient :
      facts.recipient = .federalCityTerritorialExecutiveAuthority ∨
        facts.recipient =
          .centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority)
    (hNoLaw :
      facts.federalCitySubjectLawProvidesTerritorialExecutiveAuthority = false) :
    article16Paragraph5ReportComplies facts = false := by
  rcases hRecipient with hRecipient | hRecipient
  · simp [article16Paragraph5ReportComplies,
      article16Paragraph5RecipientComplies, hRecipient, hNoLaw]
  · simp [article16Paragraph5ReportComplies,
      article16Paragraph5RecipientComplies, hRecipient, hNoLaw]

theorem article16Paragraph5_requires_city_recipient_for_sending_organ_location
    (facts : Article16Paragraph5Facts)
    (hRecipient :
      facts.recipient = .federalCityTerritorialExecutiveAuthority ∨
        facts.recipient =
          .centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority)
    (hWrongLocation :
      facts.federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation =
        false) :
    article16Paragraph5ReportComplies facts = false := by
  rcases hRecipient with hRecipient | hRecipient
  · simp [article16Paragraph5ReportComplies,
      article16Paragraph5RecipientComplies, hRecipient, hWrongLocation]
  · simp [article16Paragraph5ReportComplies,
      article16Paragraph5RecipientComplies, hRecipient, hWrongLocation]

theorem article16Paragraph5_accepts_complete_monthly_report
    (facts : Article16Paragraph5Facts)
    (hEvents : facts.events ≠ [])
    (hRecipient : article16Paragraph5RecipientComplies facts = true)
    (hMonthly : facts.submittedAtLeastOncePerMonth = true)
    (hData : article16Paragraph5PersonalDataComplete facts.personalData = true) :
    article16Paragraph5ReportComplies facts = true := by
  simp [article16Paragraph5ReportComplies, hEvents, hRecipient,
    hMonthly, hData]


/-- Paragraph 6: data received by the local authority from the Unified State Register of Civil Status Records. -/
structure Article16Paragraph6Facts where
  authorityIsCompetentMunicipalOrFederalCityAuthority : Bool
  informationComesFromUnifiedStateCivilStatusRegister : Bool
  concernsDeathRegistrationOrCorrectionOrChange : Bool
  followsFederalLaw143Procedure : Bool
  deriving Repr

def article16Paragraph6InformationReceiptComplies
    (facts : Article16Paragraph6Facts) : Bool :=
  facts.authorityIsCompetentMunicipalOrFederalCityAuthority &&
    facts.informationComesFromUnifiedStateCivilStatusRegister &&
    facts.concernsDeathRegistrationOrCorrectionOrChange &&
    facts.followsFederalLaw143Procedure

theorem article16Paragraph6_requires_unified_state_register_source
    (facts : Article16Paragraph6Facts)
    (hWrongSource :
      facts.informationComesFromUnifiedStateCivilStatusRegister = false) :
    article16Paragraph6InformationReceiptComplies facts = false := by
  simp [article16Paragraph6InformationReceiptComplies, hWrongSource]

theorem article16Paragraph6_preserves_federal_law_143_procedure
    (facts : Article16Paragraph6Facts)
    (hWrongProcedure : facts.followsFederalLaw143Procedure = false) :
    article16Paragraph6InformationReceiptComplies facts = false := by
  simp [article16Paragraph6InformationReceiptComplies, hWrongProcedure]


/-- Paragraph 7's reported events. -/
inductive Article16Paragraph7Event where
  | calledUpForMilitaryService
  | enteredMilitaryServiceByContract
  | dischargedFromMilitaryService
  | servingImprisonmentUnderCourtSentence
  deriving DecidableEq, BEq, Repr

structure Article16Paragraph7Facts where
  events : List Article16Paragraph7Event
  sentToCompetentLocalAuthorityByResidence : Bool
  submittedAtLeastOnceEveryThreeMonths : Bool
  deriving Repr

def article16Paragraph7ReportComplies
    (facts : Article16Paragraph7Facts) : Bool :=
  !facts.events.isEmpty &&
    facts.sentToCompetentLocalAuthorityByResidence &&
    facts.submittedAtLeastOnceEveryThreeMonths

theorem article16Paragraph7_requires_quarterly_reporting
    (facts : Article16Paragraph7Facts)
    (hLate : facts.submittedAtLeastOnceEveryThreeMonths = false) :
    article16Paragraph7ReportComplies facts = false := by
  simp [article16Paragraph7ReportComplies, hLate]

theorem article16Paragraph7_requires_transfer_to_local_authority_by_residence
    (facts : Article16Paragraph7Facts)
    (hWrongRecipient :
      facts.sentToCompetentLocalAuthorityByResidence = false) :
    article16Paragraph7ReportComplies facts = false := by
  simp [article16Paragraph7ReportComplies, hWrongRecipient]


/-- Paragraph 8: the two court decisions that must be reported. -/
inductive Article16Paragraph8CourtDecision where
  | declaredLegallyIncapable
  | restoredLegalCapacity
  deriving DecidableEq, BEq, Repr

structure Article16Paragraph8Facts where
  decision : Article16Paragraph8CourtDecision
  decisionWasMadeByCourt : Bool
  reportedToCompetentLocalAuthorityByResidence : Bool
  deriving Repr

def article16Paragraph8NotificationComplies
    (facts : Article16Paragraph8Facts) : Bool :=
  facts.decisionWasMadeByCourt &&
    facts.reportedToCompetentLocalAuthorityByResidence

theorem article16Paragraph8_requires_court_decision
    (facts : Article16Paragraph8Facts)
    (hNotCourt : facts.decisionWasMadeByCourt = false) :
    article16Paragraph8NotificationComplies facts = false := by
  simp [article16Paragraph8NotificationComplies, hNotCourt]

theorem article16Paragraph8_requires_reporting_by_place_of_residence
    (facts : Article16Paragraph8Facts)
    (hNotReported :
      facts.reportedToCompetentLocalAuthorityByResidence = false) :
    article16Paragraph8NotificationComplies facts = false := by
  simp [article16Paragraph8NotificationComplies, hNotReported]


/-- Paragraph 9 may transfer information originating in any of paragraphs 5–8. -/
inductive Article16Paragraph9InformationKind where
  | paragraph5IdentityAndResidenceEvents
  | paragraph6DeathRecordInformation
  | paragraph7MilitaryAndPenitentiaryInformation
  | paragraph8CourtCapacityDecision
  deriving DecidableEq, BEq, Repr

structure Article16Paragraph9Facts where
  informationKinds : List Article16Paragraph9InformationKind
  senderIsCompetentMunicipalOrFederalCityAuthority : Bool
  sentToSubjectElectionCommission : Bool
  submittedAtLeastOncePerMonth : Bool
  purposeIsFormationOrMaintenanceOfRegister : Bool
  deriving Repr

def article16Paragraph9TransferComplies
    (facts : Article16Paragraph9Facts) : Bool :=
  !facts.informationKinds.isEmpty &&
    facts.senderIsCompetentMunicipalOrFederalCityAuthority &&
    facts.sentToSubjectElectionCommission &&
    facts.submittedAtLeastOncePerMonth &&
    facts.purposeIsFormationOrMaintenanceOfRegister

theorem article16Paragraph9_requires_monthly_transfer_to_subject_commission
    (facts : Article16Paragraph9Facts)
    (hLate : facts.submittedAtLeastOncePerMonth = false) :
    article16Paragraph9TransferComplies facts = false := by
  simp [article16Paragraph9TransferComplies, hLate]

theorem article16Paragraph9_excludes_transfer_for_unrelated_purpose
    (facts : Article16Paragraph9Facts)
    (hPurpose : facts.purposeIsFormationOrMaintenanceOfRegister = false) :
    article16Paragraph9TransferComplies facts = false := by
  simp [article16Paragraph9TransferComplies, hPurpose]


/-- Paragraph 9.1: the CEC sets the transfer procedure in coordination with the federal interior-policy authority. -/
structure Article16Paragraph9_1Facts where
  procedureEstablishedByCentralElectionCommission : Bool
  agreedWithFederalExecutiveInteriorPolicyAuthority : Bool
  deriving Repr

def article16Paragraph9_1ProcedureComplies
    (facts : Article16Paragraph9_1Facts) : Bool :=
  facts.procedureEstablishedByCentralElectionCommission &&
    facts.agreedWithFederalExecutiveInteriorPolicyAuthority

theorem article16Paragraph9_1_requires_approval_by_central_election_commission
    (facts : Article16Paragraph9_1Facts)
    (hNotEstablished :
      facts.procedureEstablishedByCentralElectionCommission = false) :
    article16Paragraph9_1ProcedureComplies facts = false := by
  simp [article16Paragraph9_1ProcedureComplies, hNotEstablished]

theorem article16Paragraph9_1_requires_coordination_with_federal_interior_authority
    (facts : Article16Paragraph9_1Facts)
    (hNotAgreed :
      facts.agreedWithFederalExecutiveInteriorPolicyAuthority = false) :
    article16Paragraph9_1ProcedureComplies facts = false := by
  simp [article16Paragraph9_1ProcedureComplies, hNotAgreed]


/-- Paragraph 10's two annual snapshot dates. -/
inductive Article16SnapshotDate where
  | januaryFirst
  | julyFirst
  deriving DecidableEq, BEq, Repr

/-- Paragraph 10's four geographic scopes. -/
inductive Article16PopulationScope where
  | municipality
  | constituentEntity
  | russianFederation
  | outsideRussianFederation
  deriving DecidableEq, BEq, Repr

structure Article16Paragraph10Facts where
  snapshotDate : Article16SnapshotDate
  recordedScopes : List Article16PopulationScope
  usesGASVybory : Bool
  deriving Repr

def article16Paragraph10AllScopesPresent
    (scopes : List Article16PopulationScope) : Bool :=
  scopes.contains .municipality &&
    scopes.contains .constituentEntity &&
    scopes.contains .russianFederation &&
    scopes.contains .outsideRussianFederation

def article16Paragraph10SnapshotComplies
    (facts : Article16Paragraph10Facts) : Bool :=
  facts.usesGASVybory &&
    article16Paragraph10AllScopesPresent facts.recordedScopes

theorem article16Paragraph10_requires_all_four_geographic_scopes :
    article16Paragraph10AllScopesPresent
      [.municipality, .constituentEntity, .russianFederation,
        .outsideRussianFederation] = true := by
  rfl

theorem article16Paragraph10_requires_gas_vybory
    (facts : Article16Paragraph10Facts)
    (hNoGAS : facts.usesGASVybory = false) :
    article16Paragraph10SnapshotComplies facts = false := by
  simp [article16Paragraph10SnapshotComplies, hNoGAS]


/-- Paragraph 11: the CEC-approved regulation governs all four listed processes. -/
structure Article16Paragraph11Facts where
  regulationApprovedByCentralElectionCommission : Bool
  registrationFollowsRegulation : Bool
  registeredPopulationCountFollowsRegulation : Bool
  registerFormationFollowsRegulation : Bool
  registerMaintenanceFollowsRegulation : Bool
  deriving Repr

def article16Paragraph11ProcedureComplies
    (facts : Article16Paragraph11Facts) : Bool :=
  facts.regulationApprovedByCentralElectionCommission &&
    facts.registrationFollowsRegulation &&
    facts.registeredPopulationCountFollowsRegulation &&
    facts.registerFormationFollowsRegulation &&
    facts.registerMaintenanceFollowsRegulation

theorem article16Paragraph11_requires_approval_by_central_election_commission
    (facts : Article16Paragraph11Facts)
    (hNotApproved :
      facts.regulationApprovedByCentralElectionCommission = false) :
    article16Paragraph11ProcedureComplies facts = false := by
  simp [article16Paragraph11ProcedureComplies, hNotApproved]


/-- Paragraph 12: the elector's and referendum participant's personal-data rights. -/
structure Article16Paragraph12Rights where
  isElectorOrReferendumParticipant : Bool
  unimpededAccessToDocumentedInformationAboutSelf : Bool
  accessIncludesMachineReadableInformation : Bool
  maySeekCorrectionForCompletenessAndAccuracy : Bool
  mayKnowWhoUsesOrUsedInformation : Bool
  mayKnowPurposesOfUse : Bool
  mayKnowWhoProvidedInformation : Bool
  mayKnowToWhomInformationWasProvided : Bool
  deriving Repr

def article16Paragraph12RightsPreserved
    (rights : Article16Paragraph12Rights) : Bool :=
  rights.isElectorOrReferendumParticipant &&
    rights.unimpededAccessToDocumentedInformationAboutSelf &&
    rights.accessIncludesMachineReadableInformation &&
    rights.maySeekCorrectionForCompletenessAndAccuracy &&
    rights.mayKnowWhoUsesOrUsedInformation &&
    rights.mayKnowPurposesOfUse &&
    rights.mayKnowWhoProvidedInformation &&
    rights.mayKnowToWhomInformationWasProvided

theorem article16Paragraph12_includes_machine_readable_information
    (rights : Article16Paragraph12Rights)
    (hNoMachineReadable :
      rights.accessIncludesMachineReadableInformation = false) :
    article16Paragraph12RightsPreserved rights = false := by
  simp [article16Paragraph12RightsPreserved, hNoMachineReadable]

theorem article16Paragraph12_includes_correction_and_transfer_transparency
    (rights : Article16Paragraph12Rights)
    (hNoCorrection :
      rights.maySeekCorrectionForCompletenessAndAccuracy = false) :
    article16Paragraph12RightsPreserved rights = false := by
  simp [article16Paragraph12RightsPreserved, hNoCorrection]

end RFElectionLaw
