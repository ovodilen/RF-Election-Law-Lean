import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverReferendum
open RFElectionLaw.LegalNorm

/-!
Provisional provision-level formalization of Articles 51–55 and Appendices 1–2 of Tver Oblast Law No. 26-ZO of 12 April 2007.
Source bytes: 398264; SHA-256: d45821274c72c524c86e27597afa5f79c996fca248ef8c0f4121ad0551688b90.
The source is a user-provided MHTML export with no embedded retrieval origin or TLS-authenticated capture evidence.
The source snapshot predates the separately archived 2026 amendment No. 75-ZO; this module does not claim to represent the consolidated 2026 edition.
The supplied snapshot contains Articles 51–55 and Appendices 1–2; it contains no Articles 56–60.
Appendix 1 is explicitly marked repealed in the supplied snapshot; Appendix 2 is retained as active_or_unspecified source structure.
NormKind and actor annotations are provisional lexical classifications; Lean checks inventory integrity, not legal interpretation or currentness.
-/

def tverReferendumArticle51Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "1. Решение, принятое на референдуме, вступает в силу со дня официального опубликования избирательной комиссией Тверской области результатов референдума.",
  quote := "1. Решение, принятое на референдуме, вступает в силу со дня официального опубликования избирательной комиссией Тверской области результатов референдума."
}

def tverReferendumArticle51Norm2 : Norm := {
  kind := .effect,
  who := "Субъект, указанный в тексте положения",
  what := "2. Решение, принятое на референдуме, является обязательным и не нуждается в дополнительном утверждении.",
  quote := "2. Решение, принятое на референдуме, является обязательным и не нуждается в дополнительном утверждении."
}

def tverReferendumArticle51Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "3. Решение, принятое на референдуме, действует на территории Тверской области.",
  quote := "3. Решение, принятое на референдуме, действует на территории Тверской области."
}

def tverReferendumArticle51Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "4. Решение, принятое на референдуме, подлежит регистрации в Правительстве Тверской области, в порядке, установленном для регистрации законов Тверской области, а также нормативных правовых актов, принимаемых Губернатором Тверской области и Правительством Тверской области. (В редакции Закона Тверской области от 06.10.2011 г. N 59-ЗО)",
  quote := "4. Решение, принятое на референдуме, подлежит регистрации в Правительстве Тверской области, в порядке, установленном для регистрации законов Тверской области, а также нормативных правовых актов, принимаемых Губернатором Тверской области и Правительством Тверской области. (В редакции Закона Тверской области от 06.10.2011 г. N 59-ЗО)"
}

def tverReferendumArticle51Norm5 : Norm := {
  kind := .procedure,
  who := "Субъект, указанный в тексте положения",
  what := "5. Решение, принятое на референдуме, может быть отменено или изменено путем принятия иного решения на референдуме, но не ранее чем через два года после его принятия либо признано недействительным (недействующим) в судебном порядке. В случае принятия на референдуме нормативного правового акта он может быть изменен в порядке, установленном указанным нормативным правовым актом. Если данный порядок не установлен, изменения могут быть также внесены в порядке, предусмотренном для внесения изменений в соответствующий нормативный акт, но не ранее чем через пять лет со дня принятия соответствующего решения на референдуме.",
  quote := "5. Решение, принятое на референдуме, может быть отменено или изменено путем принятия иного решения на референдуме, но не ранее чем через два года после его принятия либо признано недействительным (недействующим) в судебном порядке. В случае принятия на референдуме нормативного правового акта он может быть изменен в порядке, установленном указанным нормативным правовым актом. Если данный порядок не установлен, изменения могут быть также внесены в порядке, предусмотренном для внесения изменений в соответствующий нормативный акт, но не ранее чем через пять лет со дня принятия соответствующего решения на референдуме."
}

def tverReferendumArticle51Norm6 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "6. Отмена судом решения, принятого на референдуме, может быть произведена по основаниям, предусмотренным пунктом 7 статьи 73 Федерального закона.",
  quote := "6. Отмена судом решения, принятого на референдуме, может быть произведена по основаниям, предусмотренным пунктом 7 статьи 73 Федерального закона."
}

def tverReferendumArticle51Norm7 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "7. Если результаты референдума признаны недействительными, избирательная комиссия Тверской области назначает повторное голосование.",
  quote := "7. Если результаты референдума признаны недействительными, избирательная комиссия Тверской области назначает повторное голосование."
}

