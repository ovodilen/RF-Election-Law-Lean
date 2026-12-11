import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 37 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article37NormP1 : Norm := {
  kind := .duty,
  who := "Кандидат, избирательное объединение и инициативная группа референдума",
  what := "Определяет основные объёмы подписей: 0,5 процента для кандидатов/списков, минимум 10 для одномандатного округа; для регионального референдума максимум 2 процента, для местного — максимум 5 процентов и минимум 25 подписей.",
  quote := "Количество подписей, которое необходимо для регистрации кандидатов"
}

def article37NormP1_1 : Norm := {
  kind := .duty,
  who := "Кандидат-самовыдвиженец на должность высшего должностного лица субъекта РФ",
  what := "Количество подписей устанавливается в пределах от 0,5 до 2 процентов зарегистрированных избирателей округа.",
  quote := "не может составлять менее 0,5 процента и более 2 процентов"
}

def article37NormP1_2 : Norm := {
  kind := .duty,
  who := "Кандидат на выборах депутатов Государственной Думы или законодательного органа субъекта РФ",
  what := "Для одномандатного и многомандатного округа требуется 3 процента от числа зарегистрированных избирателей с минимумом 60 подписей для многомандатного округа.",
  quote := "составляет 3 процента от числа избирателей"
}

def article37NormP2 : Norm := {
  kind := .duty,
  who := "Кандидат по многомандатному округу в случаях, не охваченных пунктом 1.2",
  what := "Требуемое число подписей составляет 0,5 процента от числа избирателей округа, делённое на число мандатов, но не менее 10 подписей.",
  quote := "составляет 0,5 процента от числа избирателей"
}

def article37NormP3 : Norm := {
  kind := .permission,
  who := "Федеральный законодатель",
  what := "Может устанавливать квоту на сбор подписей на территории одного субъекта РФ при федеральных выборах.",
  quote := "Федеральными законами может устанавливаться квота на сбор подписей избирателей"
}

def article37NormP4 : Norm := {
  kind := .prohibition,
  who := "Органы, устанавливающие избирательные правила регионального и муниципального уровня",
  what := "Не допускает установления квоты на сбор подписей на части территории субъекта РФ или муниципального образования для перечисленных региональных и местных выборов и референдумов.",
  quote := "Установление квоты на сбор подписей избирателей, участников референдума при проведении выборов"
}

def article37NormP5 : Norm := {
  kind := .duty,
  who := "Кандидат, избирательное объединение и инициативная группа референдума",
  what := "Требует изготавливать подписные листы за счёт соответствующего фонда; задаёт начало сбора подписей и минимальные периоды сбора для регионального (30 дней) и местного (20 дней) референдума.",
  quote := "Подписные листы должны изготавливаться за счет средств соответствующего избирательного фонда"
}

def article37NormP6 : Norm := {
  kind := .prohibition,
  who := "Сборщики подписей, органы власти, органы местного самоуправления и члены комиссий",
  what := "Ограничивает круг лиц, среди которых можно собирать подписи, запрещает участие органов и комиссий с решающим голосом, принуждение и вознаграждение за подпись, а также сбор на рабочих местах и при социальных выплатах; незаконные подписи недействительны.",
  quote := "Подписи могут собираться только среди избирателей, обладающих активным избирательным правом"
}

def article37NormP7 : Norm := {
  kind := .right,
  who := "Гражданин, осуществляющий сбор подписей; кандидат, объединение и инициативная группа",
  what := "Собирать подписи может дееспособный гражданин РФ, достигший 18 лет; работа может выполняться по договору и оплачивается из соответствующего фонда.",
  quote := "достигшему к моменту сбора подписей возраста 18 лет"
}

def article37NormP8 : Norm := {
  kind := .delegation,
  who := "Федеральный законодатель и законодатель субъекта РФ",
  what := "Устанавливает формы подписных листов и порядок их заполнения, заверения и проверки для выборов и референдумов разных уровней.",
  quote := "Форма подписного листа для сбора подписей избирателей"
}

def article37NormP8_1 : Norm := {
  kind := .duty,
  who := "Организующая выборы или референдум комиссия",
  what := "Утверждает образец заполнения подписного листа для указания должностей, наименований органов и территорий, а также округа.",
  quote := "организующая выборы, референдум комиссия утверждает образец заполнения подписного листа"
}

