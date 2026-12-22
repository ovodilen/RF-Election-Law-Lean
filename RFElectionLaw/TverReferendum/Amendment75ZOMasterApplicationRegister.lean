/-!
LEGACY ARCHIVAL MODULE — NOT CURRENT NORMATIVE EVIDENCE.

Retained to preserve pre-policy work only. The contents must not be used as
validated wording, amendment application, or a current consolidated edition
until revalidated from pravo.gov.ru, consultant.ru or garant.ru.
-/

import RFElectionLaw.TverReferendum.Amendment75ZOArticles51_55_Appendices1_2

namespace RFElectionLaw.TverReferendum

/-!
Master accounting register for all 43 numbered operations of Tver Oblast
Law No. 75-ZO of 7 December 2026.

The register groups six separately documented derived revision packages.
It tracks 41 fully applied operations, one partially applied operation
(operation 32, subclause «г»), and one held operation (operation 1).
No historical article snapshot is rewritten, and no consolidated current
edition is claimed. The two unresolved source-form mismatches are preserved
as explicit holds rather than normalized by inference. For operation 32(г), a second independent secondary text (LawMix transcription of the 2015 Law No. 40-ZO) also reproduces the instrumental phrase «Федеральным законом» introduced into Article 40(9); this is not the official 2015 publication copy.

The base MHTML source is unauthenticated; the archived 75-ZO PDF was retrieved
over HTTP without TLS authentication.
-/

inductive TverReferendum75ZOMasterApplicationStatus where
  | applied
  | partiallyApplied
  | heldSourceMismatch
  deriving BEq, DecidableEq, Repr

structure TverReferendum75ZOMasterOperation where
  operationItem : Nat
  articleLabel : String
  batchId : String
  sourcePages : List Nat
  status : TverReferendum75ZOMasterApplicationStatus
  revisionRecordCount : Nat
  referenceOccurrencesReplaced : Nat
  deriving Repr

def tverReferendum75ZOMasterOperations : List TverReferendum75ZOMasterOperation := [
  { operationItem := 1, articleLabel := "1", batchId := "tver-referendum-75-zo-articles-1-10", sourcePages := [1], status := .heldSourceMismatch, revisionRecordCount := 1, referenceOccurrencesReplaced := 0 },
  { operationItem := 2, articleLabel := "2", batchId := "tver-referendum-75-zo-articles-1-10", sourcePages := [1, 2], status := .applied, revisionRecordCount := 7, referenceOccurrencesReplaced := 2 },
  { operationItem := 3, articleLabel := "4", batchId := "tver-referendum-75-zo-articles-1-10", sourcePages := [2], status := .applied, revisionRecordCount := 2, referenceOccurrencesReplaced := 2 },
  { operationItem := 4, articleLabel := "7", batchId := "tver-referendum-75-zo-articles-1-10", sourcePages := [2], status := .applied, revisionRecordCount := 2, referenceOccurrencesReplaced := 2 },
  { operationItem := 5, articleLabel := "8", batchId := "tver-referendum-75-zo-articles-1-10", sourcePages := [2], status := .applied, revisionRecordCount := 2, referenceOccurrencesReplaced := 2 },
  { operationItem := 6, articleLabel := "9", batchId := "tver-referendum-75-zo-articles-1-10", sourcePages := [2], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 7, articleLabel := "11", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [2], status := .applied, revisionRecordCount := 6, referenceOccurrencesReplaced := 7 },
  { operationItem := 8, articleLabel := "12", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [2], status := .applied, revisionRecordCount := 5, referenceOccurrencesReplaced := 5 },
  { operationItem := 9, articleLabel := "13", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [2], status := .applied, revisionRecordCount := 8, referenceOccurrencesReplaced := 11 },
  { operationItem := 10, articleLabel := "14", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [3], status := .applied, revisionRecordCount := 3, referenceOccurrencesReplaced := 3 },
  { operationItem := 11, articleLabel := "14¹", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [3], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 2 },
  { operationItem := 12, articleLabel := "15", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [3], status := .applied, revisionRecordCount := 3, referenceOccurrencesReplaced := 4 },
  { operationItem := 13, articleLabel := "16", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [3], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 14, articleLabel := "17", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [3], status := .applied, revisionRecordCount := 3, referenceOccurrencesReplaced := 4 },
  { operationItem := 15, articleLabel := "19", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [3], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 16, articleLabel := "20", batchId := "tver-referendum-75-zo-articles-11-20", sourcePages := [4], status := .applied, revisionRecordCount := 5, referenceOccurrencesReplaced := 3 },
  { operationItem := 17, articleLabel := "22", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [4, 5], status := .applied, revisionRecordCount := 10, referenceOccurrencesReplaced := 5 },
  { operationItem := 18, articleLabel := "24", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [5], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 19, articleLabel := "25", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [5], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 0 },
  { operationItem := 20, articleLabel := "26", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [5, 6], status := .applied, revisionRecordCount := 4, referenceOccurrencesReplaced := 3 },
  { operationItem := 21, articleLabel := "27", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [6], status := .applied, revisionRecordCount := 4, referenceOccurrencesReplaced := 3 },
  { operationItem := 22, articleLabel := "28", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [6], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 3 },
  { operationItem := 23, articleLabel := "29", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [6], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 24, articleLabel := "30", batchId := "tver-referendum-75-zo-articles-21-30", sourcePages := [6], status := .applied, revisionRecordCount := 2, referenceOccurrencesReplaced := 2 },
  { operationItem := 25, articleLabel := "31", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [6], status := .applied, revisionRecordCount := 2, referenceOccurrencesReplaced := 2 },
  { operationItem := 26, articleLabel := "32", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [6], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 27, articleLabel := "34", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [6], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 28, articleLabel := "35", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [7], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 0 },
  { operationItem := 29, articleLabel := "37", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [7, 8], status := .applied, revisionRecordCount := 6, referenceOccurrencesReplaced := 1 },
  { operationItem := 30, articleLabel := "38", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [8], status := .applied, revisionRecordCount := 3, referenceOccurrencesReplaced := 0 },
  { operationItem := 31, articleLabel := "39", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [8], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 32, articleLabel := "40", batchId := "tver-referendum-75-zo-articles-31-40", sourcePages := [8, 9], status := .partiallyApplied, revisionRecordCount := 4, referenceOccurrencesReplaced := 3 },
  { operationItem := 33, articleLabel := "41", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [9, 10], status := .applied, revisionRecordCount := 3, referenceOccurrencesReplaced := 1 },
  { operationItem := 34, articleLabel := "42", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [10, 11], status := .applied, revisionRecordCount := 8, referenceOccurrencesReplaced := 5 },
  { operationItem := 35, articleLabel := "42.1", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [11], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 36, articleLabel := "44", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [11], status := .applied, revisionRecordCount := 3, referenceOccurrencesReplaced := 4 },
  { operationItem := 37, articleLabel := "45", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [11], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 0 },
  { operationItem := 38, articleLabel := "46", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [11, 12], status := .applied, revisionRecordCount := 10, referenceOccurrencesReplaced := 11 },
  { operationItem := 39, articleLabel := "47", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [12, 13], status := .applied, revisionRecordCount := 7, referenceOccurrencesReplaced := 7 },
  { operationItem := 40, articleLabel := "50", batchId := "tver-referendum-75-zo-articles-41-50", sourcePages := [13], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 0 },
  { operationItem := 41, articleLabel := "51", batchId := "tver-referendum-75-zo-articles-51-55-appendices", sourcePages := [13], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 42, articleLabel := "53", batchId := "tver-referendum-75-zo-articles-51-55-appendices", sourcePages := [14], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 },
  { operationItem := 43, articleLabel := "54", batchId := "tver-referendum-75-zo-articles-51-55-appendices", sourcePages := [14], status := .applied, revisionRecordCount := 1, referenceOccurrencesReplaced := 1 }
]

