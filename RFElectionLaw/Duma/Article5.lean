import RFElectionLaw.LegalNorm
import RFElectionLaw.Duma.DeadlineSemantics

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 5 of Federal Law No. 20-FZ.
Title: Назначение выборов депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle5NormP1 : Norm := {
  kind := .duty,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "1. Проведение выборов депутатов Государственной Думы в сроки, установленные Конституцией Российской Федерации и настоящим Федеральным законом, является обязательным.",
  quote := "1. Проведение выборов депутатов Государственной Думы в сроки, установленные Конституцией Российской Федерации и настоящим Фед"
}

def dumaArticle5NormP2 : Norm := {
  kind := .procedure,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "2. Выборы депутатов Государственной Думы нового созыва назначаются Президентом Российской Федерации. Решение о назначении выборов должно быть принято не ранее чем за 110 дней и не позднее чем за 90 дней до дня голосования. Днем голосования является третье воскресенье месяца, в котором истекает конституционный срок, на который была избрана Государственная Дума предыдущего созыва. Конституционный срок, на который избирается Государственная Дума, исчисляется со дня ее избрания. Днем избрания Государственной Думы является день голосования, в результате которого она была избрана в правомочном составе. Решение о назначении выборов подлежит официальному опубликованию в средствах массовой информации не позднее чем через пять дней со дня его принятия. (В редакции Федерального закона от 14.07.2015 № 272-ФЗ)",
  quote := "2. Выборы депутатов Государственной Думы нового созыва назначаются Президентом Российской Федерации. Решение о назначении выб"
}

def dumaArticle5NormP3 : Norm := {
  kind := .procedure,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "3. Если Президент Российской Федерации не назначит выборы депутатов Государственной Думы в срок, установленный частью 2 настоящей статьи, выборы назначаются Центральной избирательной комиссией Российской Федерации и проводятся в третье воскресенье месяца, в котором истекает конституционный срок, на который была избрана Государственная Дума предыдущего созыва. Решение Центральной избирательной комиссии Российской Федерации о назначении выборов публикуется не позднее чем через семь дней со дня истечения установленного частью 2 настоящей статьи срока официального опубликования решения о назначении выборов. (В редакции Федерального закона от 14.07.2015 № 272-ФЗ)",
  quote := "3. Если Президент Российской Федерации не назначит выборы депутатов Государственной Думы в срок, установленный частью 2 насто"
}

def dumaArticle5NormP4 : Norm := {
  kind := .procedure,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "4. При роспуске Государственной Думы в случаях и порядке, предусмотренных Конституцией Российской Федерации, Президент Российской Федерации одновременно назначает досрочные выборы депутатов Государственной Думы нового созыва. Днем голосования в этом случае является последнее воскресенье перед днем, когда истекают три месяца со дня роспуска Государственной Думы. Решение о назначении досрочных выборов подлежит официальному опубликованию в средствах массовой информации не позднее чем через пять дней со дня его принятия.",
  quote := "4. При роспуске Государственной Думы в случаях и порядке, предусмотренных Конституцией Российской Федерации, Президент Россий"
}

def dumaArticle5NormP5 : Norm := {
  kind := .procedure,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "5. Если Президент Российской Федерации, распустив Государственную Думу, не назначит досрочные выборы депутатов Государственной Думы нового созыва, выборы назначаются Центральной избирательной комиссией Российской Федерации и проводятся в последнее воскресенье перед днем, когда истекают три месяца со дня роспуска Государственной Думы. Решение Центральной избирательной комиссии Российской Федерации о назначении досрочных выборов публикуется не позднее чем через семь дней со дня истечения установленного частью 4 настоящей статьи срока официального опубликования решения о назначении досрочных выборов.",
  quote := "5. Если Президент Российской Федерации, распустив Государственную Думу, не назначит досрочные выборы депутатов Государственно"
}

def dumaArticle5NormP6 : Norm := {
  kind := .effect,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "6. В случаях, предусмотренных частями 3 - 5 настоящей статьи, сроки осуществления избирательных действий, установленные настоящим Федеральным законом, сокращаются на четверть. При этом сроки в днях умножаются на три четвертых и округляются в сторону ближайшего целого числа; если после умножения получается число, дробная часть которого составляет половину целого числа, то оно округляется в большую сторону.",
  quote := "6. В случаях, предусмотренных частями 3 - 5 настоящей статьи, сроки осуществления избирательных действий, установленные насто"
}

def dumaArticle5NormP7 : Norm := {
  kind := .exception,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "7. Если воскресенье, на которое должны быть назначены выборы депутатов Государственной Думы, совпадает с днем, предшествующим нерабочему праздничному дню, или с нерабочим праздничным днем, или с днем, следующим за нерабочим праздничным днем, либо объявлено в установленном порядке рабочим днем, выборы назначаются на следующее воскресенье.",
  quote := "7. Если воскресенье, на которое должны быть назначены выборы депутатов Государственной Думы, совпадает с днем, предшествующим"
}

