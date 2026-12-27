import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 9 of Federal Law No. 20-FZ.
Title: Право на предвыборную агитацию.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle9NormP1 : Norm := {
  kind := .permission,
  who := "Граждане Российской Федерации; политические партии; общественные объединения; кандидаты; зарегистрированные кандидаты; избиратели",
  what := "1. Граждане Российской Федерации, политические партии и иные общественные объединения вправе проводить предвыборную агитацию в допускаемых законом формах и законными методами.",
  quote := "1. Граждане Российской Федерации, политические партии и иные общественные объединения вправе проводить предвыборную агитацию в допускаемых законом формах и законными методами."
}

def dumaArticle9NormP2 : Norm := {
  kind := .other,
  who := "Граждане Российской Федерации; политические партии; общественные объединения; кандидаты; зарегистрированные кандидаты; избиратели",
  what := "2. Под предвыборной агитацией в настоящем Федеральном законе понимается деятельность, осуществляемая в период избирательной кампании и имеющая целью побудить или побуждающая избирателей голосовать за федеральный список кандидатов (федеральные списки кандидатов) или против него (них), за кандидата (кандидатов), в том числе включенного (включенных) в федеральный список кандидатов, или против него (них).",
  quote := "2. Под предвыборной агитацией в настоящем Федеральном законе понимается деятельность, осуществляемая в период избирательной кампании и имеющая целью побудить или побуждающая избирателей голосовать за федеральный список кандидатов (федеральные списки кандидатов) или против него (них), за кандидата (кандидатов), в том числе включенного (включенных) в федеральный список кандидатов, или против него (них)."
}

def dumaArticle9NormP3 : Norm := {
  kind := .right,
  who := "Граждане Российской Федерации; политические партии; общественные объединения; кандидаты; зарегистрированные кандидаты; избиратели",
  what := "3. Государство гарантирует гражданам Российской Федерации, политическим партиям и иным общественным объединениям свободу проведения предвыборной агитации в соответствии с настоящим Федеральным законом, иными федеральными законами.",
  quote := "3. Государство гарантирует гражданам Российской Федерации, политическим партиям и иным общественным объединениям свободу проведения предвыборной агитации в соответствии с настоящим Федеральным законом, иными федеральными законами."
}

def dumaArticle9NormP4 : Norm := {
  kind := .right,
  who := "Граждане Российской Федерации; политические партии; общественные объединения; кандидаты; зарегистрированные кандидаты; избиратели",
  what := "4. Зарегистрированным кандидатам, а также политическим партиям, зарегистрировавшим федеральные списки кандидатов, гарантируются равные условия доступа к средствам массовой информации для проведения предвыборной агитации.",
  quote := "4. Зарегистрированным кандидатам, а также политическим партиям, зарегистрировавшим федеральные списки кандидатов, гарантируются равные условия доступа к средствам массовой информации для проведения предвыборной агитации."
}

def dumaArticle9Coverage : ArticleCoverage := {
  articleNumber := 9,
  expectedProvisionIds := ["article-9/paragraph-1", "article-9/paragraph-2", "article-9/paragraph-3", "article-9/paragraph-4"],
  provisions := [
    { id := "article-9/paragraph-1", status := .active, rules := [dumaArticle9NormP1] },
    { id := "article-9/paragraph-2", status := .active, rules := [dumaArticle9NormP2] },
    { id := "article-9/paragraph-3", status := .active, rules := [dumaArticle9NormP3] },
    { id := "article-9/paragraph-4", status := .active, rules := [dumaArticle9NormP4] }
  ]
}

theorem dumaArticle9Coverage_complete : dumaArticle9Coverage.complete = true := by decide

theorem dumaArticle9Coverage_valid : dumaArticle9Coverage.valid = true := by decide

end RFElectionLaw.Duma
