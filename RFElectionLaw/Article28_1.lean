import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 28.1 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
The module records each separately numbered paragraph in the supplied edition.
Repealed provisions remain visible as historical coverage entries; they have no active Norm declaration.
-/

def article28_1NormP1 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Комиссии рассматривают обращения и жалобы в пределах установленной законом компетенции и в порядке, предусмотренном 67-ФЗ.",
  quote := "Обращения, в том числе жалобы, граждан, их объединений, иных организаций и их должностных лиц рассматриваются комиссиями в соответствии с установленной законом компетенцией в порядке, установленном настоящим Федеральным законом."
}

def article28_1NormP2 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Обращение подаётся письменно; в ЦИК и комиссии субъектов допускается электронная подача через официальные сайты после идентификации и аутентификации. ЦИК определяет иные комиссии, способы и порядок обработки электронных обращений.",
  quote := "Обращение в комиссию может быть подано в письменной форме, а в Центральную избирательную комиссию Российской Федерации и избирательные комиссии субъектов Российской Федерации также в форме электронного документа"
}

def article28_1NormP3 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Обращение должно содержать идентификационные сведения заявителя и, в зависимости от формы, почтовый адрес, подпись и дату либо адрес электронной почты для ответа.",
  quote := "В обращении должны быть указаны фамилия, имя, отчество (при наличии) заявителя (для заявителей, не являющихся физическими лицами, - наименование)."
}

def article28_1NormP4 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Обращение по кампании, поступившее до установления итогов или результатов и не относящееся к компетенции комиссии, направляется компетентному адресату в пятидневный срок; в иных случаях — в семидневный срок, с уведомлением заявителя.",
  quote := "Обращение, связанное с соответствующими избирательной кампанией, кампанией референдума, поступившее в комиссию до установления этой комиссией итогов голосования, определения результатов выборов, референдума"
}

def article28_1NormP5 : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Определённые обращения рассматриваются в течение 30 дней; в исключительных случаях срок может быть продлён не более чем на 30 дней с уведомлением заявителя.",
  quote := "Обращение, не связанное с реализацией и защитой избирательных прав и права на участие в референдуме граждан Российской Федерации, поступившее в комиссию"
}

def article28_1NormP6 : Norm := {
  kind := .exception,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Ответ не даётся при отсутствии имени (наименования) заявителя или адреса для ответа; при нечитаемом тексте или невозможности установить суть направляется уведомление в семидневный срок, когда реквизиты читаемы.",
  quote := "Если в обращении не указаны фамилия заявителя (для заявителя, не являющегося физическим лицом, - наименование) или адрес, по которому должен быть направлен ответ на обращение"
}

def article28_1NormP7 : Norm := {
  kind := .prohibition,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Запрещено злоупотребление правом на обращение посредством оскорблений, угроз и иных перечисленных выражений; повторная переписка без новых доводов может быть прекращена с уведомлением.",
  quote := "Не допускается злоупотребление правом на обращение в комиссии путем направления обращения, содержащего нецензурные либо оскорбительные выражения"
}

def article28_1NormP8 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Комиссии, являющиеся государственными органами, проводят личный приём; устное обращение разрешается устно, если не нужна проверка, иначе предоставляется письменный ответ в установленный срок.",
  quote := "Комиссии, являющиеся государственными органами, проводят личный прием граждан, представителей их объединений и иных организаций."
}

def article28_1NormP9 : Norm := {
  kind := .exception,
  who := "Избирательные комиссии и заявители — граждане, объединения, организации и их должностные лица",
  what := "Статья не применяется к обращениям, для которых 67-ФЗ устанавливает иной порядок рассмотрения.",
  quote := "Действие положений настоящей статьи не распространяется на обращения в комиссию, для которых настоящим Федеральным законом установлен иной порядок рассмотрения."
}

def article28_1TransferWithinFiveDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 5)

def article28_1TransferWithinSevenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 7)

def article28_1ConsiderationWithinThirtyDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 30)

def article28_1ExceptionalExtensionAllowed (extensionDays : Nat) : Bool := decide (extensionDays ≤ 30)

def article28_1NotificationWithinSevenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 7)

theorem article28_1_campaign_referral_deadline_is_five_days :
    article28_1TransferWithinFiveDays 5 = true ∧ article28_1TransferWithinFiveDays 6 = false := by decide

theorem article28_1_other_referral_deadline_is_seven_days :
    article28_1TransferWithinSevenDays 7 = true ∧ article28_1TransferWithinSevenDays 8 = false := by decide

theorem article28_1_ordinary_consideration_period_is_thirty_days :
    article28_1ConsiderationWithinThirtyDays 30 = true ∧ article28_1ConsiderationWithinThirtyDays 31 = false := by decide

theorem article28_1_exceptional_extension_cannot_exceed_thirty_days :
    article28_1ExceptionalExtensionAllowed 30 = true ∧ article28_1ExceptionalExtensionAllowed 31 = false := by decide

def article28_1Coverage : ArticleCoverage := {
  articleNumber := 281,
  expectedProvisionIds := ["article-28.1/paragraph-1", "article-28.1/paragraph-2", "article-28.1/paragraph-3", "article-28.1/paragraph-4", "article-28.1/paragraph-5", "article-28.1/paragraph-6", "article-28.1/paragraph-7", "article-28.1/paragraph-8", "article-28.1/paragraph-9"],
  provisions := [
    { id := "article-28.1/paragraph-1", status := .active, rules := [article28_1NormP1] },
    { id := "article-28.1/paragraph-2", status := .active, rules := [article28_1NormP2] },
    { id := "article-28.1/paragraph-3", status := .active, rules := [article28_1NormP3] },
    { id := "article-28.1/paragraph-4", status := .active, rules := [article28_1NormP4] },
    { id := "article-28.1/paragraph-5", status := .active, rules := [article28_1NormP5] },
    { id := "article-28.1/paragraph-6", status := .active, rules := [article28_1NormP6] },
    { id := "article-28.1/paragraph-7", status := .active, rules := [article28_1NormP7] },
    { id := "article-28.1/paragraph-8", status := .active, rules := [article28_1NormP8] },
    { id := "article-28.1/paragraph-9", status := .active, rules := [article28_1NormP9] }
  ]
}

theorem article28_1Coverage_complete : article28_1Coverage.complete = true := by decide

theorem article28_1Coverage_valid : article28_1Coverage.valid = true := by decide

end RFElectionLaw
