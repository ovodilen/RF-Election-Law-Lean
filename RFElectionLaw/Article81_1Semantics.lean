import RFElectionLaw.Article81_1
import RFElectionLaw.Article19Semantics

/-!
Clause-level executable semantics for Article 81.1 of Federal Law No. 67-FZ.

The calendar anchor is represented as an externally supplied calendar fact:
the second Sunday of September and the State Duma election date in the same
year. This avoids inventing a calendar algorithm in the absence of the
applicable election-year facts.
-/

namespace RFElectionLaw.Article81_1Semantics

open RFElectionLaw.Article19Semantics

def article81_1SemanticProvisionIds : List String :=
  ["article-81.1/paragraph-1", "article-81.1/paragraph-2",
   "article-81.1/paragraph-3"]

theorem article81_1_semantic_inventory_matches_structural_coverage :
    article81_1SemanticProvisionIds = RFElectionLaw.article81_1Coverage.expectedProvisionIds := by
  decide

theorem article81_1_structural_coverage_is_valid :
    RFElectionLaw.article81_1Coverage.valid = true := by
  decide

/-! Paragraphs 1 and 3: ordinary elections are aligned to the second
Sunday of September; in a State Duma election year, the federal voting day
supersedes that ordinary date. -/

structure Article81_1CalendarCase where
  termExpiresInThisYear : Option Bool
  isSecondSundayOfSeptember : Option Bool
  stateDumaElectionOccursThisYear : Option Bool
  electionHeldOnStateDumaVotingDay : Option Bool
  deriving Repr

def article81_1CalendarAlignmentAssessment
    (facts : Article81_1CalendarCase) : Assessment :=
  match facts.termExpiresInThisYear, facts.stateDumaElectionOccursThisYear with
  | some false, _ => .notApplicable
  | some true, some false => assessmentOf facts.isSecondSundayOfSeptember
  | some true, some true => assessmentOf facts.electionHeldOnStateDumaVotingDay
  | _, _ => .unresolved

theorem article81_1_duma_election_day_is_a_separate_calendar_anchor :
    article81_1CalendarAlignmentAssessment
      { termExpiresInThisYear := some true,
        isSecondSundayOfSeptember := some false,
        stateDumaElectionOccursThisYear := some true,
        electionHeldOnStateDumaVotingDay := some true } = .satisfied ∧
    article81_1CalendarAlignmentAssessment
      { termExpiresInThisYear := some true,
        isSecondSundayOfSeptember := some false,
        stateDumaElectionOccursThisYear := some false,
        electionHeldOnStateDumaVotingDay := some false } = .violated := by
  decide

/-! Paragraph 2: terms are moved in the same direction as the election date:
later election means extension; earlier election means shortening. -/

inductive Article81_1TermAdjustment where
  | unchanged
  | extended
  | shortened
  deriving BEq, DecidableEq, Repr

def article81_1RequiredTermAdjustment
    (electionDateMovedLater electionDateMovedEarlier : Bool) :
    Article81_1TermAdjustment :=
  if electionDateMovedLater && !electionDateMovedEarlier then .extended
  else if electionDateMovedEarlier && !electionDateMovedLater then .shortened
  else .unchanged

def article81_1TermAdjustmentAssessment
    (electionDateMovedLater electionDateMovedEarlier : Bool)
    (actualAdjustment : Article81_1TermAdjustment) : Assessment :=
  if article81_1RequiredTermAdjustment electionDateMovedLater electionDateMovedEarlier
      = actualAdjustment then .satisfied else .violated

theorem article81_1_term_adjustment_tracks_election_shift :
    article81_1RequiredTermAdjustment true false = .extended ∧
    article81_1RequiredTermAdjustment false true = .shortened ∧
    article81_1RequiredTermAdjustment false false = .unchanged := by
  decide

end RFElectionLaw.Article81_1Semantics
