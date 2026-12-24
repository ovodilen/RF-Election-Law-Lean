import RFElectionLaw.Article45
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 45 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/9ba96b8e4a92f87d4450c661505e30bb7966a0bd/

For context on the legal distinction between informing and campaigning:
Constitutional Court Resolution No. 15-P of 30 October 2003:
https://www.consultant.ru/document/cons_doc_LAW_44858/ca1820d99f2c758e82d835816b28c0a34417dc33/
Supreme Court Plenum Resolution No. 17 of 25 June 2024:
https://www.consultant.ru/document/cons_doc_LAW_479579/

The article is modeled by its distinct statutory clauses: actors entitled to
inform, public-authority limits, material-quality requirements, commission
information duties, media freedoms, event-notice blocks, foreign-agent
status labels, employment guarantees for media workers, and publication
blackout until voting ends in the relevant territory.

The archived source is a user-supplied HTTP copy without TLS authentication.
External publications, audience reach, employment acts and voting facts are
not authenticated by Lean. It does not update data/coverage.json.
-/

namespace RFElectionLaw.Article45Semantics

open RFElectionLaw.Article19Semantics

def article45SemanticProvisionIds : List String :=
  [ "article-45/paragraph-1"
  , "article-45/paragraph-2"
  , "article-45/paragraph-3"
  , "article-45/paragraph-4"
  , "article-45/paragraph-5"
  , "article-45/paragraph-5.1"
  , "article-45/paragraph-6"
  , "article-45/paragraph-7"
  ]

theorem article45_semantic_inventory_matches_structural_coverage :
    article45SemanticProvisionIds = RFElectionLaw.article45Coverage.expectedProvisionIds := by
  decide

theorem article45_structural_coverage_is_valid :
    RFElectionLaw.article45Coverage.valid = true := by
  decide

/-! Paragraph 1: public bodies, commissions, media organizations, online
editors, individuals and legal entities may inform in accordance with
federal law. State and municipal bodies may not inform voters about
candidates or electoral associations; commission information duties are
separately modeled in paragraph 3. -/

inductive Article45InformationActor where
  | federalOrRegionalPublicAuthority
  | municipalAuthority
  | electionOrReferendumCommission
  | mediaOrganization
  | onlinePublicationEditor
  | individual
  | legalEntity
  deriving BEq, DecidableEq, Repr

def article45ActorMayInform
    (actor : Article45InformationActor) : Bool :=
  match actor with
  | .federalOrRegionalPublicAuthority
  | .municipalAuthority
  | .electionOrReferendumCommission
  | .mediaOrganization
  | .onlinePublicationEditor
  | .individual
  | .legalEntity => true

def article45PublicAuthorityCandidateInformationAssessment
    (actorIsStateOrMunicipalAuthority : Option Bool)
    (informationConcernsCandidateOrElectoralAssociation : Option Bool)
    (authorityActuallyProvidedThatInformation : Option Bool) : Assessment :=
  match actorIsStateOrMunicipalAuthority,
        informationConcernsCandidateOrElectoralAssociation,
        authorityActuallyProvidedThatInformation with
  | some false, _, _ => .notApplicable
  | some true, some false, _ => .satisfied
  | some true, some true, some false => .satisfied
  | some true, some true, some true => .violated
  | _, _, _ => .unresolved

theorem article45_paragraph_1_public_authorities_are_not_candidate_information_sources :
    article45ActorMayInform .federalOrRegionalPublicAuthority = true ∧
    article45ActorMayInform .municipalAuthority = true ∧
    article45ActorMayInform .electionOrReferendumCommission = true ∧
    article45ActorMayInform .mediaOrganization = true ∧
    article45ActorMayInform .onlinePublicationEditor = true ∧
    article45ActorMayInform .individual = true ∧
    article45ActorMayInform .legalEntity = true ∧
    article45PublicAuthorityCandidateInformationAssessment
      (some true) (some true) (some true) = .violated ∧
    article45PublicAuthorityCandidateInformationAssessment
      (some true) (some true) (some false) = .satisfied ∧
    article45PublicAuthorityCandidateInformationAssessment
      (some true) (some false) (some true) = .satisfied ∧
    article45PublicAuthorityCandidateInformationAssessment
      (some false) (some true) (some true) = .notApplicable ∧
    article45PublicAuthorityCandidateInformationAssessment
      (some true) (some true) none = .unresolved := by
  decide

