import RFElectionLaw.Article29
import RFElectionLaw.Semantics.Core
import RFElectionLaw.Semantics.Deontic

/-!
Executable subject-matter semantics for Article 29 of Federal Law No. 67-FZ.

The legacy Law/Rule model below preserves the initial Article 29(1)(в) example.
The complete model below gives every structural provision an address and
provides typed evaluators for decisive-vote eligibility, incompatibility,
suspension/termination, replacement, full-time service, guarantees, advisory-
vote members, member rights and temporal transitions.

Current-text cross-check: ConsultantPlus, consolidated edition dated
26 July 2026:
https://www.consultant.ru/document/cons_doc_LAW_37119/655f64e9b97066e4c39bf161d30b93d90f3a3a82/
Independent permitted-reference cross-check: GARANT:
https://base.garant.ru/184566/7a69fb6632f5876efd3160114758a106/

The binding interpretation in Constitutional Court Judgment No. 14-P of
22 June 2010 is modelled explicitly: a Russian citizen's foreign residence
permit alone does not disqualify that citizen from a territorial commission.
That exception does not extend to foreign citizenship or to other commission
types.
Judgment text:
https://www.consultant.ru/document/cons_doc_LAW_101794/

The repository's base source remains a user-supplied HTTP export without TLS
authentication. The external cross-check does not authenticate those bytes
or advance data/coverage.json.
-/

namespace RFElectionLaw.Article29Semantics

open RFElectionLaw.Semantics
open RFElectionLaw.Semantics.Deontic

inductive LegalActor where
  | commissionCandidate
  deriving BEq, DecidableEq, Repr

inductive LegalAction where
  | beCommissionMemberWithDecisiveVote
  deriving BEq, DecidableEq, Repr

structure CommissionCandidate where
  age : Nat
  isRussianCitizen : Bool
  deriving DecidableEq, Repr

def underageRussianCitizen : CommissionCandidate :=
  { age := 17, isRussianCitizen := true }

def adultRussianCitizen : CommissionCandidate :=
  { age := 18, isRussianCitizen := true }

/-- Article 29(1)(в), verbatim excerpt retained in the descriptive module. -/
def underageDisqualification : Rule CommissionCandidate (Norm LegalActor LegalAction) :=
  {
    provisionId := "67-ФЗ:29(1)(в)"
    quote := "граждане Российской Федерации, не достигшие возраста 18 лет;"
    covers := fun candidate =>
      candidate.isRussianCitizen && candidate.age < 18
    yields := fun _ =>
      {
        actor := .commissionCandidate
        action := .beCommissionMemberWithDecisiveVote
        modality := .mustNot
      }
  }

/-- The domain is intentionally limited to the persons named by this subparagraph.
Being outside this domain does not establish eligibility under the rest of Article 29. -/
def underageDisqualificationLaw : Law CommissionCandidate (Norm LegalActor LegalAction) :=
  {
    domain := fun candidate =>
      candidate.isRussianCitizen && candidate.age < 18
    rules := [underageDisqualification]
    clashes := Norm.clashes
  }

theorem underage_russian_citizen_is_prohibited :
    let result := underageDisqualificationLaw.evaluate underageRussianCitizen
    result.inDomain = true ∧
      result.applicableProvisions = ["67-ФЗ:29(1)(в)"] ∧
      result.outcomes = [
        {
          actor := LegalActor.commissionCandidate
          action := LegalAction.beCommissionMemberWithDecisiveVote
          modality := Modality.mustNot
        }
      ] ∧
      result.conflictingProvisions = [] ∧
      result.determinate = true := by
  decide

theorem adult_is_not_classified_by_this_subparagraph :
    let result := underageDisqualificationLaw.evaluate adultRussianCitizen
    result.inDomain = false ∧
      result.applicableProvisions = [] ∧
      result.determinate = false := by
  decide



/-! ## Complete Article 29 provision inventory and executable semantics

The inventory is aligned with article29Coverage; it does not treat the
coverage record itself as proof that a provision is semantically implemented.
-/

inductive Article29Assessment where
  | satisfied
  | violated
  | unresolved
  | notApplicable
  deriving BEq, DecidableEq, Repr

def article29FromFact (fact : Option Bool) : Article29Assessment :=
  match fact with
  | some true => .satisfied
  | some false => .violated
  | none => .unresolved

/-- All mandatory evidence must be true. A known breach dominates unknowns. -/
def article29AllEvidence : List (Option Bool) → Option Bool
  | [] => some true
  | some false :: _ => some false
  | some true :: rest => article29AllEvidence rest
  | none :: rest =>
      match article29AllEvidence rest with
      | some false => some false
      | _ => none

/-- At least one ground must be true. Unknown grounds stay unknown. -/
def article29AnyEvidence : List (Option Bool) → Option Bool
  | [] => some false
  | some true :: _ => some true
  | some false :: rest => article29AnyEvidence rest
  | none :: rest =>
      match article29AnyEvidence rest with
      | some true => some true
      | _ => none

def article29AndFact (left right : Option Bool) : Option Bool :=
  match left, right with
  | some false, _ => some false
  | _, some false => some false
  | some true, some true => some true
  | _, _ => none

def article29OrFact (left right : Option Bool) : Option Bool :=
  match left, right with
  | some true, _ => some true
  | _, some true => some true
  | some false, some false => some false
  | _, _ => none

def article29NotFact : Option Bool → Option Bool
  | some true => some false
  | some false => some true
  | none => none

/-- A conditional duty is inactive only when its trigger is known false. -/
/-- A conditional duty is inactive when its trigger is known false.
When the trigger is unknown but compliance is established, the conditional
requirement is still satisfied; a known failure with an unknown trigger stays
unresolved because the duty may not have applied. -/
def article29RequiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger, requirement with
  | some false, _ => some true
  | some true, fact => fact
  | none, some true => some true
  | none, some false | none, none => none

theorem article29_required_when_unknown_trigger_with_compliance_is_satisfied :
    article29RequiredWhen none (some true) = some true := by
  rfl

theorem article29_required_when_unknown_trigger_with_failure_stays_unresolved :
    article29RequiredWhen none (some false) = none := by
  rfl

theorem article29_required_when_unknown_trigger_with_unknown_requirement_stays_unresolved :
    article29RequiredWhen none none = none := by
  rfl

/-- A court-recognized exception defeats a prohibition only when established. -/
def article29ExceptWhen (prohibition exception : Option Bool) : Option Bool :=
  match exception, prohibition with
  | some true, _ => some false
  | some false, fact => fact
  | none, some false => some false
  | none, _ => none

def article29AssessmentOfAnyGround (grounds : List (Option Bool)) : Article29Assessment :=
  match article29AnyEvidence grounds with
  | some true => .violated
  | some false => .satisfied
  | none => .unresolved

def article29AssessmentOfTrigger (grounds : List (Option Bool)) : Article29Assessment :=
  match article29AnyEvidence grounds with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

def article29AssessmentOfRequirements (requirements : List (Option Bool)) : Article29Assessment :=
  match article29AllEvidence requirements with
  | some true => .satisfied
  | some false => .violated
  | none => .unresolved

inductive Article29CommissionKind where
  | central
  | subject
  | district
  | territorial
  | precinct
  | other
  deriving BEq, DecidableEq, Repr

inductive Article29ElectionKind where
  | election
  | referendum
  deriving BEq, DecidableEq, Repr

/-- Paragraph 2 applies only to precinct, territorial and district commissions
and only where the candidate is nominated or registered in another district. -/
def article29Paragraph2Exception
    (commission : Article29CommissionKind)
    (event : Article29ElectionKind)
    (candidateInDifferentDistrict : Option Bool) : Option Bool :=
  match commission with
  | .precinct | .territorial | .district =>
      match event with
      | .election => candidateInDifferentDistrict
      | .referendum => some false
  | .central | .subject | .other => some false

structure Article29DecisiveVoteFacts where
  commission : Article29CommissionKind
  event : Article29ElectionKind
  isRussianCitizen : Option Bool
  hasForeignCitizenship : Option Bool
  hasForeignPermanentResidencePermit : Option Bool
  declaredIncapableOrLimitedByFinalJudgment : Option Bool
  under18 : Option Bool
  isSenatorOrDeputy : Option Bool
  isElectiveOfficialOrLocalAdministrationHead : Option Bool
  isNonRetiredJudgeOrProsecutor : Option Bool
  candidateOrElectionRepresentativeInRelevantElection : Option Bool
  referendumInitiativeGroupMemberOrRepresentative : Option Bool
  advisoryVoteMemberInSameEvent : Option Bool
  candidateRelativeInRelevantElection : Option Bool
  directlySubordinateToCandidateInRelevantElection : Option Bool
  removedOrDissolvedWithoutNoFaultFindingWithinFiveYears : Option Bool
  unexpungedConviction : Option Bool
  relevantAdministrativePenaltyStillRunning : Option Bool
  foreignAgentRegisterEntry : Option Bool
  extremistOrTerroristRegisterEntry : Option Bool
  candidateNominatedOrRegisteredInDifferentDistrict : Option Bool
  deriving Repr

/-- Constitutional Court Judgment No. 14-P: the residence-permit restriction
cannot by itself exclude a Russian citizen from a territorial commission.
Foreign citizenship remains a separate disqualifying fact. -/
def article29Paragraph1aDisqualification
    (facts : Article29DecisiveVoteFacts) : Option Bool :=
  match facts.isRussianCitizen, facts.hasForeignCitizenship,
      facts.hasForeignPermanentResidencePermit, facts.commission with
  | some false, _, _, _ => some true
  | _, some true, _, _ => some true
  | some true, some false, some true, .territorial => some false
  | some true, some false, some true, _ => some true
  | some true, some false, some false, _ => some false
  | _, _, _, _ => none

def article29Paragraph1gkExceptionFacts
    (facts : Article29DecisiveVoteFacts) : Option Bool :=
  article29Paragraph2Exception facts.commission facts.event
    facts.candidateNominatedOrRegisteredInDifferentDistrict

def article29Paragraph1DisqualificationGrounds
    (facts : Article29DecisiveVoteFacts) : List (String × Option Bool) :=
  let exception := article29Paragraph1gkExceptionFacts facts
  let electionOnly (fact : Option Bool) : Option Bool :=
    if facts.event == .election then fact else some false
  let referendumOnly (fact : Option Bool) : Option Bool :=
    if facts.event == .referendum then fact else some false
  [ ("1(a)", article29Paragraph1aDisqualification facts)
  , ("1(b)", facts.declaredIncapableOrLimitedByFinalJudgment)
  , ("1(v)", facts.under18)
  , ("1(g)", facts.isSenatorOrDeputy)
  , ("1(d)", facts.isElectiveOfficialOrLocalAdministrationHead)
  , ("1(e)", facts.isNonRetiredJudgeOrProsecutor)
  , ("1(zh)", article29ExceptWhen
        (electionOnly facts.candidateOrElectionRepresentativeInRelevantElection) exception)
  , ("1(z)", referendumOnly facts.referendumInitiativeGroupMemberOrRepresentative)
  , ("1(i)", facts.advisoryVoteMemberInSameEvent)
  , ("1(k)", article29ExceptWhen
        (electionOnly facts.candidateRelativeInRelevantElection) exception)
  , ("1(l)", article29ExceptWhen
        (electionOnly facts.directlySubordinateToCandidateInRelevantElection) exception)
  , ("1(m)", facts.removedOrDissolvedWithoutNoFaultFindingWithinFiveYears)
  , ("1(n)", article29OrFact facts.unexpungedConviction
        facts.relevantAdministrativePenaltyStillRunning)
  , ("1(o)", article29OrFact facts.foreignAgentRegisterEntry
        facts.extremistOrTerroristRegisterEntry)
  ]

def article29Paragraph1Assessment
    (facts : Article29DecisiveVoteFacts) : Article29Assessment :=
  article29AssessmentOfAnyGround
    ((article29Paragraph1DisqualificationGrounds facts).map Prod.snd)

