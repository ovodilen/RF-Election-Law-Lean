import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 40 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
The original user copy is archived byte-for-byte; Federal Law No. 99-FZ is recorded as an official locator but its official binary text is not archived here.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article40NormP1 : Norm := {
  kind := .prohibition,
  who := "Кандидаты, замещающие публичные должности, служащие, члены органов управления организаций, должностные лица и работники СМИ",
  what := "Запрещает указанным категориям кандидатов использовать преимущества должностного или служебного положения при проведении избирательной кампании.",
  quote := "при проведении своей избирательной кампании не вправе использовать преимущества своего должностного или служебного положения"
}

def article40NormP2 : Norm := {
  kind := .duty,
  who := "Зарегистрированный кандидат, находящийся на государственной или муниципальной службе либо работающий в организации, выпускающей СМИ",
  what := "Освобождается от исполнения служебных обязанностей на время участия в выборах и представляет комиссии заверенные копии приказов не позднее пяти дней со дня регистрации; закон субъекта может предусмотреть исключение для муниципальных выборов при численности избирателей не более пяти тысяч.",
  quote := "не позднее чем через пять дней со дня регистрации"
}

def article40NormP4 : Norm := {
  kind := .prohibition,
  who := "Лица, замещающие публичные должности, государственные и муниципальные служащие и члены органов управления организаций, не являющиеся кандидатами",
  what := "Запрещает не являющимся кандидатами лицам использовать служебные преимущества в целях выдвижения или избрания кандидатов, поддержки референдумной инициативы либо получения определённого ответа на вопрос референдума.",
  quote := "не вправе использовать преимущества своего должностного или служебного положения в целях выдвижения кандидата"
}

def article40NormP5 : Norm := {
  kind := .definition,
  who := "Законодатель и правоприменитель",
  what := "Определяет использование преимуществ должностного или служебного положения через закрытый перечень способов, перечисленных в подпунктах «а»–«з».",
  quote := "Под использованием преимуществ должностного или служебного положения в настоящем Федеральном законе понимается"
}

def article40NormP5_a : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Привлечение подчинённых, служебно зависимых лиц, государственных и муниципальных служащих к деятельности в рабочее время, способствующей выдвижению или избранию кандидатов либо продвижению инициативы референдума.",
  quote := "привлечение лиц, находящихся в подчинении или в иной служебной зависимости"
}

def article40NormP5_b : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Использование помещений государственных органов, органов местного самоуправления и организаций (кроме помещений политических партий), если иным участникам не предоставлено такое же право на равных условиях.",
  quote := "использование помещений, занимаемых государственными органами или органами местного самоуправления"
}

def article40NormP5_v : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Использование государственной или организационной телефонной, факсимильной и иной связи, оргтехники и информационных услуг для агитации, если это не оплачено из соответствующего фонда.",
  quote := "использование телефонной, факсимильной и иных видов связи, оргтехники и информационных услуг"
}

def article40NormP5_g : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Безвозмездное или льготное использование транспорта государственной, муниципальной или организационной собственности для соответствующей кампании; предусмотрено исключение для лиц, пользующихся транспортом по законодательству о государственной охране.",
  quote := "использование на безвозмездной основе или на льготных условиях транспортных средств"
}

def article40NormP5_d : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Сбор подписей и агитация лицами, замещающими публичные должности, служащими, главами местных администраций или членами органов управления организаций в ходе оплачиваемых служебных командировок.",
  quote := "сбор подписей избирателей, участников референдума, ведение предвыборной агитации"
}

def article40NormP5_e : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Получение доступа к государственным и муниципальным СМИ для сбора подписей или агитации без гарантирования другим участникам равного доступа.",
  quote := "доступ (обеспечение доступа) к государственным и муниципальным средствам массовой информации"
}

def article40NormP5_zh : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Агитационное выступление на публичном мероприятии, организованном государственными или муниципальными органами либо организациями, кроме политических партий.",
  quote := "агитационное выступление в период избирательной кампании, кампании референдума при проведении публичного мероприятия"
}

