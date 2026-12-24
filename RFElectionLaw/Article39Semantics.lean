import RFElectionLaw.Article39
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable legal semantics for Article 39 of Federal Law 67-FZ.

Current consolidated text, edition 26 July 2026:
ConsultantPlus:
https://www.consultant.ru/document/cons_doc_LAW_37119/4a33530963c752e2a3610d31148ae5b53dc6140f/
Independent current text cross-check:
https://www.consultant.ru/document/cons_doc_LAW_37119/4a33530963c752e2a3610d31148ae5b53dc6140f/

The archived source is a user-supplied HTTP copy without TLS authentication.
This module checks the two current statutory clauses and does not authenticate
the archived bytes, appointments, or external evidence. It does not update
data/coverage.json.
-/

namespace RFElectionLaw.Article39Semantics

open RFElectionLaw.Article19Semantics

def article39SemanticProvisionIds : List String :=
  [ "article-39/paragraph-1"
  , "article-39/paragraph-2"
  ]

theorem article39_semantic_inventory_matches_structural_coverage :
    article39SemanticProvisionIds = RFElectionLaw.article39Coverage.expectedProvisionIds := by
  decide

theorem article39_structural_coverage_is_valid :
    RFElectionLaw.article39Coverage.valid = true := by
  decide

/-! Paragraph 1: equality of rights and obligations is the rule. A
difference is lawful only where this Federal Law expressly establishes
the relevant exception. -/

def article39CandidateEqualityAssessment
    (rightsAndObligationsEqual : Option Bool)
    (differenceExpresslyAuthorizedByFederalLaw : Option Bool) : Assessment :=
  match rightsAndObligationsEqual with
  | some true => .satisfied
  | some false => assessmentOf differenceExpresslyAuthorizedByFederalLaw
  | none => .unresolved

theorem article39_equality_rule_and_express_exception :
    article39CandidateEqualityAssessment (some true) none = .satisfied ∧
    article39CandidateEqualityAssessment (some false) (some true) = .satisfied ∧
    article39CandidateEqualityAssessment (some false) (some false) = .violated ∧
    article39CandidateEqualityAssessment (some false) none = .unresolved := by
  decide

/-! Paragraph 2: only the candidate's financial representatives and
trusted persons may speak on the candidate's behalf. If the candidate is
nominated as part of a list, the list-nominating association's authorized
representatives and trusted persons may also act on the candidate's behalf. -/

inductive Article39RepresentativeRole where
  | candidateFinancialRepresentative
  | candidateTrustedPerson
  | nominatingAssociationAuthorizedRepresentative
  | nominatingAssociationTrustedPerson
  | otherPerson
  deriving BEq, DecidableEq, Repr

def article39RepresentativeRolePermitted
    (candidateNominatedAsListMember : Bool)
    (role : Article39RepresentativeRole) : Bool :=
  match role with
  | .candidateFinancialRepresentative => true
  | .candidateTrustedPerson => true
  | .nominatingAssociationAuthorizedRepresentative => candidateNominatedAsListMember
  | .nominatingAssociationTrustedPerson => candidateNominatedAsListMember
  | .otherPerson => false

def article39RepresentationAssessment
    (candidateNominatedAsListMember : Option Bool)
    (role : Article39RepresentativeRole)
    (personActuallyActsOnCandidateBehalf : Option Bool) : Assessment :=
  match personActuallyActsOnCandidateBehalf with
  | some false => .notApplicable
  | some true =>
      match candidateNominatedAsListMember with
      | some isListMember =>
          assessmentOf (some (article39RepresentativeRolePermitted isListMember role))
      | none => .unresolved
  | none => .unresolved

theorem article39_only_the_statutorily_listed_representatives_may_act :
    article39RepresentativeRolePermitted false .candidateFinancialRepresentative = true ∧
    article39RepresentativeRolePermitted false .candidateTrustedPerson = true ∧
    article39RepresentativeRolePermitted false .nominatingAssociationAuthorizedRepresentative = false ∧
    article39RepresentativeRolePermitted true .nominatingAssociationAuthorizedRepresentative = true ∧
    article39RepresentativeRolePermitted true .nominatingAssociationTrustedPerson = true ∧
    article39RepresentativeRolePermitted true .otherPerson = false := by
  decide

theorem article39_representation_assessment_respects_nomination_mode :
    article39RepresentationAssessment (some false) .nominatingAssociationTrustedPerson (some true) = .violated ∧
    article39RepresentationAssessment (some true) .nominatingAssociationTrustedPerson (some true) = .satisfied ∧
    article39RepresentationAssessment none .nominatingAssociationTrustedPerson (some true) = .unresolved ∧
    article39RepresentationAssessment none .otherPerson (some false) = .notApplicable := by
  decide

end RFElectionLaw.Article39Semantics