def article29Paragraph2Assessment
    (facts : Article29DecisiveVoteFacts) : Article29Assessment :=
  match article29Paragraph1gkExceptionFacts facts with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

structure Article29SubordinationFacts where
  superiorCanHireOrDismiss : Option Bool
  superiorCanIssueBindingOrders : Option Bool
  superiorCanRewardAndDiscipline : Option Bool
  deriving Repr

/-- Paragraph 3 is an alternative test: hiring/dismissal authority, mandatory
orders, or the combined incentive-and-discipline authority establishes direct
subordination. -/
def article29Paragraph3IsDirectSubordination
    (facts : Article29SubordinationFacts) : Option Bool :=
  article29OrFact facts.superiorCanHireOrDismiss
    (article29OrFact facts.superiorCanIssueBindingOrders
      facts.superiorCanRewardAndDiscipline)

def article29Paragraph3Assessment
    (facts : Article29SubordinationFacts) : Article29Assessment :=
  article29FromFact (article29Paragraph3IsDirectSubordination facts)

structure Article29ConcurrentMembershipFacts where
  decisiveVoteMember : Bool
  otherCommissionDecisiveVoteMembership : Option Bool
  sameElectionOrReferendum : Option Bool
  deriving Repr

def article29Paragraph4Assessment
    (facts : Article29ConcurrentMembershipFacts) : Article29Assessment :=
  if !facts.decisiveVoteMember then .notApplicable
  else
    article29AssessmentOfAnyGround
      [article29AndFact facts.otherCommissionDecisiveVoteMembership
        facts.sameElectionOrReferendum]

structure Article29CourtRepresentationFacts where
  representsOwnCommission : Option Bool
  hasPowerOfAttorneyFromOtherCommission : Option Bool
  courtRepresentationAttempted : Option Bool
  deriving Repr

def article29Paragraph4_1Assessment
    (facts : Article29CourtRepresentationFacts) : Article29Assessment :=
  match facts.courtRepresentationAttempted with
  | some false => .notApplicable
  | attempt =>
      article29FromFact
        (article29RequiredWhen attempt
          (article29OrFact facts.representsOwnCommission
            facts.hasPowerOfAttorneyFromOtherCommission))

structure Article29MemberTermFacts where
  commissionPowersHaveEnded : Bool
  memberIsTemporaryUnderArticle27Paragraph3_1 : Bool
  temporaryMemberStatutoryEndpointReached : Option Bool
  deriving Repr

def article29Paragraph5Assessment
    (facts : Article29MemberTermFacts) : Article29Assessment :=
  if facts.memberIsTemporaryUnderArticle27Paragraph3_1 then
    article29FromFact facts.temporaryMemberStatutoryEndpointReached
  else if facts.commissionPowersHaveEnded then .satisfied else .notApplicable

structure Article29ResignationFacts where
  writtenResignationSubmitted : Option Bool
  daysBeforeFirstVotingDay : Nat
  resultsDetermined : Option Bool
  forcedBySevereIllnessOfMemberOrCloseRelative : Option Bool
  deriving Repr

/-- The resignation blackout starts ten days before the first voting day and
continues until the organizer determines results. Severe illness or a
persistent health disorder of the member or a close relative is an exception.
An unknown submission or result-status fact is not treated as non-occurrence. -/
def article29Paragraph6aResignationAllowed
    (facts : Article29ResignationFacts) : Option Bool :=
  match facts.writtenResignationSubmitted with
  | some false => some true
  | some true =>
      if facts.daysBeforeFirstVotingDay > 10 then some true
      else
        article29OrFact facts.resultsDetermined
          facts.forcedBySevereIllnessOfMemberOrCloseRelative
  | none =>
      let permission :=
        if facts.daysBeforeFirstVotingDay > 10 then some true
        else
          article29OrFact facts.resultsDetermined
            facts.forcedBySevereIllnessOfMemberOrCloseRelative
      match permission with
      | some true => some true
      | _ => none

def article29Paragraph6aAssessment
    (facts : Article29ResignationFacts) : Article29Assessment :=
  article29FromFact (article29Paragraph6aResignationAllowed facts)

structure Article29Paragraph6bFacts where
  aGroundUnderParagraph1Or4Exists : Option Bool
  groundIsExcludedBy1a1b1nOr1o : Option Bool
  suspensionUnderParagraph7Applies : Option Bool
  deriving Repr

def article29Paragraph6bEarlyReleaseAllowed
    (facts : Article29Paragraph6bFacts) : Option Bool :=
  match facts.aGroundUnderParagraph1Or4Exists with
  | some false => some false
  | some true =>
      match facts.groundIsExcludedBy1a1b1nOr1o,
          facts.suspensionUnderParagraph7Applies with
      | some true, _ => some false
      | _, some true => some false
      | some false, some false => some true
      | _, _ => none
  | none => none

def article29Paragraph6bAssessment
    (facts : Article29Paragraph6bFacts) : Article29Assessment :=
  article29FromFact (article29Paragraph6bEarlyReleaseAllowed facts)

structure Article29Paragraph6_1Facts where
  worksFullTime : Bool
  antiCorruptionOrForeignAssetViolation : Option Bool
  deriving Repr

def article29Paragraph6_1Assessment
    (facts : Article29Paragraph6_1Facts) : Article29Assessment :=
  if !facts.worksFullTime then .notApplicable
  else article29FromFact facts.antiCorruptionOrForeignAssetViolation

structure Article29Paragraph6_2Facts where
  motivatedPartyRepresentationUnderArticle22_3_3 : Option Bool
  motivatedCecRepresentationUnderArticle23_9_1 : Option Bool
  earlyReleaseDecisionAttempted : Option Bool
  decisionMadeByAppointingAuthority : Option Bool
  deriving Repr

/-- Paragraph 6.2 permits (but does not require) early release. A confirmed
non-exercise is not a breach; an unknown action record stays unresolved.
Grounds and competent decision-maker are checked only after an attempt. -/
def article29Paragraph6_2Assessment
    (facts : Article29Paragraph6_2Facts) : Article29Assessment :=
  match facts.earlyReleaseDecisionAttempted with
  | some false => .notApplicable
  | attempted =>
      article29AssessmentOfRequirements
        [ article29RequiredWhen attempted
            (article29OrFact facts.motivatedPartyRepresentationUnderArticle22_3_3
              facts.motivatedCecRepresentationUnderArticle23_9_1)
        , article29RequiredWhen attempted facts.decisionMadeByAppointingAuthority
        ]

theorem article29_p6_2_nonexercise_of_early_release_power_is_not_a_breach :
    article29Paragraph6_2Assessment
      { motivatedPartyRepresentationUnderArticle22_3_3 := some false
        motivatedCecRepresentationUnderArticle23_9_1 := some false
        earlyReleaseDecisionAttempted := some false
        decisionMadeByAppointingAuthority := none } = .notApplicable := by
  rfl

theorem article29_p6_2_unknown_early_release_action_stays_unresolved :
    article29Paragraph6_2Assessment
      { motivatedPartyRepresentationUnderArticle22_3_3 := some false
        motivatedCecRepresentationUnderArticle23_9_1 := some false
        earlyReleaseDecisionAttempted := none
        decisionMadeByAppointingAuthority := none } = .unresolved := by
  rfl

theorem article29_p6_2_attempted_release_requires_a_motivated_representation :
    article29Paragraph6_2Assessment
      { motivatedPartyRepresentationUnderArticle22_3_3 := some false
        motivatedCecRepresentationUnderArticle23_9_1 := some false
        earlyReleaseDecisionAttempted := some true
        decisionMadeByAppointingAuthority := some true } = .violated := by
  rfl

theorem article29_p6_2_valid_representation_and_decision_are_satisfied :
    article29Paragraph6_2Assessment
      { motivatedPartyRepresentationUnderArticle22_3_3 := some true
        motivatedCecRepresentationUnderArticle23_9_1 := some false
        earlyReleaseDecisionAttempted := some true
        decisionMadeByAppointingAuthority := some true } = .satisfied := by
  rfl

theorem article29_p6_2_unknown_early_release_attempt_with_all_conditions_met_is_satisfied :
    article29Paragraph6_2Assessment
      { motivatedPartyRepresentationUnderArticle22_3_3 := some true
        motivatedCecRepresentationUnderArticle23_9_1 := some false
        earlyReleaseDecisionAttempted := none
        decisionMadeByAppointingAuthority := some true } = .satisfied := by
  rfl

structure Article29Paragraph6_3Facts where
  worksFullTime : Bool
  corruptionComplianceBreach : Option Bool
  independentCircumstancesEstablishedUnderAntiCorruptionProcedure : Option Bool
  deriving Repr

def article29Paragraph6_3LiabilityException
    (facts : Article29Paragraph6_3Facts) : Option Bool :=
  if !facts.worksFullTime then some false
  else
    article29AndFact facts.corruptionComplianceBreach
      facts.independentCircumstancesEstablishedUnderAntiCorruptionProcedure

def article29Paragraph6_3Assessment
    (facts : Article29Paragraph6_3Facts) : Article29Assessment :=
  match article29Paragraph6_3LiabilityException facts with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

structure Article29Paragraph7Facts where
  oneOfGrounds1g1k1l : Option Bool
  commissionRemainsLawfulAfterSuspension : Option Bool
  suspendedByCommission : Option Bool
  terminatedByAppointingAuthority : Option Bool
  deriving Repr

def article29Paragraph7Assessment
    (facts : Article29Paragraph7Facts) : Article29Assessment :=
  match facts.oneOfGrounds1g1k1l with
  | some false => .notApplicable
  | some true =>
      match facts.commissionRemainsLawfulAfterSuspension with
      | some true => article29FromFact facts.suspendedByCommission
      | some false => article29FromFact facts.terminatedByAppointingAuthority
      | none => .unresolved
  | none => .unresolved

structure Article29ImmediateTerminationFacts where
  isRussianCitizen : Option Bool
  hasForeignCitizenship : Option Bool
  hasForeignPermanentResidencePermit : Option Bool
  commission : Article29CommissionKind
  finalConvictionOrRelevantAdministrativeDecision : Option Bool
  finalJudgmentIncapableLimitedAbsentOrDeceased : Option Bool
  death : Option Bool
  finalJudgmentSystematicNonPerformance : Option Bool
  finalJudgmentDissolvingCommission : Option Bool
  foreignAgentRegisterEntry : Option Bool
  extremistOrTerroristRegisterEntry : Option Bool
  deriving Repr

def article29Paragraph8aTermination
    (facts : Article29ImmediateTerminationFacts) : Option Bool :=
  match facts.isRussianCitizen, facts.hasForeignCitizenship,
      facts.hasForeignPermanentResidencePermit, facts.commission with
  | some false, _, _, _ => some true
  | _, some true, _, _ => some true
  | some true, some false, some true, .territorial => some false
  | some true, some false, some true, _ => some true
  | some true, some false, some false, _ => some false
  | _, _, _, _ => none

def article29Paragraph8Grounds
    (facts : Article29ImmediateTerminationFacts) : List (String × Option Bool) :=
  [ ("8(a)", article29Paragraph8aTermination facts)
  , ("8(b)", facts.finalConvictionOrRelevantAdministrativeDecision)
  , ("8(v)", facts.finalJudgmentIncapableLimitedAbsentOrDeceased)
  , ("8(g)", facts.death)
  , ("8(d)", facts.finalJudgmentSystematicNonPerformance)
  , ("8(e)", facts.finalJudgmentDissolvingCommission)
  , ("8(zh)", article29OrFact facts.foreignAgentRegisterEntry
        facts.extremistOrTerroristRegisterEntry)
  ]

def article29Paragraph8Assessment
    (facts : Article29ImmediateTerminationFacts) : Article29Assessment :=
  article29AssessmentOfTrigger ((article29Paragraph8Grounds facts).map Prod.snd)

