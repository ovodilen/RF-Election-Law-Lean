import RFElectionLaw.Article60
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 60 of Federal Law 67-FZ.

The model separates the audit service's statutory purpose, where it is
created, secondment of specialists, their employment guarantees, commission
governance, each category of assigned audit power, information requests and
the mandatory response deadlines, and use of GAS "Vybory".

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/ef6f820e0b4acd60193e1beddaff44c738fc0803/

The consolidated repository text remains a user-supplied HTTP copy without
TLS authentication. Appointments, commission requests, staff secondments,
financial records and authority responses remain external facts. Unknowns
remain unresolved. No data/coverage.json changes.
-/

namespace RFElectionLaw.Article60Semantics

open RFElectionLaw.Article19Semantics

def article60SemanticProvisionIds : List String :=
  [
    "article-60/paragraph-1",
    "article-60/paragraph-2",
    "article-60/paragraph-3",
    "article-60/paragraph-4",
    "article-60/paragraph-5",
    "article-60/paragraph-5.a",
    "article-60/paragraph-5.b",
    "article-60/paragraph-5.v",
    "article-60/paragraph-5.g",
    "article-60/paragraph-5.d",
    "article-60/paragraph-5.e",
    "article-60/paragraph-5.zh",
    "article-60/paragraph-5.z",
    "article-60/paragraph-6"
  ]

theorem article60_semantic_inventory_matches_structural_coverage :
    article60SemanticProvisionIds = RFElectionLaw.article60Coverage.expectedProvisionIds := by
  decide

theorem article60_structural_coverage_is_valid :
    RFElectionLaw.article60Coverage.valid = true := by
  decide

def article60Version99Applies (appointmentAfter15May2024 : Bool) : Bool :=
  appointmentAfter15May2024

/-! Paragraph 1: the service's purpose is not limited to checking candidate
funds. It includes targeted budget use, fund sources/accounting/spending,
financial reports, and accuracy of the candidate asset and income
information cross-referenced in Article 33. -/

structure Article60ServicePurposeCase where
  serviceCreated : Option Bool
  controlsTargetedUseOfCommissionBudgetFunds : Option Bool
  checksSourcesAndUseOfCampaignFunds : Option Bool
  checksAccountingOfCampaignFunds : Option Bool
  verifiesFinancialReports : Option Bool
  organisesCandidateIncomeAssetAndExpenseChecks : Option Bool
  checksArticle33Paragraph33Requirements : Option Bool
  deriving Repr

def article60ServicePurposeAssessment
    (facts : Article60ServicePurposeCase) : Assessment :=
  match facts.serviceCreated with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.controlsTargetedUseOfCommissionBudgetFunds
        , facts.checksSourcesAndUseOfCampaignFunds
        , facts.checksAccountingOfCampaignFunds
        , facts.verifiesFinancialReports
        , facts.organisesCandidateIncomeAssetAndExpenseChecks
        , facts.checksArticle33Paragraph33Requirements
        ]
  | none => .unresolved

/-! Paragraph 2: placement of a service depends on election level. Public
authorities and institutions receiving a commission request must second
specialists within one month after official publication of the appointment
decision. The commission determines the period, capped at six months. -/

inductive Article60CommissionLevel where
  | centralElectionCommission
  | regionalElectionCommission
  | stateDumaConstituencyCommission
  | federalTerritoryOrganisingCommission
  | otherCommissionExpresslyProvidedByLaw
  deriving BEq, DecidableEq, Repr

def article60ServicePlacementIsStatutory
    (level : Article60CommissionLevel) : Bool :=
  match level with
  | .centralElectionCommission => true
  | .regionalElectionCommission => true
  | .stateDumaConstituencyCommission => true
  | .federalTerritoryOrganisingCommission => true
  | .otherCommissionExpresslyProvidedByLaw => true

def article60SpecialistSecondmentDeadlineMet (monthsAfterOfficialPublication : Nat) : Bool :=
  decide (monthsAfterOfficialPublication ≤ 1)

