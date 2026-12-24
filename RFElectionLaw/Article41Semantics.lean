import RFElectionLaw.Article41
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 41 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/da8d4b2e1ac2bbe39257d4a8eb17706b85e2b62f/

The current text includes paragraph 4.1 (added by Federal Law 99-FZ of
15 May 2024). The ConsultantPlus transition note states that the amended
Article 41 applies to legal relations arising from elections/referenda
appointed after 15 May 2024. This temporal condition is an explicit input.

The archive is a user-supplied HTTP copy without TLS authentication.
The module models legal predicates and supplied facts; it does not
authenticate employment records, procedural consents, election results or
other external evidence. It does not update data/coverage.json.
-/

namespace RFElectionLaw.Article41Semantics

open RFElectionLaw.Article19Semantics

def article41SemanticProvisionIds : List String :=
  [ "article-41/paragraph-1"
  , "article-41/paragraph-2"
  , "article-41/paragraph-3"
  , "article-41/paragraph-4"
  , "article-41/paragraph-4.1"
  , "article-41/paragraph-5"
  , "article-41/paragraph-6"
  ]

theorem article41_semantic_inventory_matches_structural_coverage :
    article41SemanticProvisionIds = RFElectionLaw.article41Coverage.expectedProvisionIds := by
  decide

theorem article41_structural_coverage_is_valid :
    RFElectionLaw.article41Coverage.valid = true := by
  decide

/-! Paragraph 1: the employer, public-service representative, military
commander, or educational administration must release a registered
candidate on the candidate's application/report, on any day and for any
period between registration and official publication of results. -/

inductive Article41CandidateActivity where
  | employment
  | publicService
  | alternativeCivilianService
  | militaryTraining
  | education
  deriving BEq, DecidableEq, Repr

def article41ReleaseOnRequestAssessment
    (registeredCandidate : Option Bool)
    (withinRegistrationToPublicationPeriod : Option Bool)
    (coveredActivity : Option Article41CandidateActivity)
    (applicationOrReportSubmitted : Option Bool)
    (candidateReleasedForRequestedTime : Option Bool) : Assessment :=
  match registeredCandidate, withinRegistrationToPublicationPeriod,
        coveredActivity, applicationOrReportSubmitted with
  | some false, _, _, _ => .notApplicable
  | some true, some false, _, _ => .notApplicable
  | some true, some true, some _, some false => .notApplicable
  | some true, some true, some _, some true =>
      assessmentOf candidateReleasedForRequestedTime
  | _, _, _, _ => .unresolved

theorem article41_paragraph_1_release_is_on_request_and_within_status_period :
    article41ReleaseOnRequestAssessment (some true) (some true) (some .employment) (some true) (some true) = .satisfied ∧
    article41ReleaseOnRequestAssessment (some true) (some true) (some .education) (some true) (some false) = .violated ∧
    article41ReleaseOnRequestAssessment (some true) (some false) (some .employment) (some true) (some false) = .notApplicable ∧
    article41ReleaseOnRequestAssessment (some true) (some true) (some .militaryTraining) (some false) none = .notApplicable ∧
    article41ReleaseOnRequestAssessment (some true) none (some .employment) (some true) (some true) = .unresolved := by
  decide

/-! Paragraph 2: during the election the employer/authority/educational
administration may not initiate dismissal, expulsion, transfer without
consent, business trip, military service, military training or alternative
civilian service for a registered candidate. The transfer prohibition is
conditional on the candidate's lack of consent. -/

inductive Article41EmployerAction where
  | dismissal
  | expulsion
  | transfer
  | businessTrip
  | militaryServiceCall
  | militaryTrainingCall
  | alternativeCivilianServiceReferral
  deriving BEq, DecidableEq, Repr

def article41EmployerActionAssessment
    (registeredCandidate : Option Bool)
    (electionPeriodActive : Option Bool)
    (actionInitiatedByEmployerOrAdministration : Option Bool)
    (actionTaken : Option Bool)
    (action : Article41EmployerAction)
    (candidateConsentedToTransfer : Option Bool) : Assessment :=
  match registeredCandidate, electionPeriodActive,
        actionInitiatedByEmployerOrAdministration, actionTaken with
  | some false, _, _, _ => .notApplicable
  | some true, some false, _, _ => .notApplicable
  | some true, some true, some false, _ => .notApplicable
  | some true, some true, some true, some false => .satisfied
  | some true, some true, some true, some true =>
      match action with
      | .transfer =>
          match candidateConsentedToTransfer with
          | some true => .satisfied
          | some false => .violated
          | none => .unresolved
      | _ => .violated
  | _, _, _, _ => .unresolved

