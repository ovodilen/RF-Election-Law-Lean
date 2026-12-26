import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 22 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
The module records each separately numbered paragraph and nested lettered subparagraph in the supplied edition. Repealed provisions remain visible as historical coverage entries.
-/

def article22NormP1 : Norm := {
  kind := .procedure,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Комиссии субъектов, окружные, территориальные и участковые комиссии формируются на основе предложений представленных в парламентах политических партий, а также иных партий и общественных объединений.",
  quote := "Избирательные комиссии субъектов Российской Федерации, окружные избирательные комиссии, территориальные, участковые комиссии формируются на основе предложений политически"
}

def article22NormP2 : Norm := {
  kind := .procedure,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Муниципальные окружные, территориальные и участковые комиссии дополнительно формируются с учётом предложений объединений, представленных в представительном органе муниципального образования.",
  quote := "Окружные избирательные комиссии по выборам в органы местного самоуправления, территориальные, участковые комиссии формируются на основе предложений, указанных в пункте 1 "
}

def article22NormP3 : Norm := {
  kind := .right,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "При досрочном прекращении полномочий соответствующего представительного органа сохраняется право внесения предложений за партиями, чьи списки были допущены к распределению мандатов в последнем созыве.",
  quote := "В случае досрочного прекращения полномочий Государственной Думы Федерального Собрания Российской Федерации, законодательного органа субъекта Российской Федерации, предста"
}

def article22NormP3_1 : Norm := {
  kind := .procedure,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Вакантное место члена комиссии, назначенного по предложению парламентской партии, замещается по предложению той же партии при своевременном представлении кандидатуры.",
  quote := "В случае досрочного прекращения полномочий члена комиссии, назначенного по представлению политической партии, список кандидатов которой допущен к распределению депутатски"
}

def article22NormP3_3 : Norm := {
  kind := .right,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Партия, по предложению которой назначен член комиссии, вправе просить о досрочном прекращении его полномочий и обязана одновременно предложить замену; действуют установленные временные запреты.",
  quote := "Политическая партия, по предложению которой назначен член комиссии в соответствии с пунктом 7 статьи 23, пунктами 7 и 7 1 статьи 25, пунктом 7 статьи 26, пунктом 5 статьи"
}

def article22NormP4 : Norm := {
  kind := .prohibition,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "От каждой партии или общественного объединения в комиссию может быть назначен не более чем один член; запрещено одновременно предлагать несколько кандидатур, кроме прямо установленного исключения.",
  quote := "В комиссию по предложению каждой политической партии, каждого избирательного объединения, иного общественного объединения может быть назначено не более одного члена комис"
}

def article22NormP5 : Norm := {
  kind := .prohibition,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Государственные и муниципальные служащие не могут составлять более половины членов комиссии, кроме предусмотренных законом специальных участков.",
  quote := "Государственные и муниципальные служащие не могут составлять более одной второй от общего числа членов избирательной комиссии субъекта Российской Федерации, окружной изби"
}

def article22NormP6 : Norm := {
  kind := .duty,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Орган, назначающий члена комиссии, обязан получить его письменное согласие на вхождение в состав комиссии.",
  quote := "Орган, назначающий в состав комиссии гражданина Российской Федерации, выдвинутого в соответствии с требованиями, установленными настоящим Федеральным законом, обязан полу"
}

def article22NormP6_1 : Norm := {
  kind := .procedure,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Федеральный орган в сфере внутренних дел по запросу проводит проверку кандидатов в члены комиссии и сообщает сведения о судимости, уголовном преследовании и установленной административной ответственности.",
  quote := "По представлению комиссии, по запросу органа, назначающего членов комиссии, направляемым до принятия соответствующего решения, федеральный орган исполнительной власти, ос"
}

def article22NormP6_2 : Norm := {
  kind := .procedure,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Федеральный орган в сфере юстиции по запросу проверяет сведения о включении кандидата в реестр лиц, причастных к деятельности экстремистской или террористической организации.",
  quote := "По представлению комиссии, по запросу органа, назначающего членов комиссии, направляемым до принятия соответствующего решения, федеральный орган исполнительной власти, ос"
}

