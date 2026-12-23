import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverReferendum

/-
  Evidence inventory for amendments to Law No. 26-ZO that predate the
  separately formalized 2026 Law No. 75-ZO.

  The 2022 and 2023 reports of the Legislative Assembly of Tver Oblast were
  manually reviewed at printed pages 16 and 28. They are official explanatory
  reports, not the normative texts of the amendments.
  The corresponding russia-tver-law repository records are metadata cards only.
  This module stores bibliographic metadata and topic summaries. It does not
  encode amendment operations, quote statutory wording, or update article texts.
  All 21 numbered instructions are transcribed in a separate Lean operation
  ledger from complete publication PDFs archived in Git. Each PDF was retrieved
  from publication.pravo.gov.ru over HTTP and byte-matches the supplied scan.
  The approved host is recorded, but TLS server authentication and document
  signature verification were not available. No current consolidated-edition
  claim is made.
-/

structure PriorAmendmentEvidence where
  citation : String
  publicationNumber : String
  sourceProvider : String
  sourceClass : String
  sourceRetrievalUrl : String
  sourceRetrievalTransport : String
  sourceTransportAuthenticated : Bool
  effectiveOn : String
  reportPage : Nat
  reportUrl : String
  topics : List String
  sourcePdfBinaryArchived : Bool
  verbatimOperationTextTranscribed : Bool
  sourcePdfSha256 : String
  sourcePdfPageCount : Nat
  sourcePdfArchivePath : String
  sourcePdfManifestPath : String
  articleOperationsExtracted : Bool
  repositoryHistoryCommit : String
  repositoryHistoryCommitCount : Nat
  repositoryHistoryRecordDeclaresNoLawText : Bool
  deriving Repr

def priorAmendmentEvidence : List PriorAmendmentEvidence := [
  { citation := "Закон Тверской области от 13.07.2022 № 26-ЗО", publicationNumber := "6900202207130015", effectiveOn := "2022-07-13", sourceProvider := "pravo.gov.ru", sourceClass := "official_publication_unverified_transport", sourceRetrievalUrl := "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202207130015", sourceRetrievalTransport := "http", sourceTransportAuthenticated := false, sourcePdfSha256 := "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0", sourcePdfPageCount := 5, sourcePdfArchivePath := "sources/tver/2022-26-ZO.pdf", sourcePdfManifestPath := "sources/tver/2022-26-ZO.manifest.json", reportPage := 16, reportUrl := "https://www.zsto.ru/upload/iblock/671/h5chud38ladjt4ooep0x142u5v8n3zqv.pdf", topics := ["Проведение референдума при введении режима повышенной готовности или чрезвычайной ситуации.", "Составление списка участников референдума в электронном виде.", "Проведение дистанционного электронного голосования.", "Осуществление наблюдения в помещении для голосования, а также в помещении приёма и суммирования протоколов.", "Исключение членов комиссий с правом совещательного голоса из числа субъектов референдумного процесса.", "Закупка товаров, работ или услуг, связанных с подготовкой и проведением референдума."], sourcePdfBinaryArchived := true, verbatimOperationTextTranscribed := true, articleOperationsExtracted := true, repositoryHistoryCommit := "f3d709a36508d76f9f1aa8c9636af8bcf4fea3e9", repositoryHistoryCommitCount := 1, repositoryHistoryRecordDeclaresNoLawText := true },
  { citation := "Закон Тверской области от 25.12.2023 № 83-ЗО", publicationNumber := "6900202312260001", effectiveOn := "2023-12-26", sourceProvider := "pravo.gov.ru", sourceClass := "official_publication_unverified_transport", sourceRetrievalUrl := "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202312260001", sourceRetrievalTransport := "http", sourceTransportAuthenticated := false, sourcePdfSha256 := "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3", sourcePdfPageCount := 3, sourcePdfArchivePath := "sources/tver/2023-83-ZO.pdf", sourcePdfManifestPath := "sources/tver/2023-83-ZO.manifest.json", reportPage := 28, reportUrl := "https://www.zsto.ru/upload/iblock/698/j230h6z0xz2lhl5rjkzprswz0m2ia7gi.pdf", topics := ["Уточнение положений, связанных со статусом иностранного агента.", "Фото- и видеосъёмка должна проводиться с соблюдением режима конфиденциальности.", "В помещениях для голосования в воинских частях фото- и видеосъёмка допускается только аккредитованным представителям СМИ по согласованию с командиром воинской части; наблюдатели исключены из числа лиц, ведущих такую съёмку.", "Определение мест для наблюдателей и представителей СМИ с учётом требований Центральной избирательной комиссии Российской Федерации.", "Возможность ведения в электронном виде специального реестра заявлений и устных обращений участников референдума о голосовании вне помещения для голосования."], sourcePdfBinaryArchived := true, verbatimOperationTextTranscribed := true, articleOperationsExtracted := true, repositoryHistoryCommit := "c40b5de0582afe4c0291da939f339995c2c7d7e0", repositoryHistoryCommitCount := 1, repositoryHistoryRecordDeclaresNoLawText := true }
]

def priorAmendmentEvidenceCount : Nat := priorAmendmentEvidence.length

def priorAmendmentSourcePdfsArchived : Bool :=
  priorAmendmentEvidence.all (fun entry => entry.sourcePdfBinaryArchived)

def priorAmendmentOperationTextTranscribed : Bool :=
  priorAmendmentEvidence.all (fun entry => entry.verbatimOperationTextTranscribed && entry.articleOperationsExtracted)

theorem priorAmendmentEvidenceCount_exact :
    priorAmendmentEvidenceCount = 2 := by
  decide

theorem priorAmendmentEffectiveDates_exact :
    priorAmendmentEvidence.map (fun entry => entry.effectiveOn) =
      ["2022-07-13", "2023-12-26"] := by
  decide

theorem priorAmendmentEvidenceSources_exact :
    priorAmendmentEvidence.map (fun entry => entry.sourceProvider) =
      ["pravo.gov.ru", "pravo.gov.ru"] := by
  decide

theorem priorAmendmentEvidenceTransportCaveat_exact :
    priorAmendmentEvidence.all
      (fun entry => entry.sourceClass = "official_publication_unverified_transport" &&
        entry.sourceRetrievalTransport = "http" &&
        entry.sourceTransportAuthenticated = false) = true := by
  decide

theorem priorAmendmentReportPages_exact :
    priorAmendmentEvidence.map (fun entry => entry.reportPage) = [16, 28] := by
  decide

def priorAmendmentHistoryMetadataOnly : Bool :=
  priorAmendmentEvidence.all (fun entry => entry.repositoryHistoryCommitCount == 1 && entry.repositoryHistoryRecordDeclaresNoLawText)

theorem priorAmendmentHistoryMetadataOnly_true :
    priorAmendmentHistoryMetadataOnly = true := by
  decide

theorem priorAmendmentSourcePdfsArchived_true :
    priorAmendmentSourcePdfsArchived = true := by
  decide

theorem priorAmendmentOperationTextTranscribed_true :
    priorAmendmentOperationTextTranscribed = true := by
  decide

end RFElectionLaw.TverReferendum