def tverReferendumArticle51Norm8 : Norm := {
  kind := .duty,
  who := "Субъект, указанный в тексте положения",
  what := "8. Если для реализации решения, принятого на референдуме, дополнительно требуется издание нормативного правового акта, орган государственной власти Тверской области, в чью компетенцию входит данный вопрос, обязан в течение 15 дней со дня вступления в силу решения, принятого на референдуме, определить срок подготовки и (или) принятия данного нормативного правового акта. Указанный срок не может превышать три месяца.",
  quote := "8. Если для реализации решения, принятого на референдуме, дополнительно требуется издание нормативного правового акта, орган государственной власти Тверской области, в чью компетенцию входит данный вопрос, обязан в течение 15 дней со дня вступления в силу решения, принятого на референдуме, определить срок подготовки и (или) принятия данного нормативного правового акта. Указанный срок не может превышать три месяца."
}

def tverReferendumArticle51Norm9 : Norm := {
  kind := .effect,
  who := "Субъект, указанный в тексте положения",
  what := "9. Если после проведения референдума Тверской области по вопросу, находящемуся в совместном ведении Российской Федерации и Тверской области, как субъекта Российской Федерации, вступил в силу федеральный закон по данному вопросу, решение, принятое на референдуме и не соответствующее этому федеральному закону, не применяется.",
  quote := "9. Если после проведения референдума Тверской области по вопросу, находящемуся в совместном ведении Российской Федерации и Тверской области, как субъекта Российской Федерации, вступил в силу федеральный закон по данному вопросу, решение, принятое на референдуме и не соответствующее этому федеральному закону, не применяется."
}

def tverReferendumArticle51Coverage : ArticleCoverage := {
  articleNumber := 51,
  articleLabel := "51",
  expectedProvisionIds := ["article-51/paragraph-1", "article-51/paragraph-2", "article-51/paragraph-3", "article-51/paragraph-4", "article-51/paragraph-5", "article-51/paragraph-6", "article-51/paragraph-7", "article-51/paragraph-8", "article-51/paragraph-9"],
  provisions := [
    { id := "article-51/paragraph-1", status := .active, rules := [tverReferendumArticle51Norm1] },
    { id := "article-51/paragraph-2", status := .active, rules := [tverReferendumArticle51Norm2] },
    { id := "article-51/paragraph-3", status := .active, rules := [tverReferendumArticle51Norm3] },
    { id := "article-51/paragraph-4", status := .active, rules := [tverReferendumArticle51Norm4] },
    { id := "article-51/paragraph-5", status := .active, rules := [tverReferendumArticle51Norm5] },
    { id := "article-51/paragraph-6", status := .active, rules := [tverReferendumArticle51Norm6] },
    { id := "article-51/paragraph-7", status := .active, rules := [tverReferendumArticle51Norm7] },
    { id := "article-51/paragraph-8", status := .active, rules := [tverReferendumArticle51Norm8] },
    { id := "article-51/paragraph-9", status := .active, rules := [tverReferendumArticle51Norm9] }
  ]
}

theorem tverReferendumArticle51Coverage_complete : tverReferendumArticle51Coverage.complete = true := by decide
theorem tverReferendumArticle51Coverage_valid : tverReferendumArticle51Coverage.valid = true := by decide

def tverReferendumArticle52Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "При подготовке и проведении референдума, а также для осуществления иных полномочий комиссий референдума по обеспечению права на участие в референдуме граждан Российской Федерации используется ГАС \"Выборы\" в порядке, предусмотренном федеральными законами. (В редакции Закона Тверской области от 06.11.2019 г. № 65-ЗО)",
  quote := "При подготовке и проведении референдума, а также для осуществления иных полномочий комиссий референдума по обеспечению права на участие в референдуме граждан Российской Федерации используется ГАС \"Выборы\" в порядке, предусмотренном федеральными законами. (В редакции Закона Тверской области от 06.11.2019 г. № 65-ЗО)"
}

def tverReferendumArticle52Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "Федеральным законом может быть предусмотрено использование иных государственных информационных систем при подготовке и проведении референдума, а также для осуществления иных полномочий комиссий референдума по обеспечению права на участие в референдуме граждан Российской Федерации. (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)",
  quote := "Федеральным законом может быть предусмотрено использование иных государственных информационных систем при подготовке и проведении референдума, а также для осуществления иных полномочий комиссий референдума по обеспечению права на участие в референдуме граждан Российской Федерации. (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)"
}

