import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverElectionCode
open RFElectionLaw.LegalNorm

/-!
Provisional provision-level formalization of the actual Article 81–90 headings in the supplied Tver Election Code consolidation.
Source bytes: 1316092; SHA-256: 0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747.
The MHTML is a user-supplied copy reported as downloaded over unencrypted HTTP, not an authenticated official TLS capture.
Articles 82, 87 and 87-2 are repealed; Article 87-1 is retained as its own inserted article label.
Article 81 has no article heading in the supplied text; Articles 88–97 are explicitly marked excluded. No missing text is synthesized.
Lean validates the recorded inventory and internal references only; it does not prove statutory interpretation or currency.
-/

def tverArticle82Coverage : ArticleCoverage := {
  articleNumber := 82,
  articleLabel := "82",
  expectedProvisionIds := ["article-82/article-status"],
  provisions := [
    { id := "article-82/article-status", status := .repealed, rules := [] }
  ]
}

theorem tverArticle82Coverage_complete : tverArticle82Coverage.complete = true := by decide
theorem tverArticle82Coverage_valid : tverArticle82Coverage.valid = true := by decide

def tverArticle83Norm1Text : String := "1. Выборы депутатов Законодательного Собрания Тверской области назначаются Законодательным Собранием Тверской области в соответствии со статьей 11 настоящего Кодекса."
def tverArticle83Norm1 : Norm := {
  kind := .procedure,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle83Norm1Text,
  quote := tverArticle83Norm1Text
}

def tverArticle83Norm2Text : String := "Днем избрания Законодательного Собрания Тверской области является день голосования, в результате которого оно было избрано в правомочном составе."
def tverArticle83Norm2 : Norm := {
  kind := .effect,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle83Norm2Text,
  quote := tverArticle83Norm2Text
}

def tverArticle83Norm3Text : String := "2. Решение о назначении выборов депутатов Законодательного Собрания Тверской области должно быть принято не ранее чем за 100 дней и не позднее чем за 90 дней до дня голосования."
def tverArticle83Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle83Norm3Text,
  quote := tverArticle83Norm3Text
}

def tverArticle83Coverage : ArticleCoverage := {
  articleNumber := 83,
  articleLabel := "83",
  expectedProvisionIds := ["article-83/paragraph-1", "article-83/paragraph-1/block-1", "article-83/paragraph-2"],
  provisions := [
    { id := "article-83/paragraph-1", status := .active, rules := [tverArticle83Norm1] },
    { id := "article-83/paragraph-1/block-1", status := .active, rules := [tverArticle83Norm2] },
    { id := "article-83/paragraph-2", status := .active, rules := [tverArticle83Norm3] }
  ]
}

theorem tverArticle83Coverage_complete : tverArticle83Coverage.complete = true := by decide
theorem tverArticle83Coverage_valid : tverArticle83Coverage.valid = true := by decide

def tverArticle84Norm1Text : String := "Подготовку и проведение выборов депутатов Законодательного Собрания Тверской области осуществляют:"
def tverArticle84Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle84Norm1Text,
  quote := tverArticle84Norm1Text
}

def tverArticle84Norm2Text : String := "избирательная комиссия Тверской области;"
def tverArticle84Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle84Norm2Text,
  quote := tverArticle84Norm2Text
}

def tverArticle84Norm3Text : String := "окружные избирательные комиссии по выборам депутатов Законодательного Собрания Тверской области;"
def tverArticle84Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle84Norm3Text,
  quote := tverArticle84Norm3Text
}

def tverArticle84Norm4Text : String := "территориальные избирательные комиссии;"
def tverArticle84Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle84Norm4Text,
  quote := tverArticle84Norm4Text
}

def tverArticle84Norm5Text : String := "участковые избирательные комиссии."
def tverArticle84Norm5 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle84Norm5Text,
  quote := tverArticle84Norm5Text
}

def tverArticle84Coverage : ArticleCoverage := {
  articleNumber := 84,
  articleLabel := "84",
  expectedProvisionIds := ["article-84/body-1", "article-84/body-1/block-1", "article-84/body-1/block-2", "article-84/body-1/block-3", "article-84/body-1/block-4"],
  provisions := [
    { id := "article-84/body-1", status := .active, rules := [tverArticle84Norm1] },
    { id := "article-84/body-1/block-1", status := .active, rules := [tverArticle84Norm2] },
    { id := "article-84/body-1/block-2", status := .active, rules := [tverArticle84Norm3] },
    { id := "article-84/body-1/block-3", status := .active, rules := [tverArticle84Norm4] },
    { id := "article-84/body-1/block-4", status := .active, rules := [tverArticle84Norm5] }
  ]
}

