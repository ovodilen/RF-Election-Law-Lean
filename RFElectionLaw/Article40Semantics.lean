import RFElectionLaw.Article40
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 40 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/afb5baa7a0097b9bec028564c403b579d3ad5a77/
The current Article 40 text expressly defines the eight forms of using
official/service advantages in paragraph 5(a)-(z), retains the state
protection vehicle exception in subparagraph (g), and protects exercise of
deputies' and the President's public duties in paragraph 6.

The archived source is a user-supplied HTTP copy without TLS authentication.
This module checks the consolidated text but does not authenticate the
archived bytes, external events, campaign spending, or evidence. It does not
update data/coverage.json.
-/

namespace RFElectionLaw.Article40Semantics

open RFElectionLaw.Article19Semantics

def article40SemanticProvisionIds : List String :=
  [ "article-40/paragraph-1"
  , "article-40/paragraph-2"
  , "article-40/paragraph-3"
  , "article-40/paragraph-4"
  , "article-40/paragraph-5"
  , "article-40/paragraph-5.a"
  , "article-40/paragraph-5.b"
  , "article-40/paragraph-5.v"
  , "article-40/paragraph-5.g"
  , "article-40/paragraph-5.d"
  , "article-40/paragraph-5.e"
  , "article-40/paragraph-5.zh"
  , "article-40/paragraph-5.z"
  , "article-40/paragraph-6"
  , "article-40/paragraph-7"
  ]

theorem article40_semantic_inventory_matches_structural_coverage :
    article40SemanticProvisionIds = RFElectionLaw.article40Coverage.expectedProvisionIds := by
  decide

theorem article40_structural_coverage_is_valid :
    RFElectionLaw.article40Coverage.valid = true := by
  decide

def article40RepealedProvisionIds : List String :=
  ["article-40/paragraph-3"]

def article40ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article40Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article40ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article40Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article40_paragraph_3_is_history_only :
    article40RepealedProvisionIds.all article40ProvisionIsRepealed = true ∧
    article40RepealedProvisionIds.all article40ProvisionHasNoRules = true := by
  decide

/-! Paragraph 1: the candidate-side prohibition applies to the listed
public office holders, public servants, organization managers, media
officials, journalists and creative workers. It is not a general ban on
campaign activity; it is a ban on using their official/service advantages. -/

def article40CandidateOfficialAdvantageAssessment
    (candidateBelongsToStatutoryCategory : Option Bool)
    (officialOrServiceAdvantageUsedForCampaign : Option Bool) : Assessment :=
  match candidateBelongsToStatutoryCategory, officialOrServiceAdvantageUsedForCampaign with
  | some false, _ => .notApplicable
  | some true, some true => .violated
  | some true, some false => .satisfied
  | none, _ => .unresolved
  | _, none => .unresolved

theorem article40_paragraph_1_bans_advantage_not_campaign_activity_as_such :
    article40CandidateOfficialAdvantageAssessment (some true) (some true) = .violated ∧
    article40CandidateOfficialAdvantageAssessment (some true) (some false) = .satisfied ∧
    article40CandidateOfficialAdvantageAssessment (some false) (some true) = .notApplicable ∧
    article40CandidateOfficialAdvantageAssessment none (some true) = .unresolved := by
  decide

/-! Paragraph 2: registered state/municipal servants and media-organization
employees are released from duties while participating in the election and
submit certified copies of the orders within five days. A subject law may
create the narrow exception for state servants in municipal representative
body elections with no more than 5,000 electors. The exception is not
silently extended to media employees or other elections. -/

structure Article40EmploymentReleaseCase where
  registeredCandidate : Option Bool
  isStateOrMunicipalServantOrMediaEmployee : Option Bool
  isStateServant : Option Bool
  municipalRepresentativeBodyElection : Option Bool
  electorsInDistrict : Option Nat
  subjectLawPermitsContinuedService : Option Bool
  releasedFromOfficialDuties : Option Bool
  certifiedOrdersSubmittedWithinFiveDays : Option Bool
  deriving Repr

def article40EmploymentReleaseAssessment
    (facts : Article40EmploymentReleaseCase) : Assessment :=
  match facts.registeredCandidate, facts.isStateOrMunicipalServantOrMediaEmployee with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      match facts.isStateServant,
            facts.municipalRepresentativeBodyElection,
            facts.electorsInDistrict,
            facts.subjectLawPermitsContinuedService with
      | some true, some true, some electors, some true =>
          if electors ≤ 5000 then .satisfied
          else
            allRequired
              [ facts.releasedFromOfficialDuties
              , facts.certifiedOrdersSubmittedWithinFiveDays
              ]
      | _, _, _, _ =>
          allRequired
            [ facts.releasedFromOfficialDuties
            , facts.certifiedOrdersSubmittedWithinFiveDays
            ]
  | _, _ => .unresolved

