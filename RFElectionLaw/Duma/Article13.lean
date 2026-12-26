import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Article 13 of Federal Law No. 20-FZ: Federal electoral district.
The complete provision quotation is checked against the archived article-level
transcription in sources/federal/2014-20-FZ/article-13-2026-05-02.md.
Reference source: ConsultantPlus, edition dated 2026-05-02:
https://www.consultant.ru/document/cons_doc_LAW_159349/f47e2721ec8e6441716b6b601f0155f4f979d7ac/
This is a permitted secondary reference, not an official publication. The rendered
article text was transcribed and hashed; the raw HTTP/HTML response is not archived.
The excerpt does not advance the act-level source stage in data/coverage.json.
-/

def dumaArticle13NormBody : Norm := {
  kind := .effect,
  who := "Федеральный избирательный округ; избиратели, проживающие за пределами территории Российской Федерации",
  what := "Федеральный избирательный округ включает в себя всю территорию Российской Федерации. Избиратели, проживающие за пределами территории Российской Федерации, считаются приписанными к федеральному избирательному округу. (В редакции Федерального закона от 23.05.2025 № 115-ФЗ)",
  quote := "Федеральный избирательный округ включает в себя всю территорию Российской Федерации. Избиратели, проживающие за пределами территории Российской Федерации, считаются приписанными к федеральному избирательному округу."
}

def dumaArticle13Coverage : ArticleCoverage := {
  articleNumber := 13,
  expectedProvisionIds := ["article-13/body"],
  provisions := [
    { id := "article-13/body", status := .active, rules := [dumaArticle13NormBody] }
  ]
}

theorem dumaArticle13Coverage_complete : dumaArticle13Coverage.complete = true := by decide

theorem dumaArticle13Coverage_valid : dumaArticle13Coverage.valid = true := by decide

end RFElectionLaw.Duma
