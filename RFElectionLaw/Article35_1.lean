import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 35.1 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article35_1NormP1 : Norm := {
  kind := .duty,
  who := "Кандидаты и избирательные объединения на выборах депутатов региональных и муниципальных представительных органов",
  what := "Поддержка выдвижения избирателями является необходимым условием регистрации и устанавливается по результатам выборов либо подтверждается необходимым числом подписей.",
  quote := "Необходимым условием регистрации кандидата, списка кандидатов"
}

def article35_1NormP2 : Norm := {
  kind := .delegation,
  who := "Федеральный законодатель",
  what := "Устанавливает, что условия признания выдвижения поддержанным избирателями на выборах депутатов Государственной Думы определяются федеральным законом.",
  quote := "условия признания выдвижения кандидата, списка кандидатов поддержанным избирателями устанавливаются федеральным законом"
}

def article35_1NormP3 : Norm := {
  kind := .exception,
  who := "Политическая партия и её региональные/структурные подразделения",
  what := "Освобождает от сбора подписей при региональных и муниципальных выборах, если федеральный список партии на последних выборах в Госдуму был допущен к распределению мандатов или получил не менее 3 процентов голосов.",
  quote := "получил не менее 3 процентов голосов избирателей"
}

def article35_1NormP4 : Norm := {
  kind := .exception,
  who := "Политическая партия",
  what := "Освобождает от сбора подписей на региональных и муниципальных выборах, если список партии на последних выборах в региональный законодательный орган был допущен к распределению мандатов или получил не менее 3 процентов голосов.",
  quote := "по результатам последних выборов депутатов законодательного органа данного субъекта Российской Федерации был допущен к распределению депутатских мандатов или получил не менее 3 процентов голосов"
}

def article35_1NormP5 : Norm := {
  kind := .exception,
  who := "Политическая партия на выборах депутатов законодательного органа субъекта Российской Федерации",
  what := "Предусматривает два самостоятельных основания признания выдвижения поддержанным без сбора подписей.",
  quote := "в любом из следующих случаев"
}

def article35_1NormP5_a : Norm := {
  kind := .exception,
  who := "Политическая партия",
  what := "Достаточно, чтобы список партии на последних муниципальных выборах был допущен к распределению мандатов хотя бы в одном муниципальном образовании.",
  quote := "был допущен к распределению депутатских мандатов хотя бы в одном из них"
}

def article35_1NormP5_b : Norm := {
  kind := .exception,
  who := "Политическая партия",
  what := "Достаточно, чтобы на последних муниципальных выборах суммарно за списки партии проголосовало не менее 0,5 процента зарегистрированных избирателей субъекта РФ.",
  quote := "в сумме проголосовало не менее 0,5 процента от числа избирателей"
}

def article35_1NormP6 : Norm := {
  kind := .exception,
  who := "Политическая партия на муниципальных выборах",
  what := "Освобождает от сбора подписей, если на последних выборах в соответствующий муниципальный представительный орган избран хотя бы один депутат от партии.",
  quote := "был избран хотя бы один депутат, выдвинутый данной политической партией"
}

def article35_1NormP7 : Norm := {
  kind := .exception,
  who := "Политическая партия на выборах представительного органа поселения в муниципальном районе",
  what := "Освобождает от сбора подписей при условии, что избранный на последних выборах депутат от партии затем избран депутатом представительного органа муниципального района.",
  quote := "избран из состава данного представительного органа поселения депутатом представительного органа этого муниципального района"
}

def article35_1NormP8 : Norm := {
  kind := .duty,
  who := "Политическая партия и кандидат-самовыдвиженец",
  what := "При отсутствии оснований освобождения от сбора подписей должны представить подписи в количестве, установленном статьёй 37 67-ФЗ.",
  quote := "должны быть собраны подписи избирателей в количестве, установленном статьей 37"
}

def article35_1NormP9 : Norm := {
  kind := .duty,
  who := "Центральная избирательная комиссия Российской Федерации",
  what := "Составляет, публикует и обновляет список политических партий, на которые распространяется основание из пункта 3.",
  quote := "Список политических партий, на которые распространяется действие пункта 3 настоящей статьи, составляется Центральной избирательной комиссией"
}

def article35_1NormP10 : Norm := {
  kind := .duty,
  who := "Избирательная комиссия соответствующего субъекта Российской Федерации",
  what := "Составляет, публикует и обновляет региональные списки партий по результатам соответствующих региональных и муниципальных выборов.",
  quote := "Списки политических партий, на которые распространяется действие пунктов 4 - 7 настоящей статьи, составляются избирательной комиссией соответствующего субъекта Российской Федерации"
}

def article35_1FederalSupportThresholdReached (basisPoints : Nat) : Bool := decide (300 ≤ basisPoints)

def article35_1RegionalSupportThresholdReached (basisPoints : Nat) : Bool := decide (300 ≤ basisPoints)

def article35_1MunicipalSupportThresholdReached (basisPoints : Nat) : Bool := decide (50 ≤ basisPoints)

theorem article35_1FederalAndRegionalSupportThreshold_is_three_percent : article35_1FederalSupportThresholdReached 300 = true ∧ article35_1FederalSupportThresholdReached 299 = false := by decide

theorem article35_1MunicipalHistoryThreshold_is_half_percent : article35_1MunicipalSupportThresholdReached 50 = true ∧ article35_1MunicipalSupportThresholdReached 49 = false := by decide

def article35_1Coverage : ArticleCoverage := {
  articleNumber := 351,
  expectedProvisionIds := ["article-35.1/paragraph-1", "article-35.1/paragraph-2", "article-35.1/paragraph-3", "article-35.1/paragraph-4", "article-35.1/paragraph-5", "article-35.1/paragraph-5.a", "article-35.1/paragraph-5.b", "article-35.1/paragraph-6", "article-35.1/paragraph-7", "article-35.1/paragraph-8", "article-35.1/paragraph-9", "article-35.1/paragraph-10"],
  provisions := [
    { id := "article-35.1/paragraph-1", status := .active, rules := [article35_1NormP1] },
    { id := "article-35.1/paragraph-2", status := .active, rules := [article35_1NormP2] },
    { id := "article-35.1/paragraph-3", status := .active, rules := [article35_1NormP3] },
    { id := "article-35.1/paragraph-4", status := .active, rules := [article35_1NormP4] },
    { id := "article-35.1/paragraph-5", status := .active, rules := [article35_1NormP5] },
    { id := "article-35.1/paragraph-5.a", status := .active, rules := [article35_1NormP5_a] },
    { id := "article-35.1/paragraph-5.b", status := .active, rules := [article35_1NormP5_b] },
    { id := "article-35.1/paragraph-6", status := .active, rules := [article35_1NormP6] },
    { id := "article-35.1/paragraph-7", status := .active, rules := [article35_1NormP7] },
    { id := "article-35.1/paragraph-8", status := .active, rules := [article35_1NormP8] },
    { id := "article-35.1/paragraph-9", status := .active, rules := [article35_1NormP9] },
    { id := "article-35.1/paragraph-10", status := .active, rules := [article35_1NormP10] }
  ]
}

theorem article35_1Coverage_complete : article35_1Coverage.complete = true := by decide

theorem article35_1Coverage_valid : article35_1Coverage.valid = true := by decide

end RFElectionLaw