theorem article40_paragraph_2_five_day_release_and_narrow_municipal_exception :
    article40EmploymentReleaseAssessment
      { registeredCandidate := some true
        isStateOrMunicipalServantOrMediaEmployee := some true
        isStateServant := some true
        municipalRepresentativeBodyElection := some false
        electorsInDistrict := some 4000
        subjectLawPermitsContinuedService := some false
        releasedFromOfficialDuties := some true
        certifiedOrdersSubmittedWithinFiveDays := some true } = .satisfied ∧
    article40EmploymentReleaseAssessment
      { registeredCandidate := some true
        isStateOrMunicipalServantOrMediaEmployee := some true
        isStateServant := some true
        municipalRepresentativeBodyElection := some false
        electorsInDistrict := some 4000
        subjectLawPermitsContinuedService := some false
        releasedFromOfficialDuties := some true
        certifiedOrdersSubmittedWithinFiveDays := some false } = .violated ∧
    article40EmploymentReleaseAssessment
      { registeredCandidate := some true
        isStateOrMunicipalServantOrMediaEmployee := some true
        isStateServant := some true
        municipalRepresentativeBodyElection := some true
        electorsInDistrict := some 5000
        subjectLawPermitsContinuedService := some true
        releasedFromOfficialDuties := some false
        certifiedOrdersSubmittedWithinFiveDays := some false } = .satisfied ∧
    article40EmploymentReleaseAssessment
      { registeredCandidate := some true
        isStateOrMunicipalServantOrMediaEmployee := some true
        isStateServant := some true
        municipalRepresentativeBodyElection := some true
        electorsInDistrict := some 5001
        subjectLawPermitsContinuedService := some true
        releasedFromOfficialDuties := some false
        certifiedOrdersSubmittedWithinFiveDays := some false } = .violated ∧
    article40EmploymentReleaseAssessment
      { registeredCandidate := some true
        isStateOrMunicipalServantOrMediaEmployee := some true
        isStateServant := some false
        municipalRepresentativeBodyElection := some true
        electorsInDistrict := some 5000
        subjectLawPermitsContinuedService := some true
        releasedFromOfficialDuties := some false
        certifiedOrdersSubmittedWithinFiveDays := some false } = .violated := by
  decide

/-! Paragraph 4: public officials who are not candidates may not use their
official advantages in order to nominate/elect candidates, advance or
support a referendum initiative, or obtain a particular referendum answer. -/

def article40NonCandidatePurposeAssessment
    (actorIsCoveredNonCandidateOfficial : Option Bool)
    (officialOrServiceAdvantageUsed : Option Bool)
    (statutoryElectionOrReferendumPurpose : Option Bool) : Assessment :=
  match actorIsCoveredNonCandidateOfficial, officialOrServiceAdvantageUsed,
        statutoryElectionOrReferendumPurpose with
  | some false, _, _ => .notApplicable
  | some true, some true, some true => .violated
  | some true, some false, _ => .satisfied
  | some true, _, some false => .satisfied
  | some true, none, none => .unresolved
  | some true, some true, none => .unresolved
  | none, _, _ => .unresolved

theorem article40_paragraph_4_prohibition_is_purpose_limited :
    article40NonCandidatePurposeAssessment (some true) (some true) (some true) = .violated ∧
    article40NonCandidatePurposeAssessment (some true) (some false) (some true) = .satisfied ∧
    article40NonCandidatePurposeAssessment (some true) (some true) (some false) = .satisfied ∧
    article40NonCandidatePurposeAssessment (some false) (some true) (some true) = .notApplicable ∧
    article40NonCandidatePurposeAssessment (some true) (some true) none = .unresolved := by
  decide

/-! Paragraph 5 intro and subparagraphs (a)-(z): the statute defines
official/service advantage through a closed list of eight cases. Each
evaluator is element-specific and preserves each item's own exceptions. -/

def article40ClosedListCaseAssessment
    (caseIsOneOfParagraph5aTo5z : Option Bool) : Assessment :=
  assessmentOf caseIsOneOfParagraph5aTo5z

def article40Subparagraph5aAssessment
    (subordinateOrDependentPersonsUsed : Option Bool)
    (usedDuringOfficialWorkingTime : Option Bool)
    (activityPromotesElectionOrReferendum : Option Bool) : Assessment :=
  match allRequired
      [ subordinateOrDependentPersonsUsed
      , usedDuringOfficialWorkingTime
      , activityPromotesElectionOrReferendum
      ] with
  | .satisfied => .violated
  | .violated => .satisfied
  | .unresolved => .unresolved
  | .notApplicable => .notApplicable

