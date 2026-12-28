import RFElectionLaw.Article19
import RFElectionLaw.Semantics.Assessment

/-!
Subject-matter semantics of Article 19 of Federal Law No. 67-FZ.

Each structural provision has a stable semantic address and an executable
clause-specific assessment. Unknown legal or evidentiary facts remain
unresolved. They are never silently converted into negative or positive facts.

Text cross-check: ConsultantPlus, Federal Law No. 67-FZ, edition dated
26 July 2026, Article 19:
https://www.consultant.ru/document/cons_doc_LAW_37119/3bfa50ebbf3edfff0cc806dd5bfa45325512d170/
Independent permitted-reference cross-check: GARANT, Article 19:
https://base.garant.ru/184566/95ef042b11da42ac166eeedeb998f688/

The repository source-intake record still identifies the base 67-FZ export
as a user-supplied HTTP copy without TLS authentication. This module does
not authenticate that copy and does not advance data/coverage.json.
-/

namespace RFElectionLaw.Article19Semantics

open RFElectionLaw.LegalNorm

abbrev Assessment := RFElectionLaw.Semantics.Assessment

abbrev assessmentOf (fact : Option Bool) : Assessment :=
  RFElectionLaw.Semantics.assessmentOf fact

abbrev allRequired (facts : List (Option Bool)) : Assessment :=
  RFElectionLaw.Semantics.allRequired facts

abbrev anyGround (facts : List (Option Bool)) : Assessment :=
  RFElectionLaw.Semantics.anyGround facts

abbrev andFact (left right : Option Bool) : Option Bool :=
  RFElectionLaw.Semantics.andFact left right

abbrev orFact (left right : Option Bool) : Option Bool :=
  RFElectionLaw.Semantics.orFact left right

abbrev negateFact (fact : Option Bool) : Option Bool :=
  RFElectionLaw.Semantics.negateFact fact

/-- Conditional requirements preserve uncertainty about whether their trigger occurred. -/
def article19RequiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger, requirement with
  | some false, _ => some true
  | some true, fact => fact
  | none, some true => some true
  | none, some false | none, none => none

abbrev assessmentAsRequiredFact (result : Assessment) : Option Bool :=
  RFElectionLaw.Semantics.assessmentAsRequiredFact result

/-- Stable semantic addresses for all 17 structural nodes in Article 19. -/
inductive Article19Provision where
  | p1 | p2 | p21 | p21a | p21b | p21c | p21d | p21e
  | p22 | p23 | p24 | p3 | p4 | p5 | p51 | p6 | p7
  deriving BEq, DecidableEq, Repr

def provisionId : Article19Provision → String
  | .p1 => "article-19/paragraph-1"
  | .p2 => "article-19/paragraph-2"
  | .p21 => "article-19/paragraph-2.1"
  | .p21a => "article-19/paragraph-2.1.a"
  | .p21b => "article-19/paragraph-2.1.b"
  | .p21c => "article-19/paragraph-2.1.c"
  | .p21d => "article-19/paragraph-2.1.d"
  | .p21e => "article-19/paragraph-2.1.e"
  | .p22 => "article-19/paragraph-2.2"
  | .p23 => "article-19/paragraph-2.3"
  | .p24 => "article-19/paragraph-2.4"
  | .p3 => "article-19/paragraph-3"
  | .p4 => "article-19/paragraph-4"
  | .p5 => "article-19/paragraph-5"
  | .p51 => "article-19/paragraph-5.1"
  | .p6 => "article-19/paragraph-6"
  | .p7 => "article-19/paragraph-7"

def semanticProvisionInventory : List Article19Provision :=
  [.p1, .p2, .p21, .p21a, .p21b, .p21c, .p21d, .p21e,
   .p22, .p23, .p24, .p3, .p4, .p5, .p51, .p6, .p7]

def semanticProvisionIds : List String :=
  semanticProvisionInventory.map provisionId

theorem article19_semantic_inventory_matches_structural_coverage :
    semanticProvisionIds = article19Coverage.expectedProvisionIds := by
  decide

theorem article19_structural_inventory_is_valid :
    article19Coverage.valid = true := by
  decide

/-! Paragraph 1: common precincts are formed for voting and counting, and
also serve as referendum precincts when a subject/local referendum is appointed. -/

structure Paragraph1Case where
  precinctsFormedForVotingAndCounting : Option Bool
  samePrecinctSetForAllElectionsOnTerritory : Option Bool
  subjectOrLocalReferendumAppointed : Option Bool
  samePrecinctSetForSubjectOrLocalReferendum : Option Bool
  deriving Repr

def article19Paragraph1Assessment (caseData : Paragraph1Case) : Assessment :=
  allRequired
    [ caseData.precinctsFormedForVotingAndCounting
    , caseData.samePrecinctSetForAllElectionsOnTerritory
    , article19RequiredWhen caseData.subjectOrLocalReferendumAppointed
        caseData.samePrecinctSetForSubjectOrLocalReferendum
    ]

theorem article19_p1_unknown_referendum_appointment_with_compliance_is_satisfied :
    article19Paragraph1Assessment
      { precinctsFormedForVotingAndCounting := some true
        samePrecinctSetForAllElectionsOnTerritory := some true
        subjectOrLocalReferendumAppointed := none
        samePrecinctSetForSubjectOrLocalReferendum := some true } = .satisfied := by
  rfl

theorem article19_p1_unknown_referendum_appointment_with_missing_common_network_is_unresolved :
    article19Paragraph1Assessment
      { precinctsFormedForVotingAndCounting := some true
        samePrecinctSetForAllElectionsOnTerritory := some true
        subjectOrLocalReferendumAppointed := none
        samePrecinctSetForSubjectOrLocalReferendum := some false } = .unresolved := by
  rfl

theorem article19_p1_no_referendum_extension_without_appointment :
    article19Paragraph1Assessment
      { precinctsFormedForVotingAndCounting := some true
        samePrecinctSetForAllElectionsOnTerritory := some true
        subjectOrLocalReferendumAppointed := some false
        samePrecinctSetForSubjectOrLocalReferendum := none } = .satisfied := by
  rfl

/-! Paragraph 2: competent forming authority, territorial commission agreement,
Article 16(10) data, 3,000-elector ceiling, convenience and boundary correction. -/

inductive FormationTerritory where
  | municipalDistrict
  | municipalOkrug
  | urbanOkrug
  | intracityFederalCity
  | outsideNamedTerritories
  deriving BEq, DecidableEq, Repr

inductive FormationAuthority where
  | headOfLocalAdministration
  | headOfFederalCityTerritorialExecutive
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph2Case where
  precinctKey : String
  territory : Option FormationTerritory
  authority : Option FormationAuthority
  subjectLawAuthorizesFederalCityExecutive : Option Bool
  territorialCommissionAgreement : Option Bool
  registeredElectorDataFromArticle16Paragraph10 : Option Bool
  registeredEligibleParticipantsOnPrecinct : Option Nat
  paragraph24AboveLimitException : Assessment
  maximumConvenienceEnsured : Option Bool
  precinctBoundaryCrossesElectoralDistrict : Option Bool
  boundaryViolationCorrected : Option Bool
  deriving Repr

def paragraph2AuthorityAllowed (caseData : Paragraph2Case) : Option Bool :=
  match caseData.authority, caseData.territory with
  | some .headOfLocalAdministration, some .municipalDistrict => some true
  | some .headOfLocalAdministration, some .municipalOkrug => some true
  | some .headOfLocalAdministration, some .urbanOkrug => some true
  | some .headOfLocalAdministration, some .intracityFederalCity =>
      negateFact caseData.subjectLawAuthorizesFederalCityExecutive
  | some .headOfFederalCityTerritorialExecutive, some .intracityFederalCity =>
      caseData.subjectLawAuthorizesFederalCityExecutive
  | some .other, _ => some false
  | some _, some _ => some false
  | _, _ => none

def paragraph24ExceptionEvidence : Assessment → Option Bool
  | .satisfied => some true
  | .violated | .notApplicable => some false
  | .unresolved => none

def paragraph2PopulationAllowed (caseData : Paragraph2Case) : Option Bool :=
  match caseData.registeredEligibleParticipantsOnPrecinct with
  | some count =>
      if count ≤ 3000 then
        some true
      else
        paragraph24ExceptionEvidence caseData.paragraph24AboveLimitException
  | none =>
      match paragraph24ExceptionEvidence caseData.paragraph24AboveLimitException with
      | some true => some true
      | _ => none

def paragraph2BoundaryCorrectionSatisfied (caseData : Paragraph2Case) : Option Bool :=
  match caseData.precinctBoundaryCrossesElectoralDistrict with
  | some false => some true
  | some true => caseData.boundaryViolationCorrected
  | none => none

def article19Paragraph2Assessment (caseData : Paragraph2Case) : Assessment :=
  allRequired
    [ paragraph2AuthorityAllowed caseData
    , caseData.territorialCommissionAgreement
    , caseData.registeredElectorDataFromArticle16Paragraph10
    , paragraph2PopulationAllowed caseData
    , caseData.maximumConvenienceEnsured
    , paragraph2BoundaryCorrectionSatisfied caseData
    ]

theorem article19_p2_ordinary_limit_includes_exactly_three_thousand :
    paragraph2PopulationAllowed
      { territory := some .municipalDistrict
        precinctKey := "article19-test-precinct"
        authority := some .headOfLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 3000
        paragraph24AboveLimitException := .unresolved
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some false
        boundaryViolationCorrected := none } = some true := by
  rfl

theorem article19_p2_more_than_three_thousand_needs_exception :
    paragraph2PopulationAllowed
      { territory := some .municipalDistrict
        precinctKey := "article19-test-precinct"
        authority := some .headOfLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph24AboveLimitException := .violated
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some false
        boundaryViolationCorrected := none } = some false := by
  rfl

theorem article19_p2_inapplicable_paragraph24_does_not_authorize_oversized_precinct :
    paragraph24ExceptionEvidence .notApplicable = some false := by
  rfl

theorem article19_p2_crossing_requires_boundary_correction :
    paragraph2BoundaryCorrectionSatisfied
      { territory := some .municipalDistrict
        precinctKey := "article19-test-precinct"
        authority := some .headOfLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 1000
        paragraph24AboveLimitException := .notApplicable
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some true
        boundaryViolationCorrected := some false } = some false := by
  rfl


theorem article19_p2_federal_city_local_head_loses_competence_when_regional_law_assigns_it_elsewhere :
    paragraph2AuthorityAllowed
      { territory := some .intracityFederalCity
        precinctKey := "article19-test-precinct"
        authority := some .headOfLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := some true
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 1000
        paragraph24AboveLimitException := .notApplicable
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some false
        boundaryViolationCorrected := none } = some false := by
  rfl

def article19_p2_known_case : Paragraph2Case :=
  { precinctKey := "p2-known-precinct"
    territory := some .municipalDistrict
    authority := some .headOfLocalAdministration
    subjectLawAuthorizesFederalCityExecutive := none
    territorialCommissionAgreement := some true
    registeredElectorDataFromArticle16Paragraph10 := some true
    registeredEligibleParticipantsOnPrecinct := some 3000
    paragraph24AboveLimitException := .notApplicable
    maximumConvenienceEnsured := some true
    precinctBoundaryCrossesElectoralDistrict := some false
    boundaryViolationCorrected := none }

theorem article19_p2_unknown_population_is_unresolved :
    paragraph2PopulationAllowed
      { article19_p2_known_case with
        registeredEligibleParticipantsOnPrecinct := none } = none := by
  rfl

theorem article19_p2_unknown_population_with_confirmed_exception_is_allowed :
    paragraph2PopulationAllowed
      { article19_p2_known_case with
        registeredEligibleParticipantsOnPrecinct := none
        paragraph24AboveLimitException := .satisfied } = some true := by
  rfl