def article29Paragraph9Status : String := "repealed"



structure Article29Paragraph10Facts where
  campaignPeriod : Bool
  daysSinceWrittenResignationOrOtherInabilityGround : Nat
  appointingAuthorityMadeDecisionWithinDeadline : Option Bool
  commissionMadeFallbackDecision : Option Bool
  deriving Repr

def article29Paragraph10AuthorityDeadlineDays (campaignPeriod : Bool) : Nat :=
  if campaignPeriod then 10 else 30

/-- After the appointing authority's 10/30-day period expires, the commission
has a further three days to decide. The time after default is derived from the
single elapsed-day input, so contradictory independent counters are impossible.
Absence of a decision during that open window is pending, not yet a breach;
an overdue decision or a late decision is a violation. Unknown decision
evidence remains unresolved. -/
def article29Paragraph10Assessment
    (facts : Article29Paragraph10Facts) : Article29Assessment :=
  let authorityDeadline :=
    article29Paragraph10AuthorityDeadlineDays facts.campaignPeriod
  if facts.daysSinceWrittenResignationOrOtherInabilityGround ≤ authorityDeadline then
    .notApplicable
  else
    match facts.appointingAuthorityMadeDecisionWithinDeadline with
    | none => .unresolved
    | some true => .notApplicable
    | some false =>
        let daysAfterDefault :=
          facts.daysSinceWrittenResignationOrOtherInabilityGround - authorityDeadline
        match facts.commissionMadeFallbackDecision with
        | none => .unresolved
        | some true =>
            if daysAfterDefault ≤ 3 then
              .satisfied
            else
              .violated
        | some false =>
            if daysAfterDefault ≤ 3 then
              .unresolved
            else
              .violated

theorem article29_p10_no_decision_during_three_day_window_stays_unresolved :
    article29Paragraph10Assessment
      { campaignPeriod := true
        daysSinceWrittenResignationOrOtherInabilityGround := 11
        appointingAuthorityMadeDecisionWithinDeadline := some false
        commissionMadeFallbackDecision := some false } = .unresolved ∧
    article29Paragraph10Assessment
      { campaignPeriod := true
        daysSinceWrittenResignationOrOtherInabilityGround := 13
        appointingAuthorityMadeDecisionWithinDeadline := some false
        commissionMadeFallbackDecision := some false } = .unresolved := by
  decide

theorem article29_p10_no_decision_after_three_day_window_is_violated :
    article29Paragraph10Assessment
      { campaignPeriod := true
        daysSinceWrittenResignationOrOtherInabilityGround := 14
        appointingAuthorityMadeDecisionWithinDeadline := some false
        commissionMadeFallbackDecision := some false } = .violated := by
  rfl

theorem article29_p10_decision_on_third_day_is_satisfied :
    article29Paragraph10Assessment
      { campaignPeriod := false
        daysSinceWrittenResignationOrOtherInabilityGround := 33
        appointingAuthorityMadeDecisionWithinDeadline := some false
        commissionMadeFallbackDecision := some true } = .satisfied := by
  rfl

theorem article29_p10_late_decision_is_violated :
    article29Paragraph10Assessment
      { campaignPeriod := false
        daysSinceWrittenResignationOrOtherInabilityGround := 34
        appointingAuthorityMadeDecisionWithinDeadline := some false
        commissionMadeFallbackDecision := some true } = .violated := by
  rfl

theorem article29_p10_unknown_decision_record_stays_unresolved :
    article29Paragraph10Assessment
      { campaignPeriod := true
        daysSinceWrittenResignationOrOtherInabilityGround := 14
        appointingAuthorityMadeDecisionWithinDeadline := some false
        commissionMadeFallbackDecision := none } = .unresolved := by
  rfl

theorem article29_p10_primary_authority_timely_decision_disables_fallback :
    article29Paragraph10Assessment
      { campaignPeriod := false
        daysSinceWrittenResignationOrOtherInabilityGround := 34
        appointingAuthorityMadeDecisionWithinDeadline := some true
        commissionMadeFallbackDecision := none } = .notApplicable := by
  rfl

theorem article29_p10_unknown_primary_decision_keeps_fallback_unresolved :
    article29Paragraph10Assessment
      { campaignPeriod := false
        daysSinceWrittenResignationOrOtherInabilityGround := 34
        appointingAuthorityMadeDecisionWithinDeadline := none
        commissionMadeFallbackDecision := some false } = .unresolved := by
  rfl

structure Article29Paragraph11Facts where
  campaignPeriod : Bool
  commission : Article29CommissionKind
  daysSinceVacancy : Nat
  monthsSinceVacancy : Nat
  primaryAppointingBodyMadeAppointment : Option Bool
  fallbackAuthorityMadeAppointment : Option Bool
  fallbackAuthorityCompetentForCommission : Option Bool
  precinctReplacementDrawnFromReserve : Option Bool
  deriving Repr

def article29Paragraph11DeadlineMet (facts : Article29Paragraph11Facts) : Bool :=
  if facts.campaignPeriod then
    facts.daysSinceVacancy ≤ 10
  else
    match facts.commission with
    | .precinct => facts.monthsSinceVacancy ≤ 3
    | _ => facts.daysSinceVacancy ≤ 30

def article29Paragraph11Assessment
    (facts : Article29Paragraph11Facts) : Article29Assessment :=
  match facts.primaryAppointingBodyMadeAppointment with
  | some true =>
      if article29Paragraph11DeadlineMet facts then .satisfied else .violated
  | some false =>
      if article29Paragraph11DeadlineMet facts then .unresolved
      else
        article29AssessmentOfRequirements
          [ facts.fallbackAuthorityMadeAppointment
          , facts.fallbackAuthorityCompetentForCommission
          , if facts.commission == .precinct then facts.precinctReplacementDrawnFromReserve
            else some true
          ]
  | none => .unresolved

structure Article29Paragraph11_1Facts where
  motivatedRepresentationReceived : Option Bool
  candidateForReplacementSubmitted : Option Bool
  decisionWithinOneMonth : Option Bool
  decisionIsTerminationAndAppointmentOrReasonedRefusal : Option Bool
  partyOrCecInformedOfDecision : Option Bool
  deriving Repr

def article29Paragraph11_1Assessment
    (facts : Article29Paragraph11_1Facts) : Article29Assessment :=
  article29AssessmentOfRequirements
    [ facts.motivatedRepresentationReceived
    , facts.candidateForReplacementSubmitted
    , facts.decisionWithinOneMonth
    , facts.decisionIsTerminationAndAppointmentOrReasonedRefusal
    , facts.partyOrCecInformedOfDecision
    ]

inductive Article29CommissionRole where
  | cecChair
  | cecDeputy
  | cecSecretary
  | subjectChair
  | subjectDeputy
  | subjectSecretary
  | permanentLegalEntityCommissionChair
  | permanentLegalEntityCommissionSecretary
  | other
  deriving BEq, DecidableEq, Repr

structure Article29Paragraph12Facts where
  role : Article29CommissionRole
  worksFullTime : Option Bool
  subjectCommissionChairHasHigherEducation : Option Bool
  deriving Repr

def article29Paragraph12FullTimeRequired (role : Article29CommissionRole) : Bool :=
  match role with
  | .cecChair | .cecDeputy | .cecSecretary | .subjectChair | .subjectDeputy
  | .subjectSecretary | .permanentLegalEntityCommissionChair
  | .permanentLegalEntityCommissionSecretary => true
  | .other => false

def article29Paragraph12Assessment
    (facts : Article29Paragraph12Facts) : Article29Assessment :=
  if !article29Paragraph12FullTimeRequired facts.role then
    .notApplicable
  else
    article29AssessmentOfRequirements
      [ facts.worksFullTime
      , if facts.role == .subjectChair then facts.subjectCommissionChairHasHigherEducation
        else some true
      ]

structure Article29Paragraph13Facts where
  isOtherCecDecisiveVoteMember : Bool
  optsForFullTimeWork : Option Bool
  deriving Repr

def article29Paragraph13Assessment
    (facts : Article29Paragraph13Facts) : Article29Assessment :=
  if !facts.isOtherCecDecisiveVoteMember then
    .notApplicable
  else
    match facts.optsForFullTimeWork with
    | some true => .satisfied
    | some false => .notApplicable
    | none => .unresolved

structure Article29Paragraph14Facts where
  commissionIsSubjectOrPermanentTerritorialLegalEntity : Bool
  regionalLawAllowsFullTimeWork : Option Bool
  regionalLawSetsPayAndOtherPayments : Option Bool
  deriving Repr

/-- Paragraph 14 leaves the decision to authorize additional full-time
positions to regional law. A region's decision not to authorize them is not
itself a breach. Once authorized, the pay and other payments must be set. -/
def article29Paragraph14Assessment
    (facts : Article29Paragraph14Facts) : Article29Assessment :=
  if !facts.commissionIsSubjectOrPermanentTerritorialLegalEntity then
    .notApplicable
  else
    match facts.regionalLawAllowsFullTimeWork with
    | some false => .notApplicable
    | trigger =>
        article29FromFact
          (article29RequiredWhen trigger facts.regionalLawSetsPayAndOtherPayments)

theorem article29_p14_region_may_leave_additional_fulltime_work_unauthorized :
    article29Paragraph14Assessment
      { commissionIsSubjectOrPermanentTerritorialLegalEntity := true
        regionalLawAllowsFullTimeWork := some false
        regionalLawSetsPayAndOtherPayments := none } = .notApplicable := by
  rfl

theorem article29_p14_authorized_fulltime_work_requires_payment_rules :
    article29Paragraph14Assessment
      { commissionIsSubjectOrPermanentTerritorialLegalEntity := true
        regionalLawAllowsFullTimeWork := some true
        regionalLawSetsPayAndOtherPayments := some false } = .violated := by
  rfl

theorem article29_p14_unknown_regional_authorization_stays_unresolved :
    article29Paragraph14Assessment
      { commissionIsSubjectOrPermanentTerritorialLegalEntity := true
        regionalLawAllowsFullTimeWork := none
        regionalLawSetsPayAndOtherPayments := none } = .unresolved := by
  rfl

theorem article29_p14_unknown_regional_authorization_with_payment_rules_is_satisfied :
    article29Paragraph14Assessment
      { commissionIsSubjectOrPermanentTerritorialLegalEntity := true
        regionalLawAllowsFullTimeWork := none
        regionalLawSetsPayAndOtherPayments := some true } = .satisfied := by
  rfl

structure Article29Paragraph15Facts where
  worksFullTime : Bool
  commissionIsCecSubjectOrPermanentLegalEntity : Bool
  holdsOtherPublicOffice : Option Bool
  engagesInOtherPaidActivity : Option Bool
  activityIsTeachingScientificOrCreative : Option Bool
  suchActivityExclusivelyForeignFunded : Option Bool
  deriving Repr

def article29Paragraph15Assessment
    (facts : Article29Paragraph15Facts) : Article29Assessment :=
  if !facts.worksFullTime || !facts.commissionIsCecSubjectOrPermanentLegalEntity then
    .notApplicable
  else
    article29AssessmentOfRequirements
      [ article29NotFact facts.holdsOtherPublicOffice
      , article29OrFact (article29NotFact facts.engagesInOtherPaidActivity)
          (article29AndFact facts.activityIsTeachingScientificOrCreative
            (article29NotFact facts.suchActivityExclusivelyForeignFunded))
      ]

structure Article29Paragraph15_1Facts where
  worksFullTimeInCoveredCommission : Bool
  foreignNgoGovernanceMembership : Option Bool
  internationalTreatyOrLawExceptionForForeignNgo : Option Bool
  unauthorizedRemunerationOrServices : Option Bool
  foreignFundedTravelOutsideServiceTravelExceptions : Option Bool
  misuseOfOfficialResources : Option Bool
  disclosureOrMisuseOfRestrictedInformation : Option Bool
  deriving Repr

