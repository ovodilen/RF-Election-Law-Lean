import RFElectionLaw.LegalNorm

namespace RFElectionLaw
open LegalNorm

/-! Provisional text-based formalization of Article 83 of Federal Law No. 67-FZ.
Title: Гарантии осуществления избирательных действий главой местной администрации.
Source SHA-256: 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba; user-provided MHTML received over unencrypted HTTP, not TLS-authenticated.
ConsultantPlus is a secondary cross-check only; no official amendment binary is archived in this batch.
Technical identifiers for unnumbered text are repository identifiers, not statutory numbering.
Norm declarations retain the extracted text of each active structural unit; actor hints and classification are provisional.
The module does not determine facts, the applicable transition regime or legal violations.
Repealed provisions remain visible in coverage but have no active Norm declaration.
-/

def article83NormP1 : Norm := {
  kind := .delegation,
  who := "Высшее должностное лицо субъекта РФ; глава местной администрации; уполномоченное уставом лицо",
  what := "Если в муниципальном образовании нет главы местной администрации и уставом муниципального образования не определено лицо, уполномоченное осуществлять избирательные действия в соответствии с настоящим Федеральным законом, либо указанные лица не осуществят указанные действия в сроки, установленные настоящим Федеральным законом, эти избирательные действия осуществляются высшим должностным лицом субъекта Российской Федерации или по его поручению иным должностным лицом. (В редакции федеральных законов от 21.07.2005 № 93-ФЗ, от 14.03.2022 № 60-ФЗ)",
  quote := "Если в муниципальном образовании нет главы местной администрации и уставом муниципального образования не определено лицо, уполномоченное осуществлять избирательные действия в соответствии с настоящим Федеральным законом, либо указанные лица не осуществят указанные действия в сроки, установленные настоящим Федеральным законом, эти избирательные действия осуществляются высшим должностным лицом субъекта Российской Федерации или по его поручению иным должностным лицом. (В редакции федеральных законов от 21.07.2005 № 93-ФЗ, от 14.03.2022 № 60-ФЗ)"
}

def article83Coverage : ArticleCoverage := {
  articleNumber := 83,
  expectedProvisionIds := ["article-83/paragraph-1"],
  provisions := [
    { id := "article-83/paragraph-1", status := .active, rules := [article83NormP1] }
  ]
}

theorem article83Coverage_complete : article83Coverage.complete = true := by decide

theorem article83Coverage_valid : article83Coverage.valid = true := by decide

end RFElectionLaw
