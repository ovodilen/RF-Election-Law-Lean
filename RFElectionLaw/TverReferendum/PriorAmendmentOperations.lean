import RFElectionLaw.LegalNorm

/-!
OFFICIAL-PUBLICATION AMENDMENT TRANSCRIPTION — TRANSPORT NOT AUTHENTICATED.

The 21 numbered Article 1 instructions below were transcribed from the complete
publication PDFs archived under sources/tver/. Both files were retrieved from
publication.pravo.gov.ru over HTTP and are byte-identical to the user-provided
publication scans. The official host is an approved source, but HTTP does not
authenticate the server by TLS and no document signature was verified.

This module records amendment instructions only. It does not apply them to
historical parent-law quotations and does not claim a current consolidated
edition of Law No. 26-ZO.
-/

namespace RFElectionLaw.TverReferendum

/-
  Verbatim numbered Article 1 amendment instructions from the complete
  publication PDFs of Tver Oblast Laws No. 26-ZO (13 July 2022) and No. 83-ZO
  (25 December 2023). Page-layout line breaks alone are normalized. PDF hashes,
  archive paths, official publication URLs, and transport limitations are
  recorded in the JSON evidence ledger and PDF manifests. Retrieval used HTTP:
  the approved official host is recorded, but TLS server authentication and
  document-signature verification were not available. These operations are not
  applied to historical parent-law quotations; this is not a consolidated
  current-edition claim.
-/

inductive PriorAmendmentAction where
  | insertText
  | removeText
  | replaceText
  | insertPart
  | replacePart
  | repealText
  | replaceTitle
  deriving DecidableEq, Repr

structure PriorAmendmentOperation where
  item : Nat
  targetArticle : String
  sourcePages : List Nat
  actions : List PriorAmendmentAction
  verbatimInstruction : String
  deriving Repr

def priorAmendment2022PDFName : String := "6900202207130015.pdf"
def priorAmendment2022PDFSha256 : String := "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0"
def priorAmendment2022PDFPageCount : Nat := 5
def priorAmendment2022OfficialPublicationNumber : String := "6900202207130015"
def priorAmendment2022OfficialPublicationUrl : String := "https://publication.pravo.gov.ru/Document/View/6900202207130015"
def priorAmendment2022EntryIntoForceText : String := "Настоящий закон вступает в силу со дня его официального опубликования."
def priorAmendment2022SourceProvider : String := "pravo.gov.ru"
def priorAmendment2022SourceClass : String := "official_publication_unverified_transport"
def priorAmendment2022RetrievalUrl : String := "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202207130015"
def priorAmendment2022TransportAuthenticated : Bool := false


