import RFElectionLaw.Article43
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 43 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/2166982e05a363b3f22d655effa2d62c2933deaa/

Temporal notes in the current text:
- The version amended by Federal Law 99-FZ of 15 May 2024 applies to
  legal relations arising from elections/referenda appointed after that date.
  The new foreign-agent and extremist/terrorist-register disqualifications
  are therefore date-conditioned.
- Paragraph 3 is noted as amended by Federal Law 184-FZ of 29 May 2023
  for elections appointed after that date. Its temporal scope is kept
  explicit rather than retroactively assumed.

The archive is a user-supplied HTTP copy without TLS authentication.
The module models legal predicates and supplied facts; it does not
authenticate appointments, consents, employment orders, registers or
commission decisions. It does not update data/coverage.json.
-/

namespace RFElectionLaw.Article43Semantics

open RFElectionLaw.Article19Semantics

def article43SemanticProvisionIds : List String :=
  [ "article-43/paragraph-1"
  , "article-43/paragraph-2"
  , "article-43/paragraph-3"
  , "article-43/paragraph-4"
  ]

theorem article43_semantic_inventory_matches_structural_coverage :
    article43SemanticProvisionIds = RFElectionLaw.article43Coverage.expectedProvisionIds := by
  decide

theorem article43_structural_coverage_is_valid :
    RFElectionLaw.article43Coverage.valid = true := by
  decide

/-! Paragraph 1: a candidate or nominating association may appoint trusted
persons. The commission registers them within five days after receiving
the written appointment submission and the citizens' own consent statements. -/

structure Article43TrustedPersonAppointmentCase where
  appointedByCandidateOrNominatingAssociation : Option Bool
  writtenAppointmentStatementReceived : Option Bool
  personalConsentStatementReceived : Option Bool
  daysFromCompleteSubmissionToCommissionDecision : Option Nat
  commissionRegisteredTrustedPerson : Option Bool
  deriving Repr

def article43TrustedPersonAppointmentAssessment
    (electionAppointedAfter15May2024 : Option Bool)
    (facts : Article43TrustedPersonAppointmentCase) : Assessment :=
  match electionAppointedAfter15May2024 with
  | some false => .notApplicable
  | some true =>
      match facts.appointedByCandidateOrNominatingAssociation with
      | some false => .violated
      | some true =>
          allRequired
            [ facts.writtenAppointmentStatementReceived
            , facts.personalConsentStatementReceived
            , Option.map (fun days => days ≤ 5)
                facts.daysFromCompleteSubmissionToCommissionDecision
            , facts.commissionRegisteredTrustedPerson
            ]
      | none => .unresolved
  | none => .unresolved

theorem article43_paragraph_1_appointment_and_five_day_registration :
    article43TrustedPersonAppointmentAssessment (some true)
      { appointedByCandidateOrNominatingAssociation := some true
        writtenAppointmentStatementReceived := some true
        personalConsentStatementReceived := some true
        daysFromCompleteSubmissionToCommissionDecision := some 5
        commissionRegisteredTrustedPerson := some true } = .satisfied ∧
    article43TrustedPersonAppointmentAssessment (some true)
      { appointedByCandidateOrNominatingAssociation := some true
        writtenAppointmentStatementReceived := some true
        personalConsentStatementReceived := some true
        daysFromCompleteSubmissionToCommissionDecision := some 6
        commissionRegisteredTrustedPerson := some true } = .violated ∧
    article43TrustedPersonAppointmentAssessment (some true)
      { appointedByCandidateOrNominatingAssociation := some true
        writtenAppointmentStatementReceived := some true
        personalConsentStatementReceived := some false
        daysFromCompleteSubmissionToCommissionDecision := some 1
        commissionRegisteredTrustedPerson := some true } = .violated ∧
    article43TrustedPersonAppointmentAssessment (some true)
      { appointedByCandidateOrNominatingAssociation := some true
        writtenAppointmentStatementReceived := some true
        personalConsentStatementReceived := none
        daysFromCompleteSubmissionToCommissionDecision := some 1
        commissionRegisteredTrustedPerson := some true } = .unresolved ∧
    article43TrustedPersonAppointmentAssessment (some false)
      { appointedByCandidateOrNominatingAssociation := some true
        writtenAppointmentStatementReceived := some true
        personalConsentStatementReceived := some true
        daysFromCompleteSubmissionToCommissionDecision := some 5
        commissionRegisteredTrustedPerson := some true } = .notApplicable := by
  decide

