import RFElectionLaw.Semantics.Core

/-!
# Proof-backed model faults

This layer separates a computed model signal from a proof that a model property
fails. Contradiction, gap, and dead-rule witnesses carry the exact objects and
hypotheses needed to derive the corresponding negative theorem.

Dead-rule checks and audit reports are relative to a supplied finite sample.
They are not claims about cases omitted from that sample.
-/

namespace RFElectionLaw.Semantics

namespace Law

/-- No two rules applicable to an in-domain case may yield clashing outcomes. -/
def Consistent (law : Law Case Outcome) : Prop :=
  ∀ case, law.domain case = true →
    ∀ left, left ∈ law.rules → left.covers case = true →
      ∀ right, right ∈ law.rules → right.covers case = true →
        law.clashes (left.yields case) (right.yields case) = false

/-- Every in-domain case must be covered by at least one rule. -/
def Complete (law : Law Case Outcome) : Prop :=
  ∀ case, law.domain case = true →
    ∃ rule, rule ∈ law.rules ∧ rule.covers case = true

/-- Every rule must apply to at least one in-domain case in the supplied sample. -/
def LiveOn (law : Law Case Outcome) (sample : List Case) : Prop :=
  ∀ rule, rule ∈ law.rules →
    ∃ case, case ∈ sample ∧
      law.domain case = true ∧ rule.covers case = true

end Law

/-- A concrete pair of applicable provisions whose outcomes are incompatible. -/
structure ContradictionWitness {Case Outcome : Type}
    (law : Law Case Outcome) where
  case : Case
  inDomain : law.domain case = true
  left : Rule Case Outcome
  leftInRules : left ∈ law.rules
  leftApplies : left.covers case = true
  right : Rule Case Outcome
  rightInRules : right ∈ law.rules
  rightApplies : right.covers case = true
  clashes : law.clashes (left.yields case) (right.yields case) = true

theorem ContradictionWitness.not_consistent
    {Case Outcome : Type} {law : Law Case Outcome}
    (witness : ContradictionWitness law) :
    ¬ Law.Consistent law := by
  intro hConsistent
  have hNoClash :=
    hConsistent witness.case witness.inDomain
      witness.left witness.leftInRules witness.leftApplies
      witness.right witness.rightInRules witness.rightApplies
  rw [witness.clashes] at hNoClash
  cases hNoClash

/-- An in-domain case for which every rule explicitly fails to apply. -/
structure GapWitness {Case Outcome : Type}
    (law : Law Case Outcome) where
  case : Case
  inDomain : law.domain case = true
  noApplicableRule :
    ∀ rule, rule ∈ law.rules → rule.covers case = false

theorem GapWitness.not_complete
    {Case Outcome : Type} {law : Law Case Outcome}
    (witness : GapWitness law) :
    ¬ Law.Complete law := by
  intro hComplete
  obtain ⟨rule, hRule, hApplies⟩ :=
    hComplete witness.case witness.inDomain
  have hDoesNotApply := witness.noApplicableRule rule hRule
  rw [hApplies] at hDoesNotApply
  cases hDoesNotApply

/-- A rule that has no application in any in-domain case of a supplied sample. -/
structure DeadRuleWitness {Case Outcome : Type}
    (law : Law Case Outcome) (sample : List Case) where
  rule : Rule Case Outcome
  ruleInRules : rule ∈ law.rules
  noApplication :
    ∀ case, case ∈ sample → law.domain case = true →
      rule.covers case = false

theorem DeadRuleWitness.not_live_on
    {Case Outcome : Type} {law : Law Case Outcome}
    {sample : List Case}
    (witness : DeadRuleWitness law sample) :
    ¬ Law.LiveOn law sample := by
  intro hLive
  obtain ⟨case, hCase, hDomain, hApplies⟩ :=
    hLive witness.rule witness.ruleInRules
  have hDoesNotApply := witness.noApplication case hCase hDomain
  rw [hApplies] at hDoesNotApply
  cases hDoesNotApply