def priorAmendment2022Operations : List PriorAmendmentOperation := [
  { item := 1, targetArticle := "3", sourcePages := [1], actions := [.removeText], verbatimInstruction := "1) в части 4 статьи 3 слова «(представительных)» и «государственной власти» исключить;" },
  { item := 2, targetArticle := "14¹", sourcePages := [1], actions := [.removeText], verbatimInstruction := "2) в статье 14¹ слова «при наличии угрозы жизни и (или) здоровью участников референдума» исключить;" },
  { item := 3, targetArticle := "17", sourcePages := [1], actions := [.insertPart], verbatimInstruction := "3) статью 17 дополнить частью 12¹ следующего содержания: «12¹. Список участников референдума может составляться, уточняться и использоваться в электронном виде в порядке и сроки, определенные при проведении референдума избирательной комиссией Тверской области с учетом требований, установленных Центральной избирательной комиссией Российской Федерации. В случае составления, уточнения и использования списка участников референдума в электронном виде его копия изготавливается путем распечатки списка участников референдума на бумажном носителе непосредственно после окончания времени голосования (в последний день голосования) и заверяется подписями председателя, секретаря участковой комиссии референдума и печатью участковой комиссии референдума. Указанная копия равнозначна по своей юридической силе списку участников референдума в электронном виде. Хранение указанной копии осуществляется в порядке, определяемом в соответствии с федеральным законом в отношении хранения документации референдума.»;" },
  { item := 4, targetArticle := "22", sourcePages := [2], actions := [.insertText, .replaceText, .removeText], verbatimInstruction := "4) в статье 22: а) в части 1 после слов «члены вышестоящих комиссий референдума» дополнить словами «с правом решающего голоса»; б) в части 4: в абзаце первом слова «комиссию референдума не более двух наблюдателей (в случае принятия решения, предусмотренного частью 1 или 2 статьи 42¹ настоящего закона, о голосовании в течение нескольких дней - из расчета не более двух наблюдателей на каждый день голосования), которые имеют право поочередно осуществлять наблюдение в помещении для голосования» заменить словами «участковую комиссию референдума и территориальную комиссию не более трех наблюдателей (в случае принятия решения, предусмотренного частью 1 или 2 статьи 42¹ настоящего закона, о голосовании в течение нескольких дней - из расчета не более трех наблюдателей на каждый день голосования), которые имеют право поочередно осуществлять наблюдение в помещении для голосования, помещении, в котором осуществляется прием протоколов об итогах голосования, суммирование данных этих протоколов и составление протокола об итогах голосования на соответствующей территории»; в абзаце втором слова «(руководители высших исполнительных органов государственной власти субъектов Российской Федерации)» исключить; в) в части 7¹ после слов «участковые комиссии референдума» дополнить словами «и территориальные комиссии»; г) в части 8 после слов «участковую комиссию референдума» дополнить словами «и территориальную комиссию»; д) в подпункте «а» части 9 после слова «референдума,» дополнить словами «в том числе составленными в электронном виде,»;" },
  { item := 5, targetArticle := "29", sourcePages := [2], actions := [.insertText], verbatimInstruction := "5) часть 3 статьи 29 дополнить словами «, услуги по размещению агитационных материалов в сетевых изданиях»;" },
  { item := 6, targetArticle := "35", sourcePages := [2], actions := [.replacePart], verbatimInstruction := "6) абзац первый части 7 статьи 35 изложить в следующей редакции: «7. Закупки товаров, работ или услуг, связанных с подготовкой и проведением референдума, осуществляются избирательной комиссией Тверской области или по ее решению соответствующими нижестоящими комиссиями в соответствии с Федеральным законом от 05.04.2013 № 44-ФЗ «О контрактной системе в сфере закупок товаров, работ, услуг для обеспечения государственных и муниципальных нужд», а в части отношений, к которым указанный Федеральный закон не применяется, - в соответствии с Гражданским кодексом Российской Федерации.»;" },
  { item := 7, targetArticle := "42", sourcePages := [2, 3], actions := [.insertText, .replacePart], verbatimInstruction := "7) в статье 42: а) в части 6: дополнить новым третьим предложением следующего содержания: «На основании соответствующего решения избирательной комиссии Тверской области серия и номер паспорта или документа, заменяющего паспорт гражданина, могут быть внесены в список участников референдума с использованием ГАС «Выборы» при составлении указанного списка.»; дополнить предложением следующего содержания: «В случае составления списка участников референдума в электронном виде допускается применение электронной графической подписи в порядке, определенном при проведении референдума избирательной комиссией Тверской области с учетом требований, установленных Центральной избирательной комиссией Российской Федерации.»; б) часть 11³ изложить в следующей редакции: «11³. При проведении референдума по решению избирательной комиссии Тверской области, согласованному с Центральной избирательной комиссией Российской Федерации, может проводиться дистанционное электронное голосование. Дистанционное электронное голосование проводится в соответствии с требованиями Федерального закона в порядке, установленном Центральной избирательной комиссией Российской Федерации, избирательной комиссией Тверской области.»; в) часть 12 изложить в следующей редакции: «12. Член участковой комиссии референдума немедленно отстраняется от участия в ее работе, а наблюдатель и иные лица удаляются из помещения для голосования (помещения, в котором осуществляется прием протоколов об итогах голосования, суммирование данных этих протоколов и составление протокола об итогах голосования на соответствующей территории), если они нарушают законодательство Российской Федерации о выборах и референдумах. Решение об отстранении члена участковой комиссии референдума от участия в работе данной комиссии, об удалении наблюдателя или иного лица из помещения для голосования (помещения, в котором осуществляется прием протоколов об итогах голосования, суммирование данных этих протоколов и составление протокола об итогах голосования на соответствующей территории) принимается судом по месту нахождения участковой комиссии референдума (иной комиссии). Исполнение соответствующего судебного решения обеспечивают правоохранительные органы. Правоохранительные органы также обеспечивают в соответствии с федеральными законами безопасность граждан и общественный порядок в помещении для голосования и на территории участка референдума.»;" },
  { item := 8, targetArticle := "44", sourcePages := [3, 4], actions := [.removeText, .replacePart], verbatimInstruction := "8) в статье 44: а) в части 6 слова «членам участковой комиссии референдума с правом совещательного голоса» исключить; б) часть 14 изложить в следующей редакции: «14. При проведении голосования вне помещения для голосования вправе присутствовать наблюдатели. При этом участковая комиссия референдума должна обеспечить равные с выезжающими для проведения голосования членами участковой комиссии референдума с правом решающего голоса возможности прибытия к месту проведения голосования не менее чем двум наблюдателям, назначенным инициативной группой по проведению референдума, общественными объединениями.»; в) в части 17 слова «членах участковой комиссии референдума с правом совещательного голоса» исключить;" },
  { item := 9, targetArticle := "46", sourcePages := [4], actions := [.removeText, .insertPart, .replaceText], verbatimInstruction := "9) в статье 46: а) в абзаце двенадцатом части 6 слова «, а члены участковой комиссии референдума с правом совещательного голоса вправе убедиться в правильности произведенного подсчета» исключить; б) дополнить частью 6¹ следующего содержания: «6¹. В случае составления, уточнения и использования списка участников референдума в электронном виде предусмотренные в частях 5 и 6 настоящей статьи действия по суммированию данных осуществляются автоматически по такому списку.»; в) в части 9 слова «члены участковой комиссии референдума с правом совещательного голоса, а также» исключить; г) в части 10 слова «как с правом решающего, так и с правом совещательного» заменить словами «с правом решающего»; д) в части 20 слова «, а члены участковой комиссии референдума с правом совещательного голоса вправе убедиться в правильности проведенного подсчета» исключить; е) в части 21 слова «членов участковой комиссии референдума с правом совещательного голоса» исключить; ж) в части 22 слова «как с правом решающего голоса, так и с правом совещательного голоса» заменить словами «с правом решающего голоса, наблюдатели»; з) в части 29 слова «членов участковой комиссии референдума с правом совещательного голоса, иных» исключить;" },
  { item := 10, targetArticle := "47", sourcePages := [4], actions := [.removeText], verbatimInstruction := "10) в статье 47: а) в части 6 слова «членов территориальной комиссии с правом совещательного голоса,» исключить; б) в части 8 слова «своих членов с правом совещательного голоса,» исключить; в) в части 9 слова «членов соответствующей комиссии с правом совещательного голоса,» исключить;" },
  { item := 11, targetArticle := "48", sourcePages := [4], actions := [.replaceText], verbatimInstruction := "11) в части 5 статьи 48 слова «подлежит хранению в течение одного года» заменить словами «подлежит хранению в течение одного года со дня опубликования официальных результатов референдума», слова «хранится не менее одного года» заменить словами «хранится не менее одного года со дня опубликования итогов голосования и результатов референдума», слова «пять лет» заменить словами «не менее пяти лет»." }
]

