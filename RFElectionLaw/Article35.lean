import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 35 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article35NormP1 : Norm := {
  kind := .permission,
  who := "Избирательные объединения",
  what := "Вправе выдвигать кандидатов и списки; количество кандидатов зависит от вида округа, а кандидат в едином списке указывается только один раз.",
  quote := "Избирательные объединения вправе выдвигать кандидатов, списки кандидатов."
}

def article35NormP1_1 : Norm := {
  kind := .permission,
  who := "Законодатель субъекта Российской Федерации и избирательные объединения",
  what := "Региональный закон может предусмотреть выдвижение списка кандидатов по одномандатным или многомандатным округам с закреплением округа за каждым кандидатом.",
  quote := "Законом субъекта Российской Федерации может быть предусмотрено выдвижение избирательным объединением кандидатов по одномандатным (многомандатным) избирательным округам списком"
}

def article35NormP2 : Norm := {
  kind := .procedure,
  who := "Политические партии и иные общественные объединения",
  what := "Устанавливает порядок партийного выдвижения по закону о политических партиях, а выдвижение иными общественными объединениями — на съездах, конференциях или собраниях тайным голосованием.",
  quote := "Выдвижение кандидатов, списков кандидатов политическими партиями осуществляется в соответствии с Федеральным законом"
}

def article35NormP2_1 : Norm := {
  kind := .permission,
  who := "Зарегистрированные общественные объединения, не являющиеся политическими партиями",
  what := "Могут предлагать кандидатуры для включения в списки кандидатов, выдвигаемые избирательными объединениями, на муниципальных выборах.",
  quote := "зарегистрированные в соответствии с законом общественные объединения, не являющиеся политическими партиями, их структурные подразделения вправе предлагать кандидатуры"
}

def article35NormP9 : Norm := {
  kind := .duty,
  who := "Федеральный орган исполнительной власти, уполномоченный в сфере регистрации общественных объединений и политических партий, и его территориальные органы",
  what := "Составляют список объединений, имеющих право участвовать в выборах, публикуют его и направляют организующей выборы комиссии не позднее трёх дней после публикации решения о назначении выборов.",
  quote := "не позднее чем через три дня со дня официального опубликования (публикации) решения о назначении выборов размещают указанный список"
}

def article35NormP10 : Norm := {
  kind := .other,
  who := "Избирательное объединение, кандидат и избирательная комиссия",
  what := "Определяет допустимое наименование объединения и использование полного, сокращённого либо краткого наименования в бюллетене и документах; длина используемого названия ограничена семью словами.",
  quote := "Наименованием избирательного объединения является наименование, указанное в документе о государственной регистрации избирательного объединения"
}

def article35NormP12 : Norm := {
  kind := .permission,
  who := "Избирательное объединение",
  what := "В случаях и порядке, предусмотренных законом, вправе представить в комиссию свою эмблему, описание которой содержится в уставе.",
  quote := "избирательное объединение вправе представить в соответствующую избирательную комиссию свою эмблему"
}

def article35NormP13 : Norm := {
  kind := .prohibition,
  who := "Избирательное объединение",
  what := "После представления наименования и эмблемы в соответствующую комиссию их изменение не допускается.",
  quote := "Изменение наименований и эмблем избирательных объединений после представления таких наименований и эмблем"
}

def article35NormP13_1 : Norm := {
  kind := .delegation,
  who := "Законодатель субъекта Российской Федерации",
  what := "Может установить количество и порядок назначения и регистрации уполномоченных представителей кандидатов и избирательных объединений на региональных и муниципальных выборах.",
  quote := "количество, порядок назначения и регистрации избирательными комиссиями уполномоченных представителей кандидатов и избирательных объединений могут быть установлены законом субъекта Российской Федерации"
}

def article35NormP13_2 : Norm := {
  kind := .prohibition,
  who := "Кандидаты и избирательные объединения при назначении уполномоченных представителей",
  what := "Запрещает назначать уполномоченными представителями лиц из реестра иностранных агентов и единого реестра причастных к экстремистской или террористической деятельности.",
  quote := "Уполномоченными представителями кандидатов и избирательных объединений не могут быть лица, включенные в реестр иностранных агентов"
}

