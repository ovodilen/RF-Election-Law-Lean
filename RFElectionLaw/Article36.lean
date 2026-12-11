import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 36 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article36NormP1 : Norm := {
  kind := .right,
  who := "Граждане Российской Федерации, обладающие правом участия в референдуме",
  what := "Вправе образовать инициативную группу: не менее 20 участников для референдума субъекта РФ и не менее 10 — для местного референдума.",
  quote := "в количестве не менее 20 человек"
}

def article36NormP2 : Norm := {
  kind := .procedure,
  who := "Инициативная группа по проведению референдума",
  what := "Обращается в избирательную комиссию соответствующего уровня с ходатайством о регистрации; с момента обращения комиссия действует как комиссия референдума.",
  quote := "обращается в избирательную комиссию соответствующего уровня"
}

def article36NormP3 : Norm := {
  kind := .duty,
  who := "Инициативная группа по проведению референдума",
  what := "Указывает в ходатайстве вопрос референдума, идентификационные и адресные сведения членов группы и уполномоченных лиц; ходатайство подписывают все члены группы или поддержавшие инициативу члены руководящего органа объединения.",
  quote := "В ходатайстве инициативной группы по проведению референдума должен (должны) содержаться вопрос"
}

def article36NormP4 : Norm := {
  kind := .duty,
  who := "Инициативная группа по проведению референдума",
  what := "Прилагает протокол собрания, на котором принято решение о выдвижении инициативы.",
  quote := "К ходатайству должен быть приложен протокол собрания инициативной группы"
}

def article36NormP5 : Norm := {
  kind := .duty,
  who := "Избирательная комиссия соответствующего уровня",
  what := "В течение 15 дней рассматривает ходатайство и документы и направляет их уполномоченному представительному органу либо отказывает в регистрации.",
  quote := "в течение 15 дней со дня поступления ходатайства инициативной группы"
}

def article36NormP6 : Norm := {
  kind := .duty,
  who := "Законодательный орган субъекта РФ или представительный орган муниципального образования",
  what := "Проверяет соответствие вопроса референдума требованиям статьи 12; проверка не может превышать 20 дней с поступления ходатайства и документов.",
  quote := "срок проверки не может превышать 20 дней"
}

def article36NormP7 : Norm := {
  kind := .duty,
  who := "Законодательный орган субъекта Российской Федерации",
  what := "Не позднее пяти дней уведомляет Президента РФ, Совет Федерации, Государственную Думу, Правительство РФ и ЦИК России об инициативе регионального референдума.",
  quote := "не позднее чем через пять дней со дня поступления ходатайства"
}

def article36NormP8 : Norm := {
  kind := .duty,
  who := "Избирательная комиссия соответствующего уровня",
  what := "При признании вопроса соответствующим статье 12 регистрирует инициативную группу, выдаёт свидетельство и сообщает о регистрации СМИ; решение принимается в течение 15 дней после такого признания.",
  quote := "осуществляет регистрацию инициативной группы по проведению референдума"
}

def article36NormP9 : Norm := {
  kind := .effect,
  who := "Инициативная группа по проведению референдума",
  what := "Свидетельство о регистрации действительно в течение срока, установленного законом субъекта РФ или уставом муниципального образования.",
  quote := "действительно в течение срока, установленного законом субъекта Российской Федерации, уставом муниципального образования"
}

def article36NormP10 : Norm := {
  kind := .permission,
  who := "Президент РФ, Совет Федерации, Государственная Дума и Правительство РФ",
  what := "При споре о компетенции могут предложить создать согласительную комиссию; представители инициативной группы вправе участвовать, а течение срока регистрации приостанавливается на время её работы.",
  quote := "вправе предложить органу, признавшему, что вопрос, выносимый на референдум, отвечает требованиям статьи 12 настоящего Федерального закона, создать согласительную комиссию"
}

def article36NormP11 : Norm := {
  kind := .procedure,
  who := "Избирательная комиссия соответствующего уровня",
  what := "Отказывает в регистрации инициативной группы, если уполномоченный представительный орган признал вопрос не соответствующим статье 12.",
  quote := "комиссия, указанная в пункте 2 настоящей статьи, отказывает инициативной группе"
}