theorem article41_paragraph_2_protected_actions_and_transfer_consent :
    article41EmployerActionAssessment (some true) (some true) (some true) (some true) .dismissal none = .violated ∧
    article41EmployerActionAssessment (some true) (some true) (some true) (some true) .transfer (some false) = .violated ∧
    article41EmployerActionAssessment (some true) (some true) (some true) (some true) .transfer (some true) = .satisfied ∧
    article41EmployerActionAssessment (some true) (some true) (some false) (some true) .businessTrip none = .notApplicable ∧
    article41EmployerActionAssessment (some true) (some true) (some true) (some false) .militaryTrainingCall none = .satisfied ∧
    article41EmployerActionAssessment (some true) none (some true) (some true) .expulsion none = .notApplicable ∧
    article41EmployerActionAssessment (some true) (some true) (some true) (some true) .transfer none = .unresolved := by
  decide

/-! Paragraph 3: election-participation time remains in the candidate's
general work record in the specialty in which they worked before registration. -/

def article41ElectionParticipationSeniorityAssessment
    (registeredCandidateParticipatedInElection : Option Bool)
    (participationTimeCountedInGeneralSeniority : Option Bool)
    (senioritySpecialtyMatchesPreRegistrationWork : Option Bool) : Assessment :=
  match registeredCandidateParticipatedInElection with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ participationTimeCountedInGeneralSeniority
        , senioritySpecialtyMatchesPreRegistrationWork
        ]
  | none => .unresolved

theorem article41_paragraph_3_participation_time_is_counted_in_same_specialty :
    article41ElectionParticipationSeniorityAssessment (some true) (some true) (some true) = .satisfied ∧
    article41ElectionParticipationSeniorityAssessment (some true) (some false) (some true) = .violated ∧
    article41ElectionParticipationSeniorityAssessment (some true) (some true) (some false) = .violated ∧
    article41ElectionParticipationSeniorityAssessment (some false) none none = .notApplicable := by
  decide

/-! Paragraph 4: procedural consent differs by proceeding type. Criminal
case initiation, charging and a motion for detention require the consent of
the competent Investigative Committee authority for the corresponding
election level. Court-imposed administrative punishment requires prosecutor
consent. Upon consent, the consenting authority must notify the commission
that registered the candidate. -/

inductive Article41ProtectedProceeding where
  | criminalCaseInitiation
  | chargingAsAccused
  | detentionMotion
  | courtAdministrativePunishment
  deriving BEq, DecidableEq, Repr

def article41ProceedingConsentAssessment
    (proceeding : Article41ProtectedProceeding)
    (registeredCandidate : Option Bool)
    (competentInvestigativeCommitteeConsent : Option Bool)
    (competentProsecutorConsent : Option Bool) : Assessment :=
  match registeredCandidate with
  | some false => .notApplicable
  | some true =>
      match proceeding with
      | .criminalCaseInitiation
      | .chargingAsAccused
      | .detentionMotion =>
          assessmentOf competentInvestigativeCommitteeConsent
      | .courtAdministrativePunishment =>
          assessmentOf competentProsecutorConsent
  | none => .unresolved

def article41CommissionNotificationAfterConsentAssessment
    (consentGranted : Option Bool)
    (registeringCommissionNotified : Option Bool) : Assessment :=
  match consentGranted with
  | some false => .notApplicable
  | some true => assessmentOf registeringCommissionNotified
  | none => .unresolved

