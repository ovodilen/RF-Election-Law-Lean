import RFElectionLaw.Article46
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 46 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/5855150a3243ff90107d515b418b19b7f1d166a0/

The current version of Article 46 (Federal Law 99-FZ of 15 May 2024)
applies to legal relations connected with elections/referenda appointed
after 15 May 2024. Paragraphs 2 and 3 use that temporal condition explicitly.

The five-day publication ban is territorial: on voting day it ends when
voting has ended in the relevant electoral/referendum district. This module
does not replace that fact with a nationwide clock.

The archive is a user-supplied HTTP copy without TLS authentication.
Survey data, publication facts and timing are inputs, not authenticated by
Lean. This module does not update data/coverage.json.
-/

namespace RFElectionLaw.Article46Semantics

open RFElectionLaw.Article19Semantics

def article46SemanticProvisionIds : List String :=
  [ "article-46/paragraph-1"
  , "article-46/paragraph-2"
  , "article-46/paragraph-3"
  ]

theorem article46_semantic_inventory_matches_structural_coverage :
    article46SemanticProvisionIds = RFElectionLaw.article46Coverage.expectedProvisionIds := by
  decide

theorem article46_structural_coverage_is_valid :
    RFElectionLaw.article46Coverage.valid = true := by
  decide

/-! Paragraph 1: publication of opinion-poll results related to elections
or referenda is a kind of voter/participant information. -/

def article46PollPublicationClassification
    (pollResultsConcernElectionOrReferendum : Option Bool)
    (resultsPublishedOrPublicized : Option Bool) : Assessment :=
  match pollResultsConcernElectionOrReferendum, resultsPublishedOrPublicized with
  | some false, _ => .notApplicable
  | some true, some true => .satisfied
  | some true, some false => .notApplicable
  | _, _ => .unresolved

theorem article46_paragraph_1_poll_results_are_information_when_related_to_elections :
    article46PollPublicationClassification (some true) (some true) = .satisfied ∧
    article46PollPublicationClassification (some true) (some false) = .notApplicable ∧
    article46PollPublicationClassification (some false) (some true) = .notApplicable ∧
    article46PollPublicationClassification none (some true) = .unresolved := by
  decide

/-! Paragraph 2: in the post-15-May-2024 version, each publication of
election/referendum poll results must identify the poll organization, date/
period, sample size, information-collection method, region, exact question,
possible statistical error, person(s) who ordered the poll, and person(s)
who paid for the publication. These are separate fields. -/

structure Article46PollDisclosureCase where
  pollResultsPublished : Option Bool
  pollOrganizationIdentified : Option Bool
  pollTimeOrPeriodIdentified : Option Bool
  sampleSizeIdentified : Option Bool
  informationCollectionMethodIdentified : Option Bool
  regionIdentified : Option Bool
  exactQuestionIdentified : Option Bool
  possibleStatisticalErrorIdentified : Option Bool
  pollOrdererIdentified : Option Bool
  publicationPayerIdentified : Option Bool
  deriving Repr

def article46PollDisclosureAssessment
    (electionOrReferendumAppointedAfter15May2024 : Option Bool)
    (facts : Article46PollDisclosureCase) : Assessment :=
  match electionOrReferendumAppointedAfter15May2024, facts.pollResultsPublished with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.pollOrganizationIdentified
        , facts.pollTimeOrPeriodIdentified
        , facts.sampleSizeIdentified
        , facts.informationCollectionMethodIdentified
        , facts.regionIdentified
        , facts.exactQuestionIdentified
        , facts.possibleStatisticalErrorIdentified
        , facts.pollOrdererIdentified
        , facts.publicationPayerIdentified
        ]
  | _, _ => .unresolved