def article29Paragraph15_1aAssessment
    (facts : Article29Paragraph15_1Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else
    article29AssessmentOfAnyGround
      [article29ExceptWhen facts.foreignNgoGovernanceMembership
        facts.internationalTreatyOrLawExceptionForForeignNgo]

def article29Paragraph15_1bAssessment
    (facts : Article29Paragraph15_1Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else article29FromFact facts.unauthorizedRemunerationOrServices

def article29Paragraph15_1vAssessment
    (facts : Article29Paragraph15_1Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else article29FromFact facts.foreignFundedTravelOutsideServiceTravelExceptions

def article29Paragraph15_1gAssessment
    (facts : Article29Paragraph15_1Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else article29FromFact facts.misuseOfOfficialResources

def article29Paragraph15_1dAssessment
    (facts : Article29Paragraph15_1Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else article29FromFact facts.disclosureOrMisuseOfRestrictedInformation

def article29Paragraph15_1Assessment
    (facts : Article29Paragraph15_1Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else
    article29AssessmentOfAnyGround
      [ article29ExceptWhen facts.foreignNgoGovernanceMembership
          facts.internationalTreatyOrLawExceptionForForeignNgo
      , facts.unauthorizedRemunerationOrServices
      , facts.foreignFundedTravelOutsideServiceTravelExceptions
      , facts.misuseOfOfficialResources
      , facts.disclosureOrMisuseOfRestrictedInformation
      ]

structure Article29ProtocolGiftFacts where
  receivedInOfficialProtocolOrBusinessTrip : Option Bool
  giftIsLegallyExemptFromTransfer : Option Bool
  transferredToRelevantCommissionByAct : Option Bool
  memberRequestsBuyback : Option Bool
  buybackProcedureFollowed : Option Bool
  deriving Repr

def article29Paragraph15_1bGiftAssessment
    (facts : Article29ProtocolGiftFacts) : Article29Assessment :=
  match facts.receivedInOfficialProtocolOrBusinessTrip with
  | some false => .notApplicable
  | receiptTrigger =>
      article29AssessmentOfRequirements
        [ article29RequiredWhen receiptTrigger
            (article29RequiredWhen
              (article29NotFact facts.giftIsLegallyExemptFromTransfer)
              facts.transferredToRelevantCommissionByAct)
        , article29RequiredWhen receiptTrigger
            (article29RequiredWhen facts.memberRequestsBuyback
              (article29AndFact facts.transferredToRelevantCommissionByAct
                facts.buybackProcedureFollowed))
        ]

structure Article29Paragraph15_2Facts where
  worksInCoveredFullTimeRole : Bool
  ownsIncomeProducingSecuritiesOrEquityShare : Option Bool
  ownershipMayCauseConflictOfInterest : Option Bool
  transferredToTrustManagement : Option Bool
  deriving Repr

def article29Paragraph15_2Assessment
    (facts : Article29Paragraph15_2Facts) : Article29Assessment :=
  if !facts.worksInCoveredFullTimeRole then .notApplicable
  else
    article29AssessmentOfRequirements
      [ article29RequiredWhen
          (article29AndFact facts.ownsIncomeProducingSecuritiesOrEquityShare
            facts.ownershipMayCauseConflictOfInterest)
          facts.transferredToTrustManagement
      ]

structure Article29Paragraph15_3_4Facts where
  coveredFullTimeCecMember : Bool
  coveredFullTimeSubjectOrPermanentLegalEntityMember : Bool
  personalInterestMayCauseConflict : Option Bool
  reportedInterestInPrescribedProcedure : Option Bool
  tookPreventionOrSettlementMeasures : Option Bool
  deriving Repr

def article29Paragraph15_3Assessment
    (facts : Article29Paragraph15_3_4Facts) : Article29Assessment :=
  if !facts.coveredFullTimeCecMember then .notApplicable
  else
    article29AssessmentOfRequirements
      [ article29RequiredWhen facts.personalInterestMayCauseConflict
          facts.reportedInterestInPrescribedProcedure
      , article29RequiredWhen facts.personalInterestMayCauseConflict
          facts.tookPreventionOrSettlementMeasures
      ]

def article29Paragraph15_4Assessment
    (facts : Article29Paragraph15_3_4Facts) : Article29Assessment :=
  if !facts.coveredFullTimeSubjectOrPermanentLegalEntityMember then .notApplicable
  else
    article29AssessmentOfRequirements
      [ article29RequiredWhen facts.personalInterestMayCauseConflict
          facts.reportedInterestInPrescribedProcedure
      , article29RequiredWhen facts.personalInterestMayCauseConflict
          facts.tookPreventionOrSettlementMeasures
      ]

structure Article29Paragraph15_5Facts where
  worksFullTimeInCoveredCommission : Bool
  compliesWithAntiCorruptionAndForeignAssetRestrictions : Option Bool
  deriving Repr

def article29Paragraph15_5Assessment
    (facts : Article29Paragraph15_5Facts) : Article29Assessment :=
  if !facts.worksFullTimeInCoveredCommission then .notApplicable
  else article29FromFact facts.compliesWithAntiCorruptionAndForeignAssetRestrictions

inductive Article29SupportComparator where
  | centralCommission
  | subjectCommission
  | territorialCommission
  | otherPermanentLegalEntityCommission
  deriving BEq, DecidableEq, Repr

def article29Paragraph16HasExpressComparator
    (comparator : Article29SupportComparator) : Bool :=
  comparator != .otherPermanentLegalEntityCommission

structure Article29Paragraph16Facts where
  recipientIsCoveredFullTimeMember : Bool
  comparator : Article29SupportComparator
  stateBodyTakesMaterialAndSocialSupportMeasures : Option Bool
  levelMeetsStatutoryComparator : Option Bool
  payEstablishedByCompetentFederalOrRegionalAct : Option Bool
  deriving Repr

def article29Paragraph16Assessment
    (facts : Article29Paragraph16Facts) : Article29Assessment :=
  if !facts.recipientIsCoveredFullTimeMember then .notApplicable
  else
    article29AssessmentOfRequirements
      [ facts.stateBodyTakesMaterialAndSocialSupportMeasures
      , if article29Paragraph16HasExpressComparator facts.comparator then
          facts.levelMeetsStatutoryComparator
        else some true
      , facts.payEstablishedByCompetentFederalOrRegionalAct
      ]

structure Article29Paragraph16_1Facts where
  formerFullTimeCecOfficeHolder : Bool
  cecTermEndedAndMemberNotReappointed : Option Bool
  jobOrPensionTransitionWithinThreeMonths : Option Bool
  monthsOfRetainedPayAndSupport : Nat
  continuousServiceGapWithinThreeMonths : Option Bool
  otherPermanentLegalEntityCommissionMember : Bool
  subjectLawEstablishesEquivalentGuarantees : Option Bool
  deriving Repr

def article29Paragraph16_1Assessment
    (facts : Article29Paragraph16_1Facts) : Article29Assessment :=
  if facts.formerFullTimeCecOfficeHolder then
    article29AssessmentOfRequirements
      [ facts.cecTermEndedAndMemberNotReappointed
      , facts.jobOrPensionTransitionWithinThreeMonths
      , some (facts.monthsOfRetainedPayAndSupport ≤ 3)
      , facts.continuousServiceGapWithinThreeMonths
      ]
  else if facts.otherPermanentLegalEntityCommissionMember then
    article29FromFact facts.subjectLawEstablishesEquivalentGuarantees
  else
    .notApplicable

structure Article29Paragraph17Facts where
  additionalPaymentMade : Option Bool
  paymentWithinAllocatedBudget : Option Bool
  competentOrganizingCommissionSetsRateAndProcedure : Option Bool
  mainJobReleasedUnderCommissionSubmission : Option Bool
  mainPositionPreserved : Option Bool
  compensationForReleasedPeriodPaid : Option Bool
  deriving Repr

def article29Paragraph17Assessment
    (facts : Article29Paragraph17Facts) : Article29Assessment :=
  article29AssessmentOfRequirements
    [ article29RequiredWhen facts.additionalPaymentMade
        facts.paymentWithinAllocatedBudget
    , article29RequiredWhen facts.additionalPaymentMade
        facts.competentOrganizingCommissionSetsRateAndProcedure
    , article29RequiredWhen facts.mainJobReleasedUnderCommissionSubmission
        facts.mainPositionPreserved
    , article29RequiredWhen facts.mainJobReleasedUnderCommissionSubmission
        facts.compensationForReleasedPeriodPaid
    ]

structure Article29Paragraph17_1Facts where
  worksNotFullTime : Bool
  commissionDecisionSendsMemberOutsideCommissionLocality : Option Bool
  travelAccommodationAndAdditionalResidenceCostsCompensated : Option Bool
  statutoryTravelReimbursementRulesApplied : Option Bool
  deriving Repr

def article29Paragraph17_1Assessment
    (facts : Article29Paragraph17_1Facts) : Article29Assessment :=
  if !facts.worksNotFullTime then .notApplicable
  else
    match facts.commissionDecisionSendsMemberOutsideCommissionLocality with
    | some false => .notApplicable
    | none => .unresolved
    | some true =>
        match facts.travelAccommodationAndAdditionalResidenceCostsCompensated with
        | some false => .notApplicable
        | none => .unresolved
        | some true => article29FromFact facts.statutoryTravelReimbursementRulesApplied

structure Article29Paragraph17_2Facts where
  isSpecialCecFormedDegTerritorialCommissionMember : Bool
  registeredOutsideCommissionSubject : Option Bool
  sentToCommissionSubjectToPerformPowers : Option Bool
  travelAccommodationAndAdditionalResidenceCostsCompensated : Option Bool
  paragraph17_1RulesApplied : Option Bool
  deriving Repr

def article29Paragraph17_2Assessment
    (facts : Article29Paragraph17_2Facts) : Article29Assessment :=
  if !facts.isSpecialCecFormedDegTerritorialCommissionMember then .notApplicable
  else
    match facts.registeredOutsideCommissionSubject,
        facts.sentToCommissionSubjectToPerformPowers with
    | some false, _ => .notApplicable
    | none, _ => .unresolved
    | some true, some false => .notApplicable
    | some true, none => .unresolved
    | some true, some true =>
        match facts.travelAccommodationAndAdditionalResidenceCostsCompensated with
        | some false => .notApplicable
        | none => .unresolved
        | some true => article29FromFact facts.paragraph17_1RulesApplied

inductive Article29ProtectedOfficer where
  | ordinaryDecisiveVoteMember
  | cecDecisiveVoteMember
  | subjectCommissionChair
  deriving BEq, DecidableEq, Repr

structure Article29Paragraph18Facts where
  officer : Article29ProtectedOfficer
  regionalInvestigativeAuthorityActs : Option Bool
  regionalInvestigativeHeadConsentsToDetentionRequest : Option Bool
  subjectProsecutorConsentsToJudicialAdministrativePenalty : Option Bool
  investigativeCommitteeChairActs : Option Bool
  investigativeCommitteeChairConsentsToDetentionRequest : Option Bool
  generalProsecutorConsentsToJudicialAdministrativePenalty : Option Bool
  detentionMeasureRequested : Option Bool
  judicialAdministrativePenaltyImposed : Option Bool
  deriving Repr

def article29Paragraph18_1AuthorityApplies
    (officer : Article29ProtectedOfficer) : Bool :=
  officer == .cecDecisiveVoteMember || officer == .subjectCommissionChair

def article29Paragraph18Assessment
    (facts : Article29Paragraph18Facts) : Article29Assessment :=
  if facts.officer != .ordinaryDecisiveVoteMember then .notApplicable
  else
    article29AssessmentOfRequirements
      [ facts.regionalInvestigativeAuthorityActs
      , article29RequiredWhen facts.detentionMeasureRequested
          facts.regionalInvestigativeHeadConsentsToDetentionRequest
      , article29RequiredWhen facts.judicialAdministrativePenaltyImposed
          facts.subjectProsecutorConsentsToJudicialAdministrativePenalty
      ]

def article29Paragraph18_1Assessment
    (facts : Article29Paragraph18Facts) : Article29Assessment :=
  if !article29Paragraph18_1AuthorityApplies facts.officer then .notApplicable
  else
    article29AssessmentOfRequirements
      [ facts.investigativeCommitteeChairActs
      , article29RequiredWhen facts.detentionMeasureRequested
          facts.investigativeCommitteeChairConsentsToDetentionRequest
      , article29RequiredWhen facts.judicialAdministrativePenaltyImposed
          facts.generalProsecutorConsentsToJudicialAdministrativePenalty
      ]

structure Article29Paragraph19Facts where
  decisiveVoteMember : Bool
  advisoryVoteMember : Bool
  memberTermNotEnded : Option Bool
  campaignPeriodActive : Option Bool
  employerDismissedOnOwnInitiative : Option Bool
  employerTransferredWithoutConsent : Option Bool
  deriving Repr

def article29Paragraph19Assessment
    (facts : Article29Paragraph19Facts) : Article29Assessment :=
  article29AssessmentOfAnyGround
    [ article29AndFact (some facts.decisiveVoteMember)
        (article29AndFact facts.memberTermNotEnded
          facts.employerDismissedOnOwnInitiative)
    , article29AndFact (some facts.decisiveVoteMember)
        (article29AndFact facts.memberTermNotEnded
          facts.employerTransferredWithoutConsent)
    , article29AndFact (some facts.advisoryVoteMember)
        (article29AndFact facts.campaignPeriodActive
          facts.employerDismissedOnOwnInitiative)
    , article29AndFact (some facts.advisoryVoteMember)
        (article29AndFact facts.campaignPeriodActive
          facts.employerTransferredWithoutConsent)
    ]

structure Article29Paragraph20Facts where
  federalElection : Bool
  subjectElection : Bool
  appointmentAttempted : Option Bool
  registrationDocumentsSubmitted : Option Bool
  appointingCandidateOrAssociationMayAppoint : Option Bool
  cecAppointmentWithinOneMemberLimit : Option Bool
  subjectCommissionAppointmentWithinOneMemberLimit : Option Bool
  deriving Repr

/-- Paragraph 20 grants an appointment power. Non-exercise of that power is
not treated as breach of a duty to appoint an advisory-vote member. -/
def article29Paragraph20Assessment
    (facts : Article29Paragraph20Facts) : Article29Assessment :=
  if !facts.federalElection && !facts.subjectElection then
    .notApplicable
  else
    match facts.appointmentAttempted with
    | some false => .notApplicable
    | attempt =>
        article29AssessmentOfRequirements
          [ article29RequiredWhen attempt facts.registrationDocumentsSubmitted
          , article29RequiredWhen attempt facts.appointingCandidateOrAssociationMayAppoint
          , article29RequiredWhen attempt
              (if facts.federalElection then facts.cecAppointmentWithinOneMemberLimit else some true)
          , article29RequiredWhen attempt
              (if facts.federalElection || facts.subjectElection then
                facts.subjectCommissionAppointmentWithinOneMemberLimit
               else some true)
          ]

structure Article29Paragraph21Facts where
  appointmentAttempted : Option Bool
  subjectReferendumAppointedAndPublished : Option Bool
  initiativeGroupIsAppointer : Option Bool
  associationListAdmittedToMandateDistribution : Option Bool
  appointmentWithinRelevantSubjectCommission : Option Bool
  deriving Repr

/-- Paragraph 21 is a permission for defined actors, not a duty to appoint. -/
def article29Paragraph21Assessment
    (facts : Article29Paragraph21Facts) : Article29Assessment :=
  match facts.appointmentAttempted with
  | some false => .notApplicable
  | attempt =>
      article29AssessmentOfRequirements
        [ article29RequiredWhen attempt facts.subjectReferendumAppointedAndPublished
        , article29RequiredWhen attempt
            (article29OrFact facts.initiativeGroupIsAppointer
              facts.associationListAdmittedToMandateDistribution)
        , article29RequiredWhen attempt facts.appointmentWithinRelevantSubjectCommission
        ]

structure Article29Paragraph21_1Facts where
  foreignOrNoRussianCitizenship : Option Bool
  incapacityOrLimitedCapacity : Option Bool
  under18 : Option Bool
  senatorOrDeputy : Option Bool
  electedOfficialOrLocalAdministrationHead : Option Bool
  nonRetiredJudgeOrProsecutor : Option Bool
  convictionOrRelevantAdministrativePenalty : Option Bool
  foreignAgentOrExtremistRegisterEntry : Option Bool
  commissionApparatusEmployee : Option Bool
  candidateOrAssociationProxy : Option Bool
  militaryUnitOrInstitutionCommander : Option Bool
  deriving Repr

def article29Paragraph21_1Assessment
    (facts : Article29Paragraph21_1Facts) : Article29Assessment :=
  article29AssessmentOfAnyGround
    [ facts.foreignOrNoRussianCitizenship
    , facts.incapacityOrLimitedCapacity
    , facts.under18
    , facts.senatorOrDeputy
    , facts.electedOfficialOrLocalAdministrationHead
    , facts.nonRetiredJudgeOrProsecutor
    , facts.convictionOrRelevantAdministrativePenalty
    , facts.foreignAgentOrExtremistRegisterEntry
    , facts.commissionApparatusEmployee
    , facts.candidateOrAssociationProxy
    , facts.militaryUnitOrInstitutionCommander
    ]

structure Article29Paragraph21_2Facts where
  decisiveVoteMember : Bool
  specificallyAuthorizedByCommission : Option Bool
  administrativeProtocolDraftedUnderKoAP : Option Bool
  deriving Repr

def article29Paragraph21_2Assessment
    (facts : Article29Paragraph21_2Facts) : Article29Assessment :=
  if !facts.decisiveVoteMember then
    .notApplicable
  else
    match facts.administrativeProtocolDraftedUnderKoAP with
    | some false => .notApplicable
    | trigger =>
        article29FromFact
          (article29RequiredWhen trigger facts.specificallyAuthorizedByCommission)

structure Article29Paragraph21_3Facts where
  appointedToOnlyOneCommission : Option Bool
  appointedByOnlyOneCandidateAssociationOrInitiativeGroup : Option Bool
  deriving Repr

def article29Paragraph21_3Assessment
    (facts : Article29Paragraph21_3Facts) : Article29Assessment :=
  article29AssessmentOfRequirements
    [ facts.appointedToOnlyOneCommission
    , facts.appointedByOnlyOneCandidateAssociationOrInitiativeGroup
    ]

structure Article29Paragraph22Facts where
  advisoryVoteMemberUnderParagraph20Or21 : Bool
  draftsVotingOrResultsProtocol : Option Bool
  votesOnCommissionDecisionOrSignsIt : Option Bool
  draftsAdministrativeOffenseProtocol : Option Bool
  observationOfDecisiveVoteMembersPerformingThoseActsDenied : Option Bool
  deriving Repr

def article29Paragraph22ProhibitedActs
    (facts : Article29Paragraph22Facts) : List (String × Option Bool) :=
  [ ("22(a)", facts.draftsVotingOrResultsProtocol)
  , ("22(b)", facts.votesOnCommissionDecisionOrSignsIt)
  , ("22(v)", facts.draftsAdministrativeOffenseProtocol)
  ]

def article29Paragraph22Assessment
    (facts : Article29Paragraph22Facts) : Article29Assessment :=
  if !facts.advisoryVoteMemberUnderParagraph20Or21 then .notApplicable
  else
    article29AssessmentOfRequirements
      [ article29NotFact facts.draftsVotingOrResultsProtocol
      , article29NotFact facts.votesOnCommissionDecisionOrSignsIt
      , article29NotFact facts.draftsAdministrativeOffenseProtocol
      , article29NotFact facts.observationOfDecisiveVoteMembersPerformingThoseActsDenied
      ]

structure Article29DecisiveMemberRightsFacts where
  notifiedOfMeetingsInAdvance : Option Bool
  maySpeakProposeAndDemandVote : Option Bool
  mayAskAgendaRelatedQuestionsAndReceiveSubstantiveAnswers : Option Bool
  mayAccessAndCopyCurrentCommissionDocumentsSubjectToConfidentialityExclusions : Option Bool
  mayAccessAndCopyLowerCommissionDocumentsSubjectToSameExclusions : Option Bool
  mayVerifyVoterCountsAndBallotSorting : Option Bool
  mayAppealCommissionActionsOrInaction : Option Bool
  deriving Repr

def article29Paragraph23RightsAssessment
    (facts : Article29DecisiveMemberRightsFacts) : Article29Assessment :=
  article29AssessmentOfRequirements
    [ facts.notifiedOfMeetingsInAdvance
    , facts.maySpeakProposeAndDemandVote
    , facts.mayAskAgendaRelatedQuestionsAndReceiveSubstantiveAnswers
    , facts.mayAccessAndCopyCurrentCommissionDocumentsSubjectToConfidentialityExclusions
    , facts.mayAccessAndCopyLowerCommissionDocumentsSubjectToSameExclusions
    , facts.mayVerifyVoterCountsAndBallotSorting
    , facts.mayAppealCommissionActionsOrInaction
    ]

structure Article29AdvisoryMemberRightsFacts where
  rightsUnder23aTo23gAnd23eGranted : Option Bool
  rightToDraftProtocolGranted : Option Bool
  rightToVoteOrSignCommissionDecisionGranted : Option Bool
  rightToDraftAdministrativeOffenseProtocolGranted : Option Bool
  deriving Repr

def article29Paragraph23_1Assessment
    (facts : Article29AdvisoryMemberRightsFacts) : Article29Assessment :=
  article29AssessmentOfRequirements
    [ facts.rightsUnder23aTo23gAnd23eGranted
    , article29NotFact facts.rightToDraftProtocolGranted
    , article29NotFact facts.rightToVoteOrSignCommissionDecisionGranted
    , article29NotFact facts.rightToDraftAdministrativeOffenseProtocolGranted
    ]

structure Article29Paragraph24Facts where
  officialResultsPublished : Option Bool
  registrationRefusedCancelledOrAnnulled : Option Bool
  refusalRegistrationAppealedInCourt : Option Bool
  courtFinalDecisionUpholdsRefusal : Option Bool
  candidateOrListWithdrewEarly : Option Bool
  deriving Repr

def article29Paragraph24TerminationTrigger
    (facts : Article29Paragraph24Facts) : Option Bool :=
  article29OrFact
    (article29AndFact facts.registrationRefusedCancelledOrAnnulled
      (article29OrFact (article29NotFact facts.refusalRegistrationAppealedInCourt)
        facts.courtFinalDecisionUpholdsRefusal))
    facts.candidateOrListWithdrewEarly

def article29Paragraph24Assessment
    (facts : Article29Paragraph24Facts) : Article29Assessment :=
  match article29OrFact facts.officialResultsPublished
      (article29Paragraph24TerminationTrigger facts) with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

structure Article29Paragraph25Facts where
  advisoryMemberMandateActive : Bool
  commissionParticipatesInElectionOrReferendum : Option Bool
  statutoryRightsAppliedToThatProcess : Option Bool
  deriving Repr

def article29Paragraph25Assessment
    (facts : Article29Paragraph25Facts) : Article29Assessment :=
  if !facts.advisoryMemberMandateActive then .notApplicable
  else
    article29AssessmentOfRequirements
      [ facts.commissionParticipatesInElectionOrReferendum
      , facts.statutoryRightsAppliedToThatProcess
      ]

/-- The count is the total number of replacements after including the
current candidate/association request. Therefore the fifth replacement is
allowed and the sixth is not. -/
structure Article29Paragraph26Facts where
  replacementAttempted : Option Bool
  replacementCountAfterCurrentRequestForSameCommissionByCandidateOrAssociation : Nat
  appointingPersonOrBodyHasAuthorityToReplaceMember : Option Bool
  candidateOrAssociationReplacementRequested : Option Bool
  deriving Repr

/-- The statutory cap is five total replacements, including the current one. -/
def article29Paragraph26ReplacementAllowed (countAfterRequest : Nat) : Bool :=
  countAfterRequest ≤ 5

theorem article29_p26_fifth_replacement_is_allowed :
    article29Paragraph26ReplacementAllowed 5 = true := by
  decide

theorem article29_p26_sixth_replacement_is_not_allowed :
    article29Paragraph26ReplacementAllowed 6 = false := by
  decide

/-- Paragraph 26 grants a termination/replacement power. Its non-exercise is
not a breach; the five-replacement limit applies to candidate/association
replacement requests only. -/
def article29Paragraph26Assessment
    (facts : Article29Paragraph26Facts) : Article29Assessment :=
  match facts.replacementAttempted with
  | some false => .notApplicable
  | attempted =>
      article29AssessmentOfRequirements
        [ article29RequiredWhen attempted
            facts.appointingPersonOrBodyHasAuthorityToReplaceMember
        , article29RequiredWhen attempted
            (article29RequiredWhen facts.candidateOrAssociationReplacementRequested
              (some (article29Paragraph26ReplacementAllowed
                facts.replacementCountAfterCurrentRequestForSameCommissionByCandidateOrAssociation)))
        ]

def article29Paragraph27Status : String := "repealed"

/-! Exact day cutoffs in the two published transition notes. The 99-FZ
version applies to election relations arising from elections appointed after
15 May 2024. The 184-FZ version relevant to the Article 29 rights in paragraph
23 applies to election and referendum relations arising after 29 May 2023. -/

structure Article29CivilDate where
  year : Nat
  month : Nat
  day : Nat
  deriving BEq, DecidableEq, Repr

def article29DateAfter
    (date : Article29CivilDate) (year month day : Nat) : Bool :=
  decide (year < date.year ||
    (year = date.year &&
      (month < date.month || (month = date.month && day < date.day))))

def article29_99FZAppliesToElectionAppointment
    (appointmentDate : Article29CivilDate) : Bool :=
  article29DateAfter appointmentDate 2024 5 15

def article29_184FZAppliesToParagraph23Transition
    (appointmentDate : Article29CivilDate) : Bool :=
  article29DateAfter appointmentDate 2023 5 29

theorem article29_99fz_transition_cutoff_is_strict :
    article29_99FZAppliesToElectionAppointment
      { year := 2024, month := 5, day := 15 } = false ∧
    article29_99FZAppliesToElectionAppointment
      { year := 2024, month := 5, day := 16 } = true := by
  decide

theorem article29_184fz_p23_transition_cutoff_is_strict :
    article29_184FZAppliesToParagraph23Transition
      { year := 2023, month := 5, day := 29 } = false ∧
    article29_184FZAppliesToParagraph23Transition
      { year := 2023, month := 5, day := 30 } = true := by
  decide



/-- Stable semantic address inventory; repealed paragraphs 9 and 27 remain
historically addressable but do not receive active obligations. -/
def article29SemanticProvisionIds : List String :=
  [ "article-29/paragraph-1", "article-29/paragraph-1.a"
  , "article-29/paragraph-1.b", "article-29/paragraph-1.v"
  , "article-29/paragraph-1.g", "article-29/paragraph-1.d"
  , "article-29/paragraph-1.e", "article-29/paragraph-1.zh"
  , "article-29/paragraph-1.z", "article-29/paragraph-1.i"
  , "article-29/paragraph-1.k", "article-29/paragraph-1.l"
  , "article-29/paragraph-1.m", "article-29/paragraph-1.n"
  , "article-29/paragraph-1.o", "article-29/paragraph-2"
  , "article-29/paragraph-3", "article-29/paragraph-4"
  , "article-29/paragraph-4.1", "article-29/paragraph-5"
  , "article-29/paragraph-6", "article-29/paragraph-6.a"
  , "article-29/paragraph-6.b", "article-29/paragraph-6.1"
  , "article-29/paragraph-6.2", "article-29/paragraph-6.3"
  , "article-29/paragraph-7", "article-29/paragraph-8"
  , "article-29/paragraph-8.a", "article-29/paragraph-8.b"
  , "article-29/paragraph-8.v", "article-29/paragraph-8.g"
  , "article-29/paragraph-8.d", "article-29/paragraph-8.e"
  , "article-29/paragraph-8.zh", "article-29/paragraph-9"
  , "article-29/paragraph-10", "article-29/paragraph-11"
  , "article-29/paragraph-11.1", "article-29/paragraph-12"
  , "article-29/paragraph-13", "article-29/paragraph-14"
  , "article-29/paragraph-15", "article-29/paragraph-15.1"
  , "article-29/paragraph-15.1.a", "article-29/paragraph-15.1.b"
  , "article-29/paragraph-15.1.v", "article-29/paragraph-15.1.g"
  , "article-29/paragraph-15.1.d", "article-29/paragraph-15.2"
  , "article-29/paragraph-15.3", "article-29/paragraph-15.4"
  , "article-29/paragraph-15.5", "article-29/paragraph-16"
  , "article-29/paragraph-16.1", "article-29/paragraph-17"
  , "article-29/paragraph-17.1", "article-29/paragraph-17.2"
  , "article-29/paragraph-18", "article-29/paragraph-18.1"
  , "article-29/paragraph-19", "article-29/paragraph-20"
  , "article-29/paragraph-21", "article-29/paragraph-21.1"
  , "article-29/paragraph-21.2", "article-29/paragraph-21.3"
  , "article-29/paragraph-22", "article-29/paragraph-22.a"
  , "article-29/paragraph-22.b", "article-29/paragraph-22.v"
  , "article-29/paragraph-23", "article-29/paragraph-23.a"
  , "article-29/paragraph-23.b", "article-29/paragraph-23.v"
  , "article-29/paragraph-23.g", "article-29/paragraph-23.g1"
  , "article-29/paragraph-23.d", "article-29/paragraph-23.e"
  , "article-29/paragraph-23.1", "article-29/paragraph-24"
  , "article-29/paragraph-25", "article-29/paragraph-26"
  , "article-29/paragraph-27"
  ]

theorem article29_semantic_inventory_matches_structural_coverage :
    article29SemanticProvisionIds = RFElectionLaw.article29Coverage.expectedProvisionIds := by
  decide

theorem article29_repealed_paragraphs_have_no_current_rules :
    (RFElectionLaw.article29Coverage.provisions.filter
      (fun provision => provision.id == "article-29/paragraph-9" ||
        provision.id == "article-29/paragraph-27")).all
      (fun provision => provision.status == .repealed && provision.rules.isEmpty) = true := by
  decide

theorem article29_all_active_inventory_nodes_have_a_structural_rule :
    RFElectionLaw.article29Coverage.valid = true := by
  decide

/-! Boundary and semantic proofs. -/

theorem article29_p1_foreign_residence_permit_alone_does_not_exclude_territorial_member :
    article29Paragraph1Assessment
      { commission := .territorial
        event := .election
        isRussianCitizen := some true
        hasForeignCitizenship := some false
        hasForeignPermanentResidencePermit := some true
        declaredIncapableOrLimitedByFinalJudgment := some false
        under18 := some false
        isSenatorOrDeputy := some false
        isElectiveOfficialOrLocalAdministrationHead := some false
        isNonRetiredJudgeOrProsecutor := some false
        candidateOrElectionRepresentativeInRelevantElection := some false
        referendumInitiativeGroupMemberOrRepresentative := some false
        advisoryVoteMemberInSameEvent := some false
        candidateRelativeInRelevantElection := some false
        directlySubordinateToCandidateInRelevantElection := some false
        removedOrDissolvedWithoutNoFaultFindingWithinFiveYears := some false
        unexpungedConviction := some false
        relevantAdministrativePenaltyStillRunning := some false
        foreignAgentRegisterEntry := some false
        extremistOrTerroristRegisterEntry := some false
        candidateNominatedOrRegisteredInDifferentDistrict := some false } = .satisfied := by
  decide

theorem article29_p1_foreign_citizenship_remains_disqualifying_for_territorial_member :
    article29Paragraph1aDisqualification
      { commission := .territorial
        event := .election
        isRussianCitizen := some true
        hasForeignCitizenship := some true
        hasForeignPermanentResidencePermit := some false
        declaredIncapableOrLimitedByFinalJudgment := none
        under18 := none
        isSenatorOrDeputy := none
        isElectiveOfficialOrLocalAdministrationHead := none
        isNonRetiredJudgeOrProsecutor := none
        candidateOrElectionRepresentativeInRelevantElection := none
        referendumInitiativeGroupMemberOrRepresentative := none
        advisoryVoteMemberInSameEvent := none
        candidateRelativeInRelevantElection := none
        directlySubordinateToCandidateInRelevantElection := none
        removedOrDissolvedWithoutNoFaultFindingWithinFiveYears := none
        unexpungedConviction := none
        relevantAdministrativePenaltyStillRunning := none
        foreignAgentRegisterEntry := none
        extremistOrTerroristRegisterEntry := none
        candidateNominatedOrRegisteredInDifferentDistrict := none } = some true := by
  rfl

theorem article29_p2_different_district_exception_is_limited_to_three_commission_types :
    article29Paragraph2Exception .precinct .election (some true) = some true ∧
    article29Paragraph2Exception .territorial .election (some true) = some true ∧
    article29Paragraph2Exception .district .election (some true) = some true ∧
    article29Paragraph2Exception .subject .election (some true) = some false ∧
    article29Paragraph2Exception .territorial .referendum (some true) = some false := by
  decide

theorem article29_p3_any_managerial_power_establishes_direct_subordination :
    article29Paragraph3IsDirectSubordination
      { superiorCanHireOrDismiss := some false
        superiorCanIssueBindingOrders := some true
        superiorCanRewardAndDiscipline := some false } = some true := by
  rfl

theorem article29_p4_simultaneous_membership_on_same_event_is_prohibited :
    article29Paragraph4Assessment
      { decisiveVoteMember := true
        otherCommissionDecisiveVoteMembership := some true
        sameElectionOrReferendum := some true } = .violated ∧
    article29Paragraph4Assessment
      { decisiveVoteMember := true
        otherCommissionDecisiveVoteMembership := some true
        sameElectionOrReferendum := some false } = .satisfied := by
  decide

theorem article29_p6_resignation_lockout_has_severe_illness_exception :
    article29Paragraph6aResignationAllowed
      { writtenResignationSubmitted := some true
        daysBeforeFirstVotingDay := 10
        resultsDetermined := some false
        forcedBySevereIllnessOfMemberOrCloseRelative := some false } = some false ∧
    article29Paragraph6aResignationAllowed
      { writtenResignationSubmitted := some true
        daysBeforeFirstVotingDay := 10
        resultsDetermined := some false
        forcedBySevereIllnessOfMemberOrCloseRelative := some true } = some true := by
  decide

theorem article29_p7_lawful_composition_requires_suspension_not_termination :
    article29Paragraph7Assessment
      { oneOfGrounds1g1k1l := some true
        commissionRemainsLawfulAfterSuspension := some true
        suspendedByCommission := some true
        terminatedByAppointingAuthority := none } = .satisfied ∧
    article29Paragraph7Assessment
      { oneOfGrounds1g1k1l := some true
        commissionRemainsLawfulAfterSuspension := some false
        suspendedByCommission := none
        terminatedByAppointingAuthority := some true } = .satisfied := by
  decide

theorem article29_p8_residence_permit_only_does_not_end_territorial_member_powers :
    article29Paragraph8aTermination
      { isRussianCitizen := some true
        hasForeignCitizenship := some false
        hasForeignPermanentResidencePermit := some true
        commission := .territorial
        finalConvictionOrRelevantAdministrativeDecision := none
        finalJudgmentIncapableLimitedAbsentOrDeceased := none
        death := none
        finalJudgmentSystematicNonPerformance := none
        finalJudgmentDissolvingCommission := none
        foreignAgentRegisterEntry := none
        extremistOrTerroristRegisterEntry := none } = some false := by
  rfl

theorem article29_p10_campaign_authority_period_is_shorter_than_ordinary_period :
    article29Paragraph10AuthorityDeadlineDays true = 10 ∧
    article29Paragraph10AuthorityDeadlineDays false = 30 := by
  decide

theorem article29_p11_campaign_and_non_campaign_replacement_routes_are_distinct :
    article29Paragraph11DeadlineMet
      { campaignPeriod := true, commission := .precinct, daysSinceVacancy := 10,
        monthsSinceVacancy := 0, primaryAppointingBodyMadeAppointment := some true,
        fallbackAuthorityMadeAppointment := none, fallbackAuthorityCompetentForCommission := none,
        precinctReplacementDrawnFromReserve := none } = true ∧
    article29Paragraph11DeadlineMet
      { campaignPeriod := false, commission := .precinct, daysSinceVacancy := 100,
        monthsSinceVacancy := 3, primaryAppointingBodyMadeAppointment := some true,
        fallbackAuthorityMadeAppointment := none, fallbackAuthorityCompetentForCommission := none,
        precinctReplacementDrawnFromReserve := none } = true ∧
    article29Paragraph11DeadlineMet
      { campaignPeriod := false, commission := .territorial, daysSinceVacancy := 30,
        monthsSinceVacancy := 1, primaryAppointingBodyMadeAppointment := some true,
        fallbackAuthorityMadeAppointment := none, fallbackAuthorityCompetentForCommission := none,
        precinctReplacementDrawnFromReserve := none } = true := by
  decide

theorem article29_p12_subject_commission_chair_requires_higher_education :
    article29Paragraph12Assessment
      { role := .subjectChair, worksFullTime := some true,
        subjectCommissionChairHasHigherEducation := some false } = .violated ∧
    article29Paragraph12Assessment
      { role := .subjectChair, worksFullTime := some true,
        subjectCommissionChairHasHigherEducation := some true } = .satisfied := by
  decide

theorem article29_p15_full_time_exclusivity_allows_teaching_but_not_other_office :
    article29Paragraph15Assessment
      { worksFullTime := true, commissionIsCecSubjectOrPermanentLegalEntity := true,
        holdsOtherPublicOffice := some false, engagesInOtherPaidActivity := some true,
        activityIsTeachingScientificOrCreative := some true,
        suchActivityExclusivelyForeignFunded := some false } = .satisfied ∧
    article29Paragraph15Assessment
      { worksFullTime := true, commissionIsCecSubjectOrPermanentLegalEntity := true,
        holdsOtherPublicOffice := some true, engagesInOtherPaidActivity := some false,
        activityIsTeachingScientificOrCreative := some false,
        suchActivityExclusivelyForeignFunded := some false } = .violated := by
  decide

theorem article29_p19_protects_decisive_member_until_term_end :
    article29Paragraph19Assessment
      { decisiveVoteMember := true, advisoryVoteMember := false,
        memberTermNotEnded := some true, campaignPeriodActive := some false,
        employerDismissedOnOwnInitiative := some true,
        employerTransferredWithoutConsent := some false } = .violated := by
  decide

theorem article29_p21_3_one_commission_and_one_appointer_are_both_required :
    article29Paragraph21_3Assessment
      { appointedToOnlyOneCommission := some true
        appointedByOnlyOneCandidateAssociationOrInitiativeGroup := some true } = .satisfied ∧
    article29Paragraph21_3Assessment
      { appointedToOnlyOneCommission := some false
        appointedByOnlyOneCandidateAssociationOrInitiativeGroup := some true } = .violated := by
  decide

theorem article29_p22_prohibited_acts_do_not_remove_observation_right :
    article29Paragraph22Assessment
      { advisoryVoteMemberUnderParagraph20Or21 := true
        draftsVotingOrResultsProtocol := some true
        votesOnCommissionDecisionOrSignsIt := some false
        draftsAdministrativeOffenseProtocol := some false
        observationOfDecisiveVoteMembersPerformingThoseActsDenied := some false } = .violated ∧
    article29Paragraph22Assessment
      { advisoryVoteMemberUnderParagraph20Or21 := true
        draftsVotingOrResultsProtocol := some false
        votesOnCommissionDecisionOrSignsIt := some false
        draftsAdministrativeOffenseProtocol := some false
        observationOfDecisiveVoteMembersPerformingThoseActsDenied := some false } = .satisfied ∧
    article29Paragraph22Assessment
      { advisoryVoteMemberUnderParagraph20Or21 := true
        draftsVotingOrResultsProtocol := some false
        votesOnCommissionDecisionOrSignsIt := some false
        draftsAdministrativeOffenseProtocol := some false
        observationOfDecisiveVoteMembersPerformingThoseActsDenied := some true } = .violated := by
  decide

theorem article29_p26_replacement_limit_is_five :
    article29Paragraph26ReplacementAllowed 5 = true ∧
    article29Paragraph26ReplacementAllowed 6 = false := by
  decide



/-! Permissions remain permissions: the non-use of an optional appointment,
replacement or reimbursement power is not modelled as a breach of duty. -/

theorem article29_p17_1_optional_reimbursement_is_not_a_duty :
    article29Paragraph17_1Assessment
      { worksNotFullTime := true
        commissionDecisionSendsMemberOutsideCommissionLocality := some true
        travelAccommodationAndAdditionalResidenceCostsCompensated := some false
        statutoryTravelReimbursementRulesApplied := none } = .notApplicable := by
  rfl

theorem article29_p17_2_optional_deg_reimbursement_is_not_a_duty :
    article29Paragraph17_2Assessment
      { isSpecialCecFormedDegTerritorialCommissionMember := true
        registeredOutsideCommissionSubject := some true
        sentToCommissionSubjectToPerformPowers := some true
        travelAccommodationAndAdditionalResidenceCostsCompensated := some false
        paragraph17_1RulesApplied := none } = .notApplicable := by
  rfl

theorem article29_p20_not_appointing_an_advisory_member_is_not_a_breach :
    article29Paragraph20Assessment
      { federalElection := true
        subjectElection := false
        appointmentAttempted := some false
        registrationDocumentsSubmitted := none
        appointingCandidateOrAssociationMayAppoint := none
        cecAppointmentWithinOneMemberLimit := none
        subjectCommissionAppointmentWithinOneMemberLimit := none } = .notApplicable := by
  rfl

theorem article29_p20_federal_advisory_appointment_checks_both_one_member_limits :
    article29Paragraph20Assessment
      { federalElection := true
        subjectElection := false
        appointmentAttempted := some true
        registrationDocumentsSubmitted := some true
        appointingCandidateOrAssociationMayAppoint := some true
        cecAppointmentWithinOneMemberLimit := some true
        subjectCommissionAppointmentWithinOneMemberLimit := some false } = .violated := by
  decide

theorem article29_p21_not_appointing_a_referendum_member_is_not_a_breach :
    article29Paragraph21Assessment
      { appointmentAttempted := some false
        subjectReferendumAppointedAndPublished := none
        initiativeGroupIsAppointer := none
        associationListAdmittedToMandateDistribution := none
        appointmentWithinRelevantSubjectCommission := none } = .notApplicable := by
  rfl

theorem article29_p21_referendum_appointment_requires_a_qualified_appointer :
    article29Paragraph21Assessment
      { appointmentAttempted := some true
        subjectReferendumAppointedAndPublished := some true
        initiativeGroupIsAppointer := some false
        associationListAdmittedToMandateDistribution := some false
        appointmentWithinRelevantSubjectCommission := some true } = .violated := by
  decide

theorem article29_p26_not_replacing_an_advisory_member_is_not_a_breach :
    article29Paragraph26Assessment
      { replacementAttempted := some false
        replacementCountAfterCurrentRequestForSameCommissionByCandidateOrAssociation := 0
        appointingPersonOrBodyHasAuthorityToReplaceMember := none
        candidateOrAssociationReplacementRequested := none } = .notApplicable := by
  rfl

theorem article29_p26_unknown_replacement_action_stays_unresolved :
    article29Paragraph26Assessment
      { replacementAttempted := none
        replacementCountAfterCurrentRequestForSameCommissionByCandidateOrAssociation := 0
        appointingPersonOrBodyHasAuthorityToReplaceMember := none
        candidateOrAssociationReplacementRequested := none } = .unresolved := by
  rfl

theorem article29_p26_unknown_replacement_attempt_with_all_conditions_met_is_satisfied :
    article29Paragraph26Assessment
      { replacementAttempted := none
        replacementCountAfterCurrentRequestForSameCommissionByCandidateOrAssociation := 5
        appointingPersonOrBodyHasAuthorityToReplaceMember := some true
        candidateOrAssociationReplacementRequested := some true } = .satisfied := by
  rfl

theorem article29_p26_candidate_replacement_exceeds_limit :
    article29Paragraph26Assessment
      { replacementAttempted := some true
        replacementCountAfterCurrentRequestForSameCommissionByCandidateOrAssociation := 6
        appointingPersonOrBodyHasAuthorityToReplaceMember := some true
        candidateOrAssociationReplacementRequested := some true } = .violated := by
  decide

theorem article29_p18_and_p18_1_use_distinct_investigative_authorities :
    let facts : Article29Paragraph18Facts :=
      { officer := .cecDecisiveVoteMember
        regionalInvestigativeAuthorityActs := none
        regionalInvestigativeHeadConsentsToDetentionRequest := none
        subjectProsecutorConsentsToJudicialAdministrativePenalty := none
        investigativeCommitteeChairActs := some true
        investigativeCommitteeChairConsentsToDetentionRequest := none
        generalProsecutorConsentsToJudicialAdministrativePenalty := none
        detentionMeasureRequested := some false
        judicialAdministrativePenaltyImposed := some false }
    article29Paragraph18Assessment facts = .notApplicable ∧
    article29Paragraph18_1Assessment facts = .satisfied := by
  decide



theorem article29_p11_fallback_requires_the_competent_authority :
    article29Paragraph11Assessment
      { campaignPeriod := false
        commission := .precinct
        daysSinceVacancy := 100
        monthsSinceVacancy := 4
        primaryAppointingBodyMadeAppointment := some false
        fallbackAuthorityMadeAppointment := some true
        fallbackAuthorityCompetentForCommission := some false
        precinctReplacementDrawnFromReserve := some true } = .violated := by
  decide

theorem article29_p16_other_permanent_commission_has_no_unstated_comparator :
    article29Paragraph16Assessment
      { recipientIsCoveredFullTimeMember := true
        comparator := .otherPermanentLegalEntityCommission
        stateBodyTakesMaterialAndSocialSupportMeasures := some true
        levelMeetsStatutoryComparator := none
        payEstablishedByCompetentFederalOrRegionalAct := some true } = .satisfied ∧
    article29Paragraph16Assessment
      { recipientIsCoveredFullTimeMember := true
        comparator := .territorialCommission
        stateBodyTakesMaterialAndSocialSupportMeasures := some true
        levelMeetsStatutoryComparator := some false
        payEstablishedByCompetentFederalOrRegionalAct := some true } = .violated := by
  decide

theorem article29_p16_1_other_permanent_commission_guarantees_are_regional :
    article29Paragraph16_1Assessment
      { formerFullTimeCecOfficeHolder := false
        cecTermEndedAndMemberNotReappointed := none
        jobOrPensionTransitionWithinThreeMonths := none
        monthsOfRetainedPayAndSupport := 0
        continuousServiceGapWithinThreeMonths := none
        otherPermanentLegalEntityCommissionMember := true
        subjectLawEstablishesEquivalentGuarantees := some true } = .satisfied := by
  rfl

e
/-! Unknown event evidence remains unresolved across optional Article 29
powers and conditional safeguards. These examples prevent missing records
from being interpreted as confirmed non-occurrence. -/

theorem article29_p4_1_unknown_court_representation_stays_unresolved :
    article29Paragraph4_1Assessment
      { representsOwnCommission := none
        hasPowerOfAttorneyFromOtherCommission := none
        courtRepresentationAttempted := none } = .unresolved := by
  rfl

theorem article29_p4_1_unknown_representation_with_known_authority_is_satisfied :
    article29Paragraph4_1Assessment
      { representsOwnCommission := some true
        hasPowerOfAttorneyFromOtherCommission := none
        courtRepresentationAttempted := none } = .satisfied := by
  rfl

theorem article29_p6a_unknown_resignation_submission_stays_unresolved :
    article29Paragraph6aAssessment
      { writtenResignationSubmitted := none
        daysBeforeFirstVotingDay := 10
        resultsDetermined := none
        forcedBySevereIllnessOfMemberOrCloseRelative := none } = .unresolved := by
  rfl

theorem article29_p6a_unknown_resignation_submission_outside_blackout_is_satisfied :
    article29Paragraph6aAssessment
      { writtenResignationSubmitted := none
        daysBeforeFirstVotingDay := 11
        resultsDetermined := none
        forcedBySevereIllnessOfMemberOrCloseRelative := none } = .satisfied := by
  rfl

theorem article29_p6a_unknown_submission_with_known_severe_illness_is_satisfied :
    article29Paragraph6aAssessment
      { writtenResignationSubmitted := none
        daysBeforeFirstVotingDay := 10
        resultsDetermined := some false
        forcedBySevereIllnessOfMemberOrCloseRelative := some true } = .satisfied := by
  rfl

theorem article29_p6a_unknown_results_status_stays_unresolved :
    article29Paragraph6aAssessment
      { writtenResignationSubmitted := some true
        daysBeforeFirstVotingDay := 10
        resultsDetermined := none
        forcedBySevereIllnessOfMemberOrCloseRelative := some false } = .unresolved := by
  rfl

theorem article29_p6a_severe_illness_exception_overrides_unknown_results_status :
    article29Paragraph6aAssessment
      { writtenResignationSubmitted := some true
        daysBeforeFirstVotingDay := 10
        resultsDetermined := none
        forcedBySevereIllnessOfMemberOrCloseRelative := some true } = .satisfied := by
  rfl

theorem article29_p13_unknown_fulltime_choice_stays_unresolved :
    article29Paragraph13Assessment
      { isOtherCecDecisiveVoteMember := true
        optsForFullTimeWork := none } = .unresolved := by
  rfl

theorem article29_p15_1b_unknown_gift_receipt_stays_unresolved :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := none
        giftIsLegallyExemptFromTransfer := none
        transferredToRelevantCommissionByAct := none
        memberRequestsBuyback := none
        buybackProcedureFollowed := none } = .unresolved := by
  rfl

theorem article29_p15_1b_unknown_gift_receipt_with_all_conditions_met_is_satisfied :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := none
        giftIsLegallyExemptFromTransfer := some true
        transferredToRelevantCommissionByAct := none
        memberRequestsBuyback := some false
        buybackProcedureFollowed := none } = .satisfied := by
  rfl

theorem article29_p15_1b_unknown_buyback_request_stays_unresolved :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := some true
        giftIsLegallyExemptFromTransfer := some true
        transferredToRelevantCommissionByAct := none
        memberRequestsBuyback := none
        buybackProcedureFollowed := none } = .unresolved := by
  rfl

theorem article29_p15_1b_buyback_requires_prior_transfer_to_commission :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := some true
        giftIsLegallyExemptFromTransfer := some true
        transferredToRelevantCommissionByAct := some false
        memberRequestsBuyback := some true
        buybackProcedureFollowed := some true } = .violated := by
  rfl

theorem article29_p15_1b_unknown_transfer_for_requested_buyback_stays_unresolved :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := some true
        giftIsLegallyExemptFromTransfer := some true
        transferredToRelevantCommissionByAct := none
        memberRequestsBuyback := some true
        buybackProcedureFollowed := some true } = .unresolved := by
  rfl

theorem article29_p15_1b_no_buyback_request_does_not_require_transfer_record :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := some true
        giftIsLegallyExemptFromTransfer := some true
        transferredToRelevantCommissionByAct := none
        memberRequestsBuyback := some false
        buybackProcedureFollowed := none } = .satisfied := by
  rfl

