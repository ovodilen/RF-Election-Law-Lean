import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 59 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article59NormP1 : Norm := {
  kind := .right,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Право распоряжаться средствами фондов принадлежит создавшим их кандидатам, избирательным объединениям, инициативным группам и иным группам участников референдума.",
  quote := "Право распоряжаться средствами избирательных фондов"
}

def article59NormP2 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Средства фондов имеют целевое назначение и расходуются только на соответствующие избирательную кампанию или деятельность по выдвижению инициативы, сбору подписей и достижению определённого результата референдума; запрещены несогласованные и не оплаченные фондом связанные с кампанией работы, товары и услуги, кроме добровольного личного труда граждан без третьих лиц.",
  quote := "Средства избирательных фондов, фондов референдума имеют целевое назначение"
}

def article59NormP3 : Norm := {
  kind := .other,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Устанавливает закрытый перечень допустимых направлений использования средств фондов.",
  quote := "Средства избирательных фондов, фондов референдума могут использоваться на"
}

def article59NormP3_a : Norm := {
  kind := .permission,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Средства могут использоваться на организационно-технические меры по сбору подписей, включая оплату труда лиц, привлекаемых к сбору подписей.",
  quote := "финансовое обеспечение организационно-технических мер"
}

def article59NormP3_b : Norm := {
  kind := .permission,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Средства могут использоваться на предвыборную агитацию, агитацию по вопросам референдума и оплату информационных и консультационных работ и услуг.",
  quote := "предвыборную агитацию, агитацию по вопросам референдума"
}

def article59NormP3_v : Norm := {
  kind := .permission,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Средства могут использоваться на оплату иных работ и услуг граждан и юридических лиц и иных расходов, непосредственно связанных с кампанией и документально подтверждённых в установленном порядке.",
  quote := "оплату других работ (услуг), выполненных (оказанных) гражданами"
}

def article59NormP3_1 : Norm := {
  kind := .delegation,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Федеральным законом может предусматриваться создание избирательных фондов, средства которых используются только на покрытие определённого вида расходов, предусмотренных подпунктом «в» пункта 3.",
  quote := "Федеральным законом может быть предусмотрено создание избирательных фондов"
}

def article59NormP4 : Norm := {
  kind := .procedure,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Договоры о работах и услугах, связанных с кампанией, заключаются письменно и должны содержать установленные сведения об объёме, стоимости и условиях исполнения.",
  quote := "Договоры (соглашения) с гражданами и юридическими лицами"
}

def article59NormP5 : Norm := {
  kind := .prohibition,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Финансовая поддержка участникам кампании допускается только путём безналичного перечисления на соответствующий специальный счёт; запрещены обходные формы финансирования, кроме прямо установленного законом добровольного личного безвозмездного труда граждан без привлечения третьих лиц.",
  quote := "Граждане и юридические лица вправе оказывать финансовую поддержку"
}

def article59NormP6 : Norm := {
  kind := .permission,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Кандидаты, объединения и инициативные группы вправе оплачивать организационно-технические мероприятия по сбору подписей до открытия специального фонда в пределах и порядке, установленном пунктом.",
  quote := "Кандидаты, избирательные объединения, инициативная группа по проведению референдума вправе использовать"
}

def article59NormP7 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Кредитная организация по требованию комиссии, кандидата или объединения предоставляет сведения об операциях по специальному счёту в сроки и объёме, предусмотренные законом.",
  quote := "Кредитная организация, в которой открыт специальный избирательный счет"
}

def article59NormP8 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Комиссия до дня голосования периодически публикует сведения о поступлении и расходовании средств фондов; к итоговому финансовому отчёту прилагаются первичные документы, а перечень этих документов определяет организующая комиссия.",
  quote := "Соответствующая комиссия до дня голосования на выборах"
}

def article59NormP9 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Кандидат и избирательное объединение не позднее 30 дней после официального опубликования результатов выборов представляют в комиссию итоговый финансовый отчёт и прилагаемые документы в установленном законом порядке.",
  quote := "Кандидат, избирательное объединение не позднее чем через 30 дней"
}

def article59NormP9_1 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Комиссии размещают копии финансовых отчётов на официальных сайтах не позднее пяти дней со дня получения.",
  quote := "Копии финансовых отчетов, указанных в пункте 9"
}

