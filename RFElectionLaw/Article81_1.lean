import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional text-based formalization of Article 81¹ of Federal Law No. 67-FZ.
Title: О порядке применения статьи 10 настоящего Федерального закона.
Source SHA-256: 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is a secondary cross-check only; no official amendment binary is archived in this batch.
Technical identifiers for unnumbered text are repository identifiers, not statutory numbering.
Norm declarations retain the extracted text of each active structural unit; actor hints and classification are provisional.
The module does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article81_1NormP1 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии; органы государственной власти субъектов РФ и местного самоуправления",
  what := "Если срок полномочий органа государственной власти субъекта Российской Федерации или органа местного самоуправления либо депутатов указанных органов истекает после 31 декабря 2012 года, следующие выборы проводятся во второе воскресенье сентября года, в котором истекает указанный срок, а в год проведения выборов депутатов Государственной Думы Федерального Собрания Российской Федерации очередного созыва - в день голосования на указанных выборах. (В редакции Федерального закона от 05.04.2013 № 40-ФЗ)",
  quote := "Если срок полномочий органа государственной власти субъекта Российской Федерации или органа местного самоуправления либо депу"
}

def article81_1NormP2 : Norm := {
  kind := .effect,
  who := "Органы государственной власти субъектов РФ, органы местного самоуправления и депутаты указанных органов",
  what := "Сроки полномочий органов или депутатов, выборы которых в результате реализации пункта 1 настоящей статьи перенесены на более поздний срок, соответственно продлеваются, а сроки полномочий органов или депутатов, выборы которых в результате реализации указанного пункта перенесены на более ранний срок, соответственно сокращаются.",
  quote := "Сроки полномочий органов или депутатов, выборы которых в результате реализации пункта 1 настоящей статьи перенесены на более "
}

def article81_1NormP3 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии; органы государственной власти субъектов РФ и местного самоуправления",
  what := "Если выборы в орган государственной власти субъекта Российской Федерации или орган местного самоуправления проводились в соответствии с пунктом 5 или 5 1 статьи 10 настоящего Федерального закона в иной, чем второе воскресенье сентября, день, последующие выборы проводятся во второе воскресенье сентября года, в котором истекает срок полномочий этого органа, а в год проведения выборов депутатов Государственной Думы Федерального Собрания Российской Федерации - в день голосования на указанных выборах. Срок полномочий органа государственной власти субъекта Российской Федерации или органа местного самоуправления соответственно продлевается либо сокращается. (Дополнение статьей - Федеральный закон от 21.07.2005 № 93-ФЗ) (В редакции Федерального закона от 02.10.2012 № 157-ФЗ)",
  quote := "Если выборы в орган государственной власти субъекта Российской Федерации или орган местного самоуправления проводились в соот"
}

def article81_1Coverage : ArticleCoverage := {
  articleNumber := 81,
  expectedProvisionIds := ["article-81.1/paragraph-1", "article-81.1/paragraph-2", "article-81.1/paragraph-3"],
  provisions := [
    { id := "article-81.1/paragraph-1", status := .active, rules := [article81_1NormP1] },
    { id := "article-81.1/paragraph-2", status := .active, rules := [article81_1NormP2] },
    { id := "article-81.1/paragraph-3", status := .active, rules := [article81_1NormP3] }
  ]
}

theorem article81_1Coverage_complete : article81_1Coverage.complete = true := by decide

theorem article81_1Coverage_valid : article81_1Coverage.valid = true := by decide

end RFElectionLaw
