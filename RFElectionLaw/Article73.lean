import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional text-based formalization of Article 73 of Federal Law No. 67-FZ.
Title: Юридическая сила решения, принятого на референдуме.
Source SHA-256: 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is a secondary cross-check only; official amendment locators and binary archive status are recorded separately.
Technical IDs for unnumbered grounds/list items are repository identifiers, not statutory numbering.
Norm declarations retain the full extracted text of each structural unit; classification and actor hints are provisional.
The module does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article73NormP1 : Norm := {
  kind := .effect,
  who := "Органы и участники соответствующего референдума",
  what := "Решение, принятое на референдуме, является обязательным и не нуждается в дополнительном утверждении.",
  quote := "Решение, принятое на референдуме, является обязательным и не нуждается в дополнительном утверждении."
}

def article73NormP2 : Norm := {
  kind := .effect,
  who := "Органы и участники соответствующего референдума",
  what := "Решение, принятое на референдуме Российской Федерации, действует на всей территории Российской Федерации.",
  quote := "Решение, принятое на референдуме Российской Федерации, действует на всей территории Российской Федерации."
}

def article73NormP3 : Norm := {
  kind := .effect,
  who := "Органы и участники соответствующего референдума",
  what := "Решение, принятое на референдуме субъекта Российской Федерации, действует на территории данного субъекта Российской Федерации.",
  quote := "Решение, принятое на референдуме субъекта Российской Федерации, действует на территории данного субъекта Российской Федерации."
}

def article73NormP4 : Norm := {
  kind := .effect,
  who := "Органы и участники соответствующего референдума",
  what := "Решение, принятое на местном референдуме, действует на территории соответствующего муниципального образования.",
  quote := "Решение, принятое на местном референдуме, действует на территории соответствующего муниципального образования."
}

def article73NormP5 : Norm := {
  kind := .duty,
  who := "Суды соответствующего уровня; Органы и участники соответствующего референдума",
  what := "Решение, принятое на референдуме субъекта Российской Федерации, местном референдуме, подлежит регистрации соответственно в органе государственной власти субъекта Российской Федерации, органе местного самоуправления в порядке, установленном для регистрации нормативных правовых актов соответствующего уровня.",
  quote := "Решение, принятое на референдуме субъекта Российской Федерации, местном референдуме, подлежит регистрации соответственно в органе государств"
}

def article73NormP6 : Norm := {
  kind := .power,
  who := "Суды соответствующего уровня; Органы и участники соответствующего референдума",
  what := "Решение, принятое на референдуме субъекта Российской Федерации, местном референдуме, может быть отменено или изменено путем принятия иного решения соответственно на референдуме субъекта Российской Федерации, местном референдуме, но не ранее чем через два года после его принятия либо признано недействительным (недействующим) в судебном порядке. В случае принятия на референдуме субъекта Российской Федерации, местном референдуме нормативного правового акта он может быть изменен в порядке, установленном указанным нормативным правовым актом. Если данный порядок не установлен, изменения могут быть также внесены в порядке, предусмотренном для внесения изменений в соответствующий нормативный акт, но не ранее чем через пять лет со дня принятия соответствующего решения на референдуме.",
  quote := "Решение, принятое на референдуме субъекта Российской Федерации, местном референдуме, может быть отменено или изменено путем принятия иного р"
}

def article73NormP7 : Norm := {
  kind := .power,
  who := "Суды соответствующего уровня; Органы и участники соответствующего референдума",
  what := "Отмена судом решения, принятого на референдуме субъекта Российской Федерации, местном референдуме, может быть произведена по следующим основаниям:",
  quote := "Отмена судом решения, принятого на референдуме субъекта Российской Федерации, местном референдуме, может быть произведена по следующим основ"
}

def article73NormP7_ground_1 : Norm := {
  kind := .procedure,
  who := "Органы и участники соответствующего референдума",
  what := "нарушение установленного настоящим Федеральным законом, законом субъекта Российской Федерации, уставом муниципального образования порядка проведения референдума субъекта Российской Федерации, местного референдума, повлекшее невозможность выявить действительную волю участников референдума;",
  quote := "нарушение установленного настоящим Федеральным законом, законом субъекта Российской Федерации, уставом муниципального образования порядка пр"
}

def article73NormP7_ground_2 : Norm := {
  kind := .procedure,
  who := "Органы и участники соответствующего референдума",
  what := "несоответствие закона субъекта Российской Федерации, на основании которого проводился референдум субъекта Российской Федерации, Конституции Российской Федерации, федеральному закону, действовавшим на момент проведения данного референдума, несоответствие закона субъекта Российской Федерации, устава муниципального образования, на основании которых проводился местный референдум, Конституции Российской Федерации, федеральному закону, закону субъекта Российской Федерации, действовавшим на момент проведения данного референдума, повлекшие невозможность выявить действительную волю участников референдума;",
  quote := "несоответствие закона субъекта Российской Федерации, на основании которого проводился референдум субъекта Российской Федерации, Конституции "
}

def article73NormP7_ground_3 : Norm := {
  kind := .procedure,
  who := "Органы и участники соответствующего референдума",
  what := "несоответствие решения, принятого на референдуме субъекта Российской Федерации, местном референдуме, Конституции Российской Федерации, федеральному закону, а на местном референдуме также закону субъекта Российской Федерации.",
  quote := "несоответствие решения, принятого на референдуме субъекта Российской Федерации, местном референдуме, Конституции Российской Федерации, федер"
}

