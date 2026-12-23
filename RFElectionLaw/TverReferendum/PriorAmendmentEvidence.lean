import RFElectionLaw.LegalNorm

namespace RFElectionLaw.TverReferendum

/-
  Evidence inventory for Laws No. 26-ZO (13 July 2022) and No. 83-ZO
  (25 December 2023) amending Tver Oblast Law No. 26-ZO of 12 April 2007.

  The normative operation ledger is transcribed from the complete publication
  PDFs retrieved from publication.pravo.gov.ru and archived under sources/tver/.
  Both transfers used HTTP, so the provider host is approved but the transport
  origin was not TLS-authenticated. No document signature was verified.

  This module records the amendment publications and their source fingerprints.
  It does not apply the operations to historical parent-law quotations or claim
  that the base law is a current consolidated edition.
-/

structure PriorAmendmentEvidence where
  citation : String
  publicationNumber : String
  officialPublicationUrl : String
  effectiveOn : String
  sourceProvider : String
  sourceClass : String
  sourceRetrievalUrl : String
  sourceRetrievalTransport : String
  sourceTransportAuthenticated : Bool
  sourcePdfBinaryArchived : Bool
  verbatimOperationTextTranscribed : Bool
  sourcePdfSha256 : String
  sourcePdfPageCount : Nat
  sourcePdfArchivePath : String
  sourcePdfManifestPath : String
  articleOperationsExtracted : Bool
  deriving Repr

def priorAmendmentEvidence : List PriorAmendmentEvidence := [
  { citation := "Закон Тверской области от 13.07.2022 № 26-ЗО",
    publicationNumber := "6900202207130015",
    officialPublicationUrl := "https://publication.pravo.gov.ru/Document/View/6900202207130015",
    effectiveOn := "2022-07-13",
    sourceProvider := "pravo.gov.ru",
    sourceClass := "official_publication_unverified_transport",
    sourceRetrievalUrl := "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202207130015",
    sourceRetrievalTransport := "http",
    sourceTransportAuthenticated := false,
    sourcePdfBinaryArchived := true,
    verbatimOperationTextTranscribed := true,
    sourcePdfSha256 := "23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
    sourcePdfPageCount := 5,
    sourcePdfArchivePath := "sources/tver/2022-26-ZO.pdf",
    sourcePdfManifestPath := "sources/tver/2022-26-ZO.manifest.json",
    articleOperationsExtracted := true },
  { citation := "Закон Тверской области от 25.12.2023 № 83-ЗО",
    publicationNumber := "6900202312260001",
    officialPublicationUrl := "https://publication.pravo.gov.ru/Document/View/6900202312260001",
    effectiveOn := "2023-12-26",
    sourceProvider := "pravo.gov.ru",
    sourceClass := "official_publication_unverified_transport",
    sourceRetrievalUrl := "http://publication.pravo.gov.ru/File/Pdf?eoNumber=6900202312260001",
    sourceRetrievalTransport := "http",
    sourceTransportAuthenticated := false,
    sourcePdfBinaryArchived := true,
    verbatimOperationTextTranscribed := true,
    sourcePdfSha256 := "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3",
    sourcePdfPageCount := 3,
    sourcePdfArchivePath := "sources/tver/2023-83-ZO.pdf",
    sourcePdfManifestPath := "sources/tver/2023-83-ZO.manifest.json",
    articleOperationsExtracted := true }
]

def priorAmendmentEvidenceCount : Nat := priorAmendmentEvidence.length

def priorAmendmentSourcePdfsArchived : Bool :=
  priorAmendmentEvidence.all (fun entry => entry.sourcePdfBinaryArchived)

def priorAmendmentOperationTextTranscribed : Bool :=
  priorAmendmentEvidence.all
    (fun entry => entry.verbatimOperationTextTranscribed && entry.articleOperationsExtracted)

theorem priorAmendmentEvidenceCount_exact :
    priorAmendmentEvidenceCount = 2 := by
  decide

theorem priorAmendmentEffectiveDates_exact :
    priorAmendmentEvidence.map (fun entry => entry.effectiveOn) =
      ["2022-07-13", "2023-12-26"] := by
  decide

theorem priorAmendmentEvidenceSourceProviders_exact :
    priorAmendmentEvidence.map (fun entry => entry.sourceProvider) =
      ["pravo.gov.ru", "pravo.gov.ru"] := by
  decide

theorem priorAmendmentEvidenceOfficialPublicationUrls_exact :
    priorAmendmentEvidence.map (fun entry => entry.officialPublicationUrl) =
      ["https://publication.pravo.gov.ru/Document/View/6900202207130015",
       "https://publication.pravo.gov.ru/Document/View/6900202312260001"] := by
  decide

theorem priorAmendmentEvidenceSourceClass_exact :
    priorAmendmentEvidence.all
      (fun entry => entry.sourceClass = "official_publication_unverified_transport") = true := by
  decide

theorem priorAmendmentTransportCaveat_exact :
    priorAmendmentEvidence.all
      (fun entry => entry.sourceRetrievalTransport = "http" &&
        entry.sourceTransportAuthenticated = false) = true := by
  decide

theorem priorAmendmentSourceFingerprints_exact :
    priorAmendmentEvidence.map (fun entry => entry.sourcePdfSha256) =
      ["23e8dd5da6ced6438e0b8cd8281242db898c0b9e4c2b6194841277a7ea6621b0",
       "620ea50f95c9bf1f479fe5dc03c1027cb9903ccd0820b693524d579e71aa11d3"] := by
  decide

theorem priorAmendmentSourcePaths_exact :
    priorAmendmentEvidence.map (fun entry => entry.sourcePdfArchivePath) =
      ["sources/tver/2022-26-ZO.pdf", "sources/tver/2023-83-ZO.pdf"] := by
  decide

theorem priorAmendmentSourcePdfsArchived_true :
    priorAmendmentSourcePdfsArchived = true := by
  decide

theorem priorAmendmentOperationTextTranscribed_true :
    priorAmendmentOperationTextTranscribed = true := by
  decide

end RFElectionLaw.TverReferendum
