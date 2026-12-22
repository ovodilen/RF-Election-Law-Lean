import RFElectionLaw.TverReferendum.Amendment75ZO

/-!
LEGACY ARCHIVAL MODULE — NOT CURRENT NORMATIVE EVIDENCE.

Retained to preserve pre-policy work only. The contents must not be used as
validated wording, amendment application, or a current consolidated edition
until revalidated from pravo.gov.ru, consultant.ru or garant.ru.
-/

namespace RFElectionLaw.TverReferendum

/-
  Provision-locator audit for the 43 numbered operations in Tver Oblast Law
  No. 75-ZO of 7 December 2026.

  The target IDs are linked to the existing Articles 1–55 packages derived
  from the user-supplied MHTML snapshot. That snapshot's amendment notes run
  only through 25 December 2023, and its origin is not authenticated.

  This module does not apply the 2026 operations to the historical article
  quotations and does not prove a current consolidated edition. It records
  only provision locators and insertion anchors; the legal application status
  remains notAppliedToPre75ZOSnapshot for all 43 operations.
-/

inductive Amendment75ZOApplicationStatus where
  | notAppliedToPre75ZOSnapshot
  deriving BEq, DecidableEq, Repr

structure Amendment75ZOApplication where
  item : Nat
  articleLabel : String
  sourcePages : List Nat
  targetProvisionIds : List String
  insertionAnchors : List String
  status : Amendment75ZOApplicationStatus
  deriving Repr

