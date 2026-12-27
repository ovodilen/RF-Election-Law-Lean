import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 77 of Federal Law No. 20-FZ.
Title: Контрольно-ревизионные службы при избирательных комиссиях.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
This article has no numbered parts and is represented by one article-body node.
-/

def dumaArticle77NormBody : Norm := {
  kind := .procedure,
  who := "Избирательные комиссии; контрольно-ревизионные службы",
  what := "Порядок создания контрольно-ревизионных служб, их полномочия и порядок осуществления этих полномочий устанавливаются статьей 60 Федерального закона \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\". (Статья в редакции Федерального закона от 24.11.2014 № 355-ФЗ)",
  quote := "Порядок создания контрольно-ревизионных служб, их полномочия и порядок осуществления этих полномочий устанавливаются статьей 60 Федерального закона \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\". (Статья в редакции Федерального закона от 24.11.2014 № 355-ФЗ)"
}

def dumaArticle77Coverage : ArticleCoverage := {
  articleNumber := 77,
  expectedProvisionIds := ["article-77/body"],
  provisions := [
    { id := "article-77/body", status := .active, rules := [dumaArticle77NormBody] }
  ]
}

theorem dumaArticle77Coverage_complete : dumaArticle77Coverage.complete = true := by decide

theorem dumaArticle77Coverage_valid : dumaArticle77Coverage.valid = true := by decide

end RFElectionLaw.Duma
