import RFElectionLaw.Article31
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 31 of Federal Law No. 67-FZ.

Current-text reference: КонсультантПлюс (ConsultantPlus), edition dated 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/5593c54339fb5f61f181a8d40a202fa2593207fe/

Cross-check: GARANT, Article 31:
https://base.garant.ru/184566/802464714d4d10a819efb803557e9689/

The repository base export remains a user-supplied HTTP copy without TLS
authentication. This module does not authenticate that export or advance
data/coverage.json. Time intervals are supplied as normalized inputs; the
module does not calculate calendar-month arithmetic.
-/

namespace RFElectionLaw.Article31Semantics

open RFElectionLaw.Article19Semantics

def article31SemanticProvisionIds : List String :=
  [ "article-31/paragraph-1"
  , "article-31/paragraph-1.a"
  , "article-31/paragraph-1.b"
  , "article-31/paragraph-1.v"
  , "article-31/paragraph-2"
  , "article-31/paragraph-3"
  , "article-31/paragraph-4"
  , "article-31/paragraph-5"
  , "article-31/paragraph-6"
  , "article-31/paragraph-7"
  , "article-31/paragraph-8"
  , "article-31/paragraph-9"
  , "article-31/paragraph-10"
  , "article-31/paragraph-11"
  , "article-31/paragraph-12"
  ]

theorem article31_semantic_inventory_matches_structural_coverage :
    article31SemanticProvisionIds = RFElectionLaw.article31Coverage.expectedProvisionIds := by
  decide

theorem article31_structural_coverage_is_valid :
    RFElectionLaw.article31Coverage.valid = true := by
  decide

def article31ProvisionIsRepealed (id : String) : Bool :=
  match RFElectionLaw.article31Coverage.provisions.find? (fun p => p.id == id) with
  | some provision =>
      match provision.status with
      | .repealed => true
      | _ => false
  | none => false

def article31ProvisionHasNoRules (id : String) : Bool :=
  match RFElectionLaw.article31Coverage.provisions.find? (fun p => p.id == id) with
  | some provision => provision.rules.isEmpty
  | none => false

theorem article31_repealed_paragraph_9_has_no_current_rules :
    article31ProvisionIsRepealed "article-31/paragraph-9" = true ∧
    article31ProvisionHasNoRules "article-31/paragraph-9" = true := by
  decide

/-! Paragraph 1: the court may dissolve a commission only when at least one
of the three statutory grounds is established. The first ground is cumulative:
a violation must have caused the competent higher election commission to
invalidate the voting results or election/referendum results. -/

structure Article31DissolutionGrounds where
  electoralRightsViolationLedToInvalidation : Option Bool
  courtOrHigherCommissionDecisionNotExecuted : Option Bool
  article75Paragraph7DecisionNotExecuted : Option Bool
  failureToAppointElectionLedToTemporaryCommissionAppointment : Option Bool
  deriving Repr

def article31GroundA (facts : Article31DissolutionGrounds) : Option Bool :=
  facts.electoralRightsViolationLedToInvalidation

def article31GroundB (facts : Article31DissolutionGrounds) : Option Bool :=
  orFact facts.courtOrHigherCommissionDecisionNotExecuted
    facts.article75Paragraph7DecisionNotExecuted

def article31GroundV (facts : Article31DissolutionGrounds) : Option Bool :=
  facts.failureToAppointElectionLedToTemporaryCommissionAppointment

def article31DissolutionGroundsAssessment (facts : Article31DissolutionGrounds) :
    Assessment :=
  anyGround
    [ article31GroundA facts
    , article31GroundB facts
    , article31GroundV facts
    ]

theorem article31_no_dissolution_without_a_statutory_ground :
    article31DissolutionGroundsAssessment
      { electoralRightsViolationLedToInvalidation := some false
        courtOrHigherCommissionDecisionNotExecuted := some false
        article75Paragraph7DecisionNotExecuted := some false
        failureToAppointElectionLedToTemporaryCommissionAppointment := some false } =
      .violated := by
  rfl

theorem article31_unknown_ground_does_not_create_authority_to_dissolve :
    article31DissolutionGroundsAssessment
      { electoralRightsViolationLedToInvalidation := none
        courtOrHigherCommissionDecisionNotExecuted := some false
        article75Paragraph7DecisionNotExecuted := some false
        failureToAppointElectionLedToTemporaryCommissionAppointment := some false } =
      .unresolved := by
  rfl