def amendment75ZOApplications : List Amendment75ZOApplication := [
  { item := 1, articleLabel := "1", sourcePages := [1], targetProvisionIds := ["article-1/body-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 2, articleLabel := "2", sourcePages := [1, 2], targetProvisionIds := ["article-2/paragraph-2/definition-16", "article-2/paragraph-2/definition-17", "article-2/paragraph-2/definition-20", "article-2/paragraph-2/definition-21", "article-2/paragraph-2/definition-23", "article-2/paragraph-2/definition-24"], insertionAnchors := ["article-2/paragraph-2"], status := .notAppliedToPre75ZOSnapshot },
  { item := 3, articleLabel := "4", sourcePages := [2], targetProvisionIds := ["article-4/paragraph-1-1", "article-4/paragraph-5"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 4, articleLabel := "7", sourcePages := [2], targetProvisionIds := ["article-7/paragraph-2", "article-7/paragraph-7"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 5, articleLabel := "8", sourcePages := [2], targetProvisionIds := ["article-8/paragraph-1", "article-8/paragraph-4"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 6, articleLabel := "9", sourcePages := [2], targetProvisionIds := ["article-9/paragraph-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 7, articleLabel := "11", sourcePages := [2], targetProvisionIds := ["article-11/paragraph-4/subitem-а", "article-11/paragraph-5", "article-11/paragraph-7", "article-11/paragraph-9", "article-11/paragraph-11", "article-11/paragraph-12"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 8, articleLabel := "12", sourcePages := [2], targetProvisionIds := ["article-12/paragraph-2", "article-12/paragraph-4/block-1", "article-12/paragraph-4/block-3", "article-12/paragraph-7", "article-12/paragraph-8"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 9, articleLabel := "13", sourcePages := [2], targetProvisionIds := ["article-13/paragraph-10/subitem-в", "article-13/paragraph-10/subitem-г", "article-13/paragraph-10/subitem-е", "article-13/paragraph-10/subitem-и", "article-13/paragraph-10/subitem-к", "article-13/paragraph-10/subitem-л", "article-13/paragraph-10/subitem-м", "article-13/paragraph-11"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 10, articleLabel := "14", sourcePages := [3], targetProvisionIds := ["article-14/paragraph-1", "article-14/paragraph-7/subitem-б", "article-14/paragraph-7/subitem-ж"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 11, articleLabel := "14¹", sourcePages := [3], targetProvisionIds := ["article-14-1/body-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 12, articleLabel := "15", sourcePages := [3], targetProvisionIds := ["article-15/paragraph-3", "article-15/paragraph-4", "article-15/paragraph-7"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 13, articleLabel := "16", sourcePages := [3], targetProvisionIds := ["article-16/body-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 14, articleLabel := "17", sourcePages := [3], targetProvisionIds := ["article-17/paragraph-3", "article-17/paragraph-5", "article-17/paragraph-12.1/block-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 15, articleLabel := "19", sourcePages := [3], targetProvisionIds := ["article-19/body-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 16, articleLabel := "20", sourcePages := [4], targetProvisionIds := ["article-20/paragraph-3", "article-20/paragraph-8", "article-20/paragraph-9"], insertionAnchors := ["article-20/paragraph-9"], status := .notAppliedToPre75ZOSnapshot },
  { item := 17, articleLabel := "22", sourcePages := [4, 5], targetProvisionIds := ["article-22/paragraph-2-1", "article-22/paragraph-3", "article-22/paragraph-4", "article-22/paragraph-6", "article-22/paragraph-7-1", "article-22/paragraph-9/subitem-и", "article-22/paragraph-11-2", "article-22/paragraph-13", "article-22/paragraph-14", "article-22/paragraph-15"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 18, articleLabel := "24", sourcePages := [5], targetProvisionIds := ["article-24/paragraph-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 19, articleLabel := "25", sourcePages := [5], targetProvisionIds := ["article-25/paragraph-3"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 20, articleLabel := "26", sourcePages := [5, 6], targetProvisionIds := ["article-26/paragraph-2", "article-26/paragraph-4", "article-26/paragraph-6", "article-26/paragraph-7"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 21, articleLabel := "27", sourcePages := [6], targetProvisionIds := ["article-27/paragraph-5", "article-27/paragraph-6/subitem-е", "article-27/paragraph-6/subitem-и", "article-27/paragraph-8"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 22, articleLabel := "28", sourcePages := [6], targetProvisionIds := ["article-28/paragraph-4"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 23, articleLabel := "29", sourcePages := [6], targetProvisionIds := ["article-29/paragraph-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 24, articleLabel := "30", sourcePages := [6], targetProvisionIds := ["article-30/paragraph-11", "article-30/paragraph-13"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 25, articleLabel := "31", sourcePages := [6], targetProvisionIds := ["article-31/paragraph-4", "article-31/paragraph-8"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 26, articleLabel := "32", sourcePages := [6], targetProvisionIds := ["article-32/paragraph-7/block-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 27, articleLabel := "34", sourcePages := [6], targetProvisionIds := ["article-34/body-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 28, articleLabel := "35", sourcePages := [7], targetProvisionIds := ["article-35/paragraph-5"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 29, articleLabel := "37", sourcePages := [7, 8], targetProvisionIds := ["article-37/paragraph-4/subitem-б", "article-37/paragraph-4/subitem-о", "article-37/paragraph-9", "article-37/paragraph-9/block-1", "article-37/paragraph-10", "article-37/paragraph-11"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 30, articleLabel := "38", sourcePages := [8], targetProvisionIds := ["article-38/paragraph-8", "article-38/paragraph-9/block-1", "article-38/paragraph-10"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 31, articleLabel := "39", sourcePages := [8], targetProvisionIds := ["article-39/body-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 32, articleLabel := "40", sourcePages := [8, 9], targetProvisionIds := ["article-40/paragraph-1", "article-40/paragraph-2", "article-40/paragraph-7", "article-40/paragraph-9"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 33, articleLabel := "41", sourcePages := [9, 10], targetProvisionIds := ["article-41/paragraph-10", "article-41/paragraph-14"], insertionAnchors := ["article-41/paragraph-14"], status := .notAppliedToPre75ZOSnapshot },
  { item := 34, articleLabel := "42", sourcePages := [10, 11], targetProvisionIds := ["article-42/paragraph-1", "article-42/paragraph-3", "article-42/paragraph-9", "article-42/paragraph-11", "article-42/paragraph-11-2", "article-42/paragraph-11-3", "article-42/paragraph-12"], insertionAnchors := ["article-42/paragraph-11-3"], status := .notAppliedToPre75ZOSnapshot },
  { item := 35, articleLabel := "42.1", sourcePages := [11], targetProvisionIds := ["article-42.1/paragraph-3"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 36, articleLabel := "44", sourcePages := [11], targetProvisionIds := ["article-44/paragraph-2", "article-44/paragraph-8", "article-44/paragraph-8-1/subitem-в"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 37, articleLabel := "45", sourcePages := [11], targetProvisionIds := ["article-45/paragraph-1-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 38, articleLabel := "46", sourcePages := [11, 12], targetProvisionIds := ["article-46/paragraph-1", "article-46/paragraph-3", "article-46/paragraph-6/block-1", "article-46/paragraph-9", "article-46/paragraph-16", "article-46/paragraph-21", "article-46/paragraph-22", "article-46/paragraph-22-1", "article-46/paragraph-27", "article-46/paragraph-29"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 39, articleLabel := "47", sourcePages := [12, 13], targetProvisionIds := ["article-47/paragraph-2/block-1", "article-47/paragraph-3", "article-47/paragraph-5", "article-47/paragraph-6", "article-47/paragraph-7", "article-47/paragraph-9"], insertionAnchors := ["article-47/paragraph-3"], status := .notAppliedToPre75ZOSnapshot },
  { item := 40, articleLabel := "50", sourcePages := [13], targetProvisionIds := ["article-50/paragraph-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 41, articleLabel := "51", sourcePages := [13], targetProvisionIds := ["article-51/paragraph-6"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 42, articleLabel := "53", sourcePages := [14], targetProvisionIds := ["article-53/paragraph-1"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot },
  { item := 43, articleLabel := "54", sourcePages := [14], targetProvisionIds := ["article-54/body-1/subitem-д"], insertionAnchors := [], status := .notAppliedToPre75ZOSnapshot }
]

def amendment75ZOApplicationCount : Nat := amendment75ZOApplications.length
def amendment75ZOApplicationsMapped : Bool :=
  amendment75ZOApplications.all (fun row => !row.targetProvisionIds.isEmpty)
def amendment75ZOApplicationsNotApplied : Bool :=
  amendment75ZOApplications.all (fun row => row.status == .notAppliedToPre75ZOSnapshot)
def amendment75ZOTargetProvisionLinkCount : Nat :=
  (amendment75ZOApplications.map (fun row => row.targetProvisionIds.length)).foldl (· + ·) 0
def amendment75ZOInsertionAnchorLinkCount : Nat :=
  (amendment75ZOApplications.map (fun row => row.insertionAnchors.length)).foldl (· + ·) 0

theorem amendment75ZOApplicationCount_exact : amendment75ZOApplicationCount = 43 := by
  decide
theorem amendment75ZOApplicationsItemNumbers_exact :
    amendment75ZOApplications.map (fun row => row.item) =
      [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43] := by
  decide
theorem amendment75ZOApplicationsMapped_true : amendment75ZOApplicationsMapped = true := by
  decide
theorem amendment75ZOApplicationsNotApplied_true : amendment75ZOApplicationsNotApplied = true := by
  decide
theorem amendment75ZOTargetProvisionLinkCount_exact : amendment75ZOTargetProvisionLinkCount = 125 := by
  decide
theorem amendment75ZOInsertionAnchorLinkCount_exact : amendment75ZOInsertionAnchorLinkCount = 5 := by
  decide

end RFElectionLaw.TverReferendum
