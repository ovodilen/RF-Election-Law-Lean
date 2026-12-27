import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 101 of Federal Law No. 20-FZ.
Title: Ответственность за нарушение законодательства Российской Федерации о выборах депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
This article has no numbered parts and is represented by one article-body node.
-/

def dumaArticle101NormBody : Norm := {
  kind := .responsibility,
  who := "Федеральный законодатель; лица, нарушившие законодательство Российской Федерации о выборах депутатов Государственной Думы",
  what := "Ответственность за нарушение законодательства Российской Федерации о выборах депутатов Государственной Думы устанавливается федеральными законами.",
  quote := "Ответственность за нарушение законодательства Российской Федерации о выборах депутатов Государственной Думы устанавливается федеральными законами."
}

def dumaArticle101Coverage : ArticleCoverage := {
  articleNumber := 101,
  expectedProvisionIds := ["article-101/body"],
  provisions := [
    { id := "article-101/body", status := .active, rules := [dumaArticle101NormBody] }
  ]
}

theorem dumaArticle101Coverage_complete : dumaArticle101Coverage.complete = true := by decide

theorem dumaArticle101Coverage_valid : dumaArticle101Coverage.valid = true := by decide

end RFElectionLaw.Duma