def article60SpecialistSecondmentDurationWithinSixMonths (months : Nat) : Bool :=
  decide (months ≤ 6)

structure Article60SpecialistSecondmentCase where
  commissionLevel : Article60CommissionLevel
  commissionRequestedSpecialist : Option Bool
  sendingOrganisationIsWithinStatutoryScope : Option Bool
  specialistSeconded : Option Bool
  monthsAfterOfficialPublicationOfAppointmentDecision : Option Nat
  secondmentDurationMonths : Option Nat
  deriving Repr

def article60SpecialistSecondmentAssessment
    (facts : Article60SpecialistSecondmentCase) : Assessment :=
  match facts.commissionRequestedSpecialist,
        facts.sendingOrganisationIsWithinStatutoryScope with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ some (article60ServicePlacementIsStatutory facts.commissionLevel)
        , facts.monthsAfterOfficialPublicationOfAppointmentDecision.map
            article60SpecialistSecondmentDeadlineMet
        , facts.specialistSeconded
        , facts.secondmentDurationMonths.map
            article60SpecialistSecondmentDurationWithinSixMonths
        ]
  | _, _ => .unresolved

theorem article60_specialist_secondment_deadline_and_duration_are_bounded :
    article60SpecialistSecondmentDeadlineMet 1 = true ∧
    article60SpecialistSecondmentDeadlineMet 2 = false ∧
    article60SpecialistSecondmentDurationWithinSixMonths 6 = true ∧
    article60SpecialistSecondmentDurationWithinSixMonths 7 = false ∧
    article60SpecialistSecondmentAssessment
      { commissionLevel := .centralElectionCommission
        commissionRequestedSpecialist := some true
        sendingOrganisationIsWithinStatutoryScope := some true
        specialistSeconded := some true
        monthsAfterOfficialPublicationOfAppointmentDecision := some 1
        secondmentDurationMonths := some 6 } = .satisfied ∧
    article60SpecialistSecondmentAssessment
      { commissionLevel := .regionalElectionCommission
        commissionRequestedSpecialist := some true
        sendingOrganisationIsWithinStatutoryScope := some true
        specialistSeconded := some true
        monthsAfterOfficialPublicationOfAppointmentDecision := some 2
        secondmentDurationMonths := some 6 } = .violated := by
  decide

/-! Paragraph 3: while assigned to the audit service, specialists are
released from their ordinary work; their position, salary and other
payments at the primary workplace are retained. A campaign-funded
additional remuneration is optional, not a mandatory element. -/

structure Article60SpecialistEmploymentGuaranteeCase where
  specialistWorksInAuditService : Option Bool
  releasedFromOrdinaryWork : Option Bool
  positionRetained : Option Bool
  salaryRetained : Option Bool
  otherPrimaryWorkPaymentsRetained : Option Bool
  deriving Repr

def article60SpecialistEmploymentGuaranteeAssessment
    (facts : Article60SpecialistEmploymentGuaranteeCase) : Assessment :=
  match facts.specialistWorksInAuditService with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ facts.releasedFromOrdinaryWork
        , facts.positionRetained
        , facts.salaryRetained
        , facts.otherPrimaryWorkPaymentsRetained
        ]
  | none => .unresolved

/-! Paragraph 4: the corresponding commission approves the service
regulation and itself provides organisational, legal, material and
technical support. -/

def article60CommissionGovernanceAssessment
    (serviceExists : Option Bool)
    (regulationApprovedByCorrespondingCommission : Option Bool)
    (organisationalSupportProvided : Option Bool)
    (legalSupportProvided : Option Bool)
    (materialTechnicalSupportProvided : Option Bool) : Assessment :=
  match serviceExists with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ regulationApprovedByCorrespondingCommission
        , organisationalSupportProvided
        , legalSupportProvided
        , materialTechnicalSupportProvided
        ]
  | none => .unresolved

