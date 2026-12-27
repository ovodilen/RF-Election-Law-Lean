import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 3 of Federal Law No. 20-FZ.
Title: Избирательная система, применяемая на выборах депутатов Государственной Думы.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle3NormP1 : Norm := {
  kind := .effect,
  who := "Граждане Российской Федерации; избиратели; Государственная Дума; избирательные комиссии",
  what := "1. В соответствии с Конституцией Российской Федерации в Государственную Думу Федерального Собрания Российской Федерации (далее - Государственная Дума) избирается 450 депутатов.",
  quote := "1. В соответствии с Конституцией Российской Федерации в Государственную Думу Федерального Собрания Российской Федерации (далее - Государственная Дума) избирается 450 депутатов."
}

def dumaArticle3NormP2 : Norm := {
  kind := .procedure,
  who := "Граждане Российской Федерации; избиратели; Государственная Дума; избирательные комиссии",
  what := "2. 225 депутатов Государственной Думы избираются по одномандатным избирательным округам (один округ - один депутат), образуемым в соответствии со статьей 12 настоящего Федерального закона.",
  quote := "2. 225 депутатов Государственной Думы избираются по одномандатным избирательным округам (один округ - один депутат), образуемым в соответствии со статьей 12 настоящего Федерального закона."
}

def dumaArticle3NormP3 : Norm := {
  kind := .procedure,
  who := "Граждане Российской Федерации; избиратели; Государственная Дума; избирательные комиссии",
  what := "3. 225 депутатов Государственной Думы избираются по федеральному избирательному округу пропорционально числу голосов избирателей, поданных за федеральные списки кандидатов в депутаты Государственной Думы (далее - федеральные списки кандидатов).",
  quote := "3. 225 депутатов Государственной Думы избираются по федеральному избирательному округу пропорционально числу голосов избирателей, поданных за федеральные списки кандидатов в депутаты Государственной Думы (далее - федеральные списки кандидатов)."
}

def dumaArticle3NormP4 : Norm := {
  kind := .procedure,
  who := "Граждане Российской Федерации; избиратели; Государственная Дума; избирательные комиссии",
  what := "4. Число голосов избирателей, поданных за федеральный список кандидатов, определяется как сумма голосов избирателей, поданных за соответствующий федеральный список кандидатов в каждом субъекте Российской Федерации и за пределами территории Российской Федерации.",
  quote := "4. Число голосов избирателей, поданных за федеральный список кандидатов, определяется как сумма голосов избирателей, поданных за соответствующий федеральный список кандидатов в каждом субъекте Российской Федерации и за пределами территории Российской Федерации."
}

def dumaTotalDeputies : Nat := 450
def dumaSingleMemberDistrictDeputies : Nat := 225
def dumaFederalListDeputies : Nat := 225
theorem duma_seat_allocation_matches_total : dumaSingleMemberDistrictDeputies + dumaFederalListDeputies = dumaTotalDeputies := by decide

def dumaArticle3Coverage : ArticleCoverage := {
  articleNumber := 3,
  expectedProvisionIds := ["article-3/paragraph-1", "article-3/paragraph-2", "article-3/paragraph-3", "article-3/paragraph-4"],
  provisions := [
    { id := "article-3/paragraph-1", status := .active, rules := [dumaArticle3NormP1] },
    { id := "article-3/paragraph-2", status := .active, rules := [dumaArticle3NormP2] },
    { id := "article-3/paragraph-3", status := .active, rules := [dumaArticle3NormP3] },
    { id := "article-3/paragraph-4", status := .active, rules := [dumaArticle3NormP4] }
  ]
}

theorem dumaArticle3Coverage_complete : dumaArticle3Coverage.complete = true := by decide

theorem dumaArticle3Coverage_valid : dumaArticle3Coverage.valid = true := by decide

end RFElectionLaw.Duma
