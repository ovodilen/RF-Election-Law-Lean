import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverElectionCode
open RFElectionLaw.LegalNorm

/-!
Structural inventory of final Article 111 and Appendices 1–9 of the supplied Tver Election Code MHTML.
Source bytes: 1316092; SHA-256: 0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747.
The user-supplied MHTML was reported as retrieved over unencrypted HTTP; it is not an authenticated official TLS capture.
Article 111 is repealed. The source proceeds to Appendices 1–9 and contains no Article 112–120 headings.
Appendices 1–8 are repealed or excluded; Appendix 9 is retained as a form, not misrepresented as substantive Norm declarations.
Lean validates inventory counts and internal structure only; it does not prove statutory interpretation or legal currency.
-/

def tverArticle111Coverage : ArticleCoverage := {
  articleNumber := 111,
  articleLabel := "111",
  expectedProvisionIds := ["article-111/article-status"],
  provisions := [
    { id := "article-111/article-status", status := .repealed, rules := [] }
  ]
}

theorem tverArticle111Coverage_complete : tverArticle111Coverage.complete = true := by decide
theorem tverArticle111Coverage_valid : tverArticle111Coverage.valid = true := by decide

structure TverCodeAppendixCoverage where
  appendixNumber : Nat
  status : ProvisionStatus
  sourceHeading : String
  title : String
  statusText : String
  sourceBlockIndices : List Nat
  deriving Repr

structure TverCodeAppendixSourceBlock where
  appendixNumber : Nat
  sourceBlockIndex : Nat
  kind : String
  text : String
  deriving Repr

structure TverCodeAppendixFormField where
  fieldId : String
  description : String
  sourceBlockIndices : List Nat
  deriving Repr

structure TverCodeClosingMetadata where
  sourceBlockIndex : Nat
  kind : String
  text : String
  deriving Repr

def tverCodeAppendices1_9 : List TverCodeAppendixCoverage := [
  { appendixNumber := 1, status := .repealed, sourceHeading := "Приложение N 1", title := "ПОДПИСНОЙ ЛИСТ", statusText := "Утратил силу. - Закон Тверской области от 05.07.2012 N 51-ЗО.", sourceBlockIndices := [2360, 2361, 2363, 2365] },
  { appendixNumber := 2, status := .repealed, sourceHeading := "Приложение N 2", title := "ПОДПИСНОЙ ЛИСТ", statusText := "Утратил силу. - Закон Тверской области от 29.05.2014 N 31-ЗО.", sourceBlockIndices := [2368, 2369, 2371, 2373] },
  { appendixNumber := 3, status := .repealed, sourceHeading := "Приложение N 3", title := "ПОДПИСНОЙ ЛИСТ", statusText := "Утратил силу. - Закон Тверской области от 29.05.2014 N 31-ЗО.", sourceBlockIndices := [2376, 2377, 2379, 2381] },
  { appendixNumber := 4, status := .excluded, sourceHeading := "Приложение N 4", title := "ИТОГОВЫЙ ПРОТОКОЛ проверки и подсчета числа подписей избирателей в поддержку выдвижения кандидата в депутаты (на должность)", statusText := "Приложение исключено. - Закон Тверской области от 12.04.2004 N 17-ЗО.", sourceBlockIndices := [2384, 2386, 2387, 2388, 2389, 2391] },
  { appendixNumber := 5, status := .excluded, sourceHeading := "Приложение N 5", title := "СВЕДЕНИЯ О РАЗМЕРЕ И ОБ ИСТОЧНИКАХ ДОХОДОВ, ИМУЩЕСТВЕ, ПРИНАДЛЕЖАЩЕМ КАНДИДАТУ НА ПРАВЕ СОБСТВЕННОСТИ, О ВКЛАДАХ В БАНКАХ, ЦЕННЫХ БУМАГАХ", statusText := "Исключены. - Закон Тверской области от 28.04.2007 N 42-ЗО.", sourceBlockIndices := [2394, 2396, 2397, 2398, 2399, 2401] },
  { appendixNumber := 6, status := .excluded, sourceHeading := "Приложение N 6", title := "Контрольные соотношения данных, внесенных в протокол об итогах голосования (числами обозначены строки протокола, пронумерованные в соответствии со статьей 63 настоящего Кодекса)", statusText := "Приложение N 6 исключено. - Закон Тверской области от 10.10.2006 N 99-ЗО.", sourceBlockIndices := [2404, 2406, 2407, 2408, 2409, 2411] },
  { appendixNumber := 7, status := .repealed, sourceHeading := "Приложение N 7", title := "ПОДПИСНОЙ ЛИСТ", statusText := "Утратил силу. - Закон Тверской области от 05.07.2012 N 51-ЗО.", sourceBlockIndices := [2414, 2415, 2417, 2419] },
  { appendixNumber := 8, status := .repealed, sourceHeading := "Приложение N 8", title := "ПОДПИСНОЙ ЛИСТ", statusText := "Утратил силу. - Закон Тверской области от 29.05.2014 N 31-ЗО.", sourceBlockIndices := [2422, 2423, 2425, 2427] },
  { appendixNumber := 9, status := .active, sourceHeading := "Приложение 9", title := "ЛИСТ ПОДДЕРЖКИ КАНДИДАТА — Выборы Губернатора Тверской области", statusText := "", sourceBlockIndices := [2431, 2432, 2434, 2435, 2436, 2437, 2439, 2441, 2443, 2444, 2446, 2447, 2448, 2449, 2450, 2451, 2452, 2453, 2454, 2455, 2456, 2457, 2458, 2459, 2460, 2461, 2462, 2463, 2464, 2465, 2466, 2467, 2468, 2469, 2471, 2472, 2473, 2474, 2480, 2482, 2483, 2485, 2486] }
]