/-! Paragraph 2: information materials must be objective, reliable and
consistent with equality of candidates and electoral associations. -/

structure Article45InformationMaterialCase where
  publicationOccurs : Option Bool
  materialIsObjective : Option Bool
  materialIsReliable : Option Bool
  candidateAndAssociationEqualityPreserved : Option Bool
  deriving Repr

def article45InformationMaterialAssessment
    (facts : Article45InformationMaterialCase) : Assessment :=
  match facts.publicationOccurs with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.materialIsObjective
        , facts.materialIsReliable
        , facts.candidateAndAssociationEqualityPreserved
        ]
  | none => .unresolved

theorem article45_paragraph_2_objectivity_reliability_and_equality :
    article45InformationMaterialAssessment
      { publicationOccurs := some true
        materialIsObjective := some true
        materialIsReliable := some true
        candidateAndAssociationEqualityPreserved := some true } = .satisfied ∧
    article45InformationMaterialAssessment
      { publicationOccurs := some true
        materialIsObjective := some true
        materialIsReliable := some false
        candidateAndAssociationEqualityPreserved := some true } = .violated ∧
    article45InformationMaterialAssessment
      { publicationOccurs := some true
        materialIsObjective := some true
        materialIsReliable := some true
        candidateAndAssociationEqualityPreserved := none } = .unresolved ∧
    article45InformationMaterialAssessment
      { publicationOccurs := some false
        materialIsObjective := none
        materialIsReliable := none
        candidateAndAssociationEqualityPreserved := none } = .notApplicable := by
  decide

/-! Paragraph 3: commissions inform voters and referendum participants
about preparation and conduct, deadlines and procedures, governing
legislation, candidates and nominating associations, and take necessary
measures to inform persons with disabilities. -/

structure Article45CommissionInformationCase where
  commissionPerformsInformation : Option Bool
  preparationAndConductCovered : Option Bool
  deadlinesAndProcedureCovered : Option Bool
  applicableElectionAndReferendumLawCovered : Option Bool
  candidatesAndAssociationsCovered : Option Bool
  necessaryMeasuresForVotersWithDisabilitiesTaken : Option Bool
  deriving Repr

def article45CommissionInformationAssessment
    (facts : Article45CommissionInformationCase) : Assessment :=
  match facts.commissionPerformsInformation with
  | some false => .violated
  | some true =>
      allRequired
        [ facts.preparationAndConductCovered
        , facts.deadlinesAndProcedureCovered
        , facts.applicableElectionAndReferendumLawCovered
        , facts.candidatesAndAssociationsCovered
        , facts.necessaryMeasuresForVotersWithDisabilitiesTaken
        ]
  | none => .unresolved

theorem article45_paragraph_3_commissions_have_information_and_accessibility_duties :
    article45CommissionInformationAssessment
      { commissionPerformsInformation := some true
        preparationAndConductCovered := some true
        deadlinesAndProcedureCovered := some true
        applicableElectionAndReferendumLawCovered := some true
        candidatesAndAssociationsCovered := some true
        necessaryMeasuresForVotersWithDisabilitiesTaken := some true } = .satisfied ∧
    article45CommissionInformationAssessment
      { commissionPerformsInformation := some true
        preparationAndConductCovered := some true
        deadlinesAndProcedureCovered := some true
        applicableElectionAndReferendumLawCovered := some true
        candidatesAndAssociationsCovered := some true
        necessaryMeasuresForVotersWithDisabilitiesTaken := some false } = .violated ∧
    article45CommissionInformationAssessment
      { commissionPerformsInformation := some true
        preparationAndConductCovered := some true
        deadlinesAndProcedureCovered := none
        applicableElectionAndReferendumLawCovered := some true
        candidatesAndAssociationsCovered := some true
        necessaryMeasuresForVotersWithDisabilitiesTaken := some true } = .unresolved ∧
    article45CommissionInformationAssessment
      { commissionPerformsInformation := some false
        preparationAndConductCovered := none
        deadlinesAndProcedureCovered := none
        applicableElectionAndReferendumLawCovered := none
        candidatesAndAssociationsCovered := none
        necessaryMeasuresForVotersWithDisabilitiesTaken := none } = .violated := by
  decide

