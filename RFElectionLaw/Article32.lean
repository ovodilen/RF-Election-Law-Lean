import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 32 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article32NormP1 : Norm := {
  kind := .right,
  who := "Граждане Российской Федерации, кандидаты и инициаторы выдвижения",
  what := "Закрепляет возможность выдвижения гражданина с пассивным избирательным правом непосредственно либо в составе списка кандидатов.",
  quote := "Граждане Российской Федерации, обладающие пассивным избирательным правом, могут быть выдвинуты кандидатами непосредственно"
}

def article32NormP2 : Norm := {
  kind := .permission,
  who := "Граждане Российской Федерации, кандидаты и инициаторы выдвижения; избирательные объединения",
  what := "Определяет допустимые способы непосредственного выдвижения: самовыдвижение и выдвижение избирательным объединением; возможность самовыдвижения на должность высшего должностного лица субъекта зависит от закона субъекта РФ.",
  quote := "Непосредственное выдвижение кандидатов может быть осуществлено путем самовыдвижения, выдвижения избирательным объединением."
}

def article32NormP3 : Norm := {
  kind := .power,
  who := "Политическая партия, её региональное отделение или иное структурное подразделение",
  what := "Наделяет субъектов, имеющих право участвовать в выборах соответствующего уровня, полномочием выдвигать кандидатов в составе списка.",
  quote := "Выдвижение кандидатов в составе списка кандидатов может быть осуществлено политической партией"
}

def article32NormP3_1 : Norm := {
  kind := .duty,
  who := "Законодатель субъекта Российской Федерации",
  what := "При пропорциональном распределении всех депутатских мандатов закон субъекта РФ должен предусматривать гарантии реализации права быть избранными для граждан, не являющихся членами избирательных объединений.",
  quote := "законом субъекта Российской Федерации должны быть предусмотрены гарантии реализации права граждан Российской Федерации, не являющихся членами избирательных объединений"
}

def article32NormP4 : Norm := {
  kind := .prohibition,
  who := "Гражданин Российской Федерации, ранее замещавший должность Президента Российской Федерации",
  what := "Запрещает выдвижение такого гражданина на выборах, назначенных в связи с досрочным прекращением президентских полномочий по указанным основаниям.",
  quote := "не может быть выдвинут кандидатом на выборах, назначенных в связи с указанными обстоятельствами."
}

def article32NormP5_1 : Norm := {
  kind := .prohibition,
  who := "Гражданин РФ, ранее замещавший должность высшего должностного лица субъекта РФ и отрешённый Президентом РФ",
  what := "Устанавливает пятилетний запрет на выдвижение такого лица кандидатом на должность высшего должностного лица любого субъекта РФ; срок должен истечь до назначения выборов.",
  quote := "в течение пяти лет, исчисляемых со дня вступления в силу указа Президента Российской Федерации об отрешении его от должности"
}

def article32NormP5_2 : Norm := {
  kind := .prohibition,
  who := "Гражданин РФ, досрочно прекративший полномочия высшего должностного лица субъекта РФ по собственному желанию или вследствие выражения недоверия",
  what := "Запрещает выдвижение на выборах, назначенных в связи с таким досрочным прекращением полномочий, с оговоркой об исключении по пункту 5.3.",
  quote := "не может быть выдвинут кандидатом на выборах, назначенных в связи с указанными обстоятельствами, за исключением случая, предусмотренного пунктом 5 3 настоящей статьи."
}

def article32NormP5_3 : Norm := {
  kind := .permission,
  who := "Гражданин РФ, наделённый полномочиями высшего должностного лица субъекта РФ",
  what := "Допускает выдвижение с согласия Президента РФ при осуществлении полномочий не менее одного года и при указанном основании назначения выборов.",
  quote := "с согласия Президента Российской Федерации может быть выдвинут кандидатом на выборах высшего должностного лица субъекта Российской Федерации"
}

def article32NormP6 : Norm := {
  kind := .prohibition,
  who := "Гражданин РФ, ранее замещавший должность главы муниципального образования",
  what := "Запрещает выдвижение на выборах, назначенных в связи с добровольной отставкой либо отрешением от должности в предусмотренных законом случаях.",
  quote := "замещавший должность главы муниципального образования и ушедший с указанной должности в отставку"
}

