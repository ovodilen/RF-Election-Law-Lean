import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 31 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
The module records each separately numbered paragraph and nested lettered subparagraph in the supplied edition.
Repealed provisions remain visible as historical coverage entries; they have no active Norm declaration.
-/

def article31NormP1 : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Комиссия может быть расформирована судом по административному иску при предусмотренных законом существенных нарушениях.",
  quote := "Комиссия может быть расформирована судом соответственно подсудности, установленной Кодексом административного судопроизводства Российской Федерации , в случаях:"
}

def article31NormP1_a : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Нарушение комиссией избирательных прав, повлекшее признание недействительными итогов голосования на территории либо результатов выборов или референдума.",
  quote := "нарушения комиссией избирательных прав граждан, права граждан на участие в референдуме"
}

def article31NormP1_b : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Неисполнение комиссией решения суда либо предусмотренных законом решений вышестоящих комиссий.",
  quote := "неисполнения комиссией решения суда или вышестоящей комиссии"
}

def article31NormP1_v : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Невыполнение обязанности назначить выборы, повлекшее назначение выборов временной комиссией.",
  quote := "невыполнения комиссией обязанности по назначению выборов"
}

def article31NormP2 : Norm := {
  kind := .right,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Заявление о расформировании ЦИК вправе подать группа не менее одной трети от общего числа сенаторов РФ или депутатов Государственной Думы.",
  quote := "С заявлением в суд о расформировании Центральной избирательной комиссии Российской Федерации вправе обратиться группа численностью не менее одной трети от общего числа"
}

def article31NormP3 : Norm := {
  kind := .right,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Заявление о расформировании комиссии субъекта вправе подать указанные федеральные группы, группа не менее одной трети депутатов законодательного органа субъекта либо ЦИК.",
  quote := "С заявлением в суд о расформировании избирательной комиссии субъекта Российской Федерации вправе обратиться группа численностью не менее одной трети"
}

def article31NormP4 : Norm := {
  kind := .right,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Устанавливает перечень субъектов, уполномоченных обращаться о расформировании ОИК, ТИК, окружных и участковых комиссий, включая депутатские группы не менее одной трети и вышестоящие комиссии.",
  quote := "С заявлением в суд о расформировании окружной избирательной комиссии по выборам в законодательный"
}

def article31NormP5 : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Определяет сроки подачи заявления: после кампании — не позднее трёх месяцев; для иной комиссии — также не позднее чем за 30 дней до голосования; при повторном голосовании для УИК — не позднее семи дней до него.",
  quote := "Заявление в суд о расформировании комиссии, организующей выборы, референдум, может быть подано в период после окончания избирательной кампании"
}

def article31NormP6 : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Заявление принимается к рассмотрению немедленно; решение выносится в 14-дневный срок, а во время кампании — в течение трёх дней; дело рассматривается коллегиально.",
  quote := "Заявление о расформировании комиссии принимается к рассмотрению немедленно, и решение по нему выносится не позднее чем через 14 дней"
}

def article31NormP7 : Norm := {
  kind := .effect,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "После расформирования ЦИК она формируется в соответствии со статьёй 21 67-ФЗ.",
  quote := "В случае принятия судом решения о расформировании Центральной избирательной комиссии Российской Федерации указанная комиссия формируется"
}

def article31NormP8 : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "При расформировании комиссии субъекта в период кампании ЦИК формирует временную комиссию; после кампании комиссию формируют органы субъекта по правилам статей 22 и 23.",
  quote := "В случае принятия судом решения о расформировании избирательной комиссии субъекта Российской Федерации в период избирательной кампании"
}

def article31NormP10 : Norm := {
  kind := .procedure,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Иные расформированные комиссии формируются заново вышестоящими комиссиями во время кампании или по правилам статей 22, 25, 26 и 27 после её окончания.",
  quote := "В случае принятия судом решения о расформировании иных, кроме указанных в пункте 8 настоящей статьи, комиссий данные комиссии формируются в новом составе"
}

def article31NormP11 : Norm := {
  kind := .duty,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Временная комиссия формируется не позднее трёх дней после вступления решения суда в силу; вне кампании новая комиссия формируется не позднее месяца; полномочия временной комиссии начинаются с первого заседания.",
  quote := "Временная комиссия должна быть сформирована не позднее чем через три дня после вступления в силу решения суда о расформировании комиссии."
}