def priorAmendment2023PDFName : String := "6900202312260001.pdf"
def priorAmendment2023PDFSha256 : String := "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3"
def priorAmendment2023PDFPageCount : Nat := 3
def priorAmendment2023OfficialPublicationNumber : String := "6900202312260001"
def priorAmendment2023OfficialPublicationUrl : String := "https://publication.pravo.gov.ru/Document/View/6900202312260001"
def priorAmendment2023EntryIntoForceText : String := "Настоящий закон вступает в силу со дня его официального опубликования."
def priorAmendment2023SourceProvider : String := "pravo.gov.ru"
def priorAmendment2023SourceClass : String := "official_publication_unverified_transport"
def priorAmendment2023RetrievalUrl : String := "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202312260001"
def priorAmendment2023TransportAuthenticated : Bool := false


def priorAmendment2023Operations : List PriorAmendmentOperation := [
  { item := 1, targetArticle := "8", sourcePages := [1], actions := [.insertText], verbatimInstruction := "1) часть 1 статьи 8 дополнить словами «, за исключением случаев, предусмотренных пунктами 8 и 11 статьи 10¹ Федерального закона»;" },
  { item := 2, targetArticle := "14¹", sourcePages := [1], actions := [.replaceTitle, .insertText], verbatimInstruction := "2) в статье 14¹: а) наименование изложить в следующей редакции: «Статья 14¹. Проведение референдума при введении режима повышенной готовности или чрезвычайной ситуации, военного положения»; б) дополнить абзацем вторым следующего содержания: «При введении военного положения назначение, подготовка и проведение референдума осуществляются в порядке, предусмотренном федеральным законодательством.»;" },
  { item := 3, targetArticle := "17", sourcePages := [1], actions := [.insertText], verbatimInstruction := "3) абзац второй части 12¹ статьи 17 после слов «печатью участковой комиссии референдума» дополнить словами «, или указанная копия может быть изготовлена в электронном виде, и в таком случае она подписывается электронными подписями председателя, секретаря участковой комиссии референдума»;" },
  { item := 4, targetArticle := "22", sourcePages := [1, 2], actions := [.removeText, .insertPart], verbatimInstruction := "4) в статье 22: а) в части 1¹ слова «или возмездного гражданско-правового» исключить; б) дополнить частью 14 следующего содержания: «14. Фото- и (или) видеосъемка должна осуществляться лицами, имеющими в соответствии с Федеральным законом право на ее осуществление, таким образом, чтобы не нарушалась тайна голосования и отсутствовала возможность контроля за волеизъявлением участников референдума, а также чтобы сохранялась конфиденциальность персональных данных, которые содержатся в списках участников референдума и иных документах, содержащих конфиденциальную информацию, отнесенную к таковой в порядке, установленном федеральным законом.»; в) дополнить частью 15 следующего содержания: «15. Осуществление фото- и (или) видеосъемки в помещениях для голосования, находящихся на участках референдума, образованных в воинских частях, допускается только аккредитованными в соответствии с пунктом 11² статьи 30 Федерального закона, пунктом 11² настоящей статьи представителями средств массовой информации и по согласованию с командиром соответствующей воинской части.»;" },
  { item := 5, targetArticle := "35", sourcePages := [2], actions := [.replacePart], verbatimInstruction := "5) часть 7 статьи 35 изложить в следующей редакции: «7. Закупки товаров, работ или услуг, связанных с подготовкой и проведением референдума, осуществляются комиссиями в соответствии с Федеральным законом от 05.04.2013 № 44-ФЗ «О контрактной системе в сфере закупок товаров, работ, услуг для обеспечения государственных и муниципальных нужд», а в части отношений, к которым указанный Федеральный закон не применяется, - в соответствии с Гражданским кодексом Российской Федерации.»;" },
  { item := 6, targetArticle := "37", sourcePages := [2], actions := [.replaceText, .repealText], verbatimInstruction := "6) в статье 37: а) в подпункте «о» части 4 слова «некоммерческим организациям, выполняющим функции иностранного агента, российским юридическим лицам, информация о которых включена в реестр иностранных средств массовой информации, выполняющих функции иностранного агента» заменить словами «юридическим и физическим лицам, являющимся иностранными агентами, и российским юридическим лицам, учрежденным иностранными агентами»; б) второе предложение части 6 исключить;" },
  { item := 7, targetArticle := "40", sourcePages := [2], actions := [.insertText], verbatimInstruction := "7) часть 2 статьи 40 дополнить словами «, а также с учетом требований, установленных Центральной избирательной комиссией Российской Федерации, должны быть определены места для наблюдателей и указанных в пункте 1² статьи 30 Федерального закона представителей средств массовой информации»;" },
  { item := 8, targetArticle := "41", sourcePages := [2], actions := [.insertText], verbatimInstruction := "8) часть 10 статьи 41 после слов «на день передачи бюллетеней» дополнить словами «, за исключением случая проведения дистанционного электронного голосования в соответствии со статьей 64¹ Федерального закона»;" },
  { item := 9, targetArticle := "44", sourcePages := [2], actions := [.insertText], verbatimInstruction := "9) часть 2 статьи 44 дополнить предложением следующего содержания: «Указанный реестр может быть составлен в электронном виде в порядке, установленном Центральной избирательной комиссией Российской Федерации.»;" },
  { item := 10, targetArticle := "46", sourcePages := [3], actions := [.replaceText], verbatimInstruction := "10) в подпункте «а» части 5 статьи 46 слова «(без учета числа участников референдума, выбывших по каким-либо причинам)» заменить словами «(без учета числа выбывших участников референдума)»." }
]