def article22NormP7 : Norm := {
  kind := .power,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "При неназначении состава комиссии в установленный срок полномочие по назначению переходит к ЦИК для комиссии субъекта или к вышестоящей комиссии для иной комиссии.",
  quote := "Если уполномоченные на то настоящим Федеральным законом органы государственной власти, комиссии не назначат состав или часть состава комиссии в срок, установленный законо"
}

def article22NormP8 : Norm := {
  kind := .duty,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Закон устанавливает сроки формирования и приёма предложений: не менее 10 дней для окружных комиссий и не менее 30 дней для иных комиссий.",
  quote := "Законом должны быть установлены сроки формирования комиссий и сроки приема предложений по их составу. При этом для окружных избирательных комиссий период, в который орган"
}

def article22NormP9 : Norm := {
  kind := .duty,
  who := "Органы, партии и объединения, участвующие в формировании избирательных комиссий",
  what := "Если полномочия региональной, территориальной или участковой комиссии истекают во время кампании, новый состав формируется после опубликования результатов; окно предложений составляет 30 дней и заканчивается не позднее 60 дней после публикации, первое заседание — в десятидневный срок после кампании.",
  quote := "Если срок полномочий избирательной комиссии субъекта Российской Федерации, территориальной, участковой комиссии истекает в период избирательной кампании, кампании референ"
}

def article22PublicServantShareAllowed
    (publicServants totalMembers : Nat)
    (precinctCommission specialException : Bool) : Bool :=
  (precinctCommission && specialException) ||
    decide (2 * publicServants ≤ totalMembers)

def article22NominationWindowAllowed (districtCommission : Bool) (days : Nat) : Bool :=
  if districtCommission then decide (10 ≤ days) else decide (30 ≤ days)

def article22PartyReplacementProposalTimely (daysBeforeVacancyDeadline : Nat) : Bool :=
  decide (3 ≤ daysBeforeVacancyDeadline)

theorem article22_public_servants_cannot_exceed_half_without_exception :
    article22PublicServantShareAllowed 6 10 false false = false ∧
    article22PublicServantShareAllowed 5 10 false true = true ∧
    article22PublicServantShareAllowed 5 10 true true = true := by decide

theorem article22_district_commission_proposal_window_is_at_least_ten_days :
    article22NominationWindowAllowed true 9 = false := by decide

theorem article22_other_commission_proposal_window_is_at_least_thirty_days :
    article22NominationWindowAllowed false 29 = false := by decide

def article22Coverage : ArticleCoverage := {
  articleNumber := 22,
  expectedProvisionIds := ["article-22/paragraph-1", "article-22/paragraph-2", "article-22/paragraph-3", "article-22/paragraph-3.1", "article-22/paragraph-3.2", "article-22/paragraph-3.3", "article-22/paragraph-4", "article-22/paragraph-5", "article-22/paragraph-6", "article-22/paragraph-6.1", "article-22/paragraph-6.2", "article-22/paragraph-7", "article-22/paragraph-8", "article-22/paragraph-9"],
  provisions := [
    { id := "article-22/paragraph-1", status := .active, rules := [article22NormP1] },
    { id := "article-22/paragraph-2", status := .active, rules := [article22NormP2] },
    { id := "article-22/paragraph-3", status := .active, rules := [article22NormP3] },
    { id := "article-22/paragraph-3.1", status := .active, rules := [article22NormP3_1] },
    { id := "article-22/paragraph-3.2", status := .repealed, rules := [] },
    { id := "article-22/paragraph-3.3", status := .active, rules := [article22NormP3_3] },
    { id := "article-22/paragraph-4", status := .active, rules := [article22NormP4] },
    { id := "article-22/paragraph-5", status := .active, rules := [article22NormP5] },
    { id := "article-22/paragraph-6", status := .active, rules := [article22NormP6] },
    { id := "article-22/paragraph-6.1", status := .active, rules := [article22NormP6_1] },
    { id := "article-22/paragraph-6.2", status := .active, rules := [article22NormP6_2] },
    { id := "article-22/paragraph-7", status := .active, rules := [article22NormP7] },
    { id := "article-22/paragraph-8", status := .active, rules := [article22NormP8] },
    { id := "article-22/paragraph-9", status := .active, rules := [article22NormP9] }
  ]
}

theorem article22Coverage_complete : article22Coverage.complete = true := by decide

theorem article22Coverage_valid : article22Coverage.valid = true := by decide

end RFElectionLaw
