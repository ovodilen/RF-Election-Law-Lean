import RFElectionLaw.Article32
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 32 of Federal Law No. 67-FZ.

Current-text reference: КонсультантПлюс (ConsultantPlus), edition dated 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/ecde3bcd5ea8a34a8d26aed22a6d7b644f1b156a/

Cross-check: GARANT, Article 32:
https://base.garant.ru/184566/b3975f01ce8b0eb0c9b11526d9b4c7bf/

The repository base export remains a user-supplied HTTP copy without TLS
authentication. This module does not authenticate that export or advance
data/coverage.json. Election-specific facts supplied to assessments remain
evidence inputs and are not independently authenticated here.
-/

namespace RFElectionLaw.Article32Semantics

open RFElectionLaw.Article19Semantics

def article32SemanticProvisionIds : List String :=
  [ "article-32/paragraph-1"
  , "article-32/paragraph-2"
  , "article-32/paragraph-3"
  , "article-32/paragraph-3.1"
  , "article-32/paragraph-4"
  , "article-32/paragraph-5"
  , "article-32/paragraph-5.1"
  , "article-32/paragraph-5.2"
  , "article-32/paragraph-5.3"
  , "article-32/paragraph-6"
  , "article-32/paragraph-6.1"
  , "article-32/paragraph-7"
  , "article-32/paragraph-8"
  , "article-32/paragraph-9"
  , "article-32/paragraph-10"
  ]

theorem article32_semantic_inventory_matches_structural_coverage :
    article32SemanticProvisionIds = RFElectionLaw.article32Coverage.expectedProvisionIds := by
  decide

theorem article32_structural_coverage_is_valid :
    RFElectionLaw.article32Coverage.valid = true := by
  decide

def article32ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article32Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article32ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article32Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article32_repealed_paragraph_5_has_no_current_rules :
    article32ProvisionIsRepealed "article-32/paragraph-5" = true ∧
    article32ProvisionHasNoRules "article-32/paragraph-5" = true := by
  decide

/-! Paragraphs 1–3: citizens with passive electoral rights may be nominated
directly or on a candidate list. Direct nomination may be self-nomination or
nomination by an electoral association; self-nomination for the highest
official of a subject exists only where the subject law provides it.
Candidate lists may be nominated by a party or an authorized regional/
structural subdivision with the right to participate at that election level. -/

inductive Article32Office where
  | presidentOfRussia
  | highestOfficialOfSubject
  | subjectLegislatureDeputy
  | municipalHead
  | municipalRepresentativeDeputy
  deriving BEq, DecidableEq, Repr

inductive Article32DirectNominationMethod where
  | selfNomination
  | electoralAssociation
  | other
  deriving BEq, DecidableEq, Repr

structure Article32DirectNominationCase where
  office : Article32Office
  method : Article32DirectNominationMethod
  subjectLawAllowsSelfNominationForHighestSubjectOfficial : Option Bool
  deriving Repr

def article32DirectNominationAssessment (facts : Article32DirectNominationCase) :
    Assessment :=
  match facts.method, facts.office with
  | .selfNomination, .highestOfficialOfSubject =>
      assessmentOf facts.subjectLawAllowsSelfNominationForHighestSubjectOfficial
  | .selfNomination, _ => .satisfied
  | .electoralAssociation, _ => .satisfied
  | .other, _ => .violated

inductive Article32ListNominator where
  | politicalParty
  | regionalBranch
  | otherStructuralSubdivision
  | other
  deriving BEq, DecidableEq, Repr

structure Article32ListNominationCase where
  nominator : Article32ListNominator
  hasFederalLawRightToParticipateAtRelevantElectionLevel : Option Bool
  deriving Repr

def article32ListNominationAssessment (facts : Article32ListNominationCase) :
    Assessment :=
  match facts.nominator with
  | .politicalParty | .regionalBranch | .otherStructuralSubdivision =>
      assessmentOf facts.hasFederalLawRightToParticipateAtRelevantElectionLevel
  | .other => .violated