theorem tverArticle84Coverage_complete : tverArticle84Coverage.complete = true := by decide
theorem tverArticle84Coverage_valid : tverArticle84Coverage.valid = true := by decide

def tverArticle85Norm1Text : String := "В соответствии с Уставом Тверской области в Законодательное Собрание Тверской области избирается 40 депутатов, из которых:"
def tverArticle85Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle85Norm1Text,
  quote := tverArticle85Norm1Text
}

def tverArticle85Norm2Text : String := "20 депутатов Законодательного Собрания Тверской области избираются по областному избирательному округу пропорционально числу голосов, поданных за списки кандидатов в депутаты, выдвинутые избирательными объединениями в соответствии с настоящим Кодексом,"
def tverArticle85Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle85Norm2Text,
  quote := tverArticle85Norm2Text
}

def tverArticle85Norm3Text : String := "20 депутатов Законодательного Собрания Тверской области избираются по мажоритарной избирательной системе."
def tverArticle85Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle85Norm3Text,
  quote := tverArticle85Norm3Text
}

def tverArticle85Norm4Text : String := "В соответствии с Уставом Тверской области депутаты Законодательного Собрания Тверской области избираются сроком на 5 лет. (В редакции Закона Тверской области от 05.07.2012 г. N 51-ЗО)"
def tverArticle85Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle85Norm4Text,
  quote := tverArticle85Norm4Text
}

def tverArticle85Coverage : ArticleCoverage := {
  articleNumber := 85,
  articleLabel := "85",
  expectedProvisionIds := ["article-85/body-1", "article-85/body-1/block-1", "article-85/body-1/block-2", "article-85/body-2"],
  provisions := [
    { id := "article-85/body-1", status := .active, rules := [tverArticle85Norm1] },
    { id := "article-85/body-1/block-1", status := .active, rules := [tverArticle85Norm2] },
    { id := "article-85/body-1/block-2", status := .active, rules := [tverArticle85Norm3] },
    { id := "article-85/body-2", status := .active, rules := [tverArticle85Norm4] }
  ]
}

theorem tverArticle85Coverage_complete : tverArticle85Coverage.complete = true := by decide
theorem tverArticle85Coverage_valid : tverArticle85Coverage.valid = true := by decide

def tverArticle86Norm1Text : String := "1. Выдвижение кандидатов (списка кандидатов) в депутаты Законодательного Собрания Тверской области и представление в соответствующую избирательную комиссию документов о выдвижении кандидата (списка кандидатов) осуществляется не ранее чем через 5 дней и не позднее чем через 35 дней после дня официального опубликования решения о назначении выборов - до 18 часов по московскому времени. (В редакции Закона Тверской области от 29.04.2016 № 26-ЗО)"
def tverArticle86Norm1 : Norm := {
  kind := .procedure,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle86Norm1Text,
  quote := tverArticle86Norm1Text
}

def tverArticle86Norm2Text : String := "2. Если к моменту выдвижения кандидата в депутаты Законодательного Собрания Тверской области окружная избирательная комиссия не сформирована, заявление кандидата о согласии баллотироваться и другие документы, указанные в статьях 29 и 32 настоящего Кодекса, представляются в избирательную комиссию Тверской области, которая осуществляет функции окружной избирательной комиссии по работе с представленными документами до ее сформирования. Избирательная комиссия Тверской области передает указанные документы в окружную избирательную комиссию после ее сформирования и назначения ее председателя. (В редакции Закона Тверской области от 18.11.2010 г. N 99-ЗО)"
def tverArticle86Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle86Norm2Text,
  quote := tverArticle86Norm2Text
}

def tverArticle86Norm3Text : String := "3. Депутатом Законодательного Собрания Тверской области может быть избран гражданин Российской Федерации, постоянно проживающий в Российской Федерации, не имеющий гражданства (подданства) иностранного государства либо вида на жительство или иного документа, подтверждающего право на постоянное проживание гражданина Российской Федерации на территории иностранного государства, и обладающий в соответствии с федеральным законом, Уставом и (или) законом Тверской области пассивным избирательным правом. (Дополнен - Закон Тверской области от 12.05.2022 г. № 20-ЗО)"
def tverArticle86Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle86Norm3Text,
  quote := tverArticle86Norm3Text
}

