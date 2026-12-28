import RFElectionLaw.Article16
import RFElectionLaw.Semantics.Assessment

/-!
Evidence-aware executable semantics for Article 16 of Federal Law No. 67-FZ.

The legacy Bool API in Article16.lean remains unchanged. This module adds
Option-valued evidence for registration, data exchange, snapshots and personal
data rights. An absent report/event is not a breach; an unknown event or fact
remains unresolved. Calendar and source authentication are external evidence.
-/

namespace RFElectionLaw.Article16Semantics

open RFElectionLaw.Semantics

abbrev Assessment := RFElectionLaw.Semantics.Assessment

/-! Article 16(1): every elector and referendum participant is subject to
registration. -/

def paragraph1Assessment
    (personIsElectorOrParticipant registered : Option Bool) : Assessment :=
  conditionalDuty personIsElectorOrParticipant registered

theorem article16_p1_unknown_person_status_stays_unresolved :
    paragraph1Assessment none (some false) = .unresolved := by
  rfl

theorem article16_p1_every_covered_person_must_be_registered :
    paragraph1Assessment (some true) (some false) = .violated := by
  rfl

/-! Article 16(2): municipal registration authority and territorial basis.
For a forced migrant the location fact is temporary stay; for other persons
it is residence. The federal-city alternative applies only when subject law
provides for it. -/

structure Paragraph2Evidence where
  isFederalCityTerritory : Option Bool
  subjectLawProvidesTerritorialExecutiveAuthority : Option Bool
  authority : Option Article16MunicipalRegistrationAuthority
  personWithinMunicipalRegistrationScope : Option Bool
  isForcedMigrant : Option Bool
  residenceWithinMunicipality : Option Bool
  temporaryStayWithinMunicipality : Option Bool
  factEstablishedByRegistrationAuthorityInformation : Option Bool
  deriving Repr

def paragraph2AuthorityMatches (facts : Paragraph2Evidence) : Option Bool :=
  match facts.authority with
  | none => none
  | some .localAdministrationHead =>
      orFact (negateFact facts.isFederalCityTerritory)
        (negateFact facts.subjectLawProvidesTerritorialExecutiveAuthority)
  | some .federalCityTerritorialExecutiveHead =>
      andFact facts.isFederalCityTerritory
        facts.subjectLawProvidesTerritorialExecutiveAuthority
  | some .other => some false

def paragraph2LocationBasis (facts : Paragraph2Evidence) : Option Bool :=
  match facts.isForcedMigrant with
  | some true => facts.temporaryStayWithinMunicipality
  | some false => facts.residenceWithinMunicipality
  | none =>
      match facts.residenceWithinMunicipality,
          facts.temporaryStayWithinMunicipality with
      | some true, some true => some true
      | some false, some false => some false
      | _, _ => none

def paragraph2Assessment (facts : Paragraph2Evidence) : Assessment :=
  conditionalDuty
    (andFact facts.personWithinMunicipalRegistrationScope
      (paragraph2LocationBasis facts))
    (andFact (paragraph2AuthorityMatches facts)
      facts.factEstablishedByRegistrationAuthorityInformation)

theorem article16_p2_unknown_forced_migrant_status_is_not_guessed :
    paragraph2Assessment
      { isFederalCityTerritory := some false
        subjectLawProvidesTerritorialExecutiveAuthority := some false
        authority := some .localAdministrationHead
        personWithinMunicipalRegistrationScope := some true
        isForcedMigrant := none
        residenceWithinMunicipality := some true
        temporaryStayWithinMunicipality := some false
        factEstablishedByRegistrationAuthorityInformation := some true } =
      .unresolved := by
  rfl

theorem article16_p2_unknown_authority_stays_unresolved :
    paragraph2Assessment
      { isFederalCityTerritory := some false
        subjectLawProvidesTerritorialExecutiveAuthority := some false
        authority := none
        personWithinMunicipalRegistrationScope := some true
        isForcedMigrant := some false
        residenceWithinMunicipality := some true
        temporaryStayWithinMunicipality := some false
        factEstablishedByRegistrationAuthorityInformation := some true } =
      .unresolved := by
  rfl

theorem article16_p2_known_other_authority_is_violated :
    paragraph2Assessment
      { isFederalCityTerritory := some false
        subjectLawProvidesTerritorialExecutiveAuthority := some false
        authority := some .other
        personWithinMunicipalRegistrationScope := some true
        isForcedMigrant := some false
        residenceWithinMunicipality := some true
        temporaryStayWithinMunicipality := some false
        factEstablishedByRegistrationAuthorityInformation := some true } =
      .violated := by
  rfl