theorem article29_p15_1b_completed_transfer_satisfies_unknown_exemption_status :
    article29Paragraph15_1bGiftAssessment
      { receivedInOfficialProtocolOrBusinessTrip := some true
        giftIsLegallyExemptFromTransfer := none
        transferredToRelevantCommissionByAct := some true
        memberRequestsBuyback := some false
        buybackProcedureFollowed := none } = .satisfied := by
  rfl

theorem article29_p17_unknown_additional_payment_stays_unresolved :
    article29Paragraph17Assessment
      { additionalPaymentMade := none
        paymentWithinAllocatedBudget := none
        competentOrganizingCommissionSetsRateAndProcedure := none
        mainJobReleasedUnderCommissionSubmission := some false
        mainPositionPreserved := none
        compensationForReleasedPeriodPaid := none } = .unresolved := by
  rfl

theorem article29_p17_unknown_additional_payment_with_compliant_conditions_is_satisfied :
    article29Paragraph17Assessment
      { additionalPaymentMade := none
        paymentWithinAllocatedBudget := some true
        competentOrganizingCommissionSetsRateAndProcedure := some true
        mainJobReleasedUnderCommissionSubmission := some false
        mainPositionPreserved := none
        compensationForReleasedPeriodPaid := none } = .satisfied := by
  rfl

