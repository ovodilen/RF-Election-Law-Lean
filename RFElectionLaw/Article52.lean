import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 52 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article52NormP1 : Norm := {
  kind := .duty,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Редакции государственных и муниципальных периодических печатных изданий, распространяемых на территории соответствующей кампании и выходящих не реже раза в неделю, выделяют площади; закон устанавливает минимальный объём и условия предоставления бесплатно и за плату.",
  quote := "Редакции государственных и муниципальных периодических печатных изданий"
}

def article52NormP2 : Norm := {
  kind := .duty,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Редакции государственных и муниципальных периодических изданий, выходящих не реже раза в неделю, резервируют платную площадь на единых условиях; закон определяет общий резерв и долю, доступную каждому участнику.",
  quote := "обязаны резервировать печатную площадь"
}

def article52NormP3 : Norm := {
  kind := .delegation,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Закон может предусмотреть бесплатное и платное предоставление печатной площади избирательным объединениям, выдвинувшим зарегистрированных кандидатов.",
  quote := "Законом может быть предусмотрено предоставление платной и бесплатной печатной площади"
}

def article52NormP4 : Norm := {
  kind := .permission,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Негосударственные редакции, выполнившие требования пункта 6 статьи 50, вправе отказаться от предоставления печатной площади в порядке, установленном законом.",
  quote := "Редакции негосударственных периодических печатных изданий"
}

def article52NormP5 : Norm := {
  kind := .prohibition,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Публикация агитационных материалов не должна сопровождаться редакционными комментариями, а также не согласованными с соответствующим участником заголовками или иллюстрациями.",
  quote := "Публикация агитационных материалов"
}

def article52NormP6 : Norm := {
  kind := .duty,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Каждый агитационный материал в периодическом издании должен содержать сведения о том, из средств какого избирательного фонда или фонда референдума оплачено его опубликование, и другие обязательные сведения, предусмотренные пунктом.",
  quote := "Во всех агитационных материалах, размещаемых в периодических печатных изданиях"
}

def article52NormP7 : Norm := {
  kind := .prohibition,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Редакции, публикующие агитационные материалы, не вправе отдавать предпочтение участнику кампании посредством изменения тиража или периодичности выхода издания, кроме прямо предусмотренного законом исключения для изданий, учреждённых участниками.",
  quote := "Редакции периодических печатных изданий, публикующих агитационные материалы"
}

def article52NormP8 : Norm := {
  kind := .delegation,
  who := "Редакции периодических печатных изданий, кандидаты, избирательные объединения и группы участников референдума",
  what := "Иные условия и порядок агитации в периодических печатных изданиях регулируются законом.",
  quote := "Иные условия и порядок проведения предвыборной агитации, агитации по вопросам референдума в периодических печатных изданиях"
}

def article52Coverage : ArticleCoverage := {
  articleNumber := 52,
  expectedProvisionIds := ["article-52/paragraph-1", "article-52/paragraph-2", "article-52/paragraph-3", "article-52/paragraph-4", "article-52/paragraph-5", "article-52/paragraph-6", "article-52/paragraph-7", "article-52/paragraph-8"],
  provisions := [
    { id := "article-52/paragraph-1", status := .active, rules := [article52NormP1] },
    { id := "article-52/paragraph-2", status := .active, rules := [article52NormP2] },
    { id := "article-52/paragraph-3", status := .active, rules := [article52NormP3] },
    { id := "article-52/paragraph-4", status := .active, rules := [article52NormP4] },
    { id := "article-52/paragraph-5", status := .active, rules := [article52NormP5] },
    { id := "article-52/paragraph-6", status := .active, rules := [article52NormP6] },
    { id := "article-52/paragraph-7", status := .active, rules := [article52NormP7] },
    { id := "article-52/paragraph-8", status := .active, rules := [article52NormP8] }
  ]
}

theorem article52Coverage_complete : article52Coverage.complete = true := by decide

theorem article52Coverage_valid : article52Coverage.valid = true := by decide

end RFElectionLaw
