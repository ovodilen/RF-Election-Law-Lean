import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverReferendum

/-
  Structured history of the 43 numbered operations in Tver Oblast Law No. 75-ZO
  of 7 December 2026 amending Law No. 26-ZO on the Tver Oblast referendum.
  Classifications and page references were made by manually reviewing pages 1–14
  of https://infocodex.ru/pdfpub/6900202612100005.pdf.
  The viewed copy was not byte-compared with sources/tver/2026-75-ZO.pdf.
  This module stores operation descriptions and one manually transcribed transition
  clause from page 14; the quotation is not asserted byte-identical to the archived PDF.
  It does not apply the operations to historical MHTML-derived base-law modules.
  The supplied base-law snapshot predates amendment layers identified in the
  preamble to Law No. 75-ZO, including amendments from 2022 and 2023.
-/

inductive Amendment75ZOAction where
  | replaceReference
  | replaceText
  | insertText
  | removeText
  | repeal
  deriving DecidableEq, Repr

structure Amendment75ZOOperation where
  item : Nat
  articleLabel : String
  sourcePages : List Nat
  actions : List Amendment75ZOAction
  summary : String
  deriving Repr

def amendment75ZOOperations : List Amendment75ZOOperation := [
  { item := 1, articleLabel := "1", sourcePages := [1], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 2, articleLabel := "2", sourcePages := [1, 2], actions := [.replaceText, .repeal, .insertText, .replaceReference], summary := "Переработаны определения комплекса для электронного голосования и электронного/дистанционного электронного голосования; одно прежнее определение исключено, добавлено определение электронного бюллетеня, уточнены отсылки." }
  { item := 3, articleLabel := "4", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 4, articleLabel := "7", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 5, articleLabel := "8", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 6, articleLabel := "9", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 7, articleLabel := "11", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 8, articleLabel := "12", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 9, articleLabel := "13", sourcePages := [2], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 10, articleLabel := "14", sourcePages := [3], actions := [.replaceReference], summary := "Уточнены отсылки к Федеральному закону № 67-ФЗ в частях 1 и 7." }
  { item := 11, articleLabel := "14¹", sourcePages := [3], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 12, articleLabel := "15", sourcePages := [3], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 13, articleLabel := "16", sourcePages := [3], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 14, articleLabel := "17", sourcePages := [3], actions := [.replaceReference, .replaceText], summary := "Уточнены отсылки и правило формирования списков участников с использованием государственной системы регистрационного учёта." }
  { item := 15, articleLabel := "19", sourcePages := [3], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 16, articleLabel := "20", sourcePages := [4], actions := [.replaceReference, .insertText], summary := "Уточнены отсылки; добавлены положения о жалобах на решения и действия комиссий и об использовании сведений федерального регистра населения." }
  { item := 17, articleLabel := "22", sourcePages := [4, 5], actions := [.replaceText, .removeText, .repeal, .insertText], summary := "Изменены требования к статусу и назначению наблюдателей, машиночитаемым спискам и сроку представления (с 3 до 7 дней); исключены отдельные положения об иностранных наблюдателях, часть 13 признана утратившей силу." }
  { item := 18, articleLabel := "24", sourcePages := [5], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 19, articleLabel := "25", sourcePages := [5], actions := [.replaceText], summary := "Изменён момент окончания агитации в день голосования — до окончания голосования на территории округа референдума." }
  { item := 20, articleLabel := "26", sourcePages := [5, 6], actions := [.replaceReference, .replaceText], summary := "Уточнены отсылки; «орган исполнительной власти» заменён на «исполнительный орган»." }
  { item := 21, articleLabel := "27", sourcePages := [6], actions := [.replaceText, .replaceReference], summary := "Изменена формулировка «в том числе» на «а также» и уточнены отсылки." }
  { item := 22, articleLabel := "28", sourcePages := [6], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 23, articleLabel := "29", sourcePages := [6], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 24, articleLabel := "30", sourcePages := [6], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 25, articleLabel := "31", sourcePages := [6], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 26, articleLabel := "32", sourcePages := [6], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 27, articleLabel := "34", sourcePages := [6], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 28, articleLabel := "35", sourcePages := [7], actions := [.replaceText], summary := "Переписана часть 5 о счетах бюджетных средств, учёте, отчётности и перечислении средств комиссиям референдума." }
  { item := 29, articleLabel := "37", sourcePages := [7, 8], actions := [.replaceText, .repeal, .insertText], summary := "Изменены источники пожертвований; скорректирована часть 9 (порог с 6 до 50 и исключение второго абзаца); часть 10 изложена заново и добавлена часть 11 о дистанционном открытии специального счёта." }
  { item := 30, articleLabel := "38", sourcePages := [8], actions := [.replaceText, .removeText, .insertText], summary := "Изменены периодичность раскрытия сведений и срок размещения копий финансовых отчётов (пять дней); исключено предложение в части 10." }
  { item := 31, articleLabel := "39", sourcePages := [8], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 32, articleLabel := "40", sourcePages := [8, 9], actions := [.replaceReference, .insertText, .replaceText], summary := "Уточнены отсылки; добавлены положения о технических средствах подсчёта и комплексах электронного голосования." }
  { item := 33, articleLabel := "41", sourcePages := [9, 10], actions := [.replaceText, .insertText], summary := "Изменены количество и обращение с неиспользованными бюллетенями; добавлена норма об электронном бюллетене (часть 15)." }
  { item := 34, articleLabel := "42", sourcePages := [10, 11], actions := [.replaceText, .insertText], summary := "Изменён порядок работы с испорченными бюллетенями; добавлена часть 11⁴ об электронном голосовании с сохранением бумажного голосования." }
  { item := 35, articleLabel := "42.1", sourcePages := [11], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 36, articleLabel := "44", sourcePages := [11], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 37, articleLabel := "45", sourcePages := [11], actions := [.insertText], summary := "Добавлено правило об электронном протоколе участковой комиссии референдума." }
  { item := 38, articleLabel := "46", sourcePages := [11, 12], actions := [.replaceText, .replaceReference], summary := "Изменены правила подсчёта и погашения неиспользованных бюллетеней; уточнены отсылки." }
  { item := 39, articleLabel := "47", sourcePages := [12, 13], actions := [.insertText, .replaceText], summary := "Добавлены электронные сводные таблицы и протоколы, а также бумажный экземпляр электронного протокола." }
  { item := 40, articleLabel := "50", sourcePages := [13], actions := [.removeText], summary := "Исключены слова об иностранных (международных) наблюдателях в части 1." }
  { item := 41, articleLabel := "51", sourcePages := [13], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 42, articleLabel := "53", sourcePages := [14], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
  { item := 43, articleLabel := "54", sourcePages := [14], actions := [.replaceReference], summary := "Уточнена отсылка к Федеральному закону № 67-ФЗ." }
]

def amendment75ZOItemNumbers : List Nat :=
  amendment75ZOOperations.map (fun operation => operation.item)

def amendment75ZOArticleLabels : List String :=
  amendment75ZOOperations.map (fun operation => operation.articleLabel)

def amendment75ZOActionCount : Nat :=
  amendment75ZOOperations.foldl
    (fun total operation => total + operation.actions.length) 0

def amendment75ZOReviewedPages : List Nat :=
  [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]

theorem amendment75ZOReviewedPages_complete :
    amendment75ZOReviewedPages = (List.range 14).map (fun n => n + 1) := by
  decide
def amendment75ZOAllSourcePagesValid : Bool :=
  amendment75ZOOperations.all (fun operation =>
    operation.sourcePages.all (fun page => decide (1 ≤ page ∧ page ≤ 14)))

theorem amendment75ZOOperationCount : amendment75ZOOperations.length = 43 := by
  decide

theorem amendment75ZOItemNumbers_complete :
    amendment75ZOItemNumbers = (List.range 43).map (fun n => n + 1) := by
  decide

theorem amendment75ZOItemNumbers_nodup : amendment75ZOItemNumbers.Nodup := by
  decide

theorem amendment75ZOArticleLabels_exact :
    amendment75ZOArticleLabels = ["1", "2", "4", "7", "8", "9", "11", "12", "13", "14", "14¹", "15", "16", "17", "19", "20", "22", "24", "25", "26", "27", "28", "29", "30", "31", "32", "34", "35", "37", "38", "39", "40", "41", "42", "42.1", "44", "45", "46", "47", "50", "51", "53", "54"] := by
  decide

theorem amendment75ZOActionCount_exact :
    amendment75ZOActionCount = 63 := by
  decide

theorem amendment75ZOAllSourcePagesValid_true :
    amendment75ZOAllSourcePagesValid = true := by
  decide


structure Amendment75ZOTransition where
  baseArticle : String
  baseParts : List String
  applicationAfter : String
  sourcePage : Nat
  viewedCopyUrl : String
  verbatimText : String
  byteIdentityToArchivedPdf : Bool
  deriving Repr

def amendment75ZOTransition : Amendment75ZOTransition := {
  baseArticle := "37"
  baseParts := ["10", "11"]
  applicationAfter := "2028-01-01"
  sourcePage := 14
  viewedCopyUrl := "https://infocodex.ru/pdfpub/6900202612100005.pdf"
  verbatimText := "Положения частей 10 и 11 статьи 37 закона Тверской области от 12.04.2007 № 26-ЗО «О референдуме Тверской области» (в редакции настоящего закона) в части открытия специальных счетов референдума без личного присутствия (дистанционно) применяются к правоотношениям, возникшим в связи с проведением референдумов, назначенных после 1 января 2028 года."
  byteIdentityToArchivedPdf := false
}

theorem amendment75ZOTransitionParts_exact :
    amendment75ZOTransition.baseParts = ["10", "11"] := by
  rfl

theorem amendment75ZOTransitionPage_exact :
    amendment75ZOTransition.sourcePage = 14 := by
  rfl

theorem amendment75ZOTransitionText_exact :
    amendment75ZOTransition.verbatimText = "Положения частей 10 и 11 статьи 37 закона Тверской области от 12.04.2007 № 26-ЗО «О референдуме Тверской области» (в редакции настоящего закона) в части открытия специальных счетов референдума без личного присутствия (дистанционно) применяются к правоотношениям, возникшим в связи с проведением референдумов, назначенных после 1 января 2028 года." := by
  rfl

theorem amendment75ZOTransitionArchivedPdfIdentity_false :
    amendment75ZOTransition.byteIdentityToArchivedPdf = false := by
  rfl

end RFElectionLaw.TverReferendum
