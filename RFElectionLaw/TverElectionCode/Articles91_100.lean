import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverElectionCode
open RFElectionLaw.LegalNorm

/-!
Provisional structural formalization of the actual Article 91–100 headings in the supplied Tver Election Code MHTML.
Source bytes: 1316092; SHA-256: 0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747.
The user-supplied MHTML was reported as retrieved over unencrypted HTTP; it is not an authenticated official TLS capture.
Only Articles 98, 99 and 100 have headings in this range. Article 98 is repealed; Articles 91–97 are expressly excluded.
Article 99(1) reflects the 2015 and 2025 amendments; Article 100(3) preserves a source quotation that conflicts with the 2009 amendment and a current consolidated copy.
Lean validates inventory completeness and internal references only; it does not prove statutory interpretation or currency.
-/

def tverArticle99Norm1 : Norm :=
  let text : String := "1. Срок полномочий представительных органов муниципальных образований, депутатов, выборных должностных лиц местного самоуправления устанавливается уставом муниципального образования в соответствии с федеральным законом. (В редакции Законов Тверской области от 28.05.2015 № 39-ЗО; от 01.07.2025 г. № 39-ЗО)"
  {
    kind := .procedure,
    who := "Субъект, указанный в тексте положения",
    what := text,
    quote := text
  }

def tverArticle99Norm2 : Norm :=
  let text : String := "2. Изменение (продление или сокращение) срока полномочий действующих представительных органов муниципальных образований, депутатов и выборных должностных лиц местного самоуправления не допускается, за исключением случаев, установленных статьями 81-1 и 82 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации». Норма об изменении (продлении или сокращении) установленного федеральным законом, законом Тверской области, уставом муниципального образования срока, на который избираются органы местного самоуправления, депутаты, и (или) срока полномочий органа местного самоуправления, депутатов может применяться только к органам и депутатам, избранным на выборах, назначенных после вступления в силу такой нормы. (В редакции Законов Тверской области от 28.05.2015 № 39-ЗО; от 01.07.2025 г. № 39-ЗО)"
  {
    kind := .prohibition,
    who := "Субъект, указанный в тексте положения",
    what := text,
    quote := text
  }

def tverArticle100Norm1 : Norm :=
  let text : String := "Выборы депутатов представительных органов муниципальных образований, выборных должностных лиц местного самоуправления назначаются представительным органом соответствующего муниципального образования в соответствии со статьей 11 настоящего Кодекса. (В редакции Законов Тверской области от 10.10.2006 г. N 99-ЗО; от 01.07.2008 г. N 73-ЗО)"
  {
    kind := .procedure,
    who := "Субъект, указанный в тексте положения",
    what := text,
    quote := text
  }

def tverArticle100Norm2 : Norm :=
  let text : String := "Днем избрания представительного органа муниципального образования является день голосования, в результате которого он был избран в правомочном составе. (В редакции Законов Тверской области от 12.04.2004 г. N 17-ЗО; от 10.10.2006 г. N 99-ЗО)"
  {
    kind := .effect,
    who := "Субъект, указанный в тексте положения",
    what := text,
    quote := text
  }

def tverArticle100Norm3 : Norm :=
  let text : String := "2. Решение о назначении выборов должно быть принято не ранее чем за 90 дней и не позднее чем через 80 дней до дня голосования. (В редакции Законов Тверской области от 10.10.2006 г. N 99-ЗО; от 28.04.2007 г. N 42-ЗО)"
  {
    kind := .duty,
    who := "Субъект, указанный в тексте положения",
    what := text,
    quote := text
  }

def tverArticle100Norm4 : Norm :=
  let text : String := "3. Выборы в органы местного самоуправления вновь образованного муниципального образования должны быть проведены не позднее чем через один год со дня его создания. При этом в период, который начинается за пять месяцев до предусмотренного пунктом 3 статьи 10 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации» и пунктом 2 статьи 11 настоящего Кодекса дня голосования и заканчивается через месяц после указанного дня голосования, такие выборы не могут быть проведены в иной день, кроме указанного дня голосования, и назначаются на указанный день с учетом положений, предусмотренных пунктами 6 – 9 статьи 10 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», пунктами 4 – 7 статьи 11 настоящего Кодекса. (Дополнен - Закон Тверской области от 28.05.2009 г. N 38-ЗО; в редакции Законов Тверской области от 02.06.2020 г. № 36-ЗО; от 11.07.2023 г. № 31-ЗО; от 01.07.2025 г. № 39-ЗО)"
  {
    kind := .duty,
    who := "Субъект, указанный в тексте положения",
    what := text,
    quote := text
  }