/-- An executable signal found by inspecting a finite sample. -/
inductive ModelSignal (Case : Type) where
  | uncoveredCase (case : Case)
  | conflictingRules (case : Case) (provisions : List (String × String))
  | deadRule (provisionId : String)
  deriving DecidableEq, Repr

namespace Law

/-- Report gaps, incompatible applicable rules, and rules dead on this sample. -/
def auditOn (law : Law Case Outcome) (sample : List Case) :
    List (ModelSignal Case) :=
  let gaps := (law.uncoveredCases sample).map ModelSignal.uncoveredCase
  let conflicts := sample.filterMap fun case =>
    let pairs := (law.evaluate case).conflictingProvisions
    if law.domain case && !pairs.isEmpty then
      some (ModelSignal.conflictingRules case pairs)
    else
      none
  let dead := (law.deadRuleIdsOn sample).map ModelSignal.deadRule
  gaps ++ conflicts ++ dead

end Law

/-- A duty is met when its explicit feasibility predicate holds for the case. -/
structure Duty (Case : Type) where
  applies : Case → Bool
  canBeMet : Case → Bool

namespace Duty

def Meetable (duty : Duty Case) : Prop :=
  ∀ case, duty.applies case = true → duty.canBeMet case = true

end Duty

/-- Concrete evidence that an applicable duty cannot be met. -/
structure UnmeetableDutyWitness {Case : Type} (duty : Duty Case) where
  case : Case
  applies : duty.applies case = true
  impossible : duty.canBeMet case = false

theorem UnmeetableDutyWitness.not_meetable
    {Case : Type} {duty : Duty Case}
    (witness : UnmeetableDutyWitness duty) :
    ¬ Duty.Meetable duty := by
  intro hMeetable
  have hCanBeMet := hMeetable witness.case witness.applies
  rw [witness.impossible] at hCanBeMet
  cases hCanBeMet

/-- A recursive legal definition evaluated against an interpretation of its terms. -/
structure DefinitionSystem (Term Meaning : Type) where
  rhs : Term → (Term → Meaning) → Meaning

namespace DefinitionSystem

def Satisfies {Term Meaning : Type}
    (system : DefinitionSystem Term Meaning)
    (interpretation : Term → Meaning) : Prop :=
  ∀ term, interpretation term = system.rhs term interpretation

/-- At least one interpretation satisfies every definition. -/
def HasModel {Term Meaning : Type}
    (system : DefinitionSystem Term Meaning) : Prop :=
  ∃ interpretation, Satisfies system interpretation

/-- A definition system is determined only when it has a model and all
satisfying interpretations assign every term identically. -/
def Determined {Term Meaning : Type}
    (system : DefinitionSystem Term Meaning) : Prop :=
  HasModel system ∧
    ∀ left right,
      Satisfies system left →
      Satisfies system right →
      ∀ term, left term = right term

end DefinitionSystem

/-- Evidence of two different meanings consistent with the same definitions. -/
structure AmbiguousDefinitionWitness {Term Meaning : Type}
    (system : DefinitionSystem Term Meaning) where
  left : Term → Meaning
  right : Term → Meaning
  leftSatisfies : DefinitionSystem.Satisfies system left
  rightSatisfies : DefinitionSystem.Satisfies system right
  term : Term
  differ : left term ≠ right term

theorem AmbiguousDefinitionWitness.not_determined
    {Term Meaning : Type} {system : DefinitionSystem Term Meaning}
    (witness : AmbiguousDefinitionWitness system) :
    ¬ DefinitionSystem.Determined system := by
  intro hDetermined
  have hSame := hDetermined.2 witness.left witness.right
    witness.leftSatisfies witness.rightSatisfies witness.term
  exact witness.differ hSame

end RFElectionLaw.Semantics
