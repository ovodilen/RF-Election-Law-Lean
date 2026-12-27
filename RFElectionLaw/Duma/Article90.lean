import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 90 of Federal Law No. 20-FZ.
Title: Установление общих результатов выборов депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
-/

def dumaArticle90NormP1 : Norm := {
  kind := .procedure,
  who := "Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; избиратели; политические партии; кандидаты",
  what := "1. Центральная избирательная комиссия Российской Федерации на основании своего протокола о результатах выборов по федеральному избирательному округу, своего решения о результатах выборов по федеральному избирательному округу, а также на основании протоколов и решений окружных избирательных комиссий о результатах выборов по одномандатным избирательным округам не позднее чем через две недели после дня голосования устанавливает общие результаты выборов депутатов Государственной Думы. (В редакции Федерального закона от 09.03.2016 № 66-ФЗ)",
  quote := "1. Центральная избирательная комиссия Российской Федерации на основании своего протокола о результатах выборов по федеральному избирательному округу, своего решения о результатах выборов по федеральному избирательному округу, а также на основании протоколов и решений окружных избирательных комиссий о результатах выборов по одномандатным избирательным округам не позднее чем через две недели после дня голосования устанавливает общие результаты выборов депутатов Государственной Думы. (В редакции Федерального закона от 09.03.2016 № 66-ФЗ)"
}

def dumaArticle90NormP2 : Norm := {
  kind := .effect,
  who := "Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; избиратели; политические партии; кандидаты",
  what := "2. Центральная избирательная комиссия Российской Федерации признает выборы по одномандатному избирательному округу недействительными в случае, если допущенные при проведении голосования или установлении итогов голосования, определении результатов выборов нарушения не позволяют с достоверностью определить результаты волеизъявления избирателей.",
  quote := "2. Центральная избирательная комиссия Российской Федерации признает выборы по одномандатному избирательному округу недействительными в случае, если допущенные при проведении голосования или установлении итогов голосования, определении результатов выборов нарушения не позволяют с достоверностью определить результаты волеизъявления избирателей."
}

def dumaArticle90OverallResultsDeadlineWeeks : Nat := 2
theorem duma_article90_overall_results_deadline : dumaArticle90OverallResultsDeadlineWeeks = 2 := by decide

def dumaArticle90Coverage : ArticleCoverage := {
  articleNumber := 90,
  expectedProvisionIds := ["article-90/paragraph-1", "article-90/paragraph-2"],
  provisions := [
    { id := "article-90/paragraph-1", status := .active, rules := [dumaArticle90NormP1] },
    { id := "article-90/paragraph-2", status := .active, rules := [dumaArticle90NormP2] }
  ]
}

theorem dumaArticle90Coverage_complete : dumaArticle90Coverage.complete = true := by decide

theorem dumaArticle90Coverage_valid : dumaArticle90Coverage.valid = true := by decide

end RFElectionLaw.Duma