theorem article16_p2_federal_city_alternative_requires_subject_law :
    paragraph2Assessment
      { isFederalCityTerritory := some true
        subjectLawProvidesTerritorialExecutiveAuthority := some false
        authority := some .federalCityTerritorialExecutiveHead
        personWithinMunicipalRegistrationScope := some true
        isForcedMigrant := some false
        residenceWithinMunicipality := some true
        temporaryStayWithinMunicipality := some false
        factEstablishedByRegistrationAuthorityInformation := some true } =
      .violated := by
  rfl

theorem article16_p2_not_resident_in_scope_is_not_applicable :
    paragraph2Assessment
      { isFederalCityTerritory := none
        subjectLawProvidesTerritorialExecutiveAuthority := none
        authority := some .localAdministrationHead
        personWithinMunicipalRegistrationScope := some false
        isForcedMigrant := none
        residenceWithinMunicipality := none
        temporaryStayWithinMunicipality := none
        factEstablishedByRegistrationAuthorityInformation := none } =
      .notApplicable := by
  rfl

/-! Article 16(3): the military-unit route is limited to the enumerated
categories residing within the unit and uses information from the unit service. -/

structure Paragraph3Evidence where
  belongsToEnumeratedMilitaryUnitCategory : Option Bool
  residenceWithinMilitaryUnit : Option Bool
  factEstablishedByMilitaryUnitServiceInformation : Option Bool
  deriving Repr

def paragraph3Assessment (facts : Paragraph3Evidence) : Assessment :=
  conditionalDuty
    (andFact facts.belongsToEnumeratedMilitaryUnitCategory
      facts.residenceWithinMilitaryUnit)
    facts.factEstablishedByMilitaryUnitServiceInformation

theorem article16_p3_unknown_unit_service_information_is_unresolved :
    paragraph3Assessment
      { belongsToEnumeratedMilitaryUnitCategory := some true
        residenceWithinMilitaryUnit := some true
        factEstablishedByMilitaryUnitServiceInformation := none } = .unresolved := by
  rfl

theorem article16_p3_outside_enumerated_category_is_not_applicable :
    paragraph3Assessment
      { belongsToEnumeratedMilitaryUnitCategory := some false
        residenceWithinMilitaryUnit := some true
        factEstablishedByMilitaryUnitServiceInformation := none } = .notApplicable := by
  rfl

/-! Article 16(4): consular registration applies to permanent residents abroad
and persons on long-term foreign business trips. -/

structure Paragraph4Evidence where
  permanentlyResidesAbroad : Option Bool
  onLongTermForeignBusinessTrip : Option Bool
  factEstablishedByDiplomaticOrConsularInstitution : Option Bool
  authorityIsHeadOfRelevantDiplomaticOrConsularInstitution : Option Bool
  deriving Repr

def paragraph4Assessment (facts : Paragraph4Evidence) : Assessment :=
  conditionalDuty
    (orFact facts.permanentlyResidesAbroad
      facts.onLongTermForeignBusinessTrip)
    (andFact facts.factEstablishedByDiplomaticOrConsularInstitution
      facts.authorityIsHeadOfRelevantDiplomaticOrConsularInstitution)

theorem article16_p4_unknown_abroad_category_stays_unresolved :
    paragraph4Assessment
      { permanentlyResidesAbroad := none
        onLongTermForeignBusinessTrip := none
        factEstablishedByDiplomaticOrConsularInstitution := some true
        authorityIsHeadOfRelevantDiplomaticOrConsularInstitution := some true } =
      .unresolved := by
  rfl

theorem article16_p4_neither_abroad_category_is_not_applicable :
    paragraph4Assessment
      { permanentlyResidesAbroad := some false
        onLongTermForeignBusinessTrip := some false
        factEstablishedByDiplomaticOrConsularInstitution := none
        authorityIsHeadOfRelevantDiplomaticOrConsularInstitution := none } =
      .notApplicable := by
  rfl

/-! Article 16(5): monthly reports for listed passport/residence events include
the statutory personal-data fields and are sent to one or both permitted
recipients. -/

