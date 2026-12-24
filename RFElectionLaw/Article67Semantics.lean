import RFElectionLaw.Article67
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 67 of Federal Law No. 67-FZ.

The protocol is modelled as a legally constrained record: prescribed fields,
two copies, identifiers and timestamps, signatures, applicable paper seal,
and numerical values written both in digits and words. Repealed legacy
fields remain inventoried but are not assigned current legal effect.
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
  article67SemanticProvisionIds.filter fun id =>
    !id.startsWith "article-67/paragraph-2.legacy-"

theorem article67_semantic_inventory_matches_structural_coverage :
    article67SemanticProvisionIds = RFElectionLaw.article67Coverage.expectedProvisionIds := by
  decide

theorem article67_repealed_legacy_rows_are_not_active :
    article67ActiveSemanticProvisionIds.length = 13 := by
  decide

theorem article67_structural_coverage_is_valid :
    RFElectionLaw.article67Coverage.valid = true := by
  decide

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
  commissionSealPresent : Option Bool
  deriving Repr

def article67ProtocolAssessment (caseData : Article67ProtocolCase) : Assessment :=
  allRequired
    [caseData.prescribedProtocolFormUsed, caseData.allStatutoryRowsPresent,
     caseData.valuesEnteredAsDigits, caseData.valuesEnteredInWords,
     caseData.twoCopiesPrepared, caseData.precinctAndElectionIdentifiersPresent,
     caseData.signatureDateAndTimePresent,
     caseData.allRequiredDecisiveSignaturesPresent,
     if caseData.paperProtocol then caseData.commissionSealPresent else some true]

theorem article67_paper_protocol_requires_commission_seal :
    article67ProtocolAssessment
      { prescribedProtocolFormUsed := some true, allStatutoryRowsPresent := some true,
        valuesEnteredAsDigits := some true, valuesEnteredInWords := some true,
        twoCopiesPrepared := some true, precinctAndElectionIdentifiersPresent := some true,
        signatureDateAndTimePresent := some true, allRequiredDecisiveSignaturesPresent := some true,
        paperProtocol := true, commissionSealPresent := some false } = .violated ∧
    article67ProtocolAssessment
      { prescribedProtocolFormUsed := some true, allStatutoryRowsPresent := some true,
        valuesEnteredAsDigits := some true, valuesEnteredInWords := some true,
        twoCopiesPrepared := some true, precinctAndElectionIdentifiersPresent := some true,
        signatureDateAndTimePresent := some true, allRequiredDecisiveSignaturesPresent := some true,
        paperProtocol := false, commissionSealPresent := none } = .satisfied := by
  decide

def article67ProtocolNumbersComplete
    (writtenInDigits writtenInWords : Bool) : Bool :=
  writtenInDigits && writtenInWords

theorem article67_protocol_requires_both_numeric_representations :
    article67ProtocolNumbersComplete true true = true ∧
    article67ProtocolNumbersComplete true false = false ∧
    article67ProtocolNumbersComplete false true = false := by
  decide

end RFElectionLaw.Article67Semantics
