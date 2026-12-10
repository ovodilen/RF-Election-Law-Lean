/-!
A small typed kernel for the legal-source inventory.

This module models bibliographic records only. It does not claim that a
record's text has been ingested or that any legal proposition has been
formalized.
-/

namespace RFElectionLaw

inductive Jurisdiction where
  | federal
  | tver
  deriving DecidableEq, Repr

inductive CoverageStage where
  | discovered
  | metadataChecked
  | officialTextLocated
  | textArchived
  | structurallyParsed
  | normsFormalized
  | proofsChecked
  deriving DecidableEq, Repr

structure ActRecord where
  id : String
  jurisdiction : Jurisdiction
  citation : String
  title : String
  adoptedOn : String
  stage : CoverageStage
  deriving Repr

def constitutionRF : ActRecord :=
  { id := "constitution-rf"
    jurisdiction := .federal
    citation := "Конституция Российской Федерации"
    title := "Конституция Российской Федерации"
    adoptedOn := "1993-12-12"
    stage := .metadataChecked }

def guarantees67 : ActRecord :=
  { id := "fz-67-2002"
    jurisdiction := .federal
    citation := "Федеральный закон от 12.06.2002 № 67-ФЗ"
    title := "Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации"
    adoptedOn := "2002-06-12"
    stage := .discovered }

def presidentialElections19 : ActRecord :=
  { id := "fz-19-2003"
    jurisdiction := .federal
    citation := "Федеральный закон от 10.01.2003 № 19-ФЗ"
    title := "О выборах Президента Российской Федерации"
    adoptedOn := "2003-01-10"
    stage := .metadataChecked }

def dumaElections20 : ActRecord :=
  { id := "fz-20-2014-gd"
    jurisdiction := .federal
    citation := "Федеральный закон от 22.02.2014 № 20-ФЗ"
    title := "О выборах депутатов Государственной Думы Федерального Собрания Российской Федерации"
    adoptedOn := "2014-02-22"
    stage := .metadataChecked }

def referendum5 : ActRecord :=
  { id := "fkz-5-2004-referendum"
    jurisdiction := .federal
    citation := "Федеральный конституционный закон от 28.06.2004 № 5-ФКЗ"
    title := "О референдуме Российской Федерации"
    adoptedOn := "2004-06-28"
    stage := .metadataChecked }

def tverElectoralCode : ActRecord :=
  { id := "tver-code-20-zo-2003"
    jurisdiction := .tver
    citation := "Закон Тверской области от 07.04.2003 № 20-ЗО"
    title := "Избирательный кодекс Тверской области"
    adoptedOn := "2003-04-07"
    stage := .metadataChecked }

def bootstrapRecords : List ActRecord :=
  [ constitutionRF
  , guarantees67
  , presidentialElections19
  , dumaElections20
  , referendum5
  , tverElectoralCode
  ]

def idsUnique : List ActRecord → Bool
  | [] => true
  | item :: rest =>
      !(rest.any (fun other => other.id == item.id)) && idsUnique rest

theorem bootstrapRecords_have_unique_ids :
    idsUnique bootstrapRecords = true := by
  decide

theorem bootstrapRecords_have_six_records :
    bootstrapRecords.length = 6 := by
  rfl

end RFElectionLaw