def article36NormP12 : Norm := {
  kind := .duty,
  who := "Избирательная комиссия соответствующего уровня",
  what := "В случае отказа выдаёт инициативной группе решение с указанием оснований отказа.",
  quote := "выдается решение соответствующей комиссии, в котором указываются основания отказа"
}

def article36NormP13 : Norm := {
  kind := .prohibition,
  who := "Избирательная комиссия и инициативная группа",
  what := "Отказ допустим только при нарушении Конституции РФ, федерального законодательства, законодательства субъекта РФ или устава муниципального образования; отказ может быть обжалован.",
  quote := "Основанием отказа инициативной группе по проведению референдума в регистрации может быть только нарушение инициативной группой Конституции Российской Федерации"
}

def article36RegionalInitiativeGroupLargeEnough (members : Nat) : Bool := decide (20 ≤ members)

def article36LocalInitiativeGroupLargeEnough (members : Nat) : Bool := decide (10 ≤ members)

def article36CommissionReviewWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)

def article36QuestionReviewWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 20)

def article36FederalAuthoritiesNotifiedWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)

def article36RegistrationDecisionWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)

theorem article36_regional_initiative_group_minimum_is_twenty : article36RegionalInitiativeGroupLargeEnough 20 = true ∧ article36RegionalInitiativeGroupLargeEnough 19 = false := by decide

theorem article36_local_initiative_group_minimum_is_ten : article36LocalInitiativeGroupLargeEnough 10 = true ∧ article36LocalInitiativeGroupLargeEnough 9 = false := by decide

theorem article36_commission_review_period_is_fifteen_days : article36CommissionReviewWithinDays 15 = true ∧ article36CommissionReviewWithinDays 16 = false := by decide

theorem article36_question_review_limit_is_twenty_days : article36QuestionReviewWithinDays 20 = true ∧ article36QuestionReviewWithinDays 21 = false := by decide

theorem article36_notification_period_is_five_days : article36FederalAuthoritiesNotifiedWithinDays 5 = true ∧ article36FederalAuthoritiesNotifiedWithinDays 6 = false := by decide

theorem article36_registration_decision_period_is_fifteen_days : article36RegistrationDecisionWithinDays 15 = true ∧ article36RegistrationDecisionWithinDays 16 = false := by decide

def article36Coverage : ArticleCoverage := {
  articleNumber := 36,
  expectedProvisionIds := ["article-36/paragraph-1", "article-36/paragraph-2", "article-36/paragraph-3", "article-36/paragraph-4", "article-36/paragraph-5", "article-36/paragraph-6", "article-36/paragraph-7", "article-36/paragraph-8", "article-36/paragraph-9", "article-36/paragraph-10", "article-36/paragraph-11", "article-36/paragraph-12", "article-36/paragraph-13"],
  provisions := [
    { id := "article-36/paragraph-1", status := .active, rules := [article36NormP1] },
    { id := "article-36/paragraph-2", status := .active, rules := [article36NormP2] },
    { id := "article-36/paragraph-3", status := .active, rules := [article36NormP3] },
    { id := "article-36/paragraph-4", status := .active, rules := [article36NormP4] },
    { id := "article-36/paragraph-5", status := .active, rules := [article36NormP5] },
    { id := "article-36/paragraph-6", status := .active, rules := [article36NormP6] },
    { id := "article-36/paragraph-7", status := .active, rules := [article36NormP7] },
    { id := "article-36/paragraph-8", status := .active, rules := [article36NormP8] },
    { id := "article-36/paragraph-9", status := .active, rules := [article36NormP9] },
    { id := "article-36/paragraph-10", status := .active, rules := [article36NormP10] },
    { id := "article-36/paragraph-11", status := .active, rules := [article36NormP11] },
    { id := "article-36/paragraph-12", status := .active, rules := [article36NormP12] },
    { id := "article-36/paragraph-13", status := .active, rules := [article36NormP13] }
  ]
}

theorem article36Coverage_complete : article36Coverage.complete = true := by decide

theorem article36Coverage_valid : article36Coverage.valid = true := by decide

end RFElectionLaw