def tverReferendumArticle52Coverage : ArticleCoverage := {
  articleNumber := 52,
  articleLabel := "52",
  expectedProvisionIds := ["article-52/body-1", "article-52/body-2"],
  provisions := [
    { id := "article-52/body-1", status := .active, rules := [tverReferendumArticle52Norm1] },
    { id := "article-52/body-2", status := .active, rules := [tverReferendumArticle52Norm2] }
  ]
}

theorem tverReferendumArticle52Coverage_complete : tverReferendumArticle52Coverage.complete = true := by decide
theorem tverReferendumArticle52Coverage_valid : tverReferendumArticle52Coverage.valid = true := by decide

def tverReferendumArticle53Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "1. Решения и действия (бездействие) органов государственной власти, органов местного самоуправления, общественных объединений и должностных лиц, а также решения и действия (бездействие) комиссий референдума и их должностных лиц, нарушающие право граждан на участие в референдуме, могут быть обжалованы в суд в соответствии со статьями 75-78 Федерального закона",
  quote := "1. Решения и действия (бездействие) органов государственной власти, органов местного самоуправления, общественных объединений и должностных лиц, а также решения и действия (бездействие) комиссий референдума и их должностных лиц, нарушающие право граждан на участие в референдуме, могут быть обжалованы в суд в соответствии со статьями 75-78 Федерального закона"
}

def tverReferendumArticle53Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "2. Решения и действия (бездействие) избирательной комиссии Тверской области обжалуются в Тверской областной суд, решения и действия (бездействие) иных комиссий референдума обжалуются в районные суды.",
  quote := "2. Решения и действия (бездействие) избирательной комиссии Тверской области обжалуются в Тверской областной суд, решения и действия (бездействие) иных комиссий референдума обжалуются в районные суды."
}

def tverReferendumArticle53Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "3. Решения суда обязательны для исполнения соответствующими комиссиями референдума.",
  quote := "3. Решения суда обязательны для исполнения соответствующими комиссиями референдума."
}

def tverReferendumArticle53Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "4. Ответственность за нарушение законодательства Российской Федерации о референдумах устанавливается федеральными законами.",
  quote := "4. Ответственность за нарушение законодательства Российской Федерации о референдумах устанавливается федеральными законами."
}

def tverReferendumArticle53Coverage : ArticleCoverage := {
  articleNumber := 53,
  articleLabel := "53",
  expectedProvisionIds := ["article-53/paragraph-1", "article-53/paragraph-2", "article-53/paragraph-3", "article-53/paragraph-4"],
  provisions := [
    { id := "article-53/paragraph-1", status := .active, rules := [tverReferendumArticle53Norm1] },
    { id := "article-53/paragraph-2", status := .active, rules := [tverReferendumArticle53Norm2] },
    { id := "article-53/paragraph-3", status := .active, rules := [tverReferendumArticle53Norm3] },
    { id := "article-53/paragraph-4", status := .active, rules := [tverReferendumArticle53Norm4] }
  ]
}

theorem tverReferendumArticle53Coverage_complete : tverReferendumArticle53Coverage.complete = true := by decide
theorem tverReferendumArticle53Coverage_valid : tverReferendumArticle53Coverage.valid = true := by decide

def tverReferendumArticle54Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "В соответствии с федеральным законодательством регистрация инициативной группы по проведению референдума, иной группы участников референдума может быть отменена судом по заявлению избирательной комиссии Тверской области не позднее чем за три дня до дня (первого дня) голосования в случаях: (В редакции Закона Тверской области от 25.06.2021 г. № 44-ЗО)",
  quote := "В соответствии с федеральным законодательством регистрация инициативной группы по проведению референдума, иной группы участников референдума может быть отменена судом по заявлению избирательной комиссии Тверской области не позднее чем за три дня до дня (первого дня) голосования в случаях: (В редакции Закона Тверской области от 25.06.2021 г. № 44-ЗО)"
}

def tverReferendumArticle54Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "а) нарушения порядка выдвижения инициативы проведения референдума;",
  quote := "а) нарушения порядка выдвижения инициативы проведения референдума;"
}

