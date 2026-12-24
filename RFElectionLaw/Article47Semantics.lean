import RFElectionLaw.Article47
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 47 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/91b9a666aef3be7afb60b24345825f0a2a0d9cf7/

The definitions of state and municipal media are disjunctive: founder,
budget-funding and public-ownership facts are alternative qualifying
grounds. Territory classes use the exact statutory boundary "half or more"
versus "less than half"; the denominator is an explicit input, not a
hard-coded current number of Russian subjects.

The archived source is a user-supplied HTTP copy without TLS authentication.
Public funding, ownership, founding, media registration, license, territory
and commission/agency actions are inputs, not authenticated by Lean.
This module does not update data/coverage.json.
-/

namespace RFElectionLaw.Article47Semantics

open RFElectionLaw.Article19Semantics

def article47SemanticProvisionIds : List String :=
  [ "article-47/paragraph-1"
  , "article-47/paragraph-2"
  , "article-47/paragraph-3"
  , "article-47/paragraph-4"
  , "article-47/paragraph-5"
  , "article-47/paragraph-5.a"
  , "article-47/paragraph-5.b"
  , "article-47/paragraph-5.v"
  , "article-47/paragraph-5.g"
  , "article-47/paragraph-6"
  , "article-47/paragraph-7"
  , "article-47/paragraph-8"
  , "article-47/paragraph-8.a"
  , "article-47/paragraph-8.a.1"
  , "article-47/paragraph-8.b"
  , "article-47/paragraph-8.v"
  , "article-47/paragraph-8.g"
  , "article-47/paragraph-8.d"
  , "article-47/paragraph-8.e"
  , "article-47/paragraph-8.zh"
  , "article-47/paragraph-9"
  , "article-47/paragraph-10"
  , "article-47/paragraph-11"
  ]

theorem article47_semantic_inventory_matches_structural_coverage :
    article47SemanticProvisionIds = RFElectionLaw.article47Coverage.expectedProvisionIds := by
  decide

theorem article47_structural_coverage_is_valid :
    RFElectionLaw.article47Coverage.valid = true := by
  decide

/-! Paragraph 1: the statutory sources of election/referendum information
include state, municipal and non-state broadcasters and periodicals. -/

inductive Article47MediaOwnershipClass where
  | state
  | municipal
  | nonState
  deriving BEq, DecidableEq, Repr

inductive Article47MediaForm where
  | broadcastingOrganization
  | periodicPrintEdition
  deriving BEq, DecidableEq, Repr

def article47InformationSupportSourceClass : Article47MediaOwnershipClass → Bool
  | .state => true
  | .municipal => true
  | .nonState => true

theorem article47_paragraph_1_three_media_ownership_classes :
    article47InformationSupportSourceClass .state = true ∧
    article47InformationSupportSourceClass .municipal = true ∧
    article47InformationSupportSourceClass .nonState = true := by
  decide

/-! Paragraphs 2-4: state and municipal status are based on any one of
three independent criteria. The negative "non-state" classification is
available only after both state and municipal criteria are affirmatively
ruled out. -/

structure Article47PublicMediaCriteria where
  publicAuthorityIsFounderOrCoFounder : Option Bool
  budgetFundingInPrecedingYear : Option Bool
  publicOwnershipShareOnAppointmentDate : Option Bool
  deriving Repr

def article47PublicMediaCriteriaAssessment
    (facts : Article47PublicMediaCriteria) : Assessment :=
  anyGround
    [ facts.publicAuthorityIsFounderOrCoFounder
    , facts.budgetFundingInPrecedingYear
    , facts.publicOwnershipShareOnAppointmentDate
    ]

structure Article47OwnershipClassificationFacts where
  stateCriteria : Article47PublicMediaCriteria
  municipalCriteria : Article47PublicMediaCriteria
  deriving Repr

def article47MediaOwnershipClassification
    (facts : Article47OwnershipClassificationFacts) : Option Article47MediaOwnershipClass :=
  match article47PublicMediaCriteriaAssessment facts.stateCriteria,
        article47PublicMediaCriteriaAssessment facts.municipalCriteria with
  | .satisfied, .violated => some .state
  | .violated, .satisfied => some .municipal
  | .violated, .violated => some .nonState
  | _, _ => none

