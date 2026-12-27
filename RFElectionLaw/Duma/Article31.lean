import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 31 of Federal Law No. 20-FZ.
Title: Полномочия участковой избирательной комиссии.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
The unnumbered chapeau and each direct enumerated item are represented separately.
-/

def dumaArticle31NormChapeau : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "Участковая избирательная комиссия при подготовке и проведении выборов депутатов Государственной Думы:",
  quote := "Участковая избирательная комиссия при подготовке и проведении выборов депутатов Государственной Думы:"
}

def dumaArticle31NormItem1 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "1) информирует избирателей о месте нахождения и номере телефона участковой избирательной комиссии, времени ее работы, а также о дне, времени и месте голосования;",
  quote := "1) информирует избирателей о месте нахождения и номере телефона участковой избирательной комиссии, времени ее работы, а также о дне, времени и месте голосования;"
}

def dumaArticle31NormItem2 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "2) уточняет список избирателей по соответствующему избирательному участку, а в случаях, предусмотренных частями 4 - 7 статьи 16 настоящего Федерального закона, составляет и уточняет указанный список;",
  quote := "2) уточняет список избирателей по соответствующему избирательному участку, а в случаях, предусмотренных частями 4 - 7 статьи 16 настоящего Федерального закона, составляет и уточняет указанный список;"
}

def dumaArticle31NormItem3 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "3) знакомит избирателей со списком избирателей, рассматривает заявления об ошибках и о неточностях в этом списке, вносит в него соответствующие изменения;",
  quote := "3) знакомит избирателей со списком избирателей, рассматривает заявления об ошибках и о неточностях в этом списке, вносит в него соответствующие изменения;"
}

def dumaArticle31NormItem5 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "5) контролирует соблюдение правил размещения предвыборных агитационных материалов на территории избирательного участка;",
  quote := "5) контролирует соблюдение правил размещения предвыборных агитационных материалов на территории избирательного участка;"
}

def dumaArticle31NormItem6 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "6) обеспечивает подготовку и надлежащее оборудование помещения для голосования;",
  quote := "6) обеспечивает подготовку и надлежащее оборудование помещения для голосования;"
}

def dumaArticle31NormItem7 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "7) обеспечивает информирование избирателей о зарегистрированных федеральных списках кандидатов, зарегистрированных кандидатах на основании сведений, полученных от вышестоящей избирательной комиссии;",
  quote := "7) обеспечивает информирование избирателей о зарегистрированных федеральных списках кандидатов, зарегистрированных кандидатах на основании сведений, полученных от вышестоящей избирательной комиссии;"
}

def dumaArticle31NormItem8 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "8) организует на избирательном участке голосование в день голосования, а также досрочное голосование;",
  quote := "8) организует на избирательном участке голосование в день голосования, а также досрочное голосование;"
}

def dumaArticle31NormItem9 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "9) проводит подсчет голосов избирателей, устанавливает итоги голосования на избирательном участке, а также составляет протоколы об итогах голосования и передает их в территориальную избирательную комиссию;",
  quote := "9) проводит подсчет голосов избирателей, устанавливает итоги голосования на избирательном участке, а также составляет протоколы об итогах голосования и передает их в территориальную избирательную комиссию;"
}

def dumaArticle31NormItem10 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "10) рассматривает жалобы (заявления) на нарушения настоящего Федерального закона и принимает по ним мотивированные решения;",
  quote := "10) рассматривает жалобы (заявления) на нарушения настоящего Федерального закона и принимает по ним мотивированные решения;"
}

def dumaArticle31NormItem11 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "11) обеспечивает сохранность и передачу в соответствующую вышестоящую избирательную комиссию документов, связанных с подготовкой и проведением выборов;",
  quote := "11) обеспечивает сохранность и передачу в соответствующую вышестоящую избирательную комиссию документов, связанных с подготовкой и проведением выборов;"
}

def dumaArticle31NormItem12 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "12) обеспечивает на территории избирательного участка использование технических средств подсчета голосов в соответствии с порядком, установленным Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\";",
  quote := "12) обеспечивает на территории избирательного участка использование технических средств подсчета голосов в соответствии с порядком, установленным Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\";"
}

def dumaArticle31NormItem13 : Norm := {
  kind := .power,
  who := "Участковая избирательная комиссия",
  what := "13) осуществляет иные полномочия в соответствии с настоящим Федеральным законом.",
  quote := "13) осуществляет иные полномочия в соответствии с настоящим Федеральным законом."
}

def dumaArticle31Coverage : ArticleCoverage := {
  articleNumber := 31,
  expectedProvisionIds := ["article-31/chapeau", "article-31/item-1", "article-31/item-2", "article-31/item-3", "article-31/item-4", "article-31/item-5", "article-31/item-6", "article-31/item-7", "article-31/item-8", "article-31/item-9", "article-31/item-10", "article-31/item-11", "article-31/item-12", "article-31/item-13"],
  provisions := [
    { id := "article-31/chapeau", status := .active, rules := [dumaArticle31NormChapeau] },
    { id := "article-31/item-1", status := .active, rules := [dumaArticle31NormItem1] },
    { id := "article-31/item-2", status := .active, rules := [dumaArticle31NormItem2] },
    { id := "article-31/item-3", status := .active, rules := [dumaArticle31NormItem3] },
    { id := "article-31/item-4", status := .repealed, rules := [] },
    { id := "article-31/item-5", status := .active, rules := [dumaArticle31NormItem5] },
    { id := "article-31/item-6", status := .active, rules := [dumaArticle31NormItem6] },
    { id := "article-31/item-7", status := .active, rules := [dumaArticle31NormItem7] },
    { id := "article-31/item-8", status := .active, rules := [dumaArticle31NormItem8] },
    { id := "article-31/item-9", status := .active, rules := [dumaArticle31NormItem9] },
    { id := "article-31/item-10", status := .active, rules := [dumaArticle31NormItem10] },
    { id := "article-31/item-11", status := .active, rules := [dumaArticle31NormItem11] },
    { id := "article-31/item-12", status := .active, rules := [dumaArticle31NormItem12] },
    { id := "article-31/item-13", status := .active, rules := [dumaArticle31NormItem13] }
  ]
}

theorem dumaArticle31Coverage_complete : dumaArticle31Coverage.complete = true := by decide

theorem dumaArticle31Coverage_valid : dumaArticle31Coverage.valid = true := by decide

end RFElectionLaw.Duma