def tverArticle98Coverage : ArticleCoverage := {
  articleNumber := 98, articleLabel := "98",
  expectedProvisionIds := ["article-98/article-status"],
  provisions := [{ id := "article-98/article-status", status := .repealed, rules := [] }]
}

theorem tverArticle98Coverage_complete : tverArticle98Coverage.complete = true := by decide
theorem tverArticle98Coverage_valid : tverArticle98Coverage.valid = true := by decide

def tverArticle99Coverage : ArticleCoverage := {
  articleNumber := 99, articleLabel := "99",
  expectedProvisionIds := ["article-99/paragraph-1", "article-99/paragraph-2"],
  provisions := [
    { id := "article-99/paragraph-1", status := .active, rules := [tverArticle99Norm1] },
    { id := "article-99/paragraph-2", status := .active, rules := [tverArticle99Norm2] },
  ]
}

theorem tverArticle99Coverage_complete : tverArticle99Coverage.complete = true := by decide
theorem tverArticle99Coverage_valid : tverArticle99Coverage.valid = true := by decide

def tverArticle100Coverage : ArticleCoverage := {
  articleNumber := 100, articleLabel := "100",
  expectedProvisionIds := ["article-100/body-1", "article-100/body-2", "article-100/paragraph-2", "article-100/paragraph-3"],
  provisions := [
    { id := "article-100/body-1", status := .active, rules := [tverArticle100Norm1] },
    { id := "article-100/body-2", status := .active, rules := [tverArticle100Norm2] },
    { id := "article-100/paragraph-2", status := .active, rules := [tverArticle100Norm3] },
    { id := "article-100/paragraph-3", status := .active, rules := [tverArticle100Norm4] },
  ]
}

theorem tverArticle100Coverage_complete : tverArticle100Coverage.complete = true := by decide
theorem tverArticle100Coverage_valid : tverArticle100Coverage.valid = true := by decide

structure TverCodeAmendmentReconciliation91_100 where
  articleLabel : String
  provisionId : String
  citation : String
  sourceText : String
  formalizedText : String
  comparisonText : String
  status : String
  note : String
  deriving Repr

def tverCodeArticles91_100AmendmentReconciliations : List TverCodeAmendmentReconciliation91_100 := [
  { articleLabel := "100", provisionId := "article-100/paragraph-3", citation := "Закон Тверской области от 28.05.2009 № 38-ЗО", sourceText := tverArticle100Norm4.what, formalizedText := tverArticle100Norm4.quote, comparisonText := "через шесть месяцев со дня его создания", status := "unresolved", note := "MHTML содержит «один год», тогда как Закон № 38-ЗО и сводная редакция ГАРАНТ указывают шесть месяцев; без подтверждённой промежуточной поправки расхождение не устраняется." }
]

def tverCodeArticles91_100Coverage : List ArticleCoverage := [tverArticle98Coverage, tverArticle99Coverage, tverArticle100Coverage]

def tverCodeArticles91_100Norms : List Norm := [tverArticle99Norm1, tverArticle99Norm2, tverArticle100Norm1, tverArticle100Norm2, tverArticle100Norm3, tverArticle100Norm4]

theorem tverCodeArticles91_100_article_count : tverCodeArticles91_100Coverage.length = 3 := by decide
theorem tverCodeArticles91_100_provision_count :
    (tverCodeArticles91_100Coverage.flatMap (fun coverage => coverage.provisions)).length = 7 := by decide
theorem tverCodeArticles91_100_active_provision_count :
    ((tverCodeArticles91_100Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = 6 := by decide
theorem tverCodeArticles91_100_repealed_provision_count :
    ((tverCodeArticles91_100Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = 1 := by decide
theorem tverCodeArticles91_100_norm_count : tverCodeArticles91_100Norms.length = 6 := by decide
theorem tverCodeArticles91_100_complete : tverCodeArticles91_100Coverage.all ArticleCoverage.complete = true := by decide
theorem tverCodeArticles91_100_valid : tverCodeArticles91_100Coverage.all ArticleCoverage.valid = true := by decide
theorem tverCodeArticles91_100_amendment_reconciliation_count : tverCodeArticles91_100AmendmentReconciliations.length = 1 := by decide

end RFElectionLaw.TverElectionCode
