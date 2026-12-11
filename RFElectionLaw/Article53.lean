import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 53 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article53NormP1 : Norm := {
  kind := .duty,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Государственные органы и органы местного самоуправления обязаны содействовать зарегистрированным кандидатам, избирательным объединениям и группам референдума в организации и проведении публичных агитационных мероприятий.",
  quote := "Государственные органы, органы местного самоуправления обязаны оказывать содействие"
}

def article53NormP2 : Norm := {
  kind := .procedure,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Уведомления организаторов митингов, демонстраций, шествий и пикетирований подаются и рассматриваются по общему законодательству Российской Федерации.",
  quote := "Уведомления организаторов митингов, демонстраций, шествий и пикетирований"
}

def article53NormP3 : Norm := {
  kind := .duty,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "По заявке участников соответствующей кампании государственные и муниципальные помещения, пригодные для собраний, безвозмездно предоставляются для встреч; комиссия обеспечивает равные условия.",
  quote := "По заявке зарегистрированного кандидата, избирательного объединения, зарегистрировавшего список кандидатов"
}

def article53NormP4 : Norm := {
  kind := .duty,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Если помещение или помещение организации с публичным участием предоставлено одному участнику, собственник не вправе отказать другим участникам в предоставлении на тех же условиях в иное время; о предоставлении, условиях и доступных датах он письменно уведомляет комиссию не позднее следующего дня.",
  quote := "Если указанное в пункте 3 настоящей статьи помещение"
}

def article53NormP4_1 : Norm := {
  kind := .duty,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Комиссия, получившая уведомление о предоставлении помещения, размещает на своём официальном сайте информацию о факте, условиях и времени, когда помещение доступно другим участникам, в срок, установленный этим пунктом.",
  quote := "Комиссия, получившая уведомление о факте предоставления помещения"
}

def article53NormP5 : Norm := {
  kind := .procedure,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Заявки на предоставление помещений для встреч рассматриваются собственниками или владельцами в течение трёх дней со дня подачи.",
  quote := "Заявки на выделение помещений, указанных в пунктах 3 и 4"
}

def article53NormP6 : Norm := {
  kind := .right,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Кандидаты, объединения и группы участников референдума вправе арендовать принадлежащие гражданам и организациям здания и помещения для публичных агитационных мероприятий по договору.",
  quote := "Кандидаты, избирательные объединения, выдвинувшие списки кандидатов"
}

def article53NormP7 : Norm := {
  kind := .prohibition,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Агитационные публичные мероприятия в расположении воинских частей и военных организаций запрещены, кроме случая отсутствия иного пригодного помещения; тогда встречи организует командир совместно с комиссией, обеспечивая оповещение участников не позднее чем за три дня.",
  quote := "Предвыборная агитация, агитация по вопросам референдума в расположении воинских частей"
}

def article53NormP8 : Norm := {
  kind := .duty,
  who := "Государственные органы, органы местного самоуправления, комиссии, собственники помещений и участники агитации",
  what := "Безопасность при проведении агитационных публичных мероприятий обеспечивается в соответствии с законодательством Российской Федерации.",
  quote := "Обеспечение безопасности при проведении агитационных публичных мероприятий"
}

def article53RoomNoticeWithinOneDay (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 1)
def article53MeetingRequestWithinThreeDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 3)
theorem article53_room_notice_deadline_is_next_day : article53RoomNoticeWithinOneDay 1 = true ∧ article53RoomNoticeWithinOneDay 2 = false := by decide
theorem article53_meeting_request_review_deadline_is_three_days : article53MeetingRequestWithinThreeDays 3 = true ∧ article53MeetingRequestWithinThreeDays 4 = false := by decide

def article53Coverage : ArticleCoverage := {
  articleNumber := 53,
  expectedProvisionIds := ["article-53/paragraph-1", "article-53/paragraph-2", "article-53/paragraph-3", "article-53/paragraph-4", "article-53/paragraph-4.1", "article-53/paragraph-5", "article-53/paragraph-6", "article-53/paragraph-7", "article-53/paragraph-8"],
  provisions := [
    { id := "article-53/paragraph-1", status := .active, rules := [article53NormP1] },
    { id := "article-53/paragraph-2", status := .active, rules := [article53NormP2] },
    { id := "article-53/paragraph-3", status := .active, rules := [article53NormP3] },
    { id := "article-53/paragraph-4", status := .active, rules := [article53NormP4] },
    { id := "article-53/paragraph-4.1", status := .active, rules := [article53NormP4_1] },
    { id := "article-53/paragraph-5", status := .active, rules := [article53NormP5] },
    { id := "article-53/paragraph-6", status := .active, rules := [article53NormP6] },
    { id := "article-53/paragraph-7", status := .active, rules := [article53NormP7] },
    { id := "article-53/paragraph-8", status := .active, rules := [article53NormP8] }
  ]
}

theorem article53Coverage_complete : article53Coverage.complete = true := by decide

theorem article53Coverage_valid : article53Coverage.valid = true := by decide

end RFElectionLaw
