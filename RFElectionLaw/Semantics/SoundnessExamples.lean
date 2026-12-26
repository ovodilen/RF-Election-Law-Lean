import RFElectionLaw.Semantics.Soundness

/-!
Executable examples for the soundness and fault-witness layer.
These are deliberately tiny finite models; they test the kernel, not a claim
that the example rules are provisions of Russian law.
-/

namespace RFElectionLaw.Semantics.SoundnessExamples

open RFElectionLaw.Semantics

inductive ExampleCase where
  | included
  | gap
  | outside
  deriving BEq, DecidableEq, Repr

inductive ExampleOutcome where
  | mayAct
  | mustNotAct
  deriving BEq, DecidableEq, Repr

def exampleClashes : ExampleOutcome → ExampleOutcome → Bool
  | .mayAct, .mustNotAct => true
  | .mustNotAct, .mayAct => true
  | _, _ => false

def permissionRule : Rule ExampleCase ExampleOutcome :=
  {
    provisionId := "example:permission"
    quote := "example permission"
    covers := fun case => case == .included
    yields := fun _ => .mayAct
  }

def prohibitionRule : Rule ExampleCase ExampleOutcome :=
  {
    provisionId := "example:prohibition"
    quote := "example prohibition"
    covers := fun case => case == .included
    yields := fun _ => .mustNotAct
  }

def conflictingLaw : Law ExampleCase ExampleOutcome :=
  {
    domain := fun case => case != .outside
    rules := [permissionRule, prohibitionRule]
    clashes := exampleClashes
  }

def conflictingWitness : ContradictionWitness conflictingLaw :=
  {
    case := .included
    inDomain := rfl
    left := permissionRule
    leftInRules := by simp [conflictingLaw]
    leftApplies := rfl
    right := prohibitionRule
    rightInRules := by simp [conflictingLaw]
    rightApplies := rfl
    clashes := rfl
  }

theorem contradiction_witness_proves_inconsistency :
    ¬ Law.Consistent conflictingLaw :=
  conflictingWitness.not_consistent

theorem finite_audit_reports_conflict :
    conflictingLaw.auditOn [.included] =
      [.conflictingRules .included
        [("example:permission", "example:prohibition")]] := by
  decide

def incompleteLaw : Law ExampleCase ExampleOutcome :=
  {
    domain := fun case => case != .outside
    rules := [permissionRule]
    clashes := exampleClashes
  }

def gapWitness : GapWitness incompleteLaw :=
  {
    case := .gap
    inDomain := rfl
    noApplicableRule := by
      intro rule hRule
      simp [incompleteLaw] at hRule
      subst rule
      rfl
  }

theorem gap_witness_proves_incompleteness :
    ¬ Law.Complete incompleteLaw :=
  gapWitness.not_complete

theorem finite_audit_reports_gap :
    incompleteLaw.auditOn [.included, .gap] =
      [.uncoveredCase .gap] := by
  decide

def onlyGapRule : Rule ExampleCase ExampleOutcome :=
  {
    provisionId := "example:gap-only"
    quote := "example rule for a different case"
    covers := fun case => case == .gap
    yields := fun _ => .mayAct
  }

def deadRuleLaw : Law ExampleCase ExampleOutcome :=
  {
    domain := fun case => case != .outside
    rules := [onlyGapRule]
    clashes := exampleClashes
  }

def deadRuleWitness : DeadRuleWitness deadRuleLaw [.included] :=
  {
    rule := onlyGapRule
    ruleInRules := by simp [deadRuleLaw]
    noApplication := by
      intro case hCase hDomain
      simp at hCase
      subst case
      rfl
  }

theorem dead_rule_witness_is_sample_relative :
    ¬ Law.LiveOn deadRuleLaw [.included] :=
  deadRuleWitness.not_live_on

theorem finite_audit_reports_dead_rule_and_gap :
    deadRuleLaw.auditOn [.included] =
      [.uncoveredCase .included, .deadRule "example:gap-only"] := by
  decide

def impossibleDuty : Duty ExampleCase :=
  {
    applies := fun case => case == .included
    canBeMet := fun _ => false
  }

def impossibleDutyWitness : UnmeetableDutyWitness impossibleDuty :=
  {
    case := .included
    applies := rfl
    impossible := rfl
  }

theorem unmeetable_duty_witness_proves_failure :
    ¬ Duty.Meetable impossibleDuty :=
  impossibleDutyWitness.not_meetable

inductive DefinitionName where
  | selfReferential
  deriving BEq, DecidableEq, Repr

