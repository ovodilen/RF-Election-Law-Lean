import RFElectionLaw.Article61
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 61 of Federal Law 67-FZ.

The model covers free provision of the polling room, layout and secret
voting facilities, the information stand and each conditional disclosure,
candidate conviction/foreign-agent affiliation notices, referendum texts,
campaign-neutral information, large-print/Braille access, sample ballots,
the enlarged protocol, ballot-box/technical-device alternatives, visual
oversight and accessibility/assistance for voters with disabilities.

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/6f003f9ff8a1816de9d0fbc3ff263d7643e0b3ea/

The consolidated repository text remains a user-supplied HTTP copy without
TLS authentication. The model cannot verify actual room arrangements,
commission postings, accessibility, conviction or affiliation records.
Unknowns remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article61Semantics

open RFElectionLaw.Article19Semantics

def article61SemanticProvisionIds : List String :=
  [
    "article-61/paragraph-1",
    "article-61/paragraph-2",
    "article-61/paragraph-3",
    "article-61/paragraph-3.a",
    "article-61/paragraph-3.b",
    "article-61/paragraph-3.v",
    "article-61/paragraph-3.g",
    "article-61/paragraph-3.d",
    "article-61/paragraph-3.e",
    "article-61/paragraph-3.1",
    "article-61/paragraph-4",
    "article-61/paragraph-5",
    "article-61/paragraph-6",
    "article-61/paragraph-7",
    "article-61/paragraph-7.1",
    "article-61/paragraph-8",
    "article-61/paragraph-9",
    "article-61/paragraph-10",
    "article-61/paragraph-11",
    "article-61/paragraph-12"
  ]

theorem article61_semantic_inventory_matches_structural_coverage :
    article61SemanticProvisionIds = RFElectionLaw.article61Coverage.expectedProvisionIds := by
  decide

theorem article61_structural_coverage_is_valid :
    RFElectionLaw.article61Coverage.valid = true := by
  decide

def article61Version184Applies (electionAppointmentAfter29May2023 : Bool) : Bool :=
  electionAppointmentAfter29May2023

def article61Version99Applies (appointmentAfter15May2024 : Bool) : Bool :=
  appointmentAfter15May2024

/-! Paragraph 1: the polling premises must be provided to the precinct
commission free of charge by the head of local administration or, in
statutory special cases, by the responsible military, vessel, polar-station
or diplomatic official. -/

inductive Article61PollingRoomProvider where
  | headOfLocalAdministration
  | militaryUnitCommander
  | vesselCaptain
  | polarStationHead
  | diplomaticMissionHead
  | other
  deriving BEq, DecidableEq, Repr

def article61PollingRoomProviderIsAuthorised
    (provider : Article61PollingRoomProvider)
    (specialStatutoryCase : Bool) : Bool :=
  match provider, specialStatutoryCase with
  | .headOfLocalAdministration, _ => true
  | .militaryUnitCommander, true => true
  | .vesselCaptain, true => true
  | .polarStationHead, true => true
  | .diplomaticMissionHead, true => true
  | _, _ => false

def article61PollingRoomProvisionAssessment
    (roomMadeAvailable : Option Bool)
    (provider : Article61PollingRoomProvider)
    (specialStatutoryCase : Option Bool)
    (providedFreeOfCharge : Option Bool) : Assessment :=
  match roomMadeAvailable, specialStatutoryCase with
  | some false, _ => .violated
  | some true, some special =>
      allRequired
        [ some (article61PollingRoomProviderIsAuthorised provider special)
        , providedFreeOfCharge
        ]
  | _, _ => .unresolved

theorem article61_polling_room_is_free_and_provider_is_lawful :
    article61PollingRoomProviderIsAuthorised .headOfLocalAdministration false = true ∧
    article61PollingRoomProviderIsAuthorised .militaryUnitCommander true = true ∧
    article61PollingRoomProviderIsAuthorised .militaryUnitCommander false = false ∧
    article61PollingRoomProvisionAssessment (some true)
      .headOfLocalAdministration (some false) (some true) = .satisfied ∧
    article61PollingRoomProvisionAssessment (some true)
      .headOfLocalAdministration (some false) (some false) = .violated := by
  decide

