import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 60 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article60NormP1 : Norm := {
  kind := .other,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Контрольно-ревизионные службы создаются для контроля целевого расходования бюджетных средств, источников поступления и расходования фондов, проверки финансовых отчётов и достоверности имущественных сведений кандидатов.",
  quote := "Для осуществления контроля за целевым расходованием денежных средств"
}

def article60NormP2 : Norm := {
  kind := .duty,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Контрольно-ревизионные службы создаются при ЦИК России и комиссиях субъектов РФ; при выборах депутатов Государственной Думы — также при окружных комиссиях, при выборах органов публичной власти федеральной территории — при комиссии, организующей эти выборы, и в иных случаях, предусмотренных законом. По запросу комиссии органы и учреждения обязаны не позднее одного месяца со дня официального опубликования решения о назначении выборов или референдума откомандировать специалистов на срок, установленный комиссией, но не более шести месяцев.",
  quote := "Контрольно-ревизионные службы создаются при Центральной избирательной комиссии"
}

def article60NormP3 : Norm := {
  kind := .effect,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "На период работы в службе специалисты освобождаются от основной работы с сохранением должности и выплат; им может выплачиваться вознаграждение из средств кампании по правилам соответствующей комиссии.",
  quote := "На период работы в контрольно-ревизионных службах специалисты"
}

def article60NormP4 : Norm := {
  kind := .delegation,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Положение о контрольно-ревизионной службе утверждается соответствующей комиссией, которая обеспечивает её организационную, правовую и материально-техническую деятельность.",
  quote := "Положение о контрольно-ревизионной службе утверждается"
}

def article60NormP5 : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Контрольно-ревизионная служба по поручению комиссии выполняет финансовые проверки и иные контрольные полномочия, перечисленные в подпунктах а–з.",
  quote := "контрольно-ревизионная служба по поручению"
}

def article60NormP5_a : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Проверяет финансовые отчёты избирательных объединений, кандидатов и нижестоящих комиссий.",
  quote := "проверяет финансовые отчеты"
}

def article60NormP5_b : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Организует проверку сведений о доходах, имуществе и расходах кандидата, его супруга и несовершеннолетних детей, источниках доходов, вкладах и ценных бумагах, участии в капитале коммерческих организаций, цифровых финансовых активах и цифровой валюте, зарубежном имуществе (в том числе переданном в доверительное управление), иных имущественных обязательствах и соблюдении требований пункта 3.3 статьи 33.",
  quote := "организует проверку достоверности сведений"
}

def article60NormP5_v : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Контролирует соблюдение порядка финансирования агитации и иных мероприятий, непосредственно связанных с выборами.",
  quote := "контролирует соблюдение установленного порядка финансирования"
}

def article60NormP5_g : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Запрашивает и получает у объединений, кандидатов и комиссий информацию по вопросам своей компетенции.",
  quote := "запрашивает и получает от избирательных объединений"
}

def article60NormP5_d : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Обращается в федеральные органы исполнительной власти, иные государственные органы, организации независимо от формы собственности и к гражданам; запрашивает необходимые сведения и материалы о финансовом обеспечении выборов. Ответы и материалы представляются в течение десяти дней, а за пять и менее дней до голосования и в день голосования — немедленно.",
  quote := "обращается в федеральные органы исполнительной власти"
}

def article60NormP5_e : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Составляет документы о нарушениях при финансировании и представляет комиссии предложения о передаче материалов в компетентные органы и привлечении виновных к ответственности.",
  quote := "составляет документы о нарушениях, допущенных при финансировании выборов"
}

def article60NormP5_zh : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Ставит перед комиссией вопросы о применении мер ответственности к объединениям, кандидатам, гражданам и юридическим лицам за финансовые нарушения.",
  quote := "ставит перед соответствующей избирательной комиссией вопросы"
}

def article60NormP5_z : Norm := {
  kind := .power,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Привлекает экспертов к проверкам и подготовке заключений и экспертных оценок.",
  quote := "привлекает экспертов к проведению проверок"
}

def article60NormP6 : Norm := {
  kind := .permission,
  who := "Контрольно-ревизионные службы, избирательные комиссии, привлекаемые специалисты и государственные органы",
  what := "Контрольно-ревизионная служба вправе использовать ГАС «Выборы» при осуществлении полномочий.",
  quote := "При осуществлении своих полномочий контрольно-ревизионная служба может использовать"
}

def article60SpecialistSecondmentDeadlineMet (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≤ 1)
def article60SpecialistSecondmentDurationWithinSixMonths (months : Nat) : Bool := decide (months ≤ 6)
theorem article60_specialist_secondment_deadline_is_one_month : article60SpecialistSecondmentDeadlineMet 1 = true ∧ article60SpecialistSecondmentDeadlineMet 2 = false := by decide
theorem article60_specialist_secondment_duration_cap_is_six_months : article60SpecialistSecondmentDurationWithinSixMonths 6 = true ∧ article60SpecialistSecondmentDurationWithinSixMonths 7 = false := by decide

def article60Coverage : ArticleCoverage := {
  articleNumber := 60,
  expectedProvisionIds := ["article-60/paragraph-1", "article-60/paragraph-2", "article-60/paragraph-3", "article-60/paragraph-4", "article-60/paragraph-5", "article-60/paragraph-5.a", "article-60/paragraph-5.b", "article-60/paragraph-5.v", "article-60/paragraph-5.g", "article-60/paragraph-5.d", "article-60/paragraph-5.e", "article-60/paragraph-5.zh", "article-60/paragraph-5.z", "article-60/paragraph-6"],
  provisions := [
    { id := "article-60/paragraph-1", status := .active, rules := [article60NormP1] },
    { id := "article-60/paragraph-2", status := .active, rules := [article60NormP2] },
    { id := "article-60/paragraph-3", status := .active, rules := [article60NormP3] },
    { id := "article-60/paragraph-4", status := .active, rules := [article60NormP4] },
    { id := "article-60/paragraph-5", status := .active, rules := [article60NormP5] },
    { id := "article-60/paragraph-5.a", status := .active, rules := [article60NormP5_a] },
    { id := "article-60/paragraph-5.b", status := .active, rules := [article60NormP5_b] },
    { id := "article-60/paragraph-5.v", status := .active, rules := [article60NormP5_v] },
    { id := "article-60/paragraph-5.g", status := .active, rules := [article60NormP5_g] },
    { id := "article-60/paragraph-5.d", status := .active, rules := [article60NormP5_d] },
    { id := "article-60/paragraph-5.e", status := .active, rules := [article60NormP5_e] },
    { id := "article-60/paragraph-5.zh", status := .active, rules := [article60NormP5_zh] },
    { id := "article-60/paragraph-5.z", status := .active, rules := [article60NormP5_z] },
    { id := "article-60/paragraph-6", status := .active, rules := [article60NormP6] }
  ]
}

theorem article60Coverage_complete : article60Coverage.complete = true := by decide

theorem article60Coverage_valid : article60Coverage.valid = true := by decide

end RFElectionLaw
