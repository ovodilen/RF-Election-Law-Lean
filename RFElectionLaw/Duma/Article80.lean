import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 80 of Federal Law No. 20-FZ.
Title: (repealed article).
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
This article is repealed and has no active Norm declaration.
-/

def dumaArticle80Coverage : ArticleCoverage := {
  articleNumber := 80,
  expectedProvisionIds := ["article-80/body"],
  provisions := [
    { id := "article-80/body", status := .repealed, rules := [] }
  ]
}

theorem dumaArticle80Coverage_complete : dumaArticle80Coverage.complete = true := by decide

theorem dumaArticle80Coverage_valid : dumaArticle80Coverage.valid = true := by decide

end RFElectionLaw.Duma