/-! Paragraph 4: media organizations and online editors are free to inform
under federal law and may publish interviews, reports, programs and joint
broadcast events with candidates, subject to paragraph 2. Such publication
is a right, not a duty to publish. -/

inductive Article45MediaPublicationKind where
  | interview
  | reportOrOtherMaterial
  | programWithCandidate
  | jointCandidateEventBroadcast
  deriving BEq, DecidableEq, Repr

def article45MediaPublicationAssessment
    (mediaOrOnlineEditor : Option Bool)
    (publicationOccurs : Option Bool)
    (publicationKind : Option Article45MediaPublicationKind)
    (conformsToFederalLaw : Option Bool)
    (meetsParagraph2Standards : Option Bool) : Assessment :=
  match mediaOrOnlineEditor, publicationOccurs with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true =>
      allRequired
        [ Option.map (fun _ => true) publicationKind
        , conformsToFederalLaw
        , meetsParagraph2Standards
        ]
  | _, _ => .unresolved

theorem article45_paragraph_4_media_freedom_is_subject_to_federal_law_and_quality :
    article45MediaPublicationAssessment
      (some true) (some true) (some .interview) (some true) (some true) = .satisfied ∧
    article45MediaPublicationAssessment
      (some true) (some true) (some .jointCandidateEventBroadcast) (some true) (some false) = .violated ∧
    article45MediaPublicationAssessment
      (some true) (some false) none none none = .satisfied ∧
    article45MediaPublicationAssessment
      (some true) (some true) none (some true) (some true) = .unresolved ∧
    article45MediaPublicationAssessment
      (some false) (some true) (some .interview) (some true) (some true) = .notApplicable := by
  decide

/-! Paragraph 5: information about campaign events is delivered in a
separate information block, without comment, unpaid by campaign actors,
without preference or discrimination by coverage time or print area. -/

structure Article45CampaignEventNoticeCase where
  eventIsPreElectionOrReferendumCampaignEvent : Option Bool
  noticePublishedInInformationProgramOrEdition : Option Bool
  separateInformationBlock : Option Bool
  noCommentsAdded : Option Bool
  noPaymentByCandidateAssociationOrInitiativeGroup : Option Bool
  noPreferenceGivenToAnyParticipant : Option Bool
  noDiscriminationInCoverageTimeOrPrintArea : Option Bool
  deriving Repr

def article45CampaignEventNoticeAssessment
    (facts : Article45CampaignEventNoticeCase) : Assessment :=
  match facts.eventIsPreElectionOrReferendumCampaignEvent,
        facts.noticePublishedInInformationProgramOrEdition with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ facts.separateInformationBlock
        , facts.noCommentsAdded
        , facts.noPaymentByCandidateAssociationOrInitiativeGroup
        , facts.noPreferenceGivenToAnyParticipant
        , facts.noDiscriminationInCoverageTimeOrPrintArea
        ]
  | _, _ => .unresolved

theorem article45_paragraph_5_event_notices_are_separate_uncommented_and_equal :
    article45CampaignEventNoticeAssessment
      { eventIsPreElectionOrReferendumCampaignEvent := some true
        noticePublishedInInformationProgramOrEdition := some true
        separateInformationBlock := some true
        noCommentsAdded := some true
        noPaymentByCandidateAssociationOrInitiativeGroup := some true
        noPreferenceGivenToAnyParticipant := some true
        noDiscriminationInCoverageTimeOrPrintArea := some true } = .satisfied ∧
    article45CampaignEventNoticeAssessment
      { eventIsPreElectionOrReferendumCampaignEvent := some true
        noticePublishedInInformationProgramOrEdition := some true
        separateInformationBlock := some false
        noCommentsAdded := some true
        noPaymentByCandidateAssociationOrInitiativeGroup := some true
        noPreferenceGivenToAnyParticipant := some true
        noDiscriminationInCoverageTimeOrPrintArea := some true } = .violated ∧
    article45CampaignEventNoticeAssessment
      { eventIsPreElectionOrReferendumCampaignEvent := some true
        noticePublishedInInformationProgramOrEdition := some false
        separateInformationBlock := none
        noCommentsAdded := none
        noPaymentByCandidateAssociationOrInitiativeGroup := none
        noPreferenceGivenToAnyParticipant := none
        noDiscriminationInCoverageTimeOrPrintArea := none } = .notApplicable ∧
    article45CampaignEventNoticeAssessment
      { eventIsPreElectionOrReferendumCampaignEvent := some true
        noticePublishedInInformationProgramOrEdition := some true
        separateInformationBlock := some true
        noCommentsAdded := some true
        noPaymentByCandidateAssociationOrInitiativeGroup := some true
        noPreferenceGivenToAnyParticipant := none
        noDiscriminationInCoverageTimeOrPrintArea := some true } = .unresolved := by
  decide

