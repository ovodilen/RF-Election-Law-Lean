import RFElectionLaw.Article63_1
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 63.1 of Federal Law 67-FZ.

The model distinguishes the multi-day voting decision, decision authority
when election levels are combined, time-limit anchoring, optional additional
voting opportunities, local-law delegation, prohibitions on overlapping
early/outside-premises voting, the start of counting, and CEC rulemaking.

Federal Law No. 184-FZ of 29 May 2023 amended paragraph 7. Its transition
condition is tied to elections/referenda appointed after 29 May 2023 and is
kept separate from the original paragraph 1 decision rule.

Text cross-check: ConsultantPlus, edition 26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/56d24bf590c4e138c6b12403abd7fd53cb1bbea2/

The consolidated repository source remains a user-supplied MHTML copy
received over unencrypted HTTP, not an authenticated official archive.
Commission decisions, appointment dates, local laws and event dates remain
external evidence. Unknown facts remain unresolved. No coverage stage is
advanced.
-/

namespace RFElectionLaw.Article63_1Semantics

open RFElectionLaw.Article19Semantics

def article63_1SemanticProvisionIds : List String :=
  [
    "article-63.1/paragraph-1",
    "article-63.1/paragraph-2",
    "article-63.1/paragraph-3",
    "article-63.1/paragraph-4",
    "article-63.1/paragraph-4.a",
    "article-63.1/paragraph-4.b",
    "article-63.1/paragraph-5",
    "article-63.1/paragraph-6",
    "article-63.1/paragraph-7",
    "article-63.1/paragraph-8",
    "article-63.1/paragraph-9"
  ]

theorem article63_1_semantic_inventory_matches_structural_coverage :
    article63_1SemanticProvisionIds = RFElectionLaw.article63_1Coverage.expectedProvisionIds := by
  decide

theorem article63_1_structural_coverage_is_valid :
    RFElectionLaw.article63_1Coverage.valid = true := by
  decide

def article63_1Version184Applies (appointmentAfter29May2023 : Bool) : Bool :=
  appointmentAfter29May2023

def article63_1DecisionDeadlineMet (daysAfterOfficialPublication : Nat) : Bool :=
  decide (daysAfterOfficialPublication ≤ 10)

def article63_1ConsecutiveVotingDaysAllowed (votingDays : Nat) : Bool :=
  decide (votingDays ≥ 2 ∧ votingDays ≤ 3)

/-! Paragraph 1: a commission decision may provide two or three consecutive
voting days. It must be adopted within ten days after official publication
of the appointment decision and is not subject to reconsideration. For
municipal elections/local referenda, a regional commission may decide only
when the applicable law assigns that authority to it. -/

inductive Article63_1DecisionAuthority where
  | organisingCommission
  | regionalCommissionUnderLocalLaw
  | other
  deriving BEq, DecidableEq, Repr

structure Article63_1MultiDayDecisionCase where
  decisionAdopted : Option Bool
  authority : Article63_1DecisionAuthority
  localElectionOrReferendum : Option Bool
  localLawAssignsDecisionToRegionalCommission : Option Bool
  daysAfterOfficialPublicationOfAppointmentDecision : Option Nat
  consecutiveVotingDays : Option Nat
  decisionReconsidered : Option Bool
  deriving Repr

def article63_1DecisionAuthorityAllowed
    (authority : Article63_1DecisionAuthority)
    (localElectionOrReferendum localLawAssignsRegionalAuthority : Option Bool) : Option Bool :=
  match authority with
  | .organisingCommission => some true
  | .regionalCommissionUnderLocalLaw =>
      andFact localElectionOrReferendum localLawAssignsRegionalAuthority
  | .other => some false

