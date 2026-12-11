import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 27 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
The module records each separately numbered paragraph and nested lettered subparagraph in the supplied edition.
Repealed provisions remain visible as historical coverage entries; they have no active Norm declaration.
-/

def article27NormP1 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "УИК формируются для голосования и подсчёта голосов, совмещают полномочия по выборам разных уровней; полномочия муниципальной организующей комиссии могут быть возложены на УИК по решению комиссии субъекта.",
  quote := "Для обеспечения процесса голосования избирателей, участников референдума и подсчета голосов избирателей, участников референдума на избирательных"
}

def article27NormP1_1 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Регулирует формирование УИК на удалённых, труднодоступных и специальных участках из резерва, а также специальные способы формирования для воинских частей, судов, полярных станций и вахтовых поселков.",
  quote := "На избирательном участке, участке референдума, образованном на территории воинской части, расположенной в обособленной, удаленной от населенных"
}

def article27NormP1_2 : Norm := {
  kind := .delegation,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Порядок и сроки формирования УИК на участках за пределами РФ устанавливаются федеральным законом.",
  quote := "На избирательных участках, участках референдума, образованных за пределами территории Российской Федерации в соответствии с пунктом 3 статьи 19"
}

def article27NormP1_2_1 : Norm := {
  kind := .permission,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Комиссия субъекта может сформировать специальные УИК для предусмотренных законом форм голосования и досрочного голосования, в том числе в местах содержания под стражей.",
  quote := "Для обеспечения голосования, предусмотренного пунктом 17 статьи 64 и (или) пунктом 19 статьи 66 настоящего Федерального закона, и (или) досрочного"
}

def article27NormP1_3 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Регулирует сроки формирования УИК после уточнения перечня участков: 60 дней вне кампании, не позднее чем за 35 дней до голосования в кампанию, приём предложений — 30 дней.",
  quote := "На избирательных участках, участках референдума, образованных в результате уточнения перечня избирательных участков, участков референдума в случаях,"
}

def article27NormP2 : Norm := {
  kind := .effect,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Срок полномочий УИК обычно составляет пять лет; региональный закон может установить срок от одного до пяти лет, а для специальных комиссий действуют отдельные правила завершения полномочий и досрочного прекращения.",
  quote := "Срок полномочий участковой комиссии, сформированной в соответствии с пунктом 1 настоящей статьи, составляет пять лет. Законом субъекта Российской"
}

def article27NormP3 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Число членов УИК с правом решающего голоса определяется числом зарегистрированных избирателей по трём пороговым категориям.",
  quote := "Число членов участковой комиссии с правом решающего голоса определяется формирующими ее территориальной комиссией либо должностным лицом в"
}

def article27NormP3_a : Norm := {
  kind := .other,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Для участка с числом избирателей до 1001 установлен состав УИК от 3 до 9 членов.",
  quote := "до 1001 избирателя - 3 - 9 членов участковой комиссии;"
}

def article27NormP3_b : Norm := {
  kind := .other,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Для участка с числом избирателей от 1001 до 2001 установлен состав УИК от 7 до 12 членов.",
  quote := "от 1001 до 2001 избирателя - 7 - 12 членов участковой комиссии;"
}

def article27NormP3_v : Norm := {
  kind := .other,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Для участка с числом избирателей более 2000 установлен состав УИК от 7 до 16 членов.",
  quote := "более 2000 избирателей - 7 - 16 членов участковой комиссии. (Пункт в редакции Федерального закона от 02.10.2012 № 157-ФЗ)"
}

def article27NormP3_1 : Norm := {
  kind := .permission,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "При совмещении дней голосования максимальный состав УИК может быть увеличен не более чем на четыре человека из резерва; определены срок полномочий и компенсационные выплаты.",
  quote := "В случае совмещения дней голосования на выборах и (или) референдумах разных уровней максимальное число членов участковой комиссии с правом решающего"
}