/-! Paragraph 5.1: when a commission or media entity informs about a
candidate who is a foreign agent or affiliated with one, the corresponding
status must be stated expressly. The duty is conditional on both the status
and the covered type of information. -/

def article45ForeignAgentCandidateLabelAssessment
    (coveredInformingActor : Option Bool)
    (informationConcernsCandidate : Option Bool)
    (candidateIsForeignAgentOrAffiliated : Option Bool)
    (statusExpresslyStated : Option Bool) : Assessment :=
  match coveredInformingActor, informationConcernsCandidate,
        candidateIsForeignAgentOrAffiliated with
  | some false, _, _ => .notApplicable
  | _, some false, _ => .notApplicable
  | some true, some true, some false => .satisfied
  | some true, some true, some true => assessmentOf statusExpresslyStated
  | _, _, _ => .unresolved

theorem article45_paragraph_5_1_foreign_agent_status_must_be_named :
    article45ForeignAgentCandidateLabelAssessment
      (some true) (some true) (some true) (some true) = .satisfied ∧
    article45ForeignAgentCandidateLabelAssessment
      (some true) (some true) (some true) (some false) = .violated ∧
    article45ForeignAgentCandidateLabelAssessment
      (some true) (some true) (some false) none = .satisfied ∧
    article45ForeignAgentCandidateLabelAssessment
      (some false) (some true) (some true) none = .notApplicable ∧
    article45ForeignAgentCandidateLabelAssessment
      (some true) none (some true) none = .notApplicable ∧
    article45ForeignAgentCandidateLabelAssessment
      (some true) (some true) none none = .unresolved := by
  decide

/-! Paragraph 6: participating journalists, creative staff and media
officials are protected against employer-initiated dismissal and transfer
without consent during the campaign and for one year after it, except where
a disciplinary sanction was imposed and is not challenged or is upheld as
lawful by a court. -/

inductive Article45ProtectedEmploymentAction where
  | dismissal
  | transfer
  | other
  deriving BEq, DecidableEq, Repr

structure Article45MediaWorkerEmploymentCase where
  workerIsJournalistCreativeWorkerOrMediaOfficial : Option Bool
  participatedInStatutoryInformationSupport : Option Bool
  withinCampaignOrFollowingOneYear : Option Bool
  actionInitiatedByEmployer : Option Bool
  action : Article45ProtectedEmploymentAction
  workerConsentedToTransfer : Option Bool
  lawfulDisciplinarySanctionExceptionApplies : Option Bool
  deriving Repr

def article45MediaWorkerEmploymentAssessment
    (facts : Article45MediaWorkerEmploymentCase) : Assessment :=
  match facts.workerIsJournalistCreativeWorkerOrMediaOfficial,
        facts.participatedInStatutoryInformationSupport,
        facts.withinCampaignOrFollowingOneYear,
        facts.actionInitiatedByEmployer with
  | some false, _, _, _ => .notApplicable
  | some true, some false, _, _ => .notApplicable
  | some true, some true, some false, _ => .notApplicable
  | some true, some true, some true, some false => .notApplicable
  | some true, some true, some true, some true =>
      match facts.action with
      | .other => .notApplicable
      | .transfer =>
          match facts.workerConsentedToTransfer,
                facts.lawfulDisciplinarySanctionExceptionApplies with
          | some true, _ => .satisfied
          | _, some true => .satisfied
          | some false, some false => .violated
          | none, some false => .unresolved
          | _, none => .unresolved
      | .dismissal =>
          match facts.lawfulDisciplinarySanctionExceptionApplies with
          | some true => .satisfied
          | some false => .violated
          | none => .unresolved
  | _, _, _, _ => .unresolved