theorem article41_paragraph_4_procedural_consents_are_proceeding_specific :
    article41ProceedingConsentAssessment .criminalCaseInitiation (some true) (some true) none = .satisfied ∧
    article41ProceedingConsentAssessment .chargingAsAccused (some true) (some false) none = .violated ∧
    article41ProceedingConsentAssessment .detentionMotion (some true) (some true) (some false) = .satisfied ∧
    article41ProceedingConsentAssessment .courtAdministrativePunishment (some true) none (some true) = .satisfied ∧
    article41ProceedingConsentAssessment .courtAdministrativePunishment (some true) none (some false) = .violated ∧
    article41ProceedingConsentAssessment .criminalCaseInitiation (some false) none none = .notApplicable ∧
    article41CommissionNotificationAfterConsentAssessment (some true) (some false) = .violated ∧
    article41CommissionNotificationAfterConsentAssessment (some false) none = .notApplicable := by
  decide

/-! Paragraph 4.1: a registered candidate cannot be entered into the
foreign-agent register. The amendment applies only to legal relations
arising from elections/referenda appointed after 15 May 2024. -/

def article41ForeignAgentRegisterEntryAssessment
    (electionOrReferendumAppointedAfter15May2024 : Option Bool)
    (personIsRegisteredCandidate : Option Bool)
    (enteredInForeignAgentRegister : Option Bool) : Assessment :=
  match electionOrReferendumAppointedAfter15May2024, personIsRegisteredCandidate with
  | some false, _ => .notApplicable
  | some true, some false => .notApplicable
  | some true, some true =>
      match enteredInForeignAgentRegister with
      | some true => .violated
      | some false => .satisfied
      | none => .unresolved
  | _, _ => .unresolved

theorem article41_paragraph_4_1_foreign_agent_register_prohibition_and_transition :
    article41ForeignAgentRegisterEntryAssessment (some true) (some true) (some false) = .satisfied ∧
    article41ForeignAgentRegisterEntryAssessment (some true) (some true) (some true) = .violated ∧
    article41ForeignAgentRegisterEntryAssessment (some true) (some false) (some true) = .notApplicable ∧
    article41ForeignAgentRegisterEntryAssessment (some false) (some true) (some true) = .notApplicable ∧
    article41ForeignAgentRegisterEntryAssessment none (some true) (some false) = .unresolved := by
  decide

/-! Paragraph 5: status rights and duties end upon official publication of
results or the candidate's earlier departure. Additional commission status
loss decisions apply to the list and direct-nomination cases specified in
the statute; candidates excluded from repeat voting lose status when that
repeat voting is appointed. Duties under Article 59(9) survive the ordinary
loss of candidate status. -/

structure Article41StatusLossFacts where
  officialResultsPublished : Option Bool
  candidateDepartedEarly : Option Bool
  listRegistrationDocumentsNotSubmittedInTime : Option Bool
  commissionDecidedListCandidatesLostStatus : Option Bool
  directCandidateArticle38WithdrawalRecallOrDeathBeforeRegistration : Option Bool
  directCandidateRequiredRegistrationDocumentsNotSubmitted : Option Bool
  commissionDecidedDirectCandidateLostStatus : Option Bool
  repeatVotingAppointed : Option Bool
  candidateDoesNotParticipateInRepeatVoting : Option Bool
  deriving Repr

def article41ConditionalStatusLoss
    (statutoryTrigger : Option Bool)
    (commissionDecisionRequired : Option Bool) : Option Bool :=
  match statutoryTrigger with
  | some false => some false
  | some true => commissionDecisionRequired
  | none => none

def article41CandidateStatusLossAssessment
    (facts : Article41StatusLossFacts) : Assessment :=
  anyGround
    [ facts.officialResultsPublished
    , facts.candidateDepartedEarly
    , article41ConditionalStatusLoss
        facts.listRegistrationDocumentsNotSubmittedInTime
        facts.commissionDecidedListCandidatesLostStatus
    , article41ConditionalStatusLoss
        (orFact facts.directCandidateArticle38WithdrawalRecallOrDeathBeforeRegistration
          facts.directCandidateRequiredRegistrationDocumentsNotSubmitted)
        facts.commissionDecidedDirectCandidateLostStatus
    , match facts.repeatVotingAppointed, facts.candidateDoesNotParticipateInRepeatVoting with
      | some false, _ => some false
      | some true, some doesNotParticipate => some doesNotParticipate
      | _, _ => none
    ]

