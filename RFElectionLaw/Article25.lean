import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 25 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
The module records each separately numbered paragraph and nested lettered subparagraph in the supplied edition.
Repealed provisions remain visible as historical coverage entries; they have no active Norm declaration.
-/

def article25NormP1 : Norm := {
  kind := .procedure,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "ОИК формируются в предусмотренных законом случаях для одномандатных и многомандатных округов; их полномочия могут быть возложены на другие комиссии.",
  quote := "Окружные избирательные комиссии формируются в случаях, предусмотренных законом, при проведении выборов по одномандатным и (или) многомандатным"
}

def article25NormP2 : Norm := {
  kind := .effect,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Обычный срок полномочий ОИК истекает через два месяца после официального опубликования результатов при отсутствии указанных жалоб и судебного разбирательства; при обжаловании применяется правило об исполнении решения.",
  quote := "Срок полномочий окружных избирательных комиссий истекает через два месяца со дня официального опубликования результатов выборов, если в вышестоящую"
}

def article25NormP3 : Norm := {
  kind := .delegation,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Число членов ОИК на выборах в органы субъекта РФ и органы местного самоуправления устанавливается законом субъекта РФ.",
  quote := "Число членов окружных избирательных комиссий по выборам в органы государственной власти субъекта Российской Федерации, органы местного самоуправления"
}

def article25NormP6 : Norm := {
  kind := .procedure,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Вышестоящая комиссия формирует ОИК региональных и муниципальных выборов с учётом предложений партий, представительных органов и собраний избирателей.",
  quote := "Формирование окружной избирательной комиссии по выборам в органы государственной власти субъекта Российской Федерации, органы местного самоуправления"
}

def article25NormP7 : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Для выборов в органы государственной власти субъекта вышестоящая комиссия обязана назначить не менее половины членов ОИК по предложениям указанных политических партий.",
  quote := "Вышестоящая избирательная комиссия обязана назначить не менее одной второй от общего числа членов окружной избирательной комиссии по выборам в органы"
}

def article25NormP7_a : Norm := {
  kind := .right,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Квалифицируются предложения партий, чьи федеральные списки допущены к распределению мандатов в Государственной Думе.",
  quote := "политических партий, выдвинувших федеральные списки кандидатов, допущенные к распределению депутатских мандатов в Государственной Думе Федерального"
}

def article25NormP7_b : Norm := {
  kind := .right,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Квалифицируются предложения партий, чьи списки допущены к распределению мандатов в законодательном органе субъекта РФ.",
  quote := "политических партий, выдвинувших списки кандидатов, допущенные к распределению депутатских мандатов в законодательном органе субъекта Российской"
}

def article25NormP7_1 : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Для муниципальных выборов вышестоящая комиссия обязана назначить не менее половины членов ОИК по предложениям указанных партий и избирательных объединений.",
  quote := "Вышестоящая избирательная комиссия обязана назначить не менее одной второй от общего числа членов окружной избирательной комиссии по выборам в органы"
}

def article25NormP7_1_a : Norm := {
  kind := .right,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Учитываются партии, чьи федеральные списки допущены к распределению мандатов в Государственной Думе.",
  quote := "политических партий, выдвинувших федеральные списки кандидатов, допущенные к распределению депутатских мандатов в Государственной Думе Федерального"
}

def article25NormP7_1_b : Norm := {
  kind := .right,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Учитываются партии, чьи списки допущены к распределению мандатов в законодательном органе субъекта РФ.",
  quote := "политических партий, выдвинувших списки кандидатов, допущенные к распределению депутатских мандатов в законодательном органе субъекта Российской"
}

def article25NormP7_1_v : Norm := {
  kind := .right,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Учитываются избирательные объединения, чьи списки допущены к распределению мандатов в представительном органе муниципального образования.",
  quote := "избирательных объединений, выдвинувших списки кандидатов, допущенные к распределению депутатских мандатов в представительном органе соответствующего"
}

def article25NormP8 : Norm := {
  kind := .procedure,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Вводит перечень полномочий окружной избирательной комиссии, конкретизированный подпунктами «а»–«к».",
  quote := "Окружная избирательная комиссия:"
}

def article25NormP8_a : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Осуществляет на территории округа контроль за соблюдением избирательных прав граждан.",
  quote := "осуществляет на территории избирательного округа контроль за соблюдением избирательных прав граждан Российской Федерации;"
}

def article25NormP8_b : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Взаимодействует с органами государственной власти и местного самоуправления по вопросам подготовки и проведения выборов в округе.",
  quote := "взаимодействует с органами государственной власти, органами местного самоуправления по вопросам, связанным с подготовкой и проведением выборов в"
}

def article25NormP8_v : Norm := {
  kind := .power,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Осуществляет регистрацию кандидатов.",
  quote := "осуществляет регистрацию кандидатов;"
}

def article25NormP8_g : Norm := {
  kind := .power,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Утверждает текст избирательного бюллетеня в округе.",
  quote := "утверждает текст бюллетеня в избирательном округе;"
}

def article25NormP8_d : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Обеспечивает единый порядок голосования, подсчёта, установления итогов и результатов выборов и их опубликования.",
  quote := "осуществляет на территории избирательного округа меры по обеспечению единого порядка голосования, подсчета голосов избирателей, установления итогов"
}

def article25NormP8_e : Norm := {
  kind := .power,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Определяет результаты выборов по избирательному округу.",
  quote := "определяет результаты выборов по избирательному округу;"
}