theorem article31_ground_a_requires_causal_invalidation :
    article31DissolutionGroundsAssessment
      { electoralRightsViolationLedToInvalidation := some false
        courtOrHigherCommissionDecisionNotExecuted := some false
        article75Paragraph7DecisionNotExecuted := some false
        failureToAppointElectionLedToTemporaryCommissionAppointment := some false } =
      .violated := by
  rfl

/-! Paragraphs 2–4: applicants differ by the commission being challenged.
The one-third threshold uses 3 * groupSize >= totalSize, not integer
division rounded down. A zero-sized underlying body cannot supply a valid
one-third group. -/

def article31AtLeastOneThird (groupSize totalSize : Nat) : Bool :=
  totalSize > 0 && 3 * groupSize >= totalSize

inductive Article31TargetCommission where
  | centralElectionCommission
  | subjectElectionCommission
  | subjectLegislatureConstituencyCommission
  | municipalTerritorialCommission
  | constituencyCommission
  | precinctCommission
  deriving BEq, DecidableEq, Repr

inductive Article31Applicant where
  | senatorGroup
  | stateDumaDeputyGroup
  | subjectLegislatureDeputyGroup
  | municipalRepresentativeDeputyGroup
  | centralElectionCommission
  | subjectElectionCommission
  | other
  deriving BEq, DecidableEq, Repr

structure Article31ApplicantCase where
  target : Article31TargetCommission
  applicant : Article31Applicant
  groupSize : Nat
  totalSizeOfRelevantBody : Nat
  deriving Repr

def article31ApplicantAssessment (facts : Article31ApplicantCase) : Assessment :=
  let oneThird := some (article31AtLeastOneThird
    facts.groupSize facts.totalSizeOfRelevantBody)
  match facts.target, facts.applicant with
  | .centralElectionCommission, .senatorGroup
  | .centralElectionCommission, .stateDumaDeputyGroup =>
      assessmentOf oneThird
  | .subjectElectionCommission, .senatorGroup
  | .subjectElectionCommission, .stateDumaDeputyGroup
  | .subjectElectionCommission, .subjectLegislatureDeputyGroup =>
      assessmentOf oneThird
  | .subjectElectionCommission, .centralElectionCommission =>
      .satisfied
  | .subjectLegislatureConstituencyCommission, .subjectLegislatureDeputyGroup =>
      assessmentOf oneThird
  | .subjectLegislatureConstituencyCommission, .centralElectionCommission
  | .subjectLegislatureConstituencyCommission, .subjectElectionCommission =>
      .satisfied
  | .municipalTerritorialCommission, .subjectLegislatureDeputyGroup
  | .municipalTerritorialCommission, .municipalRepresentativeDeputyGroup
  | .constituencyCommission, .subjectLegislatureDeputyGroup
  | .constituencyCommission, .municipalRepresentativeDeputyGroup
  | .precinctCommission, .subjectLegislatureDeputyGroup
  | .precinctCommission, .municipalRepresentativeDeputyGroup =>
      assessmentOf oneThird
  | .municipalTerritorialCommission, .centralElectionCommission
  | .municipalTerritorialCommission, .subjectElectionCommission
  | .constituencyCommission, .centralElectionCommission
  | .constituencyCommission, .subjectElectionCommission
  | .precinctCommission, .centralElectionCommission
  | .precinctCommission, .subjectElectionCommission =>
      .satisfied
  | _, _ => .violated

theorem article31_one_third_threshold_rounds_up_mathematically :
    article31AtLeastOneThird 34 100 = true ∧
    article31AtLeastOneThird 33 100 = false ∧
    article31AtLeastOneThird 1 2 = true ∧
    article31AtLeastOneThird 0 0 = false := by
  decide

theorem article31_central_commission_dissolution_applicants_are_limited :
    article31ApplicantAssessment
      { target := .centralElectionCommission
        applicant := .centralElectionCommission
        groupSize := 1
        totalSizeOfRelevantBody := 1 } = .violated := by
  rfl

theorem article31_cec_may_apply_to_dissolve_subject_commission :
    article31ApplicantAssessment
      { target := .subjectElectionCommission
        applicant := .centralElectionCommission
        groupSize := 0
        totalSizeOfRelevantBody := 0 } = .satisfied := by
  rfl

