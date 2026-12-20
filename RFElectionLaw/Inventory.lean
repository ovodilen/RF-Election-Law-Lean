/-!
Bibliographic records for current federal and Tver election laws only.

Official portal locators are kept separately from the law's legal status:
some exact publication cards still need to be captured. No historical,
repealed, draft, or merely adjacent acts are modeled as current laws.
-/

namespace RFElectionLaw

inductive Jurisdiction where
  | federal
  | tver
  deriving DecidableEq, Repr

inductive LocatorStatus where
  | directLocator
  | exactDocumentLocatorPending
  | latestAmendmentLocator
  deriving DecidableEq, Repr

structure ActRecord where
  id : String
  jurisdiction : Jurisdiction
  citation : String
  title : String
  adoptedOn : String
  officialPortalUrl : String
  locatorStatus : LocatorStatus
  deriving Repr

def guarantees67 : ActRecord :=
  { id := "fz-67-2002"
    jurisdiction := .federal
    citation := "Федеральный закон от 12.06.2002 № 67-ФЗ"
    title := "Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации"
    adoptedOn := "2002-06-12"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&nd=102076507"
    locatorStatus := .directLocator }

def presidentialElections19 : ActRecord :=
  { id := "fz-19-2003"
    jurisdiction := .federal
    citation := "Федеральный закон от 10.01.2003 № 19-ФЗ"
    title := "О выборах Президента Российской Федерации"
    adoptedOn := "2003-01-10"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=0&nd=102079674"
    locatorStatus := .directLocator }

def dumaElections20 : ActRecord :=
  { id := "fz-20-2014-gd"
    jurisdiction := .federal
    citation := "Федеральный закон от 22.02.2014 № 20-ФЗ"
    title := "О выборах депутатов Государственной Думы Федерального Собрания Российской Федерации"
    adoptedOn := "2014-02-22"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=0&nd=102171479"
    locatorStatus := .directLocator }

def referendum5 : ActRecord :=
  { id := "fkz-5-2004-referendum"
    jurisdiction := .federal
    citation := "Федеральный конституционный закон от 28.06.2004 № 5-ФКЗ"
    title := "О референдуме Российской Федерации"
    adoptedOn := "2004-06-28"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=0&nd=102087594"
    locatorStatus := .directLocator }

def gasElections20 : ActRecord :=
  { id := "fz-20-2003-gas-vybory"
    jurisdiction := .federal
    citation := "Федеральный закон от 10.01.2003 № 20-ФЗ"
    title := "О Государственной автоматизированной системе Российской Федерации «Выборы»"
    adoptedOn := "2003-01-10"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=9&nd=102079678&intelsearch="
    locatorStatus := .directLocator }

def publicPower414 : ActRecord :=
  { id := "fz-414-2021"
    jurisdiction := .federal
    citation := "Федеральный закон от 21.12.2021 № 414-ФЗ"
    title := "Об общих принципах организации публичной власти в субъектах Российской Федерации"
    adoptedOn := "2021-12-21"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&link_id=1&nd=602663034&intelsearch="
    locatorStatus := .directLocator }

def localGovernment33 : ActRecord :=
  { id := "fz-33-2025"
    jurisdiction := .federal
    citation := "Федеральный закон от 20.03.2025 № 33-ФЗ"
    title := "Об общих принципах организации местного самоуправления в единой системе публичной власти"
    adoptedOn := "2025-03-20"
    officialPortalUrl := "https://publication.pravo.gov.ru/document/0001202503200023"
    locatorStatus := .directLocator }

def tverElectoralCode : ActRecord :=
  { id := "tver-code-20-zo-2003"
    jurisdiction := .tver
    citation := "Закон Тверской области от 07.04.2003 № 20-ЗО"
    title := "Избирательный кодекс Тверской области"
    adoptedOn := "2003-04-07"
    officialPortalUrl := "https://pravo.gov.ru/proxy/ips/?docbody=&nd=117032849"
    locatorStatus := .directLocator }

def tverRegionalReferendum : ActRecord :=
  { id := "tver-referendum-law-26-zo-2007"
    jurisdiction := .tver
    citation := "Закон Тверской области от 12.04.2007 № 26-ЗО"
    title := "О референдуме Тверской области"
    adoptedOn := "2007-04-12"
    officialPortalUrl := "https://publication.pravo.gov.ru/Document/View/6900201812110004"
    locatorStatus := .directLocator }

def tverLocalReferendum : ActRecord :=
  { id := "tver-local-referendum-law-70-zo-2018"
    jurisdiction := .tver
    citation := "Закон Тверской области от 10.12.2018 № 70-ЗО"
    title := "О местном референдуме в Тверской области"
    adoptedOn := "2018-12-10"
    officialPortalUrl := "https://publication.pravo.gov.ru/Document/View/6900201812110004"
    locatorStatus := .directLocator }

def currentLaws : List ActRecord :=
  [ guarantees67
  , presidentialElections19
  , dumaElections20
  , referendum5
  , gasElections20
  , publicPower414
  , localGovernment33
  , tverElectoralCode
  , tverRegionalReferendum
  , tverLocalReferendum
  ]

def idsUnique : List ActRecord → Bool
  | [] => true
  | item :: rest =>
      !(rest.any (fun other => other.id == item.id)) && idsUnique rest

theorem currentLaws_have_unique_ids :
    idsUnique currentLaws = true := by
  decide

theorem currentLaws_have_ten_records :
    currentLaws.length = 10 := by
  rfl

theorem currentLaws_contain_both_jurisdictions :
    currentLaws.any (fun item => item.jurisdiction == .federal) = true ∧
    currentLaws.any (fun item => item.jurisdiction == .tver) = true := by
  decide

end RFElectionLaw
