import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 54 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. Official amendment locators are recorded separately; their official binary publications are not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article54NormP1 : Norm := {
  kind := .right,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Кандидаты, объединения и группы участников референдума вправе беспрепятственно распространять печатные, аудиовизуальные и иные агитационные материалы, включая распространение в Интернете; материалы изготавливаются на территории РФ.",
  quote := "Кандидаты, избирательные объединения, выдвинувшие списки кандидатов"
}

def article54NormP1_1 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Изготовители печатных агитационных материалов обязаны обеспечить участникам равные условия оплаты; сведения о тарифах и условиях публикуются и направляются комиссии не позднее 30 дней от соответствующего юридического события.",
  quote := "Организации, индивидуальные предприниматели, выполняющие работы или оказывающие услуги"
}

def article54NormP2 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Печатные и аудиовизуальные материалы должны содержать обязательные сведения об изготовителе, заказчике, оплате и тираже в составе, определённом пунктом.",
  quote := "Все печатные и аудиовизуальные агитационные материалы должны содержать"
}

def article54NormP3 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Экземпляры или копии материалов, фотографии иных материалов и сведения об их изготовлении представляются в соответствующую комиссию до начала распространения в предусмотренных законом случаях и порядке.",
  quote := "Экземпляры печатных агитационных материалов или их копии"
}

def article54NormP5 : Norm := {
  kind := .prohibition,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Запрещено изготовление материалов у изготовителей, не соблюдающих требования пункта 1.1, по договорам с физическими лицами, не являющимися ИП, без предварительной оплаты из соответствующего фонда либо с нарушением перечисленных требований статей 48 и 54.",
  quote := "Запрещается изготовление печатных агитационных материалов"
}

def article54NormP6 : Norm := {
  kind := .prohibition,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Запрещено распространять материалы, изготовленные с нарушением пункта 5 и/или требований к представлению экземпляров и копий по пункту 3, а также перечисленных требований статьи 48.",
  quote := "Запрещается распространение агитационных материалов"
}

def article54NormP7 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Органы местного самоуправления по предложению комиссии не позднее чем за 30 дней до голосования выделяют специальные места для размещения печатных агитационных материалов и обеспечивают равные условия.",
  quote := "Органы местного самоуправления по предложению соответствующей комиссии"
}

def article54NormP8 : Norm := {
  kind := .permission,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Печатные агитационные материалы могут размещаться в помещениях и на объектах с согласия собственника или владельца и при соблюдении установленных законом запретов и ограничений.",
  quote := "Печатные агитационные материалы могут размещаться"
}

def article54NormP9 : Norm := {
  kind := .duty,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Организации и ИП, оказывающие услуги по подготовке и размещению агитационных материалов, обязаны обеспечить кандидатам и объединениям равные условия и условия оплаты.",
  quote := "Организации, индивидуальные предприниматели, выполняющие работы"
}

def article54NormP10 : Norm := {
  kind := .prohibition,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Запрещено размещать агитационные материалы на памятниках, обелисках, объектах исторической, культурной или архитектурной ценности и иных перечисленных в пункте объектах.",
  quote := "Запрещается размещать агитационные материалы на памятниках"
}

def article54NormP11 : Norm := {
  kind := .effect,
  who := "Кандидаты, избирательные объединения, группы участников референдума, изготовители и распространители агитационных материалов",
  what := "Правила статьи распространяются на изготовление и распространение печатных, аудиовизуальных и иных агитационных материалов, в том числе предназначенных для размещения в информационно-телекоммуникационных сетях.",
  quote := "Положения настоящей статьи применяются к изготовлению и распространению"
}

def article54SpecialAgitationPlacesDeadlineMet (daysBeforeVoting : Nat) : Bool := decide (daysBeforeVoting ≥ 30)
theorem article54_special_place_deadline_is_at_least_thirty_days : article54SpecialAgitationPlacesDeadlineMet 30 = true ∧ article54SpecialAgitationPlacesDeadlineMet 29 = false := by decide

def article54Coverage : ArticleCoverage := {
  articleNumber := 54,
  expectedProvisionIds := ["article-54/paragraph-1", "article-54/paragraph-1.1", "article-54/paragraph-2", "article-54/paragraph-3", "article-54/paragraph-4", "article-54/paragraph-5", "article-54/paragraph-6", "article-54/paragraph-7", "article-54/paragraph-8", "article-54/paragraph-9", "article-54/paragraph-10", "article-54/paragraph-11"],
  provisions := [
    { id := "article-54/paragraph-1", status := .active, rules := [article54NormP1] },
    { id := "article-54/paragraph-1.1", status := .active, rules := [article54NormP1_1] },
    { id := "article-54/paragraph-2", status := .active, rules := [article54NormP2] },
    { id := "article-54/paragraph-3", status := .active, rules := [article54NormP3] },
    { id := "article-54/paragraph-4", status := .repealed, rules := [] },
    { id := "article-54/paragraph-5", status := .active, rules := [article54NormP5] },
    { id := "article-54/paragraph-6", status := .active, rules := [article54NormP6] },
    { id := "article-54/paragraph-7", status := .active, rules := [article54NormP7] },
    { id := "article-54/paragraph-8", status := .active, rules := [article54NormP8] },
    { id := "article-54/paragraph-9", status := .active, rules := [article54NormP9] },
    { id := "article-54/paragraph-10", status := .active, rules := [article54NormP10] },
    { id := "article-54/paragraph-11", status := .active, rules := [article54NormP11] }
  ]
}

theorem article54Coverage_complete : article54Coverage.complete = true := by decide

theorem article54Coverage_valid : article54Coverage.valid = true := by decide

end RFElectionLaw
