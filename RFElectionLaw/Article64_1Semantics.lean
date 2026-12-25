import RFElectionLaw.Article64_1
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 64.1 of Federal Law No. 67-FZ.

The model separates decision authority, CEC coordination and notification,
eligible state information systems, procedure content, voter-list exclusion,
identity verification, anonymisation, ballot finality, cryptographic handling,
observer access, information security and purpose limitation.

Paragraph 13.1 is represented as a permission in the approved procedure,
not as an automatic merger of electronic-voting and remote-electronic-voting
totals. The source module preserves the complete extracted text for all
21 paragraph-level entries.
-/

namespace RFElectionLaw.Article64_1Semantics

open RFElectionLaw.Article19Semantics

def article64_1SemanticProvisionIds : List String :=
  article64_1Coverage.expectedProvisionIds

theorem article64_1_semantic_inventory_has_21_provisions :
    article64_1SemanticProvisionIds.length = 21 := by
  decide

theorem article64_1_semantic_inventory_matches_structural_coverage :
    article64_1SemanticProvisionIds = article64_1Coverage.expectedProvisionIds := by
  rfl

theorem article64_1_all_provisions_are_structurally_valid :
    article64_1Coverage.valid = true ∧ article64_1Coverage.complete = true := by
  decide

inductive Article64_1ElectionScope where
  | federalElectionOrRussianReferendum
  | subjectElectionOrReferendum
  | federalTerritoryOrLocalElection
  deriving BEq, DecidableEq, Repr

inductive Article64_1DecisionAuthority where
  | centralElectionCommission
  | subjectElectionCommission
  | organisingTerritorialCommission
  | other
  deriving BEq, DecidableEq, Repr

/-! Paragraphs 1–5: the decision-maker depends on the election level.
A subject commission's prior successful use of its regional state system
at federal elections replaces approval by notification; it does not remove
the duty to inform the CEC. -/

structure Article64_1DecisionCase where
  scope : Article64_1ElectionScope
  authority : Article64_1DecisionAuthority
  cecCoordinationObtained : Option Bool
  regionalSystemPreviouslyUsedAtFederalElection : Option Bool
  cecNotifiedOfRegionalDecision : Option Bool
  territorialCommissionProposalExists : Option Bool
  deriving Repr

def article64_1DecisionAuthorityAssessment
    (facts : Article64_1DecisionCase) : Assessment :=
  match facts.scope, facts.authority with
  | .federalElectionOrRussianReferendum, .centralElectionCommission =>
      .satisfied
  | .federalElectionOrRussianReferendum, _, _, _, _, _ => .violated
  | .subjectElectionOrReferendum, .subjectElectionCommission =>
      match facts.regionalSystemPreviouslyUsedAtFederalElection with
      | some true => assessmentOf facts.cecNotifiedOfRegionalDecision
      | some false => assessmentOf facts.cecCoordinationObtained
      | none => .unresolved
  | .subjectElectionOrReferendum, _, _, _, _, _ => .violated
  | .federalTerritoryOrLocalElection, .subjectElectionCommission =>
      assessmentOf facts.cecCoordinationObtained
  | .federalTerritoryOrLocalElection, .organisingTerritorialCommission =>
      assessmentOf facts.territorialCommissionProposalExists
  | .federalTerritoryOrLocalElection, .centralElectionCommission => .satisfied
  | .federalTerritoryOrLocalElection, .other => .violated

theorem article64_1_federal_decision_belongs_to_cec :
    article64_1DecisionAuthorityAssessment
      { scope := .federalElectionOrRussianReferendum,
        authority := .centralElectionCommission,
        cecCoordinationObtained := none,
        regionalSystemPreviouslyUsedAtFederalElection := none,
        cecNotifiedOfRegionalDecision := none,
        territorialCommissionProposalExists := none } = .satisfied ∧
    article64_1DecisionAuthorityAssessment
      { scope := .federalElectionOrRussianReferendum,
        authority := .subjectElectionCommission,
        cecCoordinationObtained := some true,
        regionalSystemPreviouslyUsedAtFederalElection := none,
        cecNotifiedOfRegionalDecision := none,
        territorialCommissionProposalExists := none } = .violated := by
  decide

