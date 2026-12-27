import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 104 of Federal Law No. 20-FZ.
Title: Порядок вступления в силу настоящего Федерального закона.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
The three commencement and temporal-scope provisions are kept separate; the enactment signature is not modeled as a Norm.
-/

def dumaArticle104NormP1 : Norm := {
  kind := .procedure,
  who := "Российская Федерация; Президент Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "1. Настоящий Федеральный закон вступает в силу со дня его официального опубликования, за исключением статьи 103 настоящего Федерального закона.",
  quote := "1. Настоящий Федеральный закон вступает в силу со дня его официального опубликования, за исключением статьи 103 настоящего Федерального закона."
}

def dumaArticle104NormP2 : Norm := {
  kind := .effect,
  who := "Российская Федерация; Президент Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "2. Статья 103 настоящего Федерального закона вступает в силу со дня прекращения полномочий Государственной Думы созыва, действующего на день вступления в силу настоящего Федерального закона.",
  quote := "2. Статья 103 настоящего Федерального закона вступает в силу со дня прекращения полномочий Государственной Думы созыва, действующего на день вступления в силу настоящего Федерального закона."
}

def dumaArticle104NormP3 : Norm := {
  kind := .effect,
  who := "Российская Федерация; Президент Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "3. Действие настоящего Федерального закона распространяется на выборы депутатов Государственной Думы созывов, избираемых после дня вступления в силу настоящего Федерального закона.",
  quote := "3. Действие настоящего Федерального закона распространяется на выборы депутатов Государственной Думы созывов, избираемых после дня вступления в силу настоящего Федерального закона."
}

def dumaArticle104Coverage : ArticleCoverage := {
  articleNumber := 104,
  expectedProvisionIds := ["article-104/paragraph-1", "article-104/paragraph-2", "article-104/paragraph-3"],
  provisions := [
    { id := "article-104/paragraph-1", status := .active, rules := [dumaArticle104NormP1] },
    { id := "article-104/paragraph-2", status := .active, rules := [dumaArticle104NormP2] },
    { id := "article-104/paragraph-3", status := .active, rules := [dumaArticle104NormP3] }
  ]
}

theorem dumaArticle104Coverage_complete : dumaArticle104Coverage.complete = true := by decide

theorem dumaArticle104Coverage_valid : dumaArticle104Coverage.valid = true := by decide

end RFElectionLaw.Duma