def article37NormP9 : Norm := {
  kind := .duty,
  who := "Кандидат, избирательное объединение и лицо, оформляющее подписной лист",
  what := "Требует указывать предусмотренные сведения о судимости, партийной принадлежности и статусе иностранного агента либо аффилированного лица.",
  quote := "Если у кандидата, данные которого указываются в подписном листе, имелась или имеется судимость"
}

def article37NormP10 : Norm := {
  kind := .duty,
  who := "Кандидат, избирательное объединение и инициативная группа референдума",
  what := "Требует указывать номер специального избирательного счёта или специального счёта фонда референдума в предусмотренных случаях.",
  quote := "указывается номер специального избирательного счета"
}

def article37NormP11 : Norm := {
  kind := .duty,
  who := "Избиратель, участник референдума и лицо, собирающее подписи",
  what := "Устанавливает состав сведений и рукописный способ внесения, личное проставление фамилии/подписи/даты, исключения для помощи избирателю с инвалидностью и правило однократной подписи за одного кандидата или инициативу.",
  quote := "Избиратель, участник референдума ставит в подписном листе свою подпись и дату ее внесения"
}

def article37NormP12 : Norm := {
  kind := .duty,
  who := "Лицо, осуществляющее сбор подписей",
  what := "Требует удостоверить каждый лист подписью сборщика и собственноручно внести его идентификационные сведения.",
  quote := "Каждый подписной лист должен быть заверен подписью лица, осуществлявшего сбор подписей"
}

def article37NormP13 : Norm := {
  kind := .duty,
  who := "Кандидат, уполномоченный представитель избирательного объединения или инициативной группы",
  what := "Устанавливает, кто заверяет подписные листы соответствующего вида; заверитель собственноручно ставит подпись и дату.",
  quote := "Каждый подписной лист с подписями избирателей в поддержку выдвижения списка кандидатов должен быть заверен"
}

def article37NormP15 : Norm := {
  kind := .duty,
  who := "Кандидат, уполномоченный представитель избирательного объединения или инициативной группы",
  what := "После сбора подписей подсчитывает их и составляет протокол об итогах сбора по форме организующей комиссии.",
  quote := "После окончания сбора подписей кандидат, уполномоченные представители избирательного объединения"
}

def article37NormP16 : Norm := {
  kind := .duty,
  who := "Кандидат, избирательное объединение и инициативная группа референдума",
  what := "Представляет в комиссию сброшюрованные и пронумерованные подписные листы (не более 100 листов в папке) и протокол; закон может требовать список сборщиков и нотариальное удостоверение сведений о них.",
  quote := "не более 100 листов в одной папке"
}

def article37NormP16_1 : Norm := {
  kind := .permission,
  who := "Законодатель субъекта Российской Федерации",
  what := "Может разрешить сбор подписей через Единый портал; число таких подписей не может превышать половины числа, необходимого для регистрации.",
  quote := "не может превышать половину количества подписей избирателей"
}

def article37NormP16_2 : Norm := {
  kind := .effect,
  who := "Участники сбора подписей и избирательные комиссии",
  what := "Распространяет общее регулирование сбора подписей на электронный сбор через Единый портал с учётом специальных правил пунктов 16.3–16.9.",
  quote := "применяется в отношении сбора подписей избирателей с использованием федеральной государственной информационной системы"
}

def article37NormP16_3 : Norm := {
  kind := .right,
  who := "Избиратель",
  what := "Может поддержать кандидата или список подписью на бумажном листе либо через Единый портал.",
  quote := "Избиратель может поддержать выдвижение кандидата, списка кандидатов путем проставления подписи"
}

def article37NormP16_4 : Norm := {
  kind := .duty,
  who := "Оператор Единого портала и организующая выборы комиссия",
  what := "Обеспечивает информирование избирателей о кандидатах и списках в объёме сведений, предусмотренных формами подписных листов.",
  quote := "должно быть обеспечено информирование избирателей о кандидатах, списках кандидатов"
}

def article37NormP16_5 : Norm := {
  kind := .duty,
  who := "Оператор Единого портала",
  what := "Обеспечивает предоставление кандидату и избирательному объединению сведений об избирателях, поддержавших выдвижение, в установленном порядке и объёме.",
  quote := "должно быть обеспечено предоставление оператором федеральной государственной информационной системы"
}

