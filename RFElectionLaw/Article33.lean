import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 33 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article33NormP1 : Norm := {
  kind := .procedure,
  who := "Избирательная комиссия и инициатор выдвижения",
  what := "Устанавливает обязанность уведомить избирательную комиссию о выдвижении кандидата, в том числе в составе списка, в порядке, установленном законом.",
  quote := "О выдвижении кандидата (кандидатов), в том числе в составе списка кандидатов, избирательная комиссия уведомляется"
}

def article33NormP2 : Norm := {
  kind := .procedure,
  who := "Выдвинутое лицо и соответствующая избирательная комиссия",
  what := "Определяет момент, с которого комиссия считается уведомлённой, а кандидат — выдвинутым: поступление письменного заявления о согласии баллотироваться с обязательством прекратить несовместимую деятельность при избрании.",
  quote := "Соответствующая избирательная комиссия считается уведомленной о выдвижении кандидата"
}

def article33NormP2_1 : Norm := {
  kind := .duty,
  who := "Кандидат",
  what := "Требует указать в заявлении сведения об имевшейся или имеющейся судимости, а при снятии или погашении — дату такого снятия или погашения; также сведения о статусе иностранного агента либо аффилированности.",
  quote := "Если у кандидата имелась или имеется судимость, в заявлении, предусмотренном пунктом 2 настоящей статьи, указываются сведения о судимости кандидата"
}

def article33NormP2_2 : Norm := {
  kind := .duty,
  who := "Кандидат или уполномоченный представитель избирательного объединения",
  what := "Устанавливает перечень документов, представляемых вместе с заявлением о согласии баллотироваться.",
  quote := "Вместе с заявлением, предусмотренным пунктом 2 настоящей статьи, представляются:"
}

def article33NormP2_2_a : Norm := {
  kind := .duty,
  who := "Кандидат или уполномоченный представитель избирательного объединения",
  what := "Требует представить заверенную копию паспорта либо заменяющего его документа; закон может предусматривать предъявление паспорта для изготовления копии комиссией.",
  quote := "копия паспорта (отдельных страниц паспорта, определенных Центральной избирательной комиссией Российской Федерации) или документа, заменяющего паспорт гражданина"
}

def article33NormP2_2_b : Norm := {
  kind := .duty,
  who := "Кандидат или уполномоченный представитель избирательного объединения",
  what := "Требует представить заверенные копии документов, подтверждающих образование, место работы или службы, должность (род занятий) и статус депутата, если законом не установлен иной срок.",
  quote := "заверенные соответственно кандидатом или уполномоченным представителем избирательного объединения копии документов, подтверждающих указанные в заявлении сведения об образовании"
}

def article33NormP2_2_v : Norm := {
  kind := .duty,
  who := "Кандидат",
  what := "При изменении фамилии, имени или отчества требует представить копии соответствующих документов.",
  quote := "если кандидат менял фамилию, или имя, или отчество, - копии соответствующих документов."
}

def article33NormP3 : Norm := {
  kind := .duty,
  who := "Кандидат или каждый кандидат из списка кандидатов",
  what := "Требует представить сведения о доходах, источниках доходов, имуществе, счетах, вкладах и ценных бумагах по установленной форме; для отдельных выборов предусмотрены дополнительные сведения о семье и специальное решение суда.",
  quote := "должны быть представлены сведения о размере и об источниках доходов кандидата"
}

def article33NormP3_1 : Norm := {
  kind := .duty,
  who := "Кандидат на указанных в пункте видах выборов",
  what := "Требует дополнительно представить сведения об зарубежной недвижимости, источниках её приобретения и зарубежных имущественных обязательствах, а также расходы по крупным сделкам за последние три года.",
  quote := "в избирательную комиссию также должны быть представлены составленные по форме, предусмотренной указом Президента Российской Федерации:"
}

