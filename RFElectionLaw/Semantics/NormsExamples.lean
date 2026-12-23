import RFElectionLaw.Semantics.Norms
import RFElectionLaw.Article34

/-!
Executable examples over an existing 67-FZ article inventory.
These examples test the generic interpreter's boundary between stored
annotations and facts that must be established separately.
-/

namespace RFElectionLaw.Semantics.NormsExamples

open RFElectionLaw.LegalNorm
open RFElectionLaw.Semantics.Norms

theorem article34_self_nomination_is_exposed_as_procedure :
    (executeProvision article34Coverage
      "article-34/paragraph-1" 0 NormEvidence.established).map
        NormExecution.status = some .applicable := by
  decide

theorem article34_self_nomination_force_is_procedure :
    (executeProvision article34Coverage
      "article-34/paragraph-1" 0 NormEvidence.established).map
        NormExecution.force = some (some .procedure) := by
  decide

theorem article34_delegation_is_kept_distinct :
    (executeProvision article34Coverage
      "article-34/paragraph-2" 0 NormEvidence.established).map
        NormExecution.force = some (some .delegation) := by
  decide

theorem unknown_evidence_does_not_make_a_norm_applicable :
    (executeProvision article34Coverage
      "article-34/paragraph-1" 0 NormEvidence.unknown).map
        NormExecution.status = some .editionUnresolved := by
  decide

theorem unresolved_scope_is_not_treated_as_outside_scope :
    (executeProvision article34Coverage
      "article-34/paragraph-1" 0
      { NormEvidence.established with scopeEstablished := none }).map
        NormExecution.status = some .scopeUnresolved := by
  decide

theorem unmet_conditions_do_not_trigger_the_norm :
    (executeProvision article34Coverage
      "article-34/paragraph-1" 0
      { NormEvidence.established with conditionsSatisfied := some false }).map
        NormExecution.status = some .conditionsNotSatisfied := by
  decide

theorem applicable_exception_blocks_the_norm :
    (executeProvision article34Coverage
      "article-34/paragraph-1" 0
      { NormEvidence.established with exceptionsAbsent := some false }).map
        NormExecution.status = some .excepted := by
  decide

theorem unknown_rule_index_is_not_resolved_by_guessing :
    executeProvision article34Coverage
      "article-34/paragraph-1" 1 NormEvidence.established = none := by
  decide

theorem all_article34_norms_are_exposed :
    (executableSurface article34Coverage).length = 2 := by
  decide

theorem execution_visits_every_article34_norm :
    (executeAll article34Coverage (fun _ _ => NormEvidence.unknown)).length = 2 := by
  decide

end RFElectionLaw.Semantics.NormsExamples
