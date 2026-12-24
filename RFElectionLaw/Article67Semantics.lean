import RFElectionLaw.Article67
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 67 of Federal Law No. 67-FZ.

The protocol is modelled as a legally constrained record: prescribed fields,
two copies, identifiers and timestamps, signatures, applicable paper seal,
and numerical values written both in digits and words. Electronic protocols
use the special Article 67(1.1) route, including the 2026 transition rule
introduced by Federal Law No. 130-FZ. Repealed legacy fields remain inventoried.
-/

namespace RFElectionLaw.Article67Semantics

open RFElectionLaw.Article19Semantics

def article67SemanticProvisionIds : List String :=
  ["article-67/paragraph-1", "article-67/paragraph-1.1",
   "article-67/paragraph-2", "article-67/paragraph-2.a",
   "article-67/paragraph-2.b", "article-67/paragraph-2.v",
   "article-67/paragraph-2.g", "article-67/paragraph-2.d",
   "article-67/paragraph-2.legacy-1", "article-67/paragraph-2.legacy-2",
   "article-67/paragraph-2.legacy-3", "article-67/paragraph-2.legacy-4",
   "article-67/paragraph-2.legacy-5", "article-67/paragraph-2.legacy-6",
   "article-67/paragraph-2.legacy-7", "article-67/paragraph-2.e",
   "article-67/paragraph-2.zh", "article-67/paragraph-2.z",
   "article-67/paragraph-2.i", "article-67/paragraph-3"]

def article67ActiveSemanticProvisionIds : List String :=
  ["article-67/paragraph-1",
   "article-67/paragraph-1.1",
   "article-67/paragraph-2",
   "article-67/paragraph-2.a",
   "article-67/paragraph-2.b",
   "article-67/paragraph-2.v",
   "article-67/paragraph-2.g",
   "article-67/paragraph-2.d",
   "article-67/paragraph-2.e",
   "article-67/paragraph-2.zh",
   "article-67/paragraph-2.z",
   "article-67/paragraph-2.i",
   "article-67/paragraph-3"]

theorem article67_semantic_inventory_matches_structural_coverage :
    article67SemanticProvisionIds = RFElectionLaw.article67Coverage.expectedProvisionIds := by
  decide

theorem article67_repealed_legacy_rows_are_not_active :
    article67ActiveSemanticProvisionIds.length = 13 := by
  decide

theorem article67_structural_coverage_is_valid :
    RFElectionLaw.article67Coverage.valid = true := by
  decide

/-! The 2026 amendment is applicable to election/referendum relations
arising from elections/referenda appointed after Federal Law No. 130-FZ
entered into force. Older appointments retain the prior statutory regime. -/

def article67ElectronicProtocolAuthorisationAssessment
    (electronicProtocolUsed : Bool)
    (electionAppointedAfter130FZEntryIntoForce : Option Bool)
    (organisingCommissionDecisionExists : Option Bool)
    (cecElectronicProtocolProcedureFollowed : Option Bool)
    (previousRegimeRequirementsSatisfied : Option Bool) : Assessment :=
  if !electronicProtocolUsed then .notApplicable
  else
    match electionAppointedAfter130FZEntryIntoForce with
    | some true =>
        allRequired [organisingCommissionDecisionExists,
          cecElectronicProtocolProcedureFollowed]
    | some false => assessmentOf previousRegimeRequirementsSatisfied
    | none => .unresolved

structure Article67ProtocolCase where
  prescribedProtocolFormUsed : Option Bool
  allStatutoryRowsPresent : Option Bool
  valuesEnteredAsDigits : Option Bool
  valuesEnteredInWords : Option Bool
  twoCopiesPrepared : Option Bool
  precinctAndElectionIdentifiersPresent : Option Bool
  signatureDateAndTimePresent : Option Bool
  allRequiredDecisiveSignaturesPresent : Option Bool
  paperProtocol : Bool
  electronicProtocol : Bool
  electronicProtocolRegimeAssessment : Assessment
  commissionSealPresent : Option Bool
  deriving Repr

def article67ProtocolFormatAssessment (caseData : Article67ProtocolCase) : Assessment :=
  if caseData.paperProtocol && !caseData.electronicProtocol then
    assessmentOf caseData.commissionSealPresent
  else if caseData.electronicProtocol && !caseData.paperProtocol then
    caseData.electronicProtocolRegimeAssessment
  else
    .violated

def article67ProtocolAssessment (caseData : Article67ProtocolCase) : Assessment :=
  allRequired
    [caseData.prescribedProtocolFormUsed, caseData.allStatutoryRowsPresent,
     caseData.valuesEnteredAsDigits, caseData.valuesEnteredInWords,
     caseData.twoCopiesPrepared, caseData.precinctAndElectionIdentifiersPresent,
     caseData.signatureDateAndTimePresent,
     caseData.allRequiredDecisiveSignaturesPresent,
     assessmentAsRequiredFact (article67ProtocolFormatAssessment caseData)]

theorem article67_paper_protocol_requires_commission_seal :
    article67ProtocolAssessment
      { prescribedProtocolFormUsed := some true, allStatutoryRowsPresent := some true,
        valuesEnteredAsDigits := some true, valuesEnteredInWords := some true,
        twoCopiesPrepared := some true, precinctAndElectionIdentifiersPresent := some true,
        signatureDateAndTimePresent := some true, allRequiredDecisiveSignaturesPresent := some true,
        paperProtocol := true, electronicProtocol := false,
        electronicProtocolRegimeAssessment := .notApplicable,
        commissionSealPresent := some false } = .violated ∧
    article67ProtocolAssessment
      { prescribedProtocolFormUsed := some true, allStatutoryRowsPresent := some true,
        valuesEnteredAsDigits := some true, valuesEnteredInWords := some true,
        twoCopiesPrepared := some true, precinctAndElectionIdentifiersPresent := some true,
        signatureDateAndTimePresent := some true, allRequiredDecisiveSignaturesPresent := some true,
        paperProtocol := false, electronicProtocol := true,
        electronicProtocolRegimeAssessment := .satisfied,
        commissionSealPresent := none } = .satisfied := by
  decide

def article67ProtocolNumbersComplete
    (writtenInDigits writtenInWords : Bool) : Bool :=
  writtenInDigits && writtenInWords

theorem article67_130fz_electronic_protocol_transition_is_explicit :
    article67ElectronicProtocolAuthorisationAssessment true (some true)
      (some true) (some true) none = .satisfied ∧
    article67ElectronicProtocolAuthorisationAssessment true (some true)
      (some false) (some true) none = .violated ∧
    article67ElectronicProtocolAuthorisationAssessment true (some false)
      none none (some true) = .satisfied ∧
    article67ElectronicProtocolAuthorisationAssessment true none
      (some true) (some true) none = .unresolved ∧
    article67ElectronicProtocolAuthorisationAssessment false none
      none none none = .notApplicable := by
  decide

theorem article67_protocol_requires_both_numeric_representations :
    article67ProtocolNumbersComplete true true = true ∧
    article67ProtocolNumbersComplete true false = false ∧
    article67ProtocolNumbersComplete false true = false := by
  decide

end RFElectionLaw.Article67Semantics