def article27NormP3_2 : Norm := {
  kind := .exception,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Для зарубежного участка при регистрации более 3000 избирателей не применяется максимальный предел состава из подпункта «в» пункта 3.",
  quote := "При формировании участковой комиссии на избирательном участке, участке референдума, образованном за пределами территории Российской Федерации,"
}

def article27NormP4 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "УИК формируется на основе предусмотренных законом предложений; количество вносимых предложений не ограничивается.",
  quote := "Формирование участковой комиссии осуществляется на основе предложений, указанных в пункте 2 статьи 22 настоящего Федерального закона, а также"
}

def article27NormP5 : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "ТИК обязана назначить не менее половины членов УИК на основе предложений партий и избирательных объединений, отвечающих установленным критериям.",
  quote := "Территориальная комиссия обязана назначить не менее одной второй от общего числа членов участковой комиссии на основе поступивших предложений: (В"
}

def article27NormP5_a : Norm := {
  kind := .right,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Учитываются партии, чьи федеральные списки допущены к распределению мандатов в Государственной Думе.",
  quote := "политических партий, выдвинувших федеральные списки кандидатов, допущенные к распределению депутатских мандатов в Государственной Думе Федерального"
}

def article27NormP5_b : Norm := {
  kind := .right,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Учитываются партии, чьи списки допущены к распределению мандатов в законодательном органе субъекта РФ.",
  quote := "политических партий, выдвинувших списки кандидатов, допущенные к распределению депутатских мандатов в законодательном органе субъекта Российской"
}

def article27NormP5_v : Norm := {
  kind := .right,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Учитываются избирательные объединения, чьи списки допущены к распределению мандатов в представительном органе муниципального образования.",
  quote := "избирательных объединений, выдвинувших списки кандидатов, допущенные к распределению депутатских мандатов в представительном органе муниципального"
}

def article27NormP5_1 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Неназначенные кандидаты, предложенные для состава УИК, зачисляются в резерв составов участковых комиссий.",
  quote := "Кандидатуры, предложенные в состав участковой комиссии в соответствии с пунктом 4 настоящей статьи, но не назначенные членами комиссии, зачисляются в"
}

def article27NormP5_2 : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "ТИК выдаёт членам УИК с правом решающего голоса удостоверения установленной ЦИК формы.",
  quote := "Членам участковой комиссии с правом решающего голоса территориальная комиссия выдает удостоверения, форма которых устанавливается Центральной"
}

def article27NormP6 : Norm := {
  kind := .procedure,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Вводит перечень полномочий УИК, раскрытый подпунктами «а»–«н», с сохранением отменённых подпунктов в историческом покрытии.",
  quote := "Участковая комиссия:"
}

def article27NormP6_a : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Информирует население об адресе, телефоне, времени работы комиссии и месте и времени голосования.",
  quote := "информирует население об адресе и о номере телефона участковой комиссии, времени ее работы, а также о дне, времени и месте голосования;"
}

def article27NormP6_b : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Уточняет список избирателей, знакомит с ним избирателей и рассматривает заявления об ошибках и неточностях.",
  quote := "уточняет список избирателей, участников референдума, производит ознакомление избирателей, участников референдума с данным списком, рассматривает"
}

def article27NormP6_v : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Обеспечивает подготовку помещения для голосования, ящиков и иного оборудования.",
  quote := "обеспечивает подготовку помещений для голосования, ящиков для голосования и другого оборудования;"
}

def article27NormP6_g : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Информирует избирателей о зарегистрированных кандидатах и объединениях, а участников референдума — о вопросах референдума.",
  quote := "обеспечивает информирование избирателей о зарегистрированных кандидатах, об избирательных объединениях, зарегистрировавших списки кандидатов,"
}

def article27NormP6_d : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Контролирует соблюдение порядка предвыборной агитации и агитации по вопросам референдума на участке.",
  quote := "контролирует соблюдение на территории избирательного участка, участка референдума порядка проведения предвыборной агитации, агитации по вопросам"
}

def article27NormP6_zh : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Организует голосование в день голосования и досрочное голосование на участке.",
  quote := "организует на избирательном участке, участке референдума голосование в день голосования, а также досрочное голосование;"
}