def article35NormP14 : Norm := {
  kind := .procedure,
  who := "Избирательное объединение и организующая выборы избирательная комиссия",
  what := "Регулирует представление списка кандидатов и документов, его заверение комиссией в течение трёх дней, отказ при отсутствии документов или нарушении требований и исключение кандидата при непредставлении необходимых документов.",
  quote := "Список кандидатов, выдвинутый избирательным объединением, представляется в избирательную комиссию, организующую выборы"
}

def article35NormP14_1 : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель избирательного объединения",
  what := "При выдвижении кандидатов списком по одномандатным или многомандатным округам представляет заявления кандидатов и предусмотренный законом комплект подтверждающих документов.",
  quote := "уполномоченный представитель избирательного объединения вместе с заявлением каждого кандидата"
}

def article35NormP14_1_a : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель избирательного объединения",
  what := "Представляет список кандидатов по одномандатным или многомандатным округам с идентификационными сведениями кандидатов и указанием их округов.",
  quote := "список кандидатов по одномандатным (многомандатным) избирательным округам, в котором указываются фамилия, имя и отчество каждого включенного в него кандидата"
}

def article35NormP14_1_v : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель избирательного объединения",
  what := "Представляет решение о назначении уполномоченного представителя с установленными идентификационными и служебными сведениями о нём.",
  quote := "решение о назначении уполномоченного представителя избирательного объединения, в котором указываются его фамилия, имя и отчество"
}

def article35NormP14_1_g : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель избирательного объединения",
  what := "Представляет нотариально удостоверенную копию документа о регистрации объединения либо документ о внесении записи в ЕГРЮЛ; для объединения без статуса юридического лица — также решение о создании.",
  quote := "нотариально удостоверенную копию документа о государственной регистрации избирательного объединения"
}

def article35NormP14_1_d : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель общественного объединения, не являющегося политической партией",
  what := "Представляет копию устава такого общественного объединения, заверенную постоянно действующим руководящим органом.",
  quote := "для общественных объединений (за исключением политических партий, их региональных отделений и иных структурных подразделений) - копию устава общественного объединения"
}

def article35NormP14_1_e : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель избирательного объединения",
  what := "Представляет решение соответствующего партийного или общественного органа о выдвижении кандидатов списком по одномандатным или многомандатным округам.",
  quote := "решение съезда политической партии"
}

def article35NormP14_1_zh : Norm := {
  kind := .duty,
  who := "Уполномоченный представитель избирательного объединения",
  what := "Представляет документ о согласовании кандидатур с органом объединения, если такое согласование предусмотрено уставом.",
  quote := "документ, подтверждающий согласование с соответствующим органом политической партии, иного общественного объединения кандидатур"
}

def article35NormP14_2 : Norm := {
  kind := .procedure,
  who := "Организующая выборы избирательная комиссия",
  what := "В течение трёх дней решает вопрос о заверении списка кандидатов по округам или мотивированном отказе; устанавливает основания исключения отдельных кандидатов до заверения списка.",
  quote := "Организующая выборы избирательная комиссия в течение трех дней после дня приема документов"
}

def article35NormP14_2_1 : Norm := {
  kind := .duty,
  who := "Организующая выборы избирательная комиссия",
  what := "После отмены отказа в заверении списка повторно рассматривает вопрос не позднее одного дня после вступления судебного решения в силу или принятия соответствующего решения комиссии.",
  quote := "Если решение организующей выборы избирательной комиссии об отказе в заверении списка кандидатов, списка кандидатов по одномандатным (многомандатным) избирательным округам отменено избирательной комиссией в порядке, установленном пунктами 6 и 7 статьи 75 настоящего Федерального закона, или судом, организующая выборы избирательная комиссия обязана повторно рассмотреть вопрос о заверении списка кандидатов, списка кандидатов по одномандатным (многомандатным) избирательным округам не позднее чем через один день после дня вступления в законную силу соответствующего решения суда или дня принятия соответствующего решения избирательной комиссии, предусмотренного подпунктом \"в\" пункта 6 статьи 75 настоящего Федерального закона."
}