def article33NormP3_1_a : Norm := {
  kind := .duty,
  who := "Кандидат, его супруг и несовершеннолетние дети — в части раскрываемых сведений",
  what := "Охватывает сведения о зарубежной недвижимости, источниках средств на её приобретение и зарубежных имущественных обязательствах кандидата и членов семьи.",
  quote := "сведения о принадлежащем кандидату, его супругу и несовершеннолетним детям недвижимом имуществе"
}

def article33NormP3_1_b : Norm := {
  kind := .duty,
  who := "Кандидат, его супруг и несовершеннолетние дети — в части раскрываемых расходов",
  what := "Охватывает сведения о сделках приобретения определённых активов за последние три года, если цена сделки превышает общий доход кандидата и супруга за три предшествующих года, и об источниках средств.",
  quote := "сведения о своих расходах, а также о расходах своих супруга и несовершеннолетних детей по каждой сделке"
}

def article33NormP3_2 : Norm := {
  kind := .delegation,
  who := "Президент Российской Федерации",
  what := "Передаёт указу Президента РФ установление порядка проверки сведений, перечисленных в пункте 3.1 статьи 33.",
  quote := "Порядок проверки сведений, указанных в пункте 3 1 настоящей статьи, устанавливается указом Президента Российской Федерации."
}

def article33NormP3_3 : Norm := {
  kind := .duty,
  who := "Кандидат на соответствующих выборах",
  what := "Обязывает к моменту представления документов для регистрации закрыть зарубежные банковские счета и вклады, прекратить хранение наличных средств и ценностей в зарубежных банках и (или) отчуждать иностранные финансовые инструменты.",
  quote := "кандидат обязан к моменту представления документов, необходимых для регистрации кандидата, списка кандидатов, закрыть счета"
}

def article33NormP3_4 : Norm := {
  kind := .duty,
  who := "Кандидат на выборах перечисленных уровней",
  what := "Обязывает прекратить статус иностранного агента к моменту представления документов, необходимых для регистрации кандидата или списка кандидатов.",
  quote := "кандидат обязан к моменту представления документов, необходимых для регистрации кандидата, списка кандидатов, прекратить статус иностранного агента."
}

def article33NormP4 : Norm := {
  kind := .exception,
  who := "Кандидаты на муниципальных выборах при средней норме представительства не более пяти тысяч избирателей",
  what := "Освобождает кандидатов от представления сведений о доходах и имуществе по пункту 3, если закон субъекта РФ не установил иное.",
  quote := "кандидаты не обязаны представлять в соответствующую избирательную комиссию сведения, предусмотренные пунктом 3 настоящей статьи"
}

def article33NormP5 : Norm := {
  kind := .duty,
  who := "Кандидат, кроме кандидата, выдвинутого в составе списка кандидатов",
  what := "Устанавливает обязанность лично представить перечисленные документы; допускает представление иными лицами по просьбе кандидата в предусмотренных случаях.",
  quote := "кандидат (кроме кандидата, выдвинутого в списке кандидатов) обязан представить лично."
}

def article33NormP5_1 : Norm := {
  kind := .right,
  who := "Кандидат, являющийся инвалидом и не имеющий возможности самостоятельно подготовить или подписать документы",
  what := "Предоставляет право воспользоваться помощью другого лица; полномочия помощника по заполнению или заверению соответствующих документов подлежат нотариальному удостоверению.",
  quote := "данное лицо вправе воспользоваться для этого помощью другого лица."
}

def article33NormP6 : Norm := {
  kind := .procedure,
  who := "Избирательная комиссия и соответствующие органы, учреждения и организации",
  what := "Регулирует проверку представленных сведений: обычные сроки ответа составляют 10 или 20 дней в зависимости от вида сведений; при обращении не позднее чем за 10 дней до голосования срок определяет комиссия; допускается электронная межведомственная проверка с УКЭП.",
  quote := "Избирательная комиссия обращается, в том числе с представлением, для проверки достоверности сведений о кандидатах"
}

