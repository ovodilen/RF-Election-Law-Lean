import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 80.1 of Federal Law No. 20-FZ.
Title: Дни голосования на выборах депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Every Norm quote is a prefix of the corresponding provision; full text is stored in what.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
Inserted decimal-numbered paragraphs are represented as separate structural IDs.
Nested lists within paragraphs remain part of their parent provision.
Article 80.1 is modeled separately from repealed Article 80; articleNumber uses integer base 80 while IDs retain 80.1.
-/

def dumaArticle80_1NormP1 : Norm := {
  kind := .right,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии",
  what := "1. По решению Центральной избирательной комиссии Российской Федерации голосование на выборах депутатов Государственной Думы может проводиться в течение нескольких дней подряд, но не более трех дней. Указанное решение может быть принято не позднее чем в десятидневный срок со дня официального опубликования (публикации) решения о назначении выборов депутатов Государственной Думы и не подлежит пересмотру.",
  quote := "1. По решению Центральной избирательной комиссии Российской Федерации голосование на выборах депутатов Государственной Думы м"
}

def dumaArticle80_1NormP2 : Norm := {
  kind := .prohibition,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии",
  what := "2. В случае принятия решения о проведении голосования в течение нескольких дней подряд предусмотренные настоящим Федеральным законом сроки избирательных действий, осуществляемых до дня голосования или после него, отсчитываются от последнего из указанных дней голосования, если настоящим Федеральным законом не предусмотрено иное. Если определенные действия осуществляются либо могут осуществляться (не могут осуществляться) в день голосования или в предшествующий ему день, такие действия осуществляются либо могут осуществляться (не могут осуществляться) соответственно в любой из указанных дней голосования или в предшествующий им день, если настоящим Федеральным законом не предусмотрено иное.",
  quote := "2. В случае принятия решения о проведении голосования в течение нескольких дней подряд предусмотренные настоящим Федеральным "
}

def dumaArticle80_1NormP3 : Norm := {
  kind := .right,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии",
  what := "3. По решению Центральной избирательной комиссии Российской Федерации в период, определенный в соответствии с частью 1 настоящей статьи, может быть проведено голосование с использованием следующих дополнительных возможностей реализации избирательных прав граждан Российской Федерации: 1) голосование избирателей вне помещения для голосования на территориях и в местах, пригодных к оборудованию для проведения голосования (на придомовых территориях, на территориях общего пользования и в иных местах); 2) голосование групп избирателей, которые проживают (находятся) в населенных пунктах и иных местах, где отсутствуют помещения для голосования и транспортное сообщение с которыми затруднено.",
  quote := "3. По решению Центральной избирательной комиссии Российской Федерации в период, определенный в соответствии с частью 1 настоя"
}

def dumaArticle80_1NormP4 : Norm := {
  kind := .procedure,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии",
  what := "4. Подсчет голосов избирателей начинается сразу после окончания времени голосования в последний день голосования.",
  quote := "4. Подсчет голосов избирателей начинается сразу после окончания времени голосования в последний день голосования."
}

def dumaArticle80_1NormP4_1 : Norm := {
  kind := .effect,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии",
  what := "4 1 . В случае принятия решения о проведении голосования в соответствии с настоящей статьей досрочное голосование, предусмотренное частями 2 1 и 13 статьи 82 настоящего Федерального закона, голосование вне помещения для голосования, предусмотренное частью 18 статьи 83 настоящего Федерального закона, не проводятся. (Дополнение частью - Федеральный закон от 14.03.2022 № 60-ФЗ)",
  quote := "4 1 . В случае принятия решения о проведении голосования в соответствии с настоящей статьей досрочное голосование, предусмотр"
}

def dumaArticle80_1NormP5 : Norm := {
  kind := .effect,
  who := "Центральная избирательная комиссия Российской Федерации; избирательные комиссии; избиратели; участковые избирательные комиссии",
  what := "5. Иные особенности голосования, установления итогов голосования в дни голосования, предусмотренные настоящей статьей, устанавливаются Центральной избирательной комиссией Российской Федерации. (Дополнение статьей - Федеральный закон от 31.07.2020 № 267-ФЗ)",
  quote := "5. Иные особенности голосования, установления итогов голосования в дни голосования, предусмотренные настоящей статьей, устана"
}

def dumaArticle80_1MaximumConsecutiveVotingDays : Nat := 3
def dumaArticle80_1CikDecisionDeadlineDays : Nat := 10
theorem duma_article80_1_multi_day_voting_limits : (dumaArticle80_1MaximumConsecutiveVotingDays, dumaArticle80_1CikDecisionDeadlineDays) = (3, 10) := by decide

def dumaArticle80_1Coverage : ArticleCoverage := {
  articleNumber := 80,
  expectedProvisionIds := ["article-80.1/paragraph-1", "article-80.1/paragraph-2", "article-80.1/paragraph-3", "article-80.1/paragraph-4", "article-80.1/paragraph-4.1", "article-80.1/paragraph-5"],
  provisions := [
    { id := "article-80.1/paragraph-1", status := .active, rules := [dumaArticle80_1NormP1] },
    { id := "article-80.1/paragraph-2", status := .active, rules := [dumaArticle80_1NormP2] },
    { id := "article-80.1/paragraph-3", status := .active, rules := [dumaArticle80_1NormP3] },
    { id := "article-80.1/paragraph-4", status := .active, rules := [dumaArticle80_1NormP4] },
    { id := "article-80.1/paragraph-4.1", status := .active, rules := [dumaArticle80_1NormP4_1] },
    { id := "article-80.1/paragraph-5", status := .active, rules := [dumaArticle80_1NormP5] }
  ]
}

theorem dumaArticle80_1Coverage_complete : dumaArticle80_1Coverage.complete = true := by decide

theorem dumaArticle80_1Coverage_valid : dumaArticle80_1Coverage.valid = true := by decide

end RFElectionLaw.Duma