def tverCodeAppendixSourceBlocks : List TverCodeAppendixSourceBlock := [
  { appendixNumber := 1, sourceBlockIndex := 2360, kind := "heading", text := "Приложение N 1" },
  { appendixNumber := 1, sourceBlockIndex := 2361, kind := "act_reference", text := "к Избирательному кодексу Тверской области" },
  { appendixNumber := 1, sourceBlockIndex := 2363, kind := "form_title", text := "ПОДПИСНОЙ ЛИСТ" },
  { appendixNumber := 1, sourceBlockIndex := 2365, kind := "status", text := "Утратил силу. - Закон Тверской области от 05.07.2012 N 51-ЗО." },
  { appendixNumber := 2, sourceBlockIndex := 2368, kind := "heading", text := "Приложение N 2" },
  { appendixNumber := 2, sourceBlockIndex := 2369, kind := "act_reference", text := "к Избирательному кодексу Тверской области" },
  { appendixNumber := 2, sourceBlockIndex := 2371, kind := "form_title", text := "ПОДПИСНОЙ ЛИСТ" },
  { appendixNumber := 2, sourceBlockIndex := 2373, kind := "status", text := "Утратил силу. - Закон Тверской области от 29.05.2014 N 31-ЗО." },
  { appendixNumber := 3, sourceBlockIndex := 2376, kind := "heading", text := "Приложение N 3" },
  { appendixNumber := 3, sourceBlockIndex := 2377, kind := "act_reference", text := "к Избирательному кодексу Тверской области" },
  { appendixNumber := 3, sourceBlockIndex := 2379, kind := "form_title", text := "ПОДПИСНОЙ ЛИСТ" },
  { appendixNumber := 3, sourceBlockIndex := 2381, kind := "status", text := "Утратил силу. - Закон Тверской области от 29.05.2014 N 31-ЗО." },
  { appendixNumber := 4, sourceBlockIndex := 2384, kind := "heading", text := "Приложение N 4" },
  { appendixNumber := 4, sourceBlockIndex := 2386, kind := "form_title", text := "ИТОГОВЫЙ ПРОТОКОЛ" },
  { appendixNumber := 4, sourceBlockIndex := 2387, kind := "title_continuation", text := "проверки и подсчета числа подписей избирателей" },
  { appendixNumber := 4, sourceBlockIndex := 2388, kind := "title_continuation", text := "в поддержку выдвижения кандидата в депутаты" },
  { appendixNumber := 4, sourceBlockIndex := 2389, kind := "title_continuation", text := "(на должность)" },
  { appendixNumber := 4, sourceBlockIndex := 2391, kind := "status", text := "Приложение исключено. - Закон Тверской области от 12.04.2004 N 17-ЗО." },
  { appendixNumber := 5, sourceBlockIndex := 2394, kind := "heading", text := "Приложение N 5" },
  { appendixNumber := 5, sourceBlockIndex := 2396, kind := "form_title", text := "СВЕДЕНИЯ" },
  { appendixNumber := 5, sourceBlockIndex := 2397, kind := "title_continuation", text := "О РАЗМЕРЕ И ОБ ИСТОЧНИКАХ ДОХОДОВ, ИМУЩЕСТВЕ," },
  { appendixNumber := 5, sourceBlockIndex := 2398, kind := "title_continuation", text := "ПРИНАДЛЕЖАЩЕМ КАНДИДАТУ НА ПРАВЕ СОБСТВЕННОСТИ," },
  { appendixNumber := 5, sourceBlockIndex := 2399, kind := "title_continuation", text := "О ВКЛАДАХ В БАНКАХ, ЦЕННЫХ БУМАГАХ" },
  { appendixNumber := 5, sourceBlockIndex := 2401, kind := "status", text := "Исключены. - Закон Тверской области от 28.04.2007 N 42-ЗО." },
  { appendixNumber := 6, sourceBlockIndex := 2404, kind := "heading", text := "Приложение N 6" },
  { appendixNumber := 6, sourceBlockIndex := 2406, kind := "title", text := "Контрольные соотношения данных, внесенных" },
  { appendixNumber := 6, sourceBlockIndex := 2407, kind := "title_continuation", text := "в протокол об итогах голосования" },
  { appendixNumber := 6, sourceBlockIndex := 2408, kind := "title_continuation", text := "(числами обозначены строки протокола, пронумерованные" },
  { appendixNumber := 6, sourceBlockIndex := 2409, kind := "title_continuation", text := "в соответствии со статьей 63 настоящего Кодекса)" },
  { appendixNumber := 6, sourceBlockIndex := 2411, kind := "status", text := "Приложение N 6 исключено. - Закон Тверской области от 10.10.2006 N 99-ЗО." },
  { appendixNumber := 7, sourceBlockIndex := 2414, kind := "heading", text := "Приложение N 7" },
  { appendixNumber := 7, sourceBlockIndex := 2415, kind := "act_reference", text := "к Избирательному кодексу Тверской области" },
  { appendixNumber := 7, sourceBlockIndex := 2417, kind := "form_title", text := "ПОДПИСНОЙ ЛИСТ" },
  { appendixNumber := 7, sourceBlockIndex := 2419, kind := "status", text := "Утратил силу. - Закон Тверской области от 05.07.2012 N 51-ЗО." },
  { appendixNumber := 8, sourceBlockIndex := 2422, kind := "heading", text := "Приложение N 8" },
  { appendixNumber := 8, sourceBlockIndex := 2423, kind := "act_reference", text := "к Избирательному кодексу Тверской области" },
  { appendixNumber := 8, sourceBlockIndex := 2425, kind := "form_title", text := "ПОДПИСНОЙ ЛИСТ" },
  { appendixNumber := 8, sourceBlockIndex := 2427, kind := "status", text := "Утратил силу. - Закон Тверской области от 29.05.2014 N 31-ЗО." },
  { appendixNumber := 9, sourceBlockIndex := 2431, kind := "heading", text := "Приложение 9" },
  { appendixNumber := 9, sourceBlockIndex := 2432, kind := "act_reference", text := "к Избирательному кодексу Тверской области" },
  { appendixNumber := 9, sourceBlockIndex := 2434, kind := "amendment_note", text := "(Дополнен Закон Тверской области от 05.07.2012 N 51-ЗО;" },
  { appendixNumber := 9, sourceBlockIndex := 2435, kind := "amendment_note", text := "в редакции Законов Тверской области" },
  { appendixNumber := 9, sourceBlockIndex := 2436, kind := "amendment_note", text := "от 24.12.2014 N 107-ЗО; от 28.05.2015 N 39-ЗО;" },
  { appendixNumber := 9, sourceBlockIndex := 2437, kind := "amendment_note", text := "от 05.04.2021 г. № 15-ЗО; от 01.07.2025 г. № 39-ЗО)" },
  { appendixNumber := 9, sourceBlockIndex := 2439, kind := "form_title", text := "ЛИСТ ПОДДЕРЖКИ КАНДИДАТА" },
  { appendixNumber := 9, sourceBlockIndex := 2441, kind := "form_scope", text := "Выборы Губернатора Тверской области" },
  { appendixNumber := 9, sourceBlockIndex := 2443, kind := "field_placeholder", text := "\"___\" ______________________ года" },
  { appendixNumber := 9, sourceBlockIndex := 2444, kind := "field_label", text := "(дата голосования) <*>" },
  { appendixNumber := 9, sourceBlockIndex := 2446, kind := "field_placeholder", text := "Я, ____________________________________________, _____________________," },
  { appendixNumber := 9, sourceBlockIndex := 2447, kind := "field_label", text := "(фамилия, имя, отчество) (дата рождения)" },
  { appendixNumber := 9, sourceBlockIndex := 2448, kind := "field_placeholder", text := "___________________________________________________________________________" },
  { appendixNumber := 9, sourceBlockIndex := 2449, kind := "field_label", text := "(статус лица: депутат представительного органа муниципального" },
  { appendixNumber := 9, sourceBlockIndex := 2450, kind := "field_label", text := "образования с указанием наименования представительного органа," },
  { appendixNumber := 9, sourceBlockIndex := 2451, kind := "field_label", text := "с указанием наименования муниципального образования ," },
  { appendixNumber := 9, sourceBlockIndex := 2452, kind := "field_label", text := "где осуществляют свои полномочия депутат представительного органа" },
  { appendixNumber := 9, sourceBlockIndex := 2453, kind := "field_label", text := "муниципального образования)" },
  { appendixNumber := 9, sourceBlockIndex := 2454, kind := "field_placeholder", text := "поддерживаю выдвижение ____________________________________________________" },
  { appendixNumber := 9, sourceBlockIndex := 2455, kind := "field_placeholder", text := "___________________________________________________________________________" },
  { appendixNumber := 9, sourceBlockIndex := 2456, kind := "field_label", text := "(наименование политической партии, ее регионального отделения)" },
  { appendixNumber := 9, sourceBlockIndex := 2457, kind := "field_label", text := "кандидата на должность Губернатора Тверской области гражданина Российской" },
  { appendixNumber := 9, sourceBlockIndex := 2458, kind := "field_placeholder", text := "Федерации ________________________________________________________________," },
  { appendixNumber := 9, sourceBlockIndex := 2459, kind := "field_label", text := "(фамилия, имя, отчество)" },
  { appendixNumber := 9, sourceBlockIndex := 2460, kind := "field_placeholder", text := "________________, работающего ____________________________________________," },
  { appendixNumber := 9, sourceBlockIndex := 2461, kind := "field_label", text := "(дата рождения) (основное место работы или службы," },
  { appendixNumber := 9, sourceBlockIndex := 2462, kind := "field_label", text := "занимаемая им должность (в случае отсутствия" },
  { appendixNumber := 9, sourceBlockIndex := 2463, kind := "field_label", text := "основного места работы или службы – род занятий)" },
  { appendixNumber := 9, sourceBlockIndex := 2464, kind := "field_placeholder", text := "проживающего _____________________________________________________________." },
  { appendixNumber := 9, sourceBlockIndex := 2465, kind := "field_label", text := "(наименование субъекта Российской Федерации, района, города," },
  { appendixNumber := 9, sourceBlockIndex := 2466, kind := "field_label", text := "иного населенного пункта, где находится место" },
  { appendixNumber := 9, sourceBlockIndex := 2467, kind := "field_label", text := "жительства кандидата)" },
  { appendixNumber := 9, sourceBlockIndex := 2468, kind := "amendment_note", text := "(В редакции Законов Тверской области от 28.05.2015 № 39-ЗО;" },
  { appendixNumber := 9, sourceBlockIndex := 2469, kind := "amendment_note", text := "от 01.07.2025 г. № 39-ЗО)" },
  { appendixNumber := 9, sourceBlockIndex := 2471, kind := "table_column", text := "Фамилия, имя, отчество" },
  { appendixNumber := 9, sourceBlockIndex := 2472, kind := "table_column", text := "Подпись" },
  { appendixNumber := 9, sourceBlockIndex := 2473, kind := "table_column", text := "Дата внесения подписи" },
  { appendixNumber := 9, sourceBlockIndex := 2474, kind := "table_column", text := "Время внесения подписи" },
  { appendixNumber := 9, sourceBlockIndex := 2480, kind := "notarial_endorsement", text := "Удостоверительная надпись нотариуса о засвидетельствовании подлинности подписи" },
  { appendixNumber := 9, sourceBlockIndex := 2482, kind := "note", text := "Примечание. Если у кандидата, данные которого указываются в подписном листе, имелась или имеется судимость, в подписном листе после отчества кандидата указываются сведения о судимости кандидата." },
  { appendixNumber := 9, sourceBlockIndex := 2483, kind := "amendment_note", text := "(В редакции Закона Тверской области от 24.12.2014 № 107-ЗО; от 28.05.2015 № 39-ЗО)" },
  { appendixNumber := 9, sourceBlockIndex := 2485, kind := "separator", text := "--------------------------------" },
  { appendixNumber := 9, sourceBlockIndex := 2486, kind := "footnote", text := "<*> Текст подстрочников, а также примечание и сноска в изготовленном листе поддержки кандидата могут не воспроизводиться." }
]

