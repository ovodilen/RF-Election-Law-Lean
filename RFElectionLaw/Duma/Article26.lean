import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 26 of Federal Law No. 20-FZ.
Title: Статус членов избирательных комиссий.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle26NormP1 : Norm := {
  kind := .permission,
  who := "Политические партии; члены Центральной избирательной комиссии Российской Федерации и избирательных комиссий субъектов Российской Федерации",
  what := "1. Политическая партия со дня представления в Центральную избирательную комиссию Российской Федерации документов для регистрации федерального списка кандидатов вправе назначить одного члена Центральной избирательной комиссии Российской Федерации с правом совещательного голоса и по одному члену каждой избирательной комиссии субъекта Российской Федерации с правом совещательного голоса.",
  quote := "1. Политическая партия со дня представления в Центральную избирательную комиссию Российской Федерации документов для регистрации федерального списка кандидатов вправе назначить одного члена Центральной избирательной комиссии Российской Федерации с правом совещательного голоса и по одному члену каждой избирательной комиссии субъекта Российской Федерации с правом совещательного голоса."
}

def dumaArticle26NormP2 : Norm := {
  kind := .effect,
  who := "Политические партии; члены Центральной избирательной комиссии Российской Федерации и избирательных комиссий субъектов Российской Федерации",
  what := "2. Статус членов избирательных комиссий как с правом решающего голоса, так и с правом совещательного голоса устанавливается статьей 29 Федерального закона \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\".\n\n(Статья в редакции Федерального закона от 14.03.2022 № 60-ФЗ)",
  quote := "2. Статус членов избирательных комиссий как с правом решающего голоса, так и с правом совещательного голоса устанавливается статьей 29 Федерального закона \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\". (Статья в редакции Федерального закона от 14.03.2022 № 60-ФЗ)"
}

def dumaArticle26Coverage : ArticleCoverage := {
  articleNumber := 26,
  expectedProvisionIds := ["article-26/paragraph-1", "article-26/paragraph-2"],
  provisions := [
    { id := "article-26/paragraph-1", status := .active, rules := [dumaArticle26NormP1] },
    { id := "article-26/paragraph-2", status := .active, rules := [dumaArticle26NormP2] }
  ]
}

theorem dumaArticle26Coverage_complete : dumaArticle26Coverage.complete = true := by decide

theorem dumaArticle26Coverage_valid : dumaArticle26Coverage.valid = true := by decide

end RFElectionLaw.Duma
