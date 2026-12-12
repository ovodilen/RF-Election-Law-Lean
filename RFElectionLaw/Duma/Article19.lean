import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 19 of Federal Law No. 20-FZ.
Title: Система и статус избирательных комиссий по выборам депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle19NormP1 : Norm := {
  kind := .procedure,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные, территориальные и участковые избирательные комиссии; суд",
  what := "1. Подготовку и проведение выборов депутатов Государственной Думы, обеспечение реализации и защиту избирательных прав граждан осуществляют следующие избирательные комиссии, перечисленные в порядке от вышестоящих к нижестоящим:\n\n1) Центральная избирательная комиссия Российской Федерации;\n\n2) избирательные комиссии субъектов Российской Федерации;\n\n3) окружные избирательные комиссии;\n\n4) территориальные избирательные комиссии; (В редакции Федерального закона от 14.03.2022 № 60-ФЗ)\n\n5) участковые избирательные комиссии.",
  quote := "1. Подготовку и проведение выборов депутатов Государственной Думы, обеспечение реализации и защиту избирательных прав граждан"
}

def dumaArticle19NormP2 : Norm := {
  kind := .duty,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные, территориальные и участковые избирательные комиссии; суд",
  what := "2. Решения вышестоящей избирательной комиссии, принятые в пределах ее компетенции, обязательны для нижестоящих избирательных комиссий.",
  quote := "2. Решения вышестоящей избирательной комиссии, принятые в пределах ее компетенции, обязательны для нижестоящих избирательных "
}

def dumaArticle19NormP3 : Norm := {
  kind := .power,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии субъектов Российской Федерации; окружные, территориальные и участковые избирательные комиссии; суд",
  what := "3. Решение избирательной комиссии, противоречащее закону либо принятое с превышением установленной компетенции, подлежит отмене вышестоящей избирательной комиссией или судом. При этом вышестоящая избирательная комиссия вправе принять решение по существу вопроса или направить нижестоящей избирательной комиссии, решение которой было отменено, соответствующие материалы на повторное рассмотрение. В случае, если нижестоящая избирательная комиссия повторно не рассмотрит вопрос, решение по существу данного вопроса вправе принять вышестоящая избирательная комиссия.",
  quote := "3. Решение избирательной комиссии, противоречащее закону либо принятое с превышением установленной компетенции, подлежит отме"
}

def dumaArticle19Coverage : ArticleCoverage := {
  articleNumber := 19,
  expectedProvisionIds := ["article-19/paragraph-1", "article-19/paragraph-2", "article-19/paragraph-3"],
  provisions := [
    { id := "article-19/paragraph-1", status := .active, rules := [dumaArticle19NormP1] },
    { id := "article-19/paragraph-2", status := .active, rules := [dumaArticle19NormP2] },
    { id := "article-19/paragraph-3", status := .active, rules := [dumaArticle19NormP3] }
  ]
}

theorem dumaArticle19Coverage_complete : dumaArticle19Coverage.complete = true := by decide

theorem dumaArticle19Coverage_valid : dumaArticle19Coverage.valid = true := by decide

end RFElectionLaw.Duma