def tverArticle86Coverage : ArticleCoverage := {
  articleNumber := 86,
  articleLabel := "86",
  expectedProvisionIds := ["article-86/paragraph-1", "article-86/paragraph-2", "article-86/paragraph-3"],
  provisions := [
    { id := "article-86/paragraph-1", status := .active, rules := [tverArticle86Norm1] },
    { id := "article-86/paragraph-2", status := .active, rules := [tverArticle86Norm2] },
    { id := "article-86/paragraph-3", status := .active, rules := [tverArticle86Norm3] }
  ]
}

theorem tverArticle86Coverage_complete : tverArticle86Coverage.complete = true := by decide
theorem tverArticle86Coverage_valid : tverArticle86Coverage.valid = true := by decide

def tverArticle87Coverage : ArticleCoverage := {
  articleNumber := 87,
  articleLabel := "87",
  expectedProvisionIds := ["article-87/article-status"],
  provisions := [
    { id := "article-87/article-status", status := .repealed, rules := [] }
  ]
}

theorem tverArticle87Coverage_complete : tverArticle87Coverage.complete = true := by decide
theorem tverArticle87Coverage_valid : tverArticle87Coverage.valid = true := by decide

def tverArticle87_1Norm1Text : String := "1. На выборах депутатов Законодательного Собрания Тверской области после распределения депутатских мандатов между списками кандидатов производится распределение депутатских мандатов внутри каждого списка кандидатов."
def tverArticle87_1Norm1 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm1Text,
  quote := tverArticle87_1Norm1Text
}

def tverArticle87_1Norm2Text : String := "В первую очередь депутатские мандаты из числа мандатов, полученных данным списком кандидатов, переходят к зарегистрированным кандидатам, включенным в общеобластную часть указанного списка кандидатов, в порядке их очередности."
def tverArticle87_1Norm2 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm2Text,
  quote := tverArticle87_1Norm2Text
}

def tverArticle87_1Norm3Text : String := "2. Затем депутатские мандаты, причитающиеся списку кандидатов, распределяются внутри данного списка кандидатов между территориальными группами кандидатов в следующем порядке:"
def tverArticle87_1Norm3 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm3Text,
  quote := tverArticle87_1Norm3Text
}

def tverArticle87_1Norm4Text : String := "1) определяется число голосов избирателей, полученных данным списком кандидатов в каждом из избирательных округов, которым соответствуют территориальные группы кандидатов (далее - голоса избирателей, поданные за территориальные группы кандидатов);"
def tverArticle87_1Norm4 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm4Text,
  quote := tverArticle87_1Norm4Text
}

def tverArticle87_1Norm5Text : String := "2) вычисляется процентная доля числа голосов избирателей, поданных в каждом избирательном округе за каждую из территориальных групп кандидатов соответствующего списка кандидатов, от общего числа голосов избирателей, принявших участие в голосовании в данном избирательном округе;"
def tverArticle87_1Norm5 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm5Text,
  quote := tverArticle87_1Norm5Text
}

def tverArticle87_1Norm6Text : String := "3) территориальные группы кандидатов соответствующего списка кандидатов располагаются в порядке убывания процентной доли, указанной в подпункте 2 настоящего пункта, и получают поочередно по одному депутатскому мандату. При равенстве указанных долей преимущество отдается той территориальной группе кандидатов, за которую было подано большее число голосов избирателей. При равном числе голосов избирателей, поданных за территориальные группы кандидатов, преимущество отдается первой территориальной группе кандидатов по порядку размещения в зарегистрированном списке кандидатов. (В редакции Закона Тверской области от 05.04.2021 г. № 15-ЗО)"
def tverArticle87_1Norm6 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm6Text,
  quote := tverArticle87_1Norm6Text
}

def tverArticle87_1Norm7Text : String := "3. При распределении депутатских мандатов внутри территориальной группы кандидатов между зарегистрированными кандидатами депутатские мандаты передаются зарегистрированным кандидатам, включенным в территориальную группу кандидатов, по порядку их размещения в зарегистрированном списке кандидатов в данной территориальной группе кандидатов."
def tverArticle87_1Norm7 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm7Text,
  quote := tverArticle87_1Norm7Text
}