def tverReferendumArticle54Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "б) нарушения членами и (или) уполномоченными представителями инициативной группы по проведению референдума, иной группы участников референдума порядка проведения агитации по вопросам референдума и финансирования кампании референдума;",
  quote := "б) нарушения членами и (или) уполномоченными представителями инициативной группы по проведению референдума, иной группы участников референдума порядка проведения агитации по вопросам референдума и финансирования кампании референдума;"
}

def tverReferendumArticle54Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "в) использования членами и (или) уполномоченными представителями инициативной группы по проведению референдума, иной группы участников референдума преимуществ своего должностного или служебного положения;",
  quote := "в) использования членами и (или) уполномоченными представителями инициативной группы по проведению референдума, иной группы участников референдума преимуществ своего должностного или служебного положения;"
}

def tverReferendumArticle54Norm5 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "г) установления факта подкупа участников референдума членами и (или) уполномоченными представителями инициативной группы по проведению референдума, иной группы участников референдума;",
  quote := "г) установления факта подкупа участников референдума членами и (или) уполномоченными представителями инициативной группы по проведению референдума, иной группы участников референдума;"
}

def tverReferendumArticle54Norm6 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "д) наличия иных оснований, установленных Федеральным законом, иным законом.",
  quote := "д) наличия иных оснований, установленных Федеральным законом, иным законом."
}

def tverReferendumArticle54Coverage : ArticleCoverage := {
  articleNumber := 54,
  articleLabel := "54",
  expectedProvisionIds := ["article-54/body-1", "article-54/body-1/subitem-а", "article-54/body-1/subitem-б", "article-54/body-1/subitem-в", "article-54/body-1/subitem-г", "article-54/body-1/subitem-д"],
  provisions := [
    { id := "article-54/body-1", status := .active, rules := [tverReferendumArticle54Norm1] },
    { id := "article-54/body-1/subitem-а", status := .active, rules := [tverReferendumArticle54Norm2] },
    { id := "article-54/body-1/subitem-б", status := .active, rules := [tverReferendumArticle54Norm3] },
    { id := "article-54/body-1/subitem-в", status := .active, rules := [tverReferendumArticle54Norm4] },
    { id := "article-54/body-1/subitem-г", status := .active, rules := [tverReferendumArticle54Norm5] },
    { id := "article-54/body-1/subitem-д", status := .active, rules := [tverReferendumArticle54Norm6] }
  ]
}

theorem tverReferendumArticle54Coverage_complete : tverReferendumArticle54Coverage.complete = true := by decide
theorem tverReferendumArticle54Coverage_valid : tverReferendumArticle54Coverage.valid = true := by decide

def tverReferendumArticle55Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "1. Настоящий закон вступает в силу по истечении десяти дней после дня его официального опубликования и не распространяется на правоотношения, возникшие в связи с проведением референдумов, назначенных до его вступления в силу.",
  quote := "1. Настоящий закон вступает в силу по истечении десяти дней после дня его официального опубликования и не распространяется на правоотношения, возникшие в связи с проведением референдумов, назначенных до его вступления в силу."
}

def tverReferendumArticle55Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "2. Со дня вступления в силу настоящего закона признать утратившими",
  quote := "2. Со дня вступления в силу настоящего закона признать утратившими"
}

def tverReferendumArticle55Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "силу:",
  quote := "силу:"
}

def tverReferendumArticle55Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "1) закон Тверской области от 21.03.1996 N 19 \"О референдуме Тверской области\";",
  quote := "1) закон Тверской области от 21.03.1996 N 19 \"О референдуме Тверской области\";"
}

def tverReferendumArticle55Norm5 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := "2) закон Тверской области от 09.04.2002 N 18-ЗО \"О внесении изменений и дополнений в закон Тверской области от 21.03.1996 N 19 \"Об областном референдуме\".",
  quote := "2) закон Тверской области от 09.04.2002 N 18-ЗО \"О внесении изменений и дополнений в закон Тверской области от 21.03.1996 N 19 \"Об областном референдуме\"."
}

def tverReferendumArticle55Coverage : ArticleCoverage := {
  articleNumber := 55,
  articleLabel := "55",
  expectedProvisionIds := ["article-55/paragraph-1", "article-55/paragraph-2", "article-55/paragraph-2/block-1", "article-55/paragraph-2/item-1", "article-55/paragraph-2/item-2"],
  provisions := [
    { id := "article-55/paragraph-1", status := .active, rules := [tverReferendumArticle55Norm1] },
    { id := "article-55/paragraph-2", status := .active, rules := [tverReferendumArticle55Norm2] },
    { id := "article-55/paragraph-2/block-1", status := .active, rules := [tverReferendumArticle55Norm3] },
    { id := "article-55/paragraph-2/item-1", status := .active, rules := [tverReferendumArticle55Norm4] },
    { id := "article-55/paragraph-2/item-2", status := .active, rules := [tverReferendumArticle55Norm5] }
  ]
}