def article31NormP12 : Norm := {
  kind := .effect,
  who := "Суд, Центральная избирательная комиссия Российской Федерации, комиссии субъектов РФ и субъекты, уполномоченные обращаться в суд",
  what := "Расформирование комиссии не прекращает полномочий членов этой комиссии с совещательным голосом.",
  quote := "Расформирование комиссии не влечет за собой прекращение полномочий членов соответствующей комиссии с правом совещательного голоса."
}

def article31OrdinaryCourtDecisionWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 14)

def article31CampaignCourtDecisionWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)

def article31PostCampaignPetitionWithinMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 3)

def article31OtherCommissionPetitionBeforeVote (daysBeforeVoting : Nat) : Bool := decide (30 ≤ daysBeforeVoting)

def article31RepeatVoteUikPetitionBeforeVote (daysBeforeRepeatVoting : Nat) : Bool := decide (7 ≤ daysBeforeRepeatVoting)

def article31TemporaryCommissionFormationWithinDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)

def article31RegularCommissionFormationWithinMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 1)

theorem article31_ordinary_court_period_is_fourteen_days : article31OrdinaryCourtDecisionWithinDays 14 = true ∧ article31OrdinaryCourtDecisionWithinDays 15 = false := by decide

theorem article31_campaign_court_period_is_three_days : article31CampaignCourtDecisionWithinDays 3 = true ∧ article31CampaignCourtDecisionWithinDays 4 = false := by decide

theorem article31_post_campaign_petition_period_is_three_months : article31PostCampaignPetitionWithinMonths 3 = true ∧ article31PostCampaignPetitionWithinMonths 4 = false := by decide

theorem article31_petition_minimum_lead_time_is_thirty_days : article31OtherCommissionPetitionBeforeVote 30 = true ∧ article31OtherCommissionPetitionBeforeVote 29 = false := by decide

theorem article31_repeat_vote_uik_petition_minimum_lead_time_is_seven_days : article31RepeatVoteUikPetitionBeforeVote 7 = true ∧ article31RepeatVoteUikPetitionBeforeVote 6 = false := by decide

theorem article31_temporary_commission_formation_period_is_three_days : article31TemporaryCommissionFormationWithinDays 3 = true ∧ article31TemporaryCommissionFormationWithinDays 4 = false := by decide

theorem article31_regular_commission_formation_period_is_one_month : article31RegularCommissionFormationWithinMonths 1 = true ∧ article31RegularCommissionFormationWithinMonths 2 = false := by decide

def article31Coverage : ArticleCoverage := {
  articleNumber := 31,
  expectedProvisionIds := ["article-31/paragraph-1", "article-31/paragraph-1.a", "article-31/paragraph-1.b", "article-31/paragraph-1.v", "article-31/paragraph-2", "article-31/paragraph-3", "article-31/paragraph-4", "article-31/paragraph-5", "article-31/paragraph-6", "article-31/paragraph-7", "article-31/paragraph-8", "article-31/paragraph-9", "article-31/paragraph-10", "article-31/paragraph-11", "article-31/paragraph-12"],
  provisions := [
    { id := "article-31/paragraph-1", status := .active, rules := [article31NormP1] },
    { id := "article-31/paragraph-1.a", status := .active, rules := [article31NormP1_a] },
    { id := "article-31/paragraph-1.b", status := .active, rules := [article31NormP1_b] },
    { id := "article-31/paragraph-1.v", status := .active, rules := [article31NormP1_v] },
    { id := "article-31/paragraph-2", status := .active, rules := [article31NormP2] },
    { id := "article-31/paragraph-3", status := .active, rules := [article31NormP3] },
    { id := "article-31/paragraph-4", status := .active, rules := [article31NormP4] },
    { id := "article-31/paragraph-5", status := .active, rules := [article31NormP5] },
    { id := "article-31/paragraph-6", status := .active, rules := [article31NormP6] },
    { id := "article-31/paragraph-7", status := .active, rules := [article31NormP7] },
    { id := "article-31/paragraph-8", status := .active, rules := [article31NormP8] },
    { id := "article-31/paragraph-9", status := .repealed, rules := [] },
    { id := "article-31/paragraph-10", status := .active, rules := [article31NormP10] },
    { id := "article-31/paragraph-11", status := .active, rules := [article31NormP11] },
    { id := "article-31/paragraph-12", status := .active, rules := [article31NormP12] }
  ]
}

theorem article31Coverage_complete : article31Coverage.complete = true := by decide

theorem article31Coverage_valid : article31Coverage.valid = true := by decide

end RFElectionLaw
