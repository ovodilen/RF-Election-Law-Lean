import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverLocalReferendum
open RFElectionLaw.LegalNorm

/-!
Provisional provision-level formalization of Articles 61–64, of Tver Oblast Law No. 70-ZO of 10 December 2018.
Source bytes: 456740; SHA-256: 7146502fb7adf52e6e054607af5b3c4e814f6b512d03c3d4a1fc5d7a020cf9e7.
The source is a user-provided MHTML export with no embedded retrieval origin or TLS-authenticated capture evidence.
The source lists amendments through Law No. 84-ZO of 25 December 2023; this module does not claim to represent the consolidated 2026 edition.
NormKind and actor annotations are provisional lexical classifications; Lean checks inventory integrity, not legal interpretation or currentness.
-/

def tverLocalReferendumArticle61Norm1 : Norm := {
  kind := .effect,
  who := "Субъект, указанный в тексте положения",
  what := "1. Решение, принятое на референдуме, является обязательным к исполнению и не нуждается в дополнительном утверждении какими-либо органами государственной власти, их должностными лицами или органами местного самоуправления.",
  quote := "1. Решение, принятое на референдуме, является обязательным к исполнению и не нуждается в дополнительном утверждении какими-либо органами государственной власти, их должностными лицами или органами местного самоуправления."
}

def tverLocalReferendumArticle61Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "2. Решение, принятое на референдуме, действует на территории соответствующего муниципального образования.",
  quote := "2. Решение, принятое на референдуме, действует на территории соответствующего муниципального образования."
}

def tverLocalReferendumArticle61Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "3. Решение, принятое на референдуме, подлежит регистрации в органе местного самоуправления в порядке, установленном для регистрации нормативных правовых актов муниципального образования.",
  quote := "3. Решение, принятое на референдуме, подлежит регистрации в органе местного самоуправления в порядке, установленном для регистрации нормативных правовых актов муниципального образования."
}

def tverLocalReferendumArticle61Norm4 : Norm := {
  kind := .procedure,
  who := "Субъект, указанный в тексте положения",
  what := "4. Решение, принятое на референдуме, может быть отменено или изменено путем принятия иного решения на референдуме, но не ранее чем через два года после его принятия либо признано недействительным (недействующим) в судебном порядке. В случае принятия на референдуме нормативного правового акта он может быть изменен в порядке, установленном указанным нормативным правовым актом. Если данный порядок не установлен, изменения могут быть также внесены в порядке, предусмотренном для внесения изменений в соответствующий нормативный правовой акт, но не ранее чем через пять лет со дня принятия соответствующего решения на референдуме.",
  quote := "4. Решение, принятое на референдуме, может быть отменено или изменено путем принятия иного решения на референдуме, но не ранее чем через два года после его принятия либо признано недействительным (недействующим) в судебном порядке. В случае принятия на референдуме нормативного правового акта он может быть изменен в порядке, установленном указанным нормативным правовым актом. Если данный порядок не установлен, изменения могут быть также внесены в порядке, предусмотренном для внесения изменений в соответствующий нормативный правовой акт, но не ранее чем через пять лет со дня принятия соответствующего решения на референдуме."
}

def tverLocalReferendumArticle61Norm5 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "5. Если результаты референдума признаны недействительными, организующая референдум комиссия назначает повторное голосование. (В редакции Закона Тверской области от 13.07.2022 г. № 27-ЗО)",
  quote := "5. Если результаты референдума признаны недействительными, организующая референдум комиссия назначает повторное голосование. (В редакции Закона Тверской области от 13.07.2022 г. № 27-ЗО)"
}

def tverLocalReferendumArticle61Norm6 : Norm := {
  kind := .duty,
  who := "Субъект, указанный в тексте положения",
  what := "6. Если для реализации решения, принятого на референдуме, дополнительно требуется издание иного нормативного правового акта, орган местного самоуправления или должностное лицо местного самоуправления, в чью компетенцию входит данный вопрос, обязаны в течение 15 дней со дня вступления в силу решения, принятого на референдуме, определить срок подготовки и (или) принятия данного нормативного правового акта. Указанный срок не может превышать три месяца.",
  quote := "6. Если для реализации решения, принятого на референдуме, дополнительно требуется издание иного нормативного правового акта, орган местного самоуправления или должностное лицо местного самоуправления, в чью компетенцию входит данный вопрос, обязаны в течение 15 дней со дня вступления в силу решения, принятого на референдуме, определить срок подготовки и (или) принятия данного нормативного правового акта. Указанный срок не может превышать три месяца."
}

