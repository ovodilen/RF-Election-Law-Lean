import RFElectionLaw.LegalNorm

/-!
# Executable interpretation layer for every ArticleCoverage

This module turns the existing typed provision inventories into a uniform,
runnable surface. It deliberately does not pretend that descriptive Russian
text, actor hints, condition strings, or exception strings are executable
predicates. Those legal and evidentiary facts are supplied as Option Bool
inputs; unknown is kept distinct from false.

The result is a common execution protocol for every ArticleCoverage in the
repository. Article-specific predicates still need to be encoded where the
current text model does not yet expose structured facts.
-/

namespace RFElectionLaw.Semantics.Norms

open RFElectionLaw.LegalNorm

/-- The conservative executable meaning assigned to a human-reviewed NormKind. -/
inductive NormativeForce where
  | duty
  | prohibition
  | permission
  | power
  | right
  | procedure
  | exception
  | responsibility
  | effect
  | delegation
  deriving BEq, DecidableEq, Repr

/-- The lexical NormKind layer is mapped without silently upgrading .other. -/
def RFElectionLaw.LegalNorm.NormKind.semanticForce : NormKind → Option NormativeForce
  | .duty => some .duty
  | .prohibition => some .prohibition
  | .permission => some .permission
  | .power => some .power
  | .right => some .right
  | .procedure => some .procedure
  | .exception => some .exception
  | .responsibility => some .responsibility
  | .effect => some .effect
  | .delegation => some .delegation
  | .other => none

/-- Evidence needed before an annotated norm can be applied to a case.
none means unknown, not false. These fields are proof obligations for the
case-analysis layer; they are not inferred from free-form text. -/
structure NormEvidence where
  editionResolved : Option Bool
  scopeEstablished : Option Bool
  conditionsSatisfied : Option Bool
  exceptionsAbsent : Option Bool
  deriving BEq, DecidableEq, Repr

/-- Safe default: no legal fact is presumed merely because a Norm is recorded. -/
def NormEvidence.unknown : NormEvidence :=
  {
    editionResolved := none
    scopeEstablished := none
    conditionsSatisfied := none
    exceptionsAbsent := none
  }

/-- Fully supplied positive evidence, useful for explicit test cases only. -/
def NormEvidence.established : NormEvidence :=
  {
    editionResolved := some true
    scopeEstablished := some true
    conditionsSatisfied := some true
    exceptionsAbsent := some true
  }

/-- Machine-readable outcome of the generic applicability gate. -/
inductive NormExecutionStatus where
  | provisionRepealed
  | provisionExcluded
  | editionUnresolved
  | editionMismatch
  | scopeUnresolved
  | outsideScope
  | conditionsUnresolved
  | conditionsNotSatisfied
  | exceptionsUnresolved
  | excepted
  | kindUnclassified
  | applicable
  deriving BEq, DecidableEq, Repr

/-- Result retains its legal locator and exact stored quotation. -/
structure NormExecution where
  provisionId : String
  ruleIndex : Nat
  quotation : String
  status : NormExecutionStatus
  force : Option NormativeForce
  deriving BEq, DecidableEq, Repr

/-- One norm from an ArticleCoverage, converted into a uniform execution entry. -/
structure ExecutableNorm where
  articleNumber : Nat
  articleLabel : String
  provisionId : String
  provisionStatus : ProvisionStatus
  ruleIndex : Nat
  kind : NormKind
  force : Option NormativeForce
  actorHint : String
  statementText : String
  conditions : List String
  exceptions : List String
  deadline : String
  quote : String
  deriving Repr

/-- Execute the evidence gate for one provision-level norm. -/
def ExecutableNorm.execute
    (entry : ExecutableNorm) (evidence : NormEvidence) : NormExecution :=
  let finish := fun (status : NormExecutionStatus)
      (force : Option NormativeForce) =>
    ({ provisionId := entry.provisionId
       ruleIndex := entry.ruleIndex
       quotation := entry.quote
       status := status
       force := force } : NormExecution)
  match entry.provisionStatus with
  | .repealed => finish .provisionRepealed none
  | .excluded => finish .provisionExcluded none
  | .active =>
      match evidence.editionResolved with
      | none => finish .editionUnresolved none
      | some false => finish .editionMismatch none
      | some true =>
          match evidence.scopeEstablished with
          | none => finish .scopeUnresolved none
          | some false => finish .outsideScope none
          | some true =>
              match evidence.conditionsSatisfied with
              | none => finish .conditionsUnresolved none
              | some false => finish .conditionsNotSatisfied none
              | some true =>
                  match evidence.exceptionsAbsent with
                  | none => finish .exceptionsUnresolved none
                  | some false => finish .excepted none
                  | some true =>
                      match entry.force with
                      | none => finish .kindUnclassified none
                      | some force => finish .applicable (some force)

/-- All rule declarations in one ArticleCoverage, preserving provision and
rule order. Repealed and excluded entries remain present as historical data. -/
private def collectRules
    (articleNumber : Nat) (articleLabel : String) (provision : Provision)
    (rules : List Norm) (index : Nat) : List ExecutableNorm :=
  match rules with
  | [] => []
  | rule :: rest =>
      {
        articleNumber := articleNumber
        articleLabel := articleLabel
        provisionId := provision.id
        provisionStatus := provision.status
        ruleIndex := index
        kind := rule.kind
        force := rule.kind.semanticForce
        actorHint := rule.who
        statementText := rule.what
        conditions := rule.conditions
        exceptions := rule.exceptions
        deadline := rule.deadline
        quote := rule.quote
      } :: collectRules articleNumber articleLabel provision rest (index + 1)

/-- Flatten every norm in an article inventory into the common executable surface. -/
def executableSurface (coverage : ArticleCoverage) : List ExecutableNorm :=
  coverage.provisions.flatMap fun provision =>
    collectRules coverage.articleNumber coverage.articleLabel provision provision.rules 0

/-- Execute every provision-level norm in an article with evidence supplied
by the caller for each stable provision ID and per-provision rule index. -/
def executeAll
    (coverage : ArticleCoverage)
    (evidence : String → Nat → NormEvidence) : List NormExecution :=
  (executableSurface coverage).map fun entry =>
    entry.execute (evidence entry.provisionId entry.ruleIndex)

/-- Execute one norm by exact provision ID and zero-based rule index.
None means the requested provision/rule is absent from this ArticleCoverage. -/
def executeProvision
    (coverage : ArticleCoverage)
    (provisionId : String)
    (ruleIndex : Nat)
    (evidence : NormEvidence) : Option NormExecution :=
  match (executableSurface coverage).find? (fun entry =>
      entry.provisionId == provisionId && entry.ruleIndex == ruleIndex) with
  | none => none
  | some entry => some (entry.execute evidence)

theorem semanticForce_is_defined_for_every_non_other_kind
    (kind : NormKind) (h : kind ≠ .other) :
    kind.semanticForce.isSome = true := by
  cases kind <;> simp [NormKind.semanticForce] at *

theorem other_kind_is_not_promoted_to_a_legal_force :
    NormKind.other.semanticForce = none := rfl

theorem executeAll_preserves_the_article_norm_count
    (coverage : ArticleCoverage)
    (evidence : String → Nat → NormEvidence) :
    (executeAll coverage evidence).length =
      (executableSurface coverage).length := by
  simp [executeAll]

end RFElectionLaw.Semantics.Norms