theorem article32_self_nomination_for_subject_head_depends_on_subject_law :
    article32DirectNominationAssessment
      { office := .highestOfficialOfSubject
        method := .selfNomination
        subjectLawAllowsSelfNominationForHighestSubjectOfficial := some true } = .satisfied ∧
    article32DirectNominationAssessment
      { office := .highestOfficialOfSubject
        method := .selfNomination
        subjectLawAllowsSelfNominationForHighestSubjectOfficial := some false } = .violated := by
  decide

theorem article32_party_list_nominator_must_have_level_specific_right :
    article32ListNominationAssessment
      { nominator := .regionalBranch
        hasFederalLawRightToParticipateAtRelevantElectionLevel := some true } = .satisfied ∧
    article32ListNominationAssessment
      { nominator := .regionalBranch
        hasFederalLawRightToParticipateAtRelevantElectionLevel := some false } = .violated := by
  decide

/-! Paragraph 3.1: where all deputy mandates are distributed proportionally
among candidate lists, subject law must provide an effective guarantee that
citizens who are not members of electoral associations can be elected. -/

structure Article32ProportionalMandateGuaranteeCase where
  allMandatesDistributedProportionallyAmongLists : Bool
  guaranteeForNonAssociationCitizensProvidedBySubjectLaw : Option Bool
  deriving Repr

def article32ProportionalMandateGuaranteeAssessment
    (facts : Article32ProportionalMandateGuaranteeCase) : Assessment :=
  if !facts.allMandatesDistributedProportionallyAmongLists then
    .notApplicable
  else
    assessmentOf facts.guaranteeForNonAssociationCitizensProvidedBySubjectLaw

theorem article32_proportional_system_requires_nonparty_guarantee :
    article32ProportionalMandateGuaranteeAssessment
      { allMandatesDistributedProportionallyAmongLists := true
        guaranteeForNonAssociationCitizensProvidedBySubjectLaw := some true } = .satisfied ∧
    article32ProportionalMandateGuaranteeAssessment
      { allMandatesDistributedProportionallyAmongLists := true
        guaranteeForNonAssociationCitizensProvidedBySubjectLaw := some false } = .violated ∧
    article32ProportionalMandateGuaranteeAssessment
      { allMandatesDistributedProportionallyAmongLists := false
        guaranteeForNonAssociationCitizensProvidedBySubjectLaw := none } = .notApplicable := by
  decide

/-! Paragraphs 4 and 5.1–5.3: disqualifications apply only to the election
appointed in connection with the specified termination event. Paragraph
5.3 is a narrow exception to paragraph 5.2, not a general waiver. -/

structure Article32FormerPresidentCase where
  formerPresidentEarlyTerminationByResignationHealthOrRemoval : Bool
  electionAppointedInConnectionWithThatTermination : Option Bool
  deriving Repr

def article32FormerPresidentDisqualification
    (facts : Article32FormerPresidentCase) : Assessment :=
  if !facts.formerPresidentEarlyTerminationByResignationHealthOrRemoval then
    .notApplicable
  else
    match facts.electionAppointedInConnectionWithThatTermination with
    | some true => .violated
    | some false => .satisfied
    | none => .unresolved

structure Article32FormerSubjectHeadDismissalCase where
  formerHighestSubjectOfficialDismissedByPresident : Bool
  fiveYearPeriodExpiredBeforeElectionAppointment : Option Bool
  deriving Repr

def article32FormerSubjectHeadDismissalDisqualification
    (facts : Article32FormerSubjectHeadDismissalCase) : Assessment :=
  if !facts.formerHighestSubjectOfficialDismissedByPresident then
    .notApplicable
  else
    assessmentOf facts.fiveYearPeriodExpiredBeforeElectionAppointment

structure Article32FormerSubjectHeadEarlyTerminationCase where
  formerHighestSubjectOfficialResignedOrReceivedLegislativeNoConfidence : Bool
  electionAppointedInConnectionWithThatTermination : Option Bool
  yearsServedAsHighestSubjectOfficial : Option Nat
  presidentialConsentToNomination : Option Bool
  electionAppointedUnder414FZArticle28Part1Clause2 : Option Bool
  deriving Repr