structure Paragraph5PersonalDataEvidence where
  surname : Option Bool
  givenName : Option Bool
  patronymic : Option Bool
  dateOfBirth : Option Bool
  placeOfBirth : Option Bool
  sex : Option Bool
  citizenship : Option Bool
  residenceAddressOrTemporaryStayAddress : Option Bool
  identityDocumentKind : Option Bool
  identityDocumentSeries : Option Bool
  identityDocumentNumber : Option Bool
  issuingAuthorityNameOrCode : Option Bool
  documentIssueDate : Option Bool
  deriving Repr

def paragraph5PersonalDataComplete
    (data : Paragraph5PersonalDataEvidence) : Option Bool :=
  andFacts
    [ data.surname
    , data.givenName
    , data.patronymic
    , data.dateOfBirth
    , data.placeOfBirth
    , data.sex
    , data.citizenship
    , data.residenceAddressOrTemporaryStayAddress
    , data.identityDocumentKind
    , data.identityDocumentSeries
    , data.identityDocumentNumber
    , data.issuingAuthorityNameOrCode
    , data.documentIssueDate
    ]

structure Paragraph5Evidence where
  events : Option (List Article16Paragraph5Event)
  recipient : Option Article16Paragraph5Recipient
  submittedAtLeastOncePerMonth : Option Bool
  personalData : Paragraph5PersonalDataEvidence
  federalCitySubjectLawProvidesTerritorialExecutiveAuthority : Option Bool := none
  federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation : Option Bool := none
  deriving Repr

/-- The federal-city executive-authority route requires both statutory
designation by city law and the location link to the sending body. Missing
evidence remains unknown; ordinary local administration and CEC routes are
not burdened with federal-city-only conditions. -/
def paragraph5RecipientAllowed
    (recipient : Option Article16Paragraph5Recipient)
    (federalCitySubjectLawProvidesTerritorialExecutiveAuthority : Option Bool)
    (federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation :
      Option Bool) : Option Bool :=
  match recipient with
  | none => none
  | some .none => some false
  | some .federalCityTerritorialExecutiveAuthority
  | some .centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority =>
      andFact
        federalCitySubjectLawProvidesTerritorialExecutiveAuthority
        federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation
  | some _ => some true

def paragraph5Assessment (facts : Paragraph5Evidence) : Assessment :=
  match facts.events with
  | none => .unresolved
  | some [] => .notApplicable
  | some _ =>
      allRequired
        [ paragraph5RecipientAllowed facts.recipient
            facts.federalCitySubjectLawProvidesTerritorialExecutiveAuthority
            facts.federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation
        , facts.submittedAtLeastOncePerMonth
        , paragraph5PersonalDataComplete facts.personalData
        ]

theorem article16_p5_no_reportable_event_is_not_applicable :
    paragraph5Assessment
      { events := some []
        recipient := none
        submittedAtLeastOncePerMonth := none
        personalData :=
          { surname := none
            givenName := none
            patronymic := none
            dateOfBirth := none
            placeOfBirth := none
            sex := none
            citizenship := none
            residenceAddressOrTemporaryStayAddress := none
            identityDocumentKind := none
            identityDocumentSeries := none
            identityDocumentNumber := none
            issuingAuthorityNameOrCode := none
            documentIssueDate := none } } = .notApplicable := by
  rfl

