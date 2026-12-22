/-!
Generated from data/coverage.json by tools/generate_lean_registers.py.
Edit the JSON source of truth, then regenerate this module.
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
  [
    { actId := "fz-67-2002", stage := .locatorRecorded },
    { actId := "fz-19-2003", stage := .locatorRecorded },
    { actId := "fz-20-2014-gd", stage := .locatorRecorded },
    { actId := "fkz-5-2004-referendum", stage := .locatorRecorded },
    { actId := "fz-20-2003-gas-vybory", stage := .locatorRecorded },
    { actId := "fz-414-2021", stage := .locatorRecorded },
    { actId := "fz-33-2025", stage := .locatorRecorded },
    { actId := "tver-code-20-zo-2003", stage := .locatorRecorded },
    { actId := "tver-referendum-law-26-zo-2007", stage := .locatorPending },
    { actId := "tver-local-referendum-law-70-zo-2018", stage := .locatorRecorded }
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

theorem currentCoverage_has_10_records :
    currentCoverage.length = 10 := by
  decide

theorem coverageCount_locatorPending_is_1 :
    coverageCount .locatorPending = 1 := by
  decide

theorem coverageCount_locatorRecorded_is_9 :
    coverageCount .locatorRecorded = 9 := by
  decide

theorem coverageCount_textArchived_is_0 :
    coverageCount .textArchived = 0 := by
  decide

theorem coverageCount_structureParsed_is_0 :
    coverageCount .structureParsed = 0 := by
  decide

theorem coverageCount_normsFormalized_is_0 :
    coverageCount .normsFormalized = 0 := by
  decide

theorem coverageCount_proofsChecked_is_0 :
    coverageCount .proofsChecked = 0 := by
  decide

end RFElectionLaw