def tverArticle87_1Norm8Text : String := "4. Если в процессе распределения депутатских мандатов внутри областного списка кандидатов в одной территориальной группе кандидатов или нескольких территориальных группах кандидатов не оказалось нужного числа зарегистрированных кандидатов, оставшиеся нераспределенными депутатские мандаты подлежат дополнительному распределению между территориальными группами кандидатов того же списка кандидатов, в которых имеются зарегистрированные кандидаты, не получившие депутатских мандатов. При этом сохраняется очередность передачи депутатских мандатов, установленная пунктами 2 и 3 настоящей статьи. Если после такого распределения число дополнительно распределяемых депутатских мандатов окажется больше числа территориальных групп кандидатов, которые могут их получить, процедура дополнительного распределения повторяется необходимое число раз."
def tverArticle87_1Norm8 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm8Text,
  quote := tverArticle87_1Norm8Text
}

def tverArticle87_1Norm9Text : String := "4-1. В случае досрочного прекращения полномочий депутата Законодательного Собрания Тверской области, избранного в составе областного списка кандидатов, коллегиальный постоянно действующий руководящий орган политической партии, в составе областного списка кандидатов которой этот депутат был избран, либо коллегиальный постоянно действующий руководящий орган ее регионального отделения или иного структурного подразделения (если это предусмотрено уставом политической партии), в составе списка кандидатов которого этот депутат был избран, вправе предложить для замещения вакантного депутатского мандата кандидатуру зарегистрированного кандидата из того же списка кандидатов, включенных в ту территориальную группу кандидатов (либо общеобластную часть областного списка кандидатов), в которую был включен депутат, чьи полномочия прекращены досрочно. В случае, если в соответствующей территориальной группе кандидатов (в общеобластной части областного списка кандидатов) не осталось зарегистрированных кандидатов или остались только зарегистрированные кандидаты, письменно сообщившие соответственно в коллегиальный постоянно действующий руководящий орган политической партии, ее регионального отделения или иного структурного подразделения о своем отказе от замещения этого вакантного депутатского мандата, указанный орган политической партии, ее регионального отделения или иного структурного подразделения вправе предложить кандидатуру другого зарегистрированного кандидата из иной территориальной группы кандидатов (из общеобластной части областного списка кандидатов). (Дополнен - Закон Тверской области от 29.04.2016 № 26-ЗО)"
def tverArticle87_1Norm9 : Norm := {
  kind := .right,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm9Text,
  quote := tverArticle87_1Norm9Text
}

def tverArticle87_1Norm10Text : String := "4-2. Кандидатура зарегистрированного кандидата для замещения в соответствии с пунктом 41 настоящей статьи вакантного депутатского мандата может быть предложена в течение 14 дней со дня принятия Законодательным Собранием Тверской области решения о досрочном прекращении полномочий депутата. Предложение кандидатуры осуществляется в порядке, предусмотренном уставом политической партии. Избирательная комиссия Тверской области в течение семи рабочих дней со дня поступления предложения кандидатуры передает вакантный депутатский мандат зарегистрированному кандидату, предложенному коллегиальным постоянно действующим руководящим органом политической партии, ее регионального отделения или иного структурного подразделения. О передаче вакантного депутатского мандата избирательная комиссия Тверской области извещает зарегистрированного кандидата, которому передается вакантный депутатский мандат."
def tverArticle87_1Norm10 : Norm := {
  kind := .procedure,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm10Text,
  quote := tverArticle87_1Norm10Text
}

def tverArticle87_1Norm11Text : String := "Зарегистрированный кандидат в пятидневный срок со дня получения извещения представляет в избирательную комиссию Тверской области письменное заявление о согласии на получение депутатского мандата либо письменное заявление об отказе от получения депутатского мандата."
def tverArticle87_1Norm11 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm11Text,
  quote := tverArticle87_1Norm11Text
}

def tverArticle87_1Norm12Text : String := "Если зарегистрированный кандидат исполняет обязанности, несовместимые со статусом депутата, вместе с заявлением о согласии на получение депутатского мандата им представляется также копия приказа (иного документа) об освобождении его от обязанностей, несовместимых со статусом депутата, либо копии документов, удостоверяющих подачу в установленный срок заявления об освобождении от указанных обязанностей."
def tverArticle87_1Norm12 : Norm := {
  kind := .duty,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm12Text,
  quote := tverArticle87_1Norm12Text
}