def article33NormP6_1 : Norm := {
  kind := .procedure,
  who := "Избирательная комиссия",
  what := "Определяет основания и случаи проверки выполнения требований о зарубежных счетах, денежных средствах, ценностях и иностранных финансовых инструментах.",
  quote := "Проверка выполнения требований, предусмотренных пунктом 3 3 настоящей статьи, осуществляется по основаниям"
}

def article33NormP6_2 : Norm := {
  kind := .power,
  who := "ЦИК России и избирательные комиссии субъектов Российской Федерации",
  what := "Наделяет ЦИК России и комиссии субъектов правом запрашивать у кредитных организаций сведения о счетах и вкладах кандидатов, а в установленных законом случаях — членов их семей.",
  quote := "запрашивают у кредитных организаций имеющиеся у них сведения о счетах"
}

def article33NormP6_3 : Norm := {
  kind := .power,
  who := "ЦИК России и избирательные комиссии субъектов Российской Федерации",
  what := "Наделяет ЦИК России и комиссии субъектов правом запрашивать у держателей реестра и депозитариев сведения о ценных бумагах кандидатов и, в предусмотренных случаях, членов их семей.",
  quote := "запрашивают у держателей реестра и депозитариев имеющиеся у них сведения о ценных бумагах"
}

def article33NormP6_4 : Norm := {
  kind := .procedure,
  who := "ЦИК России и избирательные комиссии субъектов Российской Федерации",
  what := "Регулирует направление запросов в кредитные организации, держателям реестра и депозитариям и получение электронных сведений через информационные ресурсы Банка России.",
  quote := "направляют в кредитные организации, держателям реестра и депозитариям запросы о представлении сведений"
}

def article33NormP6_5 : Norm := {
  kind := .duty,
  who := "ЦИК России и избирательные комиссии субъектов Российской Федерации",
  what := "Устанавливает обязательные идентификационные данные, которые должны содержаться в запросе о сведениях кандидата и членов его семьи.",
  quote := "Запрос о представлении сведений, направляемый Центральной избирательной комиссией Российской Федерации, избирательными комиссиями субъектов Российской Федерации в кредитные организации"
}

def article33NormP6_6 : Norm := {
  kind := .delegation,
  who := "Банк России по согласованию с Центральной избирательной комиссией Российской Федерации",
  what := "Передаёт Банку России по согласованию с ЦИК России установление порядка получения запросов и направления имеющихся сведений кредитными организациями, держателями реестра и депозитариями.",
  quote := "Порядок получения кредитными организациями, держателями реестра и депозитариями от Центральной избирательной комиссии Российской Федерации"
}

def article33NormP6_7 : Norm := {
  kind := .duty,
  who := "ЦИК России, избирательные комиссии субъектов Российской Федерации и комиссии, направившие сведения",
  what := "Обязывает передавать результаты проверки сведений, полученных от кредитных организаций, держателей реестра и депозитариев, комиссиям, представившим данные о кандидатах и членах их семей.",
  quote := "Результаты проверки сведений, указанных в пунктах 6 2 и 6 3 настоящей статьи, полученные Центральной избирательной комиссией Российской Федерации"
}

def article33NormP6_8 : Norm := {
  kind := .procedure,
  who := "Избирательная комиссия и федеральный орган исполнительной власти, отвечающий за регистрацию некоммерческих организаций",
  what := "Устанавливает запрос комиссией сведений о статусе кандидата как иностранного агента или аффилированного с иностранным агентом; федеральный орган сообщает результат в течение 10 дней либо в срок, установленный комиссией, если обращение поступило за 10 и менее дней до голосования.",
  quote := "Избирательная комиссия при проведении проверки сведений о том, является ли кандидат иностранным агентом либо кандидатом, аффилированным с иностранным агентом, обращается"
}

def article33NormP7 : Norm := {
  kind := .duty,
  who := "Избирательная комиссия, организующая выборы",
  what := "Обязывает довести до избирателей сведения о кандидатах, представленные при выдвижении, в установленном объёме, включая соответствующие сведения об иностранном агенте или аффилированном лице.",
  quote := "Избирательная комиссия доводит до сведения избирателей сведения о кандидатах, представленные при их выдвижении"
}