theorem article46_paragraph_2_all_nine_disclosure_fields_are_required :
    article46PollDisclosureAssessment (some true)
      { pollResultsPublished := some true
        pollOrganizationIdentified := some true
        pollTimeOrPeriodIdentified := some true
        sampleSizeIdentified := some true
        informationCollectionMethodIdentified := some true
        regionIdentified := some true
        exactQuestionIdentified := some true
        possibleStatisticalErrorIdentified := some true
        pollOrdererIdentified := some true
        publicationPayerIdentified := some true } = .satisfied ∧
    article46PollDisclosureAssessment (some true)
      { pollResultsPublished := some true
        pollOrganizationIdentified := some true
        pollTimeOrPeriodIdentified := some true
        sampleSizeIdentified := some true
        informationCollectionMethodIdentified := some true
        regionIdentified := some true
        exactQuestionIdentified := some true
        possibleStatisticalErrorIdentified := some true
        pollOrdererIdentified := some false
        publicationPayerIdentified := some true } = .violated ∧
    article46PollDisclosureAssessment (some true)
      { pollResultsPublished := some true
        pollOrganizationIdentified := some true
        pollTimeOrPeriodIdentified := some true
        sampleSizeIdentified := some true
        informationCollectionMethodIdentified := some true
        regionIdentified := some true
        exactQuestionIdentified := some true
        possibleStatisticalErrorIdentified := some true
        pollOrdererIdentified := some true
        publicationPayerIdentified := none } = .unresolved ∧
    article46PollDisclosureAssessment (some false)
      { pollResultsPublished := some true
        pollOrganizationIdentified := some false
        pollTimeOrPeriodIdentified := some false
        sampleSizeIdentified := some false
        informationCollectionMethodIdentified := some false
        regionIdentified := some false
        exactQuestionIdentified := some false
        possibleStatisticalErrorIdentified := some false
        pollOrdererIdentified := some false
        publicationPayerIdentified := some false } = .notApplicable := by
  decide

/-! Paragraph 3: poll results, forecasts and other election/referendum
research may not be published within five days before voting or before
voting ends on voting day in the corresponding district. -/

inductive Article46PollPublicationTime where
  | moreThanFiveDaysBeforeVoting
  | withinFiveDaysBeforeVoting
  | votingDayBeforeVotingEndsInDistrict
  | votingDayAfterVotingEndsInDistrict
  | afterVotingDay
  deriving BEq, DecidableEq, Repr

inductive Article46PollPublicationKind where
  | opinionPollResults
  | electionOrReferendumForecast
  | otherResearchRelatedToElectionOrReferendum
  | unrelatedMaterial
  deriving BEq, DecidableEq, Repr

def article46PublicationProhibitedAtTime :
    Article46PollPublicationTime → Bool
  | .moreThanFiveDaysBeforeVoting => false
  | .withinFiveDaysBeforeVoting => true
  | .votingDayBeforeVotingEndsInDistrict => true
  | .votingDayAfterVotingEndsInDistrict => false
  | .afterVotingDay => false

def article46PollPublicationBlackoutAssessment
    (electionOrReferendumAppointedAfter15May2024 : Option Bool)
    (kind : Article46PollPublicationKind)
    (time : Option Article46PollPublicationTime)
    (publicationOccurs : Option Bool) : Assessment :=
  match electionOrReferendumAppointedAfter15May2024, publicationOccurs with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      match kind, time with
      | .unrelatedMaterial, _ => .notApplicable
      | _, some publicationTime =>
          assessmentOf (some (not (article46PublicationProhibitedAtTime publicationTime)))
      | _, none => .unresolved
  | _, _ => .unresolved

theorem article46_paragraph_3_five_day_and_local_voting_end_blackout :
    article46PollPublicationBlackoutAssessment (some true) .opinionPollResults
      (some .withinFiveDaysBeforeVoting) (some true) = .violated ∧
    article46PollPublicationBlackoutAssessment (some true) .electionOrReferendumForecast
      (some .votingDayBeforeVotingEndsInDistrict) (some true) = .violated ∧
    article46PollPublicationBlackoutAssessment (some true) .otherResearchRelatedToElectionOrReferendum
      (some .votingDayAfterVotingEndsInDistrict) (some true) = .satisfied ∧
    article46PollPublicationBlackoutAssessment (some true) .opinionPollResults
      (some .moreThanFiveDaysBeforeVoting) (some true) = .satisfied ∧
    article46PollPublicationBlackoutAssessment (some true) .unrelatedMaterial
      (some .withinFiveDaysBeforeVoting) (some true) = .notApplicable ∧
    article46PollPublicationBlackoutAssessment (some true) .opinionPollResults
      none (some true) = .unresolved ∧
    article46PollPublicationBlackoutAssessment (some false) .opinionPollResults
      (some .withinFiveDaysBeforeVoting) (some true) = .notApplicable := by
  decide

end RFElectionLaw.Article46Semantics
