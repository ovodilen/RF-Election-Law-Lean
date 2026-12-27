import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 57 of Federal Law No. 20-FZ.
Title: Информационное обеспечение выборов депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Inserted decimal-numbered paragraphs or an unnumbered article body are represented with explicit structural IDs.
Nested lists within paragraphs remain part of their parent provision and are not promoted to top-level provisions.
-/

def dumaArticle57NormBody : Norm := {
  kind := .effect,
  who := "Участники выборов; избиратели; органы и организации, обеспечивающие информирование и предвыборную агитацию",
  what := "Информационное обеспечение выборов депутатов Государственной Думы включает в себя информирование избирателей и предвыборную агитацию, способствует осознанному волеизъявлению избирателей, гласности выборов.",
  quote := "Информационное обеспечение выборов депутатов Государственной Думы включает в себя информирование избирателей и предвыборную агитацию, способствует осознанному волеизъявлению избирателей, гласности выборов."
}

def dumaArticle57Coverage : ArticleCoverage := {
  articleNumber := 57,
  expectedProvisionIds := ["article-57/body"],
  provisions := [
    { id := "article-57/body", status := .active, rules := [dumaArticle57NormBody] }
  ]
}

theorem dumaArticle57Coverage_complete : dumaArticle57Coverage.complete = true := by decide

theorem dumaArticle57Coverage_valid : dumaArticle57Coverage.valid = true := by decide

end RFElectionLaw.Duma
