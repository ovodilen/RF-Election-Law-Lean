import RFElectionLaw.Semantics.Core

/-!
# Deontic outcomes for executable election-law rules

The four outcomes distinguish an obligation, a prohibition, permission to act,
and permission not to act. A clash is restricted to the same actor and action.
Permissions are not silently converted into duties.
-/

namespace RFElectionLaw.Semantics.Deontic

inductive Modality where
  | must
  | mustNot
  | may
  | mayNot
  deriving BEq, DecidableEq, Repr

/-- The pairs of deontic positions that cannot both be asserted for one act. -/
def Modality.clashes : Modality → Modality → Bool
  | .must, .mustNot => true
  | .mustNot, .must => true
  | .must, .mayNot => true
  | .mayNot, .must => true
  | .mustNot, .may => true
  | .may, .mustNot => true
  | _, _ => false

theorem modalityClashes_symmetric (left right : Modality) :
    Modality.clashes left right = Modality.clashes right left := by
  cases left <;> cases right <;> rfl

theorem permission_and_exemption_do_not_clash :
    Modality.clashes .may .mayNot = false := rfl

structure Norm (Actor Action : Type) where
  actor : Actor
  action : Action
  modality : Modality
  deriving BEq, DecidableEq, Repr

/-- Two norms clash only when they concern the same actor and the same act. -/
def Norm.clashes [BEq Actor] [BEq Action]
    (left right : Norm Actor Action) : Bool :=
  (left.actor == right.actor) &&
    (left.action == right.action) &&
    Modality.clashes left.modality right.modality

end RFElectionLaw.Semantics.Deontic