theorem article29_p17_unknown_main_job_release_stays_unresolved :
    article29Paragraph17Assessment
      { additionalPaymentMade := some false
        paymentWithinAllocatedBudget := none
        competentOrganizingCommissionSetsRateAndProcedure := none
        mainJobReleasedUnderCommissionSubmission := none
        mainPositionPreserved := none
        compensationForReleasedPeriodPaid := none } = .unresolved := by
  rfl

theorem article29_p18_unknown_detention_request_stays_unresolved :
    article29Paragraph18Assessment
      { officer := .ordinaryDecisiveVoteMember
        regionalInvestigativeAuthorityActs := some true
        regionalInvestigativeHeadConsentsToDetentionRequest := none
        subjectProsecutorConsentsToJudicialAdministrativePenalty := some true
        investigativeCommitteeChairActs := some true
        investigativeCommitteeChairConsentsToDetentionRequest := some true
        generalProsecutorConsentsToJudicialAdministrativePenalty := some true
        detentionMeasureRequested := none
        judicialAdministrativePenaltyImposed := some false } = .unresolved := by
  rfl

theorem article29_p18_unknown_detention_request_with_consent_is_satisfied :
    article29Paragraph18Assessment
      { officer := .ordinaryDecisiveVoteMember
        regionalInvestigativeAuthorityActs := some true
        regionalInvestigativeHeadConsentsToDetentionRequest := some true
        subjectProsecutorConsentsToJudicialAdministrativePenalty := some true
        investigativeCommitteeChairActs := some true
        investigativeCommitteeChairConsentsToDetentionRequest := some true
        generalProsecutorConsentsToJudicialAdministrativePenalty := some true
        detentionMeasureRequested := none
        judicialAdministrativePenaltyImposed := some false } = .satisfied := by
  rfl

