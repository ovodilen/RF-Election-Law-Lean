import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 2 of Federal Law No. 20-FZ.
Title: Законодательство о выборах депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle2NormP1 : Norm := {
  kind := .effect,
  who := "Законодатель Российской Федерации; органы и лица, применяющие законодательство о выборах депутатов Государственной Думы",
  what := "1. Законодательство о выборах депутатов Государственной Думы основывается на Конституции Российской Федерации и состоит из Федерального закона от 12 июня 2002 года № 67-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" (далее - Федеральный закон \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\"), настоящего Федерального закона, других федеральных законов.",
  quote := "1. Законодательство о выборах депутатов Государственной Думы основывается на Конституции Российской Федерации и состоит из Федерального закона от 12 июня 2002 года № 67-ФЗ \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" (далее - Федеральный закон \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\"), настоящего Федерального закона, других федеральных законов."
}

def dumaArticle2NormP2 : Norm := {
  kind := .other,
  who := "Законодатель Российской Федерации; органы и лица, применяющие законодательство о выборах депутатов Государственной Думы",
  what := "2. Основные термины и понятия, используемые в настоящем Федеральном законе, применяются в том же значении, что и в Федеральном законе \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\", если иное не предусмотрено настоящим Федеральным законом.",
  quote := "2. Основные термины и понятия, используемые в настоящем Федеральном законе, применяются в том же значении, что и в Федеральном законе \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\", если иное не предусмотрено настоящим Федеральным законом."
}

def dumaArticle2Coverage : ArticleCoverage := {
  articleNumber := 2,
  expectedProvisionIds := ["article-2/paragraph-1", "article-2/paragraph-2"],
  provisions := [
    { id := "article-2/paragraph-1", status := .active, rules := [dumaArticle2NormP1] },
    { id := "article-2/paragraph-2", status := .active, rules := [dumaArticle2NormP2] }
  ]
}

theorem dumaArticle2Coverage_complete : dumaArticle2Coverage.complete = true := by decide

theorem dumaArticle2Coverage_valid : dumaArticle2Coverage.valid = true := by decide

end RFElectionLaw.Duma
