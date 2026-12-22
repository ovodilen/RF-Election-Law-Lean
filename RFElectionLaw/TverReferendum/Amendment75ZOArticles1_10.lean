/-!
LEGACY ARCHIVAL MODULE — NOT CURRENT NORMATIVE EVIDENCE.

Retained to preserve pre-policy work only. The contents must not be used as
validated wording, amendment application, or a current consolidated edition
until revalidated from pravo.gov.ru, consultant.ru or garant.ru.
-/

import RFElectionLaw.TverReferendum.Articles1_10

namespace RFElectionLaw.TverReferendum

/-!
Derived revision ledger for Articles 1–10 under Tver Oblast Law No. 75-ZO
of 7 December 2026.

The historical MHTML-derived article package is intentionally unchanged.
This ledger records exact before/after provision text for operations 2–6.
Operation 1 is held because its quoted old phrase does not occur literally
in Article 1 of the base snapshot. This is not a consolidated-current-law
module: the base MHTML origin is unauthenticated and the archived 75-ZO PDF
was retrieved over HTTP without TLS authentication.
-/ 

inductive TverReferendum75ZORevisionStatus where
  | replaced
  | repealed
  | inserted
  | sourceMismatch
  deriving BEq, DecidableEq, Repr

structure TverReferendum75ZORevision where
  operationItem : Nat
  articleLabel : String
  provisionId : String
  sourcePages : List Nat
  beforeText : Option String
  afterText : Option String
  status : TverReferendum75ZORevisionStatus
  deriving Repr