def article73NormP8 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии соответствующего уровня; Органы и участники соответствующего референдума",
  what := "Если результаты референдума признаны недействительными, комиссия, организующая голосование на референдуме, назначает повторное голосование.",
  quote := "Если результаты референдума признаны недействительными, комиссия, организующая голосование на референдуме, назначает повторное голосование."
}

def article73NormP9 : Norm := {
  kind := .duty,
  who := "Суды соответствующего уровня; Органы государственной власти и местного самоуправления; Органы и участники соответствующего референдума",
  what := "Если для реализации решения, принятого на референдуме, дополнительно требуется издание закона, иного нормативного правового акта, федеральный орган государственной власти, орган государственной власти субъекта Российской Федерации, орган местного самоуправления или должностное лицо местного самоуправления, в чью компетенцию входит данный вопрос, обязаны в течение 15 дней со дня вступления в силу решения, принятого на референдуме, определить срок подготовки и (или) принятия данного закона, нормативного правового акта. Указанный срок не может превышать три месяца. (В редакции Федерального закона от 21.07.2005 № 93-ФЗ)",
  quote := "Если для реализации решения, принятого на референдуме, дополнительно требуется издание закона, иного нормативного правового акта, федеральны"
}

def article73NormP10 : Norm := {
  kind := .procedure,
  who := "Органы и участники соответствующего референдума",
  what := "Если после проведения референдума субъекта Российской Федерации по вопросу, находящемуся в совместном ведении Российской Федерации и субъекта Российской Федерации, вступил в силу федеральный закон по данному вопросу, решение, принятое на референдуме и не соответствующее этому федеральному закону, не применяется.",
  quote := "Если после проведения референдума субъекта Российской Федерации по вопросу, находящемуся в совместном ведении Российской Федерации и субъект"
}

def article73ReferendumDecisionChangeNotEarlierThanTwoYears (yearsElapsed : Nat) : Bool := decide (yearsElapsed ≥ 2)
def article73NormativeActChangeNotEarlierThanFiveYears (yearsElapsed : Nat) : Bool := decide (yearsElapsed ≥ 5)
def article73ImplementationDeadlineSetWithinFifteenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 15)
def article73ImplementationActDeadlineWithinThreeMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 3)
theorem article73_decision_change_wait_is_two_years : article73ReferendumDecisionChangeNotEarlierThanTwoYears 2 = true ∧ article73ReferendumDecisionChangeNotEarlierThanTwoYears 1 = false := by decide
theorem article73_normative_act_change_wait_is_five_years : article73NormativeActChangeNotEarlierThanFiveYears 5 = true ∧ article73NormativeActChangeNotEarlierThanFiveYears 4 = false := by decide
theorem article73_implementation_schedule_must_be_set_within_fifteen_days : article73ImplementationDeadlineSetWithinFifteenDays 15 = true ∧ article73ImplementationDeadlineSetWithinFifteenDays 16 = false := by decide
theorem article73_implementing_act_deadline_is_at_most_three_months : article73ImplementationActDeadlineWithinThreeMonths 3 = true ∧ article73ImplementationActDeadlineWithinThreeMonths 4 = false := by decide

def article73Coverage : ArticleCoverage := {
  articleNumber := 73,
  expectedProvisionIds := ["article-73/paragraph-1", "article-73/paragraph-2", "article-73/paragraph-3", "article-73/paragraph-4", "article-73/paragraph-5", "article-73/paragraph-6", "article-73/paragraph-7", "article-73/paragraph-7.ground-1", "article-73/paragraph-7.ground-2", "article-73/paragraph-7.ground-3", "article-73/paragraph-8", "article-73/paragraph-9", "article-73/paragraph-10"],
  provisions := [
    { id := "article-73/paragraph-1", status := .active, rules := [article73NormP1] },
    { id := "article-73/paragraph-2", status := .active, rules := [article73NormP2] },
    { id := "article-73/paragraph-3", status := .active, rules := [article73NormP3] },
    { id := "article-73/paragraph-4", status := .active, rules := [article73NormP4] },
    { id := "article-73/paragraph-5", status := .active, rules := [article73NormP5] },
    { id := "article-73/paragraph-6", status := .active, rules := [article73NormP6] },
    { id := "article-73/paragraph-7", status := .active, rules := [article73NormP7] },
    { id := "article-73/paragraph-7.ground-1", status := .active, rules := [article73NormP7_ground_1] },
    { id := "article-73/paragraph-7.ground-2", status := .active, rules := [article73NormP7_ground_2] },
    { id := "article-73/paragraph-7.ground-3", status := .active, rules := [article73NormP7_ground_3] },
    { id := "article-73/paragraph-8", status := .active, rules := [article73NormP8] },
    { id := "article-73/paragraph-9", status := .active, rules := [article73NormP9] },
    { id := "article-73/paragraph-10", status := .active, rules := [article73NormP10] }
  ]
}

theorem article73Coverage_complete : article73Coverage.complete = true := by decide

theorem article73Coverage_valid : article73Coverage.valid = true := by decide

end RFElectionLaw