/-! Paragraph 2: the room has a hall, illuminated secret-voting booths or
equivalent equipped places, writing materials other than pencils, and
observer/media places set according to CEC requirements. -/

structure Article61PollingRoomLayoutCase where
  roomAvailable : Option Bool
  hallAvailable : Option Bool
  secretVotingBoothsOrEquippedPlacesAvailable : Option Bool
  secretVotingPlacesHaveLighting : Option Bool
  writingMaterialsProvided : Option Bool
  pencilsProvidedAsWritingMaterials : Option Bool
  observerPlacesDeterminedUnderCecRequirements : Option Bool
  mediaRepresentativePlacesDeterminedUnderCecRequirements : Option Bool
  deriving Repr

def article61PollingRoomLayoutAssessment
    (facts : Article61PollingRoomLayoutCase) : Assessment :=
  match facts.roomAvailable with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.hallAvailable
        , facts.secretVotingBoothsOrEquippedPlacesAvailable
        , facts.secretVotingPlacesHaveLighting
        , facts.writingMaterialsProvided
        , negateFact facts.pencilsProvidedAsWritingMaterials
        , facts.observerPlacesDeterminedUnderCecRequirements
        , facts.mediaRepresentativePlacesDeterminedUnderCecRequirements
        ]
  | none => .unresolved

/-! Paragraph 3: the precinct commission displays information about all
candidates, lists and associations on the ballot, unless another federal
law provides otherwise. Subparagraphs (a), (b), (v), (d) and (e) are
conditional on the corresponding candidate/list facts. Subparagraph (g)
is repealed. -/

structure Article61InformationStandCase where
  informationStandEquipped : Option Bool
  candidatesOrListsOrAssociationsOnBallot : Option Bool
  differentFederalLawProvidesOtherwise : Option Bool
  baseInformationForAllBallotCandidatesListsAndAssociationsPresent : Option Bool
  biographiesAtLeastAsDetailedAsBallot : Option Bool
  associationNominationApplies : Option Bool
  associationNominationAndNameShown : Option Bool
  selfNominationApplies : Option Bool
  selfNominationWordShown : Option Bool
  incomePropertyDisclosureApplies : Option Bool
  incomePropertyInformationShownAtRequiredVolume : Option Bool
  inaccurateArticle33InformationExists : Option Bool
  inaccurateInformationDisclosureShown : Option Bool
  deriving Repr

