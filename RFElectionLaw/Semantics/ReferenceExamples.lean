import RFElectionLaw.Semantics.References

/-!
Finite examples for the reference resolver. These test registry and
resolution behavior; they are illustrative identifiers, not claims about
the current legal status of any real statutory provision.
-/

namespace RFElectionLaw.Semantics.ReferenceExamples

open RFElectionLaw.Semantics.References

def exampleRegistry : List ProvisionRef := [
  { id := "law-a:article-1", status := .active },
  { id := "law-a:article-2", status := .repealed },
  { id := "law-b:article-3", status := .excluded },
  { id := "law-b:article-4", status := .active }
]

def activeInternalReference : CrossReference :=
  {
    sourceId := "law-a:article-1"
    targetId := "law-b:article-4"
    kind := .external
    quote := "в соответствии со статьёй ..."
  }

def repealedTargetReference : CrossReference :=
  {
    sourceId := "law-a:article-1"
    targetId := "law-a:article-2"
    kind := .internal
    quote := "в соответствии с пунктом ..."
  }

def excludedTargetReference : CrossReference :=
  {
    sourceId := "law-a:article-1"
    targetId := "law-b:article-3"
    kind := .exception
    quote := "за исключением случая ..."
  }

def missingTargetReference : CrossReference :=
  {
    sourceId := "law-a:article-1"
    targetId := "law-z:article-99"
    kind := .delegation
    quote := "в порядке, установленном ..."
  }

def missingSourceReference : CrossReference :=
  {
    sourceId := "law-missing:article-1"
    targetId := "law-a:article-1"
    kind := .definition
    quote := "для целей настоящей статьи ..."
  }

theorem example_registry_has_unique_ids :
    registryValid exampleRegistry = true := by
  decide

theorem active_reference_resolves :
    resolve exampleRegistry activeInternalReference = .resolved := by
  decide

theorem repealed_target_is_not_treated_as_resolved :
    resolve exampleRegistry repealedTargetReference = .repealedTarget := by
  decide

theorem excluded_target_is_distinguished :
    resolve exampleRegistry excludedTargetReference = .excludedTarget := by
  decide

theorem missing_target_is_reported :
    resolve exampleRegistry missingTargetReference = .missingTarget := by
  decide

theorem missing_source_is_reported :
    resolve exampleRegistry missingSourceReference = .missingSource := by
  decide

theorem audit_keeps_exact_failed_references :
    audit exampleRegistry [
      activeInternalReference,
      repealedTargetReference,
      excludedTargetReference,
      missingTargetReference,
      missingSourceReference
    ] = [
      { reference := repealedTargetReference, resolution := .repealedTarget },
      { reference := excludedTargetReference, resolution := .excludedTarget },
      { reference := missingTargetReference, resolution := .missingTarget },
      { reference := missingSourceReference, resolution := .missingSource }
    ] := by
  decide

end RFElectionLaw.Semantics.ReferenceExamples
