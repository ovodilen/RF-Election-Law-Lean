/-!
Coverage states for each current law.

A recorded URL is not an archived legal text. The stages below make that
distinction explicit and keep the corpus honest until source files and Lean
formalizations actually exist.
-/

namespace RFElectionLaw

inductive CoverageStage where
  | locatorPending
  | locatorRecorded
  | textArchived
  | structureParsed
  | normsFormalized
  | proofsChecked
  deriving DecidableEq, BEq, Repr

structure CoverageRecord where
  actId : String
  stage : CoverageStage
  deriving Repr

def currentCoverage : List CoverageRecord :=
  [ { actId := "fz-67-2002", stage := .locatorRecorded }
  , { actId := "fz-19-2003", stage := .locatorRecorded }
  , { actId := "fz-20-2014-gd", stage := .locatorRecorded }
  , { actId := "fkz-5-2004-referendum", stage := .locatorRecorded }
  , { actId := "fz-20-2003-gas-vybory", stage := .locatorRecorded }
  , { actId := "fz-414-2021", stage := .locatorRecorded }
  , { actId := "fz-33-2025", stage := .locatorRecorded }
  , { actId := "tver-code-20-zo-2003", stage := .locatorRecorded }
  , { actId := "tver-referendum-law-26-zo-2007", stage := .locatorPending }
  , { actId := "tver-local-referendum-law-70-zo-2018", stage := .locatorPending }
  ]

def coverageCount (target : CoverageStage) : Nat :=
  (currentCoverage.filter (fun record => record.stage == target)).length

def coverageIdsUnique : List CoverageRecord → Bool
  | [] => true
  | record :: rest =>
      !(rest.any (fun other => other.actId == record.actId)) &&
      coverageIdsUnique rest

theorem currentCoverage_has_unique_ids :
    coverageIdsUnique currentCoverage = true := by
  decide

theorem currentCoverage_has_ten_records :
    currentCoverage.length = 10 := by
  rfl

theorem eight_official_locators_are_recorded :
    coverageCount .locatorRecorded = 8 := by
  decide

theorem two_official_locators_are_pending :
    coverageCount .locatorPending = 2 := by
  decide

theorem no_official_texts_are_archived_yet :
    coverageCount .textArchived = 0 := by
  decide

theorem no_norms_are_formalized_yet :
    coverageCount .normsFormalized = 0 := by
  decide

end RFElectionLaw
