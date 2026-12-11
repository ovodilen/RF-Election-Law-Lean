import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 41 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
The original user copy is archived byte-for-byte; Federal Law No. 99-FZ is recorded as an official locator but its official binary text is not archived here.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article41NormP1 : Norm := {
  kind := .duty,
  who := "Работодатель, представитель нанимателя, командир воинской части и администрация образовательной организации",
  what := "По заявлению или рапорту обязаны освобождать зарегистрированного кандидата от работы, службы, военных сборов или занятий в любой день и на любое время с момента регистрации до официального опубликования результатов выборов.",
  quote := "обязаны по заявлению, рапорту зарегистрированного кандидата освободить его от работы"
}

def article41NormP2 : Norm := {
  kind := .prohibition,
  who := "Работодатель, представитель нанимателя и администрация образовательной организации",
  what := "Во время выборов не вправе по своей инициативе увольнять или отчислять зарегистрированного кандидата, переводить его без согласия, направлять в командировку, призывать на военную службу или сборы либо направлять на альтернативную гражданскую службу.",
  quote := "зарегистрированный кандидат не может быть по инициативе работодателя"
}

def article41NormP3 : Norm := {
  kind := .effect,
  who := "Работодатель и органы, учитывающие трудовой стаж зарегистрированного кандидата",
  what := "Время участия зарегистрированного кандидата в выборах засчитывается в общий трудовой стаж по специальности, по которой он работал до регистрации кандидатом.",
  quote := "засчитывается в общий трудовой стаж по той специальности"
}

def article41NormP4 : Norm := {
  kind := .procedure,
  who := "Председатель Следственного комитета РФ, руководитель соответствующего следственного органа СК РФ, прокурор и зарегистрировавшая кандидата избирательная комиссия",
  what := "Устанавливает специальные согласования для возбуждения уголовного дела, привлечения зарегистрированного кандидата в качестве обвиняемого, ходатайства о заключении под стражу и назначения судебного административного наказания; о согласии уведомляется зарегистрировавшая кандидата комиссия.",
  quote := "могут быть приняты с согласия Председателя Следственного комитета Российской Федерации"
}

def article41NormP4_1 : Norm := {
  kind := .prohibition,
  who := "Зарегистрированный кандидат и орган, ведущий реестр иностранных агентов",
  what := "Запрещает включать зарегистрированного кандидата в реестр иностранных агентов; применение ограничено переходным правилом для выборов и референдумов, назначенных после 15.05.2024.",
  quote := "Зарегистрированный кандидат не может быть включен в реестр иностранных агентов"
}

def article41NormP5 : Norm := {
  kind := .effect,
  who := "Зарегистрированный кандидат и соответствующая избирательная комиссия",
  what := "Определяет прекращение прав и обязанностей статуса кандидата после официального опубликования результатов или досрочного выбытия, кроме сохраняющихся обязанностей по пункту 9 статьи 59; также устанавливает случаи признания кандидата либо кандидатов в списке утратившими статус и последствия назначения повторного голосования.",
  quote := "Кандидат утрачивает права и освобождается от обязанностей, которые связаны со статусом кандидата"
}

def article41NormP6 : Norm := {
  kind := .effect,
  who := "Кандидат, занявший место выбывшего кандидата, и соответствующая избирательная комиссия",
  what := "В предусмотренном пунктом 3 статьи 71 случае кандидат, занявший место выбывшего кандидата, вновь приобретает связанные со статусом кандидата права и обязанности.",
  quote := "кандидат, занявший место выбывшего кандидата, вновь приобретает права и обязанности"
}

def article41ForeignAgentRestrictionApplies (appointmentDateYYYYMMDD : Nat) : Bool := decide (20240515 < appointmentDateYYYYMMDD)

theorem article41_foreign_agent_restriction_applies_only_after_15_may_2024 : article41ForeignAgentRestrictionApplies 20240515 = false ∧ article41ForeignAgentRestrictionApplies 20240516 = true := by decide

def article41Coverage : ArticleCoverage := {
  articleNumber := 41,
  expectedProvisionIds := ["article-41/paragraph-1", "article-41/paragraph-2", "article-41/paragraph-3", "article-41/paragraph-4", "article-41/paragraph-4.1", "article-41/paragraph-5", "article-41/paragraph-6"],
  provisions := [
    { id := "article-41/paragraph-1", status := .active, rules := [article41NormP1] },
    { id := "article-41/paragraph-2", status := .active, rules := [article41NormP2] },
    { id := "article-41/paragraph-3", status := .active, rules := [article41NormP3] },
    { id := "article-41/paragraph-4", status := .active, rules := [article41NormP4] },
    { id := "article-41/paragraph-4.1", status := .active, rules := [article41NormP4_1] },
    { id := "article-41/paragraph-5", status := .active, rules := [article41NormP5] },
    { id := "article-41/paragraph-6", status := .active, rules := [article41NormP6] }
  ]
}

theorem article41Coverage_complete : article41Coverage.complete = true := by decide

theorem article41Coverage_valid : article41Coverage.valid = true := by decide

end RFElectionLaw