def article59NormP11 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "После голосования участники перечисляют неизрасходованные деньги жертвователям пропорционально взносам; остаток, не возвращённый за 60 дней, кредитная организация перечисляет в соответствующий бюджет и закрывает счёт.",
  quote := "После дня голосования кандидаты, избирательные объединения"
}

def article59NormP12 : Norm := {
  kind := .delegation,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Налогообложение средств фондов, пожертвований и перечислений, а также расходование средств устанавливаются федеральными законами.",
  quote := "Порядок налогообложения средств избирательных фондов"
}

def article59NormP13 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума, кредитные организации и комиссии",
  what := "Комиссии контролируют формирование и расходование фондов; органы регистрационного учёта и органы регистрации юридических лиц/НКО по представлению комиссии обязаны бесплатно проверить сведения о жертвователях и сообщить результат в течение пяти дней.",
  quote := "Комиссии осуществляют контроль за порядком формирования средств"
}

def article59FinancialReportWithinThirtyDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 30)
def article59ReportCopyPublishedWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)
def article59UnusedFundsTransferredAfterSixtyDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≥ 60)
theorem article59_financial_report_deadline_is_thirty_days : article59FinancialReportWithinThirtyDays 30 = true ∧ article59FinancialReportWithinThirtyDays 31 = false := by decide
theorem article59_report_copy_deadline_is_five_days : article59ReportCopyPublishedWithinFiveDays 5 = true ∧ article59ReportCopyPublishedWithinFiveDays 6 = false := by decide
theorem article59_bank_transfer_threshold_is_sixty_days : article59UnusedFundsTransferredAfterSixtyDays 60 = true ∧ article59UnusedFundsTransferredAfterSixtyDays 59 = false := by decide

def article59Coverage : ArticleCoverage := {
  articleNumber := 59,
  expectedProvisionIds := ["article-59/paragraph-1", "article-59/paragraph-2", "article-59/paragraph-3", "article-59/paragraph-3.a", "article-59/paragraph-3.b", "article-59/paragraph-3.v", "article-59/paragraph-3.g", "article-59/paragraph-3.1", "article-59/paragraph-4", "article-59/paragraph-5", "article-59/paragraph-6", "article-59/paragraph-7", "article-59/paragraph-8", "article-59/paragraph-9", "article-59/paragraph-9.1", "article-59/paragraph-10", "article-59/paragraph-11", "article-59/paragraph-12", "article-59/paragraph-13"],
  provisions := [
    { id := "article-59/paragraph-1", status := .active, rules := [article59NormP1] },
    { id := "article-59/paragraph-2", status := .active, rules := [article59NormP2] },
    { id := "article-59/paragraph-3", status := .active, rules := [article59NormP3] },
    { id := "article-59/paragraph-3.a", status := .active, rules := [article59NormP3_a] },
    { id := "article-59/paragraph-3.b", status := .active, rules := [article59NormP3_b] },
    { id := "article-59/paragraph-3.v", status := .active, rules := [article59NormP3_v] },
    { id := "article-59/paragraph-3.g", status := .repealed, rules := [] },
    { id := "article-59/paragraph-3.1", status := .active, rules := [article59NormP3_1] },
    { id := "article-59/paragraph-4", status := .active, rules := [article59NormP4] },
    { id := "article-59/paragraph-5", status := .active, rules := [article59NormP5] },
    { id := "article-59/paragraph-6", status := .active, rules := [article59NormP6] },
    { id := "article-59/paragraph-7", status := .active, rules := [article59NormP7] },
    { id := "article-59/paragraph-8", status := .active, rules := [article59NormP8] },
    { id := "article-59/paragraph-9", status := .active, rules := [article59NormP9] },
    { id := "article-59/paragraph-9.1", status := .active, rules := [article59NormP9_1] },
    { id := "article-59/paragraph-10", status := .repealed, rules := [] },
    { id := "article-59/paragraph-11", status := .active, rules := [article59NormP11] },
    { id := "article-59/paragraph-12", status := .active, rules := [article59NormP12] },
    { id := "article-59/paragraph-13", status := .active, rules := [article59NormP13] }
  ]
}

theorem article59Coverage_complete : article59Coverage.complete = true := by decide

theorem article59Coverage_valid : article59Coverage.valid = true := by decide

end RFElectionLaw