theorem article64_1_prior_regional_system_use_changes_approval_to_notification :
    article64_1DecisionAuthorityAssessment
      { scope := .subjectElectionOrReferendum,
        authority := .subjectElectionCommission,
        cecCoordinationObtained := some false,
        regionalSystemPreviouslyUsedAtFederalElection := some true,
        cecNotifiedOfRegionalDecision := some true,
        territorialCommissionProposalExists := none } = .satisfied ∧
    article64_1DecisionAuthorityAssessment
      { scope := .subjectElectionOrReferendum,
        authority := .subjectElectionCommission,
        cecCoordinationObtained := some false,
        regionalSystemPreviouslyUsedAtFederalElection := some false,
        cecNotifiedOfRegionalDecision := some true,
        territorialCommissionProposalExists := none } = .violated ∧
    article64_1DecisionAuthorityAssessment
      { scope := .subjectElectionOrReferendum,
        authority := .subjectElectionCommission,
        cecCoordinationObtained := none,
        regionalSystemPreviouslyUsedAtFederalElection := none,
        cecNotifiedOfRegionalDecision := none,
        territorialCommissionProposalExists := none } = .unresolved := by
  decide

/-! Paragraphs 6–8: GAS "Vybory" and other state systems may be used only
when they satisfy certification and CEC requirements. Local/regional scope
and federal scope have different permissible system classes. -/

inductive Article64_1InformationSystem where
  | gasVybory
  | certifiedFederalStateSystem
  | certifiedRegionalStateSystem
  | uncertifiedSystem
  | privateNonStateSystem
  deriving BEq, DecidableEq, Repr

def article64_1InformationSystemPermitted
    (scope : Article64_1ElectionScope)
    (system : Article64_1InformationSystem)
    (certificationAndCECRequirementsMet : Bool) : Bool :=
  match system with
  | .gasVybory => true
  | .certifiedFederalStateSystem | .certifiedRegionalStateSystem =>
      certificationAndCECRequirementsMet
  | .uncertifiedSystem | .privateNonStateSystem => false

theorem article64_1_system_requires_certification :
    article64_1InformationSystemPermitted .subjectElectionOrReferendum
      .certifiedRegionalStateSystem true = true ∧
    article64_1InformationSystemPermitted .subjectElectionOrReferendum
      .certifiedRegionalStateSystem false = false ∧
    article64_1InformationSystemPermitted .federalElectionOrRussianReferendum
      .uncertifiedSystem true = false ∧
    article64_1InformationSystemPermitted .federalElectionOrRussianReferendum
      .gasVybory false = true := by
  decide

/-! Paragraph 13: the approved procedure is complete only if it provides
for enrolment/application and withdrawal, identity verification,
participation, observation and the determination of results. -/

structure Article64_1ProcedureContents where
  applicationOrNoApplicationRule : Option Bool
  applicationWithdrawalRule : Option Bool
  participantListRule : Option Bool
  authenticationAndIdentificationRule : Option Bool
  voterParticipationRule : Option Bool
  observationAndObserverAppointmentRule : Option Bool
  resultDeterminationAndAccountingRule : Option Bool
  deriving Repr

def article64_1ProcedureContentsAssessment
    (facts : Article64_1ProcedureContents) : Assessment :=
  allRequired
    [facts.applicationOrNoApplicationRule,
     facts.applicationWithdrawalRule, facts.participantListRule,
     facts.authenticationAndIdentificationRule,
     facts.voterParticipationRule,
     facts.observationAndObserverAppointmentRule,
     facts.resultDeterminationAndAccountingRule]

/-! Paragraph 13.1: when remote and ordinary electronic voting are both
conducted in a subject, the approved procedure may provide for combining
their totals. It is not a mandatory default. -/

def article64_1CombinedElectronicTotalsMayBeIncluded
    (remoteAndOrdinaryElectronicVotingBothConducted : Bool)
    (approvedProcedureProvidesCombination : Bool) : Bool :=
  remoteAndOrdinaryElectronicVotingBothConducted &&
    approvedProcedureProvidesCombination

theorem article64_1_combined_totals_require_procedure_rule :
    article64_1CombinedElectronicTotalsMayBeIncluded true true = true ∧
    article64_1CombinedElectronicTotalsMayBeIncluded true false = false ∧
    article64_1CombinedElectronicTotalsMayBeIncluded false true = false := by
  decide

/-! Paragraphs 14–16: a remote voter is excluded from the ordinary polling
list, authenticates on the authorised portal, anonymises before voting,
cannot change the cast choice and cannot receive a paper ballot after
obtaining access to the remote voting system. -/

structure Article64_1VoterRouteCase where
  includedInRemoteVoterList : Option Bool
  excludedFromOrdinaryVoterList : Option Bool
  authenticatedAndIdentified : Option Bool
  anonymityStageCompletedBeforeBallot : Option Bool
  repeatVotePrevented : Option Bool
  paperBallotAtPollingPlacePrevented : Option Bool
  deriving Repr

def article64_1VoterRouteAssessment
    (facts : Article64_1VoterRouteCase) : Assessment :=
  match facts.includedInRemoteVoterList with
  | some false => .notApplicable
  | some true =>
      allRequired
        [facts.excludedFromOrdinaryVoterList,
         facts.authenticatedAndIdentified,
         facts.anonymityStageCompletedBeforeBallot,
         facts.repeatVotePrevented,
         facts.paperBallotAtPollingPlacePrevented]
  | none => .unresolved

