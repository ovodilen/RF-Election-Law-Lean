import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 24 of Federal Law No. 20-FZ.
Title: Порядок назначения и срок полномочий членов избирательной комиссии с правом совещательного голоса.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle24NormBody : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии; члены избирательных комиссий с правом совещательного голоса",
  what := "Порядок назначения и срок полномочий членов избирательной комиссии с правом совещательного голоса устанавливаются Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\".",
  quote := "Порядок назначения и срок полномочий членов избирательной комиссии с правом совещательного голоса устанавливаются Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\"."
}

def dumaArticle24Coverage : ArticleCoverage := {
  articleNumber := 24,
  expectedProvisionIds := ["article-24/body"],
  provisions := [
    { id := "article-24/body", status := .active, rules := [dumaArticle24NormBody] }
  ]
}

theorem dumaArticle24Coverage_complete : dumaArticle24Coverage.complete = true := by decide

theorem dumaArticle24Coverage_valid : dumaArticle24Coverage.valid = true := by decide

end RFElectionLaw.Duma