def article63_1MultiDayDecisionAssessment
    (facts : Article63_1MultiDayDecisionCase) : Assessment :=
  match facts.decisionAdopted with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ article63_1DecisionAuthorityAllowed facts.authority
            facts.localElectionOrReferendum facts.localLawAssignsDecisionToRegionalCommission
        , facts.daysAfterOfficialPublicationOfAppointmentDecision.map
            article63_1DecisionDeadlineMet
        , facts.consecutiveVotingDays.map article63_1ConsecutiveVotingDaysAllowed
        , negateFact facts.decisionReconsidered
        ]
  | none => .unresolved

theorem article63_1_decision_deadline_and_three_day_ceiling_are_exact :
    article63_1DecisionDeadlineMet 10 = true ∧
    article63_1DecisionDeadlineMet 11 = false ∧
    article63_1ConsecutiveVotingDaysAllowed 2 = true ∧
    article63_1ConsecutiveVotingDaysAllowed 3 = true ∧
    article63_1ConsecutiveVotingDaysAllowed 4 = false ∧
    article63_1MultiDayDecisionAssessment
      { decisionAdopted := some true
        authority := .organisingCommission
        localElectionOrReferendum := some false
        localLawAssignsDecisionToRegionalCommission := some false
        daysAfterOfficialPublicationOfAppointmentDecision := some 10
        consecutiveVotingDays := some 3
        decisionReconsidered := some false } = .satisfied ∧
    article63_1MultiDayDecisionAssessment
      { decisionAdopted := some true
        authority := .regionalCommissionUnderLocalLaw
        localElectionOrReferendum := some true
        localLawAssignsDecisionToRegionalCommission := some false
        daysAfterOfficialPublicationOfAppointmentDecision := some 10
        consecutiveVotingDays := some 2
        decisionReconsidered := some false } = .violated := by
  decide

/-! Paragraph 2: when voting days are combined across different election
or referendum levels, the authority to decide on multi-day voting belongs
to the commission organising the higher-level election/referendum. -/

def article63_1CombinedLevelDecisionAssessment
    (votingDaysCombinedAcrossDifferentLevels : Option Bool)
    (decisionMadeByHigherLevelOrganisingCommission : Option Bool) : Assessment :=
  match votingDaysCombinedAcrossDifferentLevels with
  | some false => .notApplicable
  | some true => assessmentOf decisionMadeByHigherLevelOrganisingCommission
  | none => .unresolved

theorem article63_1_combined_level_decision_belongs_to_higher_level :
    article63_1CombinedLevelDecisionAssessment (some true) (some true) = .satisfied ∧
    article63_1CombinedLevelDecisionAssessment (some true) (some false) = .violated ∧
    article63_1CombinedLevelDecisionAssessment (some false) none = .notApplicable := by
  decide

/-! Paragraph 3: statutory periods for acts before/after voting are
calculated from the last voting day, unless another provision says
otherwise. Rules tied to voting day or its preceding day apply to every
voting day and the preceding day in a multi-day election. -/

def article63_1DeadlineAnchorAssessment
    (multiDayDecisionInForce : Option Bool)
    (periodCalculatedFromLastVotingDay : Option Bool)
    (anotherStatutoryAnchorExpresslyApplies : Option Bool) : Assessment :=
  match multiDayDecisionInForce with
  | some false => .notApplicable
  | some true =>
      article63_1ConditionalAnchor periodCalculatedFromLastVotingDay
        anotherStatutoryAnchorExpresslyApplies
  | none => .unresolved
where
  article63_1ConditionalAnchor
      (lastDayAnchor anotherAnchorApplies : Option Bool) : Assessment :=
    match anotherAnchorApplies with
    | some true => .satisfied
    | some false => assessmentOf lastDayAnchor
    | none => .unresolved

inductive Article63_1VotingDayActionKind where
  | mustOccurOnEachVotingDay
  | mayOccurOnEachVotingDay
  | mustNotOccurOnAnyVotingDay
  deriving BEq, DecidableEq, Repr

