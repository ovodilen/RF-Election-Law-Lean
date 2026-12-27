import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 10 of Federal Law No. 20-FZ.
Title: Финансирование выборов депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle10NormP1 : Norm := {
  kind := .duty,
  who := "Федеральный бюджет; политические партии; кандидаты по одномандатным округам; региональные отделения политических партий",
  what := "1. Финансирование мероприятий, связанных с подготовкой и проведением выборов депутатов Государственной Думы, осуществляется за счет средств федерального бюджета.",
  quote := "1. Финансирование мероприятий, связанных с подготовкой и проведением выборов депутатов Государственной Думы, осуществляется за счет средств федерального бюджета."
}

def dumaArticle10NormP2 : Norm := {
  kind := .duty,
  who := "Федеральный бюджет; политические партии; кандидаты по одномандатным округам; региональные отделения политических партий",
  what := "2. Политическая партия, выдвинувшая федеральный список кандидатов, кандидат, выдвинутый по одномандатному избирательному округу, обязаны создать избирательные фонды для финансирования своих избирательных кампаний. В случаях, предусмотренных настоящим Федеральным законом, региональное отделение политической партии, выдвинувшей федеральный список кандидатов, вправе по решению уполномоченного уставом политической партии руководящего органа политической партии создать избирательный фонд для финансирования избирательной кампании политической партии.",
  quote := "2. Политическая партия, выдвинувшая федеральный список кандидатов, кандидат, выдвинутый по одномандатному избирательному округу, обязаны создать избирательные фонды для финансирования своих избирательных кампаний. В случаях, предусмотренных настоящим Федеральным законом, региональное отделение политической партии, выдвинувшей федеральный список кандидатов, вправе по решению уполномоченного уставом политической партии руководящего органа политической партии создать избирательный фонд для финансирования избирательной кампании политической партии."
}

def dumaArticle10Coverage : ArticleCoverage := {
  articleNumber := 10,
  expectedProvisionIds := ["article-10/paragraph-1", "article-10/paragraph-2"],
  provisions := [
    { id := "article-10/paragraph-1", status := .active, rules := [dumaArticle10NormP1] },
    { id := "article-10/paragraph-2", status := .active, rules := [dumaArticle10NormP2] }
  ]
}

theorem dumaArticle10Coverage_complete : dumaArticle10Coverage.complete = true := by decide

theorem dumaArticle10Coverage_valid : dumaArticle10Coverage.valid = true := by decide

end RFElectionLaw.Duma
