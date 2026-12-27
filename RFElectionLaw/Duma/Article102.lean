import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 102 of Federal Law No. 20-FZ.
Title: Заключительные положения.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
Parts 2–4 are retained as historical/transitional text; numeric constants are literal values and do not compute current deadlines.
-/

def dumaArticle102NormP1 : Norm := {
  kind := .delegation,
  who := "Высшее должностное лицо субъекта Российской Федерации; иные должностные лица по его поручению; Центральная избирательная комиссия Российской Федерации; Государственная Дума",
  what := "1. Если в муниципальном образовании нет главы местной администрации и уставом муниципального образования не определено лицо, уполномоченное осуществлять избирательные действия в соответствии с настоящим Федеральным законом, эти избирательные действия осуществляются высшим должностным лицом субъекта Российской Федерации либо иным должностным лицом по его поручению. (В редакции Федерального закона от 14.03.2022 № 60-ФЗ)",
  quote := "1. Если в муниципальном образовании нет главы местной администрации и уставом муниципального образования не определено лицо, уполномоченное осуществлять избирательные действия в соответствии с настоящим Федеральным законом, эти избирательные действия осуществляются высшим должностным лицом субъекта Российской Федерации либо иным должностным лицом по его поручению. (В редакции Федерального закона от 14.03.2022 № 60-ФЗ)"
}

def dumaArticle102NormP2 : Norm := {
  kind := .procedure,
  who := "Высшее должностное лицо субъекта Российской Федерации; иные должностные лица по его поручению; Центральная избирательная комиссия Российской Федерации; Государственная Дума",
  what := "2. Первая после дня вступления в силу настоящего Федерального закона схема одномандатных избирательных округов разрабатывается и в установленном порядке представляется Центральной избирательной комиссией Российской Федерации на рассмотрение Государственной Думы не позднее 5 сентября 2015 года. Указанная схема утверждается федеральным законом, который должен быть опубликован не позднее 5 декабря 2015 года. Если такой федеральный закон не опубликован в указанный срок, схема одномандатных избирательных округов утверждается Центральной избирательной комиссией Российской Федерации не позднее чем через один месяц со дня истечения указанного срока, а в случае роспуска Государственной Думы - не позднее чем через 10 дней со дня официального опубликования указа Президента Российской Федерации о роспуске Государственной Думы.",
  quote := "2. Первая после дня вступления в силу настоящего Федерального закона схема одномандатных избирательных округов разрабатывается и в установленном порядке представляется Центральной избирательной комиссией Российской Федерации на рассмотрение Государственной Думы не позднее 5 сентября 2015 года. Указанная схема утверждается федеральным законом, который должен быть опубликован не позднее 5 декабря 2015 года. Если такой федеральный закон не опубликован в указанный срок, схема одномандатных избирательных округов утверждается Центральной избирательной комиссией Российской Федерации не позднее чем через один месяц со дня истечения указанного срока, а в случае роспуска Государственной Думы - не позднее чем через 10 дней со дня официального опубликования указа Президента Российской Федерации о роспуске Государственной Думы."
}

def dumaArticle102NormP3 : Norm := {
  kind := .effect,
  who := "Высшее должностное лицо субъекта Российской Федерации; иные должностные лица по его поручению; Центральная избирательная комиссия Российской Федерации; Государственная Дума",
  what := "3. Выборы депутатов Государственной Думы седьмого созыва проводятся в третье воскресенье сентября 2016 года. (Дополнение частью - Федеральный закон от 14.07.2015 № 272-ФЗ)",
  quote := "3. Выборы депутатов Государственной Думы седьмого созыва проводятся в третье воскресенье сентября 2016 года. (Дополнение частью - Федеральный закон от 14.07.2015 № 272-ФЗ)"
}

def dumaArticle102NormP4 : Norm := {
  kind := .effect,
  who := "Высшее должностное лицо субъекта Российской Федерации; иные должностные лица по его поручению; Центральная избирательная комиссия Российской Федерации; Государственная Дума",
  what := "4. Государственная Дума седьмого созыва собирается на первое заседание не позднее чем на тридцатый день после ее избрания. (Дополнение частью - Федеральный закон от 14.07.2015 № 272-ФЗ)",
  quote := "4. Государственная Дума седьмого созыва собирается на первое заседание не позднее чем на тридцатый день после ее избрания. (Дополнение частью - Федеральный закон от 14.07.2015 № 272-ФЗ)"
}

def dumaArticle102SchemeSubmissionDeadlineYear : Nat := 2015
def dumaArticle102SchemeSubmissionDeadlineMonth : Nat := 9
def dumaArticle102SchemeSubmissionDeadlineDay : Nat := 5
def dumaArticle102SchemePublicationDeadlineYear : Nat := 2015
def dumaArticle102SchemePublicationDeadlineMonth : Nat := 12
def dumaArticle102SchemePublicationDeadlineDay : Nat := 5
def dumaArticle102FallbackApprovalPeriodMonths : Nat := 1
def dumaArticle102DissolutionFallbackPeriodDays : Nat := 10
def dumaArticle102SeventhConvocationElectionYear : Nat := 2016
def dumaArticle102FirstSessionMaximumDelayDays : Nat := 30
theorem duma_article102_transitional_values : (dumaArticle102SchemeSubmissionDeadlineYear, dumaArticle102SchemeSubmissionDeadlineMonth, dumaArticle102SchemeSubmissionDeadlineDay, dumaArticle102SchemePublicationDeadlineYear, dumaArticle102SchemePublicationDeadlineMonth, dumaArticle102SchemePublicationDeadlineDay, dumaArticle102FallbackApprovalPeriodMonths, dumaArticle102DissolutionFallbackPeriodDays, dumaArticle102SeventhConvocationElectionYear, dumaArticle102FirstSessionMaximumDelayDays) = (2015, 9, 5, 2015, 12, 5, 1, 10, 2016, 30) := by rfl

def dumaArticle102Coverage : ArticleCoverage := {
  articleNumber := 102,
  expectedProvisionIds := ["article-102/paragraph-1", "article-102/paragraph-2", "article-102/paragraph-3", "article-102/paragraph-4"],
  provisions := [
    { id := "article-102/paragraph-1", status := .active, rules := [dumaArticle102NormP1] },
    { id := "article-102/paragraph-2", status := .active, rules := [dumaArticle102NormP2] },
    { id := "article-102/paragraph-3", status := .active, rules := [dumaArticle102NormP3] },
    { id := "article-102/paragraph-4", status := .active, rules := [dumaArticle102NormP4] }
  ]
}

theorem dumaArticle102Coverage_complete : dumaArticle102Coverage.complete = true := by decide

theorem dumaArticle102Coverage_valid : dumaArticle102Coverage.valid = true := by decide

end RFElectionLaw.Duma