def tverCodeAppendix9FormFields : List TverCodeAppendixFormField := [
  { fieldId := "voting_date", description := "Дата голосования", sourceBlockIndices := [2443, 2444] },
  { fieldId := "supporter_name_and_birth_date", description := "Фамилия, имя, отчество и дата рождения лица, поддерживающего выдвижение", sourceBlockIndices := [2446, 2447] },
  { fieldId := "supporter_municipal_deputy_status", description := "Статус депутата представительного органа муниципального образования с указанием органа и муниципального образования", sourceBlockIndices := [2448, 2449, 2450, 2451, 2452, 2453] },
  { fieldId := "nominating_party", description := "Наименование политической партии и её регионального отделения", sourceBlockIndices := [2454, 2455, 2456] },
  { fieldId := "candidate_full_name", description := "Фамилия, имя и отчество кандидата на должность Губернатора Тверской области", sourceBlockIndices := [2457, 2458, 2459] },
  { fieldId := "candidate_birth_date_and_work", description := "Дата рождения, основное место работы или службы, должность либо род занятий кандидата", sourceBlockIndices := [2460, 2461, 2462, 2463] },
  { fieldId := "candidate_residence", description := "Место жительства кандидата", sourceBlockIndices := [2464, 2465, 2466, 2467] },
  { fieldId := "signer_full_name", description := "Фамилия, имя и отчество лица, вносящего подпись", sourceBlockIndices := [2471] },
  { fieldId := "signature", description := "Подпись лица", sourceBlockIndices := [2472] },
  { fieldId := "signature_date", description := "Дата внесения подписи", sourceBlockIndices := [2473] },
  { fieldId := "signature_time", description := "Время внесения подписи", sourceBlockIndices := [2474] },
  { fieldId := "notarial_endorsement", description := "Удостоверительная надпись нотариуса о засвидетельствовании подлинности подписи", sourceBlockIndices := [2480] },
  { fieldId := "candidate_conviction_note", description := "Сведения о судимости кандидата, если судимость имелась или имеется", sourceBlockIndices := [2482, 2483] },
  { fieldId := "optional_omission_footnote", description := "Сноска о возможности не воспроизводить подстрочники, примечание и сноску в изготовленном листе поддержки", sourceBlockIndices := [2485, 2486] }
]

