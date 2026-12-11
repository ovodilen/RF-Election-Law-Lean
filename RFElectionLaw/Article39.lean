import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 39 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
The original user copy is archived byte-for-byte; Federal Law No. 99-FZ is recorded as an official locator but its official binary text is not archived here.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article39NormP1 : Norm := {
  kind := .other,
  who := "Все кандидаты и избирательные комиссии",
  what := "Закрепляет равенство прав и обязанностей всех кандидатов, кроме прямо установленных Федеральным законом исключений.",
  quote := "Все кандидаты обладают равными правами и несут равные обязанности"
}

def article39NormP2 : Norm := {
  kind := .prohibition,
  who := "Кандидат и лица, уполномоченные представлять его",
  what := "От имени кандидата вправе выступать только уполномоченные представители по финансовым вопросам и доверенные лица; при выдвижении в составе списка — также уполномоченные представители и доверенные лица выдвинувшего список избирательного объединения.",
  quote := "От имени кандидатов вправе выступать исключительно их уполномоченные представители по финансовым вопросам"
}

def article39Coverage : ArticleCoverage := {
  articleNumber := 39,
  expectedProvisionIds := ["article-39/paragraph-1", "article-39/paragraph-2"],
  provisions := [
    { id := "article-39/paragraph-1", status := .active, rules := [article39NormP1] },
    { id := "article-39/paragraph-2", status := .active, rules := [article39NormP2] }
  ]
}

theorem article39Coverage_complete : article39Coverage.complete = true := by decide

theorem article39Coverage_valid : article39Coverage.valid = true := by decide

end RFElectionLaw