def article35NormP14_3 : Norm := {
  kind := .procedure,
  who := "Организующая выборы избирательная комиссия и уполномоченный представитель избирательного объединения",
  what := "Выдаёт решение о заверении списка или отказе в течение одних суток; направляет заверенные материалы в окружные комиссии, а кандидат после представления документов статьи 33 приобретает статус выдвинутого.",
  quote := "выдается уполномоченному представителю избирательного объединения в течение одних суток"
}

def article35NormP14_4 : Norm := {
  kind := .duty,
  who := "Избирательное объединение",
  what := "Представляет список на бумаге по установленной форме; список должен быть прошит, пронумерован (кроме одностраничного), подписан и скреплён печатью при наличии статуса юридического лица.",
  quote := "Список кандидатов, список кандидатов по одномандатным (многомандатным) избирательным округам должен быть прошит, пронумерован"
}

def article35NormP14_5 : Norm := {
  kind := .duty,
  who := "Кандидат, выдвинутый по одномандатному или многомандатному округу",
  what := "Когда региональный закон не предусматривает заверение списка организующей комиссией, представляет документы, требуемые пунктом 14.5, в окружную комиссию вместе с документами по статье 33.",
  quote := "кандидаты представляют в соответствии с пунктом 5 статьи 33 настоящего Федерального закона в окружные избирательные комиссии следующие документы"
}

def article35NormP14_5_a : Norm := {
  kind := .duty,
  who := "Кандидат, выдвинутый по одномандатному или многомандатному округу",
  what := "Представляет нотариально удостоверенную копию документа о государственной регистрации объединения или документ о записи в ЕГРЮЛ, а при отсутствии статуса юридического лица — решение о создании.",
  quote := "нотариально удостоверенную копию документа о государственной регистрации избирательного объединения"
}

def article35NormP14_5_b : Norm := {
  kind := .duty,
  who := "Кандидат, выдвинутый общественным объединением, не являющимся политической партией",
  what := "Представляет копию устава общественного объединения, заверенную постоянно действующим руководящим органом.",
  quote := "для общественных объединений (за исключением политических партий, их региональных отделений и иных структурных подразделений) - копию устава общественного объединения"
}

def article35NormP14_5_v : Norm := {
  kind := .duty,
  who := "Кандидат, выдвинутый избирательным объединением",
  what := "Представляет решение съезда, конференции или собрания соответствующего партийного или общественного органа о выдвижении по округу.",
  quote := "решение съезда политической партии"
}

def article35NormP14_5_g : Norm := {
  kind := .duty,
  who := "Кандидат, выдвинутый избирательным объединением",
  what := "Представляет документ о согласовании кандидатуры, если такое согласование предусмотрено уставом объединения.",
  quote := "документ, подтверждающий согласование с соответствующим органом политической партии, иного общественного объединения кандидатуры"
}

def article35NormP14_6 : Norm := {
  kind := .permission,
  who := "Уполномоченный представитель избирательного объединения или первый кандидат, представивший документы",
  what := "Может представить некоторые общие документы объединения за нескольких выдвинутых кандидатов; остальные кандидаты вправе их повторно не представлять.",
  quote := "документы, предусмотренные подпунктами \"а\" и \"б\" пункта 14 5 настоящей статьи, может представить уполномоченный представитель избирательного объединения"
}

def article35NormP15 : Norm := {
  kind := .prohibition,
  who := "Избирательное объединение",
  what := "После представления списка его состав и порядок размещения кандидатов нельзя менять, кроме случаев выбытия или исключения; изменение округа возможно только при согласии кандидата и если это допускает закон.",
  quote := "его состав и порядок размещения в нем кандидатов не могут быть изменены"
}

def article35NormP16 : Norm := {
  kind := .delegation,
  who := "Законодатель субъекта Российской Федерации",
  what := "Может установить проходной порог при пропорциональном распределении мандатов, но не выше пяти процентов; при этом к распределению должны допускаться не менее двух списков, вместе набравших более половины голосов.",
  quote := "минимальный процент голосов избирателей, полученных списком кандидатов, который не может быть более 5 процентов"
}

def article35NormP18 : Norm := {
  kind := .delegation,
  who := "Законодатель субъекта Российской Федерации",
  what := "Может установить муниципальный проходной порог не выше пяти процентов с требованием допустить не менее двух списков, вместе получивших более половины голосов.",
  quote := "минимальный процент голосов избирателей, полученных списком кандидатов, который не может быть более 5 процентов"
}