theorem article29_p18_unknown_judicial_penalty_stays_unresolved :
    article29Paragraph18Assessment
      { officer := .ordinaryDecisiveVoteMember
        regionalInvestigativeAuthorityActs := some true
        regionalInvestigativeHeadConsentsToDetentionRequest := some true
        subjectProsecutorConsentsToJudicialAdministrativePenalty := none
        investigativeCommitteeChairActs := some true
        investigativeCommitteeChairConsentsToDetentionRequest := some true
        generalProsecutorConsentsToJudicialAdministrativePenalty := some true
        detentionMeasureRequested := some false
        judicialAdministrativePenaltyImposed := none } = .unresolved := by
  rfl

theorem article29_p18_unknown_judicial_penalty_with_consent_is_satisfied :
    article29Paragraph18Assessment
      { officer := .ordinaryDecisiveVoteMember
        regionalInvestigativeAuthorityActs := some true
        regionalInvestigativeHeadConsentsToDetentionRequest := some true
        subjectProsecutorConsentsToJudicialAdministrativePenalty := some true
        investigativeCommitteeChairActs := some true
        investigativeCommitteeChairConsentsToDetentionRequest := some true
        generalProsecutorConsentsToJudicialAdministrativePenalty := some true
        detentionMeasureRequested := some false
        judicialAdministrativePenaltyImposed := none } = .satisfied := by
  rfl