def tverReferendum75ZOArticles1_10Revisions : List TverReferendum75ZORevision := [
  { operationItem := 1, articleLabel := "1", provisionId := "article-1/body-1", sourcePages := [1], beforeText := some "Референдум Тверской области (далее - референдум) назначается и проводится в соответствии с Конституцией Российской Федерации, Федеральным законом \"Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации\" (далее Федеральный закон), иными федеральными законами, Уставом Тверской области, настоящим законом.", afterText := none, status := .sourceMismatch },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-16", sourcePages := [1, 2], beforeText := some "комиссия референдума, организующая референдум (организующая референдум комиссия референдума) - избирательная комиссия Тверской области, на которую настоящим Федеральным законом, законом Тверской области возложены полномочия по подготовке и проведению референдума; (В редакции Закона Тверской области от 10.06.2013 г. N 34-ЗО)", afterText := some "комиссия референдума, организующая референдум (организующая референдум комиссия референдума) - избирательная комиссия Тверской области, на которую настоящим Федеральным законом от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», законом Тверской области возложены полномочия по подготовке и проведению референдума; (В редакции Закона Тверской области от 10.06.2013 г. N 34-ЗО)", status := .replaced },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-17", sourcePages := [1, 2], beforeText := some "комплекс для электронного голосования - техническое средство, предназначенное для проведения электронного голосования, автоматизированного подсчета голосов участников референдума, установления итогов голосования и составления протокола участковой комиссией референдума об итогах голосования; (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)", afterText := some "комплекс для электронного голосования - программно-техническое средство, которое предоставляется участникам референдума для проведения электронного голосования и с помощью которого обеспечиваются сохранение данных о волеизъявлении участников референдума, их передача для установления итогов голосования или автоматизированный подсчет голосов участников референдума, установление итогов голосования и составление протокола участковой комиссии референдума об итогах голосования;", status := .replaced },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-20", sourcePages := [1, 2], beforeText := some "право на участие в референдуме - конституционное право граждан Российской Федерации голосовать по вопросам референдума, а также участвовать в других действиях по подготовке и проведению референдума;", afterText := none, status := .repealed },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-21", sourcePages := [1, 2], beforeText := some "референдум Тверской области - референдум, проводимый в соответствии с Конституцией Российской Федерации, Федеральным законом, иными федеральными законами, Уставом Тверской области, настоящим законом среди обладающих правом на участие в референдуме граждан Российской Федерации, место жительства которых расположено на территории Тверской области;", afterText := some "референдум Тверской области - референдум, проводимый в соответствии с Конституцией Российской Федерации, Федеральным законом от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», иными федеральными законами, Уставом Тверской области, настоящим законом среди обладающих правом на участие в референдуме граждан Российской Федерации, место жительства которых расположено на территории Тверской области;", status := .replaced },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-23", sourcePages := [1, 2], beforeText := some "электронное голосование - голосование без использования бюллетеня, изготовленного на бумажном носителе, с использованием технического средства; (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)", afterText := some "электронное голосование - голосование на участке референдума без использования бюллетеня, изготовленного на бумажном носителе, с использованием комплекса для электронного голосования;", status := .replaced },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-24", sourcePages := [1, 2], beforeText := some "дистанционное электронное голосование - голосование без использования бюллетеня, изготовленного на бумажном носителе, с использованием специального программного обеспечения. (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)", afterText := some "дистанционное электронное голосование - голосование без использования бюллетеня, изготовленного на бумажном носителе, с использованием специального программного обеспечения, размещенного на специальном портале, доступ к которому через информационно-телекоммуникационные сети предоставляется на техническом устройстве участника референдума;", status := .replaced },
  { operationItem := 2, articleLabel := "2", provisionId := "article-2/paragraph-2/definition-25", sourcePages := [1, 2], beforeText := none, afterText := some "электронный бюллетень - бюллетень, подготовленный программно-техническими средствами в электронном виде, применяемый при проведении электронного голосования, дистанционного электронного голосования.", status := .inserted },
  { operationItem := 3, articleLabel := "4", provisionId := "article-4/paragraph-1-1", sourcePages := [2], beforeText := some "1-1. Правом голосовать на референдуме обладает также гражданин Российской Федерации, достигший на день голосования возраста 18 лет, не имеющий регистрации по месту жительства на территории Российской Федерации, зарегистрированный по месту пребывания на территории соответствующего округа референдума не менее чем за три месяца до дня голосования, в случае подачи им заявления о включении в список участников референдума по месту нахождения в соответствии с пунктом 16 статьи 64 Федерального закона для голосования в пределах округа референдума, где он зарегистрирован по месту пребывания. (Дополнен - Закон Тверской области от 06.11.2019 г. № 65-ЗО)", afterText := some "1-1. Правом голосовать на референдуме обладает также гражданин Российской Федерации, достигший на день голосования возраста 18 лет, не имеющий регистрации по месту жительства на территории Российской Федерации, зарегистрированный по месту пребывания на территории соответствующего округа референдума не менее чем за три месяца до дня голосования, в случае подачи им заявления о включении в список участников референдума по месту нахождения в соответствии с пунктом 16 статьи 64 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации» для голосования в пределах округа референдума, где он зарегистрирован по месту пребывания. (Дополнен - Закон Тверской области от 06.11.2019 г. № 65-ЗО)", status := .replaced },
  { operationItem := 3, articleLabel := "4", provisionId := "article-4/paragraph-5", sourcePages := [2], beforeText := some "5. В случае принятия комиссией референдума решений, предусмотренных частью 1 или 2 статьи 421 настоящего закона, установленные Федеральным законом и настоящим законом условия реализации гражданами Российской Федерации права на участие в референдуме Тверской области, других действиях по подготовке и проведению референдума, связанные с достижением возраста 18 лет, определяются исходя из последнего возможного дня голосования на референдуме. (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)", afterText := some "5. В случае принятия комиссией референдума решений, предусмотренных частью 1 или 2 статьи 421 настоящего закона, установленные Федеральным законом от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации» и настоящим законом условия реализации гражданами Российской Федерации права на участие в референдуме Тверской области, других действиях по подготовке и проведению референдума, связанные с достижением возраста 18 лет, определяются исходя из последнего возможного дня голосования на референдуме. (Дополнен - Закон Тверской области от 25.06.2021 г. № 44-ЗО)", status := .replaced },
  { operationItem := 4, articleLabel := "7", provisionId := "article-7/paragraph-2", sourcePages := [2], beforeText := some "2. Вопросы, подлежащие обязательному вынесению на референдум, могут быть определены Федеральным законом, Уставом, законом Тверской области.", afterText := some "2. Вопросы, подлежащие обязательному вынесению на референдум, могут быть определены Федеральным законом от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», Уставом, законом Тверской области.", status := .replaced },
  { operationItem := 4, articleLabel := "7", provisionId := "article-7/paragraph-7", sourcePages := [2], beforeText := some "7. Установление иных ограничений для вопросов, выносимых на референдум, кроме указанных в статье 12 Федерального закона, не допускается.", afterText := some "7. Установление иных ограничений для вопросов, выносимых на референдум, кроме указанных в статье 12 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», не допускается.", status := .replaced },
  { operationItem := 5, articleLabel := "8", provisionId := "article-8/paragraph-1", sourcePages := [2], beforeText := some "1. Референдум не назначается и не проводится в условиях военного или чрезвычайного положения, введенного на территории Российской Федерации либо территории Тверской области или на части этой территории, а также в течение трех месяцев после отмены военного или чрезвычайного положения, за исключением случаев, предусмотренных пунктами 8 и 11 статьи 10¹ Федерального закона.", afterText := some "1. Референдум не назначается и не проводится в условиях военного или чрезвычайного положения, введенного на территории Российской Федерации либо территории Тверской области или на части этой территории, а также в течение трех месяцев после отмены военного или чрезвычайного положения, за исключением случаев, предусмотренных пунктами 8 и 11 статьи 10¹ Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации».", status := .replaced },
  { operationItem := 5, articleLabel := "8", provisionId := "article-8/paragraph-4", sourcePages := [2], beforeText := some "4. Установление иных обстоятельств, исключающих назначение и проведение референдума, кроме указанных в статье 13 Федерального закона, не допускается.", afterText := some "4. Установление иных обстоятельств, исключающих назначение и проведение референдума, кроме указанных в статье 13 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», не допускается.", status := .replaced },
  { operationItem := 6, articleLabel := "9", provisionId := "article-9/paragraph-1", sourcePages := [2], beforeText := some "1. Инициатива проведения референдума принадлежит гражданам Российской Федерации, имеющим в соответствии с Федеральным законом и статьей 4 настоящего закона право на участие в референдуме.", afterText := some "1. Инициатива проведения референдума принадлежит гражданам Российской Федерации, имеющим в соответствии с Федеральным законом от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации» и статьей 4 настоящего закона право на участие в референдуме.", status := .replaced }
]

