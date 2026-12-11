import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional typed formalization of Article 34 of Federal Law No. 67-FZ.
Source: user-supplied export, SHA-256 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; obtained over unencrypted HTTP and not TLS-authenticated.
Every separately numbered paragraph and nested lettered subparagraph in the supplied edition is represented.
Repealed provisions remain visible as historical coverage entries and have no active Norm declaration.
-/

def article34NormP1 : Norm := {
  kind := .procedure,
  who := "Кандидат, выдвигающийся в порядке самовыдвижения, и избирательная комиссия",
  what := "Устанавливает самовыдвижение через уведомление комиссии, в которой будет проводиться регистрация, с последующим сбором подписей, кроме предусмотренного законом исключения.",
  quote := "Самовыдвижение кандидатов производится путем уведомления об этом избирательных комиссий"
}

def article34NormP2 : Norm := {
  kind := .delegation,
  who := "Федеральный законодатель",
  what := "Допускает установление федеральным законом дополнительного условия поддержки самовыдвижения — создание группы избирателей с определённым числом участников.",
  quote := "Федеральным законом может быть предусмотрено, что для поддержки самовыдвижения кандидата необходимо также создать группу избирателей с определенным числом участников."
}

def article34Coverage : ArticleCoverage := {
  articleNumber := 34,
  expectedProvisionIds := ["article-34/paragraph-1", "article-34/paragraph-2"],
  provisions := [
    { id := "article-34/paragraph-1", status := .active, rules := [article34NormP1] },
    { id := "article-34/paragraph-2", status := .active, rules := [article34NormP2] }
  ]
}

theorem article34Coverage_complete : article34Coverage.complete = true := by decide

theorem article34Coverage_valid : article34Coverage.valid = true := by decide

end RFElectionLaw
