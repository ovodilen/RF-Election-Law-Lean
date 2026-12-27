import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 75 of Federal Law No. 20-FZ.
Title: Возврат средств политическими партиями, их региональными отделениями, кандидатами.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
-/

def dumaArticle75NormP1 : Norm := {
  kind := .prohibition,
  who := "Политические партии; региональные отделения политических партий; кандидаты; жертвователи; кредитные организации; федеральный бюджет",
  what := "1. Политическая партия, выдвинувшая федеральный список кандидатов, ее региональное отделение, кандидат после дня голосования либо после принятия решения об отказе в регистрации федерального списка кандидатов, кандидата, отмене или аннулировании регистрации, изменении избирательного округа в соответствии с частью 7 статьи 40 настоящего Федерального закона и до представления итогового финансового отчета обязаны перечислить неизрасходованные средства, находящиеся на соответствующем специальном избирательном счете, гражданам и (или) юридическим лицам, внесшим добровольные пожертвования либо осуществившим перечисления в соответствующие избирательные фонды, пропорционально вложенным ими средствам (за вычетом расходов на пересылку). Остаток неизрасходованных средств, которые не могут быть возвращены жертвователям в указанном порядке, подлежит перечислению в доход федерального бюджета.",
  quote := "1. Политическая партия, выдвинувшая федеральный список кандидатов, ее региональное отделение, кандидат после дня голосования либо после принятия решения об отказе в регистрации федерального списка кандидатов, кандидата, отмене или аннулировании регистрации, изменении избирательного округа в соответствии с частью 7 статьи 40 настоящего Федерального закона и до представления итогового финансового отчета обязаны перечислить неизрасходованные средства, находящиеся на соответствующем специальном избирательном счете, гражданам и (или) юридическим лицам, внесшим добровольные пожертвования либо осуществившим перечисления в соответствующие избирательные фонды, пропорционально вложенным ими средствам (за вычетом расходов на пересылку). Остаток неизрасходованных средств, которые не могут быть возвращены жертвователям в указанном порядке, подлежит перечислению в доход федерального бюджета."
}

def dumaArticle75NormP2 : Norm := {
  kind := .duty,
  who := "Политические партии; региональные отделения политических партий; кандидаты; жертвователи; кредитные организации; федеральный бюджет",
  what := "2. По истечении 60 дней со дня голосования филиалы публичного акционерного общества \"Сбербанк России\" (иной кредитной организации) обязаны перечислить оставшиеся на специальных избирательных счетах средства в доход федерального бюджета и закрыть эти счета. (В редакции федеральных законов от 09.03.2016 № 66-ФЗ, от 23.05.2025 № 115-ФЗ)",
  quote := "2. По истечении 60 дней со дня голосования филиалы публичного акционерного общества \"Сбербанк России\" (иной кредитной организации) обязаны перечислить оставшиеся на специальных избирательных счетах средства в доход федерального бюджета и закрыть эти счета. (В редакции федеральных законов от 09.03.2016 № 66-ФЗ, от 23.05.2025 № 115-ФЗ)"
}

def dumaArticle75RemainingFundsTransferDeadlineDays : Nat := 60
theorem duma_article75_remaining_funds_transfer_deadline : dumaArticle75RemainingFundsTransferDeadlineDays = 60 := by decide

def dumaArticle75Coverage : ArticleCoverage := {
  articleNumber := 75,
  expectedProvisionIds := ["article-75/paragraph-1", "article-75/paragraph-2"],
  provisions := [
    { id := "article-75/paragraph-1", status := .active, rules := [dumaArticle75NormP1] },
    { id := "article-75/paragraph-2", status := .active, rules := [dumaArticle75NormP2] }
  ]
}

theorem dumaArticle75Coverage_complete : dumaArticle75Coverage.complete = true := by decide

theorem dumaArticle75Coverage_valid : dumaArticle75Coverage.valid = true := by decide

end RFElectionLaw.Duma