def article61ConditionalRequirement
    (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

def article61InformationStandAssessment
    (facts : Article61InformationStandCase) : Assessment :=
  match facts.differentFederalLawProvidesOtherwise with
  | some true => .notApplicable
  | some false =>
      allRequired
        [ facts.informationStandEquipped
        , article61ConditionalRequirement facts.candidatesOrListsOrAssociationsOnBallot
            facts.baseInformationForAllBallotCandidatesListsAndAssociationsPresent
        , article61ConditionalRequirement facts.candidatesOrListsOrAssociationsOnBallot
            facts.biographiesAtLeastAsDetailedAsBallot
        , article61ConditionalRequirement facts.associationNominationApplies
            facts.associationNominationAndNameShown
        , article61ConditionalRequirement facts.selfNominationApplies
            facts.selfNominationWordShown
        , article61ConditionalRequirement facts.incomePropertyDisclosureApplies
            facts.incomePropertyInformationShownAtRequiredVolume
        , article61ConditionalRequirement facts.inaccurateArticle33InformationExists
            facts.inaccurateInformationDisclosureShown
        ]
  | none => .unresolved

theorem article61_information_stand_observes_conditional_candidate_facts :
    article61InformationStandAssessment
      { informationStandEquipped := some true
        candidatesOrListsOrAssociationsOnBallot := some true
        differentFederalLawProvidesOtherwise := some false
        baseInformationForAllBallotCandidatesListsAndAssociationsPresent := some true
        biographiesAtLeastAsDetailedAsBallot := some true
        associationNominationApplies := some true
        associationNominationAndNameShown := some true
        selfNominationApplies := some false
        selfNominationWordShown := none
        incomePropertyDisclosureApplies := some true
        incomePropertyInformationShownAtRequiredVolume := some true
        inaccurateArticle33InformationExists := some false
        inaccurateInformationDisclosureShown := none } = .satisfied ∧
    article61InformationStandAssessment
      { informationStandEquipped := some true
        candidatesOrListsOrAssociationsOnBallot := some true
        differentFederalLawProvidesOtherwise := some false
        baseInformationForAllBallotCandidatesListsAndAssociationsPresent := some true
        biographiesAtLeastAsDetailedAsBallot := some true
        associationNominationApplies := some true
        associationNominationAndNameShown := some false
        selfNominationApplies := some false
        selfNominationWordShown := none
        incomePropertyDisclosureApplies := some true
        incomePropertyInformationShownAtRequiredVolume := some true
        inaccurateArticle33InformationExists := some false
        inaccurateInformationDisclosureShown := none } = .violated ∧
    article61InformationStandAssessment
      { informationStandEquipped := some true
        candidatesOrListsOrAssociationsOnBallot := some true
        differentFederalLawProvidesOtherwise := some false
        baseInformationForAllBallotCandidatesListsAndAssociationsPresent := some true
        biographiesAtLeastAsDetailedAsBallot := some true
        associationNominationApplies := none
        associationNominationAndNameShown := some true
        selfNominationApplies := some false
        selfNominationWordShown := none
        incomePropertyDisclosureApplies := some true
        incomePropertyInformationShownAtRequiredVolume := some true
        inaccurateArticle33InformationExists := some false
        inaccurateInformationDisclosureShown := none } = .unresolved := by
  decide

/-! Paragraph 3.1: for an election of the highest official of a constituent
entity, the stand additionally carries the statutory information about
persons submitted by candidates for appointment as a senator. The
commission may also provide these materials directly to electors. -/

def article61SenatorCandidateInformationAssessment
    (electionOfHighestRegionalOfficial : Option Bool)
    (informationAboutSubmittedSenatorCandidatesShown : Option Bool) : Assessment :=
  match electionOfHighestRegionalOfficial with
  | some false => .notApplicable
  | some true => assessmentOf informationAboutSubmittedSenatorCandidatesShown
  | none => .unresolved

/-! Paragraph 4: conviction history and foreign-agent affiliation are
separate conditional disclosures for registered candidates, including
candidates in lists. -/

structure Article61CandidateDisclosureCase where
  isRegisteredCandidate : Option Bool
  candidateHadOrHasConviction : Option Bool
  convictionInformationShown : Option Bool
  convictionRemovedOrExpunged : Option Bool
  dateOfRemovalOrExpungementShown : Option Bool
  candidateAffiliatedWithForeignAgent : Option Bool
  affiliationInformationShown : Option Bool
  deriving Repr

def article61CandidateDisclosureAssessment
    (facts : Article61CandidateDisclosureCase) : Assessment :=
  match facts.isRegisteredCandidate with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ article61ConditionalRequirement facts.candidateHadOrHasConviction
            facts.convictionInformationShown
        , article61ConditionalRequirement facts.convictionRemovedOrExpunged
            facts.dateOfRemovalOrExpungementShown
        , article61ConditionalRequirement facts.candidateAffiliatedWithForeignAgent
            facts.affiliationInformationShown
        ]
  | none => .unresolved

def article61SenatorCandidateInformationDirectProvisionPermitted
    (electionOfHighestRegionalOfficial : Option Bool) : Assessment :=
  match electionOfHighestRegionalOfficial with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

theorem article61_direct_senator_candidate_materials_are_optional_not_mandatory :
    article61SenatorCandidateInformationDirectProvisionPermitted (some true) = .satisfied ∧
    article61SenatorCandidateInformationDirectProvisionPermitted (some false) = .notApplicable := by
  decide

