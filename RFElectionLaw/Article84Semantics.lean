import RFElectionLaw.Article84
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 84 of Federal Law No. 67-FZ.

The transitional permission for legacy political public associations is
conditional on the publication date of the election appointment, the
two-year transition window, the association's registration level and
registration lead time. The ordinary and early-election registration
periods are modelled separately.
-/

namespace RFElectionLaw.Article84Semantics

open RFElectionLaw.Article19Semantics

def article84SemanticProvisionIds : List String :=
  ["article-84/paragraph-1", "article-84/paragraph-2"]

theorem article84_semantic_inventory_matches_structural_coverage :
    article84SemanticProvisionIds = RFElectionLaw.article84Coverage.expectedProvisionIds := by
  decide

theorem article84_structural_coverage_is_valid :
    RFElectionLaw.article84Coverage.valid = true := by
  decide

/-! Paragraph 1: the relevant election appointment must be published no
later than the end of the two-year transitional period; the association
must have been registered at the election level or higher. -/

def article84LegacyAssociationEligibilityAssessment
    (monthsFromPoliticalPartiesActToAppointment : Nat)
    (registrationAtElectionLevelOrHigher : Option Bool)
    (registrationLeadMonths : Nat)
    (earlyElectionFollowingEarlyTermination : Bool) : Assessment :=
  if decide (monthsFromPoliticalPartiesActToAppointment < 24) then
    allRequired
      [registrationAtElectionLevelOrHigher,
       if earlyElectionFollowingEarlyTermination then
         some (article84EarlyElectionRegistrationLeadAtLeastSixMonths registrationLeadMonths)
       else
         some (article84OrdinaryRegistrationLeadAtLeastTwelveMonths registrationLeadMonths)]
  else
    .notApplicable

theorem article84_transitional_registration_windows_are_distinct :
    article84LegacyAssociationEligibilityAssessment 23 (some true) 12 false = .satisfied ∧
    article84LegacyAssociationEligibilityAssessment 23 (some true) 6 true = .satisfied ∧
    article84LegacyAssociationEligibilityAssessment 23 (some true) 11 false = .violated ∧
    article84LegacyAssociationEligibilityAssessment 23 (some true) 5 true = .violated ∧
    article84LegacyAssociationEligibilityAssessment 24 (some true) 12 false = .notApplicable := by
  decide

/-! Paragraph 2: preserved rights attach to the historic association/block
and survive only the transformations described by the provision. -/

def article84LegacyCommissionNominationRightsAssessment
    (associationHadRightsBeforeNewLaw : Option Bool)
    (transformationPreservedPoliticalAssociationStatus : Option Bool)
    (blockValidlyDelegatedRightsToMemberAssociation : Option Bool) : Assessment :=
  match associationHadRightsBeforeNewLaw with
  | some false => .notApplicable
  | some true =>
      match transformationPreservedPoliticalAssociationStatus,
          blockValidlyDelegatedRightsToMemberAssociation with
      | some true, _ => .satisfied
      | some false, some true => .satisfied
      | some false, some false => .violated
      | some false, none => .unresolved
      | none, _ => .unresolved
  | none => .unresolved

end RFElectionLaw.Article84Semantics