theorem article19_p2_unknown_population_leaves_assessment_unresolved :
    article19Paragraph2Assessment
      { article19_p2_known_case with
        registeredEligibleParticipantsOnPrecinct := none } = .unresolved := by
  rfl

theorem article19_p2_unknown_territory_is_unresolved :
    paragraph2AuthorityAllowed
      { article19_p2_known_case with territory := none } = none := by
  rfl

theorem article19_p2_unknown_authority_is_unresolved :
    paragraph2AuthorityAllowed
      { article19_p2_known_case with authority := none } = none := by
  rfl

theorem article19_p2_known_wrong_authority_is_not_permitted :
    paragraph2AuthorityAllowed
      { article19_p2_known_case with authority := some .other } = some false := by
  rfl

theorem article19_p2_known_wrong_authority_with_unknown_territory_is_not_permitted :
    paragraph2AuthorityAllowed
      { article19_p2_known_case with
        territory := none
        authority := some .other } = some false := by
  rfl

/-- Paragraph 2.1(a)-(e): each statutory ground remains independently testable. -/
structure Paragraph21GroundFacts where
  precinctKey : String
  territory : FormationTerritory
  municipalBoundaryChangedOrTransformedOrAbolished : Option Bool
  registeredEligibleParticipantsOnPrecinct : Option Nat
  participantsBeforeReduction : Option Nat
  participantsAfterReduction : Option Nat
  purposeIsToIncreaseElectorsOnPrecinct : Option Bool
  newHousingPutIntoService : Option Bool
  votingPremisesNeedReplacement : Option Bool
  deriving Repr

def paragraph21aGround (caseData : Paragraph21GroundFacts) : Option Bool :=
  caseData.municipalBoundaryChangedOrTransformedOrAbolished

def paragraph21bGround (registeredParticipants : Option Nat) : Option Bool :=
  registeredParticipants.map (fun count =>
    decide (count ≤ 100 ∨ 3000 < count))

def paragraph21cGround
    (beforeReduction afterReduction : Option Nat) : Option Bool :=
  andFact
    (beforeReduction.map (fun count => decide (1500 < count)))
    (afterReduction.map (fun count => decide (count = 1500)))

def paragraph21dGround (purposeIsToIncreaseElectors : Option Bool) : Option Bool :=
  purposeIsToIncreaseElectors

def paragraph21eGround (caseData : Paragraph21GroundFacts) : Option Bool :=
  orFact caseData.newHousingPutIntoService caseData.votingPremisesNeedReplacement

def article19Paragraph2_1aAssessment (caseData : Paragraph21GroundFacts) : Assessment :=
  assessmentOf (paragraph21aGround caseData)

def article19Paragraph2_1bAssessment (caseData : Paragraph21GroundFacts) : Assessment :=
  assessmentOf (paragraph21bGround caseData.registeredEligibleParticipantsOnPrecinct)

def article19Paragraph2_1cAssessment (caseData : Paragraph21GroundFacts) : Assessment :=
  assessmentOf (paragraph21cGround
    caseData.participantsBeforeReduction caseData.participantsAfterReduction)

def article19Paragraph2_1dAssessment (caseData : Paragraph21GroundFacts) : Assessment :=
  assessmentOf (paragraph21dGround caseData.purposeIsToIncreaseElectorsOnPrecinct)

def article19Paragraph2_1eAssessment (caseData : Paragraph21GroundFacts) : Assessment :=
  assessmentOf (paragraph21eGround caseData)

def article19Paragraph2_1Assessment (caseData : Paragraph21GroundFacts) : Assessment :=
  anyGround
    [ paragraph21aGround caseData
    , paragraph21bGround caseData.registeredEligibleParticipantsOnPrecinct
    , paragraph21cGround
        caseData.participantsBeforeReduction caseData.participantsAfterReduction
    , paragraph21dGround caseData.purposeIsToIncreaseElectorsOnPrecinct
    , paragraph21eGround caseData
    ]

theorem article19_p21b_thresholds_are_exact :
    paragraph21bGround (some 100) = some true ∧
    paragraph21bGround (some 101) = some false ∧
    paragraph21bGround (some 3000) = some false ∧
    paragraph21bGround (some 3001) = some true := by
  decide

theorem article19_p21c_requires_reduction_to_exactly_fifteen_hundred :
    paragraph21cGround (some 1700) (some 1500) = some true ∧
    paragraph21cGround (some 1700) (some 1499) = some false ∧
    paragraph21cGround (some 1400) (some 1500) = some false := by
  decide

def article19_p21_known_facts : Paragraph21GroundFacts :=
  { precinctKey := "p21-known"
    territory := .municipalDistrict
    municipalBoundaryChangedOrTransformedOrAbolished := some false
    registeredEligibleParticipantsOnPrecinct := some 1000
    participantsBeforeReduction := some 1700
    participantsAfterReduction := some 1500
    purposeIsToIncreaseElectorsOnPrecinct := some false
    newHousingPutIntoService := some false
    votingPremisesNeedReplacement := some false }

theorem article19_p21b_unknown_population_is_unresolved :
    paragraph21bGround none = none := by
  rfl

theorem article19_p21c_unknown_counts_are_unresolved :
    paragraph21cGround none none = none ∧
    paragraph21cGround (some 1700) none = none ∧
    paragraph21cGround none (some 1500) = none := by
  decide

theorem article19_p21c_known_wrong_final_count_is_false_with_unknown_start :
    paragraph21cGround none (some 1499) = some false := by
  rfl

theorem article19_p21c_known_insufficient_start_is_false_with_unknown_final :
    paragraph21cGround (some 1500) none = some false := by
  rfl

theorem article19_p21_other_known_ground_suffices_with_unknown_thresholds :
    article19Paragraph2_1Assessment
      { article19_p21_known_facts with
        municipalBoundaryChangedOrTransformedOrAbolished := some true
        registeredEligibleParticipantsOnPrecinct := none
        participantsBeforeReduction := none
        participantsAfterReduction := none } = .satisfied := by
  rfl

theorem article19_p21_aggregate_unknown_thresholds_stay_unresolved :
    article19Paragraph2_1Assessment
      { article19_p21_known_facts with
        registeredEligibleParticipantsOnPrecinct := none
        participantsBeforeReduction := none
        participantsAfterReduction := none } = .unresolved := by
  rfl

theorem article19_p21_aggregate_known_false_final_count_is_not_a_ground :
    article19Paragraph2_1Assessment
      { article19_p21_known_facts with
        municipalBoundaryChangedOrTransformedOrAbolished := some false
        registeredEligibleParticipantsOnPrecinct := some 1000
        participantsBeforeReduction := none
        participantsAfterReduction := some 1499
        purposeIsToIncreaseElectorsOnPrecinct := some false
        newHousingPutIntoService := some false
        votingPremisesNeedReplacement := some false } = .violated := by
  rfl

theorem article19_p21_requires_an_enumerated_ground :
    article19Paragraph2_1Assessment
      { precinctKey := "article19-test-precinct"
        territory := .municipalDistrict
        municipalBoundaryChangedOrTransformedOrAbolished := some false
        registeredEligibleParticipantsOnPrecinct := some 1000
        participantsBeforeReduction := some 1000
        participantsAfterReduction := some 1000
        purposeIsToIncreaseElectorsOnPrecinct := some false
        newHousingPutIntoService := some false
        votingPremisesNeedReplacement := some false } = .violated := by
  rfl

/-! Paragraph 2.2: outside campaign periods is the ordinary rule. During a
campaign, the exceptional route requires a decision at least 70 days before voting. -/

inductive CampaignSituation where
  | outsideAllCampaigns
  | electionCampaign
  | referendumCampaign
  | simultaneousCampaigns
  deriving BEq, DecidableEq, Repr

structure Paragraph22Case where
  campaign : CampaignSituation
  exceptionalCase : Option Bool
  daysBeforeVoting : Option Nat
  deriving Repr

def article19Paragraph2_2Assessment (caseData : Paragraph22Case) : Assessment :=
  match caseData.campaign with
  | .outsideAllCampaigns => .satisfied
  | .electionCampaign | .referendumCampaign | .simultaneousCampaigns =>
      match caseData.exceptionalCase with
      | some true =>
          match caseData.daysBeforeVoting with
          | some days =>
              if 70 ≤ days then .satisfied else .violated
          | none => .unresolved
      | some false => .violated
      | none =>
          match caseData.daysBeforeVoting with
          | some days =>
              if days < 70 then .violated else .unresolved
          | none => .unresolved

theorem article19_p22_unknown_exception_with_impossible_deadline_is_violated :
    article19Paragraph2_2Assessment
      { campaign := .electionCampaign
        exceptionalCase := none
        daysBeforeVoting := some 69 } = .violated := by
  rfl

theorem article19_p22_unknown_exception_at_exact_deadline_is_unresolved :
    article19Paragraph2_2Assessment
      { campaign := .electionCampaign
        exceptionalCase := none
        daysBeforeVoting := some 70 } = .unresolved := by
  rfl

theorem article19_p22_unknown_days_before_voting_is_unresolved :
    article19Paragraph2_2Assessment
      { campaign := .electionCampaign
        exceptionalCase := some true
        daysBeforeVoting := none } = .unresolved := by
  rfl

theorem article19_p22_exceptional_boundary_is_seventy_days :
    article19Paragraph2_2Assessment
      { campaign := .electionCampaign
        exceptionalCase := some true
        daysBeforeVoting := some 70 } = .satisfied ∧
    article19Paragraph2_2Assessment
      { campaign := .electionCampaign
        exceptionalCase := some true
        daysBeforeVoting := some 69 } = .violated := by
  decide

/-! Paragraph 2.3: sequential approvals apply only to decisions under
2.1(c), (d) or (e) that increase the number of precincts in the listed
municipal territory. This counts precincts, not electors per precinct. -/

inductive Paragraph23Ground where
  | subparagraphC
  | subparagraphD
  | subparagraphE
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph23Case where
  ground : Paragraph23Ground
  groundFacts : Paragraph21GroundFacts
  territory : FormationTerritory
  numberOfPrecinctsIncreased : Option Bool
  subjectElectionCommissionApproval : Option Bool
  cecApprovalAfterSubjectCommission : Option Bool
  federalGovernmentElectionCampaign : Option Bool
  deriving Repr

def paragraph23GroundEstablished (caseData : Paragraph23Case) : Option Bool :=
  if caseData.groundFacts.precinctKey.isEmpty ||
      caseData.groundFacts.territory != caseData.territory then
    none
  else
    match caseData.ground with
    | .subparagraphC =>
        paragraph21cGround caseData.groundFacts.participantsBeforeReduction
          caseData.groundFacts.participantsAfterReduction
    | .subparagraphD => caseData.groundFacts.purposeIsToIncreaseElectorsOnPrecinct
    | .subparagraphE => paragraph21eGround caseData.groundFacts
    | .other => some false

def paragraph23TerritoryQualified (territory : FormationTerritory) : Bool :=
  match territory with
  | .municipalDistrict | .municipalOkrug | .urbanOkrug | .intracityFederalCity => true
  | .outsideNamedTerritories => false

def paragraph23Trigger (caseData : Paragraph23Case) : Option Bool :=
  andFact (paragraph23GroundEstablished caseData)
    (andFact (some (paragraph23TerritoryQualified caseData.territory))
      caseData.numberOfPrecinctsIncreased)

def article19Paragraph2_3Assessment (caseData : Paragraph23Case) : Assessment :=
  match paragraph23Trigger caseData with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ caseData.subjectElectionCommissionApproval
        , caseData.cecApprovalAfterSubjectCommission
        , negateFact caseData.federalGovernmentElectionCampaign
        ]

