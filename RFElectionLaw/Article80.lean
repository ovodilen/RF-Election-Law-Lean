import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional text-based formalization of Article 80 of Federal Law No. 67-FZ.
Title: Вступление в силу настоящего Федерального закона.
Source SHA-256: 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is a secondary cross-check only; official amendment locators and binary archive status are recorded separately.
Technical IDs for unnumbered grounds/list items are repository identifiers, not statutory numbering.
Norm declarations retain the full extracted text of each structural unit; classification and actor hints are provisional.
The module does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article80NormP1 : Norm := {
  kind := .effect,
  who := "Органы и участники соответствующего референдума",
  what := "Настоящий Федеральный закон вступает в силу через десять дней со дня его официального опубликования и не распространяется на правоотношения, возникшие в связи с проведением выборов и референдумов, назначенных до его вступления в силу.",
  quote := "Настоящий Федеральный закон вступает в силу через десять дней со дня его официального опубликования и не распространяется на правоотношения,"
}

def article80NormP2 : Norm := {
  kind := .effect,
  who := "Избиратели и участники референдума; Органы и участники соответствующего референдума",
  what := "Установить, что Федеральный закон от 19 сентября 1997 года № 124-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" (Собрание законодательства Российской Федерации, 1997, № 38, ст. 4339; 1999, № 14, ст. 165; 2001, № 29, ст. 2944) распространяется только на правоотношения, возникшие в связи с проведением выборов и референдумов, назначенных до вступления в силу настоящего Федерального закона. Установить, что Федеральный закон от 19 сентября 1997 года № 124-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" утрачивает силу в порядке, установленном пунктом 3 настоящей статьи.",
  quote := "Установить, что Федеральный закон от 19 сентября 1997 года № 124-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референду"
}

def article80NormP3 : Norm := {
  kind := .effect,
  who := "Адресат определяется непосредственно текстом положения",
  what := "По истечении шести месяцев со дня вступления в силу настоящего Федерального закона признать утратившими силу:",
  quote := "По истечении шести месяцев со дня вступления в силу настоящего Федерального закона признать утратившими силу:"
}

def article80NormP3_item_1 : Norm := {
  kind := .procedure,
  who := "Избиратели и участники референдума; Органы и участники соответствующего референдума",
  what := "Федеральный закон от 19 сентября 1997 года № 124-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" (Собрание законодательства Российской Федерации, 1997, № 38, ст. 4339);",
  quote := "Федеральный закон от 19 сентября 1997 года № 124-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Росси"
}

def article80NormP3_item_2 : Norm := {
  kind := .procedure,
  who := "Избиратели и участники референдума; Органы и участники соответствующего референдума",
  what := "Федеральный закон от 30 марта 1999 года № 55-ФЗ \"О внесении изменений и дополнений в Федеральный закон \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" (Собрание законодательства Российской Федерации, 1999, № 14, ст. 1653);",
  quote := "Федеральный закон от 30 марта 1999 года № 55-ФЗ \"О внесении изменений и дополнений в Федеральный закон \"Об основных гарантиях избирательных "
}

def article80NormP3_item_3 : Norm := {
  kind := .procedure,
  who := "Суды соответствующего уровня; Избиратели и участники референдума; Органы и участники соответствующего референдума",
  what := "статью 1 Федерального закона от 10 июля 2001 года № 89-ФЗ \"О внесении изменений и дополнений в федеральные законы \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" и \"О выборах депутатов Государственной Думы Федерального Собрания Российской Федерации\" (Собрание законодательства Российской Федерации, 2001, № 29, ст. 2944).",
  quote := "статью 1 Федерального закона от 10 июля 2001 года № 89-ФЗ \"О внесении изменений и дополнений в федеральные законы \"Об основных гарантиях изб"
}

def article80NormP4 : Norm := {
  kind := .procedure,
  who := "Суды соответствующего уровня",
  what := "Статья 18 настоящего Федерального закона не распространяется на выборы депутатов Палаты Представителей Парламента Союзного государства первого созыва от Российской Федерации, проводимые в соответствии с федеральным законом.",
  quote := "Статья 18 настоящего Федерального закона не распространяется на выборы депутатов Палаты Представителей Парламента Союзного государства перво"
}

