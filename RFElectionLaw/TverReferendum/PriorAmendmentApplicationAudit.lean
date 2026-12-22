/-!
LEGACY ARCHIVAL MODULE — NOT CURRENT NORMATIVE EVIDENCE.

Retained to preserve pre-policy work only. The contents must not be used as
validated wording, amendment application, or a current consolidated edition
until revalidated from pravo.gov.ru, consultant.ru or garant.ru.
-/

import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverReferendum

/-
  Application audit for the 21 numbered amendment operations in Laws No. 26-ZO
  (13.07.2022) and No. 83-ZO (25.12.2023) against the user-provided MHTML snapshot.

  The statuses distinguish text represented in the snapshot, a provision
  superseded by later amendment, and source conflicts that are not guessed.
  This registry does not assert a current consolidated edition.
-/

inductive PriorAmendmentApplicationStatus where
  | reflectedInSnapshot
  | supersededByLaterAmendment
  | partiallyReconciledSourceConflict
  deriving DecidableEq, Repr

structure PriorAmendmentApplication where
  publicationNumber : String
  item : Nat
  targetArticle : String
  sourcePages : List Nat
  status : PriorAmendmentApplicationStatus
  deriving Repr

def priorAmendmentApplications : List PriorAmendmentApplication := [
  { publicationNumber := "6900202207130015", item := 1, targetArticle := "3", sourcePages := [1], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 2, targetArticle := "14¹", sourcePages := [1], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 3, targetArticle := "17", sourcePages := [1], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 4, targetArticle := "22", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 5, targetArticle := "29", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 6, targetArticle := "35", sourcePages := [2], status := .supersededByLaterAmendment },
  { publicationNumber := "6900202207130015", item := 7, targetArticle := "42", sourcePages := [2, 3], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 8, targetArticle := "44", sourcePages := [3, 4], status := .partiallyReconciledSourceConflict },
  { publicationNumber := "6900202207130015", item := 9, targetArticle := "46", sourcePages := [4], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 10, targetArticle := "47", sourcePages := [4], status := .reflectedInSnapshot },
  { publicationNumber := "6900202207130015", item := 11, targetArticle := "48", sourcePages := [4], status := .partiallyReconciledSourceConflict },
  { publicationNumber := "6900202312260001", item := 1, targetArticle := "8", sourcePages := [1], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 2, targetArticle := "14¹", sourcePages := [1], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 3, targetArticle := "17", sourcePages := [1], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 4, targetArticle := "22", sourcePages := [1, 2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 5, targetArticle := "35", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 6, targetArticle := "37", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 7, targetArticle := "40", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 8, targetArticle := "41", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 9, targetArticle := "44", sourcePages := [2], status := .reflectedInSnapshot },
  { publicationNumber := "6900202312260001", item := 10, targetArticle := "46", sourcePages := [3], status := .reflectedInSnapshot }
]

def priorAmendmentApplicationCount : Nat := priorAmendmentApplications.length

def priorAmendmentReflectedCount : Nat :=
  (priorAmendmentApplications.filter
    (fun row => decide (row.status = .reflectedInSnapshot))).length

def priorAmendmentSupersededCount : Nat :=
  (priorAmendmentApplications.filter
    (fun row => decide (row.status = .supersededByLaterAmendment))).length

def priorAmendmentSourceConflictCount : Nat :=
  (priorAmendmentApplications.filter
    (fun row => decide (row.status = .partiallyReconciledSourceConflict))).length

theorem priorAmendmentApplicationCount_exact :
    priorAmendmentApplicationCount = 21 := by
  decide

theorem priorAmendmentReflectedCount_exact :
    priorAmendmentReflectedCount = 18 := by
  decide

theorem priorAmendmentSupersededCount_exact :
    priorAmendmentSupersededCount = 1 := by
  decide

theorem priorAmendmentSourceConflictCount_exact :
    priorAmendmentSourceConflictCount = 2 := by
  decide

end RFElectionLaw.TverReferendum
