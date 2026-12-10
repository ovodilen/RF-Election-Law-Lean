/-!
Bibliographic metadata for official amendment publications.

This module does not claim that an amendment's full text has been archived or
that its provisions have been formally interpreted.
-/

namespace RFElectionLaw

structure RevisionPublication where
  id : String
  parentActId : String
  publicationNumber : String
  publicationDate : String
  officialPortalUrl : String
  changedArticles : List Nat
  textArchived : Bool
  deriving Repr

def federal67Amendment261 : RevisionPublication :=
  { id := "federal-67fz-amendment-261fz-2026"
    parentActId := "fz-67-2002"
    publicationNumber := "0001202607260020"
    publicationDate := "2026-07-26"
    officialPortalUrl := "https://publication.pravo.gov.ru/document/0001202607260020"
    changedArticles := [35, 38]
    textArchived := false }

def knownRevisionPublications : List RevisionPublication :=
  [federal67Amendment261]

theorem federal67Amendment261_targets_67fz :
    federal67Amendment261.parentActId = "fz-67-2002" := by
  rfl

theorem federal67Amendment261_identifies_articles_35_and_38 :
    federal67Amendment261.changedArticles = [35, 38] := by
  rfl

theorem federal67Amendment261_text_is_not_claimed_archived :
    federal67Amendment261.textArchived = false := by
  rfl

theorem known_revision_publications_nonempty :
    knownRevisionPublications.length = 1 := by
  rfl

end RFElectionLaw
