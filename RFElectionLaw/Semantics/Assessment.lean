/-!
Shared four-valued evaluation semantics for legal rules.

A missing fact is not a negative fact. A known breach dominates unknown
conditions in cumulative requirements; one known ground is sufficient for
an alternative legal power. Conditional duties and permissions are only
evaluated when their statutory trigger is established.
-/

namespace RFElectionLaw.Semantics

inductive Assessment where
  | satisfied
  | violated
  | unresolved
  | notApplicable
  deriving BEq, DecidableEq, Repr

def assessmentOf : Option Bool → Assessment
  | some true => .satisfied
  | some false => .violated
  | none => .unresolved

/-- All mandatory conditions must hold; a known breach dominates unknowns. -/
def allRequired : List (Option Bool) → Assessment
  | [] => .satisfied
  | some false :: _ => .violated
  | none :: rest =>
      match allRequired rest with
      | .violated => .violated
      | _ => .unresolved
  | some true :: rest => allRequired rest

/-- At least one established ground is required for an alternative power. -/
def anyGround : List (Option Bool) → Assessment
  | [] => .violated
  | some true :: _ => .satisfied
  | none :: rest =>
      match anyGround rest with
      | .satisfied => .satisfied
      | _ => .unresolved
  | some false :: rest => anyGround rest

def andFact (left right : Option Bool) : Option Bool :=
  match left, right with
  | some false, _ => some false
  | _, some false => some false
  | some true, some true => some true
  | _, _ => none

def orFact (left right : Option Bool) : Option Bool :=
  match left, right with
  | some true, _ => some true
  | _, some true => some true
  | some false, some false => some false
  | _, _ => none

/-- Three-valued conjunction for composing several independent facts. -/
def andFacts : List (Option Bool) → Option Bool
  | [] => some true
  | some false :: _ => some false
  | some true :: rest => andFacts rest
  | none :: rest =>
      match andFacts rest with
      | some false => some false
      | _ => none

/-- Three-valued disjunction for composing alternative statutory grounds. -/
def orFacts : List (Option Bool) → Option Bool
  | [] => some false
  | some true :: _ => some true
  | some false :: rest => orFacts rest
  | none :: rest =>
      match orFacts rest with
      | some true => some true
      | _ => none

def negateFact : Option Bool → Option Bool
  | some true => some false
  | some false => some true
  | none => none

def assessmentAsRequiredFact : Assessment → Option Bool
  | .satisfied => some true
  | .violated => some false
  | .unresolved => none
  | .notApplicable => some true

/-- A duty is evaluated only after its trigger is established. -/
def conditionalDuty (trigger performance : Option Bool) : Assessment :=
  match trigger with
  | some false => .notApplicable
  | some true => assessmentOf performance
  | none => .unresolved

/-- A permission is checked only when exercised. Exercising it without its
statutory trigger or conditions is a breach; a known non-exercise is not.
An unknown action status remains unresolved even when the trigger is absent:
the missing fact may conceal an action taken without permission. -/
def conditionalPermission
    (trigger actionTaken conditionsMet : Option Bool) : Assessment :=
  match actionTaken with
  | some false => .notApplicable
  | some true =>
      match trigger with
      | some true => assessmentOf conditionsMet
      | some false => .violated
      | none => .unresolved
  | none => .unresolved

/-- A prohibition is complied with when its trigger is absent or the
prohibited action did not occur. -/
def prohibitionAssessment
    (trigger prohibitedActionOccurred : Option Bool) : Assessment :=
  match trigger, prohibitedActionOccurred with
  | some false, _ => .notApplicable
  | _, some false => .satisfied
  | some true, some true => .violated
  | _, _ => .unresolved

/-- The statutory requirement is met when a known value is at least the
minimum. A missing value stays unresolved. -/
def atLeast (value : Option Nat) (minimum : Nat) : Option Bool :=
  value.map (fun actual => decide (minimum ≤ actual))

/-- The statutory requirement is met when a known value is at most the
maximum. A missing value stays unresolved. -/
def atMost (value : Option Nat) (maximum : Nat) : Option Bool :=
  value.map (fun actual => decide (actual ≤ maximum))

/-! Kernel laws: unknown evidence is preserved, known counterevidence is
decisive, and conditional rules do not create duties outside their trigger. -/

theorem assessment_of_unknown_stays_unresolved :
    assessmentOf none = .unresolved := by
  rfl

theorem all_required_known_breach_dominates_unknown :
    allRequired [none, some false, none] = .violated := by
  rfl

theorem all_required_unknown_without_breach_stays_unresolved :
    allRequired [some true, none, some true] = .unresolved := by
  rfl

theorem any_ground_known_ground_dominates_unknown :
    anyGround [none, some true, none] = .satisfied := by
  rfl

theorem any_ground_unknown_without_ground_stays_unresolved :
    anyGround [some false, none, some false] = .unresolved := by
  rfl

theorem three_valued_conjunction_preserves_known_false :
    andFacts [none, some false, none] = some false := by
  rfl

theorem three_valued_disjunction_preserves_known_true :
    orFacts [none, some true, none] = some true := by
  rfl

theorem conditional_duty_absent_trigger_is_not_applicable :
    conditionalDuty (some false) none = .notApplicable := by
  rfl

theorem conditional_duty_unknown_trigger_stays_unresolved :
    conditionalDuty none (some true) = .unresolved := by
  rfl

theorem conditional_permission_not_exercised_is_not_a_breach :
    conditionalPermission none (some false) none = .notApplicable := by
  rfl

theorem conditional_permission_exercised_without_trigger_is_violated :
    conditionalPermission (some false) (some true) none = .violated := by
  rfl

theorem conditional_permission_unknown_action_without_trigger_stays_unresolved :
    conditionalPermission (some false) none none = .unresolved := by
  rfl

theorem prohibition_unknown_trigger_with_known_nonoccurrence_is_satisfied :
    prohibitionAssessment none (some false) = .satisfied := by
  rfl

theorem prohibition_unknown_trigger_with_known_occurrence_stays_unresolved :
    prohibitionAssessment none (some true) = .unresolved := by
  rfl

theorem prohibition_known_trigger_with_no_action_is_satisfied :
    prohibitionAssessment (some true) (some false) = .satisfied := by
  rfl

theorem prohibition_known_trigger_with_occurrence_is_violated :
    prohibitionAssessment (some true) (some true) = .violated := by
  rfl

theorem numeric_boundaries_keep_unknown_values :
    atLeast none 60 = none ∧ atMost none 90 = none ∧
    atLeast (some 60) 60 = some true ∧
    atMost (some 90) 90 = some true := by
  decide

end RFElectionLaw.Semantics