theorem article61_conviction_and_foreign_agent_affiliation_disclosures_are_separate :
    article61CandidateDisclosureAssessment
      { isRegisteredCandidate := some true
        candidateHadOrHasConviction := some true
        convictionInformationShown := some true
        convictionRemovedOrExpunged := some true
        dateOfRemovalOrExpungementShown := some true
        candidateAffiliatedWithForeignAgent := some true
        affiliationInformationShown := some true } = .satisfied ∧
    article61CandidateDisclosureAssessment
      { isRegisteredCandidate := some true
        candidateHadOrHasConviction := some false
        convictionInformationShown := none
        convictionRemovedOrExpunged := none
        dateOfRemovalOrExpungementShown := none
        candidateAffiliatedWithForeignAgent := some true
        affiliationInformationShown := some false } = .violated := by
  decide

/-! Paragraph 6: at a referendum, the stand includes information materials
about the questions and the text of the normative act submitted to the
referendum. -/

def article61ReferendumInformationAssessment
    (referendumConducted : Option Bool)
    (materialsAboutQuestionsPresent : Option Bool)
    (submittedNormativeActTextPresent : Option Bool) : Assessment :=
  match referendumConducted with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ materialsAboutQuestionsPresent
        , submittedNormativeActTextPresent
        ]
  | none => .unresolved

/-! Paragraph 7: information-stand materials are not campaign material and
may not have signs of pre-election or referendum agitation. -/

def article61StandCampaignNeutralityAssessment
    (materialsOnStand : Option Bool)
    (containsSignsOfElectionOrReferendumAgitation : Option Bool) : Assessment :=
  match materialsOnStand with
  | some false => .notApplicable
  | some true => assessmentOf (negateFact containsSignsOfElectionOrReferendumAgitation)
  | none => .unresolved

/-! Paragraph 7.1: materials described in paragraphs 3, 4 and 6 are
provided in large print and/or Braille at stations designated by the
organising commission. -/

structure Article61AccessibleMaterialsCase where
  visuallyImpairedVotersOrReferendumParticipants : Option Bool
  stationDesignatedByCompetentCommission : Option Bool
  materialsFromParagraphs3And4And6Provided : Option Bool
  largePrintProvided : Option Bool
  brailleProvided : Option Bool
  deriving Repr

def article61AccessibleMaterialsAssessment
    (facts : Article61AccessibleMaterialsCase) : Assessment :=
  match facts.visuallyImpairedVotersOrReferendumParticipants with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.stationDesignatedByCompetentCommission
        , facts.materialsFromParagraphs3And4And6Provided
        , orFact facts.largePrintProvided facts.brailleProvided
        ]
  | none => .unresolved

theorem article61_visual_accessibility_accepts_large_print_or_braille :
    article61AccessibleMaterialsAssessment
      { visuallyImpairedVotersOrReferendumParticipants := some true
        stationDesignatedByCompetentCommission := some true
        materialsFromParagraphs3And4And6Provided := some true
        largePrintProvided := some true
        brailleProvided := some false } = .satisfied ∧
    article61AccessibleMaterialsAssessment
      { visuallyImpairedVotersOrReferendumParticipants := some true
        stationDesignatedByCompetentCommission := some true
        materialsFromParagraphs3And4And6Provided := some true
        largePrintProvided := some false
        brailleProvided := some false } = .violated ∧
    article61AccessibleMaterialsAssessment
      { visuallyImpairedVotersOrReferendumParticipants := some true
        stationDesignatedByCompetentCommission := some true
        materialsFromParagraphs3And4And6Provided := some true
        largePrintProvided := none
        brailleProvided := some true } = .satisfied := by
  decide

/-! Paragraph 8: election ballot samples omit the names of registered
candidates and participating associations; referendum ballot samples
display the available answer options. -/

structure Article61SampleBallotCase where
  electionHeld : Option Bool
  referendumHeld : Option Bool
  electionSamplesDisplayed : Option Bool
  electionSamplesContainRegisteredCandidateNames : Option Bool
  electionSamplesContainParticipatingAssociationNames : Option Bool
  referendumSamplesDisplayed : Option Bool
  referendumSamplesShowAnswerOptions : Option Bool
  deriving Repr