/-! Paragraph 5 and subparagraphs (a)–(z): these are powers exercised on
commission assignment, not a rule that every listed investigation must
occur in every campaign. Each task remains independently classified. -/

inductive Article60ControlTask where
  | verifyCandidateAndAssociationFinancialReports
  | verifyCandidateAssetIncomeExpenseDeclarations
  | controlAgitationAndOtherCampaignFinancing
  | requestInformationFromCampaignActorsAndCommissions
  | requestInformationFromAuthoritiesOrganisationsAndCitizens
  | documentViolationsAndProposeReferral
  | proposeLiabilityMeasures
  | engageExperts
  | other
  deriving BEq, DecidableEq, Repr

def article60TaskWithinStatutoryPowers (task : Article60ControlTask) : Bool :=
  match task with
  | .verifyCandidateAndAssociationFinancialReports => true
  | .verifyCandidateAssetIncomeExpenseDeclarations => true
  | .controlAgitationAndOtherCampaignFinancing => true
  | .requestInformationFromCampaignActorsAndCommissions => true
  | .requestInformationFromAuthoritiesOrganisationsAndCitizens => true
  | .documentViolationsAndProposeReferral => true
  | .proposeLiabilityMeasures => true
  | .engageExperts => true
  | .other => false

def article60AssignedTaskAssessment
    (commissionAssignedTask : Option Bool)
    (task : Article60ControlTask) : Assessment :=
  match commissionAssignedTask with
  | some false => .notApplicable
  | some true => assessmentOf (some (article60TaskWithinStatutoryPowers task))
  | none => .unresolved

theorem article60_control_powers_are_closed_to_the_listed_tasks :
    article60TaskWithinStatutoryPowers .verifyCandidateAndAssociationFinancialReports = true ∧
    article60TaskWithinStatutoryPowers .verifyCandidateAssetIncomeExpenseDeclarations = true ∧
    article60TaskWithinStatutoryPowers .controlAgitationAndOtherCampaignFinancing = true ∧
    article60TaskWithinStatutoryPowers .requestInformationFromAuthoritiesOrganisationsAndCitizens = true ∧
    article60TaskWithinStatutoryPowers .documentViolationsAndProposeReferral = true ∧
    article60TaskWithinStatutoryPowers .engageExperts = true ∧
    article60AssignedTaskAssessment (some true) .other = .violated ∧
    article60AssignedTaskAssessment (some false) .other = .notApplicable := by
  decide

/-! Subparagraph (d): authorities, organisations of any ownership form and
citizens must answer service requests and provide requested election-
finance material within ten days; a request made five or fewer days before
voting or on voting day requires an immediate answer. -/

def article60InformationResponseDeadlineMet
    (daysAfterRequest daysUntilVoting : Nat)
    (responseProvidedImmediately : Bool) : Bool :=
  if daysUntilVoting ≤ 5 then responseProvidedImmediately
  else decide (daysAfterRequest ≤ 10)

structure Article60InformationRequestCase where
  requestMadeByAuditService : Option Bool
  requestWithinServiceCompetence : Option Bool
  recipientIsCoveredAuthorityOrganisationOrCitizen : Option Bool
  requestedInformationRelatesToElectionFinance : Option Bool
  responseProvided : Option Bool
  daysAfterRequest : Option Nat
  daysUntilVotingWhenRequestMade : Option Nat
  responseProvidedImmediately : Option Bool
  deriving Repr

def article60InformationRequestAssessment
    (facts : Article60InformationRequestCase) : Assessment :=
  match facts.requestMadeByAuditService,
        facts.requestWithinServiceCompetence,
        facts.recipientIsCoveredAuthorityOrganisationOrCitizen with
  | some false, _, _ => .notApplicable
  | _, some false, _ => .notApplicable
  | _, _, some false => .notApplicable
  | some true, some true, some true =>
      allRequired
        [ facts.requestedInformationRelatesToElectionFinance
        , facts.responseProvided
        , match facts.daysAfterRequest, facts.daysUntilVotingWhenRequestMade,
                facts.responseProvidedImmediately with
          | some elapsed, some untilVoting, some immediate =>
              some (article60InformationResponseDeadlineMet elapsed untilVoting immediate)
          | _, _, _ => none
        ]
  | _, _, _ => .unresolved