def article37NormP16_6 : Norm := {
  kind := .procedure,
  who := "Кандидат, избирательное объединение и избирательная комиссия",
  what := "Электронный сбор подписей может начаться после дня, следующего за представлением кандидатом документов об уведомлении комиссии или заверением списка.",
  quote := "может начинаться после дня, следующего за днем представления кандидатом документов"
}

def article37NormP16_7 : Norm := {
  kind := .permission,
  who := "Кандидат и избирательное объединение",
  what := "Могут исключить электронные подписи избирателей из числа подписей, представляемых для регистрации.",
  quote := "вправе исключить подписи избирателей"
}

def article37NormP16_8 : Norm := {
  kind := .duty,
  who := "Кандидат и уполномоченный представитель избирательного объединения",
  what := "В протоколе об итогах сбора подписей указывает число подписей, собранных через Единый портал и представляемых комиссии.",
  quote := "указывается количество подписей избирателей, собранных кандидатом, избирательным объединением с использованием федеральной государственной информационной системы"
}

def article37NormP16_9 : Norm := {
  kind := .delegation,
  who := "Центральная избирательная комиссия Российской Федерации по согласованию с оператором Единого портала",
  what := "Устанавливает порядок проставления, представления и проверки электронных подписей, а также состав и порядок предоставления сведений о поддержавших кандидатах избирателях.",
  quote := "устанавливаются Центральной избирательной комиссией Российской Федерации по согласованию с оператором"
}

def article37NormP17 : Norm := {
  kind := .procedure,
  who := "Кандидат на должность высшего должностного лица субъекта РФ и муниципальные депутаты/главы",
  what := "Для поддержки кандидата собираются подписи муниципальных депутатов и (или) избранных глав муниципальных образований; количество определяется законом субъекта РФ.",
  quote := "в поддержку выдвижения кандидатов собираются подписи депутатов представительных органов муниципальных образований"
}

def article37NormP18 : Norm := {
  kind := .duty,
  who := "Муниципальные депутаты и избранные главы муниципальных образований",
  what := "Подписывают лист поддержки кандидата; лист содержит данные кандидата и подписанта, сведения о судимости и способе выдвижения, подпись нотариально удостоверяется.",
  quote := "ставят свои подписи на листе поддержки кандидата"
}

def article37NormP19 : Norm := {
  kind := .duty,
  who := "Кандидат на должность высшего должностного лица субъекта РФ и избирательная комиссия субъекта РФ",
  what := "Представляет листы поддержки вместе с регистрационными документами и подписанный список поддержавших лиц; комиссия публикует список в течение трёх дней.",
  quote := "Листы поддержки кандидата представляются кандидатом в избирательную комиссию субъекта Российской Федерации"
}

def article37NormP20 : Norm := {
  kind := .procedure,
  who := "Избирательная комиссия субъекта Российской Федерации и кандидат",
  what := "Ограничивает превышение необходимого числа муниципальных подписей пятью процентами либо двумя подписями при необходимости менее 40; проверка длится не более 10 дней, уведомление кандидату направляется не позднее чем за три дня до заседания о регистрации.",
  quote := "Срок такой проверки устанавливается законом субъекта Российской Федерации, но не может быть более 10 дней"
}

def article37HalfPercentThresholdReached (basisPoints : Nat) : Bool := decide (50 ≤ basisPoints)

def article37TwoPercentCeilingRespected (basisPoints : Nat) : Bool := decide (basisPoints ≤ 200)

def article37FivePercentCeilingRespected (basisPoints : Nat) : Bool := decide (basisPoints ≤ 500)

def article37ThreePercentThresholdReached (basisPoints : Nat) : Bool := decide (300 ≤ basisPoints)

def article37SingleMemberMinimumSignatureCountMet (signatures : Nat) : Bool := decide (10 ≤ signatures)

def article37MultiMemberMinimumSignatureCountMet (signatures : Nat) : Bool := decide (60 ≤ signatures)

def article37LocalReferendumMinimumSignatureCountMet (signatures : Nat) : Bool := decide (25 ≤ signatures)

def article37RegionalReferendumCollectionPeriodLongEnough (days : Nat) : Bool := decide (30 ≤ days)

def article37LocalReferendumCollectionPeriodLongEnough (days : Nat) : Bool := decide (20 ≤ days)