def article35NormP19 : Norm := {
  kind := .duty,
  who := "Органы, назначающие муниципальные выборы",
  what := "Устанавливает проведение выборов в представительные органы поселений с населением менее 3000 человек и органов с численностью менее 15 депутатов по одномандатным и (или) многомандатным округам.",
  quote := "с численностью населения менее 3000 человек"
}

def article35NormP20 : Norm := {
  kind := .duty,
  who := "Законодатель субъекта Российской Федерации",
  what := "Для предусмотренного случая пропорционального распределения мандатов на муниципальных выборах требует распределять не менее десяти депутатских мандатов по спискам.",
  quote := "распределению между указанными списками кандидатов подлежат не менее 10 депутатских мандатов"
}

def article35PartyEligibilityListPublishedWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)

def article35PartyListEndorsementWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)

def article35ListReconsiderationAfterReversalWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 1)

def article35DecisionDeliveredWithinHours (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 24)

def article35MunicipalPopulationBelowThreshold (population : Nat) : Bool := decide (population < 3000)

def article35MunicipalBodyBelowSeatThreshold (deputies : Nat) : Bool := decide (deputies < 15)

def article35MinimumProportionalMandates (mandates : Nat) : Bool := decide (10 ≤ mandates)

theorem article35_party_list_publication_period_is_three_days : article35PartyEligibilityListPublishedWithinDays 3 = true ∧ article35PartyEligibilityListPublishedWithinDays 4 = false := by decide

theorem article35_list_endorsement_period_is_three_days : article35PartyListEndorsementWithinDays 3 = true ∧ article35PartyListEndorsementWithinDays 4 = false := by decide

theorem article35_reconsideration_period_is_one_day : article35ListReconsiderationAfterReversalWithinDays 1 = true ∧ article35ListReconsiderationAfterReversalWithinDays 2 = false := by decide

theorem article35_delivery_period_is_one_day : article35DecisionDeliveredWithinHours 24 = true ∧ article35DecisionDeliveredWithinHours 25 = false := by decide

theorem article35_municipal_population_threshold_is_three_thousand : article35MunicipalPopulationBelowThreshold 2999 = true ∧ article35MunicipalPopulationBelowThreshold 3000 = false := by decide

theorem article35_municipal_body_threshold_is_fifteen_deputies : article35MunicipalBodyBelowSeatThreshold 14 = true ∧ article35MunicipalBodyBelowSeatThreshold 15 = false := by decide

theorem article35_minimum_proportional_mandate_count_is_ten : article35MinimumProportionalMandates 10 = true ∧ article35MinimumProportionalMandates 9 = false := by decide