def article80NormP5 : Norm := {
  kind := .permission,
  who := "Политические партии и избирательные объединения",
  what := "Если законодательство субъекта Российской Федерации не соответствует пункту 16 статьи 35 настоящего Федерального закона, указанный пункт не применяется при выборах в данном субъекте Российской Федерации, назначенных до 14 июля 2003 года. В течение указанного срока законодательство субъекта Российской Федерации должно быть приведено в соответствие с пунктом 16 статьи 35 настоящего Федерального закона. Указанный срок не применяется, если на территории субъекта Российской Федерации зарегистрированы региональные отделения менее чем трех политических партий, при этом законодательство субъекта Российской Федерации должно быть приведено в соответствие с пунктом 16 статьи 35 настоящего Федерального закона до истечения одного месяца со дня регистрации в данном субъекте Российской Федерации региональных отделений не менее чем трех политических партий. Законодательство субъекта Российской Федерации может быть приведено в соответствие с пунктом 16 статьи 35 настоящего Федерального закона и до истечения указанных сроков.",
  quote := "Если законодательство субъекта Российской Федерации не соответствует пункту 16 статьи 35 настоящего Федерального закона, указанный пункт не "
}

def article80NormP7 : Norm := {
  kind := .procedure,
  who := "Суды соответствующего уровня; Органы государственной власти и местного самоуправления",
  what := "Положения пункта 9 статьи 4 и пункта 6 статьи 70 настоящего Федерального закона не распространяются на выборных должностных лиц местного самоуправления, которые являются депутатами законодательных (представительных) органов государственной власти субъектов Российской Федерации, избранными до 13 мая 2002 года. (Дополнение пунктом - Федеральный закон от 29.06.2005 № 69-ФЗ)",
  quote := "Положения пункта 9 статьи 4 и пункта 6 статьи 70 настоящего Федерального закона не распространяются на выборных должностных лиц местного сам"
}

def article80EntryIntoForceWaitAtLeastTenDays (daysElapsed : Nat) : Bool := decide (daysElapsed ≥ 10)
def article80HistoricalRepealTakesEffectAfterSixMonths (monthsElapsed : Nat) : Bool := decide (monthsElapsed ≥ 6)
theorem article80_entry_into_force_wait_is_ten_days : article80EntryIntoForceWaitAtLeastTenDays 10 = true ∧ article80EntryIntoForceWaitAtLeastTenDays 9 = false := by decide
theorem article80_historical_repeal_wait_is_six_months : article80HistoricalRepealTakesEffectAfterSixMonths 6 = true ∧ article80HistoricalRepealTakesEffectAfterSixMonths 5 = false := by decide

def article80Coverage : ArticleCoverage := {
  articleNumber := 80,
  expectedProvisionIds := ["article-80/paragraph-1", "article-80/paragraph-2", "article-80/paragraph-3", "article-80/paragraph-3.item-1", "article-80/paragraph-3.item-2", "article-80/paragraph-3.item-3", "article-80/paragraph-4", "article-80/paragraph-5", "article-80/paragraph-6", "article-80/paragraph-7"],
  provisions := [
    { id := "article-80/paragraph-1", status := .active, rules := [article80NormP1] },
    { id := "article-80/paragraph-2", status := .active, rules := [article80NormP2] },
    { id := "article-80/paragraph-3", status := .active, rules := [article80NormP3] },
    { id := "article-80/paragraph-3.item-1", status := .active, rules := [article80NormP3_item_1] },
    { id := "article-80/paragraph-3.item-2", status := .active, rules := [article80NormP3_item_2] },
    { id := "article-80/paragraph-3.item-3", status := .active, rules := [article80NormP3_item_3] },
    { id := "article-80/paragraph-4", status := .active, rules := [article80NormP4] },
    { id := "article-80/paragraph-5", status := .active, rules := [article80NormP5] },
    { id := "article-80/paragraph-6", status := .repealed, rules := [] },
    { id := "article-80/paragraph-7", status := .active, rules := [article80NormP7] }
  ]
}

theorem article80Coverage_complete : article80Coverage.complete = true := by decide

theorem article80Coverage_valid : article80Coverage.valid = true := by decide

end RFElectionLaw
