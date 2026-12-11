import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 51 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. The official text of the amendments is not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts or legal violations.
-/

def article51NormP1 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Бесплатное эфирное время, а в предусмотренном статьёй 50 случае и платное время, предоставляется соответствующим зарегистрированным кандидатам и объединениям на равных условиях; для референдума право предоставления зависит от участия в установленных законом группах.",
  quote := "Бесплатное эфирное время, а в случае, указанном в пункте 1"
}

def article51NormP2 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Общероссийские, региональные и муниципальные вещатели обязаны предоставлять эфирное время участникам выборов и референдумов соответствующего уровня; время должно приходиться на период наибольшей аудитории.",
  quote := "Общероссийские и региональные государственные организации телерадиовещания обязаны предоставлять"
}

def article51NormP3 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Устанавливает минимальный объём бесплатного эфирного времени: не менее 60 минут в рабочий день для общероссийской организации и не менее 30 минут для региональной/муниципальной, либо четверть времени вещания при эфире менее двух часов; предусматривает специальные пределы и сокращение при избыточной доле.",
  quote := "Общий объем эфирного времени, указанного в пункте 1 настоящей статьи"
}

def article51NormP4 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Не менее половины общего бесплатного времени выделяется для совместных дискуссий, круглых столов и иных совместных агитационных мероприятий; устанавливаются исключения при недостаточности времени и отдельное правило для референдума.",
  quote := "Не менее половины общего объема эфирного времени"
}

def article51NormP4_1 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "В совместных агитационных мероприятиях зарегистрированные кандидаты участвуют только лично, кроме установленных законом случаев; выступление аффилированного кандидата сопровождается сведениями о статусе, а также указанием на объединение, выдвинувшее такого кандидата.",
  quote := "В совместных агитационных мероприятиях могут участвовать зарегистрированные кандидаты"
}

def article51NormP5 : Norm := {
  kind := .effect,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Если объединение, кандидат или инициативная группа не выполняет требование об участии в совместном мероприятии либо отказывается от него, выделенная ему доля эфирного времени распределяется между другими участниками по правилам пункта.",
  quote := "При невыполнении избирательным объединением, зарегистрированным кандидатом"
}

def article51NormP5_1 : Norm := {
  kind := .procedure,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Оставшаяся часть общего объёма бесплатного времени, если она имеется, предоставляется для размещения агитационных материалов участников кампании и референдумных групп.",
  quote := "Оставшаяся часть общего объема эфирного времени"
}

def article51NormP6 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Государственные и муниципальные вещатели обязаны резервировать платное эфирное время на единых условиях; объём резерва не может превышать двойного объёма бесплатного времени, а распределение осуществляется по долям участников.",
  quote := "Государственные и муниципальные организации телерадиовещания обязаны резервировать эфирное время"
}

def article51NormP7 : Norm := {
  kind := .delegation,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Закон может предусмотреть предоставление бесплатного и платного эфирного времени на равных условиях избирательным объединениям, выдвинувшим зарегистрированных кандидатов.",
  quote := "Законом может быть предусмотрено предоставление бесплатного и платного эфирного времени"
}

def article51NormP8 : Norm := {
  kind := .duty,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Негосударственные вещатели, выполнившие требования пункта 6 статьи 50, обязаны предоставлять эфирное время зарегистрированным кандидатам, объединениям и группам референдума на равных условиях.",
  quote := "Негосударственные организации телерадиовещания, выполнившие условия пункта 6 статьи 50"
}

def article51NormP9 : Norm := {
  kind := .prohibition,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Запрещено перекрывать передачу агитационных материалов трансляцией других теле- и радиопрограмм либо иных агитационных материалов.",
  quote := "Запрещается перекрывать передачу агитационных материалов"
}

def article51NormP10 : Norm := {
  kind := .delegation,
  who := "Организации телерадиовещания, зарегистрированные кандидаты, избирательные объединения и группы участников референдума",
  what := "Иные условия и порядок агитации на телевидении и радио регулируются законом.",
  quote := "Иные условия и порядок проведения предвыборной агитации"
}

def article51NationwideMinimumAirtimeMet (minutesPerWeekday : Nat) : Bool := decide (minutesPerWeekday ≥ 60)
def article51RegionalMinimumAirtimeMet (minutesPerWeekday : Nat) : Bool := decide (minutesPerWeekday ≥ 30)
theorem article51_minimum_airtime_thresholds : article51NationwideMinimumAirtimeMet 60 = true ∧ article51NationwideMinimumAirtimeMet 59 = false ∧ article51RegionalMinimumAirtimeMet 30 = true ∧ article51RegionalMinimumAirtimeMet 29 = false := by decide

def article51Coverage : ArticleCoverage := {
  articleNumber := 51,
  expectedProvisionIds := ["article-51/paragraph-1", "article-51/paragraph-2", "article-51/paragraph-3", "article-51/paragraph-4", "article-51/paragraph-4.1", "article-51/paragraph-5", "article-51/paragraph-5.1", "article-51/paragraph-6", "article-51/paragraph-7", "article-51/paragraph-8", "article-51/paragraph-9", "article-51/paragraph-10"],
  provisions := [
    { id := "article-51/paragraph-1", status := .active, rules := [article51NormP1] },
    { id := "article-51/paragraph-2", status := .active, rules := [article51NormP2] },
    { id := "article-51/paragraph-3", status := .active, rules := [article51NormP3] },
    { id := "article-51/paragraph-4", status := .active, rules := [article51NormP4] },
    { id := "article-51/paragraph-4.1", status := .active, rules := [article51NormP4_1] },
    { id := "article-51/paragraph-5", status := .active, rules := [article51NormP5] },
    { id := "article-51/paragraph-5.1", status := .active, rules := [article51NormP5_1] },
    { id := "article-51/paragraph-6", status := .active, rules := [article51NormP6] },
    { id := "article-51/paragraph-7", status := .active, rules := [article51NormP7] },
    { id := "article-51/paragraph-8", status := .active, rules := [article51NormP8] },
    { id := "article-51/paragraph-9", status := .active, rules := [article51NormP9] },
    { id := "article-51/paragraph-10", status := .active, rules := [article51NormP10] }
  ]
}

theorem article51Coverage_complete : article51Coverage.complete = true := by decide

theorem article51Coverage_valid : article51Coverage.valid = true := by decide

end RFElectionLaw