def article33NormP8 : Norm := {
  kind := .duty,
  who := "Избирательная комиссия",
  what := "Обязывает направить в средства массовой информации сведения о выявленных фактах недостоверности сведений, представленных кандидатами.",
  quote := "Избирательная комиссия направляет в средства массовой информации сведения о выявленных фактах недостоверности представленных кандидатами сведений."
}

def article33NormP9 : Norm := {
  kind := .duty,
  who := "Законодатель, устанавливающий период выдвижения и сбора подписей; избирательная комиссия — в части времени окончания",
  what := "Устанавливает минимальную продолжительность периода выдвижения и поддержки кандидатов: 40 дней на федеральных выборах, 30 дней на досрочных федеральных выборах и выборах в органы субъектов РФ, 20 дней на муниципальных выборах; время окончания для выборов субъектов РФ и муниципальных выборов — 18:00 по местному времени.",
  quote := "Установленный законом период, включающий в себя выдвижение кандидатов, списков кандидатов, а также сбор подписей избирателей"
}

def article33GeneralVerificationResponseWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)

def article33IncomePropertyVerificationResponseWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 20)

def article33LateVerificationRequest (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≤ 10)

def article33ForeignAgentVerificationResponseWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)

def article33FederalNominationPeriodLongEnough (days : Nat) : Bool := decide (40 ≤ days)

def article33EarlyFederalNominationPeriodLongEnough (days : Nat) : Bool := decide (30 ≤ days)

def article33RegionalNominationPeriodLongEnough (days : Nat) : Bool := decide (30 ≤ days)

def article33MunicipalNominationPeriodLongEnough (days : Nat) : Bool := decide (20 ≤ days)

def article33RegionalOrMunicipalPeriodEndsAt18Local (minuteOfDay : Nat) : Bool := decide (minuteOfDay = 1080)

theorem article33_general_verification_response_period_is_ten_days : article33GeneralVerificationResponseWithinDays 10 = true ∧ article33GeneralVerificationResponseWithinDays 11 = false := by decide

theorem article33_income_property_verification_response_period_is_twenty_days : article33IncomePropertyVerificationResponseWithinDays 20 = true ∧ article33IncomePropertyVerificationResponseWithinDays 21 = false := by decide

theorem article33_late_request_threshold_is_ten_days : article33LateVerificationRequest 10 = true ∧ article33LateVerificationRequest 11 = false := by decide

theorem article33_foreign_agent_verification_response_period_is_ten_days : article33ForeignAgentVerificationResponseWithinDays 10 = true ∧ article33ForeignAgentVerificationResponseWithinDays 11 = false := by decide

theorem article33_federal_nomination_period_minimum_is_forty_days : article33FederalNominationPeriodLongEnough 40 = true ∧ article33FederalNominationPeriodLongEnough 39 = false := by decide

theorem article33_early_federal_nomination_period_minimum_is_thirty_days : article33EarlyFederalNominationPeriodLongEnough 30 = true ∧ article33EarlyFederalNominationPeriodLongEnough 29 = false := by decide

theorem article33_regional_nomination_period_minimum_is_thirty_days : article33RegionalNominationPeriodLongEnough 30 = true ∧ article33RegionalNominationPeriodLongEnough 29 = false := by decide

theorem article33_municipal_nomination_period_minimum_is_twenty_days : article33MunicipalNominationPeriodLongEnough 20 = true ∧ article33MunicipalNominationPeriodLongEnough 19 = false := by decide

theorem article33_regional_and_municipal_cutoff_is_1800_local : article33RegionalOrMunicipalPeriodEndsAt18Local 1080 = true ∧ article33RegionalOrMunicipalPeriodEndsAt18Local 1079 = false := by decide