theorem article47_paragraphs_2_to_4_disjunctive_public_media_definitions :
    article47PublicMediaCriteriaAssessment
      { publicAuthorityIsFounderOrCoFounder := some true
        budgetFundingInPrecedingYear := some false
        publicOwnershipShareOnAppointmentDate := some false } = .satisfied ∧
    article47PublicMediaCriteriaAssessment
      { publicAuthorityIsFounderOrCoFounder := some false
        budgetFundingInPrecedingYear := some true
        publicOwnershipShareOnAppointmentDate := some false } = .satisfied ∧
    article47PublicMediaCriteriaAssessment
      { publicAuthorityIsFounderOrCoFounder := some false
        budgetFundingInPrecedingYear := some false
        publicOwnershipShareOnAppointmentDate := some true } = .satisfied ∧
    article47MediaOwnershipClassification
      { stateCriteria :=
          { publicAuthorityIsFounderOrCoFounder := some false
            budgetFundingInPrecedingYear := some false
            publicOwnershipShareOnAppointmentDate := some false }
        municipalCriteria :=
          { publicAuthorityIsFounderOrCoFounder := some true
            budgetFundingInPrecedingYear := some false
            publicOwnershipShareOnAppointmentDate := some false } } = some .municipal ∧
    article47MediaOwnershipClassification
      { stateCriteria :=
          { publicAuthorityIsFounderOrCoFounder := some false
            budgetFundingInPrecedingYear := some false
            publicOwnershipShareOnAppointmentDate := some false }
        municipalCriteria :=
          { publicAuthorityIsFounderOrCoFounder := some false
            budgetFundingInPrecedingYear := some false
            publicOwnershipShareOnAppointmentDate := some false } } = some .nonState ∧
    article47MediaOwnershipClassification
      { stateCriteria :=
          { publicAuthorityIsFounderOrCoFounder := some true
            budgetFundingInPrecedingYear := some false
            publicOwnershipShareOnAppointmentDate := some false }
        municipalCriteria :=
          { publicAuthorityIsFounderOrCoFounder := some true
            budgetFundingInPrecedingYear := some false
            publicOwnershipShareOnAppointmentDate := some false } } = none := by
  decide

/-! Paragraph 5 and subparagraphs (a)-(d): a territory is all-Russian
when it covers at least half the constituent entities; regional is strictly
less than half. Broadcasters may qualify by licensed coverage or by
contractual distribution. A subdivision of an all-Russian broadcaster is
also a regional broadcaster. Print coverage is determined by the
registration territory. -/

def article47AtLeastHalfSubjects (coveredSubjects totalSubjects : Nat) : Bool :=
  totalSubjects > 0 && decide (2 * coveredSubjects ≥ totalSubjects)

def article47LessThanHalfSubjects (coveredSubjects totalSubjects : Nat) : Bool :=
  totalSubjects > 0 && decide (2 * coveredSubjects < totalSubjects)

def article47AllRussianBroadcasterAssessment
    (licensedCoverageSubjects contractualDistributionSubjects totalSubjects : Nat) : Assessment :=
  assessmentOf (some
    (article47AtLeastHalfSubjects licensedCoverageSubjects totalSubjects ||
     article47AtLeastHalfSubjects contractualDistributionSubjects totalSubjects))

def article47RegionalBroadcasterAssessment
    (licensedCoverageSubjects totalSubjects : Nat)
    (subdivisionOfAllRussianBroadcaster : Option Bool) : Assessment :=
  if article47LessThanHalfSubjects licensedCoverageSubjects totalSubjects then
    .satisfied
  else
    match subdivisionOfAllRussianBroadcaster with
    | some true => .satisfied
    | some false => .violated
    | none => .unresolved

def article47AllRussianPrintEditionAssessment
    (registeredCoverageSubjects totalSubjects : Nat) : Assessment :=
  assessmentOf (some (article47AtLeastHalfSubjects registeredCoverageSubjects totalSubjects))

def article47RegionalPrintEditionAssessment
    (registeredCoverageSubjects totalSubjects : Nat) : Assessment :=
  assessmentOf (some (article47LessThanHalfSubjects registeredCoverageSubjects totalSubjects))