theorem article29_p20_unknown_appointment_attempt_stays_unresolved :
    article29Paragraph20Assessment
      { federalElection := true
        subjectElection := false
        appointmentAttempted := none
        registrationDocumentsSubmitted := none
        appointingCandidateOrAssociationMayAppoint := none
        cecAppointmentWithinOneMemberLimit := none
        subjectCommissionAppointmentWithinOneMemberLimit := none } = .unresolved := by
  rfl

theorem article29_p20_unknown_appointment_attempt_with_all_conditions_met_is_satisfied :
    article29Paragraph20Assessment
      { federalElection := true
        subjectElection := false
        appointmentAttempted := none
        registrationDocumentsSubmitted := some true
        appointingCandidateOrAssociationMayAppoint := some true
        cecAppointmentWithinOneMemberLimit := some true
        subjectCommissionAppointmentWithinOneMemberLimit := some true } = .satisfied := by
  rfl

theorem article29_p21_unknown_appointment_attempt_stays_unresolved :
    article29Paragraph21Assessment
      { appointmentAttempted := none
        subjectReferendumAppointedAndPublished := none
        initiativeGroupIsAppointer := none
        associationListAdmittedToMandateDistribution := none
        appointmentWithinRelevantSubjectCommission := none } = .unresolved := by
  rfl

theorem article29_p21_unknown_appointment_attempt_with_all_conditions_met_is_satisfied :
    article29Paragraph21Assessment
      { appointmentAttempted := none
        subjectReferendumAppointedAndPublished := some true
        initiativeGroupIsAppointer := some true
        associationListAdmittedToMandateDistribution := some false
        appointmentWithinRelevantSubjectCommission := some true } = .satisfied := by
  rfl

theorem article29_p21_2_unknown_protocol_drafting_stays_unresolved :
    article29Paragraph21_2Assessment
      { decisiveVoteMember := true
        specificallyAuthorizedByCommission := none
        administrativeProtocolDraftedUnderKoAP := none } = .unresolved := by
  rfl

theorem article29_p21_2_unknown_protocol_drafting_with_authorization_is_satisfied :
    article29Paragraph21_2Assessment
      { decisiveVoteMember := true
        specificallyAuthorizedByCommission := some true
        administrativeProtocolDraftedUnderKoAP := none } = .satisfied := by
  rfl

theorem article29_p24_unknown_refusal_appeal_stays_unresolved :
    article29Paragraph24Assessment
      { officialResultsPublished := some false
        registrationRefusedCancelledOrAnnulled := some true
        refusalRegistrationAppealedInCourt := none
        courtFinalDecisionUpholdsRefusal := none
        candidateOrListWithdrewEarly := some false } = .unresolved := by
  rfl

theorem article29_p24_unknown_early_withdrawal_stays_unresolved :
    article29Paragraph24Assessment
      { officialResultsPublished := some false
        registrationRefusedCancelledOrAnnulled := some false
        refusalRegistrationAppealedInCourt := none
        courtFinalDecisionUpholdsRefusal := none
        candidateOrListWithdrewEarly := none } = .unresolved := by
  rfl

end RFElectionLaw.Article29Semantics