def tverArticle87_1Norm13Text : String := "Если в установленный срок в избирательную комиссию Тверской области не будут представлены документы, указанные в настоящем пункте, либо от зарегистрированного кандидата поступит заявление об отказе от получения депутатского мандата, вакантный депутатский мандат передается следующему не получившему депутатский мандат зарегистрированному кандидату в порядке, установленном настоящей статьей."
def tverArticle87_1Norm13 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm13Text,
  quote := tverArticle87_1Norm13Text
}

def tverArticle87_1Norm14Text : String := "Избирательная комиссия Тверской области в течение семи рабочих дней после выполнения зарегистрированным кандидатом требований, предусмотренных настоящим пунктом, выдает ему удостоверение об избрании."
def tverArticle87_1Norm14 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm14Text,
  quote := tverArticle87_1Norm14Text
}

def tverArticle87_1Norm15Text : String := "4-3. Зарегистрированный кандидат, включенный в список кандидатов, вправе участвовать в замещении (получении) депутатских мандатов не более двух раз. Первоначальное представление зарегистрированным кандидатом заявления в порядке, предусмотренном пунктами 5 и 6 статьи 651 настоящего Кодекса о непринятии депутатского мандата, не влечет за собой исключение такого зарегистрированного кандидата из областного списка кандидатов. (В редакции Законов Тверской области от 29.04.2016 № 26-ЗО; от 17.04.2017 № 21-ЗО)"
def tverArticle87_1Norm15 : Norm := {
  kind := .right,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm15Text,
  quote := tverArticle87_1Norm15Text
}

def tverArticle87_1Norm16Text : String := "4-4. Если коллегиальный постоянно действующий руководящий орган политической партии либо коллегиальный постоянно действующий руководящий орган ее регионального отделения или иного структурного подразделения (если это предусмотрено уставом политической партии) не реализует право предложить для замещения вакантного депутатского мандата кандидатуру зарегистрированного кандидата в соответствии с пунктами 41 – 43 настоящей статьи, то вакантный депутатский мандат зарегистрированного кандидата передается в порядке, установленном пунктами 5 – 6 настоящей статьи. (Дополнен - Закон Тверской области от 29.04.2016 № 26-ЗО)"
def tverArticle87_1Norm16 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm16Text,
  quote := tverArticle87_1Norm16Text
}

def tverArticle87_1Norm17Text : String := "5. Вакантный депутатский мандат зарегистрированного кандидата, входившего в общеобластную часть областного списка кандидатов, передается следующему в порядке очередности зарегистрированному кандидату из числа зарегистрированных кандидатов, не получивших депутатских мандатов и включенных в общеобластную часть областного списка кандидатов. Если в общеобластной части областного списка кандидатов отсутствуют зарегистрированные кандидаты, не получившие депутатских мандатов, то депутатский мандат подлежит передаче первому в порядке очередности зарегистрированному кандидату из числа зарегистрированных кандидатов, не получивших депутатских мандатов и включенных в территориальную группу кандидатов, не получившую депутатских мандатов, у которой процентная доля, указанная в подпункте 2 пункта 2 настоящей статьи, больше, чем у других территориальных групп кандидатов этого же списка кандидатов. При равенстве указанных долей преимущество отдается той территориальной группе кандидатов, за которую было подано большее число голосов избирателей. При равном числе голосов избирателей, поданных за территориальные группы кандидатов, преимущество отдается территориальной группе кандидатов, определенной руководящим органом политической партии, регионального отделения политической партии, в течение двух дней со дня обращения избирательной комиссии Тверской области. Если в указанный срок в избирательную комиссию Тверской области не поступит соответствующее решение руководящего органа политической партии, регионального отделения политической партии, преимущество отдается первой территориальной группе кандидатов по порядку размещения в зарегистрированном списке кандидатов. Вакантный депутатский мандат передается избирательной комиссией Тверской области в порядке и сроки, установленные пунктом 4-2 настоящей статьи. (В редакции Законов Тверской области от 29.05.2014 г. N 31-ЗО; от 12.05.2022 г. № 20-ЗО)"
def tverArticle87_1Norm17 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm17Text,
  quote := tverArticle87_1Norm17Text
}

