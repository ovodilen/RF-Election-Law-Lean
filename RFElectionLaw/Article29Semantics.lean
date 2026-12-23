import RFElectionLaw.Semantics.Core
import RFElectionLaw.Semantics.Deontic

/-!
Executable provision-level model of one disqualification in Article 29(1) of
Federal Law No. 67-FZ: a Russian citizen under 18 cannot be a commission member
with a decisive vote.

This is deliberately only subparagraph (в), not a complete eligibility model.
The source is the user-supplied 67-FZ export recorded in data/source_intake.json;
its HTTP transport was not TLS-authenticated. This module models the quoted
provision's meaning and does not establish the current consolidated wording or
the operation of other Article 29 disqualifications.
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

end RFElectionLaw.Article29Semantics