/-! Paragraph 5: filing windows are different for the commission organizing
the election and for other commissions. The after-campaign routes have both
a campaign-end condition and a three-month upper limit measured from the
statutory event (campaign end or appearance of grounds). -/

inductive Article31PetitionRoute where
  | organizingCommissionAfterCampaign
  | otherCommissionBeforeVoting
  | otherCommissionAfterCampaign
  | precinctCommissionBeforeRepeatVoting
  deriving BEq, DecidableEq, Repr

structure Article31PetitionTimingCase where
  route : Article31PetitionRoute
  periodAfterCampaignEnded : Option Bool
  daysBeforeFirstVotingDay : Option Nat
  monthsSinceCampaignEnd : Option Nat
  monthsSinceDissolutionGroundsAppeared : Option Nat
  precinctResultsAlreadyEstablished : Option Bool
  daysBeforeRepeatVoting : Option Nat
  deriving Repr

def article31WithinThreeMonths (months : Option Nat) : Option Bool :=
  months.map (fun value => value ≤ 3)

def article31PetitionWindowAssessment (facts : Article31PetitionTimingCase) : Assessment :=
  match facts.route with
  | .organizingCommissionAfterCampaign =>
      allRequired
        [ facts.periodAfterCampaignEnded
        , article31WithinThreeMonths facts.monthsSinceCampaignEnd
        ]
  | .otherCommissionBeforeVoting =>
      assessmentOf (facts.daysBeforeFirstVotingDay.map (fun days => 30 ≤ days))
  | .otherCommissionAfterCampaign =>
      allRequired
        [ facts.periodAfterCampaignEnded
        , article31WithinThreeMonths facts.monthsSinceDissolutionGroundsAppeared
        ]
  | .precinctCommissionBeforeRepeatVoting =>
      allRequired
        [ facts.precinctResultsAlreadyEstablished
        , assessmentOf (facts.daysBeforeRepeatVoting.map (fun days => 7 ≤ days))
        ]

theorem article31_other_commission_may_apply_thirty_days_before_vote :
    article31PetitionWindowAssessment
      { route := .otherCommissionBeforeVoting
        periodAfterCampaignEnded := none
        daysBeforeFirstVotingDay := some 30
        monthsSinceCampaignEnd := none
        monthsSinceDissolutionGroundsAppeared := none
        precinctResultsAlreadyEstablished := none
        daysBeforeRepeatVoting := none } = .satisfied ∧
    article31PetitionWindowAssessment
      { route := .otherCommissionBeforeVoting
        periodAfterCampaignEnded := none
        daysBeforeFirstVotingDay := some 29
        monthsSinceCampaignEnd := none
        monthsSinceDissolutionGroundsAppeared := none
        precinctResultsAlreadyEstablished := none
        daysBeforeRepeatVoting := none } = .violated := by
  decide

theorem article31_campaign_petition_window_is_three_months :
    article31PetitionWindowAssessment
      { route := .organizingCommissionAfterCampaign
        periodAfterCampaignEnded := some true
        daysBeforeFirstVotingDay := none
        monthsSinceCampaignEnd := some 3
        monthsSinceDissolutionGroundsAppeared := none
        precinctResultsAlreadyEstablished := none
        daysBeforeRepeatVoting := none } = .satisfied ∧
    article31PetitionWindowAssessment
      { route := .organizingCommissionAfterCampaign
        periodAfterCampaignEnded := some true
        daysBeforeFirstVotingDay := none
        monthsSinceCampaignEnd := some 4
        monthsSinceDissolutionGroundsAppeared := none
        precinctResultsAlreadyEstablished := none
        daysBeforeRepeatVoting := none } = .violated := by
  decide

theorem article31_repeat_vote_petition_requires_results_and_seven_days :
    article31PetitionWindowAssessment
      { route := .precinctCommissionBeforeRepeatVoting
        periodAfterCampaignEnded := none
        daysBeforeFirstVotingDay := none
        monthsSinceCampaignEnd := none
        monthsSinceDissolutionGroundsAppeared := none
        precinctResultsAlreadyEstablished := some true
        daysBeforeRepeatVoting := some 7 } = .satisfied ∧
    article31PetitionWindowAssessment
      { route := .precinctCommissionBeforeRepeatVoting
        periodAfterCampaignEnded := none
        daysBeforeFirstVotingDay := none
        monthsSinceCampaignEnd := none
        monthsSinceDissolutionGroundsAppeared := none
        precinctResultsAlreadyEstablished := some false
        daysBeforeRepeatVoting := some 7 } = .violated := by
  decide