def tverArticle87_1Norm18Text : String := "6. Вакантный депутатский мандат зарегистрированного кандидата, входившего в территориальную группу кандидатов, передается первому в порядке очередности зарегистрированному кандидату из той же территориальной группы кандидатов. Если в этой территориальной группе кандидатов отсутствуют зарегистрированные кандидаты, не получившие депутатских мандатов, оказавшийся вакантным депутатский мандат подлежит передаче первому в порядке очередности зарегистрированному кандидату из числа зарегистрированных кандидатов, не получивших депутатских мандатов и включенных в территориальную группу кандидатов, не получившую депутатских мандатов, у которой процентная доля, указанная в подпункте 2 пункта 2 настоящей статьи, больше, чем у других территориальных групп кандидатов этого же списка кандидатов. При равенстве указанных долей преимущество отдается той территориальной группе кандидатов, за которую было подано большее число голосов избирателей. При равном числе голосов избирателей, поданных за территориальные группы кандидатов, преимущество отдается территориальной группе кандидатов, определенной избирательным объединением в течение двух дней со дня обращения избирательной комиссии Тверской области. Если в указанный срок в избирательную комиссию Тверской области не поступит соответствующее решение избирательного объединения, преимущество отдается первой территориальной группе кандидатов по порядку размещения в зарегистрированном списке кандидатов. Вакантный депутатский мандат передается избирательной комиссией Тверской области в порядке и сроки, установленные пунктом 42 настоящей статьи. (В редакции Закона Тверской области от 12.05.2022 г. № 20-ЗО)"
def tverArticle87_1Norm18 : Norm := {
  kind := .other,
  who := "Субъект, указанный в тексте положения",
  what := tverArticle87_1Norm18Text,
  quote := tverArticle87_1Norm18Text
}

def tverArticle87_1Coverage : ArticleCoverage := {
  articleNumber := 87,
  articleLabel := "87-1",
  expectedProvisionIds := ["article-87-1/paragraph-1", "article-87-1/paragraph-1/block-1", "article-87-1/paragraph-2", "article-87-1/paragraph-2/subitem-1", "article-87-1/paragraph-2/subitem-2", "article-87-1/paragraph-2/subitem-3", "article-87-1/paragraph-3", "article-87-1/paragraph-4", "article-87-1/paragraph-4-1", "article-87-1/paragraph-4-2", "article-87-1/paragraph-4-2/block-1", "article-87-1/paragraph-4-2/block-2", "article-87-1/paragraph-4-2/block-3", "article-87-1/paragraph-4-2/block-4", "article-87-1/paragraph-4-3", "article-87-1/paragraph-4-4", "article-87-1/paragraph-5", "article-87-1/paragraph-6"],
  provisions := [
    { id := "article-87-1/paragraph-1", status := .active, rules := [tverArticle87_1Norm1] },
    { id := "article-87-1/paragraph-1/block-1", status := .active, rules := [tverArticle87_1Norm2] },
    { id := "article-87-1/paragraph-2", status := .active, rules := [tverArticle87_1Norm3] },
    { id := "article-87-1/paragraph-2/subitem-1", status := .active, rules := [tverArticle87_1Norm4] },
    { id := "article-87-1/paragraph-2/subitem-2", status := .active, rules := [tverArticle87_1Norm5] },
    { id := "article-87-1/paragraph-2/subitem-3", status := .active, rules := [tverArticle87_1Norm6] },
    { id := "article-87-1/paragraph-3", status := .active, rules := [tverArticle87_1Norm7] },
    { id := "article-87-1/paragraph-4", status := .active, rules := [tverArticle87_1Norm8] },
    { id := "article-87-1/paragraph-4-1", status := .active, rules := [tverArticle87_1Norm9] },
    { id := "article-87-1/paragraph-4-2", status := .active, rules := [tverArticle87_1Norm10] },
    { id := "article-87-1/paragraph-4-2/block-1", status := .active, rules := [tverArticle87_1Norm11] },
    { id := "article-87-1/paragraph-4-2/block-2", status := .active, rules := [tverArticle87_1Norm12] },
    { id := "article-87-1/paragraph-4-2/block-3", status := .active, rules := [tverArticle87_1Norm13] },
    { id := "article-87-1/paragraph-4-2/block-4", status := .active, rules := [tverArticle87_1Norm14] },
    { id := "article-87-1/paragraph-4-3", status := .active, rules := [tverArticle87_1Norm15] },
    { id := "article-87-1/paragraph-4-4", status := .active, rules := [tverArticle87_1Norm16] },
    { id := "article-87-1/paragraph-5", status := .active, rules := [tverArticle87_1Norm17] },
    { id := "article-87-1/paragraph-6", status := .active, rules := [tverArticle87_1Norm18] }
  ]
}