def article25NormP8_zh : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Публикует или обнародует результаты выборов по округу в соответствующих средствах массовой информации.",
  quote := "публикует (обнародует) в соответствующих средствах массовой информации результаты выборов по избирательному округу;"
}

def article25NormP8_z : Norm := {
  kind := .duty,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Оказывает нижестоящим комиссиям правовую и организационно-техническую помощь.",
  quote := "оказывает правовую, организационно-техническую помощь нижестоящим комиссиям;"
}

def article25NormP8_i : Norm := {
  kind := .power,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Рассматривает жалобы на решения и действия нижестоящих комиссий и принимает мотивированные решения.",
  quote := "рассматривает жалобы (заявления) на решения и действия (бездействие) нижестоящих комиссий и принимает по указанным жалобам (заявлениям)"
}

def article25NormP8_k : Norm := {
  kind := .delegation,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Осуществляет иные полномочия, установленные законом.",
  quote := "осуществляет иные полномочия в соответствии с законом."
}

def article25NormP9 : Norm := {
  kind := .delegation,
  who := "Окружная избирательная комиссия, вышестоящая комиссия и органы, участвующие в её формировании",
  what := "Порядок формирования, число членов и полномочия ОИК на выборах в федеральные органы государственной власти определяются федеральным законом.",
  quote := "Порядок формирования, число членов и полномочия окружной избирательной комиссии по выборам в федеральные органы государственной власти"
}

def article25OrdinaryTermMayExpire (monthsElapsed : Nat) (complaintPending courtProceedingPending : Bool) : Bool :=
  decide (2 ≤ monthsElapsed) && !complaintPending && !courtProceedingPending

def article25AtLeastHalfAppointments (appointed total : Nat) : Bool :=
  decide (2 * appointed ≥ total)

theorem article25_ordinary_term_not_expired_before_two_months :
    article25OrdinaryTermMayExpire 1 false false = false := by decide

theorem article25_ordinary_term_can_expire_after_two_months_without_pending_review :
    article25OrdinaryTermMayExpire 2 false false = true := by decide

theorem article25_at_least_half_appointments :
    article25AtLeastHalfAppointments 3 6 = true := by decide

def article25Coverage : ArticleCoverage := {
  articleNumber := 25,
  expectedProvisionIds := ["article-25/paragraph-1", "article-25/paragraph-2", "article-25/paragraph-3", "article-25/paragraph-4", "article-25/paragraph-5", "article-25/paragraph-6", "article-25/paragraph-7", "article-25/paragraph-7.a", "article-25/paragraph-7.b", "article-25/paragraph-7.1", "article-25/paragraph-7.1.a", "article-25/paragraph-7.1.b", "article-25/paragraph-7.1.v", "article-25/paragraph-8", "article-25/paragraph-8.a", "article-25/paragraph-8.b", "article-25/paragraph-8.v", "article-25/paragraph-8.g", "article-25/paragraph-8.d", "article-25/paragraph-8.e", "article-25/paragraph-8.zh", "article-25/paragraph-8.z", "article-25/paragraph-8.i", "article-25/paragraph-8.k", "article-25/paragraph-9"],
  provisions := [
    { id := "article-25/paragraph-1", status := .active, rules := [article25NormP1] },
    { id := "article-25/paragraph-2", status := .active, rules := [article25NormP2] },
    { id := "article-25/paragraph-3", status := .active, rules := [article25NormP3] },
    { id := "article-25/paragraph-4", status := .repealed, rules := [] },
    { id := "article-25/paragraph-5", status := .repealed, rules := [] },
    { id := "article-25/paragraph-6", status := .active, rules := [article25NormP6] },
    { id := "article-25/paragraph-7", status := .active, rules := [article25NormP7] },
    { id := "article-25/paragraph-7.a", status := .active, rules := [article25NormP7_a] },
    { id := "article-25/paragraph-7.b", status := .active, rules := [article25NormP7_b] },
    { id := "article-25/paragraph-7.1", status := .active, rules := [article25NormP7_1] },
    { id := "article-25/paragraph-7.1.a", status := .active, rules := [article25NormP7_1_a] },
    { id := "article-25/paragraph-7.1.b", status := .active, rules := [article25NormP7_1_b] },
    { id := "article-25/paragraph-7.1.v", status := .active, rules := [article25NormP7_1_v] },
    { id := "article-25/paragraph-8", status := .active, rules := [article25NormP8] },
    { id := "article-25/paragraph-8.a", status := .active, rules := [article25NormP8_a] },
    { id := "article-25/paragraph-8.b", status := .active, rules := [article25NormP8_b] },
    { id := "article-25/paragraph-8.v", status := .active, rules := [article25NormP8_v] },
    { id := "article-25/paragraph-8.g", status := .active, rules := [article25NormP8_g] },
    { id := "article-25/paragraph-8.d", status := .active, rules := [article25NormP8_d] },
    { id := "article-25/paragraph-8.e", status := .active, rules := [article25NormP8_e] },
    { id := "article-25/paragraph-8.zh", status := .active, rules := [article25NormP8_zh] },
    { id := "article-25/paragraph-8.z", status := .active, rules := [article25NormP8_z] },
    { id := "article-25/paragraph-8.i", status := .active, rules := [article25NormP8_i] },
    { id := "article-25/paragraph-8.k", status := .active, rules := [article25NormP8_k] },
    { id := "article-25/paragraph-9", status := .active, rules := [article25NormP9] }
  ]
}

theorem article25Coverage_complete : article25Coverage.complete = true := by decide

theorem article25Coverage_valid : article25Coverage.valid = true := by decide

end RFElectionLaw