theorem article16_p5_unknown_event_inventory_is_unresolved :
    paragraph5Assessment
      { events := none
        recipient := some .both
        submittedAtLeastOncePerMonth := some true
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .unresolved := by
  rfl

theorem article16_p5_known_missing_document_number_is_violated :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .centralElectionCommission
        submittedAtLeastOncePerMonth := some true
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some false
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .violated := by
  rfl

theorem article16_p5_city_recipient_without_subject_law_is_violated :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .federalCityTerritorialExecutiveAuthority
        submittedAtLeastOncePerMonth := some true
        federalCitySubjectLawProvidesTerritorialExecutiveAuthority := some false
        federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation := some true
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .violated := by
  rfl

theorem article16_p5_city_recipient_unknown_subject_law_stays_unresolved :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .federalCityTerritorialExecutiveAuthority
        submittedAtLeastOncePerMonth := some true
        federalCitySubjectLawProvidesTerritorialExecutiveAuthority := none
        federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation := some true
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .unresolved := by
  rfl

theorem article16_p5_city_recipient_wrong_location_is_violated :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority
        submittedAtLeastOncePerMonth := some true
        federalCitySubjectLawProvidesTerritorialExecutiveAuthority := some true
        federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation := some false
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .violated := by
  rfl

theorem article16_p5_city_recipient_unknown_location_stays_unresolved :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .federalCityTerritorialExecutiveAuthority
        submittedAtLeastOncePerMonth := some true
        federalCitySubjectLawProvidesTerritorialExecutiveAuthority := some true
        federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation := none
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .unresolved := by
  rfl

theorem article16_p5_city_recipient_with_law_and_matching_location_is_satisfied :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .centralElectionCommissionAndFederalCityTerritorialExecutiveAuthority
        submittedAtLeastOncePerMonth := some true
        federalCitySubjectLawProvidesTerritorialExecutiveAuthority := some true
        federalCityTerritorialExecutiveAuthorityMatchesSendingOrganLocation := some true
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .satisfied := by
  rfl

theorem article16_p5_ordinary_local_authority_needs_no_city_conditions :
    paragraph5Assessment
      { events := some [.passportIssued]
        recipient := some .localAuthority
        submittedAtLeastOncePerMonth := some true
        personalData :=
          { surname := some true
            givenName := some true
            patronymic := some true
            dateOfBirth := some true
            placeOfBirth := some true
            sex := some true
            citizenship := some true
            residenceAddressOrTemporaryStayAddress := some true
            identityDocumentKind := some true
            identityDocumentSeries := some true
            identityDocumentNumber := some true
            issuingAuthorityNameOrCode := some true
            documentIssueDate := some true } } = .satisfied := by
  rfl

/-! Article 16(6): relevant civil-status data is registered and processed by
the competent authority under Federal Law No. 143-FZ. -/

structure Paragraph6Evidence where
  relevantDeathRegistrationOrCorrectionEvent : Option Bool
  authorityIsCompetentMunicipalOrFederalCityAuthority : Option Bool
  informationComesFromUnifiedStateCivilStatusRegister : Option Bool
  followsFederalLaw143Procedure : Option Bool
  deriving Repr

def paragraph6Assessment (facts : Paragraph6Evidence) : Assessment :=
  conditionalDuty facts.relevantDeathRegistrationOrCorrectionEvent
    (andFacts
      [ facts.authorityIsCompetentMunicipalOrFederalCityAuthority
      , facts.informationComesFromUnifiedStateCivilStatusRegister
      , facts.followsFederalLaw143Procedure
      ])

theorem article16_p6_unrelated_event_is_not_applicable :
    paragraph6Assessment
      { relevantDeathRegistrationOrCorrectionEvent := some false
        authorityIsCompetentMunicipalOrFederalCityAuthority := none
        informationComesFromUnifiedStateCivilStatusRegister := none
        followsFederalLaw143Procedure := none } = .notApplicable := by
  rfl

theorem article16_p6_unknown_civil_status_event_is_unresolved :
    paragraph6Assessment
      { relevantDeathRegistrationOrCorrectionEvent := none
        authorityIsCompetentMunicipalOrFederalCityAuthority := some true
        informationComesFromUnifiedStateCivilStatusRegister := some true
        followsFederalLaw143Procedure := some true } = .unresolved := by
  rfl

/-! Article 16(7): quarterly reporting for military/penitentiary events. -/

structure Paragraph7Evidence where
  events : Option (List Article16Paragraph7Event)
  sentToCompetentLocalAuthorityByResidence : Option Bool
  submittedAtLeastOnceEveryThreeMonths : Option Bool
  deriving Repr

def paragraph7Assessment (facts : Paragraph7Evidence) : Assessment :=
  match facts.events with
  | none => .unresolved
  | some [] => .notApplicable
  | some _ =>
      allRequired
        [ facts.sentToCompetentLocalAuthorityByResidence
        , facts.submittedAtLeastOnceEveryThreeMonths
        ]

theorem article16_p7_unknown_military_event_list_is_unresolved :
    paragraph7Assessment
      { events := none
        sentToCompetentLocalAuthorityByResidence := some true
        submittedAtLeastOnceEveryThreeMonths := some true } = .unresolved := by
  rfl

theorem article16_p7_no_reportable_military_event_is_not_applicable :
    paragraph7Assessment
      { events := some []
        sentToCompetentLocalAuthorityByResidence := none
        submittedAtLeastOnceEveryThreeMonths := none } = .notApplicable := by
  rfl

/-! Article 16(8): qualifying court decisions on legal capacity must be
reported to the competent local authority by place of residence. -/

structure Paragraph8Evidence where
  relevantCourtDecisionExists : Option Bool
  decisionWasMadeByCourt : Option Bool
  reportedToCompetentLocalAuthorityByResidence : Option Bool
  deriving Repr

def paragraph8Assessment (facts : Paragraph8Evidence) : Assessment :=
  conditionalDuty facts.relevantCourtDecisionExists
    (andFact facts.decisionWasMadeByCourt
      facts.reportedToCompetentLocalAuthorityByResidence)

theorem article16_p8_absent_relevant_court_decision_is_not_applicable :
    paragraph8Assessment
      { relevantCourtDecisionExists := some false
        decisionWasMadeByCourt := none
        reportedToCompetentLocalAuthorityByResidence := none } = .notApplicable := by
  rfl

theorem article16_p8_unknown_court_decision_stays_unresolved :
    paragraph8Assessment
      { relevantCourtDecisionExists := none
        decisionWasMadeByCourt := some true
        reportedToCompetentLocalAuthorityByResidence := some true } = .unresolved := by
  rfl

/-! Article 16(9): monthly transfers from municipal authorities to the
constituent-entity election commission for register formation/maintenance. -/

structure Paragraph9Evidence where
  informationKinds : Option (List Article16Paragraph9InformationKind)
  senderIsCompetentMunicipalOrFederalCityAuthority : Option Bool
  sentToSubjectElectionCommission : Option Bool
  submittedAtLeastOncePerMonth : Option Bool
  purposeIsFormationOrMaintenanceOfRegister : Option Bool
  deriving Repr

def paragraph9Assessment (facts : Paragraph9Evidence) : Assessment :=
  match facts.informationKinds with
  | none => .unresolved
  | some [] => .notApplicable
  | some _ =>
      allRequired
        [ facts.senderIsCompetentMunicipalOrFederalCityAuthority
        , facts.sentToSubjectElectionCommission
        , facts.submittedAtLeastOncePerMonth
        , facts.purposeIsFormationOrMaintenanceOfRegister
        ]

theorem article16_p9_no_information_from_paragraphs5_to8_is_not_applicable :
    paragraph9Assessment
      { informationKinds := some []
        senderIsCompetentMunicipalOrFederalCityAuthority := none
        sentToSubjectElectionCommission := none
        submittedAtLeastOncePerMonth := none
        purposeIsFormationOrMaintenanceOfRegister := none } = .notApplicable := by
  rfl

theorem article16_p9_unknown_information_inventory_is_unresolved :
    paragraph9Assessment
      { informationKinds := none
        senderIsCompetentMunicipalOrFederalCityAuthority := some true
        sentToSubjectElectionCommission := some true
        submittedAtLeastOncePerMonth := some true
        purposeIsFormationOrMaintenanceOfRegister := some true } = .unresolved := by
  rfl

/-! Article 16(9.1): the CEC establishes the transfer procedure in
coordination with the federal executive authority for interior policy. -/

def paragraph9_1Assessment
    (procedureEstablishedByCentralElectionCommission
      agreedWithFederalExecutiveInteriorPolicyAuthority : Option Bool) :
    Assessment :=
  allRequired
    [ procedureEstablishedByCentralElectionCommission
    , agreedWithFederalExecutiveInteriorPolicyAuthority
    ]

theorem article16_p9_1_unknown_coordination_stays_unresolved :
    paragraph9_1Assessment (some true) none = .unresolved := by
  rfl

/-! Article 16(10): snapshots for 1 January and 1 July include all four
territorial scopes and are maintained using GAS "Vybory". -/

structure Paragraph10Evidence where
  snapshotDate : Option Article16SnapshotDate
  recordedScopes : Option (List Article16PopulationScope)
  usesGASVybory : Option Bool
  deriving Repr

def paragraph10ScopesPresent
    (scopes : List Article16PopulationScope) : Bool :=
  scopes.contains .municipality &&
    scopes.contains .constituentEntity &&
    scopes.contains .russianFederation &&
    scopes.contains .outsideRussianFederation

def paragraph10Assessment (facts : Paragraph10Evidence) : Assessment :=
  match facts.snapshotDate, facts.recordedScopes with
  | none, _ | _, none => .unresolved
  | some _, some scopes =>
      allRequired
        [ some (paragraph10ScopesPresent scopes)
        , facts.usesGASVybory
        ]

theorem article16_p10_unknown_snapshot_date_is_unresolved :
    paragraph10Assessment
      { snapshotDate := none
        recordedScopes := some
          [.municipality, .constituentEntity, .russianFederation,
            .outsideRussianFederation]
        usesGASVybory := some true } = .unresolved := by
  rfl

theorem article16_p10_missing_geographic_scope_is_violated :
    paragraph10Assessment
      { snapshotDate := some .januaryFirst
        recordedScopes := some [.municipality, .constituentEntity,
          .russianFederation]
        usesGASVybory := some true } = .violated := by
  rfl

theorem article16_p10_unknown_gas_use_is_unresolved :
    paragraph10Assessment
      { snapshotDate := some .julyFirst
        recordedScopes := some
          [.municipality, .constituentEntity, .russianFederation,
            .outsideRussianFederation]
        usesGASVybory := none } = .unresolved := by
  rfl

/-! Article 16(11): registration, registered-population counting, register
formation and maintenance follow the regulation approved by the CEC. -/

def paragraph11Assessment
    (regulationApprovedByCentralElectionCommission
      registrationFollowsRegulation
      registeredPopulationCountFollowsRegulation
      registerFormationFollowsRegulation
      registerMaintenanceFollowsRegulation : Option Bool) : Assessment :=
  allRequired
    [ regulationApprovedByCentralElectionCommission
    , registrationFollowsRegulation
    , registeredPopulationCountFollowsRegulation
    , registerFormationFollowsRegulation
    , registerMaintenanceFollowsRegulation
    ]

theorem article16_p11_unknown_register_maintenance_stays_unresolved :
    paragraph11Assessment (some true) (some true) (some true) (some true) none =
      .unresolved := by
  rfl

/-! Article 16(12): the statutory data-access, correction and transparency
rights apply to every elector and referendum participant. -/

structure Paragraph12Evidence where
  isElectorOrReferendumParticipant : Option Bool
  unimpededAccessToDocumentedInformationAboutSelf : Option Bool
  accessIncludesMachineReadableInformation : Option Bool
  maySeekCorrectionForCompletenessAndAccuracy : Option Bool
  mayKnowWhoUsesOrUsedInformation : Option Bool
  mayKnowPurposesOfUse : Option Bool
  mayKnowWhoProvidedInformation : Option Bool
  mayKnowToWhomInformationWasProvided : Option Bool
  deriving Repr

def paragraph12Assessment (facts : Paragraph12Evidence) : Assessment :=
  conditionalDuty facts.isElectorOrReferendumParticipant
    (assessmentAsRequiredFact
      (allRequired
        [ facts.unimpededAccessToDocumentedInformationAboutSelf
        , facts.accessIncludesMachineReadableInformation
        , facts.maySeekCorrectionForCompletenessAndAccuracy
        , facts.mayKnowWhoUsesOrUsedInformation
        , facts.mayKnowPurposesOfUse
        , facts.mayKnowWhoProvidedInformation
        , facts.mayKnowToWhomInformationWasProvided
        ]))

theorem article16_p12_ineligible_person_is_not_applicable :
    paragraph12Assessment
      { isElectorOrReferendumParticipant := some false
        unimpededAccessToDocumentedInformationAboutSelf := none
        accessIncludesMachineReadableInformation := none
        maySeekCorrectionForCompletenessAndAccuracy := none
        mayKnowWhoUsesOrUsedInformation := none
        mayKnowPurposesOfUse := none
        mayKnowWhoProvidedInformation := none
        mayKnowToWhomInformationWasProvided := none } = .notApplicable := by
  rfl

theorem article16_p12_unknown_person_status_is_not_assumed :
    paragraph12Assessment
      { isElectorOrReferendumParticipant := none
        unimpededAccessToDocumentedInformationAboutSelf := some true
        accessIncludesMachineReadableInformation := some true
        maySeekCorrectionForCompletenessAndAccuracy := some true
        mayKnowWhoUsesOrUsedInformation := some true
        mayKnowPurposesOfUse := some true
        mayKnowWhoProvidedInformation := some true
        mayKnowToWhomInformationWasProvided := some true } = .unresolved := by
  rfl

theorem article16_p12_missing_machine_readable_access_is_violated :
    paragraph12Assessment
      { isElectorOrReferendumParticipant := some true
        unimpededAccessToDocumentedInformationAboutSelf := some true
        accessIncludesMachineReadableInformation := some false
        maySeekCorrectionForCompletenessAndAccuracy := some true
        mayKnowWhoUsesOrUsedInformation := some true
        mayKnowPurposesOfUse := some true
        mayKnowWhoProvidedInformation := some true
        mayKnowToWhomInformationWasProvided := some true } = .violated := by
  rfl

end RFElectionLaw.Article16Semantics