def article37CollectorAgeEligible (age : Nat) : Bool := decide (18 ≤ age)

def article37SignatureSheetsPerFolderAllowed (sheets : Nat) : Bool := decide (sheets ≤ 100)

def article37PortalSignaturesWithinHalfQuota (portalSignatures requiredSignatures : Nat) : Bool := decide (2 * portalSignatures ≤ requiredSignatures)

def article37MunicipalSupportExcessWithinFivePercent (requiredSignatures submittedSignatures : Nat) : Bool := decide (100 * submittedSignatures ≤ 105 * requiredSignatures)

def article37SmallMunicipalSupportExcessWithinTwo (requiredSignatures submittedSignatures : Nat) : Bool := decide (requiredSignatures < 40 ∧ submittedSignatures ≤ requiredSignatures + 2)

def article37SupportSheetVerificationWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)

def article37CandidateNotifiedThreeDaysBefore (daysBeforeRegistrationMeeting : Nat) : Bool := decide (3 ≤ daysBeforeRegistrationMeeting)

theorem article37_half_percent_threshold_is_fifty_basis_points : article37HalfPercentThresholdReached 50 = true ∧ article37HalfPercentThresholdReached 49 = false := by decide

theorem article37_referendum_two_percent_ceiling_is_two_hundred_basis_points : article37TwoPercentCeilingRespected 200 = true ∧ article37TwoPercentCeilingRespected 201 = false := by decide

theorem article37_local_referendum_five_percent_ceiling_is_five_hundred_basis_points : article37FivePercentCeilingRespected 500 = true ∧ article37FivePercentCeilingRespected 501 = false := by decide

theorem article37_three_percent_threshold_is_three_hundred_basis_points : article37ThreePercentThresholdReached 300 = true ∧ article37ThreePercentThresholdReached 299 = false := by decide

theorem article37_single_member_minimum_signature_count_is_ten : article37SingleMemberMinimumSignatureCountMet 10 = true ∧ article37SingleMemberMinimumSignatureCountMet 9 = false := by decide

theorem article37_multi_member_minimum_signature_count_is_sixty : article37MultiMemberMinimumSignatureCountMet 60 = true ∧ article37MultiMemberMinimumSignatureCountMet 59 = false := by decide

theorem article37_local_referendum_minimum_signature_count_is_twenty_five : article37LocalReferendumMinimumSignatureCountMet 25 = true ∧ article37LocalReferendumMinimumSignatureCountMet 24 = false := by decide

theorem article37_regional_referendum_collection_minimum_is_thirty_days : article37RegionalReferendumCollectionPeriodLongEnough 30 = true ∧ article37RegionalReferendumCollectionPeriodLongEnough 29 = false := by decide

theorem article37_local_referendum_collection_minimum_is_twenty_days : article37LocalReferendumCollectionPeriodLongEnough 20 = true ∧ article37LocalReferendumCollectionPeriodLongEnough 19 = false := by decide

theorem article37_signature_collector_minimum_age_is_eighteen : article37CollectorAgeEligible 18 = true ∧ article37CollectorAgeEligible 17 = false := by decide

theorem article37_folder_limit_is_one_hundred_sheets : article37SignatureSheetsPerFolderAllowed 100 = true ∧ article37SignatureSheetsPerFolderAllowed 101 = false := by decide

theorem article37_portal_signature_limit_is_half_the_required_total : article37PortalSignaturesWithinHalfQuota 50 100 = true ∧ article37PortalSignaturesWithinHalfQuota 51 100 = false := by decide

theorem article37_municipal_support_excess_is_at_most_five_percent : article37MunicipalSupportExcessWithinFivePercent 100 105 = true ∧ article37MunicipalSupportExcessWithinFivePercent 100 106 = false := by decide

theorem article37_small_municipal_support_excess_is_at_most_two : article37SmallMunicipalSupportExcessWithinTwo 39 41 = true ∧ article37SmallMunicipalSupportExcessWithinTwo 39 42 = false := by decide

theorem article37_support_sheet_verification_period_is_ten_days : article37SupportSheetVerificationWithinDays 10 = true ∧ article37SupportSheetVerificationWithinDays 11 = false := by decide

