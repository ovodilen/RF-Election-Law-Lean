import RFElectionLaw.Article74
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 74 of Federal Law No. 67-FZ.

The model separates authorised GAS "Vybory" use, the information-centre
functions, election-data transmission, read-only public access, correction
of data only by a reasoned decision of the immediately higher commission,
and the observation period ending with protocol signature.
-/

namespace RFElectionLaw.Article74Semantics

open RFElectionLaw.Article19Semantics

def article74SemanticProvisionIds : List String :=
  ["article-74/paragraph-1", "article-74/paragraph-2",
   "article-74/paragraph-3", "article-74/paragraph-4",
   "article-74/paragraph-4.1", "article-74/paragraph-5"]

theorem article74_semantic_inventory_matches_structural_coverage :
    article74SemanticProvisionIds = RFElectionLaw.article74Coverage.expectedProvisionIds := by
  decide

theorem article74_structural_coverage_is_valid :
    RFElectionLaw.article74Coverage.valid = true := by
  decide

def article74CorrectionAssessment
    (technicalInputErrorDetected : Option Bool)
    (reasonedHigherCommissionDecision : Option Bool)
    (correctedValuesReentered : Option Bool) : Assessment :=
  match technicalInputErrorDetected with
  | some false => .notApplicable
  | some true =>
      allRequired [reasonedHigherCommissionDecision, correctedValuesReentered]
  | none => .unresolved

theorem article74_correction_without_higher_commission_decision_fails :
    article74CorrectionAssessment (some true) (some false) (some true) = .violated ∧
    article74CorrectionAssessment (some true) (some true) (some true) = .satisfied ∧
    article74CorrectionAssessment none (some true) (some true) = .unresolved := by
  decide

def article74ObservationWindowActive
    (votingHasStarted : Bool) (protocolHasBeenSigned : Bool) : Bool :=
  votingHasStarted && !protocolHasBeenSigned

def article74PublicDataAccessAssessment
    (publicAccessAvailable : Option Bool)
    (accessIsReadOnly : Option Bool)
    (turnoutAndResultsDataAvailable : Option Bool) : Assessment :=
  allRequired [publicAccessAvailable, accessIsReadOnly, turnoutAndResultsDataAvailable]

def article74PrecinctProtocolTransmissionAssessment
    (technicalMeansAvailable : Option Bool)
    (protocolSigned : Option Bool)
    (dataTransmittedToHigherCommission : Option Bool) : Assessment :=
  match technicalMeansAvailable with
  | some false => .notApplicable
  | some true =>
      match protocolSigned with
      | some false => .unresolved
      | some true => assessmentOf dataTransmittedToHigherCommission
      | none => .unresolved
  | none => .unresolved

theorem article74_observation_ends_only_after_signature :
    article74ObservationWindowActive true false = true ∧
    article74ObservationWindowActive true true = false ∧
    article74ObservationWindowActive false false = false := by
  decide

end RFElectionLaw.Article74Semantics
