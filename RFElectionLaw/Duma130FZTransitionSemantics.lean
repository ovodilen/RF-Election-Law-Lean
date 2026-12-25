import RFElectionLaw.Duma
import RFElectionLaw.Article19Semantics

/-!
Transitional applicability semantics for Federal Law No. 130-FZ of
2 May 2026, Article 6, as it amends Federal Law No. 20-FZ.

The amendment does not apply the new wording of every amended provision to
elections already appointed before its entry into force. The relevant
transition trigger is the appointment date of the election. The special
remote opening of election-fund accounts without personal attendance has
a later date: it applies only to elections appointed after 1 January 2028.

This module supplies a single date predicate and explicit per-article
coverage, so the substantive models can be evaluated against the correct
edition. It does not infer a campaign appointment date from today's date.
-/

namespace RFElectionLaw.Duma130FZTransitionSemantics

open RFElectionLaw.Article19Semantics

structure DumaStatutoryDate where
  year : Nat
  month : Nat
  day : Nat
  deriving BEq, DecidableEq, Repr

def dumaDateAfter (left right : DumaStatutoryDate) : Bool :=
  left.year > right.year ||
    (left.year = right.year &&
      (left.month > right.month ||
        (left.month = right.month && left.day > right.day)))

def duma130FZOfficialPublicationDate : DumaStatutoryDate :=
  { year := 2026, month := 5, day := 2 }

def duma130FZRemoteAccountOpeningEffectiveDate : DumaStatutoryDate :=
  { year := 2028, month := 1, day := 1 }

def duma130FZAmendmentAppliesToAppointment
    (appointmentDate : DumaStatutoryDate) : Bool :=
  dumaDateAfter appointmentDate duma130FZOfficialPublicationDate

inductive Duma130FZAmendedArticle where
  | article16
  | article37
  | article41
  | article42
  | article62
  | article64
  | article68
  | article72
  | article74
  | article79
  | article84
  | article86
  | article87
  | article88
  deriving BEq, DecidableEq, Repr

def duma130FZAmendedArticleNumber : Duma130FZAmendedArticle → Nat
  | .article16 => 16
  | .article37 => 37
  | .article41 => 41
  | .article42 => 42
  | .article62 => 62
  | .article64 => 64
  | .article68 => 68
  | .article72 => 72
  | .article74 => 74
  | .article79 => 79
  | .article84 => 84
  | .article86 => 86
  | .article87 => 87
  | .article88 => 88

def duma130FZAmendedArticleNumbers : List Nat :=
  [16, 37, 41, 42, 62, 64, 68, 72, 74, 79, 84, 86, 87, 88]

theorem duma130fz_article_transition_inventory_is_exact :
    duma130FZAmendedArticleNumbers.length = 14 ∧
    duma130FZAmendedArticleNumbers.contains 62 = true ∧
    duma130FZAmendedArticleNumbers.contains 88 = true ∧
    duma130FZAmendedArticleNumbers.contains 80 = false := by
  decide

def duma130FZNewEditionApplicability
    (article : Duma130FZAmendedArticle)
    (appointmentAfterEntryIntoForce : Option Bool) : Assessment :=
  match appointmentAfterEntryIntoForce with
  | some true => .satisfied
  | some false => .notApplicable
  | none => .unresolved

theorem duma130fz_appointment_date_boundary_is_strict :
    duma130FZAmendmentAppliesToAppointment
      { year := 2026, month := 5, day := 2 } = false ∧
    duma130FZAmendmentAppliesToAppointment
      { year := 2026, month := 5, day := 3 } = true ∧
    duma130FZAmendmentAppliesToAppointment
      { year := 2026, month := 5, day := 1 } = false ∧
    duma130FZAmendmentAppliesToAppointment
      { year := 2027, month := 1, day := 1 } = true := by
  decide

theorem duma130fz_articles_are_inapplicable_to_previously_appointed_elections :
    duma130FZNewEditionApplicability .article62 (some false) = .notApplicable ∧
    duma130FZNewEditionApplicability .article62 (some true) = .satisfied ∧
    duma130FZNewEditionApplicability .article62 none = .unresolved ∧
    duma130FZNewEditionApplicability .article88 (some false) = .notApplicable := by
  decide

/-! The 130-FZ changes to Article 62 (including the new synthetic
image/voice restrictions) must be evaluated only under the edition made
applicable by Article 6's appointment-date transition. -/

def dumaArticle62Post130FZMaterialRuleAssessment
    (appointmentAfterEntryIntoForce : Option Bool)
    (materialRuleAssessment : Assessment) : Assessment :=
  match appointmentAfterEntryIntoForce with
  | some true => materialRuleAssessment
  | some false => .notApplicable
  | none => .unresolved

/-! The amendments to Articles 86–88 include electronic protocol/summation
features. These cannot be imposed on elections appointed before 2 May 2026
merely because the consolidated current text contains them. -/

def dumaArticle86To88ElectronicProtocolRuleAssessment
    (appointmentAfterEntryIntoForce : Option Bool)
    (electronicProtocolProcedureSatisfied : Option Bool) : Assessment :=
  match appointmentAfterEntryIntoForce with
  | some true => assessmentOf electronicProtocolProcedureSatisfied
  | some false => .notApplicable
  | none => .unresolved

/-! Article 72 has a nested later transition: remote opening of special
election-fund accounts without personal attendance is available only for
elections appointed after 1 January 2028. The general Article 72 amendment
transition (after 2 May 2026) does not by itself satisfy this extra gate. -/

def dumaArticle72RemoteSpecialAccountOpeningApplies
    (appointmentDate : DumaStatutoryDate) : Bool :=
  dumaDateAfter appointmentDate duma130FZRemoteAccountOpeningEffectiveDate

def dumaArticle72RemoteOpeningAssessment
    (appointmentDate : Option DumaStatutoryDate)
    (remoteOpeningRequested : Bool)
    (personalAttendanceProvided : Option Bool) : Assessment :=
  if !remoteOpeningRequested then
    .notApplicable
  else
    match appointmentDate with
    | some date =>
        if !duma130FZAmendmentAppliesToAppointment date then
          .notApplicable
        else if dumaArticle72RemoteSpecialAccountOpeningApplies date then
          .satisfied
        else
          assessmentOf personalAttendanceProvided
    | none => .unresolved

theorem duma130fz_article72_remote_opening_has_separate_2028_gate :
    dumaArticle72RemoteSpecialAccountOpeningApplies
      { year := 2028, month := 1, day := 1 } = false ∧
    dumaArticle72RemoteSpecialAccountOpeningApplies
      { year := 2028, month := 1, day := 2 } = true ∧
    dumaArticle72RemoteOpeningAssessment
      (some { year := 2026, month := 5, day := 2 })
      true (some false) = .notApplicable ∧
    dumaArticle72RemoteOpeningAssessment
      (some { year := 2026, month := 5, day := 3 })
      true (some false) = .violated ∧
    dumaArticle72RemoteOpeningAssessment
      (some { year := 2028, month := 1, day := 1 })
      true (some true) = .satisfied ∧
    dumaArticle72RemoteOpeningAssessment
      (some { year := 2028, month := 1, day := 2 })
      true none = .satisfied ∧
    dumaArticle72RemoteOpeningAssessment
      none true (some true) = .unresolved ∧
    dumaArticle72RemoteOpeningAssessment
      none false none = .notApplicable := by
  decide

end RFElectionLaw.Duma130FZTransitionSemantics
