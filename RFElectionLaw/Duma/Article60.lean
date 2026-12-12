import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 60 of Federal Law No. 20-FZ.
Title: Опубликование (обнародование) результатов опросов общественного мнения.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision and are not promoted to top-level provisions.
-/

def dumaArticle60NormP1 : Norm := {
  kind := .effect,
  who := "Редакции средств массовой информации; граждане и организации, публикующие результаты опросов общественного мнения",
  what := "1. Опубликование (обнародование) результатов опросов общественного мнения, связанных с выборами депутатов Государственной Думы, является разновидностью информирования избирателей.",
  quote := "1. Опубликование (обнародование) результатов опросов общественного мнения, связанных с выборами депутатов Государственной Дум"
}

def dumaArticle60NormP2 : Norm := {
  kind := .duty,
  who := "Редакции средств массовой информации; граждане и организации, публикующие результаты опросов общественного мнения",
  what := "2. При опубликовании (обнародовании) результатов опросов общественного мнения, связанных с выборами депутатов Государственной Думы, редакции средств массовой информации, граждане и организации, публикующие (обнародующие) такие результаты, обязаны указывать организацию, проводившую опрос, время его проведения, число опрошенных (выборку), метод сбора информации, регион, где проводился опрос, точную формулировку вопроса, статистическую оценку возможной погрешности, лицо (лиц), заказавшее (заказавших) проведение опроса и оплатившее (оплативших) указанную публикацию (указанное обнародование).",
  quote := "2. При опубликовании (обнародовании) результатов опросов общественного мнения, связанных с выборами депутатов Государственной"
}

def dumaArticle60NormP3 : Norm := {
  kind := .prohibition,
  who := "Редакции средств массовой информации; граждане и организации, публикующие результаты опросов общественного мнения",
  what := "3. В течение пяти дней, предшествующих дню (последнему дню) голосования, и до момента окончания голосования на территории Российской Федерации, а при проведении дополнительных выборов депутатов Государственной Думы на территории соответствующего одномандатного избирательного округа в день (последний день) голосования запрещается опубликование (обнародование) результатов опросов общественного мнения, прогнозов результатов выборов депутатов Государственной Думы, иных исследований, связанных с указанными выборами, в том числе их размещение в информационно-телекоммуникационных сетях, доступ к которым не ограничен определенным кругом лиц (включая сеть \"Интернет\"). (В редакции федеральных законов от 31.07.2020 № 267-ФЗ, от 15.05.2024 № 99-ФЗ)",
  quote := "3. В течение пяти дней, предшествующих дню (последнему дню) голосования, и до момента окончания голосования на территории Рос"
}

def dumaArticle60OpinionPollPublicationProhibitionLeadDays : Nat := 5
theorem duma_article60_opinion_poll_prohibition_period : dumaArticle60OpinionPollPublicationProhibitionLeadDays = 5 := by decide

def dumaArticle60Coverage : ArticleCoverage := {
  articleNumber := 60,
  expectedProvisionIds := ["article-60/paragraph-1", "article-60/paragraph-2", "article-60/paragraph-3"],
  provisions := [
    { id := "article-60/paragraph-1", status := .active, rules := [dumaArticle60NormP1] },
    { id := "article-60/paragraph-2", status := .active, rules := [dumaArticle60NormP2] },
    { id := "article-60/paragraph-3", status := .active, rules := [dumaArticle60NormP3] }
  ]
}

theorem dumaArticle60Coverage_complete : dumaArticle60Coverage.complete = true := by decide

theorem dumaArticle60Coverage_valid : dumaArticle60Coverage.valid = true := by decide

end RFElectionLaw.Duma
