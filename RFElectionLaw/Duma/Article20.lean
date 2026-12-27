import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 20 of Federal Law No. 20-FZ.
Title: Порядок формирования Центральной избирательной комиссии Российской Федерации, избирательных комиссий субъектов Российской Федерации.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle20NormBody : Norm := {
  kind := .procedure,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации",
  what := "Центральная избирательная комиссия Российской Федерации, избирательные комиссии субъектов Российской Федерации формируются в соответствии с Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\".",
  quote := "Центральная избирательная комиссия Российской Федерации, избирательные комиссии субъектов Российской Федерации формируются в соответствии с Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\"."
}

def dumaArticle20Coverage : ArticleCoverage := {
  articleNumber := 20,
  expectedProvisionIds := ["article-20/body"],
  provisions := [
    { id := "article-20/body", status := .active, rules := [dumaArticle20NormBody] }
  ]
}

theorem dumaArticle20Coverage_complete : dumaArticle20Coverage.complete = true := by decide

theorem dumaArticle20Coverage_valid : dumaArticle20Coverage.valid = true := by decide

end RFElectionLaw.Duma
