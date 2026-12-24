import RFElectionLaw.Article82
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 82 of Federal Law No. 67-FZ.

The current structural text preserves only paragraph 6 and its unnumbered
second paragraph as active. The module retains repealed historical rows in
the inventory, caps the term adjustment at one year, and models the
express disapplication of Article 81.1 for elections affected by that
adjustment.
-/

namespace RFElectionLaw.Article82Semantics

open RFElectionLaw.Article19Semantics

def article82SemanticProvisionIds : List String :=
  ["article-82/paragraph-1", "article-82/paragraph-2",
   "article-82/paragraph-3", "article-82/paragraph-4",
   "article-82/paragraph-5", "article-82/paragraph-6",
   "article-82/paragraph-6.unmarked-paragraph-1",
   "article-82/paragraph-6.unmarked-paragraph-2"]

def article82ActiveSemanticProvisionIds : List String :=
  ["article-82/paragraph-6", "article-82/paragraph-6.unmarked-paragraph-2"]

theorem article82_semantic_inventory_matches_structural_coverage :
    article82SemanticProvisionIds = RFElectionLaw.article82Coverage.expectedProvisionIds := by
  decide

theorem article82_active_inventory_matches_current_law :
    article82ActiveSemanticProvisionIds =
      RFElectionLaw.article82Coverage.provisions.filterMap
        (fun provision => if decide (provision.status = .active) then some provision.id else none) := by
  decide

theorem article82_structural_coverage_is_valid :
    RFElectionLaw.article82Coverage.valid = true := by
  decide

def article82TermAdjustmentAssessment
    (adjustmentYears : Nat)
    (legislativeActAuthorisesAdjustment : Option Bool)
    (purposeIsElectionCoordination : Option Bool) : Assessment :=
  if article82MandateAdjustmentAtMostOneYear adjustmentYears then
    allRequired [legislativeActAuthorisesAdjustment, purposeIsElectionCoordination]
  else
    .violated

/-! An election whose term was adjusted under paragraph 6 does not also
apply the September/Duma calendar transition from Article 81.1. -/

def article82Article81_1Disapplied
    (termAdjustedUnderParagraphSix : Bool) : Bool :=
  termAdjustedUnderParagraphSix

def article82Article81_1ApplicabilityAssessment
    (termAdjustedUnderParagraphSix : Option Bool) : Assessment :=
  match termAdjustedUnderParagraphSix with
  | some true => .notApplicable
  | some false => .satisfied
  | none => .unresolved

theorem article82_one_year_ceiling_and_article81_1_exception :
    article82MandateAdjustmentAtMostOneYear 1 = true ∧
    article82MandateAdjustmentAtMostOneYear 2 = false ∧
    article82Article81_1ApplicabilityAssessment (some true) = .notApplicable ∧
    article82Article81_1ApplicabilityAssessment (some false) = .satisfied := by
  decide

end RFElectionLaw.Article82Semantics