/-! Paragraph 2: candidates, holders of state/elected municipal positions,
heads of local administrations and election-commission apparatus employees
are disqualified. From elections/referenda appointed after 15 May 2024,
foreign agents and persons in the statutory extremist/terrorist-activity
register are disqualified as well. State/municipal servants are separately
eligible if released from service duties and their order is submitted. -/

inductive Article43DisqualifyingCategory where
  | candidate
  | stateOrElectedMunicipalOfficeHolder
  | localAdministrationHead
  | electionCommissionApparatusEmployee
  | foreignAgent
  | extremistOrTerroristRegisterPerson
  deriving BEq, DecidableEq, Repr

def article43CategoryDisqualificationApplies
    (electionAppointedAfter15May2024 : Option Bool)
    (category : Article43DisqualifyingCategory)
    (personHasCategory : Option Bool) : Option Bool :=
  match personHasCategory with
  | some false => some false
  | some true =>
      match category with
      | .candidate
      | .stateOrElectedMunicipalOfficeHolder
      | .localAdministrationHead
      | .electionCommissionApparatusEmployee => some true
      | .foreignAgent
      | .extremistOrTerroristRegisterPerson => electionAppointedAfter15May2024
  | none => none

structure Article43TrustedPersonEligibilityCase where
  electionAppointedAfter15May2024 : Option Bool
  isCandidate : Option Bool
  stateOrElectedMunicipalOfficeHolder : Option Bool
  localAdministrationHead : Option Bool
  electionCommissionApparatusEmployee : Option Bool
  foreignAgent : Option Bool
  extremistOrTerroristRegisterPerson : Option Bool
  stateOrMunicipalServant : Option Bool
  releasedFromServiceDuties : Option Bool
  orderOfReleaseSubmittedToCommission : Option Bool
  deriving Repr

def article43TrustedPersonEligibilityAssessment
    (facts : Article43TrustedPersonEligibilityCase) : Assessment :=
  match facts.electionAppointedAfter15May2024 with
  | some false => .notApplicable
  | some true =>
      let disqualifications :=
        allRequired
          [ Option.map not facts.isCandidate
          , Option.map not facts.stateOrElectedMunicipalOfficeHolder
          , Option.map not facts.localAdministrationHead
          , Option.map not facts.electionCommissionApparatusEmployee
          , Option.map not (article43CategoryDisqualificationApplies
              facts.electionAppointedAfter15May2024 .foreignAgent facts.foreignAgent)
          , Option.map not (article43CategoryDisqualificationApplies
              facts.electionAppointedAfter15May2024 .extremistOrTerroristRegisterPerson
              facts.extremistOrTerroristRegisterPerson)
          ]
      let serviceCondition : Assessment :=
        match facts.stateOrMunicipalServant with
        | some false => RFElectionLaw.Semantics.Assessment.satisfied
        | some true =>
            allRequired
              [ facts.releasedFromServiceDuties
              , facts.orderOfReleaseSubmittedToCommission
              ]
        | none => RFElectionLaw.Semantics.Assessment.unresolved
      allRequired
        [ match disqualifications with
          | .satisfied => some true
          | .violated => some false
          | .unresolved => none
          | .notApplicable => none
        , match serviceCondition with
          | .satisfied => some true
          | .violated => some false
          | .unresolved => none
          | .notApplicable => none
        ]
  | none => .unresolved

