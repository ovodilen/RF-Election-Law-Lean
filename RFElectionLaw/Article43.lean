import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 43 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. The official text of the amendments is not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts or legal violations.
-/

def article43NormP1 : Norm := {
  kind := .right,
  who := "Кандидат, избирательное объединение, доверенное лицо, избирательная комиссия и работодатель",
  what := "Кандидат и избирательное объединение вправе назначать доверенных лиц; комиссия регистрирует их в течение пяти дней после получения заявления о назначении и согласий самих граждан.",
  quote := "Кандидат, избирательное объединение, выдвинувшее кандидатов, список кандидатов, вправе назначить доверенных лиц."
}

def article43NormP2 : Norm := {
  kind := .prohibition,
  who := "Кандидат, избирательное объединение, доверенное лицо, избирательная комиссия и работодатель",
  what := "Устанавливает несовместимые со статусом доверенного лица категории (кандидаты, публичные должностные лица, главы местных администраций, работники аппаратов комиссий, иностранные агенты и лица из специального реестра причастных к экстремистской или террористической деятельности); служащий может быть назначен после освобождения от служебных обязанностей, подтверждённого приказом.",
  quote := "Доверенными лицами кандидатов, избирательных объединений не могут быть кандидаты"
}

def article43NormP3 : Norm := {
  kind := .procedure,
  who := "Кандидат, избирательное объединение, доверенное лицо, избирательная комиссия и работодатель",
  what := "Доверенным лицам выдаются удостоверения; они ведут агитацию в пользу назначивших их кандидата или объединения, не обладают полномочиями наблюдателя; работодатель по просьбе предоставляет неоплачиваемый отпуск; назначившее лицо может отозвать доверенное лицо с аннулированием удостоверения, а численность устанавливается законом.",
  quote := "Доверенные лица получают в избирательной комиссии удостоверения."
}

def article43NormP4 : Norm := {
  kind := .effect,
  who := "Кандидат, избирательное объединение, доверенное лицо, избирательная комиссия и работодатель",
  what := "Полномочия доверенного лица прекращаются одновременно с окончанием агитационного периода, а также досрочно по решению назначившего лица либо при утрате статуса назначившим кандидатом или кандидатами из списка.",
  quote := "Полномочия доверенных лиц , в том числе указанные в пункте 1 статьи 30"
}

def article43RegistrationWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)

theorem article43_registration_deadline_is_five_days : article43RegistrationWithinFiveDays 5 = true ∧ article43RegistrationWithinFiveDays 6 = false := by decide

def article43Coverage : ArticleCoverage := {
  articleNumber := 43,
  expectedProvisionIds := ["article-43/paragraph-1", "article-43/paragraph-2", "article-43/paragraph-3", "article-43/paragraph-4"],
  provisions := [
    { id := "article-43/paragraph-1", status := .active, rules := [article43NormP1] },
    { id := "article-43/paragraph-2", status := .active, rules := [article43NormP2] },
    { id := "article-43/paragraph-3", status := .active, rules := [article43NormP3] },
    { id := "article-43/paragraph-4", status := .active, rules := [article43NormP4] }
  ]
}

theorem article43Coverage_complete : article43Coverage.complete = true := by decide

theorem article43Coverage_valid : article43Coverage.valid = true := by decide

end RFElectionLaw