def tverLocalReferendumArticle61Coverage : ArticleCoverage := {
  articleNumber := 61,
  articleLabel := "61",
  expectedProvisionIds := ["article-61/paragraph-1", "article-61/paragraph-2", "article-61/paragraph-3", "article-61/paragraph-4", "article-61/paragraph-5", "article-61/paragraph-6"],
  provisions := [
    { id := "article-61/paragraph-1", status := .active, rules := [tverLocalReferendumArticle61Norm1] },
    { id := "article-61/paragraph-2", status := .active, rules := [tverLocalReferendumArticle61Norm2] },
    { id := "article-61/paragraph-3", status := .active, rules := [tverLocalReferendumArticle61Norm3] },
    { id := "article-61/paragraph-4", status := .active, rules := [tverLocalReferendumArticle61Norm4] },
    { id := "article-61/paragraph-5", status := .active, rules := [tverLocalReferendumArticle61Norm5] },
    { id := "article-61/paragraph-6", status := .active, rules := [tverLocalReferendumArticle61Norm6] }
  ]
}

theorem tverLocalReferendumArticle61Coverage_complete : tverLocalReferendumArticle61Coverage.complete = true := by decide
theorem tverLocalReferendumArticle61Coverage_valid : tverLocalReferendumArticle61Coverage.valid = true := by decide

def tverLocalReferendumArticle62Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "При подготовке и проведении референдума, в том числе при составлении списков участников референдума, установлении итогов голосования и определении результатов референдума, для оперативного получения, передачи и обработки информации используется ГАС «Выборы» в порядке, установленном Федеральным законом «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», иными федеральными законами. (В редакции Закона Тверской области от 06.11.2019 г. № 63-ЗО)",
  quote := "При подготовке и проведении референдума, в том числе при составлении списков участников референдума, установлении итогов голосования и определении результатов референдума, для оперативного получения, передачи и обработки информации используется ГАС «Выборы» в порядке, установленном Федеральным законом «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», иными федеральными законами. (В редакции Закона Тверской области от 06.11.2019 г. № 63-ЗО)"
}

def tverLocalReferendumArticle62Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "Федеральным законом может быть предусмотрено использование иных государственных информационных систем при подготовке и проведении референдума, а также для осуществления иных полномочий комиссий референдума по обеспечению права на участие в референдуме граждан Российской Федерации. (Дополнен - Закон Тверской области от 25.06.2021 г. № 45-ЗО)",
  quote := "Федеральным законом может быть предусмотрено использование иных государственных информационных систем при подготовке и проведении референдума, а также для осуществления иных полномочий комиссий референдума по обеспечению права на участие в референдуме граждан Российской Федерации. (Дополнен - Закон Тверской области от 25.06.2021 г. № 45-ЗО)"
}

def tverLocalReferendumArticle62Coverage : ArticleCoverage := {
  articleNumber := 62,
  articleLabel := "62",
  expectedProvisionIds := ["article-62/body-1", "article-62/body-2"],
  provisions := [
    { id := "article-62/body-1", status := .active, rules := [tverLocalReferendumArticle62Norm1] },
    { id := "article-62/body-2", status := .active, rules := [tverLocalReferendumArticle62Norm2] }
  ]
}

theorem tverLocalReferendumArticle62Coverage_complete : tverLocalReferendumArticle62Coverage.complete = true := by decide
theorem tverLocalReferendumArticle62Coverage_valid : tverLocalReferendumArticle62Coverage.valid = true := by decide

def tverLocalReferendumArticle63Norm1 : Norm := {
  kind := .procedure,
  who := "Субъект, указанный в тексте положения",
  what := "Обжалование решений и действий (бездействия), нарушающих право на участие в референдуме граждан Российской Федерации, осуществляется в порядке, предусмотренном федеральными законами.",
  quote := "Обжалование решений и действий (бездействия), нарушающих право на участие в референдуме граждан Российской Федерации, осуществляется в порядке, предусмотренном федеральными законами."
}

def tverLocalReferendumArticle63Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "Ответственность за нарушение законодательства Российской Федерации о референдумах устанавливается федеральными законами.",
  quote := "Ответственность за нарушение законодательства Российской Федерации о референдумах устанавливается федеральными законами."
}

def tverLocalReferendumArticle63Coverage : ArticleCoverage := {
  articleNumber := 63,
  articleLabel := "63",
  expectedProvisionIds := ["article-63/body-1", "article-63/body-2"],
  provisions := [
    { id := "article-63/body-1", status := .active, rules := [tverLocalReferendumArticle63Norm1] },
    { id := "article-63/body-2", status := .active, rules := [tverLocalReferendumArticle63Norm2] }
  ]
}

theorem tverLocalReferendumArticle63Coverage_complete : tverLocalReferendumArticle63Coverage.complete = true := by decide
theorem tverLocalReferendumArticle63Coverage_valid : tverLocalReferendumArticle63Coverage.valid = true := by decide

def tverLocalReferendumArticle64Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "1. Настоящий закон вступает в силу по истечении десяти дней после дня его официального опубликования.",
  quote := "1. Настоящий закон вступает в силу по истечении десяти дней после дня его официального опубликования."
}

def tverLocalReferendumArticle64Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "2. Со дня вступления настоящего закона в силу признать утратившими силу:",
  quote := "2. Со дня вступления настоящего закона в силу признать утратившими силу:"
}

