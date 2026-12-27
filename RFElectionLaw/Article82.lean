import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional text-based formalization of Article 82 of Federal Law No. 67-FZ.
Title: О совмещении выборов, продлении или сокращении сроков полномочий законодательных органов субъектов Российской Федерации, органов местного самоуправления.
Source SHA-256: 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is a secondary cross-check only; no official amendment binary is archived in this batch.
Technical identifiers for unnumbered text are repository identifiers, not statutory numbering.
Norm declarations retain the extracted text of each active structural unit; actor hints and classification are provisional.
The module does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article82NormP6 : Norm := {
  kind := .permission,
  who := "Законодательный орган субъекта РФ; избирательные комиссии",
  what := "Допускается законом субъекта Российской Федерации не более чем на один год продление или сокращение срока полномочий законодательного органа субъекта Российской Федерации в целях совмещения дня голосования на выборах депутатов этого органа с днем голосования на выборах депутатов Государственной Думы Федерального Собрания Российской Федерации. (В редакции федеральных законов от 02.10.2012 № 157-ФЗ, от 14.03.2022 № 60-ФЗ)",
  quote := "Допускается законом субъекта Российской Федерации не более чем на один год продление или сокращение срока полномочий законодательного органа субъекта Российской Федерации в целях совмещения дня голосования на выборах депутатов этого органа с днем голосования на выборах депутатов Государственной Думы Федерального Собрания Российской Федерации. (В редакции федеральных законов от 02.10.2012 № 157-ФЗ, от 14.03.2022 № 60-ФЗ)"
}

def article82NormP6_unmarked_paragraph_2 : Norm := {
  kind := .exception,
  who := "Избирательные комиссии; законодательный орган субъекта РФ",
  what := "При проведении выборов в законодательный орган субъекта Российской Федерации, срок полномочий которого продлен или сокращен в соответствии с абзацем первым настоящего пункта, положения статьи 81 1 настоящего Федерального закона не применяются. (В редакции Федерального закона от 08.08.2024 № 232-ФЗ)",
  quote := "При проведении выборов в законодательный орган субъекта Российской Федерации, срок полномочий которого продлен или сокращен в соответствии с абзацем первым настоящего пункта, положения статьи 81 1 настоящего Федерального закона не применяются. (В редакции Федерального закона от 08.08.2024 № 232-ФЗ)"
}

def article82MandateAdjustmentAtMostOneYear (years : Nat) : Bool := decide (years ≤ 1)
theorem article82_mandate_adjustment_maximum_is_one_year : article82MandateAdjustmentAtMostOneYear 1 = true ∧ article82MandateAdjustmentAtMostOneYear 2 = false := by decide

def article82Coverage : ArticleCoverage := {
  articleNumber := 82,
  expectedProvisionIds := ["article-82/paragraph-1", "article-82/paragraph-2", "article-82/paragraph-3", "article-82/paragraph-4", "article-82/paragraph-5", "article-82/paragraph-6", "article-82/paragraph-6.unmarked-paragraph-1", "article-82/paragraph-6.unmarked-paragraph-2"],
  provisions := [
    { id := "article-82/paragraph-1", status := .repealed, rules := [] },
    { id := "article-82/paragraph-2", status := .repealed, rules := [] },
    { id := "article-82/paragraph-3", status := .repealed, rules := [] },
    { id := "article-82/paragraph-4", status := .repealed, rules := [] },
    { id := "article-82/paragraph-5", status := .repealed, rules := [] },
    { id := "article-82/paragraph-6", status := .active, rules := [article82NormP6] },
    { id := "article-82/paragraph-6.unmarked-paragraph-1", status := .repealed, rules := [] },
    { id := "article-82/paragraph-6.unmarked-paragraph-2", status := .active, rules := [article82NormP6_unmarked_paragraph_2] }
  ]
}

theorem article82Coverage_complete : article82Coverage.complete = true := by decide

theorem article82Coverage_valid : article82Coverage.valid = true := by decide

end RFElectionLaw
