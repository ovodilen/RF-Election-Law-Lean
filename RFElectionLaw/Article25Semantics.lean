import RFElectionLaw.Article25
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 25 of Federal Law No. 67-FZ.

Current-text cross-check: ConsultantPlus, edition dated 26 July 2026,
Article 25:
https://www.consultant.ru/document/cons_doc_LAW_37119/9b3b81d562f6cd76b125160b3c359804e81cabbb/

Paragraphs 4 and 5 are repealed. The repository's base text remains a
user-supplied HTTP export without TLS authentication. This module does not
authenticate that export or advance data/coverage.json.
-/

namespace RFElectionLaw.Article25Semantics

open RFElectionLaw.LegalNorm
open RFElectionLaw.Article19Semantics

/-- A conditional requirement remains inactive only on a known false trigger. -/
def requiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

inductive Article25Provision where
  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p7a | p7b | p7_1
  | p7_1a | p7_1b | p7_1v | p8 | p8a | p8b | p8v | p8g | p8d
  | p8e | p8zh | p8z | p8i | p8k | p9
  deriving BEq, DecidableEq, Repr

def provisionId : Article25Provision → String
  | .p1 => "article-25/paragraph-1"
  | .p2 => "article-25/paragraph-2"
  | .p3 => "article-25/paragraph-3"
  | .p4 => "article-25/paragraph-4"
  | .p5 => "article-25/paragraph-5"
  | .p6 => "article-25/paragraph-6"
  | .p7 => "article-25/paragraph-7"
  | .p7a => "article-25/paragraph-7.a"
  | .p7b => "article-25/paragraph-7.b"
  | .p7_1 => "article-25/paragraph-7.1"
  | .p7_1a => "article-25/paragraph-7.1.a"
  | .p7_1b => "article-25/paragraph-7.1.b"
  | .p7_1v => "article-25/paragraph-7.1.v"
  | .p8 => "article-25/paragraph-8"
  | .p8a => "article-25/paragraph-8.a"
  | .p8b => "article-25/paragraph-8.b"
  | .p8v => "article-25/paragraph-8.v"
  | .p8g => "article-25/paragraph-8.g"
  | .p8d => "article-25/paragraph-8.d"
  | .p8e => "article-25/paragraph-8.e"
  | .p8zh => "article-25/paragraph-8.zh"
  | .p8z => "article-25/paragraph-8.z"
  | .p8i => "article-25/paragraph-8.i"
  | .p8k => "article-25/paragraph-8.k"
  | .p9 => "article-25/paragraph-9"

def semanticProvisionInventory : List Article25Provision :=
  [.p1, .p2, .p3, .p4, .p5, .p6, .p7, .p7a, .p7b, .p7_1,
   .p7_1a, .p7_1b, .p7_1v, .p8, .p8a, .p8b, .p8v, .p8g, .p8d,
   .p8e, .p8zh, .p8z, .p8i, .p8k, .p9]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article25_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = RFElectionLaw.article25Coverage.expectedProvisionIds := by
  decide

theorem article25_structural_inventory_is_valid :
    RFElectionLaw.article25Coverage.valid = true := by
  decide

/-! Paragraph 1: a district commission is formed only in legally specified
single- or multi-member districts. The statute permits another commission
to exercise its powers instead of forming a separate district commission. -/

structure Paragraph1Case where
  separateDistrictCommissionFormed : Bool
  lawProvidesForDistrictCommission : Option Bool
  electionUsesSingleOrMultiMemberDistrict : Option Bool
  powersAssignedToAnotherCommission : Option Bool
  lawAllowsAssignmentToAnotherCommission : Option Bool
  deriving Repr

def article25Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  if caseData.separateDistrictCommissionFormed then
    allRequired
      [ caseData.lawProvidesForDistrictCommission
      , caseData.electionUsesSingleOrMultiMemberDistrict
      ]
  else
    match caseData.powersAssignedToAnotherCommission with
    | some true => assessmentOf caseData.lawAllowsAssignmentToAnotherCommission
    | some false =>
        match caseData.lawProvidesForDistrictCommission with
        | some false => .satisfied
        | some true => .violated
        | none => .unresolved
    | none => .unresolved