def article40NormP5_z : Norm := {
  kind := .prohibition,
  who := "Лица и организации, перечисленные в пункте 5 статьи 40",
  what := "Публикация отчётов о проделанной работе и распространение поздравлений или иных материалов от имени кандидата, если они не оплачены из соответствующего избирательного фонда.",
  quote := "обнародование в период избирательной кампании, кампании референдума в средствах массовой информации"
}

def article40NormP6 : Norm := {
  kind := .exception,
  who := "Депутаты и Президент Российской Федерации",
  what := "Соблюдение ограничений пункта 5 не должно препятствовать депутатам и Президенту осуществлять свои полномочия и обязанности перед избирателями.",
  quote := "не должно препятствовать осуществлению депутатами, Президентом Российской Федерации своих полномочий"
}

def article40NormP7 : Norm := {
  kind := .prohibition,
  who := "Должностные лица, журналисты и иные творческие работники организаций СМИ, если они являются кандидатами, их доверенными лицами либо представителями избирательных объединений",
  what := "Запрещает перечисленным лицам участвовать в освещении избирательной кампании через средства массовой информации.",
  quote := "запрещается участвовать в освещении избирательной кампании через средства массовой информации"
}

def article40CopiesOfOrdersSubmittedWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)

theorem article40_copy_of_release_order_deadline_is_five_days : article40CopiesOfOrdersSubmittedWithinFiveDays 5 = true ∧ article40CopiesOfOrdersSubmittedWithinFiveDays 6 = false := by decide

def article40MunicipalCandidateServiceExemptionThresholdMet (registeredElectors : Nat) : Bool := decide (registeredElectors ≤ 5000)

theorem article40_municipal_service_exception_ceiling_is_five_thousand_electors : article40MunicipalCandidateServiceExemptionThresholdMet 5000 = true ∧ article40MunicipalCandidateServiceExemptionThresholdMet 5001 = false := by decide

def article40Coverage : ArticleCoverage := {
  articleNumber := 40,
  expectedProvisionIds := ["article-40/paragraph-1", "article-40/paragraph-2", "article-40/paragraph-3", "article-40/paragraph-4", "article-40/paragraph-5", "article-40/paragraph-5.a", "article-40/paragraph-5.b", "article-40/paragraph-5.v", "article-40/paragraph-5.g", "article-40/paragraph-5.d", "article-40/paragraph-5.e", "article-40/paragraph-5.zh", "article-40/paragraph-5.z", "article-40/paragraph-6", "article-40/paragraph-7"],
  provisions := [
    { id := "article-40/paragraph-1", status := .active, rules := [article40NormP1] },
    { id := "article-40/paragraph-2", status := .active, rules := [article40NormP2] },
    { id := "article-40/paragraph-3", status := .repealed, rules := [] },
    { id := "article-40/paragraph-4", status := .active, rules := [article40NormP4] },
    { id := "article-40/paragraph-5", status := .active, rules := [article40NormP5] },
    { id := "article-40/paragraph-5.a", status := .active, rules := [article40NormP5_a] },
    { id := "article-40/paragraph-5.b", status := .active, rules := [article40NormP5_b] },
    { id := "article-40/paragraph-5.v", status := .active, rules := [article40NormP5_v] },
    { id := "article-40/paragraph-5.g", status := .active, rules := [article40NormP5_g] },
    { id := "article-40/paragraph-5.d", status := .active, rules := [article40NormP5_d] },
    { id := "article-40/paragraph-5.e", status := .active, rules := [article40NormP5_e] },
    { id := "article-40/paragraph-5.zh", status := .active, rules := [article40NormP5_zh] },
    { id := "article-40/paragraph-5.z", status := .active, rules := [article40NormP5_z] },
    { id := "article-40/paragraph-6", status := .active, rules := [article40NormP6] },
    { id := "article-40/paragraph-7", status := .active, rules := [article40NormP7] }
  ]
}

theorem article40Coverage_complete : article40Coverage.complete = true := by decide

theorem article40Coverage_valid : article40Coverage.valid = true := by decide

end RFElectionLaw