def article35Coverage : ArticleCoverage := {
  articleNumber := 35,
  expectedProvisionIds := ["article-35/paragraph-1", "article-35/paragraph-1.1", "article-35/paragraph-2", "article-35/paragraph-2.1", "article-35/paragraph-3", "article-35/paragraph-4", "article-35/paragraph-5", "article-35/paragraph-6", "article-35/paragraph-7", "article-35/paragraph-8", "article-35/paragraph-9", "article-35/paragraph-10", "article-35/paragraph-11", "article-35/paragraph-12", "article-35/paragraph-13", "article-35/paragraph-13.1", "article-35/paragraph-13.2", "article-35/paragraph-14", "article-35/paragraph-14.1", "article-35/paragraph-14.1.a", "article-35/paragraph-14.1.b", "article-35/paragraph-14.1.v", "article-35/paragraph-14.1.g", "article-35/paragraph-14.1.d", "article-35/paragraph-14.1.e", "article-35/paragraph-14.1.zh", "article-35/paragraph-14.2", "article-35/paragraph-14.2-1", "article-35/paragraph-14.3", "article-35/paragraph-14.4", "article-35/paragraph-14.5", "article-35/paragraph-14.5.a", "article-35/paragraph-14.5.b", "article-35/paragraph-14.5.v", "article-35/paragraph-14.5.g", "article-35/paragraph-14.6", "article-35/paragraph-15", "article-35/paragraph-16", "article-35/paragraph-17", "article-35/paragraph-18", "article-35/paragraph-19", "article-35/paragraph-20"],
  provisions := [
    { id := "article-35/paragraph-1", status := .active, rules := [article35NormP1] },
    { id := "article-35/paragraph-1.1", status := .active, rules := [article35NormP1_1] },
    { id := "article-35/paragraph-2", status := .active, rules := [article35NormP2] },
    { id := "article-35/paragraph-2.1", status := .active, rules := [article35NormP2_1] },
    { id := "article-35/paragraph-3", status := .repealed, rules := [] },
    { id := "article-35/paragraph-4", status := .repealed, rules := [] },
    { id := "article-35/paragraph-5", status := .repealed, rules := [] },
    { id := "article-35/paragraph-6", status := .repealed, rules := [] },
    { id := "article-35/paragraph-7", status := .repealed, rules := [] },
    { id := "article-35/paragraph-8", status := .repealed, rules := [] },
    { id := "article-35/paragraph-9", status := .active, rules := [article35NormP9] },
    { id := "article-35/paragraph-10", status := .active, rules := [article35NormP10] },
    { id := "article-35/paragraph-11", status := .repealed, rules := [] },
    { id := "article-35/paragraph-12", status := .active, rules := [article35NormP12] },
    { id := "article-35/paragraph-13", status := .active, rules := [article35NormP13] },
    { id := "article-35/paragraph-13.1", status := .active, rules := [article35NormP13_1] },
    { id := "article-35/paragraph-13.2", status := .active, rules := [article35NormP13_2] },
    { id := "article-35/paragraph-14", status := .active, rules := [article35NormP14] },
    { id := "article-35/paragraph-14.1", status := .active, rules := [article35NormP14_1] },
    { id := "article-35/paragraph-14.1.a", status := .active, rules := [article35NormP14_1_a] },
    { id := "article-35/paragraph-14.1.b", status := .repealed, rules := [] },
    { id := "article-35/paragraph-14.1.v", status := .active, rules := [article35NormP14_1_v] },
    { id := "article-35/paragraph-14.1.g", status := .active, rules := [article35NormP14_1_g] },
    { id := "article-35/paragraph-14.1.d", status := .active, rules := [article35NormP14_1_d] },
    { id := "article-35/paragraph-14.1.e", status := .active, rules := [article35NormP14_1_e] },
    { id := "article-35/paragraph-14.1.zh", status := .active, rules := [article35NormP14_1_zh] },
    { id := "article-35/paragraph-14.2", status := .active, rules := [article35NormP14_2] },
    { id := "article-35/paragraph-14.2-1", status := .active, rules := [article35NormP14_2_1] },
    { id := "article-35/paragraph-14.3", status := .active, rules := [article35NormP14_3] },
    { id := "article-35/paragraph-14.4", status := .active, rules := [article35NormP14_4] },
    { id := "article-35/paragraph-14.5", status := .active, rules := [article35NormP14_5] },
    { id := "article-35/paragraph-14.5.a", status := .active, rules := [article35NormP14_5_a] },
    { id := "article-35/paragraph-14.5.b", status := .active, rules := [article35NormP14_5_b] },
    { id := "article-35/paragraph-14.5.v", status := .active, rules := [article35NormP14_5_v] },
    { id := "article-35/paragraph-14.5.g", status := .active, rules := [article35NormP14_5_g] },
    { id := "article-35/paragraph-14.6", status := .active, rules := [article35NormP14_6] },
    { id := "article-35/paragraph-15", status := .active, rules := [article35NormP15] },
    { id := "article-35/paragraph-16", status := .active, rules := [article35NormP16] },
    { id := "article-35/paragraph-17", status := .repealed, rules := [] },
    { id := "article-35/paragraph-18", status := .active, rules := [article35NormP18] },
    { id := "article-35/paragraph-19", status := .active, rules := [article35NormP19] },
    { id := "article-35/paragraph-20", status := .active, rules := [article35NormP20] }
  ]
}

theorem article35Coverage_complete : article35Coverage.complete = true := by decide

theorem article35Coverage_valid : article35Coverage.valid = true := by decide

end RFElectionLaw
