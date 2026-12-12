import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 18 of Federal Law No. 20-FZ.
Title: Ознакомление избирателей со списками избирателей.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; the full provision text is retained in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle18NormP1 : Norm := {
  kind := .duty,
  who := "Избиратели; участковые и вышестоящие избирательные комиссии; суд",
  what := "1. Списки избирателей представляются участковыми избирательными комиссиями избирателям для ознакомления и дополнительного уточнения за 10 дней до дня голосования, а в предусмотренных частями 4 - 6 статьи 16 настоящего Федерального закона случаях составления списка избирателей позднее этого срока - непосредственно после составления списка избирателей. В случае проведения досрочного голосования список избирателей представляется участковой избирательной комиссией избирателям для ознакомления и дополнительного уточнения за 21 день до дня голосования.",
  quote := "1. Списки избирателей представляются участковыми избирательными комиссиями избирателям для ознакомления и дополнительного уто"
}

def dumaArticle18NormP2 : Norm := {
  kind := .right,
  who := "Избиратели; участковые и вышестоящие избирательные комиссии; суд",
  what := "2. Гражданин Российской Федерации, обладающий активным избирательным правом, вправе обратиться в участковую избирательную комиссию с письменным заявлением о включении его в список избирателей, о любой ошибке или неточности в сведениях о нем, внесенных в список избирателей. В течение 24 часов, а в день голосования в течение двух часов с момента обращения, но не позднее момента окончания голосования участковая избирательная комиссия обязана проверить сообщенные заявителем сведения и представленные документы и либо устранить ошибку или неточность, либо принять решение об отклонении заявления с указанием причин такого отклонения, вручив заверенную копию этого решения заявителю.",
  quote := "2. Гражданин Российской Федерации, обладающий активным избирательным правом, вправе обратиться в участковую избирательную ком"
}

def dumaArticle18NormP3 : Norm := {
  kind := .right,
  who := "Избиратели; участковые и вышестоящие избирательные комиссии; суд",
  what := "3. Решение участковой избирательной комиссии об отклонении заявления, указанного в части 2 настоящей статьи, может быть обжаловано в вышестоящую избирательную комиссию или в суд (по месту нахождения участковой избирательной комиссии), которые обязаны рассмотреть жалобу (заявление) в трехдневный срок, а за три и менее дня до дня голосования и в день голосования - немедленно. В случае, если принято решение об удовлетворении жалобы (заявления), исправление в списке избирателей вносится участковой избирательной комиссией немедленно.",
  quote := "3. Решение участковой избирательной комиссии об отклонении заявления, указанного в части 2 настоящей статьи, может быть обжал"
}

def dumaArticle18NormP4 : Norm := {
  kind := .right,
  who := "Избиратели; участковые и вышестоящие избирательные комиссии; суд",
  what := "4. Каждый гражданин Российской Федерации вправе сообщить в участковую избирательную комиссию об изменении указанных в части 10 статьи 16 настоящего Федерального закона сведений об избирателях, включенных в список избирателей на соответствующем избирательном участке.",
  quote := "4. Каждый гражданин Российской Федерации вправе сообщить в участковую избирательную комиссию об изменении указанных в части 1"
}

def dumaArticle18RegularInspectionLeadDays : Nat := 10
def dumaArticle18EarlyVotingInspectionLeadDays : Nat := 21
def dumaArticle18ReviewDeadlineHours : Nat := 24
def dumaArticle18VotingDayReviewDeadlineHours : Nat := 2
def dumaArticle18ComplaintDecisionDays : Nat := 3
theorem duma_article18_numeric_deadlines : (dumaArticle18RegularInspectionLeadDays, dumaArticle18EarlyVotingInspectionLeadDays, dumaArticle18ReviewDeadlineHours, dumaArticle18VotingDayReviewDeadlineHours, dumaArticle18ComplaintDecisionDays) = (10, 21, 24, 2, 3) := by decide

def dumaArticle18Coverage : ArticleCoverage := {
  articleNumber := 18,
  expectedProvisionIds := ["article-18/paragraph-1", "article-18/paragraph-2", "article-18/paragraph-3", "article-18/paragraph-4"],
  provisions := [
    { id := "article-18/paragraph-1", status := .active, rules := [dumaArticle18NormP1] },
    { id := "article-18/paragraph-2", status := .active, rules := [dumaArticle18NormP2] },
    { id := "article-18/paragraph-3", status := .active, rules := [dumaArticle18NormP3] },
    { id := "article-18/paragraph-4", status := .active, rules := [dumaArticle18NormP4] }
  ]
}

theorem dumaArticle18Coverage_complete : dumaArticle18Coverage.complete = true := by decide

theorem dumaArticle18Coverage_valid : dumaArticle18Coverage.valid = true := by decide

end RFElectionLaw.Duma