/-! Paragraph 6: immediate acceptance, a 14-day ordinary decision period,
a 3-day period during the election/referendum campaign, and collegial
consideration are separate procedural requirements. -/

structure Article31CourtProceedingCase where
  acceptedImmediately : Option Bool
  campaignInProgress : Bool
  daysFromFilingToDecision : Option Nat
  consideredCollegially : Option Bool
  deriving Repr

def article31CourtProceedingAssessment (facts : Article31CourtProceedingCase) :
    Assessment :=
  allRequired
    [ facts.acceptedImmediately
    , assessmentOf (facts.daysFromFilingToDecision.map (fun days =>
        if facts.campaignInProgress then days ≤ 3 else days ≤ 14))
    , facts.consideredCollegially
    ]

theorem article31_court_decision_period_is_three_days_during_campaign :
    article31CourtProceedingAssessment
      { acceptedImmediately := some true
        campaignInProgress := true
        daysFromFilingToDecision := some 3
        consideredCollegially := some true } = .satisfied ∧
    article31CourtProceedingAssessment
      { acceptedImmediately := some true
        campaignInProgress := true
        daysFromFilingToDecision := some 4
        consideredCollegially := some true } = .violated := by
  decide

theorem article31_court_decision_period_is_fourteen_days_outside_campaign :
    article31CourtProceedingAssessment
      { acceptedImmediately := some true
        campaignInProgress := false
        daysFromFilingToDecision := some 14
        consideredCollegially := some true } = .satisfied ∧
    article31CourtProceedingAssessment
      { acceptedImmediately := some true
        campaignInProgress := false
        daysFromFilingToDecision := some 15
        consideredCollegially := some true } = .violated := by
  decide

/-! Paragraphs 7, 8 and 10: the authority and replacement procedure depend
on the dissolved commission and on whether the campaign continues. -/

inductive Article31DissolvedKind where
  | centralCommission
  | subjectCommission
  | otherCommission
  deriving BEq, DecidableEq, Repr

inductive Article31CampaignPhase where
  | duringCampaign
  | outsideCampaign
  deriving BEq, DecidableEq, Repr

inductive Article31ReplacementAuthority where
  | article21Formation
  | cecTemporaryCommission
  | subjectGovernmentFormation
  | higherCommissionTemporaryFormation
  | ordinaryFormationUnderArticles22_25_26_27
  | other
  deriving BEq, DecidableEq, Repr

def article31ExpectedReplacementAuthority (commission : Article31DissolvedKind)
    (phase : Article31CampaignPhase) : Article31ReplacementAuthority :=
  match commission, phase with
  | .centralCommission, _ => .article21Formation
  | .subjectCommission, .duringCampaign => .cecTemporaryCommission
  | .subjectCommission, .outsideCampaign => .subjectGovernmentFormation
  | .otherCommission, .duringCampaign => .higherCommissionTemporaryFormation
  | .otherCommission, .outsideCampaign => .ordinaryFormationUnderArticles22_25_26_27

structure Article31ReplacementRouteCase where
  dissolvedCommission : Article31DissolvedKind
  phase : Article31CampaignPhase
  actualAuthority : Article31ReplacementAuthority
  authoritySatisfiedOtherStatutoryRequirements : Option Bool
  deriving Repr

def article31ReplacementRouteAssessment (facts : Article31ReplacementRouteCase) :
    Assessment :=
  allRequired
    [ some (facts.actualAuthority ==
        article31ExpectedReplacementAuthority facts.dissolvedCommission facts.phase)
    , facts.authoritySatisfiedOtherStatutoryRequirements
    ]

theorem article31_subject_commission_during_campaign_is_replaced_by_cec :
    article31ReplacementRouteAssessment
      { dissolvedCommission := .subjectCommission
        phase := .duringCampaign
        actualAuthority := .cecTemporaryCommission
        authoritySatisfiedOtherStatutoryRequirements := some true } = .satisfied ∧
    article31ReplacementRouteAssessment
      { dissolvedCommission := .subjectCommission
        phase := .duringCampaign
        actualAuthority := .subjectGovernmentFormation
        authoritySatisfiedOtherStatutoryRequirements := some true } = .violated := by
  decide