def article61SampleBallotAssessment
    (facts : Article61SampleBallotCase) : Assessment :=
  allRequired
    [ article61ConditionalRequirement facts.electionHeld
        (andFact facts.electionSamplesDisplayed
          (andFact (negateFact facts.electionSamplesContainRegisteredCandidateNames)
            (negateFact facts.electionSamplesContainParticipatingAssociationNames)))
    , article61ConditionalRequirement facts.referendumHeld
        (andFact facts.referendumSamplesDisplayed facts.referendumSamplesShowAnswerOptions)
    ]

/-! Paragraph 9: the enlarged protocol form is displayed before voting
starts, entries are added as results are established, and the form remains
visible to commission members and observers at a readable distance. -/

structure Article61EnlargedProtocolCase where
  enlargedProtocolFormDisplayed : Option Bool
  displayedBeforeVotingStarts : Option Bool
  entriesAddedAsResultsAreEstablished : Option Bool
  visibleToPrecinctCommissionMembers : Option Bool
  visibleToObservers : Option Bool
  distanceAllowsReadingInformation : Option Bool
  deriving Repr

def article61EnlargedProtocolAssessment
    (facts : Article61EnlargedProtocolCase) : Assessment :=
  allRequired
    [ facts.enlargedProtocolFormDisplayed
    , facts.displayedBeforeVotingStarts
    , facts.entriesAddedAsResultsAreEstablished
    , facts.visibleToPrecinctCommissionMembers
    , facts.visibleToObservers
    , facts.distanceAllowsReadingInformation
    ]

theorem article61_enlarged_protocol_is_preposted_and_visible :
    article61EnlargedProtocolAssessment
      { enlargedProtocolFormDisplayed := some true
        displayedBeforeVotingStarts := some true
        entriesAddedAsResultsAreEstablished := some true
        visibleToPrecinctCommissionMembers := some true
        visibleToObservers := some true
        distanceAllowsReadingInformation := some true } = .satisfied ∧
    article61EnlargedProtocolAssessment
      { enlargedProtocolFormDisplayed := some true
        displayedBeforeVotingStarts := some false
        entriesAddedAsResultsAreEstablished := some true
        visibleToPrecinctCommissionMembers := some true
        visibleToObservers := some true
        distanceAllowsReadingInformation := some true } = .violated := by
  decide

/-! Paragraph 10: a stationary box or permitted technical replacement is
used. Stationary boxes are transparent/translucent and follow CEC equipment
standards. For electronic voting, the relevant electronic voting complex
is used. -/

structure Article61BallotBoxCase where
  electronicVoting : Option Bool
  electronicVotingComplexUsed : Option Bool
  technicalVoteCountingDeviceUsedAsStationaryBox : Option Bool
  technicalDeviceMeetsCecStandards : Option Bool
  stationaryBallotBoxPlaced : Option Bool
  boxTransparentOrTranslucent : Option Bool
  boxMeetsCecTechnologyStandards : Option Bool
  deriving Repr

def article61BallotBoxAssessment
    (facts : Article61BallotBoxCase) : Assessment :=
  match facts.electronicVoting with
  | some true => assessmentOf facts.electronicVotingComplexUsed
  | some false =>
      match facts.technicalVoteCountingDeviceUsedAsStationaryBox,
            facts.stationaryBallotBoxPlaced with
      | some true, _ => assessmentOf facts.technicalDeviceMeetsCecStandards
      | some false, some true =>
          allRequired
            [ facts.boxTransparentOrTranslucent
            , facts.boxMeetsCecTechnologyStandards
            ]
      | some false, some false => .violated
      | _, _ => .unresolved
  | none => .unresolved