theorem article43_paragraph_2_disqualification_categories_and_service_exception :
    article43CategoryDisqualificationApplies (some true) .foreignAgent (some true) = some true ∧
    article43CategoryDisqualificationApplies (some false) .foreignAgent (some true) = some false ∧
    article43CategoryDisqualificationApplies (some true) .candidate (some true) = some true ∧
    article43TrustedPersonEligibilityAssessment
      { electionAppointedAfter15May2024 := some true
        isCandidate := some false
        stateOrElectedMunicipalOfficeHolder := some false
        localAdministrationHead := some false
        electionCommissionApparatusEmployee := some false
        foreignAgent := some false
        extremistOrTerroristRegisterPerson := some false
        stateOrMunicipalServant := some true
        releasedFromServiceDuties := some true
        orderOfReleaseSubmittedToCommission := some true } = .satisfied ∧
    article43TrustedPersonEligibilityAssessment
      { electionAppointedAfter15May2024 := some true
        isCandidate := some false
        stateOrElectedMunicipalOfficeHolder := some false
        localAdministrationHead := some false
        electionCommissionApparatusEmployee := some false
        foreignAgent := some true
        extremistOrTerroristRegisterPerson := some false
        stateOrMunicipalServant := some false
        releasedFromServiceDuties := none
        orderOfReleaseSubmittedToCommission := none } = .violated ∧
    article43TrustedPersonEligibilityAssessment
      { electionAppointedAfter15May2024 := some true
        isCandidate := some false
        stateOrElectedMunicipalOfficeHolder := some false
        localAdministrationHead := some false
        electionCommissionApparatusEmployee := some false
        foreignAgent := some false
        extremistOrTerroristRegisterPerson := some false
        stateOrMunicipalServant := some true
        releasedFromServiceDuties := some false
        orderOfReleaseSubmittedToCommission := some true } = .violated := by
  decide

/-! Paragraph 3: a trusted person receives an identification certificate,
may campaign for the appointing candidate/association, does not have
observer powers, and may request unpaid leave from the employer. The
number of trusted persons is fixed by the applicable law. The amendment
version applies only to elections appointed after 29 May 2023. -/

def article43Paragraph3VersionApplicabilityAssessment
    (electionAppointedAfter29May2023 : Option Bool) : Assessment :=
  match electionAppointedAfter29May2023 with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

structure Article43TrustedPersonActivityCase where
  paragraph3CurrentVersionApplies : Option Bool
  identificationCertificateIssued : Option Bool
  campaignActivityOccurs : Option Bool
  activityInFavorOfAppointer : Option Bool
  observerPowersNotConferred : Option Bool
  unpaidLeaveRequested : Option Bool
  unpaidLeaveProvidedWhenRequested : Option Bool
  numberOfTrustedPersonsSetByApplicableLaw : Option Bool
  deriving Repr

def article43TrustedPersonActivityAssessment
    (facts : Article43TrustedPersonActivityCase) : Assessment :=
  match facts.paragraph3CurrentVersionApplies with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.identificationCertificateIssued
        , match facts.campaignActivityOccurs with
          | some false => some true
          | some true => facts.activityInFavorOfAppointer
          | none => none
        , facts.observerPowersNotConferred
        , match facts.unpaidLeaveRequested with
          | some false => some true
          | some true => facts.unpaidLeaveProvidedWhenRequested
          | none => none
        , facts.numberOfTrustedPersonsSetByApplicableLaw
        ]
  | none => .unresolved

def article43TrustedPersonRevocationAssessment
    (appointingCandidateOrAssociationRevokedAppointment : Option Bool)
    (commissionAnnulledCertificate : Option Bool) : Assessment :=
  match appointingCandidateOrAssociationRevokedAppointment with
  | some false => .notApplicable
  | some true => assessmentOf commissionAnnulledCertificate
  | none => .unresolved

