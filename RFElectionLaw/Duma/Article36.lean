import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 36 of Federal Law No. 20-FZ.
Title: Участие политических партий в выборах депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle36NormP1 : Norm := {
  kind := .right,
  who := "Политические партии; федеральный орган исполнительной власти, уполномоченный в сфере регистрации политических партий",
  what := "1. Политические партии участвуют в выборах депутатов Государственной Думы, в том числе выдвигают федеральные списки кандидатов, кандидатов по одномандатным избирательным округам, в соответствии с настоящим Федеральным законом и Федеральным законом \"О политических партиях\". Политическая партия вправе выдвинуть один федеральный список кандидатов и одним списком выдвинуть кандидатов по одномандатным избирательным округам.",
  quote := "1. Политические партии участвуют в выборах депутатов Государственной Думы, в том числе выдвигают федеральные списки кандидато"
}

def dumaArticle36NormP2 : Norm := {
  kind := .duty,
  who := "Политические партии; федеральный орган исполнительной власти, уполномоченный в сфере регистрации политических партий",
  what := "2. Федеральный орган исполнительной власти, уполномоченный на осуществление функций в сфере регистрации политических партий, по состоянию на день официального опубликования (публикации) решения о назначении выборов депутатов Государственной Думы составляет список политических партий, имеющих в соответствии с Федеральным законом \"О политических партиях\" и настоящим Федеральным законом право принимать участие в выборах депутатов Государственной Думы, в том числе выдвигать федеральные списки кандидатов, кандидатов по одномандатным избирательным округам, и не позднее чем через три дня со дня официального опубликования (публикации) данного решения публикует указанный список в общероссийских государственных периодических печатных изданиях и размещает его на своем официальном сайте в сети \"Интернет\". В этот же срок федеральный орган исполнительной власти, уполномоченный на осуществление функций в сфере регистрации политических партий, направляет указанный список в Центральную избирательную комиссию Российской Федерации.",
  quote := "2. Федеральный орган исполнительной власти, уполномоченный на осуществление функций в сфере регистрации политических партий, "
}

def dumaArticle36PartyListPublicationDeadlineDays : Nat := 3
theorem duma_article36_party_list_publication_deadline : dumaArticle36PartyListPublicationDeadlineDays = 3 := by decide

def dumaArticle36Coverage : ArticleCoverage := {
  articleNumber := 36,
  expectedProvisionIds := ["article-36/paragraph-1", "article-36/paragraph-2"],
  provisions := [
    { id := "article-36/paragraph-1", status := .active, rules := [dumaArticle36NormP1] },
    { id := "article-36/paragraph-2", status := .active, rules := [dumaArticle36NormP2] }
  ]
}

theorem dumaArticle36Coverage_complete : dumaArticle36Coverage.complete = true := by decide

theorem dumaArticle36Coverage_valid : dumaArticle36Coverage.valid = true := by decide

end RFElectionLaw.Duma