def tverReferendum75ZOArticles1_10RevisionCount : Nat :=
  tverReferendum75ZOArticles1_10Revisions.length

def tverReferendum75ZOArticles1_10AppliedRevisionCount : Nat :=
  (tverReferendum75ZOArticles1_10Revisions.filter
    (fun row => row.status != .sourceMismatch)).length

def tverReferendum75ZOArticles1_10SourceMismatchCount : Nat :=
  (tverReferendum75ZOArticles1_10Revisions.filter
    (fun row => row.status == .sourceMismatch)).length

def tverReferendum75ZOArticles1_10AppliedOperations : List Nat :=
  [2, 3, 4, 5, 6]

def tverReferendum75ZOArticles1_10HeldOperations : List Nat :=
  [1]

def tverReferendum75ZOArticles1_10BaseSnapshotAuthenticated : Bool := false

def tverReferendum75ZOArticles1_10CurrentEditionProven : Bool := false

theorem tverReferendum75ZOArticles1_10_revision_count :
    tverReferendum75ZOArticles1_10RevisionCount = 15 := by decide

theorem tverReferendum75ZOArticles1_10_applied_revision_count :
    tverReferendum75ZOArticles1_10AppliedRevisionCount = 14 := by decide

theorem tverReferendum75ZOArticles1_10_source_mismatch_count :
    tverReferendum75ZOArticles1_10SourceMismatchCount = 1 := by decide

theorem tverReferendum75ZOArticles1_10_applied_operations :
    tverReferendum75ZOArticles1_10AppliedOperations = [2, 3, 4, 5, 6] := by decide

theorem tverReferendum75ZOArticles1_10_held_operations :
    tverReferendum75ZOArticles1_10HeldOperations = [1] := by decide

theorem tverReferendum75ZOArticles1_10_not_authenticated :
    tverReferendum75ZOArticles1_10BaseSnapshotAuthenticated = false := by rfl

theorem tverReferendum75ZOArticles1_10_not_current_proven :
    tverReferendum75ZOArticles1_10CurrentEditionProven = false := by rfl

end RFElectionLaw.TverReferendum