def article41Article59Paragraph9DutySurvivalAssessment
    (candidateStatusLost : Option Bool)
    (Article59Paragraph9DutyExists : Option Bool)
    (Article59Paragraph9DutyContinues : Option Bool) : Assessment :=
  match candidateStatusLost, Article59Paragraph9DutyExists with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true => assessmentOf Article59Paragraph9DutyContinues
  | _, _ => .unresolved

theorem article41_paragraph_5_status_ends_on_results_or_early_departure_but_art59_duty_survives :
    article41CandidateStatusLossAssessment
      { officialResultsPublished := some true
        candidateDepartedEarly := some false
        listRegistrationDocumentsNotSubmittedInTime := some false
        commissionDecidedListCandidatesLostStatus := some false
        directCandidateArticle38WithdrawalRecallOrDeathBeforeRegistration := some false
        directCandidateRequiredRegistrationDocumentsNotSubmitted := some false
        commissionDecidedDirectCandidateLostStatus := some false
        repeatVotingAppointed := some false
        candidateDoesNotParticipateInRepeatVoting := none } = .satisfied ∧
    article41CandidateStatusLossAssessment
      { officialResultsPublished := some false
        candidateDepartedEarly := some false
        listRegistrationDocumentsNotSubmittedInTime := some false
        commissionDecidedListCandidatesLostStatus := some false
        directCandidateArticle38WithdrawalRecallOrDeathBeforeRegistration := some false
        directCandidateRequiredRegistrationDocumentsNotSubmitted := some false
        commissionDecidedDirectCandidateLostStatus := some false
        repeatVotingAppointed := some true
        candidateDoesNotParticipateInRepeatVoting := some true } = .satisfied ∧
    article41CandidateStatusLossAssessment
      { officialResultsPublished := some false
        candidateDepartedEarly := some false
        listRegistrationDocumentsNotSubmittedInTime := some false
        commissionDecidedListCandidatesLostStatus := some false
        directCandidateArticle38WithdrawalRecallOrDeathBeforeRegistration := some false
        directCandidateRequiredRegistrationDocumentsNotSubmitted := some false
        commissionDecidedDirectCandidateLostStatus := some false
        repeatVotingAppointed := some true
        candidateDoesNotParticipateInRepeatVoting := some false } = .violated ∧
    article41CandidateStatusLossAssessment
      { officialResultsPublished := some false
        candidateDepartedEarly := some false
        listRegistrationDocumentsNotSubmittedInTime := some false
        commissionDecidedListCandidatesLostStatus := some false
        directCandidateArticle38WithdrawalRecallOrDeathBeforeRegistration := some false
        directCandidateRequiredRegistrationDocumentsNotSubmitted := some false
        commissionDecidedDirectCandidateLostStatus := some false
        repeatVotingAppointed := none
        candidateDoesNotParticipateInRepeatVoting := some true } = .unresolved ∧
    article41Article59Paragraph9DutySurvivalAssessment (some true) (some true) (some true) = .satisfied ∧
    article41Article59Paragraph9DutySurvivalAssessment (some true) (some true) (some false) = .violated ∧
    article41Article59Paragraph9DutySurvivalAssessment (some true) (some false) none = .satisfied ∧
    article41Article59Paragraph9DutySurvivalAssessment (some false) (some true) none = .notApplicable := by
  decide

/-! Paragraph 6: in the Article 71(3) case, a candidate who takes the place
of a departed candidate reacquires the rights and duties of candidate status. -/

def article41ReplacementCandidateReacquiresStatusAssessment
    (replacementOccursUnderArticle71Paragraph3 : Option Bool)
    (candidateStatusRightsAndDutiesRestored : Option Bool) : Assessment :=
  match replacementOccursUnderArticle71Paragraph3 with
  | some false => .notApplicable
  | some true => assessmentOf candidateStatusRightsAndDutiesRestored
  | none => .unresolved

theorem article41_paragraph_6_replacement_candidate_reacquires_status :
    article41ReplacementCandidateReacquiresStatusAssessment (some true) (some true) = .satisfied ∧
    article41ReplacementCandidateReacquiresStatusAssessment (some true) (some false) = .violated ∧
    article41ReplacementCandidateReacquiresStatusAssessment (some false) none = .notApplicable ∧
    article41ReplacementCandidateReacquiresStatusAssessment none (some true) = .unresolved := by
  decide

end RFElectionLaw.Article41Semantics
