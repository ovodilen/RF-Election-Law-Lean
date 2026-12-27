import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 8 of Federal Law No. 20-FZ.
Title: Гласность при подготовке и проведении выборов депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle8NormP1 : Norm := {
  kind := .duty,
  who := "Государство; органы государственной власти; органы местного самоуправления; Центральная избирательная комиссия Российской Федерации; избирательные комиссии; средства массовой информации",
  what := "1. Подготовка и проведение выборов депутатов Государственной Думы осуществляются открыто и гласно. Государство обеспечивает информирование избирателей о порядке и сроках подготовки и проведения выборов, ходе избирательной кампании, об итогах голосования и о результатах выборов.",
  quote := "1. Подготовка и проведение выборов депутатов Государственной Думы осуществляются открыто и гласно. Государство обеспечивает информирование избирателей о порядке и сроках подготовки и проведения выборов, ходе избирательной кампании, об итогах голосования и о результатах выборов."
}

def dumaArticle8NormP2 : Norm := {
  kind := .procedure,
  who := "Государство; органы государственной власти; органы местного самоуправления; Центральная избирательная комиссия Российской Федерации; избирательные комиссии; средства массовой информации",
  what := "2. Нормативные правовые акты органов государственной власти и органов местного самоуправления, нормативные акты Центральной избирательной комиссии Российской Федерации, касающиеся подготовки и проведения выборов депутатов Государственной Думы, обеспечения избирательных прав граждан, официально опубликовываются в порядке, установленном законодательством. Другие решения названных органов, решения иных избирательных комиссий, непосредственно связанные с подготовкой и проведением выборов, публикуются в периодических печатных изданиях либо доводятся до всеобщего сведения иным путем. Нормативные акты Центральной избирательной комиссии Российской Федерации, касающиеся подготовки и проведения выборов депутатов Государственной Думы, размещаются на ее сайте в информационно-телекоммуникационной сети \"Интернет\" (далее - сеть \"Интернет\") в течение пяти дней со дня их принятия. (В редакции Федерального закона от 09.03.2016 № 66-ФЗ)",
  quote := "2. Нормативные правовые акты органов государственной власти и органов местного самоуправления, нормативные акты Центральной избирательной комиссии Российской Федерации, касающиеся подготовки и проведения выборов депутатов Государственной Думы, обеспечения избирательных прав граждан, официально опубликовываются в порядке, установленном законодательством. Другие решения названных органов, решения иных избирательных комиссий, непосредственно связанные с подготовкой и проведением выборов, публикуются в периодических печатных изданиях либо доводятся до всеобщего сведения иным путем. Нормативные акты Центральной избирательной комиссии Российской Федерации, касающиеся подготовки и проведения выборов депутатов Государственной Думы, размещаются на ее сайте в информационно-телекоммуникационной сети \"Интернет\" (далее - сеть \"Интернет\") в течение пяти дней со дня их принятия. (В редакции Федерального закона от 09.03.2016 № 66-ФЗ)"
}

def dumaCecNormativeActsOnlineWithinFiveDays (daysAfterAdoption : Nat) : Bool := decide (daysAfterAdoption ≤ 5)
theorem duma_cec_online_publication_deadline_is_five_days : dumaCecNormativeActsOnlineWithinFiveDays 5 = true ∧ dumaCecNormativeActsOnlineWithinFiveDays 6 = false := by decide

def dumaArticle8Coverage : ArticleCoverage := {
  articleNumber := 8,
  expectedProvisionIds := ["article-8/paragraph-1", "article-8/paragraph-2"],
  provisions := [
    { id := "article-8/paragraph-1", status := .active, rules := [dumaArticle8NormP1] },
    { id := "article-8/paragraph-2", status := .active, rules := [dumaArticle8NormP2] }
  ]
}

theorem dumaArticle8Coverage_complete : dumaArticle8Coverage.complete = true := by decide

theorem dumaArticle8Coverage_valid : dumaArticle8Coverage.valid = true := by decide

end RFElectionLaw.Duma