theorem article45_paragraph_6_media_worker_employment_guarantee_and_exception :
    article45MediaWorkerEmploymentAssessment
      { workerIsJournalistCreativeWorkerOrMediaOfficial := some true
        participatedInStatutoryInformationSupport := some true
        withinCampaignOrFollowingOneYear := some true
        actionInitiatedByEmployer := some true
        action := .dismissal
        workerConsentedToTransfer := none
        lawfulDisciplinarySanctionExceptionApplies := some false } = .violated ∧
    article45MediaWorkerEmploymentAssessment
      { workerIsJournalistCreativeWorkerOrMediaOfficial := some true
        participatedInStatutoryInformationSupport := some true
        withinCampaignOrFollowingOneYear := some true
        actionInitiatedByEmployer := some true
        action := .transfer
        workerConsentedToTransfer := some true
        lawfulDisciplinarySanctionExceptionApplies := some false } = .satisfied ∧
    article45MediaWorkerEmploymentAssessment
      { workerIsJournalistCreativeWorkerOrMediaOfficial := some true
        participatedInStatutoryInformationSupport := some true
        withinCampaignOrFollowingOneYear := some true
        actionInitiatedByEmployer := some true
        action := .dismissal
        workerConsentedToTransfer := none
        lawfulDisciplinarySanctionExceptionApplies := some true } = .satisfied ∧
    article45MediaWorkerEmploymentAssessment
      { workerIsJournalistCreativeWorkerOrMediaOfficial := some true
        participatedInStatutoryInformationSupport := some true
        withinCampaignOrFollowingOneYear := some false
        actionInitiatedByEmployer := some true
        action := .dismissal
        workerConsentedToTransfer := none
        lawfulDisciplinarySanctionExceptionApplies := some false } = .notApplicable ∧
    article45MediaWorkerEmploymentAssessment
      { workerIsJournalistCreativeWorkerOrMediaOfficial := some true
        participatedInStatutoryInformationSupport := some true
        withinCampaignOrFollowingOneYear := some true
        actionInitiatedByEmployer := some true
        action := .transfer
        workerConsentedToTransfer := none
        lawfulDisciplinarySanctionExceptionApplies := none } = .unresolved := by
  decide

/-! Paragraph 7: publication of voting totals and election/referendum
results is prohibited on voting day until voting ends throughout the
relevant electoral or referendum district. -/

structure Article45ResultPublicationCase where
  publicationContainsVotingTotalsOrElectionOrReferendumResults : Option Bool
  votingDay : Option Bool
  votingEndedInRelevantTerritory : Option Bool
  publicationOccurs : Option Bool
  deriving Repr

def article45ResultPublicationAssessment
    (facts : Article45ResultPublicationCase) : Assessment :=
  match facts.publicationContainsVotingTotalsOrElectionOrReferendumResults,
        facts.votingDay,
        facts.votingEndedInRelevantTerritory,
        facts.publicationOccurs with
  | some false, _, _, _ => .notApplicable
  | some true, some false, _, _ => .satisfied
  | some true, some true, some true, _ => .satisfied
  | some true, some true, some false, some true => .violated
  | some true, some true, some false, some false => .satisfied
  | _, _, _, _ => .unresolved

theorem article45_paragraph_7_result_publication_blackout_ends_with_local_voting :
    article45ResultPublicationAssessment
      { publicationContainsVotingTotalsOrElectionOrReferendumResults := some true
        votingDay := some true
        votingEndedInRelevantTerritory := some false
        publicationOccurs := some true } = .violated ∧
    article45ResultPublicationAssessment
      { publicationContainsVotingTotalsOrElectionOrReferendumResults := some true
        votingDay := some true
        votingEndedInRelevantTerritory := some true
        publicationOccurs := some true } = .satisfied ∧
    article45ResultPublicationAssessment
      { publicationContainsVotingTotalsOrElectionOrReferendumResults := some true
        votingDay := some false
        votingEndedInRelevantTerritory := none
        publicationOccurs := some true } = .satisfied ∧
    article45ResultPublicationAssessment
      { publicationContainsVotingTotalsOrElectionOrReferendumResults := some false
        votingDay := some true
        votingEndedInRelevantTerritory := some false
        publicationOccurs := some true } = .notApplicable ∧
    article45ResultPublicationAssessment
      { publicationContainsVotingTotalsOrElectionOrReferendumResults := some true
        votingDay := some true
        votingEndedInRelevantTerritory := none
        publicationOccurs := some true } = .unresolved := by
  decide

end RFElectionLaw.Article45Semantics