def tverLocalReferendumArticle64Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 22.09.1994 № 2 «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 22.09.1994 № 2 «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 09.04.2002 № 19-ЗО «О внесении изменений и дополнений в закон Тверской области от 22.09.1994 № 2 «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 09.04.2002 № 19-ЗО «О внесении изменений и дополнений в закон Тверской области от 22.09.1994 № 2 «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm5 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 07.06.2004 № 33-ЗО «О внесении изменений и дополнений в Закон Тверской области «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 07.06.2004 № 33-ЗО «О внесении изменений и дополнений в Закон Тверской области «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm6 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 17.07.2006 № 81-ЗО «О внесении изменений и дополнений в закон Тверской области «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 17.07.2006 № 81-ЗО «О внесении изменений и дополнений в закон Тверской области «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm7 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 27.09.2007 № 103-ЗО «О внесении изменений в закон Тверской области «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 27.09.2007 № 103-ЗО «О внесении изменений в закон Тверской области «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm8 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 06.10.2011 № 60-ЗО «О внесении изменений в закон Тверской области «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 06.10.2011 № 60-ЗО «О внесении изменений в закон Тверской области «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm9 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 18.02.2015 № 2-ЗО «О внесении изменений в Закон Тверской области «О местных референдумах в Тверской области»;",
  quote := "закон Тверской области от 18.02.2015 № 2-ЗО «О внесении изменений в Закон Тверской области «О местных референдумах в Тверской области»;"
}

def tverLocalReferendumArticle64Norm10 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "закон Тверской области от 02.06.2015 № 41-ЗО «О внесении изменений в статьи 19 и 25 закона Тверской области «О местных референдумах в Тверской области».",
  quote := "закон Тверской области от 02.06.2015 № 41-ЗО «О внесении изменений в статьи 19 и 25 закона Тверской области «О местных референдумах в Тверской области»."
}

def tverLocalReferendumArticle64Coverage : ArticleCoverage := {
  articleNumber := 64,
  articleLabel := "64",
  expectedProvisionIds := ["article-64/paragraph-1", "article-64/paragraph-2", "article-64/paragraph-2/block-1", "article-64/paragraph-2/block-2", "article-64/paragraph-2/block-3", "article-64/paragraph-2/block-4", "article-64/paragraph-2/block-5", "article-64/paragraph-2/block-6", "article-64/paragraph-2/block-7", "article-64/paragraph-2/block-8"],
  provisions := [
    { id := "article-64/paragraph-1", status := .active, rules := [tverLocalReferendumArticle64Norm1] },
    { id := "article-64/paragraph-2", status := .active, rules := [tverLocalReferendumArticle64Norm2] },
    { id := "article-64/paragraph-2/block-1", status := .active, rules := [tverLocalReferendumArticle64Norm3] },
    { id := "article-64/paragraph-2/block-2", status := .active, rules := [tverLocalReferendumArticle64Norm4] },
    { id := "article-64/paragraph-2/block-3", status := .active, rules := [tverLocalReferendumArticle64Norm5] },
    { id := "article-64/paragraph-2/block-4", status := .active, rules := [tverLocalReferendumArticle64Norm6] },
    { id := "article-64/paragraph-2/block-5", status := .active, rules := [tverLocalReferendumArticle64Norm7] },
    { id := "article-64/paragraph-2/block-6", status := .active, rules := [tverLocalReferendumArticle64Norm8] },
    { id := "article-64/paragraph-2/block-7", status := .active, rules := [tverLocalReferendumArticle64Norm9] },
    { id := "article-64/paragraph-2/block-8", status := .active, rules := [tverLocalReferendumArticle64Norm10] }
  ]
}

theorem tverLocalReferendumArticle64Coverage_complete : tverLocalReferendumArticle64Coverage.complete = true := by decide
theorem tverLocalReferendumArticle64Coverage_valid : tverLocalReferendumArticle64Coverage.valid = true := by decide

def tverLocalReferendumArticles61_64 : List ArticleCoverage := [
  tverLocalReferendumArticle61Coverage,
  tverLocalReferendumArticle62Coverage,
  tverLocalReferendumArticle63Coverage,
  tverLocalReferendumArticle64Coverage
]

theorem tverLocalReferendumArticles61_64_valid :
    tverLocalReferendumArticles61_64.all (fun coverage => coverage.valid) = true := by
  decide

def tverLocalReferendumArticles61_64SourceBlockCount : Nat := 22
theorem tverLocalReferendumArticles61_64SourceBlockCount_exact :
    tverLocalReferendumArticles61_64SourceBlockCount = 22 := by rfl

def tverLocalReferendumArticles61_64EndMatterSourceBlockCount : Nat := 16
theorem tverLocalReferendumArticles61_64EndMatterSourceBlockCount_exact :
    tverLocalReferendumArticles61_64EndMatterSourceBlockCount = 16 := by rfl

def tverLocalReferendumArticles61_64CompleteSourceBlockCount : Nat := 42
theorem tverLocalReferendumArticles61_64CompleteSourceBlockCount_exact :
    tverLocalReferendumArticles61_64CompleteSourceBlockCount = 42 := by rfl

end RFElectionLaw.TverLocalReferendum