theorem tverArticle87_1Coverage_complete : tverArticle87_1Coverage.complete = true := by decide
theorem tverArticle87_1Coverage_valid : tverArticle87_1Coverage.valid = true := by decide

def tverArticle87_2Coverage : ArticleCoverage := {
  articleNumber := 87,
  articleLabel := "87-2",
  expectedProvisionIds := ["article-87-2/article-status"],
  provisions := [
    { id := "article-87-2/article-status", status := .repealed, rules := [] }
  ]
}

theorem tverArticle87_2Coverage_complete : tverArticle87_2Coverage.complete = true := by decide
theorem tverArticle87_2Coverage_valid : tverArticle87_2Coverage.valid = true := by decide

structure Articles81_90HistoricalStatusReference where
  targetId : String
  status : ProvisionStatus
  quote : String
  deriving Repr

def tverCodeArticles81_90StatusReferences : List Articles81_90HistoricalStatusReference :=
  [
    { targetId := "articles-88-97", status := .excluded, quote := "Статьи 88 - 97. (Исключены -Закон Тверской области от 10.10.2006 г. N 99-ЗО)" }
  ]

theorem tverCodeArticles81_90StatusReferenceCount : tverCodeArticles81_90StatusReferences.length = 1 := by decide

structure TverCodeArticles81_90StructuralHeading where
  articleLabel : String
  sourceBlock : Nat
  text : String
  deriving Repr

def tverCodeArticles81_90StructuralHeadings : List TverCodeArticles81_90StructuralHeading :=
  [
  ]

theorem tverCodeArticles81_90StructuralHeadingCount : tverCodeArticles81_90StructuralHeadings.length = 0 := by decide

def tverCodeArticles81_90Coverage : List ArticleCoverage := [tverArticle82Coverage, tverArticle83Coverage, tverArticle84Coverage, tverArticle85Coverage, tverArticle86Coverage, tverArticle87Coverage, tverArticle87_1Coverage, tverArticle87_2Coverage]

def tverCodeArticles81_90Norms : List Norm := [tverArticle83Norm1, tverArticle83Norm2, tverArticle83Norm3, tverArticle84Norm1, tverArticle84Norm2, tverArticle84Norm3, tverArticle84Norm4, tverArticle84Norm5, tverArticle85Norm1, tverArticle85Norm2, tverArticle85Norm3, tverArticle85Norm4, tverArticle86Norm1, tverArticle86Norm2, tverArticle86Norm3, tverArticle87_1Norm1, tverArticle87_1Norm2, tverArticle87_1Norm3, tverArticle87_1Norm4, tverArticle87_1Norm5, tverArticle87_1Norm6, tverArticle87_1Norm7, tverArticle87_1Norm8, tverArticle87_1Norm9, tverArticle87_1Norm10, tverArticle87_1Norm11, tverArticle87_1Norm12, tverArticle87_1Norm13, tverArticle87_1Norm14, tverArticle87_1Norm15, tverArticle87_1Norm16, tverArticle87_1Norm17, tverArticle87_1Norm18]

theorem tverCodeArticles81_90_article_count : tverCodeArticles81_90Coverage.length = 8 := by decide
theorem tverCodeArticles81_90_provision_count :
    (tverCodeArticles81_90Coverage.flatMap (fun coverage => coverage.provisions)).length = 36 := by decide
theorem tverCodeArticles81_90_active_provision_count :
    ((tverCodeArticles81_90Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .active))).length = 33 := by decide
theorem tverCodeArticles81_90_repealed_provision_count :
    ((tverCodeArticles81_90Coverage.flatMap (fun coverage => coverage.provisions)).filter (fun provision => decide (provision.status = .repealed))).length = 3 := by decide
theorem tverCodeArticles81_90_norm_count : tverCodeArticles81_90Norms.length = 33 := by decide
theorem tverCodeArticles81_90_complete : tverCodeArticles81_90Coverage.all ArticleCoverage.complete = true := by decide
theorem tverCodeArticles81_90_valid : tverCodeArticles81_90Coverage.all ArticleCoverage.valid = true := by decide

end RFElectionLaw.TverElectionCode