def tverCodeClosingMetadata : List TverCodeClosingMetadata := [
  { sourceBlockIndex := 2352, kind := "signatory", text := "Губернатор Тверской области В.И. Платов" },
  { sourceBlockIndex := 2354, kind := "city", text := "Тверь" },
  { sourceBlockIndex := 2355, kind := "enactment_date", text := "7 апреля 2003 г." },
  { sourceBlockIndex := 2356, kind := "law_number", text := "N 20-ЗО" }
]

def tverCodeArticle111AppendicesCoverage : List ArticleCoverage := [tverArticle111Coverage]

def tverCodeArticle111AppendicesPackageSourceBlockIndices : List Nat := [2349, 2352, 2354, 2355, 2356, 2360, 2361, 2363, 2365, 2368, 2369, 2371, 2373, 2376, 2377, 2379, 2381, 2384, 2386, 2387, 2388, 2389, 2391, 2394, 2396, 2397, 2398, 2399, 2401, 2404, 2406, 2407, 2408, 2409, 2411, 2414, 2415, 2417, 2419, 2422, 2423, 2425, 2427, 2431, 2432, 2434, 2435, 2436, 2437, 2439, 2441, 2443, 2444, 2446, 2447, 2448, 2449, 2450, 2451, 2452, 2453, 2454, 2455, 2456, 2457, 2458, 2459, 2460, 2461, 2462, 2463, 2464, 2465, 2466, 2467, 2468, 2469, 2471, 2472, 2473, 2474, 2480, 2482, 2483, 2485, 2486]

