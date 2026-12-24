import RFElectionLaw.Article83
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 83 of Federal Law No. 67-FZ.

Article 83 provides a substitute actor for election actions at municipal
level. The regional highest official or a delegated officer acts only if
the municipality has no administration head and no charter-designated
person, or the normally competent local person failed to act within the
statutory deadline.
-/

namespace RFElectionLaw.Article83Semantics

open RFElectionLaw.Article19Semantics

def article83SemanticProvisionIds : List String :=
  ["article-83/paragraph-1"]

theorem article83_semantic_inventory_matches_structural_coverage :
    article83SemanticProvisionIds = RFElectionLaw.article83Coverage.expectedProvisionIds := by
  decide

theorem article83_structural_coverage_is_valid :
    RFElectionLaw.article83Coverage.valid = true := by
  decide

def article83SubstituteAuthorityTriggered
    (localAdministrationHeadExists charterDesignatedOfficerExists
      localOfficerActedWithinLegalDeadline : Option Bool) : Assessment :=
  match localAdministrationHeadExists, charterDesignatedOfficerExists,
      localOfficerActedWithinLegalDeadline with
  | some false, some false, _ => .satisfied
  | some false, some true, some false => .satisfied
  | some false, some true, some true => .notApplicable
  | some false, some true, none => .unresolved
  | some true, _, some false => .satisfied
  | some true, _, some true => .notApplicable
  | some true, _, none => .unresolved
  | _, _, _ => .unresolved

def article83RegionalSubstitutePerformsActionAssessment
    (substituteAuthorityTriggered : Option Bool)
    (highestRegionalOfficialOrDelegatePerformedAction : Option Bool) : Assessment :=
  match substituteAuthorityTriggered with
  | some false => .notApplicable
  | some true => assessmentOf highestRegionalOfficialOrDelegatePerformedAction
  | none => .unresolved

theorem article83_fallback_requires_local_absence_or_inaction :
    article83SubstituteAuthorityTriggered (some false) (some false) none = .satisfied ∧
    article83SubstituteAuthorityTriggered (some false) (some true) (some false) = .satisfied ∧
    article83SubstituteAuthorityTriggered (some true) (some true) (some true) = .notApplicable ∧
    article83SubstituteAuthorityTriggered none (some false) (some false) = .unresolved := by
  decide

end RFElectionLaw.Article83Semantics
