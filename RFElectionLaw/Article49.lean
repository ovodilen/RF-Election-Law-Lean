import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 49 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. The official text of the amendments is not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts or legal violations.
-/

def article49NormP1 : Norm := {
  kind := .procedure,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума",
  what := "Определяет начало агитационного периода для избирательного объединения, кандидата, выдвинутого в составе списка, кандидата, выдвинутого непосредственно, и инициативной группы; устанавливает прекращение периода в срок, связанный с днём голосования.",
  quote := "Агитационный период для избирательного объединения начинается"
}

def article49NormP2 : Norm := {
  kind := .procedure,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума",
  what := "Агитация на телевидении, радио, в периодической печати и сетевых изданиях проводится в специальный период, начинающийся за 28 дней до голосования и заканчивающийся в установленный законом момент накануне голосования.",
  quote := "Предвыборная агитация, агитация по вопросам референдума на каналах организаций телерадиовещания"
}

def article49NormP3 : Norm := {
  kind := .prohibition,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума",
  what := "Запрещает агитацию в день голосования и в день, предшествующий ему, за исключением предусмотренного законом специального режима при многодневном голосовании.",
  quote := "Проведение предвыборной агитации, агитации по вопросам референдума в день голосования"
}

def article49NormP4 : Norm := {
  kind := .exception,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума",
  what := "Ранее изготовленные в соответствии с законом и законно размещённые печатные агитационные материалы могут сохраняться в местах размещения в пределах установленных законом ограничений; их нахождение в помещениях для голосования не допускается.",
  quote := "Агитационные печатные материалы (листовки, плакаты и другие материалы)"
}

def article49NormP5 : Norm := {
  kind := .effect,
  who := "Кандидаты, избирательные объединения, инициативные группы и иные группы участников референдума",
  what := "При повторном голосовании агитационный период возобновляется со дня назначения комиссией дня повторного голосования и прекращается по правилам пункта 2 статьи.",
  quote := "В случае проведения повторного голосования агитационный период возобновляется"
}

def article49Coverage : ArticleCoverage := {
  articleNumber := 49,
  expectedProvisionIds := ["article-49/paragraph-1", "article-49/paragraph-2", "article-49/paragraph-3", "article-49/paragraph-4", "article-49/paragraph-5"],
  provisions := [
    { id := "article-49/paragraph-1", status := .active, rules := [article49NormP1] },
    { id := "article-49/paragraph-2", status := .active, rules := [article49NormP2] },
    { id := "article-49/paragraph-3", status := .active, rules := [article49NormP3] },
    { id := "article-49/paragraph-4", status := .active, rules := [article49NormP4] },
    { id := "article-49/paragraph-5", status := .active, rules := [article49NormP5] }
  ]
}

theorem article49Coverage_complete : article49Coverage.complete = true := by decide

theorem article49Coverage_valid : article49Coverage.valid = true := by decide

end RFElectionLaw