def priorAmendmentOperationNumbers (operations : List PriorAmendmentOperation) : List Nat :=
  operations.map (fun operation => operation.item)

def priorAmendmentArticleLabels (operations : List PriorAmendmentOperation) : List String :=
  operations.map (fun operation => operation.targetArticle)

def priorAmendmentOperationPagesValid (pageCount : Nat) (operations : List PriorAmendmentOperation) : Bool :=
  operations.all (fun operation => operation.sourcePages.all (fun page => decide (1 ≤ page ∧ page ≤ pageCount)))

def priorAmendmentOperationPagesNonempty (operations : List PriorAmendmentOperation) : Bool :=
  operations.all (fun operation => !operation.sourcePages.isEmpty)

def priorAmendmentInstructionsNonempty (operations : List PriorAmendmentOperation) : Bool :=
  operations.all (fun operation => !operation.verbatimInstruction.isEmpty)

theorem priorAmendment2022OperationCount_exact : priorAmendment2022Operations.length = 11 := by decide
theorem priorAmendment2023OperationCount_exact : priorAmendment2023Operations.length = 10 := by decide
theorem priorAmendment2022ItemNumbers_complete :
    priorAmendmentOperationNumbers priorAmendment2022Operations = (List.range 11).map (fun n => n + 1) := by decide