def article40Subparagraph5bAssessment
    (publicOrOrganizationPremisesUsed : Option Bool)
    (premisesBelongToPoliticalParty : Option Bool)
    (equalAccessGuaranteedToOtherParticipants : Option Bool) : Assessment :=
  match publicOrOrganizationPremisesUsed, premisesBelongToPoliticalParty with
  | some false, _ => .notApplicable
  | some true, some true => .notApplicable
  | some true, some false =>
      match equalAccessGuaranteedToOtherParticipants with
      | some true => .satisfied
      | some false => .violated
      | none => .unresolved
  | _, _ => .unresolved

def article40Subparagraph5vAssessment
    (publicOrOrganizationCommunicationsUsed : Option Bool)
    (servicesBelongToPoliticalParty : Option Bool)
    (usedForCampaignAgitation : Option Bool)
    (paidFromRelevantElectionOrReferendumFund : Option Bool) : Assessment :=
  match publicOrOrganizationCommunicationsUsed, servicesBelongToPoliticalParty,
        usedForCampaignAgitation, paidFromRelevantElectionOrReferendumFund with
  | some false, _, _, _ => .notApplicable
  | some true, some true, _, _ => .notApplicable
  | some true, some false, some false, _ => .satisfied
  | some true, some false, some true, some true => .satisfied
  | some true, some false, some true, some false => .violated
  | _, _, _, _ => .unresolved

def article40Subparagraph5gAssessment
    (stateMunicipalOrOrganizationTransportUsed : Option Bool)
    (freeOrPreferentialUse : Option Bool)
    (useAuthorizedUnderStateProtectionLaw : Option Bool) : Assessment :=
  match stateMunicipalOrOrganizationTransportUsed, freeOrPreferentialUse,
        useAuthorizedUnderStateProtectionLaw with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .satisfied
  | some true, some true, some true => .notApplicable
  | some true, some true, some false => .violated
  | _, _, _ => .unresolved

def article40Subparagraph5dAssessment
    (actorInStatutoryPublicOrManagementCategory : Option Bool)
    (activityDuringOfficialFundedBusinessTrip : Option Bool)
    (signatureCollectionOrCampaignAgitation : Option Bool) : Assessment :=
  match allRequired
      [ actorInStatutoryPublicOrManagementCategory
      , activityDuringOfficialFundedBusinessTrip
      , signatureCollectionOrCampaignAgitation
      ] with
  | .satisfied => .violated
  | .violated => .satisfied
  | .unresolved => .unresolved
  | .notApplicable => .notApplicable

def article40Subparagraph5eAssessment
    (stateOrMunicipalMediaAccessUsedForCollectionOrAgitation : Option Bool)
    (equalAccessGuaranteedToOtherParticipants : Option Bool) : Assessment :=
  match stateOrMunicipalMediaAccessUsedForCollectionOrAgitation,
        equalAccessGuaranteedToOtherParticipants with
  | some false, _ => .notApplicable
  | some true, some true => .satisfied
  | some true, some false => .violated
  | _, _ => .unresolved

def article40Subparagraph5zhAssessment
    (agitationSpeechMadeAtPublicEvent : Option Bool)
    (eventOrganizedByPublicBodyOrOrganization : Option Bool)
    (organizerIsPoliticalParty : Option Bool) : Assessment :=
  match agitationSpeechMadeAtPublicEvent, eventOrganizedByPublicBodyOrOrganization,
        organizerIsPoliticalParty with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .satisfied
  | some true, some true, some true => .satisfied
  | some true, some true, some false => .violated
  | _, _, _ => .unresolved

def article40Subparagraph5zAssessment
    (workReportOrCandidateGreetingPublished : Option Bool)
    (publishedDuringCampaign : Option Bool)
    (publishedOnBehalfOfCandidate : Option Bool)
    (paidFromRelevantElectionFund : Option Bool) : Assessment :=
  match workReportOrCandidateGreetingPublished, publishedDuringCampaign,
        publishedOnBehalfOfCandidate, paidFromRelevantElectionFund with
  | some false, _, _, _ => .notApplicable
  | some true, some false, _, _ => .satisfied
  | some true, some true, some false, _ => .satisfied
  | some true, some true, some true, some true => .satisfied
  | some true, some true, some true, some false => .violated
  | _, _, _, _ => .unresolved

