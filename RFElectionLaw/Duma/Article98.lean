import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 98 of Federal Law No. 20-FZ.
Title: Обжалование решений и действий (бездействия), нарушающих избирательные права граждан. Осуществление избирательными комиссиями контроля за соблюдением избирательных прав граждан.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; full text is stored in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Nested lists within paragraphs remain part of their parent provision.
-/

def dumaArticle98NormP1 : Norm := {
  kind := .duty,
  who := "Избирательные комиссии; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; граждане; политические партии; кандидаты",
  what := "1. Обжалование решений и действий (бездействия), нарушающих избирательные права граждан, осуществляется в порядке и сроки, которые установлены Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\".",
  quote := "1. Обжалование решений и действий (бездействия), нарушающих избирательные права граждан, осуществляется в порядке и сроки, ко"
}

def dumaArticle98NormP2 : Norm := {
  kind := .right,
  who := "Избирательные комиссии; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; граждане; политические партии; кандидаты",
  what := "2. Избирательные комиссии обязаны в пределах своей компетенции рассматривать поступившие к ним в ходе избирательной кампании обращения о нарушениях настоящего Федерального закона, иных федеральных законов в части, регулирующей подготовку и проведение выборов, осуществлять проверки по этим обращениям и давать лицам, направившим обращения, письменные ответы в пятидневный срок, но не позднее дня, предшествующего дню голосования. По обращениям, поступившим в день голосования, ответы даются немедленно, а по обращениям, поступившим после дня голосования, но до установления итогов голосования, результатов выборов депутатов Государственной Думы, - до принятия решения об итогах голосования, о результатах выборов. Если требуется дополнительная проверка фактов, содержащихся в указанных обращениях, решения по ним принимаются не позднее чем в десятидневный срок. Если в обращении указывается на факты нарушения настоящего Федерального закона, иных федеральных законов в части, касающейся подготовки и проведения выборов, политической партией, выдвинувшей федеральный список кандидатов, или кандидатом, представители этой политической партии или кандидат должны быть незамедлительно оповещены о поступлении такого обращения. Указанные лица вправе давать объяснения по существу обращения.",
  quote := "2. Избирательные комиссии обязаны в пределах своей компетенции рассматривать поступившие к ним в ходе избирательной кампании "
}

def dumaArticle98NormP3 : Norm := {
  kind := .right,
  who := "Избирательные комиссии; Центральная избирательная комиссия Российской Федерации; окружные избирательные комиссии; граждане; политические партии; кандидаты",
  what := "3. В случае нарушения политической партией или кандидатом настоящего Федерального закона Центральная избирательная комиссия Российской Федерации, окружная избирательная комиссия в пределах своей компетенции вправе вынести этой политической партии, этому кандидату предупреждение, которое доводится до сведения избирателей через средства массовой информации либо иным способом.",
  quote := "3. В случае нарушения политической партией или кандидатом настоящего Федерального закона Центральная избирательная комиссия Р"
}

def dumaArticle98OrdinaryAppealResponseDeadlineDays : Nat := 5
def dumaArticle98AdditionalVerificationDecisionDeadlineDays : Nat := 10
theorem duma_article98_appeal_response_periods : (dumaArticle98OrdinaryAppealResponseDeadlineDays, dumaArticle98AdditionalVerificationDecisionDeadlineDays) = (5, 10) := by decide

def dumaArticle98Coverage : ArticleCoverage := {
  articleNumber := 98,
  expectedProvisionIds := ["article-98/paragraph-1", "article-98/paragraph-2", "article-98/paragraph-3"],
  provisions := [
    { id := "article-98/paragraph-1", status := .active, rules := [dumaArticle98NormP1] },
    { id := "article-98/paragraph-2", status := .active, rules := [dumaArticle98NormP2] },
    { id := "article-98/paragraph-3", status := .active, rules := [dumaArticle98NormP3] }
  ]
}

theorem dumaArticle98Coverage_complete : dumaArticle98Coverage.complete = true := by decide

theorem dumaArticle98Coverage_valid : dumaArticle98Coverage.valid = true := by decide

end RFElectionLaw.Duma