theorem article43_paragraph_3_certificate_campaign_leave_and_revocation :
    article43Paragraph3VersionApplicabilityAssessment (some true) = .satisfied ∧
    article43Paragraph3VersionApplicabilityAssessment (some false) = .notApplicable ∧
    article43TrustedPersonActivityAssessment
      { paragraph3CurrentVersionApplies := some true
        identificationCertificateIssued := some true
        campaignActivityOccurs := some true
        activityInFavorOfAppointer := some true
        observerPowersNotConferred := some true
        unpaidLeaveRequested := some true
        unpaidLeaveProvidedWhenRequested := some true
        numberOfTrustedPersonsSetByApplicableLaw := some true } = .satisfied ∧
    article43TrustedPersonActivityAssessment
      { paragraph3CurrentVersionApplies := some true
        identificationCertificateIssued := some true
        campaignActivityOccurs := some true
        activityInFavorOfAppointer := some true
        observerPowersNotConferred := some false
        unpaidLeaveRequested := some false
        unpaidLeaveProvidedWhenRequested := none
        numberOfTrustedPersonsSetByApplicableLaw := some true } = .violated ∧
    article43TrustedPersonActivityAssessment
      { paragraph3CurrentVersionApplies := some true
        identificationCertificateIssued := some true
        campaignActivityOccurs := some false
        activityInFavorOfAppointer := none
        observerPowersNotConferred := some true
        unpaidLeaveRequested := some false
        unpaidLeaveProvidedWhenRequested := none
        numberOfTrustedPersonsSetByApplicableLaw := some true } = .satisfied ∧
    article43TrustedPersonRevocationAssessment (some true) (some true) = .satisfied ∧
    article43TrustedPersonRevocationAssessment (some true) (some false) = .violated ∧
    article43TrustedPersonRevocationAssessment (some false) none = .notApplicable := by
  decide

/-! Paragraph 4: powers end when the campaign period ends, on an early
decision of the appointing candidate/association, or when the appointing
candidate (or the list candidates represented by an association) lose
candidate status. -/

structure Article43TrustedPersonTerminationCase where
  agitationPeriodEnded : Option Bool
  appointingCandidateOrAssociationDecidedEarlyTermination : Option Bool
  appointingCandidateLostStatus : Option Bool
  candidatesInNominatingAssociationListLostStatus : Option Bool
  deriving Repr

def article43TrustedPersonPowersTerminationAssessment
    (electionAppointedAfter29May2023 : Option Bool)
    (facts : Article43TrustedPersonTerminationCase) : Assessment :=
  match electionAppointedAfter29May2023 with
  | some false => .notApplicable
  | some true =>
      anyGround
        [ facts.agitationPeriodEnded
        , facts.appointingCandidateOrAssociationDecidedEarlyTermination
        , facts.appointingCandidateLostStatus
        , facts.candidatesInNominatingAssociationListLostStatus
        ]
  | none => .unresolved

theorem article43_paragraph_4_trusted_person_powers_terminate_on_statutory_events :
    article43TrustedPersonPowersTerminationAssessment (some true)
      { agitationPeriodEnded := some true
        appointingCandidateOrAssociationDecidedEarlyTermination := some false
        appointingCandidateLostStatus := some false
        candidatesInNominatingAssociationListLostStatus := some false } = .satisfied ∧
    article43TrustedPersonPowersTerminationAssessment (some true)
      { agitationPeriodEnded := some false
        appointingCandidateOrAssociationDecidedEarlyTermination := some false
        appointingCandidateLostStatus := some false
        candidatesInNominatingAssociationListLostStatus := some false } = .violated ∧
    article43TrustedPersonPowersTerminationAssessment (some true)
      { agitationPeriodEnded := none
        appointingCandidateOrAssociationDecidedEarlyTermination := some false
        appointingCandidateLostStatus := some false
        candidatesInNominatingAssociationListLostStatus := some false } = .unresolved ∧
    article43TrustedPersonPowersTerminationAssessment (some false)
      { agitationPeriodEnded := some true
        appointingCandidateOrAssociationDecidedEarlyTermination := some false
        appointingCandidateLostStatus := some false
        candidatesInNominatingAssociationListLostStatus := some false } = .notApplicable := by
  decide

end RFElectionLaw.Article43Semantics