def article32FormerSubjectHeadEarlyTerminationAssessment
    (facts : Article32FormerSubjectHeadEarlyTerminationCase) : Assessment :=
  if !facts.formerHighestSubjectOfficialResignedOrReceivedLegislativeNoConfidence then
    .notApplicable
  else
    match facts.electionAppointedInConnectionWithThatTermination with
    | some false => .satisfied
    | none => .unresolved
    | some true =>
        allRequired
          [ facts.yearsServedAsHighestSubjectOfficial.map RFElectionLaw.article32PriorServicePeriodSatisfied
          , facts.presidentialConsentToNomination
          , facts.electionAppointedUnder414FZArticle28Part1Clause2
          ]

theorem article32_former_president_bar_applies_only_to_related_election :
    article32FormerPresidentDisqualification
      { formerPresidentEarlyTerminationByResignationHealthOrRemoval := true
        electionAppointedInConnectionWithThatTermination := some true } = .violated ∧
    article32FormerPresidentDisqualification
      { formerPresidentEarlyTerminationByResignationHealthOrRemoval := true
        electionAppointedInConnectionWithThatTermination := some false } = .satisfied := by
  decide

theorem article32_five_year_bar_must_expire_before_election_appointment :
    article32FormerSubjectHeadDismissalDisqualification
      { formerHighestSubjectOfficialDismissedByPresident := true
        fiveYearPeriodExpiredBeforeElectionAppointment := some true } = .satisfied ∧
    article32FormerSubjectHeadDismissalDisqualification
      { formerHighestSubjectOfficialDismissedByPresident := true
        fiveYearPeriodExpiredBeforeElectionAppointment := some false } = .violated := by
  decide

theorem article32_exception_to_subject_head_bar_is_cumulative :
    article32FormerSubjectHeadEarlyTerminationAssessment
      { formerHighestSubjectOfficialResignedOrReceivedLegislativeNoConfidence := true
        electionAppointedInConnectionWithThatTermination := some true
        yearsServedAsHighestSubjectOfficial := some 1
        presidentialConsentToNomination := some true
        electionAppointedUnder414FZArticle28Part1Clause2 := some true } = .satisfied ∧
    article32FormerSubjectHeadEarlyTerminationAssessment
      { formerHighestSubjectOfficialResignedOrReceivedLegislativeNoConfidence := true
        electionAppointedInConnectionWithThatTermination := some true
        yearsServedAsHighestSubjectOfficial := some 0
        presidentialConsentToNomination := some true
        electionAppointedUnder414FZArticle28Part1Clause2 := some true } = .violated := by
  decide

theorem article32_one_year_service_threshold_for_exception :
    RFElectionLaw.article32PriorServicePeriodSatisfied 1 = true ∧
    RFElectionLaw.article32PriorServicePeriodSatisfied 0 = false := by
  decide

/-! Paragraphs 6 and 6.1: municipal disqualifications also depend on a
causal link between the former official/deputy's departure or dissolution
and the election currently being contested. A judicial finding that a former
deputy was not at fault is an express exception. -/

structure Article32FormerMunicipalHeadCase where
  formerMunicipalHeadResignedVoluntarilyOrWasDismissedBySubjectHead : Bool
  electionAppointedInConnectionWithThatDeparture : Option Bool
  deriving Repr

def article32FormerMunicipalHeadDisqualification
    (facts : Article32FormerMunicipalHeadCase) : Assessment :=
  if !facts.formerMunicipalHeadResignedVoluntarilyOrWasDismissedBySubjectHead then
    .notApplicable
  else
    match facts.electionAppointedInConnectionWithThatDeparture with
    | some true => .violated
    | some false => .satisfied
    | none => .unresolved

structure Article32DissolvedMunicipalBodyDeputyCase where
  formerDeputyOfBodyDissolvedUnder131FZArticle73Part2_1 : Bool
  electionAppointedInConnectionWithThatDissolution : Option Bool
  courtFoundAbsenceOfDeputy'sFault : Option Bool
  deriving Repr

def article32DissolvedMunicipalBodyDeputyDisqualification
    (facts : Article32DissolvedMunicipalBodyDeputyCase) : Assessment :=
  if !facts.formerDeputyOfBodyDissolvedUnder131FZArticle73Part2_1 then
    .notApplicable
  else
    match facts.electionAppointedInConnectionWithThatDissolution with
    | some false => .satisfied
    | none => .unresolved
    | some true =>
        match facts.courtFoundAbsenceOfDeputy'sFault with
        | some true => .satisfied
        | some false => .violated
        | none => .unresolved

