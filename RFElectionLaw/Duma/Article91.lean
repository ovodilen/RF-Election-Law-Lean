import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 91 of Federal Law No. 20-FZ.
Title: Повторные выборы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
-/

def dumaArticle91NormP1 : Norm := {
  kind := .right,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; зарегистрированные кандидаты; избиратели",
  what := "1. Если по соответствующему избирательному округу выборы признаны не состоявшимися или недействительными по основаниям, предусмотренным статьями 87, 88, 90 и 100 настоящего Федерального закона, либо их результаты аннулированы в соответствии с частью 5 статьи 92 настоящего Федерального закона, Центральная избирательная комиссия Российской Федерации назначает повторные выборы по этому избирательному округу. Если Государственная Дума избрана в неправомочном составе или осталась в неправомочном составе в результате действий, предусмотренных частями 3 - 5 статьи 92 настоящего Федерального закона, повторные выборы проводятся не позднее чем через четыре месяца со дня определения соответствующих общих результатов выборов, признания выборов несостоявшимися или недействительными либо со дня аннулирования их результатов. В иных случаях повторные выборы проводятся не позднее чем через один год со дня признания выборов несостоявшимися или недействительными либо со дня аннулирования их результатов. При проведении повторных выборов сроки избирательных действий по решению Центральной избирательной комиссии Российской Федерации могут быть сокращены, но не более чем на одну треть. Сообщение о проведении повторных выборов депутатов Государственной Думы публикуется в средствах массовой информации не позднее чем через три дня после принятия соответствующего решения.",
  quote := "1. Если по соответствующему избирательному округу выборы признаны не состоявшимися или недействительными по основаниям, предусмотренным статьями 87, 88, 90 и 100 настоящего Федерального закона, либо их результаты аннулированы в соответствии с частью 5 статьи 92 настоящего Федерального закона, Центральная избирательная комиссия Российской Федерации назначает повторные выборы по этому избирательному округу. Если Государственная Дума избрана в неправомочном составе или осталась в неправомочном составе в результате действий, предусмотренных частями 3 - 5 статьи 92 настоящего Федерального закона, повторные выборы проводятся не позднее чем через четыре месяца со дня определения соответствующих общих результатов выборов, признания выборов несостоявшимися или недействительными либо со дня аннулирования их результатов. В иных случаях повторные выборы проводятся не позднее чем через один год со дня признания выборов несостоявшимися или недействительными либо со дня аннулирования их результатов. При проведении повторных выборов сроки избирательных действий по решению Центральной избирательной комиссии Российской Федерации могут быть сокращены, но не более чем на одну треть. Сообщение о проведении повторных выборов депутатов Государственной Думы публикуется в средствах массовой информации не позднее чем через три дня после принятия соответствующего решения."
}

def dumaArticle91NormP2 : Norm := {
  kind := .prohibition,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; зарегистрированные кандидаты; избиратели",
  what := "2. Повторные выборы не назначаются и не проводятся, если в результате этих выборов депутат Государственной Думы не может быть избран на срок более одного года до окончания конституционного срока, на который была избрана Государственная Дума соответствующего созыва.",
  quote := "2. Повторные выборы не назначаются и не проводятся, если в результате этих выборов депутат Государственной Думы не может быть избран на срок более одного года до окончания конституционного срока, на который была избрана Государственная Дума соответствующего созыва."
}

def dumaArticle91NormP3 : Norm := {
  kind := .prohibition,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; зарегистрированные кандидаты; избиратели",
  what := "3. В случае наличия вакантного депутатского мандата депутат Государственной Думы не может выдвигаться в качестве кандидата при проведении повторных выборов.",
  quote := "3. В случае наличия вакантного депутатского мандата депутат Государственной Думы не может выдвигаться в качестве кандидата при проведении повторных выборов."
}

def dumaArticle91ExceptionalRepeatElectionDeadlineMonths : Nat := 4
def dumaArticle91OrdinaryRepeatElectionDeadlineYears : Nat := 1
def dumaArticle91RepeatElectionNoticeDeadlineDays : Nat := 3
def dumaArticle91MaximumCampaignPeriodReductionNumerator : Nat := 1
def dumaArticle91MaximumCampaignPeriodReductionDenominator : Nat := 3
theorem duma_article91_repeat_election_limits : (dumaArticle91ExceptionalRepeatElectionDeadlineMonths, dumaArticle91OrdinaryRepeatElectionDeadlineYears, dumaArticle91RepeatElectionNoticeDeadlineDays, dumaArticle91MaximumCampaignPeriodReductionNumerator, dumaArticle91MaximumCampaignPeriodReductionDenominator) = (4, 1, 3, 1, 3) := by decide

def dumaArticle91Coverage : ArticleCoverage := {
  articleNumber := 91,
  expectedProvisionIds := ["article-91/paragraph-1", "article-91/paragraph-2", "article-91/paragraph-3"],
  provisions := [
    { id := "article-91/paragraph-1", status := .active, rules := [dumaArticle91NormP1] },
    { id := "article-91/paragraph-2", status := .active, rules := [dumaArticle91NormP2] },
    { id := "article-91/paragraph-3", status := .active, rules := [dumaArticle91NormP3] }
  ]
}

theorem dumaArticle91Coverage_complete : dumaArticle91Coverage.complete = true := by decide

theorem dumaArticle91Coverage_valid : dumaArticle91Coverage.valid = true := by decide

end RFElectionLaw.Duma