/-! Paragraph 2: ordinary expiry is two months after official results
publication. The text uses the disjunction of no qualifying counting complaint
and no court proceeding. An appealed election outcome follows the separate
execution-of-decision route. -/

structure Paragraph2Case where
  officialResultsPublished : Option Bool
  monthsSinceOfficialPublication : Nat
  qualifyingCountingComplaintReceivedByHigherCommission : Option Bool
  judicialProceedingOnThoseCountingFactsPending : Option Bool
  electionOutcomeAppealed : Option Bool
  superiorCommissionOrCourtDecisionExecuted : Option Bool
  powersCeasedOnDayAfterDecisionExecution : Option Bool
  powersHaveAlreadyTerminated : Option Bool
  deriving Repr

def article25OrdinaryExpiryTrigger (caseData : Paragraph2Case) : Option Bool :=
  orFact
    (negateFact caseData.qualifyingCountingComplaintReceivedByHigherCommission)
    (negateFact caseData.judicialProceedingOnThoseCountingFactsPending)

def article25Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  match caseData.officialResultsPublished with
  | some false => .notApplicable
  | some true =>
      match caseData.electionOutcomeAppealed with
      | some true =>
          match caseData.superiorCommissionOrCourtDecisionExecuted with
          | some true => assessmentOf caseData.powersCeasedOnDayAfterDecisionExecution
          | some false =>
              match caseData.powersHaveAlreadyTerminated with
              | some false => .satisfied
              | some true => .violated
              | none => .unresolved
          | none => .unresolved
      | some false =>
          match article25OrdinaryExpiryTrigger caseData with
          | some true =>
              match caseData.powersHaveAlreadyTerminated with
              | some terminated =>
                  assessmentOf (some
                    (terminated == (2 ≤ caseData.monthsSinceOfficialPublication)))
              | none => .unresolved
          | some false =>
              match caseData.powersHaveAlreadyTerminated with
              | some false => .satisfied
              | some true => .violated
              | none => .unresolved
          | none => .unresolved
      | none => .unresolved
  | none => .unresolved

/-! Paragraph 3: for elections to subject and local authorities, the number
of deciding-vote district-commission members is set by subject law. -/

structure Paragraph3Case where
  electionIsForSubjectOrLocalGovernment : Bool
  numberOfMembersSetBySubjectLaw : Option Bool
  deriving Repr

def article25Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  if caseData.electionIsForSubjectOrLocalGovernment then
    assessmentOf caseData.numberOfMembersSetBySubjectLaw
  else
    .notApplicable

/-! Paragraphs 4–5 are repealed. Paragraph 6: the higher commission forms
district commissions for subject/local elections using the listed proposal
sources. -/

structure Paragraph6Case where
  electionIsForSubjectOrLocalGovernment : Bool
  formedByHigherCommission : Option Bool
  Article22Paragraph1And2ProposalsConsidered : Option Bool
  municipalRepresentativeBodyProposalsReceived : Option Bool
  municipalRepresentativeBodyProposalsConsidered : Option Bool
  voterAssemblyProposalsReceived : Option Bool
  voterAssemblyProposalsConsidered : Option Bool
  deriving Repr

def article25Paragraph6Assessment (caseData : Paragraph6Case) : Assessment :=
  if !caseData.electionIsForSubjectOrLocalGovernment then
    .notApplicable
  else
    allRequired
      [ caseData.formedByHigherCommission
      , caseData.Article22Paragraph1And2ProposalsConsidered
      , requiredWhen caseData.municipalRepresentativeBodyProposalsReceived
          caseData.municipalRepresentativeBodyProposalsConsidered
      , requiredWhen caseData.voterAssemblyProposalsReceived
          caseData.voterAssemblyProposalsConsidered
      ]

/-! Paragraph 7: at least half the members of a district commission for a
subject-government election must be appointed on the two listed categories
of eligible party proposals. Subparagraphs (a) and (b) keep those grounds
independently testable. -/

structure Paragraph7Case where
  electionIsForSubjectStateBody : Bool
  totalCommissionMembers : Nat
  membersAppointedOnEligiblePartyProposals : Nat
  deriving Repr

