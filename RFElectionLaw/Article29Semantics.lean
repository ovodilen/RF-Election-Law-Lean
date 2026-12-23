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
def article29RequiredWhen (trigger requirement : Option Bool) : Option Bool :=
  match trigger with
  | some false => some true
  | some true => requirement
  | none => none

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
  superiorCanRewardOrDiscipline : Option Bool
  deriving Repr

/-- Paragraph 3 is an alternative test: any one of the listed managerial
powers is enough to constitute immediate subordination. -/
def article29Paragraph3IsDirectSubordination
    (facts : Article29SubordinationFacts) : Option Bool :=
  article29OrFact facts.superiorCanHireOrDismiss
    (article29OrFact facts.superiorCanIssueBindingOrders
      facts.superiorCanRewardOrDiscipline)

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
  representsOwnCommission : Bool
  hasPowerOfAttorneyFromOtherCommission : Option Bool
  courtRepresentationAttempted : Bool
  deriving Repr

def article29Paragraph4_1Assessment
    (facts : Article29CourtRepresentationFacts) : Article29Assessment :=
  if !facts.courtRepresentationAttempted then .notApplicable
  else if facts.representsOwnCommission then .satisfied
  else article29FromFact facts.hasPowerOfAttorneyFromOtherCommission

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
  writtenResignationSubmitted : Bool
  daysBeforeFirstVotingDay : Nat
  resultsDetermined : Bool
  forcedBySevereIllnessOfMemberOrCloseRelative : Option Bool
  deriving Repr

/-- The resignation blackout starts ten days before the first voting day and
continues until the organizer determines results. Severe illness or a
persistent health disorder of the member or a close relative is an exception. -/
def article29Paragraph6aResignationAllowed
    (facts : Article29ResignationFacts) : Option Bool :=
  if !facts.writtenResignationSubmitted then some true
  else if facts.resultsDetermined || facts.daysBeforeFirstVotingDay > 10 then some true
  else
    match facts.forcedBySevereIllnessOfMemberOrCloseRelative with
    | some true => some true
    | some false => some false
    | none => none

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
  decisionByAppointingAuthority : Option Bool
  deriving Repr

def article29Paragraph6_2Assessment
    (facts : Article29Paragraph6_2Facts) : Article29Assessment :=
  article29AssessmentOfRequirements
    [ article29OrFact facts.motivatedPartyRepresentationUnderArticle22_3_3
        facts.motivatedCecRepresentationUnderArticle23_9_1
    , facts.decisionByAppointingAuthority
    ]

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

end RFElectionLaw.Article29Semantics