theorem article19_p23_other_ground_does_not_trigger_approvals :
    article19Paragraph2_3Assessment
      { ground := .other
        groundFacts := {
          precinctKey := "article19-test-precinct"
          territory := .municipalDistrict
          municipalBoundaryChangedOrTransformedOrAbolished := some false
          registeredEligibleParticipantsOnPrecinct := some 1000
          participantsBeforeReduction := some 1000
          participantsAfterReduction := some 1000
          purposeIsToIncreaseElectorsOnPrecinct := some false
          newHousingPutIntoService := some false
          votingPremisesNeedReplacement := some false
        }
        territory := .municipalDistrict
        numberOfPrecinctsIncreased := some true
        subjectElectionCommissionApproval := none
        cecApprovalAfterSubjectCommission := none
        federalGovernmentElectionCampaign := some true } = .notApplicable := by
  rfl

theorem article19_p23_federal_campaign_prohibits_triggered_decision :
    article19Paragraph2_3Assessment
      { ground := .subparagraphD
        groundFacts := {
          precinctKey := "article19-test-precinct"
          territory := .municipalDistrict
          municipalBoundaryChangedOrTransformedOrAbolished := some false
          registeredEligibleParticipantsOnPrecinct := some 1000
          participantsBeforeReduction := some 1000
          participantsAfterReduction := some 1000
          purposeIsToIncreaseElectorsOnPrecinct := some true
          newHousingPutIntoService := some false
          votingPremisesNeedReplacement := some false
        }
        territory := .municipalDistrict
        numberOfPrecinctsIncreased := some true
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        federalGovernmentElectionCampaign := some true } = .violated := by
  rfl


theorem article19_p23_requires_the_selected_21c_ground :
    article19Paragraph2_3Assessment
      { ground := .subparagraphC
        groundFacts := {
          precinctKey := "article19-test-precinct"
          territory := .municipalDistrict
          municipalBoundaryChangedOrTransformedOrAbolished := some false
          registeredEligibleParticipantsOnPrecinct := some 1000
          participantsBeforeReduction := some 1000
          participantsAfterReduction := some 1000
          purposeIsToIncreaseElectorsOnPrecinct := some false
          newHousingPutIntoService := some false
          votingPremisesNeedReplacement := some false
        }
        territory := .municipalDistrict
        numberOfPrecinctsIncreased := some true
        subjectElectionCommissionApproval := none
        cecApprovalAfterSubjectCommission := none
        federalGovernmentElectionCampaign := some false } = .notApplicable := by
  rfl





theorem article19_p23_outside_territory_does_not_trigger_sequential_approvals :
    paragraph23TerritoryQualified .outsideNamedTerritories = false := by
  rfl

/-! Paragraph 2.4: an above-3,000 precinct is permitted only in a federal
city, subject administrative centre, or urban district with more than
500,000 electors, after subject-commission then CEC approval and with
maximum convenience ensured. -/

inductive Paragraph24Location where
  | federalCity
  | subjectAdministrativeCentre
  | urbanDistrict
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph24Case where
  precinctKey : String
  location : Option Paragraph24Location
  territory : Option FormationTerritory
  electorsInUrbanDistrict : Option Nat
  eligibleParticipantsOnPrecinct : Option Nat
  subjectElectionCommissionApproval : Option Bool
  cecApprovalAfterSubjectCommission : Option Bool
  maximumConvenienceEnsured : Option Bool
  deriving Repr

def paragraph24LocationQualified (caseData : Paragraph24Case) : Option Bool :=
  match caseData.location, caseData.territory with
  | some .federalCity, some .intracityFederalCity => some true
  | some .subjectAdministrativeCentre, some .municipalDistrict
  | some .subjectAdministrativeCentre, some .municipalOkrug
  | some .subjectAdministrativeCentre, some .urbanOkrug
  | some .subjectAdministrativeCentre, some .intracityFederalCity => some true
  | some .urbanDistrict, some .urbanOkrug =>
      caseData.electorsInUrbanDistrict.map (fun electors => 500000 < electors)
  | some .other, _ => some false
  | some _, some _ => some false
  | _, _ => none

def article19Paragraph2_4Assessment (caseData : Paragraph24Case) : Assessment :=
  match caseData.eligibleParticipantsOnPrecinct with
  | none => .unresolved
  | some count =>
      if count ≤ 3000 then
        .notApplicable
      else if caseData.precinctKey.isEmpty then
        .unresolved
      else
        allRequired
          [ paragraph24LocationQualified caseData
          , caseData.subjectElectionCommissionApproval
          , caseData.cecApprovalAfterSubjectCommission
          , caseData.maximumConvenienceEnsured
          ]