theorem article64_1_remote_voter_must_not_receive_second_ballot :
    article64_1VoterRouteAssessment
      { includedInRemoteVoterList := some true,
        excludedFromOrdinaryVoterList := some true,
        authenticatedAndIdentified := some true,
        anonymityStageCompletedBeforeBallot := some true,
        repeatVotePrevented := some true,
        paperBallotAtPollingPlacePrevented := some false } = .violated ∧
    article64_1VoterRouteAssessment
      { includedInRemoteVoterList := some true,
        excludedFromOrdinaryVoterList := some true,
        authenticatedAndIdentified := some true,
        anonymityStageCompletedBeforeBallot := some true,
        repeatVotePrevented := some true,
        paperBallotAtPollingPlacePrevented := some true } = .satisfied := by
  decide

/-! Paragraphs 17–18: encrypted vote data is immutable; the encryption key
is not a decryption key; after voting, a separate decryption key is used.
The vote must not be linkable to the participant's personal data. -/

structure Article64_1CryptographicSafeguards where
  voteAnonymisedBeforeEncryption : Option Bool
  encryptedImmediatelyAfterFormation : Option Bool
  storedInImmutableBlockChain : Option Bool
  encryptionKeyCannotDecrypt : Option Bool
  decryptionOccursOnlyAfterVotingEnds : Option Bool
  separateDecryptionKeyUsed : Option Bool
  deriving Repr

def article64_1CryptographicSafeguardsAssessment
    (facts : Article64_1CryptographicSafeguards) : Assessment :=
  allRequired
    [facts.voteAnonymisedBeforeEncryption,
     facts.encryptedImmediatelyAfterFormation,
     facts.storedInImmutableBlockChain,
     facts.encryptionKeyCannotDecrypt,
     facts.decryptionOccursOnlyAfterVotingEnds,
     facts.separateDecryptionKeyUsed]

def article64_1IdentityVoteLinkageProhibitedAssessment
    (personalDataCannotBeLinkedToVote : Option Bool)
    (storedVoteResultsRemainUnchanged : Option Bool) : Assessment :=
  allRequired [personalDataCannotBeLinkedToVote, storedVoteResultsRemainUnchanged]

theorem article64_1_encryption_and_anonymity_are_cumulative :
    article64_1CryptographicSafeguardsAssessment
      { voteAnonymisedBeforeEncryption := some true,
        encryptedImmediatelyAfterFormation := some true,
        storedInImmutableBlockChain := some true,
        encryptionKeyCannotDecrypt := some true,
        decryptionOccursOnlyAfterVotingEnds := some true,
        separateDecryptionKeyUsed := some true } = .satisfied ∧
    article64_1CryptographicSafeguardsAssessment
      { voteAnonymisedBeforeEncryption := some true,
        encryptedImmediatelyAfterFormation := some true,
        storedInImmutableBlockChain := some true,
        encryptionKeyCannotDecrypt := some false,
        decryptionOccursOnlyAfterVotingEnds := some true,
        separateDecryptionKeyUsed := some true } = .violated := by
  decide

/-! Paragraphs 19–20: the state information system must meet statutory
information-security requirements, and processing may occur only for
implementation of electoral and referendum rights. -/

structure Article64_1InformationSecurityCase where
  federalSecurityRequirementsSatisfied : Option Bool
  technicalProtectionRequirementsSatisfied : Option Bool
  processingLimitedToElectoralOrReferendumPurpose : Option Bool
  deriving Repr

def article64_1InformationSecurityAssessment
    (facts : Article64_1InformationSecurityCase) : Assessment :=
  allRequired
    [facts.federalSecurityRequirementsSatisfied,
     facts.technicalProtectionRequirementsSatisfied,
     facts.processingLimitedToElectoralOrReferendumPurpose]

/-! Observation must remain possible during organisation, conduct and
determination of remote-voting results, in a form adapted to the technology. -/

structure Article64_1ObservationCase where
  observersCanObserveOrganisation : Option Bool
  observersCanObserveRemoteVoting : Option Bool
  observersCanObserveResultDetermination : Option Bool
  observerAppointmentProcedureEstablished : Option Bool
  deriving Repr

def article64_1ObservationAssessment
    (facts : Article64_1ObservationCase) : Assessment :=
  allRequired
    [facts.observersCanObserveOrganisation,
     facts.observersCanObserveRemoteVoting,
     facts.observersCanObserveResultDetermination,
     facts.observerAppointmentProcedureEstablished]

end RFElectionLaw.Article64_1Semantics