def article27NormP6_z : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Проводит подсчёт голосов, устанавливает итоги, составляет протокол и передаёт его в ТИК.",
  quote := "проводит подсчет голосов, устанавливает итоги голосования на избирательном участке, участке референдума, составляет протокол об итогах голосования и"
}

def article27NormP6_i : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Объявляет итоги голосования и выдаёт заверенные копии протокола лицам, наблюдавшим за голосованием.",
  quote := "объявляет итоги голосования на избирательном участке, участке референдума и выдает заверенные копии протокола об итогах голосования лицам,"
}

def article27NormP6_k : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Рассматривает в пределах полномочий жалобы на нарушения законодательства и принимает мотивированные решения.",
  quote := "рассматривает в пределах своих полномочий жалобы (заявления) на нарушение настоящего Федерального закона, иных законов и принимает по указанным"
}

def article27NormP6_m : Norm := {
  kind := .duty,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Обеспечивает хранение и передачу вышестоящим комиссиям документов о подготовке и проведении выборов и референдумов.",
  quote := "обеспечивает хранение и передачу в вышестоящие комиссии документов, связанных с подготовкой и проведением выборов, референдума;"
}

def article27NormP6_n : Norm := {
  kind := .delegation,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "Осуществляет иные полномочия, предусмотренные законом.",
  quote := "осуществляет иные полномочия в соответствии с законом."
}

def article27NormP7 : Norm := {
  kind := .delegation,
  who := "Участковая комиссия, территориальная комиссия и назначающие её органы",
  what := "При исполнении функций комиссии, организующей муниципальные выборы и местный референдум, УИК осуществляет полномочия ТИК по статье 26(9.1).",
  quote := "В случае исполнения полномочий комиссии, организующей подготовку и проведение выборов в органы местного самоуправления, местного референдума,"
}

def article27UikCompositionA (voters members : Nat) : Bool :=
  decide (voters ≤ 1001) && decide (3 ≤ members) && decide (members ≤ 9)

def article27UikCompositionB (voters members : Nat) : Bool :=
  decide (1001 ≤ voters) && decide (voters ≤ 2001) && decide (7 ≤ members) && decide (members ≤ 12)

def article27UikCompositionC (voters members : Nat) : Bool :=
  decide (2000 < voters) && decide (7 ≤ members) && decide (members ≤ 16)

def article27AdditionalMembersAllowed (additional : Nat) : Bool := decide (additional ≤ 4)

def article27TermYearsAllowed (years : Nat) : Bool :=
  decide (1 ≤ years) && decide (years ≤ 5)

theorem article27_first_composition_range : article27UikCompositionA 1000 3 = true := by decide

theorem article27_second_composition_range : article27UikCompositionB 1500 7 = true := by decide

theorem article27_third_composition_range : article27UikCompositionC 2001 16 = true := by decide

theorem article27_at_most_four_additional_members : article27AdditionalMembersAllowed 4 = true := by decide

theorem article27_overlap_at_1001_is_preserved_in_source_wording :
    article27UikCompositionA 1001 7 = true ∧ article27UikCompositionB 1001 7 = true := by decide

theorem article27_overlap_at_2001_is_preserved_in_source_wording :
    article27UikCompositionB 2001 7 = true ∧ article27UikCompositionC 2001 7 = true := by decide