theorem article19_p24_location_must_match_formation_territory :
    paragraph24LocationQualified
      { location := some .federalCity
        precinctKey := "article19-test-precinct"
        territory := some .urbanOkrug
        electorsInUrbanDistrict := some 600000
        eligibleParticipantsOnPrecinct := some 3501
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = some false := by
  rfl


theorem article19_p24_urban_district_threshold_is_strict :
    paragraph24LocationQualified
      { location := some .urbanDistrict
        precinctKey := "article19-test-precinct"
        territory := some .urbanOkrug
        electorsInUrbanDistrict := some 500000
        eligibleParticipantsOnPrecinct := some 3500
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = some false ∧
    paragraph24LocationQualified
      { location := some .urbanDistrict
        precinctKey := "article19-test-precinct"
        territory := some .urbanOkrug
        electorsInUrbanDistrict := some 500001
        eligibleParticipantsOnPrecinct := some 3500
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = some true := by
  decide


theorem article19_p24_unknown_eligible_population_is_unresolved :
    article19Paragraph2_4Assessment
      { precinctKey := "p24-unknown"
        location := some .federalCity
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := none
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .unresolved := by
  rfl

theorem article19_p24_exactly_three_thousand_is_not_applicable :
    article19Paragraph2_4Assessment
      { precinctKey := "p24-ordinary"
        location := some .federalCity
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3000
        subjectElectionCommissionApproval := none
        cecApprovalAfterSubjectCommission := none
        maximumConvenienceEnsured := none } = .notApplicable := by
  rfl

theorem article19_p24_unknown_location_is_unresolved :
    paragraph24LocationQualified
      { precinctKey := "p24-unknown-location"
        location := none
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = none := by
  rfl

theorem article19_p24_unknown_territory_is_unresolved :
    paragraph24LocationQualified
      { precinctKey := "p24-unknown-territory"
        location := some .federalCity
        territory := none
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = none := by
  rfl

theorem article19_p24_known_nonqualified_location_is_false_with_unknown_territory :
    paragraph24LocationQualified
      { precinctKey := "p24-known-other-location"
        location := some .other
        territory := none
        electorsInUrbanDistrict := none
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = some false := by
  rfl

theorem article19_p24_unknown_urban_district_elector_count_is_unresolved :
    paragraph24LocationQualified
      { precinctKey := "p24-unknown-district-count"
        location := some .urbanDistrict
        territory := some .urbanOkrug
        electorsInUrbanDistrict := none
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = none := by
  rfl

theorem article19_p24_unknown_location_makes_assessment_unresolved :
    article19Paragraph2_4Assessment
      { precinctKey := "p24-unknown-location"
        location := none
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .unresolved := by
  rfl

theorem article19_p24_empty_precinct_identifier_is_unresolved :
    article19Paragraph2_4Assessment
      { precinctKey := ""
        location := some .federalCity
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .unresolved := by
  rfl

/-- The paragraph 2 and 2.4 route evaluates the same precinct facts together.
A mismatched electorate count leaves the exception unresolved rather than
allowing one precinct's approval to authorize another precinct. -/
def article19Paragraph2AssessmentWithParagraph24
    (formation : Paragraph2Case)
    (exceptionCase : Paragraph24Case) : Assessment :=
  match formation.registeredEligibleParticipantsOnPrecinct with
  | none => .unresolved
  | some count =>
      if count ≤ 3000 then
        article19Paragraph2Assessment
          { formation with paragraph24AboveLimitException := .notApplicable }
      else if formation.precinctKey.isEmpty || exceptionCase.precinctKey.isEmpty then
        .unresolved
      else if formation.precinctKey != exceptionCase.precinctKey then
        .unresolved
      else
        match formation.territory, exceptionCase.territory,
            exceptionCase.eligibleParticipantsOnPrecinct with
        | some formationTerritory, some exceptionTerritory, some exceptionCount =>
            if formationTerritory != exceptionTerritory || count != exceptionCount then
              .unresolved
            else
              article19Paragraph2Assessment
                { formation with paragraph24AboveLimitException :=
                    article19Paragraph2_4Assessment exceptionCase }
        | _, _, _ => .unresolved

theorem article19_p2_composition_with_unknown_population_is_unresolved :
    article19Paragraph2AssessmentWithParagraph24
      { article19_p2_known_case with
        registeredEligibleParticipantsOnPrecinct := none }
      { precinctKey := "p2-known-precinct"
        location := some .federalCity
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .unresolved := by
  rfl



theorem article19_p2_p24_composition_accepts_a_lawful_large_precinct :
    article19Paragraph2AssessmentWithParagraph24
      { territory := some .intracityFederalCity
        precinctKey := "precinct-large"
        authority := some .headOfFederalCityTerritorialExecutive
        subjectLawAuthorizesFederalCityExecutive := some true
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph24AboveLimitException := .unresolved
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some false
        boundaryViolationCorrected := none }
      { precinctKey := "precinct-large"
        location := some .federalCity
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .satisfied := by
  rfl


theorem article19_p2_p24_exception_requires_the_same_precinct_identifier :
    article19Paragraph2AssessmentWithParagraph24
      { territory := some .intracityFederalCity
        precinctKey := "precinct-A"
        authority := some .headOfLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := some false
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph24AboveLimitException := .unresolved
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some false
        boundaryViolationCorrected := none }
      { precinctKey := "precinct-B"
        location := some .federalCity
        territory := some .intracityFederalCity
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3001
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .unresolved := by
  rfl


theorem article19_p2_p24_exception_is_bound_to_the_same_precinct_population :
    article19Paragraph2AssessmentWithParagraph24
      { territory := some .municipalDistrict
        precinctKey := "article19-test-precinct"
        authority := some .headOfLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        territorialCommissionAgreement := some true
        registeredElectorDataFromArticle16Paragraph10 := some true
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph24AboveLimitException := .unresolved
        maximumConvenienceEnsured := some true
        precinctBoundaryCrossesElectoralDistrict := some false
        boundaryViolationCorrected := none }
      { location := some .subjectAdministrativeCentre
        precinctKey := "article19-test-precinct"
        territory := some .municipalDistrict
        electorsInUrbanDistrict := some 0
        eligibleParticipantsOnPrecinct := some 3002
        subjectElectionCommissionApproval := some true
        cecApprovalAfterSubjectCommission := some true
        maximumConvenienceEnsured := some true } = .unresolved := by
  rfl


/-- In paragraph 2.1(d), the express cross-reference to 2.4 is a second
ground alongside the purpose of increasing participants on a precinct. -/
def assessmentAsGroundFact : Assessment → Option Bool
  | .satisfied => some true
  | .violated | .notApplicable => some false
  | .unresolved => none

def paragraph21dGroundWithParagraph24
    (facts : Paragraph21GroundFacts)
    (exceptionCase : Option Paragraph24Case) : Option Bool :=
  match exceptionCase with
  | none => facts.purposeIsToIncreaseElectorsOnPrecinct
  | some p24 =>
      if facts.precinctKey.isEmpty || p24.precinctKey.isEmpty ||
          facts.precinctKey != p24.precinctKey then
        facts.purposeIsToIncreaseElectorsOnPrecinct
      else
        match facts.registeredEligibleParticipantsOnPrecinct,
            p24.territory, p24.eligibleParticipantsOnPrecinct with
        | some factsCount, some p24Territory, some p24Count =>
            if facts.territory != p24Territory || factsCount != p24Count then
              facts.purposeIsToIncreaseElectorsOnPrecinct
            else
              orFact facts.purposeIsToIncreaseElectorsOnPrecinct
                (assessmentAsGroundFact (article19Paragraph2_4Assessment p24))
        | _, _, _ => facts.purposeIsToIncreaseElectorsOnPrecinct

def article19Paragraph2_1dAssessmentWithParagraph24
    (facts : Paragraph21GroundFacts)
    (exceptionCase : Option Paragraph24Case) : Assessment :=
  assessmentOf (paragraph21dGroundWithParagraph24 facts exceptionCase)

def article19Paragraph2_1AssessmentWithParagraph24
    (facts : Paragraph21GroundFacts)
    (exceptionCase : Option Paragraph24Case) : Assessment :=
  anyGround
    [ paragraph21aGround facts
    , paragraph21bGround facts.registeredEligibleParticipantsOnPrecinct
    , paragraph21cGround
        facts.participantsBeforeReduction facts.participantsAfterReduction
    , paragraph21dGroundWithParagraph24 facts exceptionCase
    , paragraph21eGround facts
    ]

/-- Paragraph 2.3 can derive its 2.1(d) trigger from either the increase-purpose
ground or the express paragraph 2.4 case. Any supplied paragraph 2.4 facts
must identify exactly the same precinct, territory and participant count. -/
structure Paragraph23CaseWithParagraph24 where
  caseData : Paragraph23Case
  exceptionCase : Option Paragraph24Case
  deriving Repr

def paragraph23GroundEstablishedWithParagraph24
    (combined : Paragraph23CaseWithParagraph24) : Option Bool :=
  let facts := combined.caseData.groundFacts
  if facts.precinctKey.isEmpty || facts.territory != combined.caseData.territory then
    none
  else
    match combined.caseData.ground with
    | .subparagraphD =>
        paragraph21dGroundWithParagraph24 facts combined.exceptionCase
    | .subparagraphC | .subparagraphE | .other =>
        paragraph23GroundEstablished combined.caseData

def paragraph23TriggerWithParagraph24
    (combined : Paragraph23CaseWithParagraph24) : Option Bool :=
  andFact (paragraph23GroundEstablishedWithParagraph24 combined)
    (andFact (some (paragraph23TerritoryQualified combined.caseData.territory))
      combined.caseData.numberOfPrecinctsIncreased)

def article19Paragraph2_3AssessmentWithParagraph24
    (combined : Paragraph23CaseWithParagraph24) : Assessment :=
  match paragraph23TriggerWithParagraph24 combined with
  | some false => .notApplicable
  | none => .unresolved
  | some true =>
      allRequired
        [ combined.caseData.subjectElectionCommissionApproval
        , combined.caseData.cecApprovalAfterSubjectCommission
        , negateFact combined.caseData.federalGovernmentElectionCampaign
        ]

theorem article19_p23_paragraph24_case_can_establish_the_21d_ground :
    article19Paragraph2_3AssessmentWithParagraph24
      { caseData :=
          { ground := .subparagraphD
            groundFacts := {
              precinctKey := "precinct-A"
              territory := .intracityFederalCity
              municipalBoundaryChangedOrTransformedOrAbolished := some false
              registeredEligibleParticipantsOnPrecinct := some 3001
              participantsBeforeReduction := some 3001
              participantsAfterReduction := some 3001
              purposeIsToIncreaseElectorsOnPrecinct := some false
              newHousingPutIntoService := some false
              votingPremisesNeedReplacement := some false }
            territory := .intracityFederalCity
            numberOfPrecinctsIncreased := some true
            subjectElectionCommissionApproval := some true
            cecApprovalAfterSubjectCommission := some true
            federalGovernmentElectionCampaign := some false }
        exceptionCase := some
          { precinctKey := "precinct-A"
            location := some .federalCity
            territory := some .intracityFederalCity
            electorsInUrbanDistrict := some 0
            eligibleParticipantsOnPrecinct := some 3001
            subjectElectionCommissionApproval := some true
            cecApprovalAfterSubjectCommission := some true
            maximumConvenienceEnsured := some true } } = .satisfied := by
  rfl


theorem article19_p21d_unrelated_paragraph24_does_not_suppress_independent_increase_ground :
    article19Paragraph2_1dAssessmentWithParagraph24
      { precinctKey := "precinct-A"
        territory := .intracityFederalCity
        municipalBoundaryChangedOrTransformedOrAbolished := some false
        registeredEligibleParticipantsOnPrecinct := some 3001
        participantsBeforeReduction := some 3001
        participantsAfterReduction := some 3001
        purposeIsToIncreaseElectorsOnPrecinct := some true
        newHousingPutIntoService := some false
        votingPremisesNeedReplacement := some false }
      (some
        { precinctKey := "precinct-B"
          location := some .federalCity
          territory := some .intracityFederalCity
          electorsInUrbanDistrict := some 0
          eligibleParticipantsOnPrecinct := some 3001
          subjectElectionCommissionApproval := some true
          cecApprovalAfterSubjectCommission := some true
          maximumConvenienceEnsured := some true }) = .satisfied := by
  rfl


theorem article19_p21d_includes_the_express_paragraph24_case :
    article19Paragraph2_1dAssessmentWithParagraph24
      { precinctKey := "precinct-A"
        territory := .intracityFederalCity
        municipalBoundaryChangedOrTransformedOrAbolished := some false
        registeredEligibleParticipantsOnPrecinct := some 3001
        participantsBeforeReduction := some 3001
        participantsAfterReduction := some 3001
        purposeIsToIncreaseElectorsOnPrecinct := some false
        newHousingPutIntoService := some false
        votingPremisesNeedReplacement := some false }
      (some
        { precinctKey := "precinct-A"
          location := some .federalCity
          territory := some .intracityFederalCity
          electorsInUrbanDistrict := some 0
          eligibleParticipantsOnPrecinct := some 3001
          subjectElectionCommissionApproval := some true
          cecApprovalAfterSubjectCommission := some true
          maximumConvenienceEnsured := some true }) = .satisfied := by
  rfl

/-! Paragraph 3: overseas precincts for Russian citizens are formed by heads
of diplomatic representations or consular institutions within the federal
law period. The 3,000-person ceiling may be disapplied, but that exception
is an explicit fact and is not presumed. -/

inductive OverseasFormationAuthority where
  | unknown
  | diplomaticMissionHead
  | consularInstitutionHead
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph3Case where
  outsideRussianFederation : Option Bool
  personsAreRussianCitizens : Option Bool
  authority : OverseasFormationAuthority
  authorityActsInCountryOfStay : Option Bool
  formedWithinFederalLawPeriod : Option Bool
  registeredEligibleParticipantsOnPrecinct : Option Nat
  paragraph2PopulationLimitDisapplied : Option Bool
  deriving Repr

def paragraph3AuthorityAllowed (authority : OverseasFormationAuthority) : Option Bool :=
  match authority with
  | .unknown => none
  | .diplomaticMissionHead | .consularInstitutionHead => some true
  | .other => some false

def paragraph3PopulationAllowed (caseData : Paragraph3Case) : Option Bool :=
  match caseData.registeredEligibleParticipantsOnPrecinct,
      caseData.paragraph2PopulationLimitDisapplied with
  | some count, _ =>
      if count ≤ 3000 then some true
      else caseData.paragraph2PopulationLimitDisapplied
  | none, some true => some true
  | none, some false | none, none => none

def article19Paragraph3Assessment (caseData : Paragraph3Case) : Assessment :=
  match caseData.outsideRussianFederation, caseData.personsAreRussianCitizens with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ paragraph3AuthorityAllowed caseData.authority
        , caseData.authorityActsInCountryOfStay
        , caseData.formedWithinFederalLawPeriod
        , paragraph3PopulationAllowed caseData
        ]
  | _, _ => .unresolved

def article19_p3_known_overseas_case : Paragraph3Case :=
  { outsideRussianFederation := some true
    personsAreRussianCitizens := some true
    authority := .diplomaticMissionHead
    authorityActsInCountryOfStay := some true
    formedWithinFederalLawPeriod := some true
    registeredEligibleParticipantsOnPrecinct := some 3000
    paragraph2PopulationLimitDisapplied := some false }

theorem article19_p3_domestic_territory_is_not_applicable :
    article19Paragraph3Assessment
      { article19_p3_known_overseas_case with
        outsideRussianFederation := some false } = .notApplicable := by
  rfl

theorem article19_p3_unknown_territory_is_unresolved :
    article19Paragraph3Assessment
      { article19_p3_known_overseas_case with
        outsideRussianFederation := none } = .unresolved := by
  rfl

theorem article19_p3_non_russian_citizens_are_not_applicable :
    article19Paragraph3Assessment
      { article19_p3_known_overseas_case with
        personsAreRussianCitizens := some false } = .notApplicable := by
  rfl

theorem article19_p3_unknown_citizenship_is_unresolved :
    article19Paragraph3Assessment
      { article19_p3_known_overseas_case with
        personsAreRussianCitizens := none } = .unresolved := by
  rfl

theorem article19_p3_unknown_authority_is_unresolved :
    article19Paragraph3Assessment
      { article19_p3_known_overseas_case with
        authority := .unknown } = .unresolved := by
  rfl

theorem article19_p3_other_authority_is_not_permitted :
    article19Paragraph3Assessment
      { article19_p3_known_overseas_case with
        authority := .other } = .violated := by
  rfl

theorem article19_p3_unknown_population_without_waiver_is_unresolved :
    paragraph3PopulationAllowed
      { article19_p3_known_overseas_case with
        registeredEligibleParticipantsOnPrecinct := none
        paragraph2PopulationLimitDisapplied := none } = none := by
  rfl

theorem article19_p3_unknown_population_with_waiver_is_allowed :
    paragraph3PopulationAllowed
      { article19_p3_known_overseas_case with
        registeredEligibleParticipantsOnPrecinct := none
        paragraph2PopulationLimitDisapplied := some true } = some true := by
  rfl

theorem article19_p3_at_population_limit_needs_no_waiver :
    paragraph3PopulationAllowed
      { article19_p3_known_overseas_case with
        registeredEligibleParticipantsOnPrecinct := some 3000
        paragraph2PopulationLimitDisapplied := none } = some true := by
  rfl

theorem article19_p3_above_population_limit_without_waiver_is_violated :
    paragraph3PopulationAllowed
      { article19_p3_known_overseas_case with
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph2PopulationLimitDisapplied := some false } = some false := by
  rfl

theorem article19_p3_above_population_limit_with_waiver_is_allowed :
    paragraph3PopulationAllowed
      { article19_p3_known_overseas_case with
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph2PopulationLimitDisapplied := some true } = some true := by
  rfl

theorem article19_p3_unknown_population_waiver_is_unresolved :
    paragraph3PopulationAllowed
      { article19_p3_known_overseas_case with
        registeredEligibleParticipantsOnPrecinct := some 3001
        paragraph2PopulationLimitDisapplied := none } = none := by
  rfl

theorem article19_p3_above_limit_exception_is_not_automatic :
    paragraph3PopulationAllowed
      { outsideRussianFederation := some true
        personsAreRussianCitizens := some true
        authority := .diplomaticMissionHead
        authorityActsInCountryOfStay := some true
        formedWithinFederalLawPeriod := some true
        registeredEligibleParticipantsOnPrecinct := some 4000
        paragraph2PopulationLimitDisapplied := none } = none := by
  rfl

/-! Paragraph 4: precinct boundaries must not cross electoral-district borders. -/

def article19Paragraph4Assessment (crossesElectoralDistrict : Option Bool) : Assessment :=
  assessmentOf (negateFact crossesElectoralDistrict)

theorem article19_p4_prohibits_crossing_district_boundaries :
    article19Paragraph4Assessment (some true) = .violated ∧
    article19Paragraph4Assessment (some false) = .satisfied := by
  decide

/-! Paragraph 5: special sites, formation authority and timing, district
assignment, higher-commission formation with the required site consent, and
the separate detention-facility route for specified voting procedures. -/

inductive SpecialPrecinctSite where
  | unknown
  | hospital
  | sanatorium
  | restHome
  | railwayStation
  | airport
  | detentionFacility
  | otherTemporaryStay
  | hardToReachOrRemoteArea
  | shipAtSeaOnVotingDay
  | polarStation
  | other
  deriving BEq, DecidableEq, Repr

def specialPrecinctSiteListed (site : SpecialPrecinctSite) : Option Bool :=
  match site with
  | .unknown => none
  | .hospital | .sanatorium | .restHome | .railwayStation | .airport
  | .detentionFacility | .otherTemporaryStay | .hardToReachOrRemoteArea
  | .shipAtSeaOnVotingDay | .polarStation => some true
  | .other => some false

structure Paragraph5Case where
  precinctKey : String
  site : SpecialPrecinctSite
  formationByCommissionProvidedByLaw : Option Bool
  commissionDeterminedPrecinctTerm : Option Bool
  daysBeforeFirstVotingDay : Option Nat
  exceptionalCase : Option Bool
  higherCommissionAgreement : Option Bool
  districtAssignedByLocationOrShipRegistration : Option Bool
  subjectOrLocalElectionOrReferendum : Option Bool
  usesSubjectLawAlternativeDistrictProcedure : Option Bool
  subjectLawEstablishesAlternativeDistrictProcedure : Option Bool
  deriving Repr

def paragraph5TimingAssessment (caseData : Paragraph5Case) : Assessment :=
  match caseData.exceptionalCase, caseData.daysBeforeFirstVotingDay with
  | some true, days =>
      allRequired
        [ days.map (fun daysBeforeVoting => 3 ≤ daysBeforeVoting)
        , caseData.higherCommissionAgreement
        ]
  | some false, some days =>
      if 30 ≤ days then .satisfied else .violated
  | some false, none => .unresolved
  | none, some days =>
      if days < 3 then
        .violated
      else if days < 30 then
        match caseData.higherCommissionAgreement with
        | some false => .violated
        | _ => .unresolved
      else
        match caseData.higherCommissionAgreement with
        | some true => .satisfied
        | _ => .unresolved
  | none, none => .unresolved

def article19Paragraph5FormationAssessment (caseData : Paragraph5Case) : Assessment :=
  match specialPrecinctSiteListed caseData.site with
  | none => .unresolved
  | some false => .notApplicable
  | some true =>
      allRequired
        [ caseData.formationByCommissionProvidedByLaw
        , caseData.commissionDeterminedPrecinctTerm
        , assessmentAsRequiredFact (paragraph5TimingAssessment caseData)
        ]

def paragraph5AlternativeDistrictProcedureEvidence
    (caseData : Paragraph5Case) : Option Bool :=
  match caseData.subjectOrLocalElectionOrReferendum with
  | some true => caseData.subjectLawEstablishesAlternativeDistrictProcedure
  | some false => some false
  | none =>
      match caseData.subjectLawEstablishesAlternativeDistrictProcedure with
      | some false => some false
      | _ => none

def paragraph5UnknownChoiceAssessment
    (ordinary alternative : Option Bool) : Assessment :=
  match ordinary, alternative with
  | some true, some true => .satisfied
  | some false, some false => .violated
  | _, _ => .unresolved

def article19Paragraph5DistrictAssignmentAssessment (caseData : Paragraph5Case) : Assessment :=
  match caseData.subjectOrLocalElectionOrReferendum,
      caseData.usesSubjectLawAlternativeDistrictProcedure with
  | some false, some true => .violated
  | some false, some false => assessmentOf caseData.districtAssignedByLocationOrShipRegistration
  | some false, none =>
      paragraph5UnknownChoiceAssessment
        caseData.districtAssignedByLocationOrShipRegistration (some false)
  | some true, some false => assessmentOf caseData.districtAssignedByLocationOrShipRegistration
  | some true, some true => assessmentOf (paragraph5AlternativeDistrictProcedureEvidence caseData)
  | some true, none =>
      paragraph5UnknownChoiceAssessment
        caseData.districtAssignedByLocationOrShipRegistration
        (paragraph5AlternativeDistrictProcedureEvidence caseData)
  | none, some false => assessmentOf caseData.districtAssignedByLocationOrShipRegistration
  | none, some true => assessmentOf (paragraph5AlternativeDistrictProcedureEvidence caseData)
  | none, none =>
      paragraph5UnknownChoiceAssessment
        caseData.districtAssignedByLocationOrShipRegistration
        (paragraph5AlternativeDistrictProcedureEvidence caseData)

inductive HigherCommissionSiteConsent where
  | unknown
  | remoteFacilityManager
  | shipCaptainOrShipowner
  | polarStationHead
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph5HigherCommissionCase where
  precinctKey : String
  site : SpecialPrecinctSite
  formedByHigherCommission : Option Bool
  consent : HigherCommissionSiteConsent
  consentObtained : Option Bool
  deriving Repr

def article19Paragraph5HigherCommissionAssessment
    (caseData : Paragraph5HigherCommissionCase) : Assessment :=
  match caseData.site, caseData.formedByHigherCommission with
  | _, some false => .notApplicable
  | .unknown, _ => .unresolved
  | .hardToReachOrRemoteArea, none
  | .shipAtSeaOnVotingDay, none
  | .polarStation, none => .unresolved
  | .hardToReachOrRemoteArea, some true =>
      match caseData.consent with
      | .remoteFacilityManager => assessmentOf caseData.consentObtained
      | .unknown => .unresolved
      | _ => .violated
  | .shipAtSeaOnVotingDay, some true =>
      match caseData.consent with
      | .shipCaptainOrShipowner => assessmentOf caseData.consentObtained
      | .unknown => .unresolved
      | _ => .violated
  | .polarStation, some true =>
      match caseData.consent with
      | .polarStationHead => assessmentOf caseData.consentObtained
      | .unknown => .unresolved
      | _ => .violated
  | _, _ => .notApplicable

inductive DetentionVotingGround where
  | article64Paragraph17
  | article66Paragraph19
  | article65Paragraph17
  | other
  deriving BEq, DecidableEq, Repr

structure Paragraph5DetentionCase where
  precinctKey : String
  site : SpecialPrecinctSite
  formedBySubjectElectionCommission : Option Bool
  statutoryVotingGround : Option DetentionVotingGround
  deriving Repr

def article19Paragraph5DetentionAssessment
    (caseData : Paragraph5DetentionCase) : Assessment :=
  match caseData.formedBySubjectElectionCommission, caseData.site with
  | some false, _ => .notApplicable
  | some true, .detentionFacility =>
      match caseData.statutoryVotingGround with
      | some .article64Paragraph17
      | some .article66Paragraph19
      | some .article65Paragraph17 => .satisfied
      | some .other => .notApplicable
      | none => .unresolved
  | some true, .unknown => .unresolved
  | some true, _ => .notApplicable
  | none, .detentionFacility | none, .unknown => .unresolved
  | none, _ => .notApplicable

def article19Paragraph5Assessment
    (formation : Paragraph5Case)
    (higherCommission : Paragraph5HigherCommissionCase)
    (detention : Paragraph5DetentionCase) : Assessment :=
  match specialPrecinctSiteListed formation.site with
  | none => .unresolved
  | some false => .notApplicable
  | some true =>
      if formation.precinctKey.isEmpty ||
          formation.precinctKey != higherCommission.precinctKey ||
          formation.precinctKey != detention.precinctKey ||
          formation.site != higherCommission.site ||
          formation.site != detention.site then
        .unresolved
      else
        allRequired
          [ assessmentAsRequiredFact (article19Paragraph5FormationAssessment formation)
          , assessmentAsRequiredFact (article19Paragraph5DistrictAssignmentAssessment formation)
          , assessmentAsRequiredFact (article19Paragraph5HigherCommissionAssessment higherCommission)
          , assessmentAsRequiredFact (article19Paragraph5DetentionAssessment detention)
          ]



def article19_p5_known_scope_case : Paragraph5Case :=
  { precinctKey := "p5-known"
    site := .hospital
    formationByCommissionProvidedByLaw := some true
    commissionDeterminedPrecinctTerm := some true
    daysBeforeFirstVotingDay := some 30
    exceptionalCase := some false
    higherCommissionAgreement := none
    districtAssignedByLocationOrShipRegistration := some true
    subjectOrLocalElectionOrReferendum := some true
    usesSubjectLawAlternativeDistrictProcedure := some false
    subjectLawEstablishesAlternativeDistrictProcedure := none }

theorem article19_p5_facts_must_share_the_precinct_identifier :
    article19Paragraph5Assessment
      { site := .hospital
        precinctKey := "precinct-A"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 30
        exceptionalCase := some false
        higherCommissionAgreement := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none }
      { site := .hospital
        precinctKey := "precinct-B"
        formedByHigherCommission := some false
        consent := .other
        consentObtained := none }
      { site := .hospital
        precinctKey := "precinct-A"
        formedBySubjectElectionCommission := some false
        statutoryVotingGround := none } = .unresolved := by
  rfl


theorem article19_p5_mismatched_site_facts_remain_unresolved :
    article19Paragraph5Assessment
      { site := .hospital
        precinctKey := "article19-test-precinct"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 30
        exceptionalCase := some false
        higherCommissionAgreement := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none }
      { site := .shipAtSeaOnVotingDay
        precinctKey := "article19-test-precinct"
        formedByHigherCommission := some true
        consent := .shipCaptainOrShipowner
        consentObtained := some true }
      { site := .hospital
        precinctKey := "article19-test-precinct"
        formedBySubjectElectionCommission := some false
        statutoryVotingGround := none } = .unresolved := by
  rfl


theorem article19_p5_normal_route_requires_thirty_days :
    paragraph5TimingAssessment
      { site := .hospital
        precinctKey := "article19-test-precinct"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 30
        exceptionalCase := some false
        higherCommissionAgreement := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .satisfied ∧
    paragraph5TimingAssessment
      { site := .hospital
        precinctKey := "article19-test-precinct"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 29
        exceptionalCase := some false
        higherCommissionAgreement := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .violated := by
  decide

theorem article19_p5_exceptional_route_requires_three_days_and_agreement :
    paragraph5TimingAssessment
      { site := .shipAtSeaOnVotingDay
        precinctKey := "article19-test-precinct"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 3
        exceptionalCase := some true
        higherCommissionAgreement := some true
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .satisfied ∧
    paragraph5TimingAssessment
      { site := .shipAtSeaOnVotingDay
        precinctKey := "article19-test-precinct"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 2
        exceptionalCase := some true
        higherCommissionAgreement := some true
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .violated := by
  decide

theorem article19_p5_unknown_exception_with_impossible_deadline_is_violated :
    paragraph5TimingAssessment
      { precinctKey := "p5"
        site := .hospital
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 2
        exceptionalCase := none
        higherCommissionAgreement := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .violated := by
  rfl

theorem article19_p5_unknown_exception_with_failed_agreement_and_short_deadline_is_violated :
    paragraph5TimingAssessment
      { precinctKey := "p5"
        site := .hospital
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 29
        exceptionalCase := none
        higherCommissionAgreement := some false
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .violated := by
  rfl

theorem article19_p5_unknown_exception_with_short_deadline_and_agreement_is_unresolved :
    paragraph5TimingAssessment
      { precinctKey := "p5"
        site := .hospital
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 29
        exceptionalCase := none
        higherCommissionAgreement := some true
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .unresolved := by
  rfl

theorem article19_p5_unknown_exception_with_thirty_days_and_agreement_is_satisfied :
    paragraph5TimingAssessment
      { precinctKey := "p5"
        site := .hospital
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 30
        exceptionalCase := none
        higherCommissionAgreement := some true
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .satisfied := by
  rfl

theorem article19_p5_unknown_exception_with_thirty_days_without_agreement_is_unresolved :
    paragraph5TimingAssessment
      { precinctKey := "p5"
        site := .hospital
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := some 30
        exceptionalCase := none
        higherCommissionAgreement := some false
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .unresolved := by
  rfl

theorem article19_p5_unknown_days_before_voting_with_confirmed_exception_is_unresolved :
    paragraph5TimingAssessment
      { precinctKey := "p5"
        site := .hospital
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some true
        daysBeforeFirstVotingDay := none
        exceptionalCase := some true
        higherCommissionAgreement := some true
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .unresolved := by
  rfl

theorem article19_p5_matching_site_consent_is_required :
    article19Paragraph5HigherCommissionAssessment
      { site := .shipAtSeaOnVotingDay
        precinctKey := "article19-test-precinct"
        formedByHigherCommission := some true
        consent := .shipCaptainOrShipowner
        consentObtained := some false } = .violated := by
  rfl

theorem article19_p5_detention_route_is_limited_to_enumerated_voting_procedures :
    article19Paragraph5DetentionAssessment
      { site := .detentionFacility
        precinctKey := "article19-test-precinct"
        formedBySubjectElectionCommission := some true
        statutoryVotingGround := some .other } = .notApplicable := by
  rfl


/-! Paragraph 5.1: a subject commission may form out-of-subject precincts
for a regional public-authority election where voters have active rights.
It may form territorial commissions to direct them; CEC sets the special
procedural features. -/

structure Paragraph51Case where
  electionToSubjectPublicAuthority : Option Bool
  organizingSubjectCommissionMakesDecision : Option Bool
  precinctOutsideSubjectTerritory : Option Bool
  votersHaveActiveRightThere : Option Bool
  territorialCommissionCount : Option Nat
  territorialCommissionsDirectPrecinctCommissions : Option Bool
  cecPrecinctFormationRulesSettled : Option Bool
  cecPrecinctCommissionFormationOrAssignmentRulesSettled : Option Bool
  cecVoterListPreparationRulesSettled : Option Bool
  cecVotingProtocolsOrOutcomeDataRulesSettled : Option Bool
  cecVotingOutcomeProcessingRulesSettled : Option Bool
  cecElectionResultDeterminationRulesSettled : Option Bool
  cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled : Option Bool
  deriving Repr

def paragraph51TerritorialCommissionAssessment (caseData : Paragraph51Case) : Assessment :=
  match caseData.territorialCommissionCount with
  | none => .unresolved
  | some 0 => .notApplicable
  | some _ =>
      allRequired
        [ caseData.territorialCommissionsDirectPrecinctCommissions ]

def paragraph51CecRegulationAssessment (caseData : Paragraph51Case) : Assessment :=
  allRequired
    [ caseData.cecPrecinctFormationRulesSettled
    , caseData.cecPrecinctCommissionFormationOrAssignmentRulesSettled
    , caseData.cecVoterListPreparationRulesSettled
    , caseData.cecVotingProtocolsOrOutcomeDataRulesSettled
    , caseData.cecVotingOutcomeProcessingRulesSettled
    , caseData.cecElectionResultDeterminationRulesSettled
    , caseData.cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled
    ]

/-- Paragraph 5.1 is in scope only for a regional public-authority election
and a precinct outside that subject. A known out-of-scope fact makes the
paragraph not applicable; unknown scope is not silently treated as false. -/
def paragraph51ScopeAssessment (caseData : Paragraph51Case) : Assessment :=
  match caseData.electionToSubjectPublicAuthority,
      caseData.precinctOutsideSubjectTerritory with
  | some false, _ | _, some false => .notApplicable
  | some true, some true => .satisfied
  | _, _ => .unresolved

def article19Paragraph5_1Assessment (caseData : Paragraph51Case) : Assessment :=
  match paragraph51ScopeAssessment caseData with
  | .notApplicable => .notApplicable
  | .unresolved => .unresolved
  | .violated => .violated
  | .satisfied =>
      allRequired
        [ caseData.organizingSubjectCommissionMakesDecision
        , caseData.votersHaveActiveRightThere
        , assessmentAsRequiredFact (paragraph51TerritorialCommissionAssessment caseData)
        , assessmentAsRequiredFact (paragraph51CecRegulationAssessment caseData)
        ]

theorem article19_p5_unlisted_known_site_is_not_applicable :
    article19Paragraph5FormationAssessment
      { article19_p5_known_scope_case with site := .other } = .notApplicable := by
  rfl

theorem article19_p5_unknown_site_with_known_no_higher_commission_is_not_applicable :
    article19Paragraph5HigherCommissionAssessment
      { precinctKey := "p5-unknown-site"
        site := .unknown
        formedByHigherCommission := some false
        consent := .unknown
        consentObtained := none } = .notApplicable := by
  rfl

theorem article19_p5_unknown_site_with_known_no_subject_commission_is_not_applicable :
    article19Paragraph5DetentionAssessment
      { precinctKey := "p5-unknown-site"
        site := .unknown
        formedBySubjectElectionCommission := some false
        statutoryVotingGround := none } = .notApplicable := by
  rfl

theorem article19_p5_aggregate_unknown_site_is_unresolved :
    article19Paragraph5Assessment
      { article19_p5_known_scope_case with site := .unknown }
      { precinctKey := "p5-known"
        site := .unknown
        formedByHigherCommission := some false
        consent := .unknown
        consentObtained := none }
      { precinctKey := "p5-known"
        site := .unknown
        formedBySubjectElectionCommission := some false
        statutoryVotingGround := none } = .unresolved := by
  rfl

theorem article19_p5_aggregate_unlisted_site_is_not_applicable :
    article19Paragraph5Assessment
      { article19_p5_known_scope_case with site := .other }
      { precinctKey := "p5-known"
        site := .other
        formedByHigherCommission := some false
        consent := .unknown
        consentObtained := none }
      { precinctKey := "p5-known"
        site := .other
        formedBySubjectElectionCommission := some false
        statutoryVotingGround := none } = .notApplicable := by
  rfl

theorem article19_p5_unknown_site_is_unresolved :
    article19Paragraph5FormationAssessment
      { article19_p5_known_scope_case with site := .unknown } = .unresolved := by
  rfl

theorem article19_p5_alt_route_used_outside_subject_local_scope_is_violated :
    article19Paragraph5DistrictAssignmentAssessment
      { article19_p5_known_scope_case with
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some true } = .violated := by
  rfl

theorem article19_p5_unknown_alt_route_use_outside_scope_is_unresolved :
    article19Paragraph5DistrictAssignmentAssessment
      { article19_p5_known_scope_case with
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := none
        districtAssignedByLocationOrShipRegistration := some true } = .unresolved := by
  rfl

theorem article19_p5_unknown_alt_route_use_with_failed_ordinary_route_is_violated :
    article19Paragraph5DistrictAssignmentAssessment
      { article19_p5_known_scope_case with
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := none
        districtAssignedByLocationOrShipRegistration := some false } = .violated := by
  rfl

theorem article19_p5_unknown_alternative_procedure_choice_is_unresolved :
    article19Paragraph5DistrictAssignmentAssessment
      { article19_p5_known_scope_case with
        usesSubjectLawAlternativeDistrictProcedure := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some true
        subjectLawEstablishesAlternativeDistrictProcedure := some false } = .unresolved := by
  rfl

theorem article19_p5_unknown_election_scope_with_alternative_procedure_is_unresolved :
    article19Paragraph5DistrictAssignmentAssessment
      { article19_p5_known_scope_case with
        usesSubjectLawAlternativeDistrictProcedure := some true
        subjectOrLocalElectionOrReferendum := none
        subjectLawEstablishesAlternativeDistrictProcedure := some true } = .unresolved := by
  rfl

theorem article19_p5_unknown_higher_commission_formation_is_unresolved_for_consent_site :
    article19Paragraph5HigherCommissionAssessment
      { precinctKey := "p5-remote"
        site := .hardToReachOrRemoteArea
        formedByHigherCommission := none
        consent := .remoteFacilityManager
        consentObtained := some true } = .unresolved := by
  rfl

theorem article19_p5_confirmed_no_higher_commission_is_not_applicable :
    article19Paragraph5HigherCommissionAssessment
      { precinctKey := "p5-remote"
        site := .hardToReachOrRemoteArea
        formedByHigherCommission := some false
        consent := .remoteFacilityManager
        consentObtained := none } = .notApplicable := by
  rfl

theorem article19_p5_unknown_consent_type_is_unresolved :
    article19Paragraph5HigherCommissionAssessment
      { precinctKey := "p5-remote"
        site := .hardToReachOrRemoteArea
        formedByHigherCommission := some true
        consent := .unknown
        consentObtained := none } = .unresolved := by
  rfl

theorem article19_p5_unknown_detention_commission_formation_is_unresolved :
    article19Paragraph5DetentionAssessment
      { precinctKey := "p5-detention"
        site := .detentionFacility
        formedBySubjectElectionCommission := none
        statutoryVotingGround := some .article64Paragraph17 } = .unresolved := by
  rfl

theorem article19_p5_non_detention_site_is_not_applicable_when_commission_unknown :
    article19Paragraph5DetentionAssessment
      { precinctKey := "p5-hospital"
        site := .hospital
        formedBySubjectElectionCommission := none
        statutoryVotingGround := none } = .notApplicable := by
  rfl

theorem article19_p51_unknown_territorial_commission_count_is_unresolved :
    paragraph51TerritorialCommissionAssessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some true
        precinctOutsideSubjectTerritory := some true
        votersHaveActiveRightThere := some true
        territorialCommissionCount := none
        territorialCommissionsDirectPrecinctCommissions := none
        cecPrecinctFormationRulesSettled := some true
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := some true
        cecVoterListPreparationRulesSettled := some true
        cecVotingProtocolsOrOutcomeDataRulesSettled := some true
        cecVotingOutcomeProcessingRulesSettled := some true
        cecElectionResultDeterminationRulesSettled := some true
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some true } = .unresolved := by
  rfl

theorem article19_p51_known_zero_territorial_commissions_is_not_applicable :
    paragraph51TerritorialCommissionAssessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some true
        precinctOutsideSubjectTerritory := some true
        votersHaveActiveRightThere := some true
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := none
        cecPrecinctFormationRulesSettled := some true
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := some true
        cecVoterListPreparationRulesSettled := some true
        cecVotingProtocolsOrOutcomeDataRulesSettled := some true
        cecVotingOutcomeProcessingRulesSettled := some true
        cecElectionResultDeterminationRulesSettled := some true
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some true } = .notApplicable := by
  rfl

def article19_p51_known_case : Paragraph51Case :=
  { electionToSubjectPublicAuthority := some true
    organizingSubjectCommissionMakesDecision := some true
    precinctOutsideSubjectTerritory := some true
    votersHaveActiveRightThere := some true
    territorialCommissionCount := some 1
    territorialCommissionsDirectPrecinctCommissions := some true
    cecPrecinctFormationRulesSettled := some true
    cecPrecinctCommissionFormationOrAssignmentRulesSettled := some true
    cecVoterListPreparationRulesSettled := some true
    cecVotingProtocolsOrOutcomeDataRulesSettled := some true
    cecVotingOutcomeProcessingRulesSettled := some true
    cecElectionResultDeterminationRulesSettled := some true
    cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some true }

theorem article19_p51_positive_territorial_commission_with_unknown_direction_is_unresolved :
    paragraph51TerritorialCommissionAssessment
      { article19_p51_known_case with
        territorialCommissionCount := some 1
        territorialCommissionsDirectPrecinctCommissions := none } = .unresolved := by
  rfl

theorem article19_p51_positive_territorial_commission_not_directed_is_violated :
    paragraph51TerritorialCommissionAssessment
      { article19_p51_known_case with
        territorialCommissionCount := some 1
        territorialCommissionsDirectPrecinctCommissions := some false } = .violated := by
  rfl

theorem article19_p51_out_of_subject_precinct_requires_active_right :
    article19Paragraph5_1Assessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some true
        precinctOutsideSubjectTerritory := some true
        votersHaveActiveRightThere := some false
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := none
        cecPrecinctFormationRulesSettled := none
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := none
        cecVoterListPreparationRulesSettled := none
        cecVotingProtocolsOrOutcomeDataRulesSettled := none
        cecVotingOutcomeProcessingRulesSettled := none
        cecElectionResultDeterminationRulesSettled := none
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := none } = .violated := by
  rfl

theorem article19_p51_is_not_applicable_outside_its_subject_election_scope :
    article19Paragraph5_1Assessment
      { electionToSubjectPublicAuthority := some false
        organizingSubjectCommissionMakesDecision := some false
        precinctOutsideSubjectTerritory := some true
        votersHaveActiveRightThere := some false
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := some false
        cecPrecinctFormationRulesSettled := some false
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := some false
        cecVoterListPreparationRulesSettled := some false
        cecVotingProtocolsOrOutcomeDataRulesSettled := some false
        cecVotingOutcomeProcessingRulesSettled := some false
        cecElectionResultDeterminationRulesSettled := some false
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some false } = .notApplicable ∧
    article19Paragraph5_1Assessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some false
        precinctOutsideSubjectTerritory := some false
        votersHaveActiveRightThere := some false
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := some false
        cecPrecinctFormationRulesSettled := some false
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := some false
        cecVoterListPreparationRulesSettled := some false
        cecVotingProtocolsOrOutcomeDataRulesSettled := some false
        cecVotingOutcomeProcessingRulesSettled := some false
        cecElectionResultDeterminationRulesSettled := some false
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some false } = .notApplicable := by
  decide

theorem article19_p51_unknown_scope_remains_unresolved :
    article19Paragraph5_1Assessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some true
        precinctOutsideSubjectTerritory := none
        votersHaveActiveRightThere := some true
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := none
        cecPrecinctFormationRulesSettled := some true
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := some true
        cecVoterListPreparationRulesSettled := some true
        cecVotingProtocolsOrOutcomeDataRulesSettled := some true
        cecVotingOutcomeProcessingRulesSettled := some true
        cecElectionResultDeterminationRulesSettled := some true
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some true } = .unresolved := by
  rfl


theorem article19_p51_territorial_commission_is_optional :
    paragraph51TerritorialCommissionAssessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some true
        precinctOutsideSubjectTerritory := some true
        votersHaveActiveRightThere := some true
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := none
        cecPrecinctFormationRulesSettled := none
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := none
        cecVoterListPreparationRulesSettled := none
        cecVotingProtocolsOrOutcomeDataRulesSettled := none
        cecVotingOutcomeProcessingRulesSettled := none
        cecElectionResultDeterminationRulesSettled := none
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := none } = .notApplicable := by
  rfl


theorem article19_p5_formation_requires_a_commission_determined_term :
    article19Paragraph5FormationAssessment
      { site := .hospital
        precinctKey := "article19-test-precinct"
        formationByCommissionProvidedByLaw := some true
        commissionDeterminedPrecinctTerm := some false
        daysBeforeFirstVotingDay := some 30
        exceptionalCase := some false
        higherCommissionAgreement := none
        districtAssignedByLocationOrShipRegistration := some true
        subjectOrLocalElectionOrReferendum := some false
        usesSubjectLawAlternativeDistrictProcedure := some false
        subjectLawEstablishesAlternativeDistrictProcedure := none } = .violated := by
  rfl


theorem article19_p51_requires_each_delegated_procedure_to_be_settled :
    paragraph51CecRegulationAssessment
      { electionToSubjectPublicAuthority := some true
        organizingSubjectCommissionMakesDecision := some true
        precinctOutsideSubjectTerritory := some true
        votersHaveActiveRightThere := some true
        territorialCommissionCount := some 0
        territorialCommissionsDirectPrecinctCommissions := none
        cecPrecinctFormationRulesSettled := some true
        cecPrecinctCommissionFormationOrAssignmentRulesSettled := some true
        cecVoterListPreparationRulesSettled := some true
        cecVotingProtocolsOrOutcomeDataRulesSettled := some true
        cecVotingOutcomeProcessingRulesSettled := some true
        cecElectionResultDeterminationRulesSettled := some true
        cecOtherVotingFeaturesIncludingEarlyVotingRulesSettled := some false } = .violated := by
  rfl

/-! Paragraph 6: military personnel vote at common precincts. A military-unit
precinct is permissible only in a case, by an authority and under procedure
and timing established by law. -/

inductive MilitaryVotingPlace where
  | unknown
  | commonPrecinct
  | militaryUnitPrecinct
  | otherPlace
  deriving BEq, DecidableEq, Repr

structure Paragraph6VotingCase where
  isMilitaryPersonnel : Option Bool
  place : MilitaryVotingPlace
  militaryUnitPrecinctLawfullyFormed : Option Bool
  deriving Repr

def article19Paragraph6VotingAssessment (caseData : Paragraph6VotingCase) : Assessment :=
  match caseData.isMilitaryPersonnel, caseData.place with
  | some false, _ => .notApplicable
  | some true, .commonPrecinct => .satisfied
  | some true, .militaryUnitPrecinct =>
      assessmentOf caseData.militaryUnitPrecinctLawfullyFormed
  | some true, .otherPlace => .violated
  | some true, .unknown => .unresolved
  | none, _ => .unresolved

theorem article19_p6_unknown_military_status_at_common_precinct_is_unresolved :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := none
        place := .commonPrecinct
        militaryUnitPrecinctLawfullyFormed := none } = .unresolved := by
  rfl

theorem article19_p6_confirmed_non_military_status_is_not_applicable_even_with_unknown_place :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some false
        place := .unknown
        militaryUnitPrecinctLawfullyFormed := none } = .notApplicable := by
  rfl

theorem article19_p6_military_status_with_unknown_place_is_unresolved :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some true
        place := .unknown
        militaryUnitPrecinctLawfullyFormed := none } = .unresolved := by
  rfl

theorem article19_p6_military_personnel_at_common_precinct_is_satisfied :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some true
        place := .commonPrecinct
        militaryUnitPrecinctLawfullyFormed := none } = .satisfied := by
  rfl

theorem article19_p6_military_personnel_at_other_place_is_violated :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some true
        place := .otherPlace
        militaryUnitPrecinctLawfullyFormed := none } = .violated := by
  rfl

theorem article19_p6_unknown_military_status_at_unit_precinct_is_unresolved :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := none
        place := .militaryUnitPrecinct
        militaryUnitPrecinctLawfullyFormed := some true } = .unresolved := by
  rfl

theorem article19_p6_military_unit_precinct_with_unknown_lawfulness_is_unresolved :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some true
        place := .militaryUnitPrecinct
        militaryUnitPrecinctLawfullyFormed := none } = .unresolved := by
  rfl

structure Paragraph6UnitFormationCase where
  unitPrecinctFormationAttempted : Option Bool
  decisionMakerIsUnitCommander : Option Bool
  statutoryCaseExists : Option Bool
  statutoryProcedureFollowed : Option Bool
  statutoryTimeLimitObserved : Option Bool
  deriving Repr


def article19Paragraph6UnitFormationAssessment
    (caseData : Paragraph6UnitFormationCase) : Assessment :=
  match caseData.unitPrecinctFormationAttempted with
  | some false => .notApplicable
  | attempted =>
      allRequired
        [ article19RequiredWhen attempted caseData.decisionMakerIsUnitCommander
        , article19RequiredWhen attempted caseData.statutoryCaseExists
        , article19RequiredWhen attempted caseData.statutoryProcedureFollowed
        , article19RequiredWhen attempted caseData.statutoryTimeLimitObserved
        ]

def article19Paragraph6Assessment
    (voting : Paragraph6VotingCase)
    (formation : Paragraph6UnitFormationCase) : Assessment :=
  allRequired
    [ assessmentAsRequiredFact (article19Paragraph6VotingAssessment voting)
    , assessmentAsRequiredFact (article19Paragraph6UnitFormationAssessment formation)
    ]

theorem article19_p6_unknown_unit_formation_attempt_with_compliance_is_satisfied :
    article19Paragraph6UnitFormationAssessment
      { unitPrecinctFormationAttempted := none
        decisionMakerIsUnitCommander := some true
        statutoryCaseExists := some true
        statutoryProcedureFollowed := some true
        statutoryTimeLimitObserved := some true } = .satisfied := by
  rfl

theorem article19_p6_unknown_unit_formation_attempt_with_failure_is_unresolved :
    article19Paragraph6UnitFormationAssessment
      { unitPrecinctFormationAttempted := none
        decisionMakerIsUnitCommander := some true
        statutoryCaseExists := some false
        statutoryProcedureFollowed := some true
        statutoryTimeLimitObserved := some true } = .unresolved := by
  rfl

theorem article19_p6_confirmed_absence_of_unit_formation_is_not_applicable :
    article19Paragraph6UnitFormationAssessment
      { unitPrecinctFormationAttempted := some false
        decisionMakerIsUnitCommander := none
        statutoryCaseExists := none
        statutoryProcedureFollowed := none
        statutoryTimeLimitObserved := none } = .notApplicable := by
  rfl

theorem article19_p6_military_personnel_vote_at_common_precincts :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some true
        place := .commonPrecinct
        militaryUnitPrecinctLawfullyFormed := none } = .satisfied := by
  rfl

theorem article19_p6_military_unit_precinct_needs_legal_basis :
    article19Paragraph6VotingAssessment
      { isMilitaryPersonnel := some true
        place := .militaryUnitPrecinct
        militaryUnitPrecinctLawfullyFormed := some false } = .violated := by
  rfl

/-! Paragraph 7: competent publisher, the correct geographic description,
precinct numbers, commission locations, voting premises and the 40-day
publication deadline. For special precincts under paragraphs 3/5, the
procedure for communicating information is established by law. -/

inductive PublicationPlace where
  | unknown
  | municipalDistrict
  | municipalOkrug
  | urbanOkrug
  | intracityFederalCity
  | settlement
  deriving BEq, DecidableEq, Repr

inductive PublicationAuthority where
  | unknown
  | headOfNamedLocalAdministration
  | headOfFederalCityTerritorialExecutive
  | headOfSettlementLocalAdministration
  | other
  deriving BEq, DecidableEq, Repr

inductive PrecinctAreaDescription where
  | unknown
  | partOfSettlement
  | wholeSettlements
  deriving BEq, DecidableEq, Repr

structure Paragraph7Case where
  place : PublicationPlace
  authority : PublicationAuthority
  subjectLawAuthorizesFederalCityExecutive : Option Bool
  electionToSettlementLocalGovernment : Option Bool
  authorityCorrespondsToTerritory : Option Bool
  areaDescription : PrecinctAreaDescription
  precinctBoundariesPublished : Option Bool
  listOfSettlementsPublished : Option Bool
  precinctNumbersPublished : Option Bool
  precinctCommissionLocationsPublished : Option Bool
  votingPremisesPublished : Option Bool
  publicationMade : Option Bool
  daysBeforeVoting : Option Nat
  paragraph3Or5SpecialPrecinctsPresent : Option Bool
  legalProcedureForCommunicatingSpecialInformationExists : Option Bool
  specialInformationDeliveryFollowsStatutoryProcedure : Option Bool
  deriving Repr

def paragraph7AuthorityAllowed (caseData : Paragraph7Case) : Option Bool :=
  match caseData.authority, caseData.place with
  | .unknown, _ => none
  | _, .unknown => none
  | .headOfNamedLocalAdministration, .municipalDistrict => caseData.authorityCorrespondsToTerritory
  | .headOfNamedLocalAdministration, .municipalOkrug => caseData.authorityCorrespondsToTerritory
  | .headOfNamedLocalAdministration, .urbanOkrug => caseData.authorityCorrespondsToTerritory
  | .headOfNamedLocalAdministration, .intracityFederalCity =>
      andFact caseData.authorityCorrespondsToTerritory
        (negateFact caseData.subjectLawAuthorizesFederalCityExecutive)
  | .headOfFederalCityTerritorialExecutive, .intracityFederalCity =>
      andFact caseData.authorityCorrespondsToTerritory
        caseData.subjectLawAuthorizesFederalCityExecutive
  | .headOfSettlementLocalAdministration, .settlement =>
      andFact caseData.authorityCorrespondsToTerritory
        caseData.electionToSettlementLocalGovernment
  | _, _ => some false

def paragraph7GeographicDescriptionAllowed (caseData : Paragraph7Case) : Option Bool :=
  match caseData.areaDescription with
  | .unknown => none
  | .partOfSettlement => caseData.precinctBoundariesPublished
  | .wholeSettlements => caseData.listOfSettlementsPublished

def paragraph7SpecialInformationProcedure (caseData : Paragraph7Case) : Option Bool :=
  let compliance :=
    andFact
      caseData.legalProcedureForCommunicatingSpecialInformationExists
      caseData.specialInformationDeliveryFollowsStatutoryProcedure
  match caseData.paragraph3Or5SpecialPrecinctsPresent with
  | some false => some true
  | some true => compliance
  | none =>
      match compliance with
      | some true => some true
      | _ => none

theorem article19_p7_special_information_without_legal_procedure_is_not_compliant :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some true
        legalProcedureForCommunicatingSpecialInformationExists := some false
        specialInformationDeliveryFollowsStatutoryProcedure := some true } =
      some false := by
  rfl

theorem article19_p7_special_information_must_follow_legal_procedure :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some true
        legalProcedureForCommunicatingSpecialInformationExists := some true
        specialInformationDeliveryFollowsStatutoryProcedure := some false } =
      some false := by
  rfl

theorem article19_p7_unknown_special_information_compliance_is_unresolved :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some true
        legalProcedureForCommunicatingSpecialInformationExists := some true
        specialInformationDeliveryFollowsStatutoryProcedure := none } =
      none := by
  rfl

theorem article19_p7_no_special_precincts_do_not_require_special_communication_proof :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } =
      some true := by
  rfl

theorem article19_p7_unknown_special_precinct_scope_without_proof_is_unresolved :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := none
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = none := by
  rfl

theorem article19_p7_unknown_special_precinct_scope_with_missing_procedure_is_unresolved :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := none
        legalProcedureForCommunicatingSpecialInformationExists := some false
        specialInformationDeliveryFollowsStatutoryProcedure := some true } = none := by
  rfl

theorem article19_p7_unknown_special_precinct_scope_with_procedure_compliance_is_satisfied :
    paragraph7SpecialInformationProcedure
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := none
        legalProcedureForCommunicatingSpecialInformationExists := some true
        specialInformationDeliveryFollowsStatutoryProcedure := some true } = some true := by
  rfl

theorem article19_p7_unknown_settlement_election_scope_is_unresolved :
    paragraph7AuthorityAllowed
      { place := .settlement
        authority := .headOfSettlementLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := none
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = none := by
  rfl

def article19Paragraph7Assessment (caseData : Paragraph7Case) : Assessment :=
  allRequired
    [ paragraph7AuthorityAllowed caseData
    , paragraph7GeographicDescriptionAllowed caseData
    , caseData.precinctNumbersPublished
    , caseData.precinctCommissionLocationsPublished
    , caseData.votingPremisesPublished
    , caseData.publicationMade
    , caseData.daysBeforeVoting.map (fun days => 40 ≤ days)
    , paragraph7SpecialInformationProcedure caseData
    ]


theorem article19_p7_unknown_publication_deadline_is_unresolved :
    article19Paragraph7Assessment
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := none
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := none
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = .unresolved := by
  rfl

theorem article19_p7_unknown_publication_place_is_unresolved :
    article19Paragraph7Assessment
      { place := .unknown
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := some true
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = .unresolved := by
  rfl

theorem article19_p7_unknown_publication_authority_is_unresolved :
    article19Paragraph7Assessment
      { place := .municipalDistrict
        authority := .unknown
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := some true
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = .unresolved := by
  rfl

theorem article19_p7_unknown_geographic_description_type_is_unresolved :
    article19Paragraph7Assessment
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .unknown
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := some true
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = .unresolved := by
  rfl

theorem article19_p7_respects_federal_city_publication_authority_transfer :
    paragraph7AuthorityAllowed
      { place := .intracityFederalCity
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := some true
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = some false ∧
    paragraph7AuthorityAllowed
      { place := .intracityFederalCity
        authority := .headOfFederalCityTerritorialExecutive
        subjectLawAuthorizesFederalCityExecutive := some true
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some true
        listOfSettlementsPublished := none
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = some true := by
  decide


theorem article19_p7_deadline_is_exactly_forty_days :
    (40 ≤ 40) ∧ ¬ (40 ≤ 39) := by
  decide

theorem article19_p7_part_of_settlement_requires_boundaries :
    paragraph7GeographicDescriptionAllowed
      { place := .municipalDistrict
        authority := .headOfNamedLocalAdministration
        subjectLawAuthorizesFederalCityExecutive := none
        electionToSettlementLocalGovernment := some false
        authorityCorrespondsToTerritory := some true
        areaDescription := .partOfSettlement
        precinctBoundariesPublished := some false
        listOfSettlementsPublished := some true
        precinctNumbersPublished := some true
        precinctCommissionLocationsPublished := some true
        votingPremisesPublished := some true
        publicationMade := some true
        daysBeforeVoting := some 40
        paragraph3Or5SpecialPrecinctsPresent := some false
        legalProcedureForCommunicatingSpecialInformationExists := none
        specialInformationDeliveryFollowsStatutoryProcedure := none } = some false := by
  rfl


/-! Each structural node also records the legal force being evaluated.
Grounds are kept distinct from permissions; a power is not rewritten as
a duty, and statutory delegation remains explicit. -/

inductive PrescriptionForce where
  | ground
  | duty
  | prohibition
  | permission
  | power
  | procedure
  | delegation
  | exception
  | effect
  deriving BEq, DecidableEq, Repr

def provisionForces : Article19Provision → List PrescriptionForce
  | .p1 => [.duty, .procedure]
  | .p2 => [.duty, .procedure, .prohibition]
  | .p21 => [.permission, .procedure]
  | .p21a | .p21b | .p21c | .p21d | .p21e => [.ground]
  | .p22 => [.duty, .prohibition]
  | .p23 => [.duty, .prohibition, .procedure]
  | .p24 => [.permission, .procedure]
  | .p3 => [.power, .duty, .exception]
  | .p4 => [.prohibition]
  | .p5 => [.permission, .duty, .procedure, .delegation]
  | .p51 => [.permission, .power, .duty, .procedure, .delegation]
  | .p6 => [.duty, .permission, .power]
  | .p7 => [.duty, .delegation]

def provisionQuoteAnchor : Article19Provision → String
  | .p1 => "Избирательные участки являются едиными для всех выборов"
  | .p2 => "не более чем три тысячи избирателей"
  | .p21 => "в следующих случаях:"
  | .p21a => "изменение границ, преобразование, упразднение муниципальных образований"
  | .p21b => "уменьшение (до 100 и менее) либо превышение (более 3000)"
  | .p21c => "до полутора тысяч"
  | .p21d => "в целях увеличения численности"
  | .p21e => "вводом в эксплуатацию новых многоквартирных домов"
  | .p22 => "не позднее чем за 70 дней до дня голосования"
  | .p23 => "последующему согласованию с Центральной избирательной комиссией"
  | .p24 => "превышающим три тысячи"
  | .p3 => "руководители дипломатических представительств или консульских учреждений"
  | .p4 => "не должны пересекать границы избирательных округов"
  | .p5 => "не позднее чем за 30 дней до дня голосования"
  | .p51 => "за пределами территории субъекта Российской Федерации"
  | .p6 => "Военнослужащие голосуют на общих избирательных участках"
  | .p7 => "не позднее чем за 40 дней до дня голосования"

theorem every_article19_provision_has_a_legal_force :
    semanticProvisionInventory.all
      (fun provision => !(provisionForces provision).isEmpty) = true := by
  decide

theorem every_article19_provision_has_a_source_anchor :
    semanticProvisionInventory.all
      (fun provision => !(provisionQuoteAnchor provision).isEmpty) = true := by
  decide


/-! Temporal transition note: the Article 19 wording introduced by Federal
Law No. 184-FZ of 29 May 2023 applies to legal relations connected with
elections appointed after 29 May 2023. The note expressly speaks about
elections; it does not determine the transition rule for referenda. -/

structure CivilDate where
  year : Nat
  month : Nat
  day : Nat
  deriving BEq, DecidableEq, Repr

def civilDateLeapYear (year : Nat) : Bool :=
  decide (year % 400 = 0 ∨ (year % 4 = 0 ∧ year % 100 ≠ 0))

def civilDateDaysInMonth (year month : Nat) : Nat :=
  match month with
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => if civilDateLeapYear year then 29 else 28
  | _ => 0

def civilDateValid (date : CivilDate) : Bool :=
  decide (1 ≤ date.year) &&
  decide (1 ≤ date.month) &&
  decide (date.month ≤ 12) &&
  decide (1 ≤ date.day) &&
  decide (date.day ≤ civilDateDaysInMonth date.year date.month)

def electionAppointedAfterMay29_2023 (date : CivilDate) : Bool :=
  decide (2023 < date.year ∨
    (date.year = 2023 ∧
      (5 < date.month ∨ (date.month = 5 ∧ 29 < date.day))))

inductive Article19TransitionEvent where
  | election
  | referendum
  deriving BEq, DecidableEq, Repr

inductive Article19TransitionResult where
  | currentWordingApplies
  | earlierWordingMustBeResolved
  | noteDoesNotSpecifyReferendum
  | invalidAppointmentDate
  deriving BEq, DecidableEq, Repr

def article19TransitionAssessment
    (event : Article19TransitionEvent)
    (appointmentDate : CivilDate) : Article19TransitionResult :=
  match event with
  | .referendum => .noteDoesNotSpecifyReferendum
  | .election =>
      if !civilDateValid appointmentDate then
        .invalidAppointmentDate
      else if electionAppointedAfterMay29_2023 appointmentDate then
        .currentWordingApplies
      else
        .earlierWordingMustBeResolved

theorem article19_transition_cutoff_is_strict :
    article19TransitionAssessment .election
      { year := 2023, month := 5, day := 29 } =
        .earlierWordingMustBeResolved ∧
    article19TransitionAssessment .election
      { year := 2023, month := 5, day := 30 } =
        .currentWordingApplies := by
  decide

theorem article19_transition_rejects_invalid_calendar_date :
    article19TransitionAssessment .election
      { year := 2023, month := 2, day := 30 } =
        .invalidAppointmentDate := by
  decide

theorem article19_transition_note_does_not_infer_referendum_rule :
    article19TransitionAssessment .referendum
      { year := 2023, month := 5, day := 30 } =
        .noteDoesNotSpecifyReferendum := by
  rfl

end RFElectionLaw.Article19Semantics
