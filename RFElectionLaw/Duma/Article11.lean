import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 11 of Federal Law No. 20-FZ.
Title: Участие в выборах депутатов Государственной Думы иностранных граждан, лиц без гражданства, иностранных организаций, международных организаций и международных общественных движений, иностранных агентов.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle11NormP1 : Norm := {
  kind := .prohibition,
  who := "Иностранные граждане, лица без гражданства, иностранные и международные организации и движения, иностранные агенты; иностранные (международные) наблюдатели",
  what := "1. Осуществление иностранными гражданами, лицами без гражданства, иностранными организациями, международными организациями и международными общественными движениями, иностранными агентами деятельности, способствующей либо препятствующей подготовке и проведению выборов депутатов Государственной Думы, выдвижению, регистрации того или иного кандидата, федерального списка кандидатов и избранию кандидатов депутатами Государственной Думы, а также участие в избирательной кампании в иных формах не допускается. (В редакции федеральных законов от 24.11.2014 № 355-ФЗ, от 20.04.2021 № 91-ФЗ, от 05.12.2022 № 498-ФЗ)",
  quote := "1. Осуществление иностранными гражданами, лицами без гражданства, иностранными организациями, международными организациями и международными общественными движениями, иностранными агентами деятельности, способствующей либо препятствующей подготовке и проведению выборов депутатов Государственной Думы, выдвижению, регистрации того или иного кандидата, федерального списка кандидатов и избранию кандидатов депутатами Государственной Думы, а также участие в избирательной кампании в иных формах не допускается. (В редакции федеральных законов от 24.11.2014 № 355-ФЗ, от 20.04.2021 № 91-ФЗ, от 05.12.2022 № 498-ФЗ)"
}

def dumaArticle11NormP2 : Norm := {
  kind := .procedure,
  who := "Иностранные граждане, лица без гражданства, иностранные и международные организации и движения, иностранные агенты; иностранные (международные) наблюдатели",
  what := "2. Порядок участия иностранных (международных) наблюдателей в наблюдении за подготовкой и проведением выборов депутатов Государственной Думы устанавливается международными договорами Российской Федерации, настоящим Федеральным законом, иными федеральными законами.",
  quote := "2. Порядок участия иностранных (международных) наблюдателей в наблюдении за подготовкой и проведением выборов депутатов Государственной Думы устанавливается международными договорами Российской Федерации, настоящим Федеральным законом, иными федеральными законами."
}

def dumaArticle11Coverage : ArticleCoverage := {
  articleNumber := 11,
  expectedProvisionIds := ["article-11/paragraph-1", "article-11/paragraph-2"],
  provisions := [
    { id := "article-11/paragraph-1", status := .active, rules := [dumaArticle11NormP1] },
    { id := "article-11/paragraph-2", status := .active, rules := [dumaArticle11NormP2] }
  ]
}

theorem dumaArticle11Coverage_complete : dumaArticle11Coverage.complete = true := by decide

theorem dumaArticle11Coverage_valid : dumaArticle11Coverage.valid = true := by decide

end RFElectionLaw.Duma