def article27Coverage : ArticleCoverage := {
  articleNumber := 27,
  expectedProvisionIds := ["article-27/paragraph-1", "article-27/paragraph-1.1", "article-27/paragraph-1.2", "article-27/paragraph-1.2-1", "article-27/paragraph-1.3", "article-27/paragraph-2", "article-27/paragraph-3", "article-27/paragraph-3.a", "article-27/paragraph-3.b", "article-27/paragraph-3.v", "article-27/paragraph-3.1", "article-27/paragraph-3.2", "article-27/paragraph-4", "article-27/paragraph-5", "article-27/paragraph-5.a", "article-27/paragraph-5.b", "article-27/paragraph-5.v", "article-27/paragraph-5.1", "article-27/paragraph-5.2", "article-27/paragraph-6", "article-27/paragraph-6.a", "article-27/paragraph-6.b", "article-27/paragraph-6.v", "article-27/paragraph-6.g", "article-27/paragraph-6.d", "article-27/paragraph-6.e", "article-27/paragraph-6.zh", "article-27/paragraph-6.z", "article-27/paragraph-6.i", "article-27/paragraph-6.k", "article-27/paragraph-6.l", "article-27/paragraph-6.m", "article-27/paragraph-6.n", "article-27/paragraph-7"],
  provisions := [
    { id := "article-27/paragraph-1", status := .active, rules := [article27NormP1] },
    { id := "article-27/paragraph-1.1", status := .active, rules := [article27NormP1_1] },
    { id := "article-27/paragraph-1.2", status := .active, rules := [article27NormP1_2] },
    { id := "article-27/paragraph-1.2-1", status := .active, rules := [article27NormP1_2_1] },
    { id := "article-27/paragraph-1.3", status := .active, rules := [article27NormP1_3] },
    { id := "article-27/paragraph-2", status := .active, rules := [article27NormP2] },
    { id := "article-27/paragraph-3", status := .active, rules := [article27NormP3] },
    { id := "article-27/paragraph-3.a", status := .active, rules := [article27NormP3_a] },
    { id := "article-27/paragraph-3.b", status := .active, rules := [article27NormP3_b] },
    { id := "article-27/paragraph-3.v", status := .active, rules := [article27NormP3_v] },
    { id := "article-27/paragraph-3.1", status := .active, rules := [article27NormP3_1] },
    { id := "article-27/paragraph-3.2", status := .active, rules := [article27NormP3_2] },
    { id := "article-27/paragraph-4", status := .active, rules := [article27NormP4] },
    { id := "article-27/paragraph-5", status := .active, rules := [article27NormP5] },
    { id := "article-27/paragraph-5.a", status := .active, rules := [article27NormP5_a] },
    { id := "article-27/paragraph-5.b", status := .active, rules := [article27NormP5_b] },
    { id := "article-27/paragraph-5.v", status := .active, rules := [article27NormP5_v] },
    { id := "article-27/paragraph-5.1", status := .active, rules := [article27NormP5_1] },
    { id := "article-27/paragraph-5.2", status := .active, rules := [article27NormP5_2] },
    { id := "article-27/paragraph-6", status := .active, rules := [article27NormP6] },
    { id := "article-27/paragraph-6.a", status := .active, rules := [article27NormP6_a] },
    { id := "article-27/paragraph-6.b", status := .active, rules := [article27NormP6_b] },
    { id := "article-27/paragraph-6.v", status := .active, rules := [article27NormP6_v] },
    { id := "article-27/paragraph-6.g", status := .active, rules := [article27NormP6_g] },
    { id := "article-27/paragraph-6.d", status := .active, rules := [article27NormP6_d] },
    { id := "article-27/paragraph-6.e", status := .repealed, rules := [] },
    { id := "article-27/paragraph-6.zh", status := .active, rules := [article27NormP6_zh] },
    { id := "article-27/paragraph-6.z", status := .active, rules := [article27NormP6_z] },
    { id := "article-27/paragraph-6.i", status := .active, rules := [article27NormP6_i] },
    { id := "article-27/paragraph-6.k", status := .active, rules := [article27NormP6_k] },
    { id := "article-27/paragraph-6.l", status := .repealed, rules := [] },
    { id := "article-27/paragraph-6.m", status := .active, rules := [article27NormP6_m] },
    { id := "article-27/paragraph-6.n", status := .active, rules := [article27NormP6_n] },
    { id := "article-27/paragraph-7", status := .active, rules := [article27NormP7] }
  ]
}

theorem article27Coverage_complete : article27Coverage.complete = true := by decide

theorem article27Coverage_valid : article27Coverage.valid = true := by decide

end RFElectionLaw
