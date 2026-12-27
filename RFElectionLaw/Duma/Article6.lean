import RFElectionLaw.LegalNorm

namespace RFElectionLaw.Duma
open RFElectionLaw.LegalNorm

/-! Provisional text-based formalization of Article 6 of Federal Law No. 20-FZ.
Title: Право выдвижения кандидатов.
Upstream source commit: 9318c2cd4dbd5dfe04d8d6c75c2f41b8845eb194.
Upstream Git blob SHA-1: baa28df216fee02db3d4354144b52a96210e4494.
Edition reported as of 2026-05-02; secondary cross-check only.
The source is a pinned consolidated upstream Git copy; a raw official portal response is not separately archived.
Norm.quote stores the complete operative text parsed from the source; editorial annotations may be excluded.
Actor hints and classifications are provisional. External facts and legal applicability are not inferred.
-/

def dumaArticle6NormP1 : Norm := {
  kind := .permission,
  who := "Граждане Российской Федерации, обладающие пассивным избирательным правом; политические партии; кандидаты",
  what := "1. Граждане Российской Федерации, обладающие пассивным избирательным правом, могут быть выдвинуты кандидатами непосредственно или в составе федеральных списков кандидатов.",
  quote := "1. Граждане Российской Федерации, обладающие пассивным избирательным правом, могут быть выдвинуты кандидатами непосредственно или в составе федеральных списков кандидатов."
}

def dumaArticle6NormP2 : Norm := {
  kind := .procedure,
  who := "Граждане Российской Федерации, обладающие пассивным избирательным правом; политические партии; кандидаты",
  what := "2. Непосредственное выдвижение кандидатов может быть осуществлено путем самовыдвижения, а также путем выдвижения их политическими партиями, имеющими в соответствии с Федеральным законом от 11 июля 2001 года № 95-ФЗ \"О политических партиях\" (далее - Федеральный закон \"О политических партиях\") право принимать участие в выборах, в том числе выдвигать кандидатов, списки кандидатов (далее - политические партии).",
  quote := "2. Непосредственное выдвижение кандидатов может быть осуществлено путем самовыдвижения, а также путем выдвижения их политическими партиями, имеющими в соответствии с Федеральным законом от 11 июля 2001 года № 95-ФЗ \"О политических партиях\" (далее - Федеральный закон \"О политических партиях\") право принимать участие в выборах, в том числе выдвигать кандидатов, списки кандидатов (далее - политические партии)."
}

def dumaArticle6NormP3 : Norm := {
  kind := .procedure,
  who := "Граждане Российской Федерации, обладающие пассивным избирательным правом; политические партии; кандидаты",
  what := "3. Выдвижение кандидатов в составе федеральных списков кандидатов осуществляется политическими партиями.",
  quote := "3. Выдвижение кандидатов в составе федеральных списков кандидатов осуществляется политическими партиями."
}

def dumaArticle6NormP4 : Norm := {
  kind := .other,
  who := "Граждане Российской Федерации, обладающие пассивным избирательным правом; политические партии; кандидаты",
  what := "4. Политическая партия вправе выдвинуть кандидатами, в том числе в составе федерального списка кандидатов, граждан, являющихся членами данной политической партии, а также граждан, не являющихся членами данной или иной политической партии. Политическая партия не вправе выдвинуть кандидатами, в том числе в составе федерального списка кандидатов, граждан, являющихся членами иных политических партий.",
  quote := "4. Политическая партия вправе выдвинуть кандидатами, в том числе в составе федерального списка кандидатов, граждан, являющихся членами данной политической партии, а также граждан, не являющихся членами данной или иной политической партии. Политическая партия не вправе выдвинуть кандидатами, в том числе в составе федерального списка кандидатов, граждан, являющихся членами иных политических партий."
}

def dumaArticle6Coverage : ArticleCoverage := {
  articleNumber := 6,
  expectedProvisionIds := ["article-6/paragraph-1", "article-6/paragraph-2", "article-6/paragraph-3", "article-6/paragraph-4"],
  provisions := [
    { id := "article-6/paragraph-1", status := .active, rules := [dumaArticle6NormP1] },
    { id := "article-6/paragraph-2", status := .active, rules := [dumaArticle6NormP2] },
    { id := "article-6/paragraph-3", status := .active, rules := [dumaArticle6NormP3] },
    { id := "article-6/paragraph-4", status := .active, rules := [dumaArticle6NormP4] }
  ]
}

theorem dumaArticle6Coverage_complete : dumaArticle6Coverage.complete = true := by decide

theorem dumaArticle6Coverage_valid : dumaArticle6Coverage.valid = true := by decide

end RFElectionLaw.Duma