def article63_1VotingDayActionAssessment
    (multiDayDecisionInForce : Option Bool)
    (actionKind : Article63_1VotingDayActionKind)
    (ruleObservedOnEveryVotingDayAndPrecedingDay : Option Bool)
    (anotherStatutoryRuleApplies : Option Bool) : Assessment :=
  match multiDayDecisionInForce with
  | some false => .notApplicable
  | some true =>
      match anotherStatutoryRuleApplies with
      | some true => .satisfied
      | some false => assessmentOf ruleObservedOnEveryVotingDayAndPrecedingDay
      | none => .unresolved
  | none => .unresolved

theorem article63_1_multi_day_deadlines_use_last_day_unless_exception :
    article63_1DeadlineAnchorAssessment (some true) (some true) (some false) = .satisfied ∧
    article63_1DeadlineAnchorAssessment (some true) (some false) (some false) = .violated ∧
    article63_1DeadlineAnchorAssessment (some true) none (some true) = .satisfied ∧
    article63_1VotingDayActionAssessment (some true)
      .mustNotOccurOnAnyVotingDay (some true) (some false) = .satisfied := by
  decide

/-! Paragraph 4: on a commission decision, additional voting methods may
be used during the multi-day period. They are permissions and depend on
the commission decision; they are not automatically required at every
precinct. -/

def article63_1AdditionalMethodsDecisionAssessment
    (multiDayDecisionInForce : Option Bool)
    (organisingCommissionDecidedToUseAdditionalMethods : Option Bool) : Assessment :=
  match multiDayDecisionInForce with
  | some false => .notApplicable
  | some true => assessmentOf organisingCommissionDecidedToUseAdditionalMethods
  | none => .unresolved

/-! Paragraph 4(a): one additional method is voting outside the polling
premises in suitable locations, including residential yards, public-use
areas and other locations equipped for voting. -/

def article63_1SuitableOffPremisesVotingAssessment
    (additionalMethodsDecisionExists : Option Bool)
    (locationSuitableAndEquippedForVoting : Option Bool)
    (votingOutsidePollingPremisesOccurs : Option Bool) : Assessment :=
  match additionalMethodsDecisionExists, votingOutsidePollingPremisesOccurs with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true => assessmentOf locationSuitableAndEquippedForVoting
  | _, _ => .unresolved

/-! Paragraph 4(b): a further method is group voting in a settlement or
other place where no polling premises exist and transport communication
is difficult. -/

def article63_1GroupVotingInRemotePlaceAssessment
    (additionalMethodsDecisionExists : Option Bool)
    (noPollingPremisesAtLocation : Option Bool)
    (transportCommunicationDifficult : Option Bool)
    (groupVotingConducted : Option Bool) : Assessment :=
  match additionalMethodsDecisionExists, groupVotingConducted with
  | some false, _ => .notApplicable
  | _, some false => .notApplicable
  | some true, some true =>
      allRequired
        [ noPollingPremisesAtLocation
        , transportCommunicationDifficult
        ]
  | _, _ => .unresolved

/-! Paragraph 5: a regional law may transfer the decision on additional
methods for municipal elections/local referenda to the regional commission.
Without such a law, the default organising commission remains competent. -/

def article63_1LocalAdditionalMethodsAuthorityAssessment
    (localElectionOrReferendum : Option Bool)
    (regionalLawTransfersAuthority : Option Bool)
    (decisionMadeByRegionalCommission : Option Bool) : Assessment :=
  match regionalLawTransfersAuthority with
  | some false => .notApplicable
  | some true =>
      match localElectionOrReferendum with
      | some false => .violated
      | some true => assessmentOf decisionMadeByRegionalCommission
      | none => .unresolved
  | none => .unresolved

/-! Paragraph 6: if voting days are combined across levels, the additional-
methods decision under paragraph 4 is made by the higher-level organising
commission. -/