theorem article60_information_request_response_deadlines_are_exact :
    article60InformationResponseDeadlineMet 10 6 false = true ∧
    article60InformationResponseDeadlineMet 11 6 false = false ∧
    article60InformationResponseDeadlineMet 0 5 true = true ∧
    article60InformationResponseDeadlineMet 0 5 false = false ∧
    article60InformationResponseDeadlineMet 0 0 true = true ∧
    article60InformationResponseDeadlineMet 1 0 false = false ∧
    article60InformationRequestAssessment
      { requestMadeByAuditService := some true
        requestWithinServiceCompetence := some true
        recipientIsCoveredAuthorityOrganisationOrCitizen := some true
        requestedInformationRelatesToElectionFinance := some true
        responseProvided := some true
        daysAfterRequest := some 1
        daysUntilVotingWhenRequestMade := some 5
        responseProvidedImmediately := some true } = .satisfied ∧
    article60InformationRequestAssessment
      { requestMadeByAuditService := some true
        requestWithinServiceCompetence := some true
        recipientIsCoveredAuthorityOrganisationOrCitizen := some true
        requestedInformationRelatesToElectionFinance := some true
        responseProvided := some true
        daysAfterRequest := some 1
        daysUntilVotingWhenRequestMade := some 5
        responseProvidedImmediately := some false } = .violated := by
  decide

/-! Subparagraphs (e), (zh) and (z): the service documents violations and
makes proposals to the commission; it does not itself impose sanctions.
The commission decides whether to refer materials or apply measures, and
experts may be engaged for checks and opinions. -/

def article60ViolationDocumentationAssessment
    (financingViolationEstablished : Option Bool)
    (violationDocumentsPrepared : Option Bool)
    (referralProposalSubmittedToCommission : Option Bool) : Assessment :=
  match financingViolationEstablished with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ violationDocumentsPrepared
        , referralProposalSubmittedToCommission
        ]
  | none => .unresolved

def article60CommissionMeasuresAssessment
    (serviceProposalSubmitted : Option Bool)
    (commissionConsideredProposal : Option Bool)
    (commissionDecisionOnReferralOrLiability : Option Bool) : Assessment :=
  match serviceProposalSubmitted with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ commissionConsideredProposal
        , commissionDecisionOnReferralOrLiability
        ]
  | none => .unresolved

def article60ExpertEngagementAssessment
    (expertEngagementNeeded : Option Bool)
    (expertsEngagedForAuditOrOpinion : Option Bool) : Assessment :=
  match expertEngagementNeeded with
  | some false => .notApplicable
  | some true => assessmentOf expertsEngagedForAuditOrOpinion
  | none => .unresolved

/-! Paragraph 6: the audit service is permitted to use the State Automated
System "Vybory" when exercising its statutory powers. This is a permission,
not a mandatory requirement to use the system in every review. -/

def article60GasVyboryUseIsPermitted
    (auditServiceExercisesStatutoryPowers : Option Bool)
    (usesGasVybory : Option Bool) : Assessment :=
  match auditServiceExercisesStatutoryPowers, usesGasVybory with
  | some false, _ => .notApplicable
  | some true, some true => .satisfied
  | some true, some false => .satisfied
  | some true, none => .unresolved
  | none, _ => .unresolved

theorem article60_gas_vybory_is_permission_not_a_duty :
    article60GasVyboryUseIsPermitted (some true) (some true) = .satisfied ∧
    article60GasVyboryUseIsPermitted (some true) (some false) = .satisfied ∧
    article60GasVyboryUseIsPermitted (some false) none = .notApplicable := by
  decide

end RFElectionLaw.Article60Semantics