def tverReferendum75ZOMasterOperationItems : List Nat :=
  [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43]

def tverReferendum75ZOMasterOperationCount : Nat :=
  tverReferendum75ZOMasterOperations.length

def tverReferendum75ZOMasterFullyAppliedCount : Nat :=
  (tverReferendum75ZOMasterOperations.filter
    (fun row => row.status == .applied)).length

def tverReferendum75ZOMasterPartiallyAppliedCount : Nat :=
  (tverReferendum75ZOMasterOperations.filter
    (fun row => row.status == .partiallyApplied)).length

def tverReferendum75ZOMasterHeldCount : Nat :=
  (tverReferendum75ZOMasterOperations.filter
    (fun row => row.status == .heldSourceMismatch)).length

def tverReferendum75ZOMasterRevisionRecordCount : Nat :=
  (tverReferendum75ZOMasterOperations.map
    (fun row => row.revisionRecordCount)).foldl (· + ·) 0

def tverReferendum75ZOMasterReferenceOccurrenceCount : Nat :=
  (tverReferendum75ZOMasterOperations.map
    (fun row => row.referenceOccurrencesReplaced)).foldl (· + ·) 0

def tverReferendum75ZOMasterSourceMismatchCount : Nat := 2

def tverReferendum75ZOMasterOperation32SecondaryCorroboratingSourceCount : Nat := 2

def tverReferendum75ZOMasterBaseSnapshotAuthenticated : Bool := false
def tverReferendum75ZOMasterCurrentEditionProven : Bool := false

theorem tverReferendum75ZOMaster_operation_count :
    tverReferendum75ZOMasterOperationCount = 43 := by decide

theorem tverReferendum75ZOMaster_operation_items :
    tverReferendum75ZOMasterOperationItems = (List.range 43).map (· + 1) := by rfl

theorem tverReferendum75ZOMaster_fully_applied_count :
    tverReferendum75ZOMasterFullyAppliedCount = 41 := by decide

theorem tverReferendum75ZOMaster_partially_applied_count :
    tverReferendum75ZOMasterPartiallyAppliedCount = 1 := by decide

theorem tverReferendum75ZOMaster_held_count :
    tverReferendum75ZOMasterHeldCount = 1 := by decide

theorem tverReferendum75ZOMaster_revision_record_count :
    tverReferendum75ZOMasterRevisionRecordCount = 131 := by decide

theorem tverReferendum75ZOMaster_reference_occurrence_count :
    tverReferendum75ZOMasterReferenceOccurrenceCount = 109 := by decide

theorem tverReferendum75ZOMaster_operation32_secondary_corroborating_source_count :
    tverReferendum75ZOMasterOperation32SecondaryCorroboratingSourceCount = 2 := by rfl

theorem tverReferendum75ZOMaster_source_mismatch_count :
    tverReferendum75ZOMasterSourceMismatchCount = 2 := by rfl

theorem tverReferendum75ZOMaster_not_authenticated :
    tverReferendum75ZOMasterBaseSnapshotAuthenticated = false := by rfl

theorem tverReferendum75ZOMaster_not_current_proven :
    tverReferendum75ZOMasterCurrentEditionProven = false := by rfl

end RFElectionLaw.TverReferendum