def article63_1CombinedAdditionalMethodsAuthorityAssessment
    (votingDaysCombinedAcrossDifferentLevels : Option Bool)
    (additionalMethodsDecisionMadeByHigherLevelCommission : Option Bool) : Assessment :=
  match votingDaysCombinedAcrossDifferentLevels with
  | some false => .notApplicable
  | some true => assessmentOf additionalMethodsDecisionMadeByHigherLevelCommission
  | none => .unresolved

/-! Paragraph 7: where a multi-day voting decision is in force, the early
voting routes specified in Article 65(1), (2) and (16), and the outside-
premises route in Article 66(18), are not conducted. This amended rule has
the separate Federal Law No. 184-FZ transition. -/

structure Article63_1OverlappingVotingCase where
  multiDayDecisionInForce : Option Bool
  earlyVotingUnderArticle65Paragraph1SecondIndent : Option Bool
  earlyVotingUnderArticle65Paragraph2 : Option Bool
  earlyVotingUnderArticle65Paragraph16 : Option Bool
  outsidePremisesVotingUnderArticle66Paragraph18 : Option Bool
  deriving Repr

def article63_1OverlappingVotingAssessment
    (facts : Article63_1OverlappingVotingCase) : Assessment :=
  match facts.multiDayDecisionInForce with
  | some false => .notApplicable
  | some true =>
      allRequired
        [ negateFact facts.earlyVotingUnderArticle65Paragraph1SecondIndent
        , negateFact facts.earlyVotingUnderArticle65Paragraph2
        , negateFact facts.earlyVotingUnderArticle65Paragraph16
        , negateFact facts.outsidePremisesVotingUnderArticle66Paragraph18
        ]
  | none => .unresolved

theorem article63_1_multi_day_vote_excludes_overlapping_early_and_offsite_routes :
    article63_1OverlappingVotingAssessment
      { multiDayDecisionInForce := some true
        earlyVotingUnderArticle65Paragraph1SecondIndent := some false
        earlyVotingUnderArticle65Paragraph2 := some false
        earlyVotingUnderArticle65Paragraph16 := some false
        outsidePremisesVotingUnderArticle66Paragraph18 := some false } = .satisfied ∧
    article63_1OverlappingVotingAssessment
      { multiDayDecisionInForce := some true
        earlyVotingUnderArticle65Paragraph1SecondIndent := some true
        earlyVotingUnderArticle65Paragraph2 := some false
        earlyVotingUnderArticle65Paragraph16 := some false
        outsidePremisesVotingUnderArticle66Paragraph18 := some false } = .violated ∧
    article63_1OverlappingVotingAssessment
      { multiDayDecisionInForce := some false
        earlyVotingUnderArticle65Paragraph1SecondIndent := none
        earlyVotingUnderArticle65Paragraph2 := none
        earlyVotingUnderArticle65Paragraph16 := none
        outsidePremisesVotingUnderArticle66Paragraph18 := none } = .notApplicable := by
  decide

/-! Paragraph 8: counting starts immediately after voting time ends on the
last voting day, not after an earlier day in a multi-day schedule. -/

def article63_1CountingStartsImmediatelyAfterLastDayAssessment
    (multiDayDecisionInForce : Option Bool)
    (countingStartedImmediatelyAfterLastDayVotingEnded : Option Bool) : Assessment :=
  match multiDayDecisionInForce with
  | some false => .notApplicable
  | some true => assessmentOf countingStartedImmediatelyAfterLastDayVotingEnded
  | none => .unresolved

/-! Paragraph 9: the CEC establishes other details of voting and result
determination for the multi-day period. -/

def article63_1OtherMultiDayProcedureAssessment
    (multiDayDecisionInForce : Option Bool)
    (otherFeaturesRequiredByCec : Option Bool)
    (otherFeaturesImplemented : Option Bool) : Assessment :=
  match multiDayDecisionInForce, otherFeaturesRequiredByCec with
  | some false, _ => .notApplicable
  | some true, some false => .satisfied
  | some true, some true => assessmentOf otherFeaturesImplemented
  | _, _ => .unresolved

end RFElectionLaw.Article63_1Semantics
