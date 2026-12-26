import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 13 of Federal Law No. 20-FZ.
Title: Федеральный избирательный округ.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a source-anchored excerpt or complete operative quotation; the full provision text is retained in what.
Actor hints and classifications are provisional annotations; a rule record is not a finding of a legal violation.
Article 13's complete operative text was cross-checked against ConsultantPlus, edition 2026-05-02:
https://www.consultant.ru/document/cons_doc_LAW_159349/f47e2721ec8e6441716b6b601f0155f4f979d7ac/
This is a permitted secondary reference, not an archived raw official response.
This article excerpt does not advance the act-level source coverage stage.
-/

def dumaArticle13NormBody : Norm :=
{
  kind := .effect,
  who := "Федеральный избирательный округ; избиратели, проживающие за пределами территории Российской Федерации",
  what := "Федеральный избирательный округ включает в себя всю территорию Российской Федерации. Избиратели, проживающие за пределами территории Российской Федерации, считаются приписанными к федеральному избирательному округу. (В редакции Федерального закона от 23.05.2025 № 115-ФЗ)",
  quote := "Федеральный избирательный округ включает в себя всю территорию Российской Федерации. Избиратели, проживающие за пределами территории Российской Федерации, считаются приписанными к федеральному избирательному округу."
}

def dumaArticle13Coverage : ArticleCoverage :=
{
  articleNumber := 13,
  expectedProvisionIds := ["article-13/body"],
  provisions := [
    { id := "article-13/body", status := .active, rules := [dumaArticle13NormBody] }
  ]
}

theorem dumaArticle13Coverage_complete : dumaArticle13Coverage.complete = true := by decide

theorem dumaArticle13Coverage_valid : dumaArticle13Coverage.valid = true := by decide

end RFElectionLaw.Duma
