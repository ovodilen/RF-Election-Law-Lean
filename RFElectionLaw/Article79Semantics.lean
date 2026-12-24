import RFElectionLaw.Article79
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 79 of Federal Law No. 67-FZ.

Article 79 is a referral rule, not a self-contained offence catalogue:
liability for election and referendum-law violations is established by
federal laws. This module therefore requires an identified federal-law
basis and does not invent an offence, sanction, or responsible subject.
-/

namespace RFElectionLaw.Article79Semantics

open RFElectionLaw.Article19Semantics

def article79SemanticProvisionIds : List String :=
  ["article-79/paragraph-1"]

theorem article79_semantic_inventory_matches_structural_coverage :
    article79SemanticProvisionIds = RFElectionLaw.article79Coverage.expectedProvisionIds := by
  decide

theorem article79_structural_coverage_is_valid :
    RFElectionLaw.article79Coverage.valid = true := by
  decide

structure Article79LiabilityCase where
  electionOrReferendumLawViolationEstablished : Option Bool
  federalLawBasisIdentified : Option Bool
  sanctionElementsEstablishedUnderThatLaw : Option Bool
  deriving Repr

def article79LiabilityAssessment (facts : Article79LiabilityCase) : Assessment :=
  match facts.electionOrReferendumLawViolationEstablished with
  | some false => .notApplicable
  | some true =>
      allRequired [facts.federalLawBasisIdentified,
        facts.sanctionElementsEstablishedUnderThatLaw]
  | none => .unresolved

theorem article79_no_sanction_without_federal_law_basis :
    article79LiabilityAssessment
      { electionOrReferendumLawViolationEstablished := some true,
        federalLawBasisIdentified := some false,
        sanctionElementsEstablishedUnderThatLaw := some true } = .violated ∧
    article79LiabilityAssessment
      { electionOrReferendumLawViolationEstablished := some true,
        federalLawBasisIdentified := some true,
        sanctionElementsEstablishedUnderThatLaw := none } = .unresolved ∧
    article79LiabilityAssessment
      { electionOrReferendumLawViolationEstablished := some false,
        federalLawBasisIdentified := none,
        sanctionElementsEstablishedUnderThatLaw := none } = .notApplicable := by
  decide

end RFElectionLaw.Article79Semantics
