import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 57 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article57NormP1 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Расходы на подготовку и проведение выборов, автоматизацию, повышение правовой культуры и обучение участников процесса производятся комиссиями за счёт соответствующего бюджета; финансирование в соответствии с бюджетной росписью осуществляется не позднее десяти дней после опубликования решения о назначении выборов.",
  quote := "Расходы, связанные с подготовкой и проведением выборов соответствующего уровня"
}

def article57NormP1_1 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Расходы на полномочия специальной территориальной комиссии по дистанционному электронному голосованию и специальных участковых комиссий финансируются ЦИК России за счёт федерального бюджета.",
  quote := "Расходы, связанные с обеспечением полномочий специальной территориальной комиссии"
}

def article57NormP2 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Расходы на референдум РФ финансируются из федерального бюджета по правилам ФКЗ о референдуме; расходы на иные референдумы — из бюджета соответствующего субъекта или муниципального образования.",
  quote := "Расходы, связанные с проведением референдума Российской Федерации"
}

def article57NormP3 : Norm := {
  kind := .delegation,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Определяет главных распорядителей бюджетных средств, предназначенных на подготовку и проведение выборов и референдумов соответствующего уровня.",
  quote := "Главными распорядителями средств, предусмотренных в соответствующих бюджетах"
}

def article57NormP3_1 : Norm := {
  kind := .delegation,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Федеральный закон может предусмотреть право региональных и муниципальных органов выделять средства на содействие подготовке федеральных выборов, включая информирование и дополнительную оплату труда комиссий.",
  quote := "Федеральным законом может быть предусмотрено, что при проведении выборов"
}

def article57NormP6 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "ЦИК России, комиссии субъектов РФ и нижестоящие комиссии представляют финансовые отчёты о расходовании выделенных бюджетных средств в соответствующие органы в срок и порядке, установленные пунктом.",
  quote := "Отчеты Центральной избирательной комиссии Российской Федерации"
}

def article57NormP7 : Norm := {
  kind := .delegation,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Порядок открытия и ведения счетов, учёта, отчётности и перечисления бюджетных средств, выделенных комиссиям, устанавливается уполномоченными органами и ЦИК в пределах разграничения полномочий.",
  quote := "Порядок открытия и ведения счетов, учета, отчетности"
}

def article57NormP7_1 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Филиалы публичного акционерного общества «Сбербанк России» и в предусмотренных случаях иные кредитные организации выполняют установленные операции по перечислению и обслуживанию бюджетных средств комиссий.",
  quote := "Филиалы публичного акционерного общества"
}

def article57NormP8 : Norm := {
  kind := .effect,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Плата за услуги банков по открытию счетов комиссий и проведению операций по ним не взимается в случаях и порядке, предусмотренных пунктом.",
  quote := "Плата за услуги банка по открытию счетов"
}

def article57NormP9 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Комиссии, получающие средства из нескольких бюджетов, ведут раздельный бухгалтерский и кассовый учёт и составляют отдельную отчётность по каждому источнику.",
  quote := "Комиссии, получающие денежные средства из бюджетов различных уровней"
}

def article57NormP10 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Закупки товаров, работ и услуг, связанных с подготовкой и проведением выборов и референдумов, осуществляются по специальному порядку, установленному законодательством о контрактной системе и избирательным законодательством.",
  quote := "Закупки товаров, работ или услуг, связанных с подготовкой и проведением выборов"
}

def article57NormP11 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Устанавливает особенности закупки товаров, работ и услуг, связанных с избирательными кампаниями и референдумами, по перечню и правилам, предусмотренным пунктом.",
  quote := "Закупка товара, работы или услуги, связанных с подготовкой и проведением выборов"
}

def article57NormP12 : Norm := {
  kind := .effect,
  who := "Избирательные комиссии, комиссии референдума, органы публичной власти и финансовые органы",
  what := "Бюджетные средства, выделенные комиссиям на кампанию и оставшиеся на счетах на конец финансового года, не перечисляются обратно на единый счёт бюджета и используются на те же цели до завершения кампании.",
  quote := "В период проведения избирательной кампании, кампании референдума средства федерального бюджета"
}

def article57BudgetFinancingWithinTenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)
theorem article57_budget_financing_deadline_is_ten_days : article57BudgetFinancingWithinTenDays 10 = true ∧ article57BudgetFinancingWithinTenDays 11 = false := by decide

def article57Coverage : ArticleCoverage := {
  articleNumber := 57,
  expectedProvisionIds := ["article-57/paragraph-1", "article-57/paragraph-1.1", "article-57/paragraph-2", "article-57/paragraph-3", "article-57/paragraph-3.1", "article-57/paragraph-4", "article-57/paragraph-5", "article-57/paragraph-6", "article-57/paragraph-7", "article-57/paragraph-7.1", "article-57/paragraph-8", "article-57/paragraph-9", "article-57/paragraph-10", "article-57/paragraph-11", "article-57/paragraph-12"],
  provisions := [
    { id := "article-57/paragraph-1", status := .active, rules := [article57NormP1] },
    { id := "article-57/paragraph-1.1", status := .active, rules := [article57NormP1_1] },
    { id := "article-57/paragraph-2", status := .active, rules := [article57NormP2] },
    { id := "article-57/paragraph-3", status := .active, rules := [article57NormP3] },
    { id := "article-57/paragraph-3.1", status := .active, rules := [article57NormP3_1] },
    { id := "article-57/paragraph-4", status := .repealed, rules := [] },
    { id := "article-57/paragraph-5", status := .repealed, rules := [] },
    { id := "article-57/paragraph-6", status := .active, rules := [article57NormP6] },
    { id := "article-57/paragraph-7", status := .active, rules := [article57NormP7] },
    { id := "article-57/paragraph-7.1", status := .active, rules := [article57NormP7_1] },
    { id := "article-57/paragraph-8", status := .active, rules := [article57NormP8] },
    { id := "article-57/paragraph-9", status := .active, rules := [article57NormP9] },
    { id := "article-57/paragraph-10", status := .active, rules := [article57NormP10] },
    { id := "article-57/paragraph-11", status := .active, rules := [article57NormP11] },
    { id := "article-57/paragraph-12", status := .active, rules := [article57NormP12] }
  ]
}

theorem article57Coverage_complete : article57Coverage.complete = true := by decide

theorem article57Coverage_valid : article57Coverage.valid = true := by decide

end RFElectionLaw