theorem article37_candidate_notification_lead_time_is_three_days : article37CandidateNotifiedThreeDaysBefore 3 = true ∧ article37CandidateNotifiedThreeDaysBefore 2 = false := by decide

def article37Coverage : ArticleCoverage := {
  articleNumber := 37,
  expectedProvisionIds := ["article-37/paragraph-1", "article-37/paragraph-1.1", "article-37/paragraph-1.2", "article-37/paragraph-2", "article-37/paragraph-3", "article-37/paragraph-4", "article-37/paragraph-5", "article-37/paragraph-6", "article-37/paragraph-7", "article-37/paragraph-8", "article-37/paragraph-8.1", "article-37/paragraph-9", "article-37/paragraph-10", "article-37/paragraph-11", "article-37/paragraph-12", "article-37/paragraph-13", "article-37/paragraph-14", "article-37/paragraph-15", "article-37/paragraph-16", "article-37/paragraph-16.1", "article-37/paragraph-16.2", "article-37/paragraph-16.3", "article-37/paragraph-16.4", "article-37/paragraph-16.5", "article-37/paragraph-16.6", "article-37/paragraph-16.7", "article-37/paragraph-16.8", "article-37/paragraph-16.9", "article-37/paragraph-17", "article-37/paragraph-18", "article-37/paragraph-19", "article-37/paragraph-20"],
  provisions := [
    { id := "article-37/paragraph-1", status := .active, rules := [article37NormP1] },
    { id := "article-37/paragraph-1.1", status := .active, rules := [article37NormP1_1] },
    { id := "article-37/paragraph-1.2", status := .active, rules := [article37NormP1_2] },
    { id := "article-37/paragraph-2", status := .active, rules := [article37NormP2] },
    { id := "article-37/paragraph-3", status := .active, rules := [article37NormP3] },
    { id := "article-37/paragraph-4", status := .active, rules := [article37NormP4] },
    { id := "article-37/paragraph-5", status := .active, rules := [article37NormP5] },
    { id := "article-37/paragraph-6", status := .active, rules := [article37NormP6] },
    { id := "article-37/paragraph-7", status := .active, rules := [article37NormP7] },
    { id := "article-37/paragraph-8", status := .active, rules := [article37NormP8] },
    { id := "article-37/paragraph-8.1", status := .active, rules := [article37NormP8_1] },
    { id := "article-37/paragraph-9", status := .active, rules := [article37NormP9] },
    { id := "article-37/paragraph-10", status := .active, rules := [article37NormP10] },
    { id := "article-37/paragraph-11", status := .active, rules := [article37NormP11] },
    { id := "article-37/paragraph-12", status := .active, rules := [article37NormP12] },
    { id := "article-37/paragraph-13", status := .active, rules := [article37NormP13] },
    { id := "article-37/paragraph-14", status := .repealed, rules := [] },
    { id := "article-37/paragraph-15", status := .active, rules := [article37NormP15] },
    { id := "article-37/paragraph-16", status := .active, rules := [article37NormP16] },
    { id := "article-37/paragraph-16.1", status := .active, rules := [article37NormP16_1] },
    { id := "article-37/paragraph-16.2", status := .active, rules := [article37NormP16_2] },
    { id := "article-37/paragraph-16.3", status := .active, rules := [article37NormP16_3] },
    { id := "article-37/paragraph-16.4", status := .active, rules := [article37NormP16_4] },
    { id := "article-37/paragraph-16.5", status := .active, rules := [article37NormP16_5] },
    { id := "article-37/paragraph-16.6", status := .active, rules := [article37NormP16_6] },
    { id := "article-37/paragraph-16.7", status := .active, rules := [article37NormP16_7] },
    { id := "article-37/paragraph-16.8", status := .active, rules := [article37NormP16_8] },
    { id := "article-37/paragraph-16.9", status := .active, rules := [article37NormP16_9] },
    { id := "article-37/paragraph-17", status := .active, rules := [article37NormP17] },
    { id := "article-37/paragraph-18", status := .active, rules := [article37NormP18] },
    { id := "article-37/paragraph-19", status := .active, rules := [article37NormP19] },
    { id := "article-37/paragraph-20", status := .active, rules := [article37NormP20] }
  ]
}

theorem article37Coverage_complete : article37Coverage.complete = true := by decide

theorem article37Coverage_valid : article37Coverage.valid = true := by decide

end RFElectionLaw
