import RFElectionLaw.TverReferendum.Articles51_55_Appendices1_2

/-!
LEGACY ARCHIVAL MODULE — NOT CURRENT NORMATIVE EVIDENCE.

Retained to preserve pre-policy work only. The contents must not be used as
validated wording, amendment application, or a current consolidated edition
until revalidated from pravo.gov.ru, consultant.ru or garant.ru.
-/

namespace RFElectionLaw.TverReferendum

/-!
Derived revision ledger for Articles 51–55 and Appendices 1–2 under
Tver Oblast Law No. 75-ZO of 7 December 2026.

Operations 41–43 update one Federal Law No. 67-FZ reference in each of
Article 51(6), Article 53(1), and Article 54 subitem «д». The original
article and appendix package is not edited. Appendix 1 is marked repealed by
Tver Oblast Law No. 77-ZO of 7 November 2014; Appendix 2 is active or has no
repeal marker in the historical base snapshot.

This is not a consolidated current-law module: the MHTML source origin is
unauthenticated, and the 75-ZO PDF archive was retrieved over HTTP without
TLS authentication.
-/

structure TverReferendum75ZOArticles51_55Revision where
  operationItem : Nat
  articleLabel : String
  provisionId : String
  sourcePages : List Nat
  beforeText : String
  afterText : String
  matchedForm : String
  referenceOccurrenceCount : Nat
  deriving Repr

def tverReferendum75ZOArticles51_55Revisions : List TverReferendum75ZOArticles51_55Revision := [
  { operationItem := 41, articleLabel := "51", provisionId := "article-51/paragraph-6", sourcePages := [13], beforeText := "6. Отмена судом решения, принятого на референдуме, может быть произведена по основаниям, предусмотренным пунктом 7 статьи 73 Федерального закона.", afterText := "6. Отмена судом решения, принятого на референдуме, может быть произведена по основаниям, предусмотренным пунктом 7 статьи 73 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации».", matchedForm := "Федерального закона", referenceOccurrenceCount := 1 },
  { operationItem := 42, articleLabel := "53", provisionId := "article-53/paragraph-1", sourcePages := [14], beforeText := "1. Решения и действия (бездействие) органов государственной власти, органов местного самоуправления, общественных объединений и должностных лиц, а также решения и действия (бездействие) комиссий референдума и их должностных лиц, нарушающие право граждан на участие в референдуме, могут быть обжалованы в суд в соответствии со статьями 75-78 Федерального закона", afterText := "1. Решения и действия (бездействие) органов государственной власти, органов местного самоуправления, общественных объединений и должностных лиц, а также решения и действия (бездействие) комиссий референдума и их должностных лиц, нарушающие право граждан на участие в референдуме, могут быть обжалованы в суд в соответствии со статьями 75-78 Федерального закона от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации»", matchedForm := "Федерального закона", referenceOccurrenceCount := 1 },
  { operationItem := 43, articleLabel := "54", provisionId := "article-54/body-1/subitem-д", sourcePages := [14], beforeText := "д) наличия иных оснований, установленных Федеральным законом, иным законом.", afterText := "д) наличия иных оснований, установленных Федеральным законом от 12.06.2002 № 67-ФЗ «Об основных гарантиях избирательных прав и права на участие в референдуме граждан Российской Федерации», иным законом.", matchedForm := "Федеральным законом", referenceOccurrenceCount := 1 }
]

def tverReferendum75ZOArticles51_55RevisionCount : Nat :=
  tverReferendum75ZOArticles51_55Revisions.length

def tverReferendum75ZOArticles51_55ReferenceOccurrenceCount : Nat :=
  (tverReferendum75ZOArticles51_55Revisions.map
    (fun row => row.referenceOccurrenceCount)).foldl (· + ·) 0

def tverReferendum75ZOArticles51_55AppliedOperations : List Nat :=
  [41, 42, 43]

def tverReferendum75ZOArticles51_55BaseSnapshotAuthenticated : Bool := false
def tverReferendum75ZOArticles51_55CurrentEditionProven : Bool := false

def tverReferendum75ZOArticles51_55ActiveAppendixCount : Nat := 1
def tverReferendum75ZOArticles51_55RepealedAppendixCount : Nat := 1

theorem tverReferendum75ZOArticles51_55_revision_count :
    tverReferendum75ZOArticles51_55RevisionCount = 3 := by decide

theorem tverReferendum75ZOArticles51_55_reference_occurrence_count :
    tverReferendum75ZOArticles51_55ReferenceOccurrenceCount = 3 := by decide

theorem tverReferendum75ZOArticles51_55_applied_operations :
    tverReferendum75ZOArticles51_55AppliedOperations = [41, 42, 43] := by decide

theorem tverReferendum75ZOArticles51_55_active_appendix_count :
    tverReferendum75ZOArticles51_55ActiveAppendixCount = 1 := by rfl

theorem tverReferendum75ZOArticles51_55_repealed_appendix_count :
    tverReferendum75ZOArticles51_55RepealedAppendixCount = 1 := by rfl

theorem tverReferendum75ZOArticles51_55_not_authenticated :
    tverReferendum75ZOArticles51_55BaseSnapshotAuthenticated = false := by rfl

theorem tverReferendum75ZOArticles51_55_not_current_proven :
    tverReferendum75ZOArticles51_55CurrentEditionProven = false := by rfl

end RFElectionLaw.TverReferendum
