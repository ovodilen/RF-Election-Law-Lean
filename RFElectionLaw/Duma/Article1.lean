import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 1 of Federal Law No. 20-FZ.
Title: Основные принципы проведения выборов депутатов Государственной Думы Федерального Собрания Российской Федерации.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle1NormBody : Norm := {
  kind := .right,
  who := "Граждане Российской Федерации; участники выборов; лица и органы, обязанные не препятствовать свободному волеизъявлению",
  what := "Депутаты Государственной Думы Федерального Собрания Российской Федерации (далее - депутаты Государственной Думы) избираются гражданами Российской Федерации на основе всеобщего равного и прямого избирательного права при тайном голосовании. Участие гражданина Российской Федерации в выборах является свободным и добровольным. Никто не вправе принуждать гражданина Российской Федерации к участию или неучастию в выборах, а также препятствовать его свободному волеизъявлению.",
  quote := "Депутаты Государственной Думы Федерального Собрания Российской Федерации (далее - депутаты Государственной Думы) избираются гражданами Российской Федерации на основе всеобщего равного и прямого избирательного права при тайном голосовании. Участие гражданина Российской Федерации в выборах является свободным и добровольным. Никто не вправе принуждать гражданина Российской Федерации к участию или неучастию в выборах, а также препятствовать его свободному волеизъявлению."
}

def dumaArticle1Coverage : ArticleCoverage := {
  articleNumber := 1,
  expectedProvisionIds := ["article-1/body"],
  provisions := [
    { id := "article-1/body", status := .active, rules := [dumaArticle1NormBody] }
  ]
}

theorem dumaArticle1Coverage_complete : dumaArticle1Coverage.complete = true := by decide

theorem dumaArticle1Coverage_valid : dumaArticle1Coverage.valid = true := by decide

end RFElectionLaw.Duma
