import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 15 of Federal Law No. 20-FZ.
Title: Порядок доведения до избирателей сведений об образовании избирательных участков.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle15NormP1 : Norm := {
  kind := .duty,
  who := "Главы местных администраций; руководители территориальных исполнительных органов городов федерального значения; участковые избирательные комиссии; избиратели",
  what := "1. Списки избирательных участков с указанием их номеров и границ (если избирательный участок образован на части территории населенного пункта) либо перечня населенных пунктов (если избирательный участок образован на территориях нескольких населенных пунктов), мест нахождения участковых избирательных комиссий, помещений для голосования и номеров телефонов участковых избирательных комиссий должны быть опубликованы главой местной администрации муниципального района, муниципального округа, городского округа, внутригородской территории города федерального значения, а в случаях, предусмотренных законом субъекта Российской Федерации - города федерального значения, - руководителем территориального исполнительного органа города федерального значения не позднее чем за 45 дней до дня голосования. (В редакции федеральных законов от 23.05.2020 № 153-ФЗ, от 08.08.2024 № 232-ФЗ)",
  quote := "1. Списки избирательных участков с указанием их номеров и границ (если избирательный участок образован на части территории на"
}

def dumaArticle15NormP2 : Norm := {
  kind := .duty,
  who := "Главы местных администраций; руководители территориальных исполнительных органов городов федерального значения; участковые избирательные комиссии; избиратели",
  what := "2. Информация об избирательных участках, образованных в соответствии с частью 3 статьи 14 настоящего Федерального закона, должна быть опубликована (обнародована) не позднее чем за два дня до дня (первого дня) голосования. (В редакции Федерального закона от 31.07.2020 № 267-ФЗ)",
  quote := "2. Информация об избирательных участках, образованных в соответствии с частью 3 статьи 14 настоящего Федерального закона, дол"
}

def dumaArticle15NormP3 : Norm := {
  kind := .procedure,
  who := "Главы местных администраций; руководители территориальных исполнительных органов городов федерального значения; участковые избирательные комиссии; избиратели",
  what := "3. При опубликовании (обнародовании) указанных в части 1 настоящей статьи сведений об избирательных участках, образованных на территориях воинских частей, текст публикуемого материала согласовывается с командиром соответствующей воинской части.",
  quote := "3. При опубликовании (обнародовании) указанных в части 1 настоящей статьи сведений об избирательных участках, образованных на"
}

def dumaArticle15NormP4 : Norm := {
  kind := .delegation,
  who := "Главы местных администраций; руководители территориальных исполнительных органов городов федерального значения; участковые избирательные комиссии; избиратели",
  what := "4. Вопросы опубликования (обнародования) указанных в части 1 настоящей статьи сведений об избирательных участках, образованных за пределами территории Российской Федерации, решаются руководителями соответствующих дипломатических представительств или консульских учреждений Российской Федерации с учетом местных условий. При наличии у дипломатических представительств, консульских учреждений Российской Федерации сайтов в сети \"Интернет\" указанные сведения размещаются на этих сайтах.",
  quote := "4. Вопросы опубликования (обнародования) указанных в части 1 настоящей статьи сведений об избирательных участках, образованны"
}

def dumaArticle15PublicationLeadDays : Nat := 45
def dumaArticle15LateSiteInformationDeadlineDays : Nat := 2
theorem duma_article15_publication_deadlines : (dumaArticle15PublicationLeadDays, dumaArticle15LateSiteInformationDeadlineDays) = (45, 2) := by decide

def dumaArticle15Coverage : ArticleCoverage := {
  articleNumber := 15,
  expectedProvisionIds := ["article-15/paragraph-1", "article-15/paragraph-2", "article-15/paragraph-3", "article-15/paragraph-4"],
  provisions := [
    { id := "article-15/paragraph-1", status := .active, rules := [dumaArticle15NormP1] },
    { id := "article-15/paragraph-2", status := .active, rules := [dumaArticle15NormP2] },
    { id := "article-15/paragraph-3", status := .active, rules := [dumaArticle15NormP3] },
    { id := "article-15/paragraph-4", status := .active, rules := [dumaArticle15NormP4] }
  ]
}

theorem dumaArticle15Coverage_complete : dumaArticle15Coverage.complete = true := by decide

theorem dumaArticle15Coverage_valid : dumaArticle15Coverage.valid = true := by decide

end RFElectionLaw.Duma
