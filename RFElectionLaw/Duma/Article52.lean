import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 52 of Federal Law No. 20-FZ.
Title: Равенство кандидатов.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision and are not promoted to top-level provisions.
-/

def dumaArticle52NormP1 : Norm := {
  kind := .duty,
  who := "Кандидаты; уполномоченные представители; доверенные лица политических партий",
  what := "1. Все кандидаты обладают равными правами и несут равные обязанности, за исключением случаев, установленных настоящим Федеральным законом, Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\".",
  quote := "1. Все кандидаты обладают равными правами и несут равные обязанности, за исключением случаев, установленных настоящим Федеральным законом, Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\"."
}

def dumaArticle52NormP2 : Norm := {
  kind := .right,
  who := "Кандидаты; уполномоченные представители; доверенные лица политических партий",
  what := "2. От имени кандидатов, выдвинутых в составе федерального списка кандидатов, вправе выступать только уполномоченные представители и доверенные лица политической партии, выдвинувшей этот список, а от имени кандидатов, выдвинутых по одномандатным избирательным округам, - только их уполномоченные представители по финансовым вопросам и доверенные лица.",
  quote := "2. От имени кандидатов, выдвинутых в составе федерального списка кандидатов, вправе выступать только уполномоченные представители и доверенные лица политической партии, выдвинувшей этот список, а от имени кандидатов, выдвинутых по одномандатным избирательным округам, - только их уполномоченные представители по финансовым вопросам и доверенные лица."
}

def dumaArticle52NormP3 : Norm := {
  kind := .prohibition,
  who := "Кандидаты; уполномоченные представители; доверенные лица политических партий",
  what := "3. Уполномоченными представителями, указанными в части 2 настоящей статьи, не могут быть лица, включенные в реестр иностранных агентов, лица, сведения о которых включены в единый реестр сведений о лицах, причастных к деятельности экстремистской или террористической организации. (Дополнение частью - Федеральный закон от 15.05.2024 № 99-ФЗ)",
  quote := "3. Уполномоченными представителями, указанными в части 2 настоящей статьи, не могут быть лица, включенные в реестр иностранных агентов, лица, сведения о которых включены в единый реестр сведений о лицах, причастных к деятельности экстремистской или террористической организации. (Дополнение частью - Федеральный закон от 15.05.2024 № 99-ФЗ)"
}

def dumaArticle52Coverage : ArticleCoverage := {
  articleNumber := 52,
  expectedProvisionIds := ["article-52/paragraph-1", "article-52/paragraph-2", "article-52/paragraph-3"],
  provisions := [
    { id := "article-52/paragraph-1", status := .active, rules := [dumaArticle52NormP1] },
    { id := "article-52/paragraph-2", status := .active, rules := [dumaArticle52NormP2] },
    { id := "article-52/paragraph-3", status := .active, rules := [dumaArticle52NormP3] }
  ]
}

theorem dumaArticle52Coverage_complete : dumaArticle52Coverage.complete = true := by decide

theorem dumaArticle52Coverage_valid : dumaArticle52Coverage.valid = true := by decide

end RFElectionLaw.Duma
