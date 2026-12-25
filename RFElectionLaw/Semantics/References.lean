/-!
# Typed cross-reference resolution

This module resolves a reference only against an explicit provision registry.
It does not infer statutory numbering, rewrite a quotation, or decide legal
applicability from natural language. Registry uniqueness is a required input
invariant and can be checked with `registryIdsUnique`.
-/

namespace RFElectionLaw.Semantics.References

inductive ProvisionStatus where
  | active
  | repealed
  | excluded
  deriving BEq, DecidableEq, Repr

structure ProvisionRef where
  id : String
  status : ProvisionStatus
  deriving BEq, DecidableEq, Repr

inductive ReferenceKind where
  | internal
  | external
  | delegation
  | exception
  | definition
  | other
  deriving BEq, DecidableEq, Repr

/-- A reference keeps its source, target, type, and exact source quotation. -/
structure CrossReference where
  sourceId : String
  targetId : String
  kind : ReferenceKind
  quote : String
  deriving BEq, DecidableEq, Repr

inductive Resolution where
  | resolved
  | invalidRegistry
  | missingSource
  | repealedSource
  | excludedSource
  | missingTarget
  | repealedTarget
  | excludedTarget
  deriving BEq, DecidableEq, Repr

/-- First-match lookup. Callers must validate registry ID uniqueness first. -/
def findProvision : List ProvisionRef → String → Option ProvisionRef
  | [], _ => none
  | provision :: rest, id =>
      if provision.id == id then some provision else findProvision rest id

/-- Check the registry invariant required for deterministic lookup. -/
def registryIdsUnique : List ProvisionRef → Bool
  | [] => true
  | provision :: rest =>
      !(rest.any (fun other => other.id == provision.id)) &&
        registryIdsUnique rest

def registryValid (registry : List ProvisionRef) : Bool :=
  registry.all (fun provision => !provision.id.isEmpty) &&
    registryIdsUnique registry

/-- Resolve a reference only when both source and target are active. -/
def resolve (registry : List ProvisionRef) (reference : CrossReference) : Resolution :=
  if !registryValid registry then
    .invalidRegistry
  else
    match findProvision registry reference.sourceId with
    | none => .missingSource
    | some source =>
        match source.status with
        | .repealed => .repealedSource
        | .excluded => .excludedSource
        | .active =>
            match findProvision registry reference.targetId with
            | none => .missingTarget
            | some target =>
                match target.status with
                | .active => .resolved
                | .repealed => .repealedTarget
                | .excluded => .excludedTarget

structure ReferenceFinding where
  reference : CrossReference
  resolution : Resolution
  deriving BEq, DecidableEq, Repr

/-- Return only references that failed to resolve in this registry snapshot. -/
def audit (registry : List ProvisionRef) (references : List CrossReference) :
    List ReferenceFinding :=
  references.filterMap fun reference =>
    let result := resolve registry reference
    if result == .resolved then
      none
    else
      some { reference := reference, resolution := result }

end RFElectionLaw.Semantics.References