theorem priorAmendment2023ItemNumbers_complete :
    priorAmendmentOperationNumbers priorAmendment2023Operations = (List.range 10).map (fun n => n + 1) := by decide
theorem priorAmendment2022ArticleLabels_exact :
    priorAmendmentArticleLabels priorAmendment2022Operations = ["3", "14¹", "17", "22", "29", "35", "42", "44", "46", "47", "48"] := by decide
theorem priorAmendment2023ArticleLabels_exact :
    priorAmendmentArticleLabels priorAmendment2023Operations = ["8", "14¹", "17", "22", "35", "37", "40", "41", "44", "46"] := by decide
theorem priorAmendment2022Pages_valid : priorAmendmentOperationPagesValid 5 priorAmendment2022Operations = true := by decide
theorem priorAmendment2023Pages_valid : priorAmendmentOperationPagesValid 3 priorAmendment2023Operations = true := by decide
theorem priorAmendmentAllPagesNonempty :
    priorAmendmentOperationPagesNonempty priorAmendment2022Operations = true ∧
    priorAmendmentOperationPagesNonempty priorAmendment2023Operations = true := by decide
theorem priorAmendmentAllInstructionsNonempty :
    priorAmendmentInstructionsNonempty priorAmendment2022Operations = true ∧
    priorAmendmentInstructionsNonempty priorAmendment2023Operations = true := by decide
theorem priorAmendment2022EntryIntoForce_exact :
    priorAmendment2022EntryIntoForceText = "Настоящий закон вступает в силу со дня его официального опубликования." := by rfl
theorem priorAmendment2023EntryIntoForce_exact :
    priorAmendment2023EntryIntoForceText = "Настоящий закон вступает в силу со дня его официального опубликования." := by rfl
theorem priorAmendment2022SourceFingerprint_exact :
    priorAmendment2022PDFSha256 = "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0" := by rfl
theorem priorAmendment2023SourceFingerprint_exact :
    priorAmendment2023PDFSha256 = "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3" := by rfl
theorem priorAmendmentSourceProviders_exact :
    priorAmendment2022SourceProvider = "pravo.gov.ru" ∧
    priorAmendment2023SourceProvider = "pravo.gov.ru" := by
  decide

theorem priorAmendmentOfficialPublicationUrls_exact :
    priorAmendment2022OfficialPublicationUrl =
      "https://publication.pravo.gov.ru/Document/View/6900202207130015" ∧
    priorAmendment2023OfficialPublicationUrl =
      "https://publication.pravo.gov.ru/Document/View/6900202312260001" := by
  decide

theorem priorAmendmentSourceClass_exact :
    priorAmendment2022SourceClass = "official_publication_unverified_transport" ∧
    priorAmendment2023SourceClass = "official_publication_unverified_transport" := by
  decide

theorem priorAmendmentTransportNotAuthenticated :
    priorAmendment2022TransportAuthenticated = false ∧
    priorAmendment2023TransportAuthenticated = false := by
  decide

end RFElectionLaw.TverReferendum