def article33Coverage : ArticleCoverage := {
  articleNumber := 33,
  expectedProvisionIds := ["article-33/paragraph-1", "article-33/paragraph-2", "article-33/paragraph-2.1", "article-33/paragraph-2.2", "article-33/paragraph-2.2.a", "article-33/paragraph-2.2.b", "article-33/paragraph-2.2.v", "article-33/paragraph-3", "article-33/paragraph-3.1", "article-33/paragraph-3.1.a", "article-33/paragraph-3.1.b", "article-33/paragraph-3.2", "article-33/paragraph-3.3", "article-33/paragraph-3.4", "article-33/paragraph-4", "article-33/paragraph-5", "article-33/paragraph-5.1", "article-33/paragraph-6", "article-33/paragraph-6.1", "article-33/paragraph-6.2", "article-33/paragraph-6.3", "article-33/paragraph-6.4", "article-33/paragraph-6.5", "article-33/paragraph-6.6", "article-33/paragraph-6.7", "article-33/paragraph-6.8", "article-33/paragraph-7", "article-33/paragraph-8", "article-33/paragraph-9"],
  provisions := [
    { id := "article-33/paragraph-1", status := .active, rules := [article33NormP1] },
    { id := "article-33/paragraph-2", status := .active, rules := [article33NormP2] },
    { id := "article-33/paragraph-2.1", status := .active, rules := [article33NormP2_1] },
    { id := "article-33/paragraph-2.2", status := .active, rules := [article33NormP2_2] },
    { id := "article-33/paragraph-2.2.a", status := .active, rules := [article33NormP2_2_a] },
    { id := "article-33/paragraph-2.2.b", status := .active, rules := [article33NormP2_2_b] },
    { id := "article-33/paragraph-2.2.v", status := .active, rules := [article33NormP2_2_v] },
    { id := "article-33/paragraph-3", status := .active, rules := [article33NormP3] },
    { id := "article-33/paragraph-3.1", status := .active, rules := [article33NormP3_1] },
    { id := "article-33/paragraph-3.1.a", status := .active, rules := [article33NormP3_1_a] },
    { id := "article-33/paragraph-3.1.b", status := .active, rules := [article33NormP3_1_b] },
    { id := "article-33/paragraph-3.2", status := .active, rules := [article33NormP3_2] },
    { id := "article-33/paragraph-3.3", status := .active, rules := [article33NormP3_3] },
    { id := "article-33/paragraph-3.4", status := .active, rules := [article33NormP3_4] },
    { id := "article-33/paragraph-4", status := .active, rules := [article33NormP4] },
    { id := "article-33/paragraph-5", status := .active, rules := [article33NormP5] },
    { id := "article-33/paragraph-5.1", status := .active, rules := [article33NormP5_1] },
    { id := "article-33/paragraph-6", status := .active, rules := [article33NormP6] },
    { id := "article-33/paragraph-6.1", status := .active, rules := [article33NormP6_1] },
    { id := "article-33/paragraph-6.2", status := .active, rules := [article33NormP6_2] },
    { id := "article-33/paragraph-6.3", status := .active, rules := [article33NormP6_3] },
    { id := "article-33/paragraph-6.4", status := .active, rules := [article33NormP6_4] },
    { id := "article-33/paragraph-6.5", status := .active, rules := [article33NormP6_5] },
    { id := "article-33/paragraph-6.6", status := .active, rules := [article33NormP6_6] },
    { id := "article-33/paragraph-6.7", status := .active, rules := [article33NormP6_7] },
    { id := "article-33/paragraph-6.8", status := .active, rules := [article33NormP6_8] },
    { id := "article-33/paragraph-7", status := .active, rules := [article33NormP7] },
    { id := "article-33/paragraph-8", status := .active, rules := [article33NormP8] },
    { id := "article-33/paragraph-9", status := .active, rules := [article33NormP9] }
  ]
}

theorem article33Coverage_complete : article33Coverage.complete = true := by decide

theorem article33Coverage_valid : article33Coverage.valid = true := by decide

end RFElectionLaw