theorem article31_other_commission_outside_campaign_uses_regular_formation :
    article31ReplacementRouteAssessment
      { dissolvedCommission := .otherCommission
        phase := .outsideCampaign
        actualAuthority := .ordinaryFormationUnderArticles22_25_26_27
        authoritySatisfiedOtherStatutoryRequirements := some true } = .satisfied := by
  rfl

/-! Paragraph 11: a temporary commission is formed within three days after
the judgment takes effect. Outside the campaign, a regular commission is
formed within one month after the statutory anchor. The temporary body's
powers begin at its first meeting; its term is set by the forming body. -/

structure Article31FormationDeadlineCase where
  temporaryCommission : Bool
  daysSinceJudgmentOrCampaignEnd : Option Nat
  monthsSinceJudgmentOrCampaignEnd : Option Nat
  firstMeetingDateBeginsPowers : Option Bool
  termSetByFormingCommission : Option Bool
  firstMeetingConvenedByFormingAuthority : Option Bool
  deriving Repr

def article31FormationDeadlineAssessment (facts : Article31FormationDeadlineCase) :
    Assessment :=
  if facts.temporaryCommission then
    allRequired
      [ assessmentOf (facts.daysSinceJudgmentOrCampaignEnd.map (fun days => days ≤ 3))
      , facts.firstMeetingDateBeginsPowers
      , facts.termSetByFormingCommission
      , facts.firstMeetingConvenedByFormingAuthority
      ]
  else
    allRequired
      [ assessmentOf (facts.monthsSinceJudgmentOrCampaignEnd.map (fun months => months ≤ 1))
      , facts.firstMeetingConvenedByFormingAuthority
      ]

theorem article31_temporary_formation_limit_is_three_days :
    article31FormationDeadlineAssessment
      { temporaryCommission := true
        daysSinceJudgmentOrCampaignEnd := some 3
        monthsSinceJudgmentOrCampaignEnd := none
        firstMeetingDateBeginsPowers := some true
        termSetByFormingCommission := some true
        firstMeetingConvenedByFormingAuthority := some true } = .satisfied ∧
    article31FormationDeadlineAssessment
      { temporaryCommission := true
        daysSinceJudgmentOrCampaignEnd := some 4
        monthsSinceJudgmentOrCampaignEnd := none
        firstMeetingDateBeginsPowers := some true
        termSetByFormingCommission := some true
        firstMeetingConvenedByFormingAuthority := some true } = .violated := by
  decide

theorem article31_regular_formation_limit_is_one_month :
    article31FormationDeadlineAssessment
      { temporaryCommission := false
        daysSinceJudgmentOrCampaignEnd := none
        monthsSinceJudgmentOrCampaignEnd := some 1
        firstMeetingDateBeginsPowers := some true
        termSetByFormingCommission := some true
        firstMeetingConvenedByFormingAuthority := some true } = .satisfied ∧
    article31FormationDeadlineAssessment
      { temporaryCommission := false
        daysSinceJudgmentOrCampaignEnd := none
        monthsSinceJudgmentOrCampaignEnd := some 2
        firstMeetingDateBeginsPowers := some true
        termSetByFormingCommission := some true
        firstMeetingConvenedByFormingAuthority := some true } = .violated := by
  decide

theorem article31_regular_commission_is_not_subject_to_temporary_powers_rule :
    article31FormationDeadlineAssessment
      { temporaryCommission := false
        daysSinceJudgmentOrCampaignEnd := none
        monthsSinceJudgmentOrCampaignEnd := some 1
        firstMeetingDateBeginsPowers := none
        termSetByFormingCommission := none
        firstMeetingConvenedByFormingAuthority := some true } = .satisfied := by
  rfl

def article31ConsultativeVoteMembersRemainAuthorized
    (membersPowersContinued : Option Bool) : Assessment :=
  assessmentOf membersPowersContinued

theorem article31_dissolution_does_not_end_consultative_vote_members_powers :
    article31ConsultativeVoteMembersRemainAuthorized (some true) = .satisfied ∧
    article31ConsultativeVoteMembersRemainAuthorized (some false) = .violated := by
  decide

end RFElectionLaw.Article31Semantics