def selfReferentialDefinitions : DefinitionSystem DefinitionName Bool :=
  {
    rhs := fun _ interpretation => interpretation .selfReferential
  }

def falseInterpretation : DefinitionName → Bool
  | .selfReferential => false

def trueInterpretation : DefinitionName → Bool
  | .selfReferential => true

def ambiguousDefinitionsWitness :
    AmbiguousDefinitionWitness selfReferentialDefinitions :=
  {
    left := falseInterpretation
    right := trueInterpretation
    leftSatisfies := by
      intro term
      cases term <;> rfl
    rightSatisfies := by
      intro term
      cases term <;> rfl
    term := .selfReferential
    differ := by decide
  }

theorem ambiguous_definitions_are_not_determined :
    ¬ DefinitionSystem.Determined selfReferentialDefinitions :=
  ambiguousDefinitionsWitness.not_determined

/-- A self-negating definition has no satisfying interpretation. -/
def inconsistentDefinitions : DefinitionSystem DefinitionName Bool :=
  {
    rhs := fun _ interpretation => !(interpretation .selfReferential)
  }

theorem inconsistent_definitions_have_no_model :
    ¬ DefinitionSystem.HasModel inconsistentDefinitions := by
  rintro ⟨interpretation, hSatisfies⟩
  have hSelf := hSatisfies .selfReferential
  change interpretation .selfReferential =
    !(interpretation .selfReferential) at hSelf
  cases hValue : interpretation .selfReferential <;> simp [hValue] at hSelf

theorem unsatisfiable_definitions_are_not_determined :
    ¬ DefinitionSystem.Determined inconsistentDefinitions := by
  intro hDetermined
  exact inconsistent_definitions_have_no_model hDetermined.1


/-- An intentionally asymmetric relation exposes direction-sensitive audits. -/
def asymmetricClashes : ExampleOutcome → ExampleOutcome → Bool
  | .mustNotAct, .mayAct => true
  | _, _ => false

def asymmetricConflictLaw : Law ExampleCase ExampleOutcome :=
  {
    domain := fun case => case != .outside
    rules := [permissionRule, prohibitionRule]
    clashes := asymmetricClashes
  }

def asymmetricConflictWitness : ContradictionWitness asymmetricConflictLaw :=
  {
    case := .included
    inDomain := rfl
    left := prohibitionRule
    leftInRules := by simp [asymmetricConflictLaw]
    leftApplies := rfl
    right := permissionRule
    rightInRules := by simp [asymmetricConflictLaw]
    rightApplies := rfl
    clashes := rfl
  }

theorem asymmetric_clash_relation_refutes_consistency :
    ¬ Law.Consistent asymmetricConflictLaw :=
  asymmetricConflictWitness.not_consistent

theorem finite_audit_reports_reverse_direction_conflict :
    asymmetricConflictLaw.auditOn [.included] =
      [.conflictingRules .included
        [("example:permission", "example:prohibition")]] := by
  decide

/-- A rule that covers a value outside the law's declared subject domain
must not be evaluated as an applicable legal rule. -/
def outOfDomainLaw : Law ExampleCase ExampleOutcome :=
  {
    domain := fun _ => false
    rules := [permissionRule, prohibitionRule]
    clashes := exampleClashes
  }

theorem out_of_domain_cases_do_not_evaluate_rules :
    let result := outOfDomainLaw.evaluate .included
    result.inDomain = false ∧
      result.applicableProvisions = [] ∧
      result.outcomes = [] ∧
      result.conflictingProvisions = [] := by
  decide


/-- The evaluator also reports a rule whose outcome clashes with itself. -/
def selfClashingRelation : ExampleOutcome → ExampleOutcome → Bool
  | .mayAct, .mayAct => true
  | _, _ => false

def selfClashingLaw : Law ExampleCase ExampleOutcome :=
  {
    domain := fun case => case != .outside
    rules := [permissionRule]
    clashes := selfClashingRelation
  }

def selfClashWitness : ContradictionWitness selfClashingLaw :=
  {
    case := .included
    inDomain := rfl
    left := permissionRule
    leftInRules := by simp [selfClashingLaw]
    leftApplies := rfl
    right := permissionRule
    rightInRules := by simp [selfClashingLaw]
    rightApplies := rfl
    clashes := rfl
  }

theorem self_clash_refutes_consistency :
    ¬ Law.Consistent selfClashingLaw :=
  selfClashWitness.not_consistent

theorem finite_audit_reports_self_clash :
    selfClashingLaw.auditOn [.included] =
      [.conflictingRules .included
        [("example:permission", "example:permission")]] := by
  decide

end RFElectionLaw.Semantics.SoundnessExamples