def article32NormP6_1 : Norm := {
  kind := .prohibition,
  who := "Лица, являвшиеся депутатами распущенного представительного органа муниципального образования",
  what := "Запрещает выдвижение на выборах, назначенных вследствие соответствующего роспуска, кроме лиц, в отношении которых суд установил отсутствие вины.",
  quote := "Лица, являвшиеся депутатами представительного органа муниципального образования, распущенного"
}

def article32NormP7 : Norm := {
  kind := .prohibition,
  who := "Действующий депутат (член) соответствующего законодательного или представительного органа",
  what := "Не допускает выдвижение такого лица на повторных и дополнительных выборах для замещения вакантного депутатского мандата в этом органе.",
  quote := "не может быть выдвинуто кандидатом лицо, являющееся депутатом (членом) этого органа."
}

def article32NormP8 : Norm := {
  kind := .prohibition,
  who := "Гражданин РФ, не обладающий пассивным избирательным правом на соответствующих выборах",
  what := "Не допускает выдвижение такого гражданина кандидатом на соответствующих выборах.",
  quote := "Не может быть выдвинут кандидатом гражданин Российской Федерации, не обладающий пассивным избирательным правом на соответствующих выборах."
}

def article32NormP9 : Norm := {
  kind := .prohibition,
  who := "Кандидат и инициатор выдвижения",
  what := "Запрещает выдвижение кандидата в нескольких округах на одних выборах; сохраняет исключение для одновременного выдвижения одним объединением в округе и в списке.",
  quote := "Кандидат не может быть выдвинут на одних и тех же выборах по нескольким избирательным округам."
}

def article32NormP10 : Norm := {
  kind := .prohibition,
  who := "Кандидат",
  what := "Запрещает кандидату давать согласие на выдвижение на одних и тех же выборах более чем одному инициатору выдвижения.",
  quote := "Кандидат не может дать согласие на выдвижение на одних и тех же выборах более чем одному инициатору выдвижения."
}

def article32PriorServicePeriodSatisfied (yearsServed : Nat) : Bool := decide (1 ≤ yearsServed)

theorem article32_prior_service_minimum_is_one_year : article32PriorServicePeriodSatisfied 1 = true ∧ article32PriorServicePeriodSatisfied 0 = false := by decide

def article32Coverage : ArticleCoverage := {
  articleNumber := 32,
  expectedProvisionIds := ["article-32/paragraph-1", "article-32/paragraph-2", "article-32/paragraph-3", "article-32/paragraph-3.1", "article-32/paragraph-4", "article-32/paragraph-5", "article-32/paragraph-5.1", "article-32/paragraph-5.2", "article-32/paragraph-5.3", "article-32/paragraph-6", "article-32/paragraph-6.1", "article-32/paragraph-7", "article-32/paragraph-8", "article-32/paragraph-9", "article-32/paragraph-10"],
  provisions := [
    { id := "article-32/paragraph-1", status := .active, rules := [article32NormP1] },
    { id := "article-32/paragraph-2", status := .active, rules := [article32NormP2] },
    { id := "article-32/paragraph-3", status := .active, rules := [article32NormP3] },
    { id := "article-32/paragraph-3.1", status := .active, rules := [article32NormP3_1] },
    { id := "article-32/paragraph-4", status := .active, rules := [article32NormP4] },
    { id := "article-32/paragraph-5", status := .repealed, rules := [] },
    { id := "article-32/paragraph-5.1", status := .active, rules := [article32NormP5_1] },
    { id := "article-32/paragraph-5.2", status := .active, rules := [article32NormP5_2] },
    { id := "article-32/paragraph-5.3", status := .active, rules := [article32NormP5_3] },
    { id := "article-32/paragraph-6", status := .active, rules := [article32NormP6] },
    { id := "article-32/paragraph-6.1", status := .active, rules := [article32NormP6_1] },
    { id := "article-32/paragraph-7", status := .active, rules := [article32NormP7] },
    { id := "article-32/paragraph-8", status := .active, rules := [article32NormP8] },
    { id := "article-32/paragraph-9", status := .active, rules := [article32NormP9] },
    { id := "article-32/paragraph-10", status := .active, rules := [article32NormP10] }
  ]
}

theorem article32Coverage_complete : article32Coverage.complete = true := by decide

theorem article32Coverage_valid : article32Coverage.valid = true := by decide

end RFElectionLaw