theorem article40_paragraph_5_closed_list_and_its_eight_distinct_cases :
    article40ClosedListCaseAssessment (some true) = .satisfied ∧
    article40ClosedListCaseAssessment (some false) = .violated ∧
    article40Subparagraph5aAssessment (some true) (some true) (some true) = .violated ∧
    article40Subparagraph5bAssessment (some true) (some false) (some false) = .satisfied ∧
    article40Subparagraph5bAssessment (some true) (some false) (some true) = .satisfied ∧
    article40Subparagraph5bAssessment (some true) (some false) (some false) = .violated ∧
    article40Subparagraph5bAssessment (some true) (some true) (some false) = .notApplicable ∧
    article40Subparagraph5vAssessment (some true) (some false) (some true) (some false) = .violated ∧
    article40Subparagraph5vAssessment (some true) (some false) (some true) (some true) = .satisfied ∧
    article40Subparagraph5gAssessment (some true) (some true) (some false) = .violated ∧
    article40Subparagraph5gAssessment (some true) (some true) (some true) = .notApplicable ∧
    article40Subparagraph5dAssessment (some true) (some true) (some true) = .violated ∧
    article40Subparagraph5eAssessment (some true) (some false) = .violated ∧
    article40Subparagraph5eAssessment (some true) (some true) = .satisfied ∧
    article40Subparagraph5zhAssessment (some true) (some true) (some false) = .violated ∧
    article40Subparagraph5zhAssessment (some true) (some true) (some true) = .satisfied ∧
    article40Subparagraph5zAssessment (some true) (some true) (some true) (some false) = .violated ∧
    article40Subparagraph5zAssessment (some true) (some true) (some true) (some true) = .satisfied := by
  decide

/-! Paragraph 6: the restrictions do not displace deputies' and the
President's exercise of their public powers and duties to voters. -/

def article40PublicDutyProtectionAssessment
    (actorIsDeputyOrPresident : Option Bool)
    (actorIsPerformingPublicPowersOrDuties : Option Bool)
    (complianceWithParagraph5PreventsThatPerformance : Option Bool) : Assessment :=
  match actorIsDeputyOrPresident, actorIsPerformingPublicPowersOrDuties,
        complianceWithParagraph5PreventsThatPerformance with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .notApplicable
  | some true, some true, some false => .satisfied
  | some true, some true, some true => .violated
  | _, _, _ => .unresolved

theorem article40_paragraph_6_protects_performance_of_public_duties :
    article40PublicDutyProtectionAssessment (some true) (some true) (some false) = .satisfied ∧
    article40PublicDutyProtectionAssessment (some true) (some true) (some true) = .violated ∧
    article40PublicDutyProtectionAssessment (some false) (some true) (some true) = .notApplicable ∧
    article40PublicDutyProtectionAssessment (some true) (some true) none = .unresolved := by
  decide

/-! Paragraph 7: media officials, journalists and creative workers who are
candidates, their trusted persons, their financial representatives, or
trusted/authorized representatives of an association may not cover the
election campaign through mass media. -/

inductive Article40MediaWorkerCampaignRole where
  | candidate
  | candidateTrustedPerson
  | candidateFinancialRepresentative
  | associationTrustedPerson
  | associationAuthorizedRepresentative
  | unrelatedPerson
  deriving BEq, DecidableEq, Repr

def article40MediaWorkerRoleCovered : Article40MediaWorkerCampaignRole → Bool
  | .unrelatedPerson => false
  | _ => true

def article40MediaCoverageAssessment
    (isMediaOfficialJournalistOrCreativeWorker : Option Bool)
    (role : Article40MediaWorkerCampaignRole)
    (participatesInCampaignCoverageThroughMassMedia : Option Bool) : Assessment :=
  match isMediaOfficialJournalistOrCreativeWorker,
        participatesInCampaignCoverageThroughMassMedia with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      assessmentOf (some (not (article40MediaWorkerRoleCovered role)))
  | none, _ => .unresolved
  | _, none => .unresolved

theorem article40_paragraph_7_media_worker_incompatibility_is_role_specific :
    article40MediaCoverageAssessment (some true) .candidate (some true) = .violated ∧
    article40MediaCoverageAssessment (some true) .candidateFinancialRepresentative (some true) = .violated ∧
    article40MediaCoverageAssessment (some true) .unrelatedPerson (some true) = .satisfied ∧
    article40MediaCoverageAssessment (some true) .candidateTrustedPerson (some false) = .satisfied ∧
    article40MediaCoverageAssessment none .candidate (some true) = .unresolved := by
  decide

end RFElectionLaw.Article40Semantics