theorem tverCodeArticle111Appendices_article_count : tverCodeArticle111AppendicesCoverage.length = 1 := by decide
theorem tverCodeArticle111Appendices_valid : tverCodeArticle111AppendicesCoverage.all ArticleCoverage.valid = true := by decide
theorem tverCodeArticle111Appendices_appendix_count : tverCodeAppendices1_9.length = 9 := by decide
theorem tverCodeArticle111Appendices_active_appendix_count : (tverCodeAppendices1_9.filter (fun a => decide (a.status = .active))).length = 1 := by decide
theorem tverCodeArticle111Appendices_repealed_appendix_count : (tverCodeAppendices1_9.filter (fun a => decide (a.status = .repealed))).length = 5 := by decide
theorem tverCodeArticle111Appendices_excluded_appendix_count : (tverCodeAppendices1_9.filter (fun a => decide (a.status = .excluded))).length = 3 := by decide
theorem tverCodeArticle111Appendices_source_block_count : tverCodeAppendixSourceBlocks.length = 81 := by decide
theorem tverCodeArticle111Appendices_source_block_indices_nodup : tverCodeArticle111AppendicesPackageSourceBlockIndices.Nodup := by decide
theorem tverCodeArticle111Appendices_package_source_block_count : tverCodeArticle111AppendicesPackageSourceBlockIndices.length = 86 := by decide
theorem tverCodeArticle111Appendices_form_field_group_count : tverCodeAppendix9FormFields.length = 14 := by decide
theorem tverCodeArticle111Appendices_closing_metadata_count : tverCodeClosingMetadata.length = 4 := by decide

end RFElectionLaw.TverElectionCode
