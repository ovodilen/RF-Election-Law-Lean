import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 35 of Federal Law No. 20-FZ.
Title: Представители средств массовой информации.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle35NormP1 : Norm := {
  kind := .right,
  who := "Представители средств массовой информации; избирательные комиссии",
  what := "1. Представители средств массовой информации, принимая участие в информационном освещении подготовки и проведения выборов депутатов Государственной Думы, вправе:\n\n1) знакомиться с протоколами участковой избирательной комиссии об итогах голосования, а также с протоколами иных избирательных комиссий об итогах голосования, о результатах выборов, в том числе составляемыми повторно;\n\n2) получать от соответствующей избирательной комиссии копии указанных в пункте 1 настоящей части протоколов;\n\n3) присутствовать на предвыборных агитационных мероприятиях, освещать их проведение.",
  quote := "1. Представители средств массовой информации, принимая участие в информационном освещении подготовки и проведения выборов деп"
}

def dumaArticle35NormP2 : Norm := {
  kind := .right,
  who := "Представители средств массовой информации; избирательные комиссии",
  what := "2. Представители средств массовой информации, указанные в части 1<sup>2</sup> статьи 32 настоящего Федерального закона, вправе находиться в помещении для голосования в день голосования, в дни досрочного голосования, а также производить фото- и видеосъемку, предварительно уведомив об этом председателя, заместителя председателя или секретаря соответствующей избирательной комиссии.",
  quote := "2. Представители средств массовой информации, указанные в части 1 2 статьи 32 настоящего Федерального закона, вправе находить"
}

def dumaArticle35NormP3 : Norm := {
  kind := .duty,
  who := "Представители средств массовой информации; избирательные комиссии",
  what := "3. Для осуществления полномочий, указанных в частях 1<sup>2</sup>, 5 и 6 статьи 32 настоящего Федерального закона, части 2 настоящей статьи, представители средств массовой информации аккредитуются в порядке, установленном Центральной избирательной комиссией Российской Федерации или по ее поручению избирательной комиссией субъекта Российской Федерации. Заявки на аккредитацию для осуществления указанных полномочий должны быть поданы редакцией средства массовой информации в комиссию не позднее чем за семь дней до дня (первого дня) голосования (досрочного голосования). (В редакции федеральных законов от 31.07.2020 № 267-ФЗ, от 15.05.2024 № 99-ФЗ)",
  quote := "3. Для осуществления полномочий, указанных в частях 1 2 , 5 и 6 статьи 32 настоящего Федерального закона, части 2 настоящей с"
}

def dumaArticle35NormP4 : Norm := {
  kind := .effect,
  who := "Представители средств массовой информации; избирательные комиссии",
  what := "4. Аккредитованный в соответствии с частью 3 настоящей статьи представитель средства массовой информации считается извещенным о проведении мероприятия избирательной комиссии, если выполнены требования закона об опубликовании (обнародовании) соответствующей информации.\n\n(Статья в редакции Федерального закона от 09.03.2016 № 66-ФЗ)",
  quote := "4. Аккредитованный в соответствии с частью 3 настоящей статьи представитель средства массовой информации считается извещенным"
}

def dumaArticle35AccreditationApplicationLeadDays : Nat := 7
theorem duma_article35_accreditation_deadline : dumaArticle35AccreditationApplicationLeadDays = 7 := by decide

def dumaArticle35Coverage : ArticleCoverage := {
  articleNumber := 35,
  expectedProvisionIds := ["article-35/paragraph-1", "article-35/paragraph-2", "article-35/paragraph-3", "article-35/paragraph-4"],
  provisions := [
    { id := "article-35/paragraph-1", status := .active, rules := [dumaArticle35NormP1] },
    { id := "article-35/paragraph-2", status := .active, rules := [dumaArticle35NormP2] },
    { id := "article-35/paragraph-3", status := .active, rules := [dumaArticle35NormP3] },
    { id := "article-35/paragraph-4", status := .active, rules := [dumaArticle35NormP4] }
  ]
}

theorem dumaArticle35Coverage_complete : dumaArticle35Coverage.complete = true := by decide

theorem dumaArticle35Coverage_valid : dumaArticle35Coverage.valid = true := by decide

end RFElectionLaw.Duma