theorem article47_paragraph_5_half_subject_boundary_is_exact :
    article47AtLeastHalfSubjects 45 89 = true ∧
    article47AtLeastHalfSubjects 44 89 = false ∧
    article47LessThanHalfSubjects 44 89 = true ∧
    article47AtLeastHalfSubjects 45 90 = true ∧
    article47LessThanHalfSubjects 44 90 = true ∧
    article47AllRussianBroadcasterAssessment 44 89 89 = .satisfied ∧
    article47AllRussianBroadcasterAssessment 44 0 89 = .violated ∧
    article47RegionalBroadcasterAssessment 44 89 (some false) = .satisfied ∧
    article47RegionalBroadcasterAssessment 45 89 (some false) = .violated ∧
    article47RegionalBroadcasterAssessment 45 89 (some true) = .satisfied ∧
    article47RegionalBroadcasterAssessment 44 89 none = .satisfied ∧
    article47AllRussianPrintEditionAssessment 45 90 = .satisfied ∧
    article47RegionalPrintEditionAssessment 44 90 = .satisfied := by
  decide

/-! Paragraph 6: official-only periodicals established by public bodies
may not publish agitation or editorial material covering candidates,
electoral associations or referendum initiative groups. -/

def article47OfficialOnlyPublicationAssessment
    (periodicalEstablishedExclusivelyForOfficialMaterials : Option Bool)
    (publicationIsAgitationOrEditorialCoverageOfParticipant : Option Bool)
    (suchMaterialPublished : Option Bool) : Assessment :=
  match periodicalEstablishedExclusivelyForOfficialMaterials,
        publicationIsAgitationOrEditorialCoverageOfParticipant, suchMaterialPublished with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .satisfied
  | some true, some true, some true => .violated
  | some true, some true, some false => .satisfied
  | _, _, _ => .unresolved

theorem article47_paragraph_6_official_only_periodicals_cannot_publish_campaign_or_editorial_material :
    article47OfficialOnlyPublicationAssessment (some true) (some true) (some true) = .violated ∧
    article47OfficialOnlyPublicationAssessment (some true) (some true) (some false) = .satisfied ∧
    article47OfficialOnlyPublicationAssessment (some true) (some false) (some true) = .satisfied ∧
    article47OfficialOnlyPublicationAssessment (some false) (some true) (some true) = .notApplicable ∧
    article47OfficialOnlyPublicationAssessment (some true) none (some true) = .unresolved := by
  decide

/-! Paragraph 7: depending on the election level, the organizing or
statutorily authorized lower commission publishes the appropriate media
list no later than day 15 after official publication of the appointment
decision. -/

inductive Article47ElectionLevel where
  | federal
  | subject
  | municipal
  deriving BEq, DecidableEq, Repr

structure Article47CommissionListPublicationCase where
  level : Article47ElectionLevel
  daysAfterAppointmentDecisionPublished : Option Nat
  publishedByOrganizingOrAuthorizedLowerCommission : Option Bool
  correctMediaScopeIncluded : Option Bool
  deriving Repr

def article47CommissionListPublicationAssessment
    (facts : Article47CommissionListPublicationCase) : Assessment :=
  allRequired
    [ Option.map (fun days => days ≤ 15) facts.daysAfterAppointmentDecisionPublished
    , facts.publishedByOrganizingOrAuthorizedLowerCommission
    , facts.correctMediaScopeIncluded
    ]

theorem article47_paragraph_7_commission_publishes_correct_list_within_fifteen_days :
    article47CommissionListPublicationAssessment
      { level := .federal
        daysAfterAppointmentDecisionPublished := some 15
        publishedByOrganizingOrAuthorizedLowerCommission := some true
        correctMediaScopeIncluded := some true } = .satisfied ∧
    article47CommissionListPublicationAssessment
      { level := .subject
        daysAfterAppointmentDecisionPublished := some 16
        publishedByOrganizingOrAuthorizedLowerCommission := some true
        correctMediaScopeIncluded := some true } = .violated ∧
    article47CommissionListPublicationAssessment
      { level := .municipal
        daysAfterAppointmentDecisionPublished := some 10
        publishedByOrganizingOrAuthorizedLowerCommission := some true
        correctMediaScopeIncluded := some false } = .violated := by
  decide

