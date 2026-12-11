import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 55 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article55NormP1 : Norm := {
  kind := .right,
  who := "Участник референдума, территориальная комиссия и инициативная группа",
  what := "Если на референдум вынесен проект закона или иного нормативного акта, каждый участник референдума имеет право получить его текст в территориальной комиссии не позднее чем за 30 дней до голосования; изготовление и распространение обеспечивает инициативная группа за счёт фонда, если закон не устанавливает иное.",
  quote := "В случае вынесения на референдум проекта закона"
}

def article55ReferendumTextAvailableThirtyDaysBefore (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≥ 30)
theorem article55_project_text_access_deadline_is_thirty_days : article55ReferendumTextAvailableThirtyDaysBefore 30 = true ∧ article55ReferendumTextAvailableThirtyDaysBefore 29 = false := by decide

def article55Coverage : ArticleCoverage := {
  articleNumber := 55,
  expectedProvisionIds := ["article-55/paragraph-1"],
  provisions := [
    { id := "article-55/paragraph-1", status := .active, rules := [article55NormP1] }
  ]
}

theorem article55Coverage_complete : article55Coverage.complete = true := by decide

theorem article55Coverage_valid : article55Coverage.valid = true := by decide

end RFElectionLaw
