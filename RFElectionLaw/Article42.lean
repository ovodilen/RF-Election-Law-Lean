import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 42 of Federal Law No. 67-FZ.
Source: user-provided consolidated MHTML, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is only a secondary cross-check. The official text of the amendments is not archived in this batch.
The module models provision structure and selected legal propositions; it does not determine facts or legal violations.
-/

def article42NormP1 : Norm := {
  kind := .prohibition,
  who := "Члены инициативной группы по проведению референдума, иные группы участников референдума и законодатель",
  what := "Члены и уполномоченные представители инициативной группы не вправе использовать преимущества должностного или служебного положения для выдвижения и поддержки инициативы референдума либо воздействия на ответ участников референдума.",
  quote := "Члены и уполномоченные представители инициативной группы по проведению референдума не вправе использовать преимущества"
}

def article42NormP2 : Norm := {
  kind := .delegation,
  who := "Члены инициативной группы по проведению референдума, иные группы участников референдума и законодатель",
  what := "Закон может предусмотреть создание и регистрацию иных групп участников референдума после регистрации инициативной группы, определить допущенные общественные объединения и их структурные подразделения с требуемым сроком регистрации не менее шести месяцев, обязан предусмотреть соответствующую возможность для органов политических партий; правила об инициативной группе после регистрации распространяются на такие группы, если закон не устанавливает иное.",
  quote := "Законом могут быть предусмотрены создание после регистрации инициативной группы по проведению референдума иных групп"
}

def article42Coverage : ArticleCoverage := {
  articleNumber := 42,
  expectedProvisionIds := ["article-42/paragraph-1", "article-42/paragraph-2"],
  provisions := [
    { id := "article-42/paragraph-1", status := .active, rules := [article42NormP1] },
    { id := "article-42/paragraph-2", status := .active, rules := [article42NormP2] }
  ]
}

theorem article42Coverage_complete : article42Coverage.complete = true := by decide

theorem article42Coverage_valid : article42Coverage.valid = true := by decide

end RFElectionLaw
