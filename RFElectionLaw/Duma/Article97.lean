import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 97 of Federal Law No. 20-FZ.
Title: Дополнительные выборы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; full text is stored in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
-/

def dumaArticle97NormP1 : Norm := {
  kind := .procedure,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели",
  what := "1. В случае досрочного прекращения полномочий депутата Государственной Думы, избранного по одномандатному избирательному округу, Центральная избирательная комиссия Российской Федерации назначает в этом одномандатном избирательном округе дополнительные выборы депутата Государственной Думы. Голосование на таких дополнительных выборах проводится с учетом срока назначения выборов, предусмотренного частью 3 настоящей статьи, в ближайшее второе воскресенье сентября после указанного досрочного прекращения полномочий. (В редакции Федерального закона от 19.02.2018 № 30-ФЗ)",
  quote := "1. В случае досрочного прекращения полномочий депутата Государственной Думы, избранного по одномандатному избирательному окру"
}

def dumaArticle97NormP2 : Norm := {
  kind := .effect,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели",
  what := "2. Дополнительные выборы депутата Государственной Думы не назначаются и не проводятся в год, предшествующий году проведения основных выборов депутатов Государственной Думы, и в год проведения указанных выборов. (В редакции Федерального закона от 23.05.2025 № 115-ФЗ)",
  quote := "2. Дополнительные выборы депутата Государственной Думы не назначаются и не проводятся в год, предшествующий году проведения о"
}

def dumaArticle97NormP3 : Norm := {
  kind := .duty,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели",
  what := "3. Дополнительные выборы депутата Государственной Думы должны быть назначены не позднее чем за 85 дней до дня голосования.",
  quote := "3. Дополнительные выборы депутата Государственной Думы должны быть назначены не позднее чем за 85 дней до дня голосования."
}

def dumaArticle97NormP4 : Norm := {
  kind := .prohibition,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели",
  what := "4. Депутат Государственной Думы не может быть выдвинут кандидатом на дополнительных выборах депутата Государственной Думы.",
  quote := "4. Депутат Государственной Думы не может быть выдвинут кандидатом на дополнительных выборах депутата Государственной Думы."
}

def dumaArticle97NormP5 : Norm := {
  kind := .effect,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели",
  what := "5. При проведении дополнительных выборов депутата Государственной Думы полномочия окружной избирательной комиссии возлагаются на избирательную комиссию соответствующего субъекта Российской Федерации.",
  quote := "5. При проведении дополнительных выборов депутата Государственной Думы полномочия окружной избирательной комиссии возлагаются"
}

def dumaArticle97NormP6 : Norm := {
  kind := .duty,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; кандидаты; избиратели",
  what := "6. Выдвижение кандидатов по одномандатному избирательному округу, их регистрация и иные избирательные действия при проведении дополнительных выборов депутата Государственной Думы осуществляются в соответствии с настоящим Федеральным законом.",
  quote := "6. Выдвижение кандидатов по одномандатному избирательному округу, их регистрация и иные избирательные действия при проведении"
}

def dumaArticle97SupplementaryElectionAppointmentLeadDays : Nat := 85
theorem duma_article97_supplementary_election_lead_time : dumaArticle97SupplementaryElectionAppointmentLeadDays = 85 := by decide

def dumaArticle97Coverage : ArticleCoverage := {
  articleNumber := 97,
  expectedProvisionIds := ["article-97/paragraph-1", "article-97/paragraph-2", "article-97/paragraph-3", "article-97/paragraph-4", "article-97/paragraph-5", "article-97/paragraph-6"],
  provisions := [
    { id := "article-97/paragraph-1", status := .active, rules := [dumaArticle97NormP1] },
    { id := "article-97/paragraph-2", status := .active, rules := [dumaArticle97NormP2] },
    { id := "article-97/paragraph-3", status := .active, rules := [dumaArticle97NormP3] },
    { id := "article-97/paragraph-4", status := .active, rules := [dumaArticle97NormP4] },
    { id := "article-97/paragraph-5", status := .active, rules := [dumaArticle97NormP5] },
    { id := "article-97/paragraph-6", status := .active, rules := [dumaArticle97NormP6] }
  ]
}

theorem dumaArticle97Coverage_complete : dumaArticle97Coverage.complete = true := by decide

theorem dumaArticle97Coverage_valid : dumaArticle97Coverage.valid = true := by decide

end RFElectionLaw.Duma