/-! Paragraph 8: the media list must be submitted to the relevant commission
within ten days and include each mandatory metadata field. Budget and
public-ownership details are conditional on the corresponding facts existing. -/

structure Article47MediaListEntryCase where
  daysAfterAppointmentDecisionPublished : Option Nat
  mediaForm : Article47MediaForm
  listSubmittedToRelevantCommission : Option Bool
  organizationAndMediaNameIncluded : Option Bool
  distributionFormAndTerritoryIncluded : Option Bool
  registrationNumberAndDateIncluded : Option Bool
  legalAddressIncluded : Option Bool
  foundersIncluded : Option Bool
  budgetFundingExisted : Option Bool
  budgetFundingKindAndAmountIncluded : Option Bool
  publicOwnershipShareExisted : Option Bool
  publicOwnershipShareIncluded : Option Bool
  printPeriodicityIncluded : Option Bool
  specializationStatusIncluded : Option Bool
  deriving Repr

def article47ConditionalMetadata
    (factExists metadataIncluded : Option Bool) : Option Bool :=
  match factExists with
  | some false => some true
  | some true => metadataIncluded
  | none => none

def article47MediaListEntryAssessment
    (facts : Article47MediaListEntryCase) : Assessment :=
  allRequired
    [ Option.map (fun days => days ≤ 10) facts.daysAfterAppointmentDecisionPublished
    , facts.listSubmittedToRelevantCommission
    , facts.organizationAndMediaNameIncluded
    , facts.distributionFormAndTerritoryIncluded
    , facts.registrationNumberAndDateIncluded
    , facts.legalAddressIncluded
    , facts.foundersIncluded
    , article47ConditionalMetadata facts.budgetFundingExisted facts.budgetFundingKindAndAmountIncluded
    , article47ConditionalMetadata facts.publicOwnershipShareExisted facts.publicOwnershipShareIncluded
    , if facts.mediaForm == .periodicPrintEdition then
        facts.printPeriodicityIncluded
      else
        some true
    , facts.specializationStatusIncluded
    ]

theorem article47_paragraph_8_media_list_deadline_and_conditional_metadata :
    article47MediaListEntryAssessment
      { daysAfterAppointmentDecisionPublished := some 10
        mediaForm := .periodicPrintEdition
        listSubmittedToRelevantCommission := some true
        organizationAndMediaNameIncluded := some true
        distributionFormAndTerritoryIncluded := some true
        registrationNumberAndDateIncluded := some true
        legalAddressIncluded := some true
        foundersIncluded := some true
        budgetFundingExisted := some false
        budgetFundingKindAndAmountIncluded := none
        publicOwnershipShareExisted := some false
        publicOwnershipShareIncluded := none
        printPeriodicityIncluded := some true
        specializationStatusIncluded := some true } = .satisfied ∧
    article47MediaListEntryAssessment
      { daysAfterAppointmentDecisionPublished := some 11
        mediaForm := .periodicPrintEdition
        listSubmittedToRelevantCommission := some true
        organizationAndMediaNameIncluded := some true
        distributionFormAndTerritoryIncluded := some true
        registrationNumberAndDateIncluded := some true
        legalAddressIncluded := some true
        foundersIncluded := some true
        budgetFundingExisted := some false
        budgetFundingKindAndAmountIncluded := none
        publicOwnershipShareExisted := some false
        publicOwnershipShareIncluded := none
        printPeriodicityIncluded := some true
        specializationStatusIncluded := some true } = .violated ∧
    article47MediaListEntryAssessment
      { daysAfterAppointmentDecisionPublished := some 9
        mediaForm := .periodicPrintEdition
        listSubmittedToRelevantCommission := some true
        organizationAndMediaNameIncluded := some true
        distributionFormAndTerritoryIncluded := some true
        registrationNumberAndDateIncluded := some true
        legalAddressIncluded := some true
        foundersIncluded := some true
        budgetFundingExisted := some true
        budgetFundingKindAndAmountIncluded := none
        publicOwnershipShareExisted := some false
        publicOwnershipShareIncluded := none
        printPeriodicityIncluded := some true
        specializationStatusIncluded := some true } = .unresolved := by
  decide