theorem tverReferendumArticle55Coverage_complete : tverReferendumArticle55Coverage.complete = true := by decide
theorem tverReferendumArticle55Coverage_valid : tverReferendumArticle55Coverage.valid = true := by decide

def tverReferendumArticles51_55RepealedArticleLabels : List String := []
def tverReferendumArticles51_55RepealedArticleEvidence : List String := []

def tverReferendumAppendixLabels : List String := ["Приложение № 1", "Приложение № 2"]
def tverReferendumAppendixTitles : List String := ["ПОДПИСНОЙ ЛИСТ РЕФЕРЕНДУМА", "Контрольные соотношения данных, внесенных в протокол об итогах Голосования (числами обозначены строки протокола, пронумерованные в соответствии со статьей 45 настоящего закона)"]
def tverReferendumAppendixStatuses : List String := ["repealed", "active_or_unspecified"]
def tverReferendumAppendix1Status : String := "repealed"

def tverReferendumArticles51_55Appendices1_2Coverage : List ArticleCoverage := [tverReferendumArticle51Coverage, tverReferendumArticle52Coverage, tverReferendumArticle53Coverage, tverReferendumArticle54Coverage, tverReferendumArticle55Coverage]

def tverReferendumArticles51_55Appendices1_2Norms : List Norm := [tverReferendumArticle51Norm1, tverReferendumArticle51Norm2, tverReferendumArticle51Norm3, tverReferendumArticle51Norm4, tverReferendumArticle51Norm5, tverReferendumArticle51Norm6, tverReferendumArticle51Norm7, tverReferendumArticle51Norm8, tverReferendumArticle51Norm9, tverReferendumArticle52Norm1, tverReferendumArticle52Norm2, tverReferendumArticle53Norm1, tverReferendumArticle53Norm2, tverReferendumArticle53Norm3, tverReferendumArticle53Norm4, tverReferendumArticle54Norm1, tverReferendumArticle54Norm2, tverReferendumArticle54Norm3, tverReferendumArticle54Norm4, tverReferendumArticle54Norm5, tverReferendumArticle54Norm6, tverReferendumArticle55Norm1, tverReferendumArticle55Norm2, tverReferendumArticle55Norm3, tverReferendumArticle55Norm4, tverReferendumArticle55Norm5]

def tverReferendumArticles51_55Appendices1_2SourceBlockIndices : List Nat := [729, 730, 731, 732, 733, 734, 735, 736, 737, 739, 740, 742, 743, 744, 745, 747, 748, 749, 750, 751, 752, 754, 755, 756, 757, 758, 759, 760, 761, 762, 763, 764, 765, 766, 767, 768]

theorem tverReferendumArticles51_55_article_count : tverReferendumArticles51_55Appendices1_2Coverage.length = 5 := by decide
theorem tverReferendumArticles51_55_provision_count : tverReferendumArticles51_55Appendices1_2Norms.length = 26 := by decide
theorem tverReferendumAppendices_count : tverReferendumAppendixLabels.length = 2 := by decide
theorem tverReferendumAppendixStatuses_count : tverReferendumAppendixStatuses.length = 2 := by decide
theorem tverReferendumAppendix1_repealed : tverReferendumAppendix1Status = "repealed" := rfl
theorem tverReferendumArticles51_55Appendices1_2_source_blocks_count : tverReferendumArticles51_55Appendices1_2SourceBlockIndices.length = 36 := by decide
theorem tverReferendumArticles51_55Appendices1_2SourceBlockIndices_nodup : tverReferendumArticles51_55Appendices1_2SourceBlockIndices.Nodup := by decide
theorem tverReferendumArticles51_55Appendices1_2Coverage_complete : tverReferendumArticles51_55Appendices1_2Coverage.all ArticleCoverage.complete = true := by decide
theorem tverReferendumArticles51_55Appendices1_2Coverage_valid : tverReferendumArticles51_55Appendices1_2Coverage.all ArticleCoverage.valid = true := by decide

end RFElectionLaw.TverReferendum