theorem article61_ballot_box_has_technical_and_electronic_alternatives :
    article61BallotBoxAssessment
      { electronicVoting := some false
        electronicVotingComplexUsed := none
        technicalVoteCountingDeviceUsedAsStationaryBox := some false
        technicalDeviceMeetsCecStandards := none
        stationaryBallotBoxPlaced := some true
        boxTransparentOrTranslucent := some true
        boxMeetsCecTechnologyStandards := some true } = .satisfied ∧
    article61BallotBoxAssessment
      { electronicVoting := some false
        electronicVotingComplexUsed := none
        technicalVoteCountingDeviceUsedAsStationaryBox := some false
        technicalDeviceMeetsCecStandards := none
        stationaryBallotBoxPlaced := some true
        boxTransparentOrTranslucent := some false
        boxMeetsCecTechnologyStandards := some true } = .violated ∧
    article61BallotBoxAssessment
      { electronicVoting := some true
        electronicVotingComplexUsed := some true
        technicalVoteCountingDeviceUsedAsStationaryBox := none
        technicalDeviceMeetsCecStandards := none
        stationaryBallotBoxPlaced := none
        boxTransparentOrTranslucent := none
        boxMeetsCecTechnologyStandards := none } = .satisfied := by
  decide

/-! Paragraph 11: issuance points, secret voting areas, ballot boxes and
counting devices (when used) remain simultaneously visible to precinct
commission members and observers. -/

structure Article61VisualOversightCase where
  ballotIssuancePlacesVisible : Option Bool
  secretVotingPlacesVisible : Option Bool
  ballotBoxesOrEquivalentDevicesVisible : Option Bool
  countingDevicesUsed : Option Bool
  countingDevicesVisible : Option Bool
  allRelevantAreasVisibleSimultaneously : Option Bool
  visibleToCommissionMembers : Option Bool
  visibleToObservers : Option Bool
  deriving Repr

def article61VisualOversightAssessment
    (facts : Article61VisualOversightCase) : Assessment :=
  allRequired
    [ facts.ballotIssuancePlacesVisible
    , facts.secretVotingPlacesVisible
    , facts.ballotBoxesOrEquivalentDevicesVisible
    , article61ConditionalRequirement facts.countingDevicesUsed
        facts.countingDevicesVisible
    , facts.allRelevantAreasVisibleSimultaneously
    , facts.visibleToCommissionMembers
    , facts.visibleToObservers
    ]

/-! Paragraph 12: people with disabilities must have barrier-free access
and the ability to vote; assistance is provided while preserving the
statutory requirements and their active voting rights. -/

structure Article61DisabilityAccessCase where
  voterOrReferendumParticipantWithDisability : Option Bool
  barrierFreeAccessProvided : Option Bool
  abilityToVoteProvided : Option Bool
  assistanceNeeded : Option Bool
  assistanceProvided : Option Bool
  assistanceCompliesWithStatutoryProcedure : Option Bool
  deriving Repr

def article61DisabilityAccessAssessment
    (facts : Article61DisabilityAccessCase) : Assessment :=
  match facts.voterOrReferendumParticipantWithDisability with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.barrierFreeAccessProvided
        , facts.abilityToVoteProvided
        , article61ConditionalRequirement facts.assistanceNeeded
            (andFact facts.assistanceProvided facts.assistanceCompliesWithStatutoryProcedure)
        ]
  | none => .unresolved

theorem article61_disability_access_and_assistance_are_checked :
    article61DisabilityAccessAssessment
      { voterOrReferendumParticipantWithDisability := some true
        barrierFreeAccessProvided := some true
        abilityToVoteProvided := some true
        assistanceNeeded := some true
        assistanceProvided := some true
        assistanceCompliesWithStatutoryProcedure := some true } = .satisfied ∧
    article61DisabilityAccessAssessment
      { voterOrReferendumParticipantWithDisability := some true
        barrierFreeAccessProvided := some false
        abilityToVoteProvided := some true
        assistanceNeeded := some true
        assistanceProvided := some true
        assistanceCompliesWithStatutoryProcedure := some true } = .violated ∧
    article61DisabilityAccessAssessment
      { voterOrReferendumParticipantWithDisability := some false
        barrierFreeAccessProvided := none
        abilityToVoteProvided := none
        assistanceNeeded := none
        assistanceProvided := none
        assistanceCompliesWithStatutoryProcedure := none } = .notApplicable := by
  decide

end RFElectionLaw.Article61Semantics