theorem article32_municipal_head_bar_requires_related_election :
    article32FormerMunicipalHeadDisqualification
      { formerMunicipalHeadResignedVoluntarilyOrWasDismissedBySubjectHead := true
        electionAppointedInConnectionWithThatDeparture := some true } = .violated ∧
    article32FormerMunicipalHeadDisqualification
      { formerMunicipalHeadResignedVoluntarilyOrWasDismissedBySubjectHead := true
        electionAppointedInConnectionWithThatDeparture := some false } = .satisfied := by
  decide

theorem article32_dissolved_body_deputy_has_judicial_no_fault_exception :
    article32DissolvedMunicipalBodyDeputyDisqualification
      { formerDeputyOfBodyDissolvedUnder131FZArticle73Part2_1 := true
        electionAppointedInConnectionWithThatDissolution := some true
        courtFoundAbsenceOfDeputy'sFault := some true } = .satisfied ∧
    article32DissolvedMunicipalBodyDeputyDisqualification
      { formerDeputyOfBodyDissolvedUnder131FZArticle73Part2_1 := true
        electionAppointedInConnectionWithThatDissolution := some true
        courtFoundAbsenceOfDeputy'sFault := some false } = .violated := by
  decide

/-! Paragraph 7: an incumbent member of the same legislative/representative
body cannot be nominated at repeat or additional elections for its vacant
deputy mandate. -/

structure Article32IncumbentDeputyCase where
  incumbentMemberOfRelevantBody : Bool
  repeatOrAdditionalElection : Bool
  electionFillsVacantDeputyMandateInSameBody : Bool
  deriving Repr

def article32IncumbentDeputyDisqualification
    (facts : Article32IncumbentDeputyCase) : Assessment :=
  if facts.incumbentMemberOfRelevantBody && facts.repeatOrAdditionalElection &&
      facts.electionFillsVacantDeputyMandateInSameBody then
    .violated
  else
    .notApplicable

theorem article32_incumbent_member_bar_is_limited_to_repeat_or_additional_vacancy_election :
    article32IncumbentDeputyDisqualification
      { incumbentMemberOfRelevantBody := true
        repeatOrAdditionalElection := true
        electionFillsVacantDeputyMandateInSameBody := true } = .violated ∧
    article32IncumbentDeputyDisqualification
      { incumbentMemberOfRelevantBody := true
        repeatOrAdditionalElection := false
        electionFillsVacantDeputyMandateInSameBody := true } = .notApplicable := by
  decide

/-! Paragraphs 8–10: baseline passive electoral right, no multiple-constituency
nomination except the same-association district-plus-list case, and no
consent to nomination by more than one initiator at the same election. -/

structure Article32MultipleConstituencyCase where
  nominatedInMoreThanOneConstituency : Option Bool
  sameElectoralAssociationNominatedInDistrictAndCandidateList : Option Bool
  deriving Repr

def article32MultipleConstituencyAssessment
    (facts : Article32MultipleConstituencyCase) : Assessment :=
  match facts.nominatedInMoreThanOneConstituency with
  | some false => .satisfied
  | none => .unresolved
  | some true =>
      match facts.sameElectoralAssociationNominatedInDistrictAndCandidateList with
      | some true => .satisfied
      | some false => .violated
      | none => .unresolved

def article32MultipleInitiatorsAssessment (initiatorCount : Option Nat) : Assessment :=
  match initiatorCount with
  | none => .unresolved
  | some count => assessmentOf (some (count ≤ 1))

structure Article32CandidateFacts where
  russianCitizen : Option Bool
  passiveElectoralRightForThisElection : Option Bool
  formerPresident : Article32FormerPresidentCase
  formerSubjectHeadDismissal : Article32FormerSubjectHeadDismissalCase
  formerSubjectHeadEarlyTermination : Article32FormerSubjectHeadEarlyTerminationCase
  formerMunicipalHead : Article32FormerMunicipalHeadCase
  formerDeputyOfDissolvedMunicipalBody : Article32DissolvedMunicipalBodyDeputyCase
  incumbentDeputy : Article32IncumbentDeputyCase
  multipleConstituencyNomination : Article32MultipleConstituencyCase
  numberOfNominationInitiators : Option Nat
  deriving Repr

def article32CandidateEligibilityAssessment (facts : Article32CandidateFacts) :
    Assessment :=
  allRequired
    [ facts.russianCitizen
    , facts.passiveElectoralRightForThisElection
    , assessmentAsRequiredFact (article32FormerPresidentDisqualification facts.formerPresident)
    , assessmentAsRequiredFact
        (article32FormerSubjectHeadDismissalDisqualification facts.formerSubjectHeadDismissal)
    , assessmentAsRequiredFact
        (article32FormerSubjectHeadEarlyTerminationAssessment facts.formerSubjectHeadEarlyTermination)
    , assessmentAsRequiredFact
        (article32FormerMunicipalHeadDisqualification facts.formerMunicipalHead)
    , assessmentAsRequiredFact
        (article32DissolvedMunicipalBodyDeputyDisqualification facts.formerDeputyOfDissolvedMunicipalBody)
    , assessmentAsRequiredFact
        (article32IncumbentDeputyDisqualification facts.incumbentDeputy)
    , assessmentAsRequiredFact
        (article32MultipleConstituencyAssessment facts.multipleConstituencyNomination)
    , assessmentAsRequiredFact
        (article32MultipleInitiatorsAssessment facts.numberOfNominationInitiators)
    ]

theorem article32_candidate_without_passive_right_cannot_be_nominated :
    article32CandidateEligibilityAssessment
      { russianCitizen := some true
        passiveElectoralRightForThisElection := some false
        formerPresident :=
          { formerPresidentEarlyTerminationByResignationHealthOrRemoval := false
            electionAppointedInConnectionWithThatTermination := none }
        formerSubjectHeadDismissal :=
          { formerHighestSubjectOfficialDismissedByPresident := false
            fiveYearPeriodExpiredBeforeElectionAppointment := none }
        formerSubjectHeadEarlyTermination :=
          { formerHighestSubjectOfficialResignedOrReceivedLegislativeNoConfidence := false
            electionAppointedInConnectionWithThatTermination := none
            yearsServedAsHighestSubjectOfficial := none
            presidentialConsentToNomination := none
            electionAppointedUnder414FZArticle28Part1Clause2 := none }
        formerMunicipalHead :=
          { formerMunicipalHeadResignedVoluntarilyOrWasDismissedBySubjectHead := false
            electionAppointedInConnectionWithThatDeparture := none }
        formerDeputyOfDissolvedMunicipalBody :=
          { formerDeputyOfBodyDissolvedUnder131FZArticle73Part2_1 := false
            electionAppointedInConnectionWithThatDissolution := none
            courtFoundAbsenceOfDeputy'sFault := none }
        incumbentDeputy :=
          { incumbentMemberOfRelevantBody := false
            repeatOrAdditionalElection := false
            electionFillsVacantDeputyMandateInSameBody := false }
        multipleConstituencyNomination :=
          { nominatedInMoreThanOneConstituency := some false
            sameElectoralAssociationNominatedInDistrictAndCandidateList := none }
        numberOfNominationInitiators := some 1 } = .violated := by
  rfl

theorem article32_more_than_one_initiator_is_prohibited :
    article32MultipleInitiatorsAssessment (some 1) = .satisfied ∧
    article32MultipleInitiatorsAssessment (some 2) = .violated := by
  decide

theorem article32_multiple_constituencies_allow_only_same_association_exception :
    article32MultipleConstituencyAssessment
      { nominatedInMoreThanOneConstituency := some true
        sameElectoralAssociationNominatedInDistrictAndCandidateList := some true } = .satisfied ∧
    article32MultipleConstituencyAssessment
      { nominatedInMoreThanOneConstituency := some true
        sameElectoralAssociationNominatedInDistrictAndCandidateList := some false } = .violated := by
  decide

end RFElectionLaw.Article32Semantics