def article25Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  if !caseData.electionIsForSubjectStateBody then
    .notApplicable
  else
    assessmentOf (some
      (caseData.totalCommissionMembers > 0 &&
        2 * caseData.membersAppointedOnEligiblePartyProposals ≥
          caseData.totalCommissionMembers))

structure Paragraph7aCase where
  nominationUsedForMandatoryShare : Bool
  federalPartyListAdmittedToDumaMandateDistribution : Option Bool
  deriving Repr

def article25Paragraph7aAssessment (caseData : Paragraph7aCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.federalPartyListAdmittedToDumaMandateDistribution
  else
    .notApplicable

structure Paragraph7bCase where
  nominationUsedForMandatoryShare : Bool
  regionalPartyListAdmittedToSubjectLegislatureMandateDistribution : Option Bool
  deriving Repr

def article25Paragraph7bAssessment (caseData : Paragraph7bCase) : Assessment :=
  if caseData.nominationUsedForMandatoryShare then
    assessmentOf caseData.regionalPartyListAdmittedToSubjectLegislatureMandateDistribution
  else
    .notApplicable

/-! Paragraph 7.1 and subparagraphs (a)-(в): the corresponding half quota
for municipal-election district commissions includes federal, regional and
municipal representative-body party/association sources. -/

structure Paragraph7_1Case where
  electionIsForLocalGovernment : Bool
  totalCommissionMembers : Nat
  membersAppointedOnEligibleProposals : Nat
  deriving Repr

def article25Paragraph7_1Assessment (caseData : Paragraph7_1Case) : Assessment :=
  if !caseData.electionIsForLocalGovernment then
    .notApplicable
  else
    assessmentOf (some
      (caseData.totalCommissionMembers > 0 &&
        2 * caseData.membersAppointedOnEligibleProposals ≥
          caseData.totalCommissionMembers))

structure Paragraph7_1aCase where
  nominationUsedForMunicipalMandatoryShare : Bool
  federalPartyListAdmittedToDumaMandateDistribution : Option Bool
  deriving Repr

def article25Paragraph7_1aAssessment (caseData : Paragraph7_1aCase) : Assessment :=
  if caseData.nominationUsedForMunicipalMandatoryShare then
    assessmentOf caseData.federalPartyListAdmittedToDumaMandateDistribution
  else
    .notApplicable

structure Paragraph7_1bCase where
  nominationUsedForMunicipalMandatoryShare : Bool
  regionalPartyListAdmittedToSubjectLegislatureMandateDistribution : Option Bool
  deriving Repr

def article25Paragraph7_1bAssessment (caseData : Paragraph7_1bCase) : Assessment :=
  if caseData.nominationUsedForMunicipalMandatoryShare then
    assessmentOf caseData.regionalPartyListAdmittedToSubjectLegislatureMandateDistribution
  else
    .notApplicable

structure Paragraph7_1vCase where
  nominationUsedForMunicipalMandatoryShare : Bool
  municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution : Option Bool
  deriving Repr

def article25Paragraph7_1vAssessment (caseData : Paragraph7_1vCase) : Assessment :=
  if caseData.nominationUsedForMunicipalMandatoryShare then
    assessmentOf caseData.municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution
  else
    .notApplicable

/-! Paragraph 8 is the parent of ten district-commission competences. -/

structure Paragraph8aCase where
  electoralRightsControlPerformed : Option Bool
  deriving Repr

def article25Paragraph8aAssessment (caseData : Paragraph8aCase) : Assessment :=
  assessmentOf caseData.electoralRightsControlPerformed

structure Paragraph8bCase where
  interactionWithStateAuthoritiesAndLocalGovernment : Option Bool
  concernsPreparationOrConductOfDistrictElection : Option Bool
  deriving Repr

def article25Paragraph8bAssessment (caseData : Paragraph8bCase) : Assessment :=
  allRequired
    [ caseData.interactionWithStateAuthoritiesAndLocalGovernment
    , caseData.concernsPreparationOrConductOfDistrictElection
    ]

structure Paragraph8vCase where
  candidateRegistrationPerformed : Option Bool
  deriving Repr

def article25Paragraph8vAssessment (caseData : Paragraph8vCase) : Assessment :=
  assessmentOf caseData.candidateRegistrationPerformed

structure Paragraph8gCase where
  districtBallotTextApproved : Option Bool
  deriving Repr

def article25Paragraph8gAssessment (caseData : Paragraph8gCase) : Assessment :=
  assessmentOf caseData.districtBallotTextApproved

structure Paragraph8dCase where
  uniformVotingProcedureEnsured : Option Bool
  uniformVoteCountingProcedureEnsured : Option Bool
  votingOutcomeEstablishmentProcedureEnsured : Option Bool
  electionResultDeterminationProcedureEnsured : Option Bool
  outcomePublicationProcedureEnsured : Option Bool
  deriving Repr

def article25Paragraph8dAssessment (caseData : Paragraph8dCase) : Assessment :=
  allRequired
    [ caseData.uniformVotingProcedureEnsured
    , caseData.uniformVoteCountingProcedureEnsured
    , caseData.votingOutcomeEstablishmentProcedureEnsured
    , caseData.electionResultDeterminationProcedureEnsured
    , caseData.outcomePublicationProcedureEnsured
    ]

structure Paragraph8eCase where
  districtElectionResultsDetermined : Option Bool
  deriving Repr

def article25Paragraph8eAssessment (caseData : Paragraph8eCase) : Assessment :=
  assessmentOf caseData.districtElectionResultsDetermined

structure Paragraph8zhCase where
  districtElectionResultsPublishedInMassMedia : Option Bool
  deriving Repr

def article25Paragraph8zhAssessment (caseData : Paragraph8zhCase) : Assessment :=
  assessmentOf caseData.districtElectionResultsPublishedInMassMedia

structure Paragraph8zCase where
  legalAndOrganizationalTechnicalAssistanceNeededByLowerCommissions : Option Bool
  legalAssistanceProvided : Option Bool
  organizationalTechnicalAssistanceProvided : Option Bool
  deriving Repr

def article25Paragraph8zAssessment (caseData : Paragraph8zCase) : Assessment :=
  match caseData.legalAndOrganizationalTechnicalAssistanceNeededByLowerCommissions with
  | some false => .notApplicable
  | some true => allRequired
      [ caseData.legalAssistanceProvided
      , caseData.organizationalTechnicalAssistanceProvided
      ]
  | none => .unresolved

structure Paragraph8iCase where
  complaintReceivedFromLowerCommissionMatter : Bool
  concernsLowerCommissionDecisionActionOrInaction : Option Bool
  complaintConsidered : Option Bool
  reasonedDecisionAdopted : Option Bool
  deriving Repr

def article25Paragraph8iAssessment (caseData : Paragraph8iCase) : Assessment :=
  if !caseData.complaintReceivedFromLowerCommissionMatter then
    .notApplicable
  else
    match assessmentOf caseData.concernsLowerCommissionDecisionActionOrInaction with
    | .satisfied =>
        allRequired [caseData.complaintConsidered, caseData.reasonedDecisionAdopted]
    | .violated => .notApplicable
    | .unresolved => .unresolved
    | .notApplicable => .notApplicable

structure Paragraph8kCase where
  residualPowerExercised : Bool
  legalBasisExists : Option Bool
  deriving Repr

def article25Paragraph8kAssessment (caseData : Paragraph8kCase) : Assessment :=
  if caseData.residualPowerExercised then
    assessmentOf caseData.legalBasisExists
  else
    .notApplicable

def article25Paragraph8Assessment (subpointAssessments : List Assessment) : Assessment :=
  if subpointAssessments.length != 10 then
    .unresolved
  else
    allRequired (subpointAssessments.map assessmentAsRequiredFact)

/-! Paragraph 9: federal-election district commissions are governed by a
separate federal statute; Article 25 itself does not invent their composition. -/

structure Paragraph9Case where
  electionIsForFederalStateBody : Bool
  separateFederalLawEstablishesFormationNumberAndPowers : Option Bool
  deriving Repr

def article25Paragraph9Assessment (caseData : Paragraph9Case) : Assessment :=
  if caseData.electionIsForFederalStateBody then
    assessmentOf caseData.separateFederalLawEstablishesFormationNumberAndPowers
  else
    .notApplicable

/-! Legal force and source anchors. Repealed paragraphs 4 and 5 have no
current force. The ten paragraph-8 powers retain separate evaluators. -/

def provisionForces : Article25Provision → List PrescriptionForce
  | .p1 => [.procedure, .permission]
  | .p2 => [.ground, .procedure]
  | .p3 => [.delegation]
  | .p4 | .p5 => []
  | .p6 => [.procedure, .duty]
  | .p7 | .p7_1 => [.duty, .procedure]
  | .p7a | .p7b | .p7_1a | .p7_1b | .p7_1v => [.ground]
  | .p8 => [.delegation]
  | .p8a => [.power]
  | .p8b => [.duty]
  | .p8v | .p8g | .p8e => [.power]
  | .p8d | .p8zh | .p8z => [.duty]
  | .p8i => [.duty, .procedure]
  | .p8k => [.delegation]
  | .p9 => [.delegation]

def activeSemanticProvisionInventory : List Article25Provision :=
  semanticProvisionInventory.filter
    (fun provision => provision != .p4 && provision != .p5)

def provisionQuoteAnchor : Article25Provision → String
  | .p1 => "при проведении выборов по одномандатным и (или) многомандатным"
  | .p2 => "истекает через два месяца со дня официального опубликования результатов"
  | .p3 => "число членов окружных избирательных комиссий"
  | .p4 => "Утратил силу"
  | .p5 => "Утратил силу"
  | .p6 => "осуществляется вышестоящей комиссией"
  | .p7 => "не менее одной второй ... выборов в органы государственной власти субъектов"
  | .p7a => "федеральные списки кандидатов ... Государственной Думе"
  | .p7b => "списки кандидатов ... законодательном органе субъекта"
  | .p7_1 => "не менее одной второй ... выборов в органы местного самоуправления"
  | .p7_1a => "федеральные списки кандидатов ... Государственной Думе"
  | .p7_1b => "списки кандидатов ... законодательном органе субъекта"
  | .p7_1v => "избирательных объединений ... представительном органе соответствующего муниципального образования"
  | .p8 => "Окружная избирательная комиссия:"
  | .p8a => "контроль за соблюдением избирательных прав"
  | .p8b => "взаимодействует с органами государственной власти"
  | .p8v => "осуществляет регистрацию кандидатов"
  | .p8g => "утверждает текст бюллетеня"
  | .p8d => "единого порядка голосования, подсчета голосов"
  | .p8e => "определяет результаты выборов по избирательному округу"
  | .p8zh => "публикует (обнародует) ... результаты выборов"
  | .p8z => "оказывает правовую, организационно-техническую помощь"
  | .p8i => "принимает ... мотивированные решения"
  | .p8k => "осуществляет иные полномочия"
  | .p9 => "устанавливаются федеральным законом"

theorem every_active_article25_provision_has_a_legal_force :
    activeSemanticProvisionInventory.all
      (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article25_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide

/-! Proofs: two-month ordinary expiry, separate appeal route, exact half
thresholds for two election levels, and historical repeal. -/

theorem article25_p2_two_month_expiry_boundary_is_inclusive :
    article25Paragraph2Assessment
      { officialResultsPublished := some true
        monthsSinceOfficialPublication := 1
        qualifyingCountingComplaintReceivedByHigherCommission := some false
        judicialProceedingOnThoseCountingFactsPending := some false
        electionOutcomeAppealed := some false
        superiorCommissionOrCourtDecisionExecuted := none
        powersCeasedOnDayAfterDecisionExecution := none
        powersHaveAlreadyTerminated := some false } = .satisfied ∧
    article25Paragraph2Assessment
      { officialResultsPublished := some true
        monthsSinceOfficialPublication := 2
        qualifyingCountingComplaintReceivedByHigherCommission := some false
        judicialProceedingOnThoseCountingFactsPending := some false
        electionOutcomeAppealed := some false
        superiorCommissionOrCourtDecisionExecuted := none
        powersCeasedOnDayAfterDecisionExecution := none
        powersHaveAlreadyTerminated := some true } = .satisfied := by
  decide

theorem article25_p2_counting_complaint_or_court_case_blocks_ordinary_expiry :
    article25Paragraph2Assessment
      { officialResultsPublished := some true
        monthsSinceOfficialPublication := 3
        qualifyingCountingComplaintReceivedByHigherCommission := some true
        judicialProceedingOnThoseCountingFactsPending := some true
        electionOutcomeAppealed := some false
        superiorCommissionOrCourtDecisionExecuted := none
        powersCeasedOnDayAfterDecisionExecution := none
        powersHaveAlreadyTerminated := some false } = .satisfied := by
  rfl

theorem article25_p2_appeal_route_ends_after_decision_execution :
    article25Paragraph2Assessment
      { officialResultsPublished := some true
        monthsSinceOfficialPublication := 1
        qualifyingCountingComplaintReceivedByHigherCommission := some true
        judicialProceedingOnThoseCountingFactsPending := some true
        electionOutcomeAppealed := some true
        superiorCommissionOrCourtDecisionExecuted := some true
        powersCeasedOnDayAfterDecisionExecution := some true
        powersHaveAlreadyTerminated := some true } = .satisfied ∧
    article25Paragraph2Assessment
      { officialResultsPublished := some true
        monthsSinceOfficialPublication := 1
        qualifyingCountingComplaintReceivedByHigherCommission := some true
        judicialProceedingOnThoseCountingFactsPending := some true
        electionOutcomeAppealed := some true
        superiorCommissionOrCourtDecisionExecuted := some false
        powersCeasedOnDayAfterDecisionExecution := some false
        powersHaveAlreadyTerminated := some true } = .violated := by
  decide

theorem article25_p7_subject_election_half_quota_is_inclusive :
    article25Paragraph7Assessment
      { electionIsForSubjectStateBody := true
        totalCommissionMembers := 6
        membersAppointedOnEligiblePartyProposals := 3 } = .satisfied ∧
    article25Paragraph7Assessment
      { electionIsForSubjectStateBody := true
        totalCommissionMembers := 6
        membersAppointedOnEligiblePartyProposals := 2 } = .violated := by
  decide

theorem article25_p7_1_municipal_half_quota_includes_municipal_lists :
    article25Paragraph7_1Assessment
      { electionIsForLocalGovernment := true
        totalCommissionMembers := 8
        membersAppointedOnEligibleProposals := 4 } = .satisfied := by
  rfl

theorem article25_p7_1_v_municipal_association_source_is_separate :
    article25Paragraph7_1vAssessment
      { nominationUsedForMunicipalMandatoryShare := true
        municipalAssociationListAdmittedToRepresentativeBodyMandateDistribution := some false } = .violated := by
  rfl

theorem article25_p8_requires_all_ten_competence_assessments :
    article25Paragraph8Assessment
      [.satisfied, .satisfied, .satisfied, .satisfied, .satisfied,
       .satisfied, .satisfied, .satisfied, .satisfied, .satisfied] = .satisfied ∧
    article25Paragraph8Assessment
      [.satisfied, .satisfied, .satisfied] = .unresolved := by
  decide

theorem article25_repealed_paragraphs_four_and_five_have_no_active_force :
    provisionForces .p4 = [] ∧ provisionForces .p5 = [] ∧
    RFElectionLaw.article25Coverage.provisions.all
      (fun provision =>
        if provision.id == provisionId .p4 || provision.id == provisionId .p5 then
          provision.status == .repealed
        else
          true) = true := by
  decide

theorem article25_unknown_appeal_facts_remain_unresolved :
    article25Paragraph2Assessment
      { officialResultsPublished := some true
        monthsSinceOfficialPublication := 2
        qualifyingCountingComplaintReceivedByHigherCommission := none
        judicialProceedingOnThoseCountingFactsPending := some true
        electionOutcomeAppealed := some false
        superiorCommissionOrCourtDecisionExecuted := none
        powersCeasedOnDayAfterDecisionExecution := none
        powersHaveAlreadyTerminated := none } = .unresolved := by
  rfl

end RFElectionLaw.Article25Semantics
