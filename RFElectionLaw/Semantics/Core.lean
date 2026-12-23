/-!
# Executable legal semantics

A rule is an executable predicate over a case together with the outcome it yields.
A law gives the intended domain, its rules, and the relation between incompatible
outcomes. The evaluator reports the rules that apply to one concrete case and
the conflicts between their outcomes.

This kernel deliberately does not infer a rule's meaning from Russian text:
each rule must be encoded explicitly and retain its provision locator and quote.
-/

namespace RFElectionLaw.Semantics

/-- A rule tied to one provision of a legal text. -/
structure Rule (Case Outcome : Type) where
  provisionId : String
  quote : String
  covers : Case → Bool
  yields : Case → Outcome

/-- A finite executable model of the rules governing one class of cases. -/
structure Law (Case Outcome : Type) where
  domain : Case → Bool
  rules : List (Rule Case Outcome)
  clashes : Outcome → Outcome → Bool

/-- Result of evaluating a law on one concrete case. -/
structure Evaluation (Outcome : Type) where
  inDomain : Bool
  applicableProvisions : List String
  outcomes : List Outcome
  conflictingProvisions : List (String × String)

namespace Evaluation

/-- Every in-domain case must be covered by at least one applicable rule. -/
def complete (result : Evaluation Outcome) : Bool :=
  !result.inDomain || !result.applicableProvisions.isEmpty

/-- No two applicable rules may yield outcomes declared incompatible. -/
def consistent (result : Evaluation Outcome) : Bool :=
  result.conflictingProvisions.isEmpty

/-- A concrete in-domain case is determinate when it is covered and conflict-free. -/
def determinate (result : Evaluation Outcome) : Bool :=
  result.inDomain && result.complete && result.consistent

end Evaluation

private def conflictPairs {Case Outcome : Type}
    (clashes : Outcome → Outcome → Bool) (case : Case) :
    List (Rule Case Outcome) → List (String × String)
  | [] => []
  | first :: rest =>
      let selfConflict :=
        if clashes (first.yields case) (first.yields case) then
          [(first.provisionId, first.provisionId)]
        else
          []
      let conflicts := rest.filterMap fun other =>
        let forward := clashes (first.yields case) (other.yields case)
        let backward := clashes (other.yields case) (first.yields case)
        if forward || backward then
          some (first.provisionId, other.provisionId)
        else
          none
      selfConflict ++ conflicts ++ conflictPairs clashes case rest

/-- A law whose clash relation is always false has no conflicting pairs. -/
@[simp] theorem conflictPairs_false {Case Outcome : Type}
    (case : Case) (rules : List (Rule Case Outcome)) :
    conflictPairs (fun _ _ => false) case rules = [] := by
  induction rules with
  | nil => rfl
  | cons first rest ih =>
      simp [conflictPairs, ih]

namespace Law

/-- Evaluate all rules whose coverage predicate holds for the supplied case. -/
def evaluate (law : Law Case Outcome) (case : Case) : Evaluation Outcome :=
  let applicable :=
    if law.domain case then
      law.rules.filter fun rule => rule.covers case
    else
      []
  {
    inDomain := law.domain case
    applicableProvisions := applicable.map (fun rule => rule.provisionId)
    outcomes := applicable.map (fun rule => rule.yields case)
    conflictingProvisions := conflictPairs law.clashes case applicable
  }

/-- Cases in a supplied finite sample that are in-domain but have no applicable rule. -/
def uncoveredCases (law : Law Case Outcome) (sample : List Case) : List Case :=
  sample.filter fun case =>
    law.domain case && (law.evaluate case).applicableProvisions.isEmpty

/-- Rules that cover no in-domain case in the supplied finite sample.
This is a sample-relative signal, not a proof that a rule is globally dead. -/
def deadRuleIdsOn (law : Law Case Outcome) (sample : List Case) : List String :=
  law.rules.filterMap fun rule =>
    if sample.any (fun case => law.domain case && rule.covers case) then
      none
    else
      some rule.provisionId

end Law
end RFElectionLaw.Semantics