/-! Paragraphs 9-11: federal, regional and municipal authorities have
separate list-submission obligations, each due within five days and only
for the election/referendum types enumerated by the corresponding paragraph. -/

inductive Article47AppointmentContext where
  | federalElection
  | subjectElection
  | subjectReferendum
  | municipalElection
  | localReferendum
  deriving BEq, DecidableEq, Repr

def article47Paragraph9FederalAgencyDutyAssessment
    (context : Article47AppointmentContext)
    (daysAfterAppointmentDecisionPublished : Option Nat)
    (federalBudgetFundedMediaListSubmitted : Option Bool)
    (federalBudgetFundingExisted : Option Bool)
    (kindAndAmountOfFederalFundingIncluded : Option Bool) : Assessment :=
  match context with
  | .federalElection =>
      allRequired
        [ Option.map (fun days => days ≤ 5) daysAfterAppointmentDecisionPublished
        , federalBudgetFundedMediaListSubmitted
        , article47ConditionalMetadata federalBudgetFundingExisted
            kindAndAmountOfFederalFundingIncluded
        ]
  | _ => .notApplicable

def article47Paragraph10RegionalExecutiveDutyAssessment
    (context : Article47AppointmentContext)
    (daysAfterAppointmentDecisionPublished : Option Nat)
    (regionalStateMediaListSubmitted : Option Bool)
    (founderFundingOrRegionalShareCriteriaIncluded : Option Bool)
    (regionalBudgetFundingExisted : Option Bool)
    (kindAndAmountOfRegionalFundingIncluded : Option Bool) : Assessment :=
  match context with
  | .federalElection
  | .subjectElection
  | .subjectReferendum =>
      allRequired
        [ Option.map (fun days => days ≤ 5) daysAfterAppointmentDecisionPublished
        , regionalStateMediaListSubmitted
        , founderFundingOrRegionalShareCriteriaIncluded
        , article47ConditionalMetadata regionalBudgetFundingExisted
            kindAndAmountOfRegionalFundingIncluded
        ]
  | .municipalElection
  | .localReferendum => .notApplicable

def article47Paragraph11MunicipalAuthorityDutyAssessment
    (context : Article47AppointmentContext)
    (daysAfterAppointmentDecisionPublished : Option Nat)
    (municipalMediaListSubmitted : Option Bool)
    (localBudgetFundingExisted : Option Bool)
    (localBudgetFundingKindAndAmountIncluded : Option Bool) : Assessment :=
  match context with
  | .federalElection
  | .subjectElection
  | .subjectReferendum
  | .municipalElection
  | .localReferendum =>
      allRequired
        [ Option.map (fun days => days ≤ 5) daysAfterAppointmentDecisionPublished
        , municipalMediaListSubmitted
        , article47ConditionalMetadata localBudgetFundingExisted
            localBudgetFundingKindAndAmountIncluded
        ]

theorem article47_paragraphs_9_to_11_distinct_five_day_authority_duties :
    article47Paragraph9FederalAgencyDutyAssessment .federalElection
      (some 5) (some true) (some false) none = .satisfied ∧
    article47Paragraph9FederalAgencyDutyAssessment .subjectElection
      none none none none = .notApplicable ∧
    article47Paragraph9FederalAgencyDutyAssessment .federalElection
      (some 6) (some true) (some true) (some true) = .violated ∧
    article47Paragraph10RegionalExecutiveDutyAssessment .subjectReferendum
      (some 5) (some true) (some true) (some false) none = .satisfied ∧
    article47Paragraph10RegionalExecutiveDutyAssessment .municipalElection
      none none none none none = .notApplicable ∧
    article47Paragraph10RegionalExecutiveDutyAssessment .subjectElection
      (some 5) (some true) (some true) (some true) (some false) = .violated ∧
    article47Paragraph11MunicipalAuthorityDutyAssessment .localReferendum
      (some 5) (some true) (some false) none = .satisfied ∧
    article47Paragraph11MunicipalAuthorityDutyAssessment .municipalElection
      (some 6) (some true) (some true) (some true) = .violated := by
  decide

end RFElectionLaw.Article47Semantics