def dumaArticle5NormP8 : Norm := {
  kind := .exception,
  who := "Президент Российской Федерации; Центральная избирательная комиссия Российской Федерации; Государственная Дума; избирательные комиссии",
  what := "8. Если на части территории Российской Федерации введено военное положение, выборы депутатов Государственной Думы на такой части территории могут проводиться в соответствии со статьей 10<sup>1</sup> Федерального закона \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\". При этом Центральной избирательной комиссией Российской Федерации могут быть установлены особенности подготовки и проведения выборов депутатов Государственной Думы в период действия на части территории Российской Федерации военного положения. (Дополнение частью - Федеральный закон от 23.05.2025 № 115-ФЗ)",
  quote := "8. Если на части территории Российской Федерации введено военное положение, выборы депутатов Государственной Думы на такой ча"
}

/-- Article 5(2): "not earlier than 110 days and not later than 90 days
before voting", interpreted under Federal Law 67-FZ Article 11.1(2)-(3). -/
def dumaElectionAppointmentLeadInRange (daysBeforeVoting : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.noLaterThanCalendarDaysBeforeEvent daysBeforeVoting 90 &&
    RFElectionLaw.Duma.Deadlines.notEarlierThanCalendarDaysBeforeEvent daysBeforeVoting 110

def dumaAppointmentDecisionPublicationWithinFiveDays (daysAfterDecision : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent daysAfterDecision 5

def dumaCentralElectionCommissionPublicationWithinSevenDays (daysAfterDeadline : Nat) : Bool :=
  RFElectionLaw.Duma.Deadlines.withinCalendarDaysAfterEvent daysAfterDeadline 7
def dumaEarlyDissolutionElectionWindowMonths : Nat := 3
def dumaQuarterShortenedDays (days : Nat) : Nat := (3 * days + 2) / 4
theorem duma_appointment_window_includes_both_limits :
    dumaElectionAppointmentLeadInRange 91 = true ∧
    dumaElectionAppointmentLeadInRange 111 = true ∧
    dumaElectionAppointmentLeadInRange 90 = false ∧
    dumaElectionAppointmentLeadInRange 112 = false := by decide

theorem duma_appointment_publication_deadline_is_five_days :
    dumaAppointmentDecisionPublicationWithinFiveDays 0 = false ∧
    dumaAppointmentDecisionPublicationWithinFiveDays 1 = true ∧
    dumaAppointmentDecisionPublicationWithinFiveDays 5 = true ∧
    dumaAppointmentDecisionPublicationWithinFiveDays 6 = true ∧
    dumaAppointmentDecisionPublicationWithinFiveDays 7 = false := by decide

theorem duma_cec_publication_deadline_is_seven_days :
    dumaCentralElectionCommissionPublicationWithinSevenDays 0 = false ∧
    dumaCentralElectionCommissionPublicationWithinSevenDays 1 = true ∧
    dumaCentralElectionCommissionPublicationWithinSevenDays 7 = true ∧
    dumaCentralElectionCommissionPublicationWithinSevenDays 8 = true ∧
    dumaCentralElectionCommissionPublicationWithinSevenDays 9 = false := by decide
theorem duma_quarter_shortening_rounds_half_up : dumaQuarterShortenedDays 2 = 2 ∧ dumaQuarterShortenedDays 6 = 5 ∧ dumaQuarterShortenedDays 10 = 8 := by decide

def dumaArticle5Coverage : ArticleCoverage := {
  articleNumber := 5,
  expectedProvisionIds := ["article-5/paragraph-1", "article-5/paragraph-2", "article-5/paragraph-3", "article-5/paragraph-4", "article-5/paragraph-5", "article-5/paragraph-6", "article-5/paragraph-7", "article-5/paragraph-8"],
  provisions := [
    { id := "article-5/paragraph-1", status := .active, rules := [dumaArticle5NormP1] },
    { id := "article-5/paragraph-2", status := .active, rules := [dumaArticle5NormP2] },
    { id := "article-5/paragraph-3", status := .active, rules := [dumaArticle5NormP3] },
    { id := "article-5/paragraph-4", status := .active, rules := [dumaArticle5NormP4] },
    { id := "article-5/paragraph-5", status := .active, rules := [dumaArticle5NormP5] },
    { id := "article-5/paragraph-6", status := .active, rules := [dumaArticle5NormP6] },
    { id := "article-5/paragraph-7", status := .active, rules := [dumaArticle5NormP7] },
    { id := "article-5/paragraph-8", status := .active, rules := [dumaArticle5NormP8] }
  ]
}

theorem dumaArticle5Coverage_complete : dumaArticle5Coverage.complete = true := by decide

theorem dumaArticle5Coverage_valid : dumaArticle5Coverage.valid = true := by decide

end RFElectionLaw.Duma
